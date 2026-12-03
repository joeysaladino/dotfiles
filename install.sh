#!/usr/bin/env bash
set -euo pipefail

die() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

if [[ ${1:-} == --help ]]; then
  printf 'Usage: ./install.sh\nInstall dependencies and link dotfiles on Arch Linux or macOS.\n'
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
omz_dir="${ZSH:-$HOME/.oh-my-zsh}"
platform="$(uname -s)"

for path in "$zshrc" "$starship_config" "$foot_config" "$ghostty_config" "$omz_dir"; do
  [[ $path == /* ]] || die "Use absolute paths for config and Oh My Zsh locations: $path"
done

if [[ ! -r "$omz_dir/oh-my-zsh.sh" && ( -e "$omz_dir" || -L "$omz_dir" ) ]]; then
  die "Existing Oh My Zsh location has no readable oh-my-zsh.sh: $omz_dir"
fi

install_arch_packages() {
  local package
  local packages=(git zsh openssh eza zoxide fzf bat starship foot ghostty ttf-jetbrains-mono-nerd
    neovim curl gcc tree-sitter-cli ripgrep fd lazygit zsh-autosuggestions zsh-syntax-highlighting)
  local missing=()
  for package in "${packages[@]}"; do
    if ! pacman -Q "$package" >/dev/null 2>&1; then
      missing+=("$package")
    fi
  done
  if [[ -n ${missing[*]:-} ]]; then
    sudo pacman -S --needed "${missing[@]}"
  fi
}

install_mac_packages() {
  local installer package brew_env
  local packages=(eza zoxide fzf bat starship neovim tree-sitter-cli ripgrep fd lazygit
    zsh-autosuggestions zsh-syntax-highlighting)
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
  for package in "${packages[@]}"; do
    if ! brew list --formula "$package" >/dev/null 2>&1; then
      missing+=("$package")
    fi
  done
  if [[ -n ${missing[*]:-} ]]; then
    brew install "${missing[@]}"
  fi
  if ! brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
    brew install --cask font-jetbrains-mono-nerd-font
  fi
  if ! command -v "$ghostty_bin" >/dev/null && ! brew list --cask ghostty >/dev/null 2>&1; then
    brew install --cask ghostty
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
  done < /etc/shells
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
    install_mac_packages
    ;;
  *)
    die "Unsupported operating system: $platform"
    ;;
esac

if [[ ! -r "$omz_dir/oh-my-zsh.sh" ]]; then
  mkdir -p -- "$(dirname -- "$omz_dir")"
  git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$omz_dir"
fi
mkdir -p -m 700 -- "$HOME/.ssh"

zsh -n "$repo_dir/common/zsh/.zshrc"
STARSHIP_CONFIG="$repo_dir/common/starship/starship.toml" starship prompt >/dev/null
command -v "$ghostty_bin" >/dev/null || die 'Could not locate Ghostty. Set GHOSTTY_BIN to the Ghostty executable.'
"$ghostty_bin" +validate-config --config-file="$ghostty_source"
if [[ $platform == Linux ]]; then
  foot --check-config --config "$repo_dir/linux/foot/foot.ini"
fi

link_config "$repo_dir/common/zsh/.zshrc" "$zshrc"
link_config "$repo_dir/common/starship/starship.toml" "$starship_config"
link_config "$ghostty_source" "$ghostty_config"
install_lazyvim
if [[ $platform == Linux ]]; then
  link_config "$repo_dir/linux/foot/foot.ini" "$foot_config"
  set_linux_login_shell
fi

printf 'Open a new Zsh session to load the configuration.\n'
if [[ $platform == Darwin ]]; then
  printf 'Select JetBrainsMono Nerd Font in your terminal settings.\n'
fi
