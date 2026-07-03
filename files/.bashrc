
export PATH=~/.local/bin:/snap/bin:/usr/sandbox/:/usr/local/bin:/usr/bin:/bin:/usr/local/games:/usr/games:/usr/share/games:/usr/local/sbin:/usr/sbin:/sbin:$PATH

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	    color_prompt=yes
    else
	    color_prompt=
    fi
fi




# Set 'man' colors
if [ "$color_prompt" = yes ]; then
	man() {
	env \
	LESS_TERMCAP_mb=$'\e[01;31m' \
	LESS_TERMCAP_md=$'\e[01;31m' \
	LESS_TERMCAP_me=$'\e[0m' \
	LESS_TERMCAP_se=$'\e[0m' \
	LESS_TERMCAP_so=$'\e[01;44;33m' \
	LESS_TERMCAP_ue=$'\e[0m' \
	LESS_TERMCAP_us=$'\e[01;32m' \
	man "$@"
	}
fi

unset color_prompt force_color_prompt



# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias dir='dir --color=auto'
    alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# some more ls aliases
alias ll='ls -lh'
alias la='ls -lha'
alias l='ls -CF'
alias em='emacs -nw'
alias dd='dd status=progress'
alias _='sudo'
alias _i='sudo -i'
alias ls='ls -lh --group-directories-first --color'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

if [ -f ~/.functionsrc ]; then
    . ~/.functionsrc
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi


distro_icon() {
    local distro icon
    if [ -f /etc/os-release ]; then
        # Leer información de /etc/os-release
        . /etc/os-release
        
        name=$NAME
        case "$name" in
            Parrot*)
                distro="parrot"
                ;;
            *)
                distro=$ID
                ;;
        esac


        
    elif [ -f /etc/lsb-release ]; then
        . /etc/lsb-release
        distro=$DISTRIB_ID
    elif [ -f /etc/debian_version ]; then
        distro="debian"
    elif [ -f /etc/redhat-release ]; then
        distro="redhat"
    else
        distro="unknown"
    fi
    
    
    # Determinar el icono según la distribución
    case "$distro" in
        ubuntu)
            icon="󰕈"  # Icono para Ubuntu
            ;;
        debian)
            icon=""  # Icono para Debian
            ;;
        arch)
            icon="󰣇"  # Icono para Arch Linux
            ;;
        fedora)
            icon=""  # Icono para Fedora
            ;;
        centos)
            icon=""  # Icono para CentOS
            ;;
        redhat)
            icon=""  # Icono para Red Hat
            ;;
        opensuse)
            icon=""  # Icono para openSUSE
            ;;
        manjaro)
            icon=""  # Icono para Manjaro
            ;;
        kali)
            icon=""  # Icono para Kali Linux
            ;;
        parrot)
            icon=""
            ;;
        unknown)
            icon=""  # Icono para distribuciones desconocidas
            ;;
        *)
            icon=""  # Icono por defecto
            ;;
    esac

	echo -e "\[\e[93m\]$icon\[\e[0m\] "

}


# Store the last directory in a variable
export LAST_DIR="$PWD"

get_ip(){
  if command -v route &>/dev/null
  then
    tun0=$(ifconfig | grep tun0 -A 1 | grep inet | awk '{print $2}')
    if [[ -n $tun0 ]];then
        ip="${tun0}(󰩠)"
    else
        iface=$(route -n  | grep -E "^0.0.0.0" | awk '{print $8}' | head -n 1)
        network=$(/usr/sbin/ifconfig $iface 2>/dev/null| grep "inet " -m 1| awk '{print $2}') 2>/dev/null
        ip="${network}(󰒄)"
    fi

    
    if [[ -n $ip ]]; then
      echo -e "$ip"
    fi
  fi

}


check_ssh(){
    

	if [[ -n "$SSH_CONNECTION" ]]; then
  	       PS1="\[\e[97m\][$(get_ip)] \[\e[38;5;39m\]\u\[\e[38;5;81m\]@\[\e[38;5;77m\]\h \[\e[38;5;226m\]\w \[\033[0m\]\$ "
	else
            ip="$(get_ip)"
            icon="$(distro_icon)"
            #PS1="\n\[\e[38;5;196m\]\u\[\e[38;5;202m\]@$ip \[\e[38;5;154m\]\w\n|\n└──╼ $icon "
            PS1="\[\e[38;5;196m\]\u\[\e[38;5;202m\]@$ip \[\e[38;5;154m\]\w\n\342\224\224\342\224\200\342\224\200\342\225\274 $icon "
	fi

}


set_ps1(){
    case "$TERM" in
    xterm*|rxvt*)
	 #   PS1="\[\033[0;31m\]\342\224\214\342\224\200\$([[ \$? != 0 ]] && echo \"[\[\033[0;31m\]\342\234\227\[\033[0;37m\]]\342\224\200\")[$(if [[ ${EUID} == 0 ]]; then echo '\[\033[01;31m\]root\[\033[01;33m\]@\[\033[01;96m\]$(get_ip)'; else echo '\[\033[0;39m\]\u\[\033[01;33m\]󱌖 \[\033[01;96m\]$(get_ip)'; fi)\[\033[0;31m\]]\342\224\200$(check_ssh)[\[\033[0;32m\]\w\[\033[0;31m\]]\n\[\033[0;31m\]\342\224\224\342\224\200\342\224\200\342\225\274\[\033[0m\]\[\e[01;97m\] \[\e[0m\]"
        ;;
    *)
        ;;
    esac

}

telefonicabash(){
  export PS1="\n\[\e[38;5;196m\]\u\[\e[38;5;202m\]@$ip \[\e[38;5;154m\]\w\n|\n└──╼ $icon "
}

resetbash(){
  check_ssh
}

# Se sobreescribe la función de tmux, para obligar a especificar el nombre
tmux(){

    if [[ -z "$1" ]];then
        echo -e "\nAsigna el nombre del panel\n"
        return
    fi

    /usr/bin/tmux new -s $1
}


check_ssh
#set_ps1



export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv 1>/dev/null 2>&1; then
 eval "$(pyenv init --path)"
fi


export LS_COLORS="di=38;5;33:ow=01;31:st=01;31:fi=38;5;154:ln=38;5;14:ex=01;32"

# . "$HOME/.cargo/env"
