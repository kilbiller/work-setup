if status is-interactive
    # Commands to run in interactive sessions can go here

    # Install fisher
    if not functions -q fisher; and test -e "$HOME/.config/fish/fish_plugins"
        curl -sL git.io/fisher | source && fisher update
    end
end

# kubernetes
fish_add_path $HOME/.krew/bin

# android sdk
set --export JAVA_HOME /usr/lib/jvm/java-17-openjdk-amd64
fish_add_path $JAVA_HOME/bin
set --export ANDROID_HOME $HOME/android-sdk
set --export ADB_SERVER_SOCKET "tcp:127.0.0.1:5037"
fish_add_path $ANDROID_HOME/cmdline-tools/latest/bin
fish_add_path $ANDROID_HOME/platform-tools

# go
fish_add_path /usr/local/go/bin

# shortcuts
abbr -a -- cat batcat
abbr -a -- find fdfind
abbr -a -- ls eza
abbr -a -- vim nvim

# pnpm
set -gx PNPM_HOME "$HOME/.local/share/pnpm"
if not string match -q -- $PNPM_HOME $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end
