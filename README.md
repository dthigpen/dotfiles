# dotfiles

My configurations for all things Git, Bash, Tmux, and others.

## Quick install

```bash
./install.sh                 # interactive menu
./install.sh --all           # install everything
./install.sh --dry-run       # preview only
./install.sh --force         # overwrite existing symlinks
./install.sh --app bash      # install one app
./install.sh --apps bash tmux  # install multiple
```

Apps are auto-discovered: any subdirectory containing `install.sh` becomes an app.

## Machine configuration

The repo contains `etc/machine.conf` with a single line:

```
MACHINE_TYPE="debian-laptop"
```

This tells `~/.bashrc` which config directory under `bash/` to load. If you only have one machine, you can delete this file and the fallback (hostname-based) config will be used instead.

### How it works

1. `~/.bashrc` reads `~/dotfiles/etc/machine.conf` (if present) and sets `MACHINE_TYPE`
2. It sources `~/dotfiles/bash/base.sh` (shared by all machines)
3. It then sources `~/dotfiles/bash/${MACHINE_TYPE}/override.sh` (machine-specific deltas)
4. If `MACHINE_TYPE` is unset or that override doesn't exist, it falls back to `bash/default/`

### Adding a new machine type

1. Create `bash/<my-machine>/` directory
2. Add `bash/<my-machine>/override.sh` with only machine-specific settings (no boilerplate)
3. Either set `MACHINE_TYPE="my-machine"` in `etc/machine.conf` (repo-level) **or** create `~/.dotfiles/machine.conf` (user-level override)

### Variables

Only `MACHINE_TYPE` is needed. The old `MACHINE_ALIAS` has been removed.

```
MACHINE_TYPE="debian-laptop"
```

### Where does this file live?

- **In the repo**: `dotfiles/etc/machine.conf` (checked by `~/.bashrc`)
- **User-level override**: You can also create `~/.dotfiles/machine.conf` at home

If you only ever use one machine, you can delete `etc/machine.conf` entirely — the hostname fallback will work fine.

## Structure

```
dotfiles/
├── install.sh              # auto-discovers apps, interactive menu
├── lib/common.sh           # shared helpers (link_file, link_files_into)
├── bash/
│   ├── .bashrc             # entry point
│   ├── .bash_profile.sh    # sources ~/.bashrc
│   ├── base.sh             # shared base config
│   ├── base/               # env.sh, aliases.sh
│   ├── prompt.sh           # git prompt
│   └── debian-laptop/
│       └── override.sh     # machine-specific deltas only
├── git/install.sh
├── i3/install.sh
... (all other apps)
└── etc/machine.conf        # sets MACHINE_TYPE
```

Each application directory contains only an `install.sh` and its config files. Install scripts source `lib/common.sh` for idempotent symlinks.