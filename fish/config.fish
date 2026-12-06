# pnpm
set -gx PNPM_HOME "$HOME/.local/share/pnpm"
if not string match -q -- "$PNPM_HOME/bin" $PATH
  set -gx PATH "$PNPM_HOME/bin" $PATH
end
# pnpm end

if status is-interactive
    # Commands to run in interactive sessions can go here

    # Install fisher if missing
    if not functions -q fisher
        curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
    end
    # update plugins at most once per day
    test -z (find ~/.cache/fisher_last_update -mmin -1440 2>/dev/null); and fisher update; and touch ~/.cache/fisher_last_update

    # Load ssh keys (prompts for passphrase), so later ssh connections
    # don't prompt. Skipped when keys are already loaded. The
    # fish-ssh-agent plugin (conf.d) already started the agent before this runs.
    ssh-add -l > /dev/null 2>&1; or ssh-add
end

# android sdk
set --export JAVA_HOME /usr/lib/jvm/java-17-openjdk-amd64
fish_add_path $JAVA_HOME/bin
set --export ANDROID_HOME $HOME/android-sdk
# WSL: use the adb server running on the Windows host
if string match -qi '*microsoft*' (uname -r)
    set --export ADB_SERVER_SOCKET "tcp:127.0.0.1:5037"
end
fish_add_path $ANDROID_HOME/cmdline-tools/latest/bin
fish_add_path $ANDROID_HOME/platform-tools

# invityou
set -Ux ANSIBLE_VAULT_PASSWORD_FILE $HOME/.config/ansible/invityou-vault.pass

# codex cli
fish_add_path --universal $HOME/.local/bin

# disable startup greeting
set fish_greeting ""

if status is-interactive
    and not set -q TMUX
    and type -q tmux
    tmux new-session -A -s main
end
