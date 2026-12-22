# .dotfiles 2027

Le même environnement sur **Windows** (komorebi + yasb, et Debian dans WSL) et sur **macOS** (Spaceman + sketchybar).

[Installer](#installer) · [Après l'installation](#après-linstallation) · [.env GitLab](#env-gitlab) · [Outils](#outils) · [Raccourcis](#raccourcis) · [Au quotidien](#au-quotidien) · [Dépannage](#dépannage)

## Installer

Les scripts installent les paquets, relient les configs et peuvent être relancés sans risque. Un fichier déjà présent est gardé sous `<nom>.bak-<date>`.

### Windows 11

Dans PowerShell, **sans** droits administrateur :

```powershell
irm https://raw.githubusercontent.com/utiiz/.dotfiles/2027/install.ps1 | iex
```

Le script installe la partie Windows, puis Debian. Si WSL n'a jamais été activé, Windows demande les droits administrateur et un redémarrage : redémarre, puis relance la même commande.

### macOS (Apple silicon, macOS 14 ou plus)

Dans Terminal :

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/utiiz/.dotfiles/2027/install.sh)"
```

Homebrew et SF Pro demandent ton mot de passe.

### Debian seul

```sh
sudo apt update && sudo apt install -y curl
bash -c "$(curl -fsSL https://raw.githubusercontent.com/utiiz/.dotfiles/2027/install.sh)"
```

### Options

| Commande | Effet |
| --- | --- |
| `./install.sh --links` | Relie seulement les configs |
| `.\install.ps1 -SkipWsl` | Windows sans Debian |
| `.\install.ps1 -NoStart` | N'ouvre pas komorebi et yasb |

## Après l'installation

Ce que les scripts ne peuvent pas faire à ta place.

### Partout

1. Ouvrir un **nouveau terminal**, lancer `nvim` une fois et attendre la fin des installations (plugins, puis Mason).
2. Créer une clé SSH et l'ajouter à GitHub ou GitLab. Ouvrir un terminal ne demande jamais la passphrase : elle est demandée à la première utilisation de la clé, puis gardée par l'agent (jusqu'au redémarrage de WSL, ou définitivement dans le trousseau sur Mac).
   ```sh
   ssh-keygen -t ed25519 -C "ton@email"
   cat ~/.ssh/id_ed25519.pub
   ```
3. Mettre l'email de la mission dans `~/.gitconfig.local` si besoin.
4. Remplir le [.env GitLab](#env-gitlab) pour le widget d'activité.

### macOS

1. **Spaceman** : accepter l'accès Accessibilité (Réglages Système › Confidentialité et sécurité › Accessibilité), puis activer « Launch at login » dans ses réglages.
2. **Barre des menus** : la masquer automatiquement (Réglages Système, recherche « barre des menus »), sinon elle recouvre sketchybar.
3. **Trackpad** : régler « Balayer entre les apps en plein écran » sur 4 doigts ou désactivé, car Spaceman utilise 3 doigts.
4. Désinstaller AeroSpace s'il est présent : deux gestionnaires de fenêtres se gênent.

### Windows

1. **Windows Terminal** : choisir « Debian (dotfiles) » comme profil par défaut (police, couleurs et transparence déjà réglées).
2. **Mode développeur** (facultatif) : avec lui, les configs sont des liens. Sans lui ce sont des copies, à rafraîchir avec `install.ps1` après chaque `git pull`.

### À installer en plus selon la mission

Non inclus : navigateur (Zen), VS Code, Docker ou Rancher Desktop, client VPN, CLI cloud (`mise use -g awscli`), Java pour le plugin SonarQube de Neovim, Rust (`mise use -g rust`), Go (`mise use -g go`).

## .env GitLab

Un seul `.env`, pour le widget d'activité GitLab de la barre. L'installation crée le fichier vide ; tant qu'il l'est, le widget reste caché.

| Système | Fichier |
| --- | --- |
| Windows | `%USERPROFILE%\.config\yasb\.env` |
| macOS | `~/.config/dotfiles/.env` |

| Variable | Exemple | Où la trouver |
| --- | --- | --- |
| `GITLAB_URL` | `https://gitlab.com` | L'adresse du GitLab de la mission, sans rien après le domaine |
| `GITLAB_USER_ID` | `1234567` | Sur ta page de profil GitLab : menu ⋮ › « Copy user ID ». C'est un nombre, pas ton pseudo |
| `GITLAB_TOKEN` | `glpat-…` | Avatar › Edit profile › Access tokens › Add new token, avec le scope **`read_api`** uniquement et une date d'expiration |

Vérifier les trois valeurs (un JSON doit s'afficher) :

```sh
source ~/.config/dotfiles/.env
curl -s -H "PRIVATE-TOKEN: $GITLAB_TOKEN" "$GITLAB_URL/api/v4/users/$GITLAB_USER_ID/events?per_page=1"
```

Puis recharger la barre : `sketchybar --reload` sur Mac, `~\.dotfiles\windows\yasb\reload.ps1` sur Windows.

**En fin de mission, révoque le token** depuis la même page GitLab.

### Autres fichiers privés

Créés par l'installation (sous Debian et macOS) et jamais versionnés :

| Fichier | Contenu |
| --- | --- |
| `~/.zshrc.local` | Alias, variables et proxy de la mission |
| `~/.gitconfig.local` | Email de la mission, stockage des identifiants |
| `~/.ssh/config` | Une entrée par serveur : quelle clé pour quel GitLab ou GitHub. Un fichier existant n'est pas modifié |
| `~/.config/dotfiles/nvim.lua` | Réglages Neovim privés, comme les domaines GitLab internes de git-blame |
| `~/.config/dotfiles/snippets.txt` | Une ligne par texte à copier avec `snippet` |

## Outils

### Communs à macOS et Debian

| Outil | Rôle | Config |
| --- | --- | --- |
| zsh, autosuggestions, syntax-highlighting | Shell | `common/zsh` |
| starship | Prompt | `common/starship` |
| tmux + tpm | Sessions (resurrect, continuum, yank, vim-tmux-navigator, rose-pine) | `common/tmux` |
| Neovim 0.13 | Éditeur (kickstart, `vim.pack`, versions figées) | `common/nvim` |
| git | Alias et identité | `common/git` |
| [mise](https://mise.jdx.dev) | Installe Neovim, Node 24, bun, starship, zoxide, fzf, ripgrep, jq, kubectl et tree-sitter ; remplace nvm et lit les `.nvmrc` | `common/mise` |
| eza | `ll` | Homebrew ou apt |
| `tmux-sessionizer`, `tmux-cht`, `gitmoji`, `snippet`, `cb-copy` | Scripts | `common/bin` |

### Par système

| Rôle | Windows | macOS |
| --- | --- | --- |
| Paquets | Scoop (`windows/scoop.txt`) + apt (`debian/packages.txt`) | Homebrew (`macos/Brewfile`) |
| Fenêtres | komorebi (`windows/komorebi`) | [Spaceman](https://github.com/anomalyco/spaceman) (`macos/spaceman`) |
| Raccourcis | whkd (`windows/whkd`) | Spaceman |
| Barre | yasb depuis les sources (`windows/yasb`) | sketchybar (`macos/sketchybar`) |
| Terminal | Windows Terminal (`windows/terminal`) | Ghostty (`macos/ghostty`) |
| Polices | JetBrainsMono Nerd Font | JetBrainsMono Nerd Font, SF Pro |
| Conteneurs | podman (Debian) | à installer |

Le cask Homebrew de Spaceman est `anomaly-spaceman`. `spaceman` tout court est une autre application.

## Raccourcis

| Action | Windows | macOS |
| --- | --- | --- |
| Aller au workspace 1 à 6 | `alt+1…6` | `alt+1…6` ou `ctrl+1…6` |
| Y envoyer la fenêtre | `alt+shift+1…6` | `alt+shift+1…6` |
| Focus | `alt+h/j/k/l` | `alt+h/j/k/l` |
| Déplacer | `alt+shift+h/j/k/l` | `alt+shift+h/j/k/l` |
| Plein écran | `alt+shift+f` | `alt+shift+f` ou `alt+f` |
| Flottant | `alt+t` | `alt+t` |
| Inverser la disposition | `alt+x` / `alt+y` | `alt+x` |
| Réorganiser | `alt+shift+r` | `alt+shift+r` |
| Fermer | `alt+q` | `cmd+w` |

Sur Mac, les workspaces sont partagés entre les écrans (le 2 va sur le second). Sur Windows, chaque écran a ses 6 workspaces.

tmux (`ctrl+a` puis) : `f` projets, `g` gitmoji, `i` cht.sh, `r` recharger.

## Au quotidien

- **Modifier une config :** édite le fichier, il est relié au dépôt, puis commite depuis `~/.dotfiles`. Sur Windows sans mode développeur, modifie-la dans `~\.dotfiles` et relance `install.ps1`.
- **Mettre à jour :** `git -C ~/.dotfiles pull`, puis relance le script. Windows et Debian ont chacun leur clone.
- **Ajouter un outil :** `common/mise/config.toml` pour les deux systèmes, sinon `Brewfile`, `packages.txt` ou `scoop.txt`.
- **Tests :** chaque push lance les vrais scripts sur des machines Windows, macOS et Debian vierges (`.github/workflows/install.yml`). WSL lui-même et l'affichage des barres n'y sont pas testés.

```text
install.sh / install.ps1   installation
common/                    macOS et Debian
macos/  windows/  debian/  propre à chaque système
test/                      vérifications lancées par la CI
```

## Dépannage

| Problème | Solution |
| --- | --- |
| Rien ne se télécharge (proxy d'entreprise) | Sur Windows, le proxy système est repris automatiquement. Sur Mac et Debian : `export https_proxy=http://hote:port http_proxy=http://hote:port` avant l'installation, puis dans `~/.zshrc.local` |
| `~/.dotfiles exists on another branch` | `git -C ~/.dotfiles fetch`, puis `git -C ~/.dotfiles switch 2027` |
| mise : erreur 403 ou « rate limit » | Limite GitHub par adresse IP : attendre une heure ou définir `MISE_GITHUB_TOKEN`, puis `mise install` |
| yasb n'apparaît pas | Lire `~\.config\yasb\yasb.log` |
| Les pastilles du Mac ne bougent pas | `spaceman ctl status` doit répondre, puis `sketchybar --reload` |
| Fenêtres perdues hors écran (Mac) | `spaceman ctl pause` les ramène |
| Plus aucun raccourci sur Mac | Un champ mot de passe actif bloque `alt` : le quitter, ou utiliser `ctrl+1…6` |
