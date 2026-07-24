# ==============================================================================
# 1. VARIABLES DE ENTORNO Y PATH
# ==============================================================================
export PATH=~/.local/bin:/snap/bin:/usr/sandbox/:/usr/local/bin:/usr/bin:/bin:/usr/local/games:/usr/games:/usr/share/games:/usr/local/sbin:/usr/sbin:/sbin:$PATH

# Configuración de Pyenv
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv 1>/dev/null 2>&1; then
    eval "$(pyenv init --path)"
fi

# Guardar último directorio visitado
export LAST_DIR="$PWD"


# ==============================================================================
# 2. CONFIGURACIÓN DEL HISTORIAL Y SISTEMA
# ==============================================================================
HISTCONTROL=ignoreboth  # No duplicados ni comandos que inicien con espacio
shopt -s histappend     # Añadir al historial en vez de sobrescribir
HISTSIZE=1000
HISTFILESIZE=2000

shopt -s checkwinsize   # Actualizar LINES y COLUMNS al cambiar tamaño de ventana

# Identificar chroot (Debian)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi


# ==============================================================================
# 3. COLORES Y ALIASES
# ==============================================================================
# Habilitar soporte de colores para ls y otros comandos
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias dir='dir --color=auto'
    alias vdir='vdir --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# Customización avanzada de colores para 'ls'
export LS_COLORS="di=38;5;33:ow=01;31:st=01;31:fi=38;5;154:ln=38;5;14:ex=01;32"

# Colores personalizados para las páginas de 'man'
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


# ==============================================================================
# 4. CARGA DE ARCHIVOS EXTERNOS
# ==============================================================================
[ -f ~/.bash_aliases ] && . ~/.bash_aliases
[ -f ~/.functionsrc ] && . ~/.functionsrc

# Características de completado programable
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi


# ==============================================================================
# 5. DETECCIÓN DE LOGO DE DISTRIBUCIÓN (NERD FONTS)
# ==============================================================================
distro_icon() {
    local distro icon
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        case "$NAME" in
            Parrot*) distro="parrot" ;;
            *)       distro=$ID ;;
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

    case "$distro" in
        ubuntu)   icon="󰕈" ;; # Ubuntu
        debian)   icon="" ;; # Debian
        arch)     icon="󰣇" ;; # Arch Linux
        fedora)   icon="" ;; # Fedora
        centos)   icon="" ;; # CentOS
        redhat)   icon="" ;; # Red Hat
        opensuse) icon="" ;; # openSUSE
        manjaro)  icon="" ;; # Manjaro
        kali)     icon="" ;; # Kali Linux
        parrot)   icon="" ;; # Parrot OS
        unknown)  icon="" ;; # Desconocido
        *)        icon="" ;; # Linux Generic
    esac
    echo -n "$icon"
}


# ==============================================================================
# 6. PROMPT EXCLUSIVO HACKER (PROMPT_COMMAND)
# ==============================================================================
set_prompt() {
    local EXIT="$?" # Captura el código de salida por si se necesita

    # Paleta de Colores ANSI (256-bits)
    local GREEN="\[\033[38;5;46m\]"
    local CYAN="\[\033[38;5;51m\]"
    local BLUE="\[\033[38;5;33m\]"
    local PURPLE="\[\033[38;5;99m\]"
    local RED="\[\033[38;5;196m\]"
    local YELLOW="\[\033[38;5;226m\]"
    local ORANGE="\[\033[38;5;208m\]"
    local RESET="\[\033[0m\]"

    # Definición de Usuario / Privilegios
    local USER_SYMBOL="$"
    local USER_COLOR=$GREEN
    if [ "$EUID" -eq 0 ]; then
        USER_SYMBOL="#"
        USER_COLOR=$RED
    fi

    # Lógica de Prioridad de Conectividad (VPN -> Wi-Fi -> Ethernet -> Offline)
    local IP_INFO=""
    local VPN_INT=$(ip -o link show | awk -F': ' '{print $2}' | grep -E '^(tun|ppp)' | head -n 1)
    local WIFI_INT=$(nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '$2=="wifi" && $3=="connected" {print $1}' | head -n 1)
    local ETH_INT=$(ip -o link show | awk -F': ' '{print $2}' | grep -E '^(eth|enp|eno)' | head -n 1)

    if [ -n "$VPN_INT" ] && ip addr show dev "$VPN_INT" | grep -q "inet "; then
        local VPN_IP=$(ip -o -4 addr show dev "$VPN_INT" | awk '{split($4,a,"/"); print a[1]}')
        IP_INFO="${PURPLE}󰖂 ${VPN_IP}${RESET}"
        
    elif [ -n "$WIFI_INT" ] && ip addr show dev "$WIFI_INT" | grep -q "inet "; then
        local WIFI_IP=$(ip -o -4 addr show dev "$WIFI_INT" | awk '{split($4,a,"/"); print a[1]}')
        IP_INFO="${CYAN}󰖩 ${WIFI_IP}${RESET}"
        
   else
        # 3. Búsqueda de la PRIMERA Ethernet con IP IPv4 válida activa (eth*, enp*, eno*, enx*, etc.)
        # Excluye 'lo' (loopback), 'tun/ppp/wg' (VPNs) y 'wlan/wlp' (Wi-Fi)
        local ETH_IP=$(ip -o -4 addr show | awk '{print $2, $4}' | grep -vE '^(lo|tun|ppp|wg|wlan|wlp)' | head -n 1 | awk '{split($2,a,"/"); print a[1]}')

        if [ -n "$ETH_IP" ]; then
            IP_INFO="${BLUE}󰌗 ${ETH_IP}${RESET}"
        else
            IP_INFO="${RED}󰅛 Offline${RESET}"
        fi
    fi

    # NUEVO: Detección de Entorno Virtual de Python (Virtualenv / Venv)
    local PYTHON_VENV=""
    if [ -n "$VIRTUAL_ENV" ]; then
        # Extrae solo el nombre de la carpeta del entorno (ej: .venv o mi-entorno)
        local VENV_NAME=$(basename "$VIRTUAL_ENV")
        PYTHON_VENV="─(${YELLOW} ${VENV_NAME}${USER_COLOR})"
    fi


    local CONDA_ENV=""
    if [ -n "$CONDA_DEFAULT_ENV" ];then
        CONDA_ENV="─(${YELLOW}󱇫 ${CONDA_DEFAULT_ENV}${USER_COLOR})"
    fi

    # Construcción final del prompt estructurado en dos líneas
    PS1="\n${USER_COLOR}┌───(${IP_INFO}${USER_COLOR})${PYTHON_VENV}${CONDA_ENV}─(${ORANGE}󰉋 \w ${USER_COLOR})\n└─${USER_COLOR}${USER_SYMBOL}${RESET} "
}

PROMPT_COMMAND=set_prompt


# ==============================================================================
# 7. WRAPPERS Y OVERRIDES DE COMANDOS
# ==============================================================================
# Obliga a asignar un nombre identificador a las sesiones nuevas de tmux
tmux() {
    if [[ -z "$1" ]]; then
        echo -e "\n[!] Error: Asigna un nombre al panel. Uso: tmux <nombre_sesion>\n"
        return 1
    fi
    /usr/bin/tmux new -s "$1"
}

