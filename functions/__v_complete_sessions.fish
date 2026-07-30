function __v_complete_sessions -d "Session candidates for the v command"
  for entry in (__v_sessions)
    set -l parts (string split -m 1 \t -- $entry)
    # Names can contain spaces, so escape them to stay a single candidate
    printf '%s\t%s\n' (string escape --style=script --no-quoted -- $parts[1]) $parts[2]
  end
end
