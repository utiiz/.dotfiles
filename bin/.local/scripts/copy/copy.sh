#!/usr/bin/env bash

# Assume snippets.txt has your snippets, one per line
selected=$(cat ~/.local/bin/copy/snippets.txt | fzf --prompt="Pick a snippet: ")

if [ -n "$selected" ]; then
    echo -n "$selected" | pbcopy
    echo "Copied to clipboard!"
else
    echo "No selection."
fi
