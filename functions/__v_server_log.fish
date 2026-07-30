function __v_server_log -a socket -d "Path of the startup log for the server on a socket"
  # Sits next to the socket; __v_sessions only lists paths that are sockets, so
  # this never shows up as a session of its own.
  echo "$socket.log"
end
