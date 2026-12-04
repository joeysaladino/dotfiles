# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Discover Homebrew tools in a fresh macOS shell.
if [[ $OSTYPE == darwin* ]] && (( ! $+commands[brew] )); then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv zsh)"
  fi
fi

# Path to your Oh My Zsh installation.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="robbyrussell"
ZSH_THEME=""

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change the frequency the auto-updater is run (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line to set how old an update must be before it's applied, manually or via the auto-updater (in days).
# zstyle ':omz:update' cooldown 10

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

zstyle :omz:plugins:ssh-agent quiet yes
zstyle :omz:plugins:ssh-agent honor-existing yes
zstyle :omz:plugins:ssh-agent lazy yes

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git ssh-agent)

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# Better command line tools
if (( $+commands[eza] )); then
  alias ls='eza --icons'
  alias ll='eza -lah --icons --git'
  alias lt='eza --tree --icons --level=2'
fi

# Alias paru to yay
if (( $+commands[paru] )); then
  alias yay='paru'
fi

# Smart directory navigation
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# Catppuccin Mocha fuzzy finder
export FZF_DEFAULT_OPTS="
  --height=70%
  --layout=reverse
  --border=rounded
  --info=inline
  --color=bg+:#313244,bg:#1e1e2e
  --color=fg:#cdd6f4,fg+:#cdd6f4
  --color=hl:#f38ba8,hl+:#f38ba8
  --color=prompt:#cba6f7,pointer:#f5e0dc
  --color=marker:#a6e3a1,border:#6c7086
"

# Rich file previews
if (( $+commands[eza] && $+commands[bat] )); then
  export FZF_CTRL_T_OPTS="
    --preview 'if [ -d {} ]; then eza --tree --level=2 --color=always {} | head -100; else bat --color=always --style=numbers --line-range=:200 {}; fi'
    --preview-window=right:55%:wrap
  "
fi

# Enable fuzzy finder shortcuts when the installed fzf supports shell integration.
if (( $+commands[fzf] )) && fzf_init="$(fzf --zsh 2>/dev/null)"; then
  eval "$fzf_init"
fi
unset fzf_init

# Starship prompt
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# User configuration

# Let Up bring earlier continuation lines back into the editable command buffer.
# Oh My Zsh's arrow widgets already navigate embedded newlines within that buffer.
# Keep this before .zshrc.local so local preferences can override it.
zstyle ':zle:up-line-or-beginning-search' edit-buffer yes

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#
# Keep machine-specific settings in a local file.
if [[ -r "${ZDOTDIR:-$HOME}/.zshrc.local" ]]; then
  source "${ZDOTDIR:-$HOME}/.zshrc.local"
fi

# Load packaged plugins after fzf and local keybindings, with highlighting last.
zsh_plugin_dir=/usr/share/zsh/plugins
if [[ $OSTYPE == darwin* && -n ${HOMEBREW_PREFIX:-} ]]; then
  zsh_plugin_dir="$HOMEBREW_PREFIX/share"
fi
for zsh_plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  zsh_plugin_file="$zsh_plugin_dir/$zsh_plugin/$zsh_plugin.zsh"
  if [[ -r $zsh_plugin_file ]]; then
    source "$zsh_plugin_file"
  fi
done
unset zsh_plugin_dir zsh_plugin zsh_plugin_file
