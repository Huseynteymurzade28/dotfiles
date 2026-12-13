# oh-my-posh init fish --config ~/.config/oh-my-posh/catppuccin.omp.json | source
buta init fish | source
set -gx PATH $HOME/.npm-global/bin $PATH


# Android SDK and NDK
set -gx ANDROID_HOME $HOME/Android/Sdk
set -gx NDK_HOME $ANDROID_HOME/ndk/30.0.14904198
set -gx JAVA_HOME /opt/android-studio/jbr

fish_add_path $ANDROID_HOME/emulator
fish_add_path $ANDROID_HOME/platform-tools
fish_add_path $ANDROID_HOME/cmdline-tools/latest/bin
fish_add_path $JAVA_HOME/bin

set -q GHCUP_INSTALL_BASE_PREFIX[1]; or set GHCUP_INSTALL_BASE_PREFIX $HOME ; set -gx PATH $HOME/.cabal/bin $HOME/.ghcup/bin $PATH # ghcup-env

# Added by Antigravity CLI installer
set -gx PATH "$HOME/.local/bin" $PATH
