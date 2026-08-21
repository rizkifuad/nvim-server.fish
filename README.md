# nvim-server.fish

> [!WARNING]
> This repo contains AI generated code and only intended for my personal use. Use with caution.

Use Neovim's own server as your multiplexer instead of tmux. `v` starts a
headless `nvim --listen` server for a named session in the background, then
attaches a remote UI to it — or just attaches, if the server is already running.

```console
$ v dotfiles     # no server yet -> headless nvim on /tmp/nvim.dotfiles, then attach a UI
$ v dotfiles     # from any other terminal -> attaches a second UI to the same nvim
```

The server never owns a terminal. It holds the buffers, LSP clients and jobs;
every UI decision — size, colors, clipboard, keyboard protocol — belongs to the
client that attached. Inside Neovim, `:detach` drops the UI and leaves the
server running; closing the terminal does the same. `:qa` shuts the server down.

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
- **Pipe Support:** Piping input (e.g., `cat file.txt | v dotfiles`) loads the data into a new unnamed buffer, marks it modified, runs filetype detection, and launches an interactive UI session seamlessly.
- Remaining arguments are joined into one name, so `v neovim config` works
  without quoting a session name that contains spaces.
- A socket left behind by a crashed or killed server is detected and removed,
  so the next `v` starts cleanly instead of failing to attach.
- When a server is started and a session file of the same name exists, it is
  sourced with `nvim -S`, which restores the session and leaves
  `v:this_session` pointing at the file so
  [mini.sessions](https://github.com/echasnovski/mini.sessions) keeps
  autowriting it.
- A new server is started with `--headless` in the background, under `setsid` so
  it lands in a session of its own and keeps listening when the terminal that
  spawned it closes. `disown` alone would only cover the case of `v` typed at an
  interactive prompt; under `setsid` the server also survives when `v` is run
  from a launcher or `fish -c`, where background jobs share the shell's process
  group. Without `setsid` on `PATH` it falls back to plain `disown`.
- `v` waits for the socket to accept connections before attaching, and prints the
  tail of the server's startup log if it never does.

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

A server started by `v` writes its stdout and stderr to `<socket>.log`, next to
the socket. That is where a failed start, a Lua error during session restore or
a deadly signal shows up; the file is not listed as a session because only
sockets are.

## Configuration

Set these anywhere that runs before the prompt, e.g. `config.fish`:

| Variable | Default | Meaning |
| --- | --- | --- |
| `nvim_server_session_dir` | `$XDG_DATA_HOME/nvim/session`, else `~/.local/share/nvim/session` | Where session files are read from |
| `nvim_server_socket_prefix` | `/tmp/nvim.` | Socket path prefix; the session name is appended |
| `nvim_server_default_session` | `abc` | Session used by a bare `v` |
| `nvim_server_restore` | `1` | Set to `0` to always start empty instead of sourcing the saved session |
| `nvim_server_start_timeout` | `5` | Seconds to wait for a freshly started server to bind its socket |

```fish
set -g nvim_server_default_session scratch
set -g nvim_server_socket_prefix $XDG_RUNTIME_DIR/nvim.
```

## License

MIT
