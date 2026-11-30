# Full Mac development interface.
#
# The Work Mac shell sources this file before setting up its plugins,
# completions, PATH entries, and work commands.

typeset zsh_mac_dir="${${(%):-%N}:A:h}"
typeset zsh_shared_dir="${zsh_mac_dir:h}/shared"

# Source order is intentional: later modules depend on helpers and environment
# established by earlier modules.
source "$zsh_mac_dir/prompt.zsh"
source "$zsh_mac_dir/tooling.zsh"
source "$zsh_shared_dir/functions.zsh"
source "$zsh_mac_dir/development-functions.zsh"
source "$zsh_shared_dir/aliases.zsh"
source "$zsh_shared_dir/development-aliases.zsh"
source "$zsh_mac_dir/aliases.zsh"
source "$zsh_mac_dir/development-aliases.zsh"
source "$zsh_mac_dir/k8s.zsh"
source "$zsh_shared_dir/completions.zsh"
source "$zsh_mac_dir/../../herdr/status-hook.zsh"
unset zsh_mac_dir zsh_shared_dir
