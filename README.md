# nvim-server.fish

Use Neovim's own server as your multiplexer instead of tmux. `v` starts a
detached-capable `nvim --listen` server for a named session, or attaches a
remote UI to it if it is already running.

```console
$ v dotfiles     # no server yet -> nvim --listen /tmp/nvim.dotfiles (restores the saved session)
$ v dotfiles     # from any other terminal -> attaches a second UI to the same nvim
```

Inside Neovim, `:detach` drops the UI and leaves the server running; closing
the terminal does the same. `:qa` shuts the server down.

## Install

With [Fisher](https://github.com/jorgebucaran/fisher):

```console
fisher install rizkifuad/nvim-server.fish
```

Requires Neovim 0.11+ for `--remote-ui` and `:detach`.

## Usage

```
v [OPTIONS] [SESSION]

  -l, --list    List known sessions and whether they are active
  -h, --help    Show this help
```

- `v SESSION` attaches to `/tmp/nvim.SESSION` when a server is listening there,
  otherwise it starts one.
- `v` with no name uses the session `abc`.
- Remaining arguments are joined into one name, so `v neovim config` works
  without quoting a session name that contains spaces.
- A socket left behind by a crashed or killed server is detected and removed,
  so the next `v` starts cleanly instead of failing to attach.
- When a server is started and a session file of the same name exists, it is
  sourced with `nvim -S`, which restores the session and leaves
  `v:this_session` pointing at the file so
  [mini.sessions](https://github.com/echasnovski/mini.sessions) keeps
  autowriting it.

Tab completion lists saved sessions and live servers with their state:

```console
$ v <TAB>
dotfiles         (active)
work             (exited)
```

`--list` prints the same thing:

```console
$ v --list
- dotfiles (active)
- work (exited)
```

Liveness is probed with `ss -lxH src <socket>`, falling back to
`nvim --server ... --remote-expr` when `ss` is unavailable.

## Configuration

Set these anywhere that runs before the prompt, e.g. `config.fish`:

| Variable | Default | Meaning |
| --- | --- | --- |
| `nvim_server_session_dir` | `$XDG_DATA_HOME/nvim/session`, else `~/.local/share/nvim/session` | Where session files are read from |
| `nvim_server_socket_prefix` | `/tmp/nvim.` | Socket path prefix; the session name is appended |
| `nvim_server_default_session` | `abc` | Session used by a bare `v` |
| `nvim_server_restore` | `1` | Set to `0` to always start empty instead of sourcing the saved session |

```fish
set -g nvim_server_default_session scratch
set -g nvim_server_socket_prefix $XDG_RUNTIME_DIR/nvim.
```

## License

MIT
