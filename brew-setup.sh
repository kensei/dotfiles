#!/bin/bash

export HOMEBREW_PREFIX="/opt/homebrew";
export HOMEBREW_CELLAR="/opt/homebrew/Cellar";
export HOMEBREW_REPOSITORY="/opt/homebrew";
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin${PATH+:$PATH}";
export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:";
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}";

sudo chown -R $(whoami):admin /opt/homebrew
sudo chmod -R g+w /opt/homebrew

# tap
brew tap isen-ng/dotnet-sdk-versions # dotnet

## browser
brew install --cask firefox
brew install --cask google-chrome
brew install --cask tor-browser
## tool
brew install --cask android-cli
(
  android
)
brew install --cask appcleaner
brew install --cask bartender
brew install --cask caffeine
brew install --cask claude-code
(
  brew install ccuseage # claude code
  claude config set -g autoUpdates false # use homebrew upgrade
)
brew install --cask clipy
brew install --cask codex
(
  codex plugin marketplace add aws/agent-toolkit-for-aws
  codex plugin add aws-core@agent-toolkit-for-aws
  codex plugin marketplace add anthropics/claude-plugins-official
  codex plugin add aws-startup-advisor@claude-plugins-official
  codex plugin marketplace add Unity-Technologies/unity-agent-plugin
  codex plugin add unity@unity-agent-plugin
  codex plugin add codex-security@openai-curated-remote
  codex plugin marketplace add GoogleChrome/modern-web-guidance
  codex plugin add modern-web-guidance@googlechrome
  codex mcp add xcode -- xcrun mcpbridge
  codex plugin list
)
brew install --cask dropbox
brew install --cask evernote
brew install --cask google-drive
brew install --cask keepassxc
brew install --cask openvpn-connect
brew install --cask stats                 # menubar cpu/memory useage
brew install --cask timemachineeditor
brew install --cask the-unarchiver
## sdk
brew install --cask android-studio
brew install --cask devcontainers         # depend node
brew install --cask dotnet-sdk
(
  dotnet --list-sdks
  dotnet --list-runtimes
)
brew install --cask google-cloud-sdk
brew install --cask unity-cli
(
  unity auth login
  unity pipeline install
  unity pipeline list-versions
)
brew install --cask unity-hub
## terminal
brew install --cask ghostty
## editor
#brew install --cask 0xed                  # binary viewer (mac binary archived)
brew install --cask sublime-text
brew install --cask marp                  # markdown presentation slide
brew install --cask hex-fiend
## ide
brew install --cask visual-studio-code
## prototyping tool
brew install --cask figma
brew install --cask origami-studio
## decompiler
brew install --cask jd-gui
brew install --cask jad
brew install --cask ilspy
# offece document
brew install --cask libreoffice
## graphic
brew install --cask blender
brew install --cask drawio
brew install --cask gimp
brew install --cask inkscape
## virtual environment
brew install --cask docker-desktop
## network
brew install --cask wireshark
brew install --cask filezilla
## debug
brew install --cask burp-suite
brew install --cask postman
## meeting
brew install --cask zoom
brew install --cask discord
## player
brew install --cask vlc
## music
brew install --cask youtube-dl
## game
brew install --cask steam

# app store
brew install mas
mas install 497799835  # XCode
mas install 451444120  # Memory Clean
mas install 539883307  # LINE
mas install 425424353  # The Unarchiver
mas install 417375580  # BetterSnapTool
mas install 803453959  # slack
mas install 1295203466 # Microsoft Remote Desktop
mas install 784801555  # Microsoft OneNote
mas install 302584613  # kindle
mas install 899247664  # TestFlight

# homebrew
brew install ansible
brew install ant
brew install autoconf
brew install automake
brew install awscli
brew install bash-completion
brew install binutils # gnu binary utils
brew install ctags
brew install cocoapods
(
  pod setup
)
brew install coreutils # gnu shell utils
brew install c-kermit
brew install defuddle # html content to markdown
brew install dex2jar
brew install direnv
brew install fd
brew install ffmpeg
brew install fzf
brew install gdb
(
  echo "set startup-with-shell off"
) > ~/.gdbinit
brew install git
brew install git-lfs
brew install go
brew install googleworkspace-cli
brew install gpg pinentry-mac
brew install gradle
brew install graphviz
brew install helm
brew install hugo
brew install hyperkit
brew install ideviceinstaller
brew install imagemagick
brew install ios-deploy
brew install jmeter
brew install jq
brew install leaf-md # terminal markdown previewer with vim
brew install libxml2 libxslt libiconv
brew install libimobiledevice
brew install lua
brew install maven
brew install mdfried # terminal markdown previewer with image
brew install mermaid-cli
brew install minikube
brew install mise
(
  mise plugin add flutter
  mise ls-remote flutter
  mise install flutter $(mise latest flutter)
  mise list flutter
  mise global flutter $(mise latest flutter)
  flutter doctor
  mise plugin add terraform
  mise ls-remote terraform
  mise install terraform $(mise latest terraform)
  mise list terraform
  mise global terraform $(mise latest terraform)
)
brew install mysql-client
brew install netcat
brew install nkf
brew install nmap
brew install oath-toolkit
brew install openssl
brew link --force openssl
brew install pandoc
brew install plantuml
brew install poppler                    # pdf tools
brew install python
brew install python3
(
  pip3 install --upgrade pip setuptools wheel
)
brew install qemu
brew install readline
brew install redis
brew install ripgrep
brew install rsync
brew install screen
brew install tmux
brew install sqlite
brew install swift-format
brew install tdf                        # terminal pdf viewer
brew install telnet
brew install tfsec                      # terraform security eheck
brew install tirith                     # terminal input validator
brew install tree
brew install --HEAD usbmuxd
(
  brew link usbmuxd
)
brew install vim
brew install w3m
brew install wget

# clean up
brew cleanup -s

codesign -s gdb-cert /usr/local/bin/gdb

# auto start docker
mkdir -p ~/Library/LaunchAgents
cat << EOS > ~/Library/LaunchAgents/com.docker.machine.default.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
    <dict>
        <key>EnvironmentVariables</key>
        <dict>
            <key>PATH</key>
            <string>/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/bin</string>
        </dict>
        <key>Label</key>
        <string>com.docker.machine.default</string>
        <key>ProgramArguments</key>
        <array>
            <string>/usr/local/bin/docker-machine</string>
            <string>start</string>
            <string>default</string>
        </array>
        <key>RunAtLoad</key>
        <true/>
    </dict>
</plist>
EOS

brew doctor
