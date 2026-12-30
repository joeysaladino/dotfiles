#!/usr/bin/env bash
set -euo pipefail

die() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

if [[ ${1:-} == --help ]]; then
  printf 'Usage: ./install.sh\nInstall selected components on Arch Linux or macOS.\nEdit install.conf or set DOTFILES_INSTALL_CONFIG to an alternate file.\n'
  exit 0
fi
[[ $# -eq 0 ]] || die 'Use --help for usage.'
[[ $EUID -ne 0 ]] || die 'Run as the account that will use the dotfiles. The installer calls sudo where needed.'

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
zshrc="${ZDOTDIR:-$HOME}/.zshrc"
starship_config="${STARSHIP_CONFIG:-$config_home/starship.toml}"
foot_config="$config_home/foot/foot.ini"
ghostty_config="$config_home/ghostty/config.ghostty"
ghostty_source="$repo_dir/common/ghostty/config.ghostty"
ghostty_bin="${GHOSTTY_BIN:-ghostty}"
kitty_config="$config_home/kitty/kitty.conf"
kitty_source="$repo_dir/common/kitty/kitty.conf"
kitty_terminfo_script="$repo_dir/common/kitty/install-terminfo.sh"
kitty_macos_source="$repo_dir/macos/kitty/kitty-macos.conf"
kitty_bin="${KITTY_BIN:-kitty}"
# WezTerm loads $HOME/.wezterm.lua in preference to the XDG location.
wezterm_config="$HOME/.wezterm.lua"
wezterm_source="$repo_dir/common/wezterm/wezterm.lua"
wezterm_bin="${WEZTERM_BIN:-wezterm}"
omz_dir="${ZSH:-$HOME/.oh-my-zsh}"
platform="$(uname -s)"

options_file="${DOTFILES_INSTALL_CONFIG:-$repo_dir/install.conf}"
manage_shell=false
manage_neovim=false
change_login_shell=false
linux_foot=false
linux_ghostty=false
linux_kitty=false
linux_wezterm=false
macos_ghostty=false
macos_kitty=false
macos_wezterm=false
[[ -r $options_file ]] || die "Could not read options file: $options_file"
options_line_number=0
while IFS= read -r options_line || [[ -n $options_line ]]; do
  options_line_number=$((options_line_number + 1))
  [[ $options_line =~ ^[[:space:]]*(#.*)?$ ]] && continue
  if [[ $options_line =~ ^[[:space:]]*([a-z_]+)[[:space:]]*=[[:space:]]*(true|false)[[:space:]]*(#.*)?$ ]]; then
    option_name=${BASH_REMATCH[1]}
    option_value=${BASH_REMATCH[2]}
    case "$option_name" in
    manage_shell | manage_neovim | change_login_shell | linux_foot | linux_ghostty | linux_kitty | linux_wezterm | macos_ghostty | macos_kitty | macos_wezterm)
      printf -v "$option_name" '%s' "$option_value"
      ;;
    *) die "Unknown option at $options_file:$options_line_number: $option_name" ;;
    esac
  else
    die "Expected option=true or option=false at $options_file:$options_line_number"
  fi
done <"$options_file"

manage_foot=false
manage_ghostty=false
manage_kitty=false
manage_wezterm=false
case "$platform" in
Linux)
  manage_foot=$linux_foot
  manage_ghostty=$linux_ghostty
  manage_kitty=$linux_kitty
  manage_wezterm=$linux_wezterm
  ;;
Darwin)
  manage_ghostty=$macos_ghostty
  manage_kitty=$macos_kitty
  manage_wezterm=$macos_wezterm
  ;;
*) die "Unsupported operating system: $platform" ;;
esac
printf 'Selected: shell=%s neovim=%s foot=%s ghostty=%s kitty=%s wezterm=%s\n' \
  "$manage_shell" "$manage_neovim" "$manage_foot" "$manage_ghostty" "$manage_kitty" "$manage_wezterm"
if ! $manage_shell && ! $manage_neovim && ! $manage_foot && ! $manage_ghostty && ! $manage_kitty && ! $manage_wezterm; then
  printf 'Nothing selected; no changes made.\n'
  exit 0
fi

config_paths=()
if $manage_shell; then
  config_paths+=("$zshrc" "$starship_config" "$omz_dir")
fi
if $manage_foot; then config_paths+=("$foot_config"); fi
if $manage_ghostty; then config_paths+=("$ghostty_config"); fi
if $manage_kitty; then config_paths+=("$kitty_config"); fi
if $manage_wezterm; then config_paths+=("$wezterm_config"); fi
for path in ${config_paths[@]+"${config_paths[@]}"}; do
  [[ $path == /* ]] || die "Use absolute paths for config and Oh My Zsh locations: $path"
done

if $manage_shell && [[ ! -r "$omz_dir/oh-my-zsh.sh" && (-e "$omz_dir" || -L "$omz_dir") ]]; then
  die "Existing Oh My Zsh location has no readable oh-my-zsh.sh: $omz_dir"
fi

install_arch_packages() {
  local package
  local packages=()
  if $manage_shell; then
    packages+=(git zsh openssh eza zoxide fzf bat starship zsh-autosuggestions zsh-syntax-highlighting)
  fi
  if $manage_neovim; then
    packages+=(git neovim curl gcc tree-sitter-cli ripgrep fd lazygit)
  fi
  if $manage_foot; then packages+=(foot); fi
  if $manage_ghostty; then packages+=(ghostty); fi
  if $manage_kitty; then packages+=(kitty); fi
  if $manage_wezterm; then packages+=(wezterm); fi
  if $manage_shell || $manage_neovim || $manage_foot || $manage_ghostty || $manage_kitty || $manage_wezterm; then
    packages+=(ttf-jetbrains-mono-nerd)
  fi
  local missing=()
  for package in ${packages[@]+"${packages[@]}"}; do
    if ! pacman -Q "$package" >/dev/null 2>&1; then
      missing+=("$package")
    fi
  done
  if [[ -n ${missing[*]:-} ]]; then
    sudo pacman -S --needed "${missing[@]}"
  fi
}

mac_jetbrains_nerd_font_present() {
  local font_file
  # Homebrew can collide with existing files even if macOS has disabled the faces.
  for font_file in "$HOME/Library/Fonts"/JetBrainsMono*NerdFont*-*.ttf \
                   /Library/Fonts/JetBrainsMono*NerdFont*-*.ttf; do
    if [[ -f $font_file || -L $font_file ]]; then return 0; fi
  done

  # Also detect registered fonts installed under different names or elsewhere.
  local font_families
  font_families="$(/usr/bin/osascript -l JavaScript -e '
    ObjC.import("AppKit");
    ObjC.deepUnwrap($.NSFontManager.sharedFontManager.availableFontFamilies).join("\n")
  ')" || return 1
  grep -Eiq '^JetBrainsMono(NL)? Nerd Font( Mono| Propo)?$' <<< "$font_families"
}

install_mac_packages() {
  local installer package brew_env
  local packages=()
  if $manage_shell; then
    packages+=(eza zoxide fzf bat starship zsh-autosuggestions zsh-syntax-highlighting)
  fi
  if $manage_neovim; then packages+=(neovim tree-sitter-cli ripgrep fd lazygit); fi
  local missing=()
  if ! command -v brew >/dev/null; then
    if [[ ! -x /opt/homebrew/bin/brew && ! -x /usr/local/bin/brew ]]; then
      installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      /bin/bash -c "$installer"
    fi
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
  fi
  command -v brew >/dev/null || die 'Could not locate Homebrew.'
  brew_env="$(brew shellenv bash)"
  eval "$brew_env"
  for package in ${packages[@]+"${packages[@]}"}; do
    if ! brew list --formula "$package" >/dev/null 2>&1; then
      missing+=("$package")
    fi
  done
  if [[ -n ${missing[*]:-} ]]; then
    brew install "${missing[@]}"
  fi
  if ! brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
    if mac_jetbrains_nerd_font_present; then
      printf 'Found existing JetBrainsMono Nerd Font files or faces. Skipping the Homebrew font cask.\n'
    else
      brew install --cask font-jetbrains-mono-nerd-font
    fi
  fi
  if $manage_ghostty && ! command -v "$ghostty_bin" >/dev/null; then
    # A cask can be recorded by Homebrew without a usable executable
    # (e.g. unlinked from /Applications); reinstall in that case.
    if brew list --cask ghostty >/dev/null 2>&1; then
      brew reinstall --cask ghostty
    else
      brew install --cask ghostty
    fi
  fi
  if $manage_kitty && ! command -v "$kitty_bin" >/dev/null; then
    if brew list --cask kitty >/dev/null 2>&1; then
      brew reinstall --cask kitty
    else
      brew install --cask kitty
    fi
  fi
  if $manage_wezterm && ! command -v "$wezterm_bin" >/dev/null; then
    if brew list --cask wezterm >/dev/null 2>&1; then
      brew reinstall --cask wezterm
    else
      brew install --cask wezterm
    fi
  fi
}

install_lazyvim() {
  local nvim_config
  nvim_config="$(NVIM_LOG_FILE=/dev/null nvim --clean --headless '+lua io.write(vim.fn.stdpath("config"))' +qa)"
  [[ $nvim_config == /* ]] || die 'Could not determine the Neovim config path.'

  if [[ -f "$nvim_config/lazyvim.json" ]] ||
    { [[ -f "$nvim_config/lua/config/lazy.lua" ]] &&
      grep -Fq 'LazyVim/LazyVim' "$nvim_config/lua/config/lazy.lua"; }; then
    printf 'LazyVim is already configured at %s\n' "$nvim_config"
  elif [[ -e "$nvim_config" || -L "$nvim_config" ]]; then
    printf 'Skipped LazyVim because a Neovim config already exists at %s\n' "$nvim_config"
  else
    mkdir -p -- "$(dirname -- "$nvim_config")"
    git clone --depth 1 https://github.com/LazyVim/starter.git "$nvim_config"
    rm -rf -- "$nvim_config/.git"
    printf 'Installed the LazyVim starter at %s. Open nvim to install its plugins.\n' "$nvim_config"
  fi
}

link_config() {
  local source_file=$1 target_file=$2 backup_dir=''
  if [[ "$target_file" -ef "$source_file" ]]; then
    printf 'Already installed: %s\n' "$target_file"
    return
  fi
  [[ ! -d "$target_file" || -L "$target_file" ]] || die "Expected a config file, found a directory: $target_file"
  mkdir -p -- "$(dirname -- "$target_file")"
  if [[ -e "$target_file" || -L "$target_file" ]]; then
    backup_dir="$(mktemp -d "${target_file}.backup.XXXXXXXX")"
    mv -- "$target_file" "$backup_dir/"
    printf 'Backed up %s to %s/\n' "$target_file" "$backup_dir"
  fi
  if ! ln -s -- "$source_file" "$target_file"; then
    if [[ -n $backup_dir && ! -e "$target_file" && ! -L "$target_file" ]]; then
      mv -- "$backup_dir/${target_file##*/}" "$target_file"
      rmdir -- "$backup_dir"
    fi
    die "Could not link $target_file"
  fi
  printf 'Linked %s\n' "$target_file"
}

set_linux_login_shell() {
  local account current_shell zsh_path
  account="$(getent passwd "$EUID")" || die 'Could not determine the current account login shell.'
  current_shell="${account##*:}"
  if [[ ${current_shell##*/} == zsh && -x $current_shell ]]; then
    printf 'Zsh is already your login shell.\n'
    return
  fi

  while IFS= read -r zsh_path; do
    if [[ $zsh_path == /*/zsh && -x $zsh_path ]]; then
      chsh -s "$zsh_path" || die "Could not set your login shell to $zsh_path."
      printf 'Set your login shell to %s. Log out and back in to use it by default.\n' "$zsh_path"
      return
    fi
  done </etc/shells
  die 'No executable Zsh login shell was found in /etc/shells.'
}

case "$platform" in
Linux)
  command -v pacman >/dev/null || die 'Automatic Linux installation requires an Arch-based distribution with pacman.'
  install_arch_packages
  ;;
Darwin)
  if [[ -z ${GHOSTTY_BIN:-} ]] && ! command -v ghostty >/dev/null; then
    ghostty_bin=/Applications/Ghostty.app/Contents/MacOS/ghostty
  fi
  if [[ -z ${KITTY_BIN:-} ]] && ! command -v kitty >/dev/null; then
    kitty_bin=/Applications/kitty.app/Contents/MacOS/kitty
  fi
  if [[ -z ${WEZTERM_BIN:-} ]] && ! command -v wezterm >/dev/null; then
    wezterm_bin=/Applications/WezTerm.app/Contents/MacOS/wezterm
  fi
  install_mac_packages
  ;;
*)
  die "Unsupported operating system: $platform"
  ;;
esac

if $manage_shell; then
  if [[ ! -r "$omz_dir/oh-my-zsh.sh" ]]; then
    mkdir -p -- "$(dirname -- "$omz_dir")"
    git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$omz_dir"
  fi
  mkdir -p -m 700 -- "$HOME/.ssh"

  zsh -n "$repo_dir/common/zsh/.zshrc"
  STARSHIP_CONFIG="$repo_dir/common/starship/starship.toml" starship prompt >/dev/null
fi
if $manage_ghostty; then
  command -v "$ghostty_bin" >/dev/null || die 'Could not locate Ghostty. Set GHOSTTY_BIN to the Ghostty executable.'
  "$ghostty_bin" +validate-config --config-file="$ghostty_source"
fi
if $manage_kitty; then
  command -v "$kitty_bin" >/dev/null || die 'Could not locate Kitty. Set KITTY_BIN to the Kitty executable.'
  kitty_sources=("$kitty_source")
  if [[ $platform == Darwin ]]; then kitty_sources+=("$kitty_macos_source"); fi
  # Use Kitty's own parser without opening a window or reading the user's config.
  "$kitty_bin" +runpy '
import sys
from kitty.config import load_config
errors = []
options = load_config(*sys.argv[1:], accumulate_bad_lines=errors)
for error in errors:
    print(error, file=sys.stderr)
sys.exit(1 if errors or options.config_paths != tuple(sys.argv[1:]) else 0)
' "${kitty_sources[@]}"
  # The terminfo helper is run manually against remote hosts, not linked.
  bash -n "$kitty_terminfo_script"
fi
if $manage_wezterm; then
  command -v "$wezterm_bin" >/dev/null || die 'Could not locate WezTerm. Set WEZTERM_BIN to the WezTerm executable.'
  # ls-fonts reports config errors on stderr but still exits 0, so check it.
  wezterm_stderr="$(mktemp)"
  if ! "$wezterm_bin" --config-file="$wezterm_source" ls-fonts >/dev/null 2>"$wezterm_stderr"; then
    rm -f -- "$wezterm_stderr"
    die 'WezTerm config validation failed.'
  fi
  if grep -q 'ERROR' "$wezterm_stderr"; then
    cat "$wezterm_stderr" >&2
    rm -f -- "$wezterm_stderr"
    die 'WezTerm config validation failed.'
  fi
  rm -f -- "$wezterm_stderr"
fi
if $manage_foot; then
  foot --check-config --config "$repo_dir/linux/foot/foot.ini"
fi

if $manage_shell; then
  link_config "$repo_dir/common/zsh/.zshrc" "$zshrc"
  link_config "$repo_dir/common/starship/starship.toml" "$starship_config"
fi
if $manage_ghostty; then link_config "$ghostty_source" "$ghostty_config"; fi
if $manage_kitty; then
  if [[ $platform == Darwin ]]; then
    link_config "$kitty_macos_source" "${kitty_config%/*}/kitty-macos.conf"
  fi
  link_config "$kitty_source" "$kitty_config"
fi
if $manage_wezterm; then
  # Drop a stale XDG link left by earlier versions of this installer.
  if [[ -L "$config_home/wezterm/wezterm.lua" && "$config_home/wezterm/wezterm.lua" -ef "$wezterm_source" ]]; then
    rm -- "$config_home/wezterm/wezterm.lua"
  fi
  link_config "$wezterm_source" "$wezterm_config"
fi
if $manage_neovim; then install_lazyvim; fi
if $manage_foot; then
  link_config "$repo_dir/linux/foot/foot.ini" "$foot_config"
fi
if [[ $platform == Linux ]] && $manage_shell && $change_login_shell; then
  set_linux_login_shell
fi

if $manage_shell; then printf 'Open a new Zsh session to load the configuration.\n'; fi
if [[ $platform == Darwin ]] && $manage_shell; then
  printf 'Select JetBrainsMono Nerd Font in your terminal settings.\n'
fi
