# source ./env.sh   -> kubectl and kargo in this terminal talk to the lab only
_lab=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)
export KUBECONFIG="$_lab/.lab/kubeconfig" XDG_CONFIG_HOME="$_lab/.lab" PATH="$_lab/.lab/bin:$PATH"
unset _lab
