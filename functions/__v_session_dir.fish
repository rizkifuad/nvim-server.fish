function __v_session_dir -d "Directory holding nvim session files"
  if set -q nvim_server_session_dir[1]
    echo $nvim_server_session_dir[1]
  else if set -q XDG_DATA_HOME
    echo $XDG_DATA_HOME/nvim/session
  else
    echo $HOME/.local/share/nvim/session
  end
end
