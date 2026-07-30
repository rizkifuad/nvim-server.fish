function __v_server_is_alive -a socket -d "Check whether an nvim server is listening on a socket"
  test -S "$socket"
  or return 1

  # A stale socket file has no listener, so ss tells us apart from a live server
  if command -q ss
    test -n "$(ss -lxH src "$socket" 2>/dev/null)"
    return $status
  end

  nvim --server "$socket" --remote-expr 1 >/dev/null 2>&1
end
