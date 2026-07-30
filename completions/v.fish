complete -c v -f
complete -c v -s l -l list -d "List known sessions and whether they are active"
complete -c v -s h -l help -d "Show help"
complete -c v -n "not __fish_seen_argument -s l -l list -s h -l help" \
  -a "(__v_complete_sessions)"
