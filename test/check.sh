#!/usr/bin/env bash
# Check an install made by install.sh
fail=0
failed() {
  echo "FAIL $1"; fail=1
  # Show it on the GitHub run page
  [ -z "${CI:-}" ] || printf '::error::%s: %s\n' "$1" "$(tail -c 1500 <<<"${2:-}" | tr '\r' ' ' | sed 's/$/%0A/' | tr -d '\n')"
}
ok() { local out; if out="$("${@:2}" 2>&1)"; then echo "ok   $1"; else failed "$1" "$out"; fi; }

for cmd in nvim node starship zoxide fzf rg jq kubectl tree-sitter bun eza tmux git cb-copy gitmoji tmux-sessionizer; do
  ok "$cmd in zsh" zsh -ic "command -v $cmd"
done
ok "zshrc loads without error" bash -c '! zsh -ic exit 2>&1 | grep -iE "error|not found|no such file"'
ok "ssh config" bash -c 'ssh -G github.com | grep -qi "^addkeystoagent \(yes\|true\)"'
ok "no key loaded by the shell" bash -c '! grep -E "ssh-add|keychain .*id_" ~/.zshrc'
ok "git config" bash -c '[ "$(git config user.name)" = "Tanguy Kervran" ]'
ok "tmux config" bash -c 'TMUX_TMPDIR=$(mktemp -d) tmux -f ~/.tmux.conf new-session -d "sleep 5"'
for plugin in tmux-sensible tmux-resurrect tmux-continuum tmux-yank vim-tmux-navigator; do
  ok "tmux plugin $plugin" test -d ~/.tmux/plugins/$plugin
done

if [ "$(uname -s)" = Darwin ]; then
  config="$HOME/Library/Application Support/Spaceman/config.toml"
  # Spaceman only exists for Apple silicon
  [ "$(uname -m)" != arm64 ] || ok "Spaceman config" spaceman config-check "$config"
  ok "Spaceman config is linked" test -L "$config"
  ok "sketchybar" command -v sketchybar
  ok "Ghostty" test -d /Applications/Ghostty.app
  ok "Ghostty config" /Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config
fi

# First start: installs the plugins from the lockfile
zsh -ic 'nvim --headless "+lua assert(vim.fn.maparg(\" se\", \"n\") ~= \"\", \"plugins not loaded\")" "+qa"' >/tmp/nvim.log 2>&1 </dev/null
status=$?
if [ "$status" -ne 0 ] || grep -qE 'E[0-9]+:|Error' /tmp/nvim.log; then
  failed "nvim starts (exit code $status)" "$(cat /tmp/nvim.log)"
else
  echo "ok   nvim starts"
fi
exit "$fail"
