function __v_server_wait -a socket -d "Wait until an nvim server accepts connections on a socket"
  set -l timeout 5
  if set -q nvim_server_start_timeout[1]
    set timeout $nvim_server_start_timeout[1]
  end

  # The socket is bound early in startup, so this polls the bind, not the end
  # of session restore; a client attaching mid-restore just waits its turn.
  set -l tries (math -s 0 "max(1, $timeout / 0.05)")
  while test $tries -gt 0
    if __v_server_is_alive $socket
      return 0
    end
    sleep 0.05
    set tries (math $tries - 1)
  end

  return 1
end
