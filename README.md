# proton-drive-bridge

A systemd + rclone bridge that mounts Proton Drive as a FUSE filesystem at `~/ProtonDrive`.

This repository is a git submodule of
[Proton-on-Gnome-Online-Accounts](https://github.com/terraceonhigh/Proton-on-Gnome-Online-Accounts),
which integrates Proton services into GNOME Online Accounts (GOA). The GOA provider for
Proton Drive depends on this bridge to supply the mount daemon.

## What this bridge does

- Mounts a configured `proton:` rclone remote at `~/ProtonDrive` via FUSE
- Exposes the mount as a systemd template service (`proton-drive-bridge@.service`)
- The parent project's GOA provider checks for the mount at `~/ProtonDrive` to determine
  health via `goa_proton_drive_mount_exists()`

## Prerequisites

1. **rclone** installed and available in `$PATH`
   ```
   # Arch Linux
   sudo pacman -S rclone

   # Debian/Ubuntu
   sudo apt install rclone

   # Or via the official installer
   curl https://rclone.org/install.sh | sudo bash
   ```

2. A **`proton:` remote** configured via `rclone config`
   ```
   rclone config
   # Choose "New remote", name it "proton", select "Proton Drive" as the type,
   # and follow the authentication prompts.
   ```

3. **fuse3** (or **fuse**) installed, with `fusermount` / `fusermount3` in `$PATH`

## Installation

Run the provided install script to install the systemd unit and set up the mount point:

```bash
bash install.sh
```

This will:
- Create `~/ProtonDrive` if it does not exist
- Install `proton-drive-bridge@.service` to `~/.config/systemd/user/`
- Reload the systemd user daemon

## Starting and stopping

The parent project ships the systemd template service and manages it via the GOA provider.
You can also control it manually:

```bash
# Start the mount (replace USERNAME with your login name)
systemctl --user start proton-drive-bridge@USERNAME.service

# Stop the mount
systemctl --user stop proton-drive-bridge@USERNAME.service

# Enable at login
systemctl --user enable proton-drive-bridge@USERNAME.service
```

The service uses `%i` as the instance identifier (your username) and `%h` for your home
directory, so a single unit file works for any user.

## Files

| File | Description |
|------|-------------|
| `proton-drive-bridge@.service` | Systemd template unit that mounts Proton Drive via rclone |
| `install.sh` | Convenience script to install the unit and create the mount point |
| `setup-proton-mount.sh` | Legacy standalone setup script (writes its own unit inline) |

## How it works

1. `ExecStartPre` creates `~/ProtonDrive` if missing
2. `ExecStart` runs `rclone mount proton: ~/ProtonDrive --vfs-cache-mode writes --daemon`
3. `ExecStop` unmounts cleanly with `fusermount -u ~/ProtonDrive`
