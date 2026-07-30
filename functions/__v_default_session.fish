function __v_default_session -d "Session name used when none is given"
  if set -q nvim_server_default_session[1]
    echo $nvim_server_default_session[1]
  else
    echo abc
  end
end
