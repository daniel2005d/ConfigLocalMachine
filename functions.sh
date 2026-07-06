source utils.sh

FONTS_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.0.2/Hack.zip"
LOCAL_FOLDER=$HOME/.local/share

set_fonts(){
    print_info "Instalando fuentes..." $blueColour

    if [ ! -d $LOCAL_FOLDER/fonts ];then
        print_info "Creando directorio de fuentes $LOCAL_FOLDER/fonts/" $blueColour
       mkdir $LOCAL_FOLDER/fonts/
    fi

    if [ ! -f $LOCAL_FOLDER/fonts/HackNerdFontMono-Regular.ttf ];
    then
        if [ -d $LOCAL_FOLDER/fonts ];
        then
            print_info "Downloading Hack Nerd Fonts"
            /usr/bin/wget $FONTS_URL -O /tmp/hack.zip
            if [ -f /tmp/hack.zip ];
            then
                print_info "Inflating Fonts"    
                /usr/bin/unzip /tmp/hack.zip -d $LOCAL_FOLDER/fonts/ &>/dev/null
            fi
        fi
    fi
}

unlock_opt(){
    sudo chown -R $USER:$USER /opt
}

unlock_sudo(){
    if ! sudo grep -q "$USER ALL=(ALL) NOPASSWD:ALL" /etc/sudoers;
    then
        print_info "Setting sudoers settings"
        echo "$USER ALL=(ALL) NOPASSWD:ALL" | sudo tee -a /etc/sudoers &>/dev/null
    fi
    
}

add_scripts(){
    if [ ! -d /usr/share/bin ];
    then
        sudo /usr/bin/mkdir /usr/share/bin
    fi

    if [ -d /usr/share/bin ];
    then
        print_info "[+] Creating Scripts files"
        sudo /usr/bin/cp $SCRIPTS_DIRECTORY/* /usr/share/bin/
    fi
}

