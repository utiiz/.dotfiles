local fs = require "endpoint.utils.fs"
local log = require "endpoint.utils.log"

---@class endpoint.JavaConstantResolver
local M = {}

---@class endpoint.JavaRawField
---@field tokens table[]
---@field scope string[]

---@type table<string, endpoint.JavaRawField>
local _raw_cache = {}

---@type table<string, string>
local _value_cache = {}

---@type string|nil
local _cache_project_root = nil

local function _find_java_files(project_root)
  local cmd = string.format(
    "find %s -name '*.java' -not -path '*/target/*' -not -path '*/build/*' -not -path '*/.gradle/*' 2>/dev/null",
    vim.fn.shellescape(project_root)
  )
  local result = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    return {}
  end
  return result
end

---Strip // and /* */ comments from a single line of RHS text
local function _strip_comments(text)
  text = text:gsub("//.*$", "")
  text = text:gsub("/%*.-%*/", "")
  return text
end

---Tokenize a Java expression consisting of string literals, identifiers, and `+`
---@param expr string
---@return table[]
local function _tokenize_expression(expr)
  expr = _strip_comments(expr)
  expr = expr:gsub("^%s+", ""):gsub("%s+$", "")
  expr = expr:gsub(";%s*$", "")

  local tokens = {}
  local i = 1
  local n = #expr
  while i <= n do
    local c = expr:sub(i, i)
    if c == '"' then
      local j = i + 1
      local buf = {}
      while j <= n do
        local ch = expr:sub(j, j)
        if ch == "\\" and j < n then
          local esc = expr:sub(j + 1, j + 1)
          if esc == "n" then
            table.insert(buf, "\n")
          elseif esc == "t" then
            table.insert(buf, "\t")
          elseif esc == "r" then
            table.insert(buf, "\r")
          else
            table.insert(buf, esc)
          end
          j = j + 2
        elseif ch == '"' then
          break
        else
          table.insert(buf, ch)
          j = j + 1
        end
      end
      table.insert(tokens, { kind = "str", value = table.concat(buf) })
      i = j + 1
    elseif c:match "[%w_%$]" then
      local j = i
      while j <= n and expr:sub(j, j):match "[%w_%$%.]" do
        j = j + 1
      end
      local ident = expr:sub(i, j - 1)
      ident = ident:gsub("%.+$", "")
      if #ident > 0 then
        table.insert(tokens, { kind = "ref", value = ident })
      end
      i = j
    else
      i = i + 1
    end
  end

  return tokens
end

---Parse a Java file into raw fields with scope info.
---@param file_path string
---@return table<string, endpoint.JavaRawField>
local function _parse_file(file_path)
  local lines = fs.read_file(file_path)
  if not lines then
    return {}
  end

  local raw = {}
  local scope_stack = {}
  local brace_depth = 0

  for _, raw_line in ipairs(lines) do
    local stripped = _strip_comments(raw_line)

    local class_name = stripped:match "^%s*public%s+static%s+class%s+([%w_]+)"
      or stripped:match "^%s*public%s+static%s+interface%s+([%w_]+)"
      or stripped:match "^%s*static%s+class%s+([%w_]+)"
      or stripped:match "^%s*static%s+interface%s+([%w_]+)"
      or stripped:match "^%s*public%s+class%s+([%w_]+)"
      or stripped:match "^%s*public%s+interface%s+([%w_]+)"
      or stripped:match "^%s*public%s+abstract%s+class%s+([%w_]+)"
      or stripped:match "^%s*final%s+class%s+([%w_]+)"
      or stripped:match "^%s*abstract%s+class%s+([%w_]+)"
      or stripped:match "^%s*class%s+([%w_]+)"
      or stripped:match "^%s*interface%s+([%w_]+)"
      or stripped:match "^%s*enum%s+([%w_]+)"

    for char in stripped:gmatch "[{}]" do
      if char == "{" then
        brace_depth = brace_depth + 1
        if class_name then
          table.insert(scope_stack, { name = class_name, depth = brace_depth })
          class_name = nil
        end
      else
        if #scope_stack > 0 and scope_stack[#scope_stack].depth == brace_depth then
          table.remove(scope_stack)
        end
        brace_depth = brace_depth - 1
      end
    end

    local field_name, rhs = stripped:match "^%s*public%s+static%s+final%s+String%s+([%w_]+)%s*=%s*(.+)$"
    if not field_name then
      field_name, rhs = stripped:match "^%s*static%s+final%s+String%s+([%w_]+)%s*=%s*(.+)$"
    end
    if not field_name then
      field_name, rhs = stripped:match "^%s*final%s+static%s+String%s+([%w_]+)%s*=%s*(.+)$"
    end
    if not field_name then
      field_name, rhs = stripped:match "^%s*public%s+final%s+String%s+([%w_]+)%s*=%s*(.+)$"
    end
    if not field_name then
      field_name, rhs = stripped:match "^%s*final%s+String%s+([%w_]+)%s*=%s*(.+)$"
    end
    if not field_name then
      field_name, rhs = stripped:match "^%s*String%s+([%w_]+)%s*=%s*(.+)$"
    end

    if field_name and rhs then
      local tokens = _tokenize_expression(rhs)
      if #tokens > 0 then
        local scope_names = {}
        for _, entry in ipairs(scope_stack) do
          table.insert(scope_names, entry.name)
        end
        local qualified = table.concat(scope_names, ".")
        if qualified ~= "" then
          qualified = qualified .. "."
        end
        qualified = qualified .. field_name
        raw[qualified] = { tokens = tokens, scope = scope_names }
      end
    end
  end

  return raw
end

---Resolve a ref within a scope by walking up scopes, then checking unqualified and root-level.
---@param ref string
---@param scope string[]
---@param raw table<string, endpoint.JavaRawField>
---@param visited table<string, boolean>
---@param memo table<string, string|false>
---@return string|nil
local function _resolve_ref_in_scope(ref, scope, raw, visited, memo)
  for i = #scope, 0, -1 do
    local prefix_parts = {}
    for j = 1, i do
      table.insert(prefix_parts, scope[j])
    end
    local prefix = table.concat(prefix_parts, ".")
    local candidate = prefix ~= "" and (prefix .. "." .. ref) or ref
    if raw[candidate] and not visited[candidate] then
      local v = M._evaluate(candidate, raw, visited, memo)
      if v then
        return v
      end
    end
  end

  if raw[ref] and not visited[ref] then
    local v = M._evaluate(ref, raw, visited, memo)
    if v then
      return v
    end
  end

  local dotted = "." .. ref
  local dotted_len = #dotted
  for qualified, _ in pairs(raw) do
    if qualified == ref or (#qualified >= dotted_len and qualified:sub(-dotted_len) == dotted) then
      if not visited[qualified] then
        local v = M._evaluate(qualified, raw, visited, memo)
        if v then
          return v
        end
      end
    end
  end

  return nil
end

---Evaluate a qualified name against the raw map.
---@param qualified_name string
---@param raw table<string, endpoint.JavaRawField>
---@param visited table<string, boolean>
---@param memo table<string, string|false>|nil
---@return string|nil
function M._evaluate(qualified_name, raw, visited, memo)
  memo = memo or {}
  local cached = memo[qualified_name]
  if cached ~= nil then
    if cached == false then
      return nil
    end
    return cached
  end

  local entry = raw[qualified_name]
  if not entry then
    memo[qualified_name] = false
    return nil
  end
  if visited[qualified_name] then
    return nil
  end
  visited[qualified_name] = true

  local buf = {}
  for _, tok in ipairs(entry.tokens) do
    if tok.kind == "str" then
      table.insert(buf, tok.value)
    elseif tok.kind == "ref" then
      local resolved = _resolve_ref_in_scope(tok.value, entry.scope, raw, visited, memo)
      if not resolved then
        visited[qualified_name] = nil
        memo[qualified_name] = false
        return nil
      end
      table.insert(buf, resolved)
    end
  end

  visited[qualified_name] = nil
  local result = table.concat(buf)
  memo[qualified_name] = result
  return result
end

local function _build_value_map(raw)
  local values = {}
  local memo = {}
  for qualified, _ in pairs(raw) do
    local v = M._evaluate(qualified, raw, {}, memo)
    if v then
      values[qualified] = v
    end
  end
  return values
end

local function _ensure_cache(project_root)
  if _cache_project_root == project_root and not vim.tbl_isempty(_raw_cache) then
    return
  end
  _raw_cache = {}
  _value_cache = {}
  _cache_project_root = project_root

  local java_files = _find_java_files(project_root)
  for _, file_path in ipairs(java_files) do
    local raw = _parse_file(file_path)
    for qualified, entry in pairs(raw) do
      _raw_cache[qualified] = entry
    end
  end
  _value_cache = _build_value_map(_raw_cache)
  log.framework_debug("Java constant resolver: loaded " .. vim.tbl_count(_value_cache) .. " constants")
end

---Public: parse a single file and return resolved values (qualified_name -> value)
---@param file_path string
---@return table<string, string>
function M._parse_constants_from_file(file_path)
  local raw = _parse_file(file_path)
  local values = {}
  local memo = {}
  for qualified, _ in pairs(raw) do
    local v = M._evaluate(qualified, raw, {}, memo)
    if v then
      values[qualified] = v
    end
  end
  return values
end

---Resolve a constant reference to its string value.
---@param constant_ref string
---@param project_root string|nil
---@return string|nil
function M.resolve(constant_ref, project_root)
  project_root = project_root or fs.get_project_root()
  _ensure_cache(project_root)

  local direct = _value_cache[constant_ref]
  if direct then
    return direct
  end

  for qualified, value in pairs(_value_cache) do
    if qualified:match("[^.]+%." .. vim.pesc(constant_ref) .. "$") then
      return value
    end
    if qualified:sub(-#constant_ref) == constant_ref and (#qualified == #constant_ref or qualified:sub(-#constant_ref - 1, -#constant_ref - 1) == ".") then
      return value
    end
  end

  return nil
end

---Collect import directives from a source file.
---@param lines string[]
---@return table imports
local function _collect_imports(lines)
  local imports = {
    class_imports = {},
    class_wildcards = {},
    static_field_imports = {},
    static_wildcards = {},
  }

  for _, line in ipairs(lines) do
    local static_fqn = line:match "^%s*import%s+static%s+([%w_%.]+)%s*;"
    if static_fqn then
      if static_fqn:sub(-2) == ".*" then
        table.insert(imports.static_wildcards, static_fqn:sub(1, -3))
      else
        local field_name = static_fqn:match "([^.]+)$"
        if field_name then
          imports.static_field_imports[field_name] = static_fqn
        end
      end
    else
      local class_fqn = line:match "^%s*import%s+([%w_%.]+)%s*;"
      if class_fqn then
        if class_fqn:sub(-2) == ".*" then
          table.insert(imports.class_wildcards, class_fqn:sub(1, -3))
        else
          local class_name = class_fqn:match "([^.]+)$"
          if class_name then
            imports.class_imports[class_name] = class_fqn
          end
        end
      end
    end
  end

  return imports
end

---Given a fully-qualified Java path like "com.example.constants.ApiPathConstants.Student.STUDENT_V0",
---return candidate keys that should exist in the value cache by stripping package prefixes.
---@param fqn string
---@return string[]
local function _strip_package_candidates(fqn)
  local parts = vim.split(fqn, ".", { plain = true })
  local candidates = {}
  for i = 1, #parts do
    if parts[i]:match "^[A-Z]" then
      table.insert(candidates, table.concat(parts, ".", i))
    end
  end
  return candidates
end

---Resolve using import context from a source file.
---@param constant_ref string
---@param file_path string|nil
---@param project_root string|nil
---@return string|nil
function M.resolve_from_file_context(constant_ref, file_path, project_root)
  project_root = project_root or fs.get_project_root()

  local direct = M.resolve(constant_ref, project_root)
  if direct then
    return direct
  end

  if not file_path then
    return nil
  end

  local lines = fs.read_file(file_path)
  if not lines then
    return nil
  end

  local imports = _collect_imports(lines)

  if not constant_ref:match "%." then
    local static_fqn = imports.static_field_imports[constant_ref]
    if static_fqn then
      for _, candidate in ipairs(_strip_package_candidates(static_fqn)) do
        local resolved = M.resolve(candidate, project_root)
        if resolved then
          return resolved
        end
      end
    end

    for _, wildcard_fqn in ipairs(imports.static_wildcards) do
      for _, class_path in ipairs(_strip_package_candidates(wildcard_fqn)) do
        local resolved = M.resolve(class_path .. "." .. constant_ref, project_root)
        if resolved then
          return resolved
        end
      end
      local resolved = M.resolve(constant_ref, project_root)
      if resolved then
        return resolved
      end
    end
  end

  local ref_parts = vim.split(constant_ref, ".", { plain = true })
  local root_class = ref_parts[1]
  local sub_ref = table.concat(ref_parts, ".", 2)

  local class_fqn = imports.class_imports[root_class]
  if class_fqn then
    local resolved = M.resolve(root_class .. (sub_ref ~= "" and "." .. sub_ref or ""), project_root)
    if resolved then
      return resolved
    end
  end

  for _, wildcard_pkg in ipairs(imports.class_wildcards) do
    local resolved = M.resolve(constant_ref, project_root)
    if resolved then
      return resolved
    end
    _ = wildcard_pkg
  end

  return nil
end

---Resolve a Java concatenation expression (e.g. `A.B + C.D + "x"`) using file context.
---Returns nil for pure-literal expressions so callers can fall back to literal extraction.
---@param expr_text string
---@param file_path string|nil
---@param project_root string|nil
---@return string|nil
function M.resolve_expression(expr_text, file_path, project_root)
  project_root = project_root or fs.get_project_root()
  if not expr_text or expr_text == "" then
    return nil
  end

  local tokens = _tokenize_expression(expr_text)
  if #tokens == 0 then
    return nil
  end

  local has_ref = false
  local buf = {}
  for _, tok in ipairs(tokens) do
    if tok.kind == "str" then
      table.insert(buf, tok.value)
    elseif tok.kind == "ref" then
      has_ref = true
      local resolved = M.resolve_from_file_context(tok.value, file_path, project_root)
      if not resolved then
        return nil
      end
      table.insert(buf, resolved)
    end
  end

  if not has_ref then
    return nil
  end
  return table.concat(buf)
end

function M.clear_cache()
  _raw_cache = {}
  _value_cache = {}
  _cache_project_root = nil
end

function M.get_all_constants(project_root)
  project_root = project_root or fs.get_project_root()
  _ensure_cache(project_root)
  return _value_cache
end

return M
