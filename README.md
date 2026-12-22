# .dotfiles

Branche `alexi_config` : poste Windows 11 + Debian (WSL2).
Les dossiers `aerospace`, `sketchybar` et `ghostty` viennent de la config macOS et ne servent pas ici.

## Ce que j'utilise

### Windows

| Outil | Rôle | Fichiers |
| --- | --- | --- |
| komorebi 0.1.41 (scoop) | Tiling | `windows/komorebi/` |
| whkd (scoop) | Raccourcis clavier | `windows/whkd/whkdrc` |
| yasb (depuis les sources, commit `2499461d`) | Barre | `windows/yasb/` |
| JetBrainsMono Nerd Font | Police et icônes | à installer |
| Windows Terminal | Terminal (réglages par défaut) | non versionné |

### Debian 13 (WSL2)

| Outil | Rôle | Fichiers |
| --- | --- | --- |
| zsh, autosuggestions, syntax-highlighting | Shell | `zsh/` |
| starship | Prompt | `starship/` |
| tmux + tpm | Multiplexeur (resurrect, continuum, yank, copycat, vim-tmux-navigator, rose-pine) | `tmux/` |
| Neovim 0.13-dev (compilé, `c7ea9c075a`) | Éditeur, base kickstart et `vim.pack` | `nvim/` |
| git | Alias et identité | `git/` |
| tmux-sessionizer, cht.sh, gitmoji | Scripts | `bin/` |
| fzf, ripgrep, eza, zoxide, keychain, jq | CLI | `debian/packages.txt` |
| nvm (Node 24), rustup, podman, kubectl | Dev | `debian/packages.txt` pour podman |

Outils Mason : lua-language-server, prettier, prettierd, stylua, typescript-language-server, vtsls, vue-language-server.

## Mes modifications

### komorebi (par rapport à l'exemple officiel)
- 6 workspaces nommés 1 à 6, tous en BSP, sur chacun des 2 écrans
- Marges de 5 au lieu de 20, bordures désactivées
- `whkdrc` : identique au modèle officiel
- `komorebi.bar.json` : gardé pour référence, la barre utilisée est yasb

### yasb
- Workspaces affichés en pastilles, une couleur par workspace actif, workspaces vides visibles
- Fond de la barre et des popups translucide
- Barre : home et activité GitLab / workspaces / volume, notifications, horloge, power
- Widget maison `gitlab_activity` : carrés des 7 derniers jours et heatmap de 6 mois au clic
- Scripts de lancement au démarrage et de rechargement

### Neovim
- Vue : `vue_ls` et plugin TypeScript Vue dans `ts_ls`
- Formatage à la sauvegarde JS/TS/JSX/TSX/Vue avec prettierd, jamais par le LSP
- Tri des imports manuel (`<leader>oi`), plus à la sauvegarde
- `<leader>sg` ignore les `*.spec.ts`, `<leader>sa` cherche partout
- `<leader>se` : recherche d'endpoints ; `<leader>yp` : copie la commande de test du fichier
- Presse-papiers Windows via WSL, plugin SonarQube, commandes neotest selon le projet
- `nvim-pack-lock.json` versionné pour figer les plugins

### Shell, tmux, git
- zsh : zoxide, keychain, `eza` à la place de `exa`, chemins des scripts et de VS Code
- starship : dossier en gras avec 📁, branche 🦊, `git_metrics` activé
- tmux : chemin complet de tmux-sessionizer, `PATH` mis à jour
- git : alias `lint` (eslint sur les fichiers modifiés)

## Installation

### Windows (PowerShell)

```powershell
scoop bucket add extras
scoop install git komorebi whkd
git clone -b alexi_config https://github.com/utiiz/.dotfiles "$HOME\.dotfiles"
$d = "$HOME\.dotfiles\windows"
New-Item -ItemType Directory -Force "$HOME\.config\yasb", "$HOME\.bin"
Copy-Item "$d\komorebi\*" $HOME
Copy-Item "$d\whkd\whkdrc" "$HOME\.config\"
Copy-Item "$d\yasb\config\config.yaml", "$d\yasb\config\styles.css" "$HOME\.config\yasb\"
Copy-Item "$d\yasb\config\.env.example" "$HOME\.config\yasb\.env"   # puis le remplir
komorebic fetch-app-specific-configuration
komorebic enable-autostart --whkd
```

yasb et le widget GitLab :

```powershell
git clone https://github.com/amnweb/yasb "$HOME\.bin\yasb"
git -C "$HOME\.bin\yasb" checkout 2499461d
Copy-Item "$d\yasb\widget\core" "$HOME\.bin\yasb\src" -Recurse -Force
Copy-Item "$d\yasb\scripts\*" "$HOME\.bin\"
py -3.14 -m pip install "$HOME\.bin\yasb"
& "$HOME\.bin\yasb_autostart.ps1"
```

Sans GitLab, retirer `gitlab_activity` de la section `left` de `config.yaml`.
`yasb_reload.ps1` arrête tous les processus `pythonw`, pas seulement yasb.

### Debian

```sh
git clone -b alexi_config https://github.com/utiiz/.dotfiles ~/.dotfiles
sudo apt install $(cat ~/.dotfiles/debian/packages.txt)
mkdir -p ~/.config ~/.zsh ~/bin/.local
ln -s ~/.dotfiles/zsh/.zshrc ~/.zshrc
ln -s ~/.dotfiles/zsh/.zshenv ~/.zshenv
ln -s ~/.dotfiles/git/.gitconfig ~/.gitconfig
ln -s ~/.dotfiles/tmux/.tmux.conf ~/.tmux.conf
ln -s ~/.dotfiles/nvim ~/.config/nvim
ln -s ~/.dotfiles/starship/.config/starship.toml ~/.config/starship.toml
ln -s ~/.dotfiles/bin/.local/scripts ~/bin/.local/scripts
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/zsh-syntax-highlighting
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

À installer à part : rustup, nvm, starship, zoxide, Neovim, kubectl.

À adapter sur une nouvelle machine : le chemin VS Code et `/home/tuteaz` dans `.zshrc`, le nom de clé SSH passé à `keychain`.

## Jamais versionné

Clés SSH, `.gitlab_token`, `.git-credentials`, `.kube`, `.aws`, `.azure`, `~/.config/yasb/.env`.
