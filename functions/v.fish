function v -d "Create or attach to a named nvim server session"
  argparse h/help l/list -- $argv
  or return

  if set -q _flag_help
    echo "Usage: v [OPTIONS] [SESSION]"
    echo
    echo "Attach a UI to the nvim server listening on $(__v_socket_prefix)SESSION,"
    echo "starting it headless in the background if it is not running."
    echo "SESSION defaults to $(__v_default_session)."
    echo
    echo "Options:"
    echo "  -l, --list    List known sessions and whether they are active"
    echo "  -h, --help    Show this help"
    return 0
  end

  if set -q _flag_list
    for entry in (__v_sessions)
      set -l parts (string split -m 1 \t -- $entry)
      echo "- $parts[1] ($parts[2])"
    end
    return 0
  end

  # Session names may contain spaces, so treat everything left as one name
  set -l name (__v_default_session)
  if test (count $argv) -gt 0
    set name (string join " " -- $argv)
  end

  set -l socket (__v_socket_prefix)$name

  if __v_server_is_alive $socket
    nvim --server $socket --remote-ui
    return $status
  end

  # Socket left behind by a server that crashed or was killed
  if test -e $socket
    rm -f $socket
  end

  set -l session_file (__v_session_dir)/$name
  if not test -f "$session_file"; or not __v_restore_enabled
    set -e session_file
  end

  if not __v_server_start $socket $session_file
    echo "v: nvim server on $socket did not come up" >&2
    set -l log (__v_server_log $socket)
    if test -s "$log"
      echo "v: last output from $log:" >&2
      tail -n 20 -- "$log" >&2
    end
    return 1
  end

  nvim --server $socket --remote-ui
end
