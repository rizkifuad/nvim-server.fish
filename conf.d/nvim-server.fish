status is-interactive
or exit

# Where session files live. mini.sessions defaults to this directory.
set -q nvim_server_session_dir
or set -g nvim_server_session_dir (
    set -q XDG_DATA_HOME
    and echo $XDG_DATA_HOME/nvim/session
    or echo $HOME/.local/share/nvim/session
)

# Sockets are named $nvim_server_socket_prefix$session
set -q nvim_server_socket_prefix
or set -g nvim_server_socket_prefix /tmp/nvim.

# Session used when `v` is called without a name
set -q nvim_server_default_session
or set -g nvim_server_default_session abc

# Restore the saved session file when starting a server for a known session
set -q nvim_server_restore
or set -g nvim_server_restore 1

# Seconds to wait for a freshly started headless server to bind its socket
set -q nvim_server_start_timeout
or set -g nvim_server_start_timeout 5
