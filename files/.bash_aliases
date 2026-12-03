# ==============================================================================
# 1. CONSTANTES DE COLOR E INYECCIÓN DE PATHS (Pentesting / Entornos)
# ==============================================================================
RED="\e[31m"
YELLOW="\e[33m"
END="\e[0m"

# Rutas de Impacket, Pipx (NetExec/CME) y herramientas personalizadas
export PATH="$PATH:/opt/impacket/examples:/home/daniel/.local/pipx/venvs/crackmapexec/bin/:/opt/johntools/"
export LS_COLORS="di=38;5;33:ow=01;31:st=01;31:fi=38;5;154:ln=38;5;14:ex=01;32"

# ==============================================================================
# 2. ALIASES DE SISTEMA Y UTILIDADES
# ==============================================================================
alias em='emacs -nw'
alias dd='dd status=progress'
alias _='sudo'
alias _i='sudo -i'
alias www="python3 -m http.server"
alias xcopy='xclip -sel clip'
alias untar='tar xvfz'

# Reemplazo de cat por bat (Nerd / Moderno)
if command -v batcat &> /dev/null; then
    alias cat='/usr/bin/batcat'
elif command -v bat &> /dev/null; then
    alias cat='bat'
fi

# Gestión inteligente de Listado (Prioriza lsd si está instalado)
if command -v lsd &> /dev/null; then
    alias ls='lsd -lh --group-dirs=first'
    alias ll='lsd -lh'
    alias la='lsd -lha'
    alias l='lsd -CF'
else
    alias ls='ls -lh --group-directories-first --color=auto'
    alias ll='ls -lh'
    alias la='ls -lha'
    alias l='ls -CF'
fi

# ==============================================================================
# 3. INTEGRACIÓN DINÁMICA CON GRC (Generic Colouriser)
# ==============================================================================
if command -v grc &> /dev/null; then
    alias colourify='grc -es'
    
    # Comandos coloreados de Red / Auditoría
    alias ifconfig='grc /usr/sbin/ifconfig'
    alias iwconfig='grc /usr/sbin/iwconfig'
    alias iw='grc /usr/sbin/iw'
    alias dh='grc dh'
    alias free='grc /usr/bin/free'
    alias df='grc df -h'
    alias nmap='grc nmap'
    alias ping='grc ping'
    alias ss='colourify ss'
    alias ip='colourify ip'
    alias diff='colourify diff'
    alias tail='colourify tail'
    alias dig='colourify dig'
    alias traceroute='colourify traceroute'
    alias make='colourify make'
    
    # Resolviendo duplicados con paths absolutos correctos
    alias du='grc /usr/bin/du'
    alias netstat='grc /usr/bin/netstat'
    alias grep='grc /usr/bin/grep --color=auto'
    alias egrep='colourify egrep'
    alias fgrep='colourify fgrep'
fi

# ==============================================================================
# 4. REGLAS DE SEGURIDAD Y WRAPPERS (NXC, Remociones)
# ==============================================================================

# Wrapper de NetExec (Ex-CrackMapExec) obligatorio con logueo activo
function nxc() {
    local tiene_log=false
    local saltar_validacion=false
    local args_limpios=()

    for arg in "$@"; do
        if [ "$arg" = "--nolog" ]; then
            saltar_validacion=true
        else
            args_limpios+=("$arg")
        fi
    done

    if [ "$saltar_validacion" = false ]; then
        for arg in "${args_limpios[@]}"; do
            if [ "$arg" = "--log" ] || [ "$arg" = "--help" ] || [ "$arg" = "-L" ] || [ "$arg" = "-h" ]; then
                tiene_log=true
                break
            fi
        done

        if [ "$tiene_log" = false ]; then
            echo -e "${RED}[-] Error: Es obligatorio incluir el parámetro --log <archivo> para guardar la auditoría.${END}"
            echo -e "Uso correcto: nxc smb 10.10.10.100 \e[32m--log mi_log.txt\e[0m [otras_opciones]"
            echo -e "O puedes saltar esta regla usando: nxc smb 10.10.10.100 ${YELLOW}--nolog${END}"
            return 1
        fi
    fi

    command nxc "${args_limpios[@]}"
}

# Borrado Seguro de archivos (Usa scrub + shred si está disponible)
function rmk(){
    if command -v scrub &>/dev/null; then
        scrub -p dod "$1" && shred -zun 10 -v "$1"
    else
        rm -iv "$1"
    fi
}



# Switch rápido a entorno Java 11
function setjdk11(){
    export PATH="/usr/lib/jvm/java-11-openjdk-amd64/bin:$PATH"
    java --version
}

# Ayuda rápida en memoria de atajos de Tmux y Hacks
function help(){
    echo -e "\e[1;33m:join-pane -t <int>${END} : Mover el panel actual de tmux a otra ventana."
    echo -e "\e[1;33m^a d${END}                : Desacoplar sesión de tmux."
    echo -e "\e[33mgetPorts <file>.nmap${END} : Extrae y copia puertos de nmap en una sola línea al portapapeles."
}


# ==============================================================================
# 4. REGLAS DE SEGURIDAD Y WRAPPERS (NXC, Remociones)
# ==============================================================================

# Wrapper de NetExec (Ex-CrackMapExec) obligatorio con logueo activo
function nxc() {
    local tiene_log=false
    local saltar_validacion=false
    local args_limpios=()

    for arg in "$@"; do
        if [ "$arg" = "--nolog" ]; then
            saltar_validacion=true
        else
            args_limpios+=("$arg")
        fi
    done

    if [ "$saltar_validacion" = false ]; then
        for arg in "${args_limpios[@]}"; do
            if [ "$arg" = "--log" ] || [ "$arg" = "--help" ] || [ "$arg" = "-L" ] || [ "$arg" = "-h" ]; then
                tiene_log=true
                break
            fi
        done

        if [ "$tiene_log" = false ]; then
            echo -e "${RED}[-] Error: Es obligatorio incluir el parámetro --log <archivo> para guardar la auditoría.${END}"
            echo -e "Uso correcto: nxc smb 10.10.10.100 \e[32m--log mi_log.txt\e[0m [otras_opciones]"
            echo -e "O puedes saltar esta regla usando: nxc smb 10.10.10.100 ${YELLOW}--nolog${END}"
            return 1
        fi
    fi

    command nxc "${args_limpios[@]}"
}

set_evidencia(){
    PS1='\[\e[38;5;46m\]${CLIENT} \[\e[0m\]($?)\$ '
}

evidencia(){
    CLIENT="$1"
    PROMPT_COMMAND=set_evidencia
}
