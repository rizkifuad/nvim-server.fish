function __v_sessions -d "List nvim sessions as NAME<tab>active|exited"
  set -l prefix (__v_socket_prefix)
  set -l names

  for file in (__v_session_dir)/*
    if test -f "$file"
      set -a names (path basename "$file")
    end
  end

  # Servers started without a saved session are attachable too
  for socket in $prefix*
    test -S "$socket"
    or continue
    set -l name (string replace -- "$prefix" "" "$socket")
    contains -- "$name" $names
    or set -a names "$name"
  end

  for name in $names
    if __v_server_is_alive $prefix$name
      printf '%s\t%s\n' "$name" active
    else
      printf '%s\t%s\n' "$name" exited
    end
  end
end
