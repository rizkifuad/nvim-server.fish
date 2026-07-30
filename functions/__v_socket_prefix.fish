function __v_socket_prefix -d "Path prefix used for nvim server sockets"
  if set -q nvim_server_socket_prefix[1]
    echo $nvim_server_socket_prefix[1]
  else
    echo /tmp/nvim.
  end
end
