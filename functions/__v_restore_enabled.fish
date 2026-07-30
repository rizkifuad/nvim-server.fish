function __v_restore_enabled -d "Whether a saved session should be sourced on start"
  not set -q nvim_server_restore[1]
  or test "$nvim_server_restore[1]" != 0
end
