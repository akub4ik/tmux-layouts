# tmux-layouts

tmux layouts kept in yaml, so rebuilding a workstation does not mean
retyping five windows. `bin/tmux-up` reads a layout file and either
prints the tmux commands or runs them.

## Usage

```
bin/tmux-up --file layouts/default.yaml --dry-run
```
