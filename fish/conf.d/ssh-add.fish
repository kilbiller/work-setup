# Load the ssh keys (prompting for the passphrase) at shell start,
# so later ssh connections don't prompt for it.
# The ssh-ssh-agent plugin already started an agent (conf.d runs in
# alphabetical order), and this is skipped when keys are already
# loaded (agent still alive or forwarded agent).
if status is-interactive
    ssh-add -l > /dev/null 2>&1; or ssh-add
end
