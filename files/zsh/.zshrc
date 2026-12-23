# Syntax highlighting autosuggestions.
source "$HOME/.guix-home/profile/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
source "$HOME/.guix-home/profile/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"

autoload -Uz compinit && compinit
# Keybinds
bindkey -v

# Search history with arrow keys
# From https://coderwall.com/p/jpj_6q/zsh-better-history-searching-with-arrow-keys
autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search # Up
bindkey "^[[B" down-line-or-beginning-search # Down

autoload -U promptinit && promptinit
setopt PROMPT_SUBST
psvar[1]="$SSH_CONNECTION"
psvar[2]="$GUIX_ENVIRONMENT"
PROMPT='⎣%F{blue}%n%f%1(V.%F{yellow}@%f.@)%2(V.%F{green}%m%f.%m) %B%F{240}%2c%f%b%F{white}⎦ '

autoload -Uz vcs_info
# %c => stagedstr
# %u => unstagedstr
# %b => branch
zstyle ':vcs_info:*' enable git svn
zstyle ':vcs_info:git:*' formats '%F{242}%f %F{242}%u%c%b%f'
zstyle ':vcs_info:git:*' actionformats '%F{red}%f %F{242}%u%c%b%f'
zstyle ':vcs_info:git:*' stagedstr '%F{yellow}'
zstyle ':vcs_info:git:*' unstagedstr '%F{red}'
zstyle ':vcs_info:*' check-for-changes true
precmd_vcs_info() { vcs_info }
precmd_functions+=( precmd_vcs_info )
RPROMPT='${vcs_info_msg_0_} %(?.%F{green}✓%f.%F{red}%?%f)'

setopt HIST_IGNORE_DUPS
# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000

# End of lines configured by zsh-newuser-install
# The following lines were added by compinstall
zstyle :compinstall filename '$ZDOTDIR/.zshrc'

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
# setopt MENU_COMPLETE

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main pattern)
ZSH_HIGHLIGHT_PATTERNS+=('error' 'fg=red,bold')

# zstyle ':completion:*:*:git:*' script \
  # /run/current-system/profile/share/bash-completion/completions/git

# Completion files: Use XDG dirs
# [ -d "$XDG_CACHE_HOME"/zsh ] || mkdir -p "$XDG_CACHE_HOME"/zsh
# zstyle ':completion:*' cache-path "$XDG_CACHE_HOME"/zsh/zcompcache
# compinit -d "$XDG_CACHE_HOME"/zsh/zcompdump-$ZSH_VERSION

# Configure pinentry to use the correct TTY
# gpg-connect-agent updatestartuptty /bye >/dev/null

# stuff for emacs-vterm
if [[ "$INSIDE_EMACS" = 'vterm' ]]
then
    alias clear='vterm_printf "51;Evterm-clear-scrollback";tput clear'

    function vterm_printf(){
        if [ -n "$TMUX" ]; then
            # tell tmux to pass the escape sequences through
            # (Source: http://permalink.gmane.org/gmane.comp.terminal-emulators.tmux.user/1324)
            printf "\ePtmux;\e\e]%s\007\e\\" "$1"
        elif [ "${TERM%%-*}" = "screen" ]; then
            # GNU screen (screen, screen-256color, screen-256color-bce)
            printf "\eP\e]%s\007\e\\" "$1"
        else
            printf "\e]%s\e\\" "$1"
        fi
    }

    function vterm_cmd() {
        local vterm_elisp
        vterm_elisp=""
        while [ $# -gt 0 ]; do
            vterm_elisp="$vterm_elisp""$(printf '"%s" ' "$(printf "%s" "$1" | sed -e 's|\\|\\\\|g' -e 's|"|\\"|g')")"
            shift
        done
        vterm_printf "51;E$vterm_elisp"
    }

    function find-file() {
        vterm_cmd find-file "$(realpath "${@:-.}")"
    }

    alias ff="find-file"

    if [[ -v SSH_CONNECTION ]]
    then
        function vterm_set_directory() {
            vterm_cmd update-pwd "/-:""$USER""@""$HOSTNAME"":""$PWD/"
        }
    else
        function vterm_set_directory() {
            vterm_cmd update-pwd "$PWD/"
        }
    fi

    autoload -U add-zsh-hook
    add-zsh-hook -Uz chpwd (){ vterm_set_directory }
fi
