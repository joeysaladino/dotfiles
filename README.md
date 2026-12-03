# dotfiles

Configuration for Linux and macOS. Each tracked configuration belongs under one of these directories.

| Directory | Where it applies |
| --- | --- |
| `common/<tool>/` | Linux and macOS |
| `linux/<tool>/` | Linux only |
| `macos/<tool>/` | macOS only |

Check [AGENTS.md](AGENTS.md) for maintenance instructions.

## Installation

From a checkout you intend to keep, run:

```sh
./install.sh
```

Automatic installation supports Arch Linux and macOS. Run it as your regular user. On Arch it uses `sudo pacman` for missing packages, including Foot, Ghostty, and JetBrainsMono Nerd Font. Start with an up-to-date Arch system. On macOS it uses Homebrew for Ghostty, the shell tools, and the font, and starts the official Homebrew installer if needed. The Ghostty cask requires macOS 13 or later. Package setup may ask for a password or confirmation.

The installer installs Oh My Zsh if needed, validates the configs, and creates absolute symlinks to this checkout. Existing files or links at a destination are moved into adjacent `*.backup.*` directories. Rerunning skips already installed dependencies and links. Review any backed-up shell config for machine-specific settings you want to move into `.zshrc.local`.

The installer also installs Neovim and LazyVim dependencies. It adds the [LazyVim starter](https://www.lazyvim.org/installation) only when Neovim's config path is unused. This is usually `${XDG_CONFIG_HOME:-$HOME/.config}/nvim`, and Neovim honors `NVIM_APPNAME` for alternate profiles. Existing Neovim configs are preserved. Launch `nvim` to download the starter's plugins, then run `:LazyHealth`.

On Linux, the installer sets Zsh as your account's login shell if needed. The change may prompt for your password and takes effect after you log out and back in. On macOS, open a Zsh session and select JetBrainsMono Nerd Font in your terminal profile. For other Linux distributions, install the dependencies with your package manager and use the destinations below to copy or link the configs after backing up existing files.

## Before publishing

Review staged files and the history of every branch and tag you intend to publish. Git history can retain removed configs and expose author and committer email addresses. Review those addresses for public release and use a public-safe commit email for future commits. Run a secret scanner against both the files and the history, then review for machine-specific paths and other private details that scanners can miss.

## Included configurations

| Tool | Supported platforms | Destination |
| --- | --- | --- |
| Zsh and Oh My Zsh | Linux and macOS | [common/zsh/.zshrc](common/zsh/.zshrc) → `${ZDOTDIR:-$HOME}/.zshrc` |
| Starship | Linux and macOS | [common/starship/starship.toml](common/starship/starship.toml) → `${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml` |
| Foot | Linux with Wayland | [linux/foot/foot.ini](linux/foot/foot.ini) → `${XDG_CONFIG_HOME:-$HOME/.config}/foot/foot.ini` |
| Ghostty | Linux and macOS | [common/ghostty/config.ghostty](common/ghostty/config.ghostty) → `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config.ghostty` |

- **Zsh and Oh My Zsh.** Install Oh My Zsh separately under `$HOME/.oh-my-zsh` or point `ZSH` to its installation before startup. The shared Zsh config enables the bundled `git` and `ssh-agent` plugins. Install `eza`, `zoxide`, `fzf`, `bat`, and `starship` for aliases, directory navigation, fuzzy finding with previews, and the prompt. Fuzzy finder shortcuts require a version that supports `fzf --zsh`. Put machine-specific exports, such as devkitPro paths, in `${ZDOTDIR:-$HOME}/.zshrc.local`, which loads before the final Zsh plugins. Validate with `zsh -n common/zsh/.zshrc` and open a new Zsh session.
  The installer adds `zsh-autosuggestions` and `zsh-syntax-highlighting` through pacman on Arch or Homebrew on macOS. For manual setup on those platforms, install the packages of the same names. The shared Zsh config loads their scripts from `/usr/share/zsh/plugins` on Arch or `$HOMEBREW_PREFIX/share` on macOS, after fzf and local settings, with syntax highlighting last. Open a new Zsh session to use them.
- **Starship.** Install Starship and select a Nerd Font in your terminal to render the prompt icons. If you use `STARSHIP_CONFIG`, install the file at that path. Validate with `STARSHIP_CONFIG="$PWD/common/starship/starship.toml" starship prompt` and open a new shell.
- **Foot.** Install Foot and JetBrainsMono Nerd Font. Validate with `foot --check-config --config linux/foot/foot.ini` and open a new Foot window.
- **Ghostty.** The installer links the config at the XDG destination above on both platforms. For manual setup, install Ghostty 1.2.3 or later and JetBrainsMono Nerd Font, back up any existing config, then copy or symlink the file. Ghostty on macOS also reads `$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty` after the XDG config, so settings there take precedence. If the app is installed in a custom location, set `GHOSTTY_BIN` to its bundled executable when running the installer. Validate from the checkout with `ghostty +validate-config --config-file="$PWD/common/ghostty/config.ghostty"` using the bundled executable on macOS if needed, then restart Ghostty to load the config.
  In a new Ghostty shell, interactive `ssh` automatically tries to install Ghostty's terminfo for the remote account and falls back to `xterm-256color` if installation fails. This uses [Ghostty's SSH shell integration](https://ghostty.org/docs/features/ssh#shell-integration).
