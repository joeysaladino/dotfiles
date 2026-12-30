# dotfiles

Configuration for Linux and macOS. Each tracked configuration belongs under one of these directories.

| Directory | Where it applies |
| --- | --- |
| `common/<tool>/` | Linux and macOS |
| `linux/<tool>/` | Linux only |
| `macos/<tool>/` | macOS only |

Check [AGENTS.md](AGENTS.md) for maintenance instructions.

## Installation

Edit [install.conf](install.conf) to select the components you want, then run from a checkout you intend to keep:

```sh
./install.sh
```

Automatic installation supports Arch Linux and macOS. Run it as your regular user. On Arch it uses `sudo pacman` for missing packages, including the selected terminals and JetBrainsMono Nerd Font. Start with an up-to-date Arch system. On macOS it uses Homebrew for the selected terminals, tools, and font, and starts the official Homebrew installer if needed. The Ghostty cask requires macOS 13 or later. Package setup may ask for a password or confirmation.

On macOS, the installer skips the font cask when Homebrew already manages it, when macOS lists a JetBrainsMono Nerd Font family, or when matching Nerd Font files exist in `$HOME/Library/Fonts` or `/Library/Fonts`. If you installed only some variants manually, use Font Book to add or enable the family your terminal needs.

For enabled components, the installer installs dependencies, validates the configs, and creates absolute symlinks to this checkout. Existing files or links at a destination are moved into adjacent `*.backup.*` directories. Rerunning skips already installed dependencies and links. Review any backed-up shell config for machine-specific settings you want to move into `.zshrc.local`.

With `manage_neovim=true`, the installer installs Neovim and LazyVim dependencies. It adds the [LazyVim starter](https://www.lazyvim.org/installation) only when Neovim's config path is unused. This is usually `${XDG_CONFIG_HOME:-$HOME/.config}/nvim`, and Neovim honors `NVIM_APPNAME` for alternate profiles. Existing Neovim configs are preserved. Launch `nvim` to download the starter's plugins, then run `:LazyHealth`.

On Linux, with `manage_shell=true` and `change_login_shell=true`, the installer sets Zsh as your account's login shell if needed. The change may prompt for your password and takes effect after you log out and back in. On macOS, open a Zsh session and select JetBrainsMono Nerd Font in your terminal profile. For other Linux distributions, install the dependencies with your package manager and use the destinations below to copy or link the configs after backing up existing files.

## Installer options

[install.conf](install.conf) stays in the checkout; it is not deployed to your home directory. It accepts `key=true` or `key=false`, blank lines, and `#` comments. Unknown keys and invalid values stop installation before any changes. Omitted options default to `false`.

| Option | What it manages | Default |
| --- | --- | --- |
| `manage_shell` | Zsh, Oh My Zsh, Starship, shell tools/plugins, and SSH directory setup | `true` |
| `manage_neovim` | Neovim, LazyVim starter, and editor dependencies | `true` |
| `change_login_shell` | Linux login-shell change, when shell management is enabled | `true` |
| `linux_foot` | Foot package and config on Linux | `false` |
| `linux_ghostty` | Ghostty package and config on Linux | `false` |
| `linux_kitty` | Kitty package and config on Linux | `true` |
| `linux_wezterm` | WezTerm package and config on Linux | `false` |
| `macos_ghostty` | Ghostty app and config on macOS | `true` |
| `macos_kitty` | Kitty app and config on macOS | `false` |
| `macos_wezterm` | WezTerm app and config on macOS | `false` |

The defaults select Kitty on Linux and Ghostty on macOS. Enable multiple terminals to compare them, or disable all terminal options to use your existing terminal. Disabled components are skipped for package installation, validation, and linking; existing packages and configs remain in place. The Nerd Font is installed whenever any component is enabled. With everything disabled for the current OS, the installer exits without changes.

For private machine preferences, keep an alternate options file outside the checkout and pass its absolute path:

```sh
DOTFILES_INSTALL_CONFIG="$HOME/.config/dotfiles/install.conf" ./install.sh
```

Copy `install.conf` there first and edit it. The alternate file replaces the repository options; it is parsed as data, not executed as shell code. Validate installer syntax with `bash -n install.sh`. Run `./install.sh --help` for usage. Only run the installer when ready to apply the selected components.

## Before publishing

Review staged files and the history of every branch and tag you intend to publish. Git history can retain removed configs and expose author and committer email addresses. Review those addresses for public release and use a public-safe commit email for future commits. Run a secret scanner against both the files and the history, then review for machine-specific paths and other private details that scanners can miss.

## Included configurations

| Tool | Supported platforms | Destination |
| --- | --- | --- |
| Zsh and Oh My Zsh | Linux and macOS | [common/zsh/.zshrc](common/zsh/.zshrc) → `${ZDOTDIR:-$HOME}/.zshrc` |
| Starship | Linux and macOS | [common/starship/starship.toml](common/starship/starship.toml) → `${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml` |
| Foot | Linux with Wayland | [linux/foot/foot.ini](linux/foot/foot.ini) → `${XDG_CONFIG_HOME:-$HOME/.config}/foot/foot.ini` |
| Ghostty | Linux and macOS | [common/ghostty/config.ghostty](common/ghostty/config.ghostty) → `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config.ghostty` |
| Kitty | Linux and macOS | [common/kitty/kitty.conf](common/kitty/kitty.conf) → `${XDG_CONFIG_HOME:-$HOME/.config}/kitty/kitty.conf` |
| Kitty shortcuts | macOS | [macos/kitty/kitty-macos.conf](macos/kitty/kitty-macos.conf) → `${XDG_CONFIG_HOME:-$HOME/.config}/kitty/kitty-macos.conf` |
| Kitty terminfo helper | Linux and macOS | [common/kitty/install-terminfo.sh](common/kitty/install-terminfo.sh) → run from the checkout against remote hosts (not linked) |
| WezTerm | Linux and macOS | [common/wezterm/wezterm.lua](common/wezterm/wezterm.lua) → `$HOME/.wezterm.lua` |

- **Zsh and Oh My Zsh.** Install Oh My Zsh separately under `$HOME/.oh-my-zsh` or point `ZSH` to its installation before startup. The shared Zsh config enables the bundled `git` and `ssh-agent` plugins. Install `eza`, `zoxide`, `fzf`, `bat`, and `starship` for aliases, directory navigation, fuzzy finding with previews, and the prompt. Fuzzy finder shortcuts require a version that supports `fzf --zsh`. Put machine-specific exports, such as devkitPro paths, in `${ZDOTDIR:-$HOME}/.zshrc.local`, which loads before the final Zsh plugins. Validate with `zsh -n common/zsh/.zshrc` and open a new Zsh session.
  The installer adds `zsh-autosuggestions` and `zsh-syntax-highlighting` through pacman on Arch or Homebrew on macOS. For manual setup on those platforms, install the packages of the same names. The shared Zsh config loads their scripts from `/usr/share/zsh/plugins` on Arch or `$HOMEBREW_PREFIX/share` on macOS, after fzf and local settings, with syntax highlighting last. Open a new Zsh session to use them.
  Oh My Zsh's Up/Down widgets move through actual newlines in the current editing buffer. The shared config also enables `edit-buffer` for `up-line-or-beginning-search`: at a continuation prompt, Up brings earlier lines of the unfinished command back into the editor so they can be edited together. History prefix search remains available at the buffer boundary, and `Ctrl+R` still searches history. This setting loads before `.zshrc.local`, so local preferences can override it. Open a new shell to apply. A long command that merely wraps on screen is a single logical line to these widgets. See [Zsh's contributed line-editor widgets](https://zsh.sourceforge.io/Doc/Release/User-Contributions.html#ZLE-Functions).
  The shared config defines these aliases when the corresponding CLI is on `PATH`. The Compose aliases use the Docker Compose plugin. Override aliases or remove them with `unalias` in `${ZDOTDIR:-$HOME}/.zshrc.local`.

  | CLI | Aliases |
  | --- | --- |
  | Kubernetes | `k` runs kubectl, `kg` gets resources, `kgp` lists pods, `kgpa` lists pods across namespaces, `kgd` lists deployments, `kgs` lists services, `kgn` lists nodes, `kd` describes resources, `kl` shows logs, `klf` follows logs, `kex` runs an interactive command, `kctx` switches context, and `kctxs` lists contexts. |
  | Docker | `dk` runs Docker, `dps` lists running containers, `dpsa` lists all containers, `di` lists images, `dlogs` shows logs, `dlogf` follows logs, and `dex` runs an interactive command. |
  | Docker Compose | `dco` runs Docker Compose, `dcps` lists services, `dcl` follows service logs, and `dcup` starts services in detached mode. |

- **Starship.** Install Starship and select a Nerd Font in your terminal to render the prompt icons. If you use `STARSHIP_CONFIG`, install the file at that path. Validate the two prompt formats with `STARSHIP_CONFIG="$PWD/common/starship/starship.toml" starship prompt` and `STARSHIP_CONFIG="$PWD/common/starship/starship.toml" starship prompt --right`, then open a new Zsh session.
  The top row shows the full directory path and Git on the left, with Go, Python, Docker context, and command duration on the right when applicable. Starship uses `~` for the home directory and highlights the Git repository root in the path.
  The Zsh line editor shows the Kubernetes context and namespace on the input row when it sees a matching command, including after a pipe or command separator. It recognizes common command prefixes such as `command` and `sudo` without options. Type `kubectl get pods` without submitting it, then clear the line to check the behavior. The segment shows the current kubeconfig defaults. Per-command flags and environment assignments can override those defaults when the command runs.
  Aliases that directly expand to a detected command, including the bundled kubectl aliases, also show the context. To replace the detected command list, put a line such as `zstyle ':dotfiles:starship:kubernetes' commands kubectl helm kubectx kubens oc k9s` in `${ZDOTDIR:-$HOME}/.zshrc.local`. The exact context names `dev` and `development` use muted text, and `prod` and `production` use pink.
  The transient prompt is enabled by default. Submitting a command leaves only `❯` and the command in scrollback. To keep the full prompt in scrollback, put `zstyle ':dotfiles:starship' transient-prompt no` in `${ZDOTDIR:-$HOME}/.zshrc.local` and open a new Zsh session. Remove that line or set the style to `yes` to restore the default.
- **Foot.** Install Foot and JetBrainsMono Nerd Font. Validate with `foot --check-config --config linux/foot/foot.ini` and open a new Foot window.
- **Ghostty.** When enabled, the installer links the config at the XDG destination above on both platforms. For manual setup, install Ghostty 1.2.3 or later and JetBrainsMono Nerd Font, back up any existing config, then copy or symlink the file. Ghostty on macOS also reads `$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty` after the XDG config, so settings there take precedence. If the app is installed in a custom location, set `GHOSTTY_BIN` to its bundled executable when running the installer. Validate from the checkout with `ghostty +validate-config --config-file="$PWD/common/ghostty/config.ghostty"` using the bundled executable on macOS if needed, then restart Ghostty to load the config.
  In a new Ghostty shell, interactive `ssh` automatically tries to install Ghostty's terminfo for the remote account and falls back to `xterm-256color` if installation fails. This uses [Ghostty's SSH shell integration](https://ghostty.org/docs/features/ssh#shell-integration).
  The config includes commented font-weight experiments. `font-thicken` and `font-thicken-strength` only affect macOS. On Linux, try uncommenting `font-style = Medium` (or use `SemiBold` for more weight), after checking the faces with `ghostty +list-fonts`. This selects a heavier face on either OS; it does not change rasterizer stroke thickness. The `font-variation = wght=450` example requires switching to a variable font; the configured patched Nerd Font is not variable. See [Ghostty's font reference](https://ghostty.org/docs/config/reference#font-thicken) and [discussion #5948](https://github.com/ghostty-org/ghostty/discussions/5948).
- **Kitty.** Install Kitty and the `JetBrainsMono Nerd Font Mono` family on Linux or macOS. When enabled, the installer links the applicable files at the XDG destinations above, backing up existing files. For manual setup, back up the destinations and copy or symlink the applicable files. On macOS, Kitty loads `kitty-macos.conf` after the shared tab and line-editing bindings through the `KITTY_OS` include. Kitty defaults to the Catppuccin Mocha palette and uses a 14-point font, 90% opacity, disabled blur, a blinking beam cursor, and mouse hiding while typing. Transparency requires compositor support on Linux. If Kitty is installed in a custom location, set `KITTY_BIN` to its executable for the installer. On macOS the installer also checks the standard app bundle.
  On macOS, Kitty can fall back to Menlo when Core Text lacks the monospace trait for the standard `JetBrainsMono Nerd Font` family. The `Mono` variant has that trait. After restarting Kitty, use `Option+Command+,` to check the selected font faces.
  Kitty's shell integration is enabled. For remote terminfo and shell setup, use `kitten ssh <host>` rather than relying on Ghostty's automatic SSH integration. It copies the `xterm-kitty` terminfo to the remote account and enables shell integration there. See [Kitty's SSH kitten](https://sw.kovidgoyal.net/kitty/kittens/ssh/).
  Plain `ssh` does neither, so on a host without `xterm-kitty` terminfo the remote reports an unknown terminal type and pagers such as `less` (used by `systemctl status`) warn that the terminal is not fully functional, while `clear` and line editing degrade. Install the terminfo once per remote account from a local Kitty window with [common/kitty/install-terminfo.sh](common/kitty/install-terminfo.sh) (needs `infocmp`/`ssh` locally and `tic` remotely; it installs into `~/.terminfo` only, with no sudo):

  ```sh
  ./common/kitty/install-terminfo.sh user@host
  ```

  On a host where you have root access, installing the distribution's `kitty-terminfo` package system-wide is preferable, since a per-account install does not cover `sudo`/root. As a last resort, the shared Zsh config downgrades `TERM` to `xterm-256color` when `xterm-kitty` terminfo is missing, so sessions stay usable without kitty-specific features. That fallback only applies to shells using this `.zshrc`.
  `Ctrl+Shift+T` uses `launch --cwd=root`, so a new tab from a `kitten ssh` window opens locally in the directory where the original shell was started, instead of reconnecting. If Kitty itself was started directly with `kitten ssh` as its initial command, the root process is that SSH session, so start SSH from a local shell for this behavior.
  Pasting uses `paste_actions quote-urls-at-prompt,replace-dangerous-control-codes,confirm-if-large`: dangerous control codes are stripped silently and only pastes over 16 KiB confirm, instead of the default `confirm` prompt for multiline/control-code pastes. Multiline pastes then rely on bracketed paste from the remote shell, which `kitten ssh` and shell integration provide; over plain `ssh` without it, pasted newlines can execute line by line. See [Kitty's `paste_actions` documentation](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.paste_actions).
  New Kitty instances start at 1000×600 pixels, matching Foot's configured size. `remember_window_size no` makes this size take precedence over the previous instance's saved size; your window manager may still control placement and sizing. Restart Kitty to apply the initial-size settings.
  The tab bar appears at the top when two or more tabs are open, with numbered titles, slanted separators, and a lavender active tab.

  | Shortcut | Action |
  | --- | --- |
  | `Ctrl+Shift+T` / `Ctrl+Shift+W` | Create a local tab in the original (root) process's directory, even from a `kitten ssh` window / close a tab (including all its splits) |
  | `Alt+1` … `Alt+8` (Linux) | Select tab 1 … 8 |
  | `Alt+9` (Linux) | Select the last tab |
  | `Command+1` … `Command+9` (macOS) | Select tab 1 … 9 |
  | `Alt+Left` / `Alt+Right` (Linux), `Command+Left` / `Command+Right` (macOS) | Move to the start / end of the input line |
  | `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab |
  | `Ctrl+Shift+Right` / `Ctrl+Shift+Left` | Next / previous tab |
  | `Ctrl+PageDown` / `Ctrl+PageUp` | Next / previous tab |
  | `Ctrl+Shift+PageDown` / `Ctrl+Shift+PageUp` | Move tab right / left |
  | `Ctrl+Shift+N` | New OS window |
  | `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / paste |
  | `Ctrl++` / `Ctrl+-` / `Ctrl+0` | Increase / decrease / reset font size in the current OS window |
  | `Ctrl+Enter` | Toggle fullscreen |
  | `Ctrl+Shift+,` | Reload config |

  On macOS, Command+number selects a tab instead of a split. Kitty clamps out-of-range tab numbers to the last tab, which is how Linux's `Alt+9` jumps to the last tab. The line-editing shortcuts send `Ctrl+A` and `Ctrl+E`, which Zsh and Bash use for line movement in Emacs editing mode. These keys replace the usual Alt+arrow behavior in Kitty on Linux. See [Kitty's tab settings and bindings](https://sw.kovidgoyal.net/kitty/conf/#tab-bar).

  Open links with Command+click on macOS or Ctrl+click on Linux. Add Shift when an application captures the mouse. Holding the same modifier while hovering over a labeled terminal hyperlink previews its destination. Double-click selection keeps common path and URL punctuation together. Normal selections trim trailing spaces when copied, and rectangular selections preserve them. See [Kitty's mouse settings](https://sw.kovidgoyal.net/kitty/conf/#mouse).

  Validate without opening a window using Kitty's parser (use the bundled executable on macOS if needed):

  ```sh
  kitty +runpy 'import sys; from kitty.config import load_config; errors = []; options = load_config(sys.argv[1], accumulate_bad_lines=errors); print(*errors, sep="\n"); sys.exit(1 if errors or not options.config_paths else 0)' "${XDG_CONFIG_HOME:-$HOME/.config}/kitty/kitty.conf"
  ```

  Restart Kitty to apply all settings, or use `Ctrl+Shift+F5` (`Control+Command+,` on macOS) to reload reloadable settings. Review effective settings with `Ctrl+Shift+F6` (`Option+Command+,` on macOS).

- **WezTerm.** Install WezTerm and the `JetBrainsMono Nerd Font Mono` family on Linux or macOS. When enabled, the installer links the config at `$HOME/.wezterm.lua`, backing up existing files. For manual setup, back up the destination and copy or symlink the file. WezTerm loads `$HOME/.wezterm.lua` in preference to the XDG location, so an older `${XDG_CONFIG_HOME:-$HOME/.config}/wezterm/wezterm.lua` would be ignored. If WezTerm is installed in a custom location, set `WEZTERM_BIN` to its executable for the installer. On macOS the installer also checks the standard app bundle. Validate from the checkout with `wezterm --config-file="$PWD/common/wezterm/wezterm.lua" ls-fonts` (use the bundled executable on macOS if needed), then restart WezTerm.
  The single Lua config mirrors the Kitty setup: 14-point JetBrainsMono Nerd Font Mono, 90% opacity, a blinking bar cursor, a top tab bar shown only with two or more tabs, WezTerm's built-in `Tokyo Night Moon` color scheme (change the `config.color_scheme` line to switch themes), and the same tab, line-editing, font-size, and reload shortcuts (Command instead of Alt for numbers and line editing on macOS). Only the tab-bar colors are hardcoded, to keep the lavender active tab from the Kitty setup. WezTerm has no slanted powerline tab separators, so the fancy tab bar is used instead. `Ctrl+Shift+T` always opens a local tab in the home directory, even from an SSH pane, using `SpawnCommandInNewTab` with the local domain instead of `SpawnTab`, which would inherit the SSH pane's working directory. Unlike Kitty's `--cwd=root`, the new tab does not remember the directory WezTerm was started from.
  The config sets `term = "xterm-256color"` explicitly. Plain `ssh` to hosts without WezTerm terminfo then works without any per-host install, at the cost of WezTerm-specific features such as styled underlines. Zsh shell integration is enabled. WezTerm uses bracketed paste, so no paste confirmation setting is needed. See [WezTerm's configuration files](https://wezterm.org/config/files.html), [`term`](https://wezterm.org/config/lua/config/term.html), and [key assignments](https://wezterm.org/config/lua/keyassignment/index.html).
  For machine-specific tweaks that should not be tracked in git, create `$HOME/.wezterm.local.lua` returning a table of overrides, e.g. `return { font_size = 16, color_scheme = 'Catppuccin Mocha' }`. The shared config loads it last when present and applies its values wholesale, so nested tables such as `colors` or `keys` replace the shared ones entirely. This is the equivalent of Kitty's `kitty-macos.conf` include, except it is loaded from the home directory instead of the config directory.

### Switching Kitty themes

Run Kitty's theme picker from a Kitty window on Linux or macOS. It downloads the [Kitty theme catalog](https://github.com/kovidgoyal/kitty-themes), which was originally imported from [dexpota/kitty-themes](https://github.com/dexpota/kitty-themes). Use a Kitty version whose bundled `kitten themes --help` lists `--config-file-name`. On macOS, the standard app bundle also provides `/Applications/kitty.app/Contents/MacOS/kitten`.

```sh
kitten themes --config-file-name=themes.conf
```

Search by name to preview a theme, then select it to apply it. To switch directly, pass the catalog name.

```sh
kitten themes --config-file-name=themes.conf "Tokyo Night Storm"
```

| Family | Catalog names |
| --- | --- |
| Catppuccin | `Catppuccin-Mocha`, `Catppuccin-Macchiato`, `Catppuccin-Frappe`, `Catppuccin-Latte` |
| Afterglow | `Afterglow`, `Relaxed Afterglow` |
| Monokai | `Monokai`, `Monokai Classic`, `Monokai Soda`, `Dimmed Monokai` |
| Tokyo Night | `Tokyo Night`, `Tokyo Night Storm`, `Tokyo Night Moon`, `Tokyo Night Day` |

Keep `--config-file-name=themes.conf` in the command so the picker writes `themes.conf` and `current-theme.conf` in the local Kitty config directory, normally `${XDG_CONFIG_HOME:-$HOME/.config}/kitty` or `$KITTY_CONFIG_DIRECTORY` if set. The shared `kitty.conf` loads its Catppuccin Mocha defaults first, then the local theme. Move `themes.conf` aside and reload Kitty to restore the repository palette. See [Kitty's theme picker documentation](https://sw.kovidgoyal.net/kitty/kittens/themes/) for reload options.

Running bare `kitten themes` adds a second theme include through the `kitty.conf` symlink. Use the command above to keep the include in `themes.conf`.
