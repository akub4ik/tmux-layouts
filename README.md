# tmux-layouts

tmux layouts kept in yaml, so rebuilding a workstation does not mean
retyping five windows. `bin/tmux-up` reads a layout file and either
prints the tmux commands or runs them.

## Why

Ad-hoc tmux sessions drift. A layout file under version control can be
reviewed in a diff, and the ssh bootstrap session sits next to the
local editor one.

## What it does

- reads a flat yaml file: `session`, `root`, and a `windows` list
- reuses the default window instead of opening a fourth one
- every window starts in `root` and receives its command with `C-m`
- `--dry-run` prints the tmux command lines and executes nothing
- `--session` overrides the session name without editing the file
- `--list` shows layout files under `layouts/` and `sessions/`

## Usage

```
bin/tmux-up --file layouts/default.yaml --dry-run
bin/tmux-up --file sessions/ssh.yaml --session work-ssh
```

Dry run output:

```
tmux new-session -d -s work -c /home/me/src
tmux rename-window -t work:0 editor
tmux send-keys -t work:0 nvim . C-m
tmux new-window -t work -n tests -c /home/me/src
```

## Edge cases

- unreadable layout file: exits 2, message on stderr
- no `tmux` on PATH: exits 3 before anything starts
- blank lines and `#` comments are ignored by the reader
- nested maps are unsupported; the reader stays flat on purpose

## Caveats

Window names must be unique per session, and a `#` inside a command
truncates the value, so keep commands free of comments.

## Tests

```
bash tests/run_tests.sh
```
