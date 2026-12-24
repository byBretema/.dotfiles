
# Linux Notes
> I use Arch btw!

## CHEATSHEET

### Avoiding app autostart

https://bbs.archlinux.org/viewtopic.php?pid=2169885#p2169885


```shell
disable_autostart() {
    fp="$HOME/.config/autostart/$1.desktop"
    rm $fp              # Get rid of the actual autostart
    touch $fp           # Create a file to block the space
    sudo chattr +i $fp  # Avoid any app to modify the file
}

# i.e.
disable_autostart "electron"
```

## GPU SELECTION

Handled by `envycontrol` (`envy-tui` as front-end). Covers hybrid laptops with an Intel or AMD iGPU plus an Nvidia dGPU; a dedicated AMD GPU is not handled.

```shell
envycontrol -q                  # current mode
sudo envycontrol -s integrated  # iGPU only, Nvidia off
sudo envycontrol -s hybrid      # iGPU default, Nvidia via PRIME offload (add --rtd3 for power saving)
sudo envycontrol -s nvidia      # Nvidia only
sudo envycontrol --reset        # revert envycontrol changes
```

Reboot after switching.

## DRM-COLORTEMP — Screen Temperature

A workaround for color temperature control on COSMIC DE (until native gamma lands). Uses direct DRM manipulation via TTY switching.

### Usage

| Action | Keys |
|--------|------|
| Auto (time-based) | `Ctrl+Alt+F3` then back to your TTY |
| Force warm (night) | `Ctrl+Alt+F4` then back |
| Force cool (day) | `Ctrl+Alt+F5` then back |

After switching to the monitor TTY, immediately switch back — the daemon applies gamma when COSMIC releases the DRM lock.

### Config

`/etc/default/drm-colortemp.conf` (copied by `install.sh -s` from `linux/system/etc/default/drm-colortemp.conf`)

| Key | Default | Description |
|-----|---------|-------------|
| `DAY_TEMP` | 6500 | Daytime temperature (K) |
| `NIGHT_TEMP` | 3000 | Nighttime temperature (K) |
| `SUNSET_HOUR` | 20 | When to switch to night |
| `SUNRISE_HOUR` | 8 | When to switch to day |


## MX MASTER 3 — Solaar Setup

After running `install.sh -l`:

1. **Log out and back in** — Solaar autostarts via XDG desktop file
2. **Open Solaar GUI** — find your MX Master 3, click the padlock icon to unlock diversion mode
3. **Set "Mouse Gesture Button" → "Mouse Gestures"** — enables directional gesture events
4. Verify rules.yaml is linked: `~/.config/solaar/rules.yaml`

Solaar's `KeyPress` actions work on Wayland via uinput. The gesture rules live in `~/.config/solaar/rules.yaml` (symlinked to `configs/solaar/rules.yaml`).

`config.yaml` is linked too. The `solaar-ids` git filter (`install.sh --set-git-filters`) strips `_config_cookie` and `_unitId` from what git sees; Solaar still matches the device by model and writes the IDs back.

## COSMIC — Get window app_id

Lists all running windows and their `app_id` (useful for tiling exception rules). The target app must be running to show up.

```shell
uv tool run cosmic-ext-window-helper state
```

## SSH_AUTH_SOCK not set

`configs/environment.d/10-ssh.conf` sets `SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/gcr/ssh`, a socket that only exists while `gcr-ssh-agent.socket` is enabled. `install.sh -s` enables it; by hand:

```shell
systemctl --user enable --now gcr-ssh-agent.socket
```

To verify:
```shell
echo $SSH_AUTH_SOCK
# Should output: /run/user/$UID/gcr/ssh
ssh-add -l
```

## SKIP-WORKTREE (local git changes)

Ignore local diffs on a tracked file (won't show in `git st`, won't be committed):
```shell
git update-index --skip-worktree <file>
```

To revert: `git update-index --no-skip-worktree <file>`

List all skipped files: `git ls-files -v | grep ^S`

## LOGIN KEYRING NOT UNLOCKED (cosmic-greeter)

After switching from GDM to `cosmic-greeter`, apps (Slack, etc.) prompt for the login keyring password unless `pam_gnome_keyring.so` is in the PAM stack of the session.

### Current setup (`install.sh -s`)

- `cosmic-greeter` starts the user session through greetd with `Service=login`, so the PAM module goes in `/etc/pam.d/login` (copied from `linux/system/etc/pam.d/login` when the module is missing; numbered backup kept as `/etc/pam.d/login.~N~`). Test a TTY login before logging out.
- `gnome-keyring-daemon.socket` stays enabled. Older notes masked it; `install.sh` removes that mask. The socket starts the daemon with the `secrets` and `pkcs11` components, and PAM unlocks it through the control socket, so no autostart entries are needed (`systemctl --user status gnome-keyring-daemon.service` shows it).

### Verify module installed

```shell
ls /usr/lib/security/pam_gnome_keyring.so
```

### Still prompting once per login?

`login.keyring`'s password differs from the login password (keyring predates a password change). Fix via Seahorse: login keyring, Change Password (set it to the login password), or delete `~/.local/share/keyrings/login.keyring` so PAM re-creates it with the login password (saved secrets are lost).

## SHELL ENV & PATH

- Shell variables live in `configs/shell/exports`, sourced by bash, zsh and fish.
- PATH entries are two lists there: `_PATH_FRONT` (before system folders) and `_PATH_BACK` (after). Each rc file only merges them; missing folders are skipped.
- `~/.config/environment.d` holds only what the whole graphical session needs (`10-ssh.conf`, `10-qt.conf`). COSMIC inherits PATH from the fish login shell, so PATH changes need a relogin.

## GIT CLEAN FILTERS

`install.sh --set-git-filters` registers filters in `.git/info/attributes` (local to each clone), so machine-specific values never show up in `git diff`:

- `solaar-ids`: Solaar device IDs (see above).
- `cosmic-rectangle`: the last screenshot rectangle in COSMIC Portal.
- `xkb-macbook`: only on the MacBook, hides its keyboard options.

Run it again when a filtered file moves. After adding or changing a filter, refresh the index: `git add --renormalize <file>`.

## AGENTS SYNC (~/agents)

`agents-sync.timer` (user unit, every 2 min) runs `linux/scripts/agents-sync`: commit, gitleaks check, rebase on the remote, push. It never force-pushes; on a conflict it aborts the rebase and sends a notification. `aiVaultSync` runs it by hand. `vault-check` lists stale tasks, merged PRs and dead links in the vault; Claude runs it once a day at session start.

```shell
systemctl --user list-timers agents-sync.timer
journalctl --user -u agents-sync.service -n 20
git -C ~/agents pull --rebase   # after a conflict notification
```

## PINNED CLONES

`install.sh -s` clones tpm and gdb-dashboard at a fixed commit and warns when upstream is ahead. To update, review upstream and bump the sha in the `pinned_clone` calls of `linux/install/setup.sh`.

## CAPS LOCK — keyd

Tap Caps Lock (under 150 ms) for Esc; hold it longer, or press another key with it, for Ctrl. Esc itself is unchanged. `keyd` (root service) applies it to every keyboard, below the compositor, so it works in TTYs too. Config: `/etc/keyd/default.conf`, copied by `install.sh -s` from `linux/system/etc/keyd/default.conf`.

```shell
sudo keyd reload           # apply config changes
sudo keyd monitor          # print key events (find key names)
systemctl status keyd
```
