function __v_server_start -a socket session_file -d "Start a headless nvim server listening on a socket"
  # --headless keeps every UI decision on the client side: the server owns no
  # terminal, so it outlives the shell that spawned it and each `--remote-ui`
  # client brings its own size, colors and clipboard.
  set -l dir (path dirname -- "$socket")
  if not test -d "$dir" -a -w "$dir"
    echo "v: socket directory $dir is missing or not writable" >&2
    return 1
  end

  set -l opts --headless --listen "$socket"
  if test -n "$session_file"
    set -a opts -S "$session_file"
  end

  set -l timeout 5
  if set -q nvim_server_start_timeout[1]
    set timeout $nvim_server_start_timeout[1]
  end

  # setsid gives the server its own session, so it never takes a SIGHUP when the
  # terminal closes. disown alone only works from an interactive shell, where
  # job control puts the job in its own process group; run from a launcher or
  # `fish -c` it would share this shell's group and die with it. nvim goes in the
  # same list because `command` needs its first word to expand to something, so
  # an empty prefix cannot be left standing in front of it.
  set -l cmd
  command -q setsid
  and set cmd setsid --
  set -a cmd nvim $opts

  # stdin is closed and output is parked in a log so a failed start can be
  # reported instead of scribbling over the prompt
  command $cmd </dev/null >$socket.log 2>&1 &
  disown

  # The socket is bound early in startup, so this waits on the bind, not on the
  # end of session restore; a client attaching mid-restore just waits its turn.
  set -l tries (math -s 0 "max(1, $timeout / 0.05)")
  while test $tries -gt 0
    __v_server_is_alive $socket
    and return 0
    sleep 0.05
    set tries (math $tries - 1)
  end

  return 1
end
