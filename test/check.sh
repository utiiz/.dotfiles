#!/usr/bin/env bash
# Check an install made by install.sh
fail=0
ok() { if "${@:2}" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }

for cmd in nvim node starship zoxide fzf rg jq kubectl tree-sitter bun eza tmux git cb-copy gitmoji tmux-sessionizer; do
  ok "$cmd in zsh" zsh -ic "command -v $cmd"
done
ok "zshrc loads without error" bash -c '[ -z "$(zsh -ic exit 2>&1 | grep -iE "error|not found|no such file")" ]'
ok "git config" bash -c '[ "$(git config user.name)" = "Tanguy Kervran" ]'
ok "tmux config" bash -c 'TMUX_TMPDIR=$(mktemp -d) tmux -f ~/.tmux.conf new-session -d "sleep 5"'
for plugin in tmux-sensible tmux-resurrect tmux-continuum tmux-yank vim-tmux-navigator; do
  ok "tmux plugin $plugin" test -d ~/.tmux/plugins/$plugin
done

if [ "$(uname -s)" = Darwin ]; then
  config="$HOME/Library/Application Support/Spaceman/config.toml"
  ok "Spaceman config" spaceman config-check "$config"
  ok "Spaceman config is linked" test -L "$config"
  ok "sketchybar" command -v sketchybar
  ok "Ghostty" test -d /Applications/Ghostty.app
  ok "Ghostty config" /Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config
  spaceman config-check "$config"
fi

# First start: installs the plugins from the lockfile
zsh -ic 'nvim --headless "+qa"' >/tmp/nvim.log 2>&1 </dev/null
ok "nvim starts" test $? -eq 0
if grep -E '^E[0-9]+:|Error' /tmp/nvim.log; then echo "FAIL nvim messages"; fail=1; fi
tail -30 /tmp/nvim.log
exit "$fail"
