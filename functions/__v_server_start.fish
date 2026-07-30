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

  set -l log (__v_server_log $socket)

  # disown only clears fish's job table; the server would still share the
  # terminal's session and die of SIGHUP when that terminal closes. setsid puts
  # it in a session of its own, nohup at least makes it ignore the signal.
  set -l cmd
  if command -q setsid
    set cmd setsid --
  else if command -q nohup
    set cmd nohup
  end
  set -a cmd nvim $opts

  # stdin is closed and output is parked in a log so a failed start can be
  # reported instead of scribbling over the prompt
  command $cmd </dev/null >$log 2>&1 &
  disown 2>/dev/null

  __v_server_wait $socket
end
