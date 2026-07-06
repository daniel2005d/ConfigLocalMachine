#!/bin/bash

# 1. Add the signing key
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo tee /etc/apt/trusted.gpg.d/google.asc >/dev/null

# 2. Add the repository to your system
echo "deb http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/chrome.list

# 3. Update package list and install Chrome
sudo apt update
sudo apt install google-chrome-stable

# SUBLIME
install_sublime(){
    if ! dpkg -l |grep -q sublime-text;
    then
        print_info "Installing Sublime-Text"
        wget -qO - https://download.sublimetext.com/sublimehq-pub.gpg | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/sublimehq-archive.gpg > /dev/null
        echo "deb https://download.sublimetext.com/ apt/stable/" | sudo tee /etc/apt/sources.list.d/sublime-text.list
        sudo apt update
        sudo apt -y install sublime-text
    fi

}

install_sublime


 curl https://sh.rustup.rs -sSf | sh
 cargo install rusthound-ce

 go get github.com/ropnop/kerbrute