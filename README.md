# .dotfiles

> dotfiles for Linux (CachyOS + Fish, Bash/Zsh kept in parity) and Windows (Pure PowerShell 7 + Strong Linux vibes)

> **Machine set up before 2026-12-24?** Follow [MIGRATION.md](MIGRATION.md) when you pull.

- Clone the repo into `~/.dotfiles` (keep `.git`: `--set-git-filters` needs it)
- Read `linux/install.sh` carefully and adapt it to your needs

*Then just run it:*

#### Linux

```bash
./linux/install.sh --all
```

#### Windows
> Actually outdated

```powershell
# Allows unsigned scripts on current terminal
Set-ExecutionPolicy Bypass -Scope Process
./win/install.ps1
```

#### Map

| Path | What goes there |
|---|---|
| `configs/<app>/` | Everything linked into `$HOME`. An app with a single file can sit directly in `configs/` |
| `configs/shell/` | Bash, Zsh and Fish startup files (linked), and the `exports`, `aliases` and `functions` they source from the repo |
| `linux/scripts/` | Commands, on `PATH`, and `common.bash`, the helpers they source |
| `linux/install/` | The parts of `install.sh`, and `links.conf`, the table of links |
| `linux/packages/` | Packages to install and remove, one list per manager |
| `linux/system/` | Files copied to `/etc`, with the same path as on the system |
| `linux/notes.md` | How-tos |
| `win/` | Windows installer, profile and terminal settings |
| `assets/wallpapers/` | Wallpapers, copied to `/usr/share/wallpapers/bretema` |

#### Add something

- *Config*: put it in `configs/<app>/`, add a line to `linux/install/links.conf`, run `./linux/install.sh -l`
- *Script*: put it in `linux/scripts/` and make it executable
- *Package*: add it to a list in `linux/packages/`, run `./linux/install.sh -i`
- *System file*: put it in `linux/system/`, copy it with `sys_copy` in `linux/install/setup.sh`, run `./linux/install.sh -s`

#### References

- https://ricoberger.de/cheat-sheets/yazi/

#### ToDo

- [ ] Try to update the windows scripts.
- [ ] https://github.com/shapeshed/dotfiles/blob/main/local/bin/toggle-theme

#### HELPERS

-  *SSH KeyGen*

    ```bash
    ssh-keygen -t ed25519
    wl-copy < ~/.ssh/id_ed25519.pub
    ```
