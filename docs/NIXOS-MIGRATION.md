# gardenpc NixOS migration spec

Historical cutover record. The inventory, package versions, and restore steps
below reflect the migration plan. See the [repository README](../README.md) and
[post-cutover decisions](#post-cutover-decisions) for the current setup.

Inventory from 2026-12-02. The proposed install starts with the existing work and desktop workflows, then adds applications where there is a clear use for them.

## Inventory

- **Machine** — GEEKOM A6, BIOS 2.40_6800H, Rembrandt Radeon iGPU (1002:1681), Intel AX210 Wi-Fi, Realtek RTL8125 Ethernet. Fedora Silverblue 45, Linux 7.3.6, Mesa 26.2.7. One internal 476.9 GiB NVMe with EFI, ext4 boot and Btrfs. The current deployment uses Chrome Beta and a locally layered Swayward beta.
- **Desktop** — Swayward and Sway, Noctalia, Foot and Nautilus. HDMI-A-1 on the left at scale 1, HDMI-A-2 on the right at scale 1.875. The displays advertise 1920×1200 and 3840×2160 respectively. Verify active refresh and mode before testing. Keep GB keyboard, workspace assignments, and SMSL/Echo audio shortcuts. [Desktop config](../swayward/.config/swayward/config.kdl)
- **Host additions** — binutils, brightnessctl, Distrobox, Font Awesome, Foot, GCC/C++, Git, Git LFS, Chrome, grim, lm-sensors, make, Noctalia, playerctl, rclone, slurp, smartmontools, Steam controller udev rules, Stow, Sway/Swayward, tmux, wlr-randr, wlr portal, xdg-terminal-exec, Xwayland Satellite and zsh. Deployment metadata includes both the current and previous installs.
- **Local tools** — mise has bat, btop, eza, fastfetch, fd, fzf, gcloud, gdu, gh, debrief, mdroots, ramble, zk, glow, jj, just, lazygit, marp-cli, Neovim, Node, Prettier, ripgrep, ShellCheck, shfmt, SQLite, Taplo, tokei, Tree-sitter, uv, Yazi and zoxide. Local binaries and npm globals include Codex, Rex, mu, mule, murmur, museum, muzzle, Ruff, ty, bash-language-server, TypeScript, typescript-language-server and VS Code language servers. The repo has pi extensions. Confirm pi's install source if it is still used.
- **Apps outside Flatpak** — ChatGPT desktop launcher invokes a Distrobox named `chatgpt`. Chrome PWAs include Meet, Chat, Drive, Teams and YouTube. The AppImages directory contains no binaries.
- **Services and state** — On-disk enabled links for GDrive and both Dropbox mounts, GDrive warmup, Flatpak updates, Cider watchdog, sensor logger, `dev` Toolbox start, Podman and Rex sockets, and Museum timer. Noctalia is wired to the Sway session target. Fedora had a PostgreSQL 17 Quadlet and a rootless `pg_data` volume, alongside three anonymous volumes.

### Installed Flatpaks

Scope and origin are from the local installation. Satty is on its custom v0.22.0 branch. All other entries use the stable branch.

| App | ID | Scope | Origin |
| --- | --- | --- | --- |
| Pods | `com.github.marhkb.Pods` | system | flathub |
| Flatseal | `com.github.tchx84.Flatseal` | system | fedora |
| Blanket | `com.rafaelmardojai.Blanket` | system | flathub |
| RustDesk | `com.rustdesk.RustDesk` | system | flathub |
| pwvucontrol | `com.saivert.pwvucontrol` | system | flathub |
| Steam | `com.valvesoftware.Steam` | system | flathub |
| Visual Studio Code | `com.visualstudio.code` | system | flathub |
| Shortwave | `de.haeckerfelix.Shortwave` | system | flathub |
| Memorado | `im.bernard.Memorado` | system | flathub |
| Warehouse | `io.github.flattool.Warehouse` | system | flathub |
| Valuta | `io.github.idevecore.Valuta` | system | flathub |
| BMI | `io.github.philippkosarev.bmi` | system | flathub |
| Mission Center | `io.missioncenter.MissionCenter` | system | flathub |
| Gear Lever | `it.mijorus.gearlever` | system | flathub |
| Fedora Media Writer | `org.fedoraproject.MediaWriter` | system | fedora |
| Calculator | `org.gnome.Calculator` | system | fedora |
| Calendar | `org.gnome.Calendar` | system | fedora |
| Characters | `org.gnome.Characters` | system | fedora |
| Connections | `org.gnome.Connections` | system | fedora |
| Contacts | `org.gnome.Contacts` | system | fedora |
| Déjà Dup Backups | `org.gnome.DejaDup` | system | fedora |
| Extensions | `org.gnome.Extensions` | system | fedora |
| Logs | `org.gnome.Logs` | system | fedora |
| Image Viewer | `org.gnome.Loupe` | system | fedora |
| Maps | `org.gnome.Maps` | system | fedora |
| Sushi | `org.gnome.NautilusPreviewer` | system | fedora |
| Document Viewer | `org.gnome.Papers` | system | fedora |
| Camera | `org.gnome.Snapshot` | system | fedora |
| Sound Recorder | `org.gnome.SoundRecorder` | system | fedora |
| Text Editor | `org.gnome.TextEditor` | system | fedora |
| Weather | `org.gnome.Weather` | system | fedora |
| Iotas | `org.gnome.World.Iotas` | system | flathub |
| Disk Usage Analyzer | `org.gnome.baobab` | system | fedora |
| Clocks | `org.gnome.clocks` | system | fedora |
| Fonts | `org.gnome.font-viewer` | system | fedora |
| Inkscape | `org.inkscape.Inkscape` | system | flathub |
| Krita | `org.kde.krita` | system | flathub |
| LibreOffice | `org.libreoffice.LibreOffice` | system | fedora |
| pgAdmin 4 | `org.pgadmin.pgadmin4` | system | flathub |
| Satty | `org.satty.Satty` | user | satty-origin |
| Cider | `sh.cider.Cider` | user | flathub |

User overrides exist for VS Code, Cider, Chrome, Zoom and global settings. Chrome and Zoom are absent from the installed Flatpak list.

## Proposed clean install

Use [Martin's flake](../../Projects/martin-dotfiles/nix/flake.nix) and [Linux modules](../../Projects/martin-dotfiles/nix/modules/linux/) for the host/base/desktop split. The migration spec linked by his Nix README is ignored and absent locally. Use the NixOS 26.11 stable release branch and lock nixpkgs. Select the latest kernel available in that revision with `pkgs.linuxPackages_latest`. Generate gardenpc's own hardware config. Use NixOS for system provisioning and keep Stow for existing user dotfiles.

| Install for the trial | Selection |
| --- | --- |
| Hardware and session | AMD firmware and Mesa, NetworkManager, Bluetooth, PipeWire/WirePlumber, Swayward, Noctalia Shell, Noctalia Greeter via greetd, Foot, Luciole as the proposed file manager, Xwayland Satellite, GTK and wlr portals. Retain Sway as a diagnostic fallback. Pin Swayward and Noctalia separately if required by availability. |
| Desktop commands | brightnessctl, playerctl, grim, slurp, wl-clipboard, wlr-randr, xdg-terminal-exec, libnotify, Font Awesome and configured fonts. Install native Satty (`pkgs.satty`) for screenshot annotation. |
| Work | Native Google Chrome Stable with unfree permission, Meet/Chat/Drive/Teams PWAs, Zoom (`pkgs.zoom-us`) with the wlroots portal, native VS Code (`pkgs.vscode`), rclone with FUSE for the three mounts. Use a fresh Stable profile and migrate supported data via sync/export from Beta. |
| CLI and development | Git/Git LFS, zsh, Stow, tmux, Neovim, Python, Node, rsync, ripgrep, fd, fzf, SQLite, uv, GCC/C++ and Make. Restore Codex and Rex. Enable rootless Podman via `virtualisation.podman.enable = true`, as in [Martin’s base module](../../Projects/martin-dotfiles/nix/modules/linux/base.nix). Use per-project container definitions where needed. |
| Diagnostics | lm-sensors, smartmontools, the sensor logger, and Vulkan diagnostics. |
| Music and gaming | Install native Cider (`pkgs.cider-2`) and enable Steam with `programs.steam.enable = true`. Verify Steam Input and 32-bit graphics support. Use a fresh Cider profile and reinstall Steam games. Steam Cloud can restore saves for supported titles. |
| Office and ChatGPT | Install ONLYOFFICE Desktop Editors (`pkgs.onlyoffice-desktopeditors`) and ChatGPT Desktop (`pkgs.chatgpt`) from Nixpkgs 26.11. Use ONLYOFFICE for local office documents and use the Nix-installed ChatGPT launcher. |

The Flatpak inventory documents the Fedora source system. Use a native NixOS install with Podman directly, and omit Flatpak, Toolbox, Distrobox and their startup or updater units. Defer the Fedora/GNOME bundle, Flatpak managers, extra monitoring tools, creative apps, and secondary media apps until a workflow calls for one. LibreOffice, pgAdmin, PostgreSQL 17, and the ChatGPT Distrobox stay in the source inventory only. Preserve any needed ChatGPT container data before retiring its launcher and updater. The system flake installs Pi and the mu-crew tools. Use the root dev shell for the dotfiles language servers. Restore additional mise tools when their workflows are confirmed. Verify native package availability for any additional apps.

Use a pinned [Luciole upstream Nix flake](https://github.com/noctalia-dev/luciole/blob/main/flake.nix) if the locked stable package set lacks it. Point Super+F and the directory default at Luciole. Port the two image clipboard actions to [Luciole custom scripts](../scripts/.local/share/luciole/scripts/) and retain ImageMagick and wl-clipboard. Keep the existing portal routing for the initial trial. Standalone Nautilus/GVfs was the proposed fallback during cutover.

Preserve the Wi-Fi power-save setting used for calls, Europe/London, the existing login and numeric UID, and the display and input configuration. Start with zram and review the Fedora overrides after baseline testing. Those overrides specified zstd, logical size equal to RAM, a half-RAM resident cap, swap priority 100 and custom VM sysctls.

## App versions at cutover

Fedora versions were read from the running host on 2026-12-03. The NixOS column uses the official x86_64 package index for [NixOS 26.11 build 743.3fa8acbc070d](https://releases.nixos.org/nixos/26.11/nixos-26.11.743.3fa8acbc070d). The index checksum matched the release page. These are reference versions. Evaluate the final lockfile before installation to confirm what gardenpc will actually install.

| App or component | Fedora 45 today | NixOS 26.11 reference |
| --- | --- | --- |
| Chrome | 159.0.8154.33 Beta, RPM | 158.0.8127.88 Stable |
| Zoom | Uninstalled | 7.2.5.6661 |
| VS Code | 1.149.0, Flatpak | 1.147.0 |
| Cider | 4.0.17, Flatpak | 4.0.17 |
| Steam | 1.0.0.87, Flatpak launcher | 1.0.0.87 launcher, with GE-Proton11-12 available |
| Office suite | LibreOffice 26.8, Flatpak | ONLYOFFICE Desktop Editors 10.0.0 |
| ChatGPT Desktop | Distrobox RPM, version unverified | 26.1117.41037 |
| Satty | 0.22.0, custom Flatpak | 0.22.0 |
| Foot | 1.28.0 | 1.28.0 |
| Noctalia Shell | 5.6.0 | 5.6.0 |
| Graphical greeter | GDM 51.1.1 installed | Noctalia Greeter 1.7.1 |
| GUI file manager | Nautilus 51.1 | Luciole, upstream flake. Upstream lists 0.1.0 at time of check. Confirm the input revision when locking. |
| Swayward | 26.10.0 beta 3 | Upstream commit `a93614a59f0e`, pinned in the flake |
| Sway | 1.12 | 1.12 |
| Swaylock | 1.8.6 | 1.8.6 |
| Swaywardlock | Unverified | Upstream commit `8516168c546f`, pinned in the flake |
| Xwayland Satellite | 0.8.3 | 0.8.3 |
| Codex CLI | 0.173.0, npm | 0.171.0 |
| Neovim | 0.12.6 | 0.12.6 |
| Node.js | 26.13.1, mise | 24.22.3 |
| Python | 3.15.2 | 3.14.10 |
| Git | 2.56.1 | 2.56.1 |
| tmux | 3.8 | 3.8 |
| uv | 0.13.10 | 0.13.10 |
| Podman | 6.2.1 | 6.2.1 |
| rclone | 1.75.2 | 1.76.0 |
| PipeWire | 1.6.12 | 1.6.11 |
| Kernel | 7.3.6 | 7.3.7 via `linuxPackages_latest` |
| Mesa | 26.2.7 | 26.3.1 |
| AMD firmware | 20261124 | 20261124 via `linux-firmware` |

Steam updates the client separately from the launcher. For Zoom, verify audio, video, and sharing in Swayward. The Zoom Web App remains available in Chrome. [Luciole upstream version](https://github.com/noctalia-dev/luciole/blob/main/VERSION)

## Setup and cutover

### 1. Prepare while Fedora is running

- Record the existing login and numeric UID with `id`. Record the active monitor modes and refresh, audio devices, enabled user units, container recipes, and any needed volume ownership. Capture a display failure log if the problem recurs before cutover.
- Back up to storage separate from the internal NVMe. Include home and project checkouts, untracked dotfiles and user units, SSH and rclone configuration, Chrome bookmarks and profile exports, VS Code settings and extensions, Cider settings, agent state, and the sensor database. All Steam data, including local saves, was excluded from the backup. Exclude the contents of mounted cloud directories. Retain app data selectively and use fresh native app profiles. PostgreSQL and pgAdmin are outside the restore plan. Keep any old database files you want as an offline archive before the wipe.
- Open representative files from the backup and test restoring a small sample. Prepare and boot a NixOS 26.11 USB in UEFI mode. Confirm network access and identify the target NVMe by model, capacity, and serial with `lsblk -d -o NAME,SIZE,MODEL,SERIAL,TRAN`.
- Use the checked-in [gardenpc flake](../nix/flake.nix) as the starting point. Run `nix flake lock` from `nix/` on a machine with Nix and retain the generated lockfile before installation. Define the normal user with the recorded UID and `wheel` access, NetworkManager, systemd-boot, AMD graphics, the latest kernel from the locked stable revision, and the selected desktop and app modules. Set `system.stateVersion = "26.11"` for this fresh install. Enable flakes. Keep the config accessible from the live USB environment and replace the hardware placeholder after mounting the target filesystems. The placeholder blocks system builds until it is replaced. Resolve package availability and licensing before wiping where possible.

#### Recorded Fedora baseline

- Checked 2026-12-03. User `hadijatrojer` has UID and GID 1000. Boot firmware is UEFI. The internal target is the 476.9 GiB WPBSNM8-512GMP NVMe. Reconfirm its serial in the live environment.
- Swayward reported HDMI-A-1 at 1920×1200, 59.950 Hz, scale 1 and HDMI-A-2 at 3840×2160, 30.000 Hz, scale 1.875. Use those active modes for the first AMD comparison.
- Default output is SMSL USB Audio, default input is the Razer Seiren V3 Mini, and PipeWire sees the Vitade webcam. Fedora was running Linux 7.3.6, Mesa 26.2.7 and AMD firmware 20261124.
- Live user-service review found both Dropbox mounts running and GDrive failing with `invalid_grant`. Leave GDrive and its warmup timer disabled on NixOS pending reauthorization.

#### Backup completed on 2026-12-03

- The filtered home backup is at `bubba:~/backups/gardenpc-fedora-2026-12-03-072746/home/`. Its parent is private, contains `excludes.txt`, and occupied about 20 GiB after the copy.
- Restored and byte-compared the runbook, Nix flake, and Git `HEAD`. The restored sensor database passed SQLite `quick_check`. The checksum comparison showed 13 files changing in the live Chrome and Codex profiles. The backup reflects the copy window for those files.
- Steam, caches, cloud mounts, container storage, and the Swayward build directory were excluded. Use the saved exclusion list if refreshing the backup. Keep a way to reach Bubba after booting the installer, and verify that access before wiping Fedora.

#### Checks still needed before the wipe

- Prepare an x86_64 installer USB and verify the ISO against its published SHA-256. An official [26.11 release build](https://releases.nixos.org/nixos/26.11/nixos-26.11.743.3fa8acbc070d) publishes the minimal and graphical images and their hashes. Boot it and check networking.
- Lock the flake and verify the chosen packages on the locked revision, including native Cider and the compositor inputs. Fedora has no Nix installation. Use the live USB or another Nix machine to validate before erasing Fedora.

### 2. Replace Fedora on the internal NVMe

This step erases Fedora and all data on the internal disk. Check the NVMe identifier and access to the verified Bubba backup before changing the partition table. Use the [NixOS manual installation guide](https://nixos.org/manual/nixos/stable/#sec-installation-manual) for partitioning and formatting.

1. Create a GPT layout with a 1 GiB FAT32 EFI system partition (`NIXOS_EFI`) and Btrfs for the remaining space, matching the installed gardenpc layout. Use Martin’s four subvolumes: `@` for root, `@home` for home, `@nix` for the Nix store, and `@log` for system logs. Use zram for swap. The original guide is absent locally, so the commands below follow his checked-in mount layout. [Martin’s hardware configuration](../../Projects/martin-dotfiles/nix/hosts/linuxpc/hardware-configuration.nix)

   From the UEFI live USB, identify the disk and verify that its partitions are unmounted. The example uses the observed internal drive name. Set `target_disk` to the confirmed NVMe name from the live environment. Run each block in the same Bash shell.

   ```bash
   lsblk -o NAME,PATH,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINTS
   test -d /sys/firmware/efi/efivars
   target_disk=/dev/nvme0n1
   lsblk -o PATH,SIZE,MODEL,SERIAL,MOUNTPOINTS "$target_disk"
   ```

   After confirming the disk and the backup, create and format the new partitions. Stop if any command fails or the listed partition paths differ.

   ```bash
   sudo parted --script --align optimal "$target_disk" \
     mklabel gpt \
     mkpart ESP fat32 1MiB 1025MiB \
     set 1 esp on \
     mkpart NixOS btrfs 1025MiB 100%
   sudo partprobe "$target_disk"
   sudo udevadm settle
   esp_partition="${target_disk}p1"
   btrfs_partition="${target_disk}p2"
   lsblk -o PATH,SIZE,PARTLABEL,PARTTYPE "$target_disk"
   sudo mkfs.fat -F 32 -n NIXOS_EFI "$esp_partition"
   sudo mkfs.btrfs -f -L nixos "$btrfs_partition"
   ```

   Create the subvolumes and mount the installed layout. The checked-in host config uses `noatime` and `compress-force=zstd:1` on all four Btrfs mounts. Btrfs shares the compression setting across subvolumes of the same filesystem.

   ```bash
   sudo mount -o subvolid=5 "$btrfs_partition" /mnt
   sudo btrfs subvolume create /mnt/@
   sudo btrfs subvolume create /mnt/@home
   sudo btrfs subvolume create /mnt/@nix
   sudo btrfs subvolume create /mnt/@log
   sudo umount /mnt

   sudo mount -o subvol=@,compress=zstd:1 "$btrfs_partition" /mnt
   sudo mkdir -p /mnt/{home,nix,var/log,boot}
   sudo mount -o subvol=@home,compress=zstd:1 "$btrfs_partition" /mnt/home
   sudo mount -o subvol=@nix,compress=zstd:1 "$btrfs_partition" /mnt/nix
   sudo mount -o subvol=@log,compress=zstd:1 "$btrfs_partition" /mnt/var/log
   sudo mount -o umask=0077 "$esp_partition" /mnt/boot
   findmnt -R /mnt
   ```
2. Generate the hardware configuration from those mounts. Copy the contents of the checkout’s `nix/` directory into `/mnt/etc/nixos` and replace its placeholder with the generated module at the path imported by the `gardenpc` configuration. Check all five mount entries against `findmnt -R /mnt` and their device UUIDs against `lsblk -f`. Confirm that systemd-boot uses `/boot` as its EFI mount point. Keep the generated hardware module in the flake source. If that source is a Git checkout, stage new Nix files so Nix can see them.
3. Install the locked host and set the normal user's password before rebooting. The commands assume the existing login is `hadijatrojer`.

   ```sh
   sudo nixos-generate-config --root /mnt
   # Merge the prepared flake with the generated hardware module before installing.
   sudo nixos-install --flake /mnt/etc/nixos#gardenpc
   sudo nixos-enter --root /mnt -c 'passwd hadijatrojer'
   ```

4. Reboot, remove the installer USB, and check that the internal disk boots. At Noctalia Greeter, verify the GB keyboard layout and that both Swayward and Sway appear. Log in to Swayward. Keep a virtual console available for recovery and verify networking and the kernel with `uname -r`. If the greeter fails, inspect `sudo journalctl -b -u greetd` from the console. Keep this bootable NixOS generation before changing desktop or kernel configuration.

### 3. Restore into a clean home

Use the Fedora backup as a source for selected files. Keep its directory tree on Bubba and copy into the new NixOS home in small batches. Martin hit a `sway-session.target` conflict and moved session ownership to the NixOS Sway module, with extra services added declaratively. Here, a restored user unit of the same name can take precedence over the NixOS unit. [Martin’s target fix](https://github.com/martintrojer/dotfiles/commit/323c71a4265f7d41f98bc6ae6b83a325cfed224c)

| Restore selectively | Leave in the backup |
| --- | --- |
| Projects, documents, media, SSH and rclone configuration, selected agent and sensor data | Fedora `/etc`, `/var`, package state, and a wholesale home or dot-config restore |
| Selected app exports and settings, browser bookmarks | Flatpak app trees and overrides, stale Chrome PWA launchers, the Distrobox ChatGPT desktop entry, and old MIME defaults |
| A fresh dotfiles checkout and reviewed local edits | Restored Stow symlinks, old `~/.local/bin` wrappers, mise shims and tool directories, old npm globals, LuaRocks, and container storage |
| Reviewed service definitions for cloud mounts, the sensor logger, and any retained agents | All old systemd unit directories, masks, drop-ins, and enablement links, including `~/.config/systemd/user` and `~/.local/share/systemd/user`. Also leave out `~/.config/environment.d`, old portal overrides, and `~/.config/containers/systemd`. Keep Fedora’s `gamemode.ini` and any Muzzle probe units in the backup. |

The Fedora backup contains the old `sway-session.target` and `noctalia.service`, plus enablement links that point into `/var/home` or at Fedora’s `/usr/lib/systemd/user/podman.socket`. Recreate desired units and enablement on NixOS. Let NixOS supply the session target, Noctalia, and portal units. The cutover skipped the former Fedora `systemd` Stow module. For retained units, review executable paths, timers, dependencies, and ownership before copying or porting individual files.

Regenerate Rex’s socket and service together if enabling Rex. Fedora used `/var/home/hadijatrojer`, while this NixOS install uses `/home/hadijatrojer`. Check socket paths and enablement links as well as `ExecStart`. Check that the Museum timer uses the Nix-provided executable after crew initialization. Review local fonts separately. Foot’s Geist Mono is already declared by NixOS.

Before logging in with the restored configuration, run these checks from a TTY as the normal user. A home-directory fragment or drop-in for a NixOS-owned unit is a restore conflict. Move it back outside the active home tree, reload the manager, and repeat the checks.

```sh
systemctl --user daemon-reload
systemctl --user show -p FragmentPath -p DropInPaths \
  sway-session.target noctalia.service xdg-desktop-portal.service \
  xdg-desktop-portal-wlr.service podman.socket
systemctl --user list-unit-files --state=enabled,masked
systemctl --user --failed
type -a node npm code google-chrome noctalia podman
```

After login, check `systemctl --user status sway-session.target noctalia.service` and exercise a file picker and screen share to activate the portals. Verify that the expected NixOS binaries are first for the packaged apps.

### 4. Set up the desktop and restore data

1. Restore the dotfiles checkout to `~/dotfiles` and copy selected state from the backup. Preview the modules with `stow -nv -t "$HOME" sway swayward foot noctalia zsh nvim tmux` from the repo root. Resolve collisions, then repeat with `stow -v`. Review the user units individually before enabling them. Leave the PostgreSQL Quadlet, Toolbox service, Flatpak timer, and legacy ChatGPT launcher out of the new setup.
2. Use package paths or an explicit systemd user PATH for Noctalia, rclone warmup, sensor logging and agent services. Check the Satty launcher. Run `systemctl --user daemon-reload` after installing units and verify the intended timers and sockets. Restore the rclone config privately, then enable and test both Dropbox mounts. Retain `gdrive.service`, `rclone-warm-gdrive.service`, and `rclone-warm-gdrive.timer` as reviewed unit definitions. Leave the GDrive mount and warmup timer disabled at cutover, with no restored enablement links. Fedora logged `invalid_grant`. After GDrive access is fixed, test `rclone lsd GDrive:`, then enable the mount and warmup timer. Regenerate Rex and Museum, retain the sensor timer, and enable the Podman socket only when a tool needs its API.
3. Bind Super+F to the shared file-manager launcher and set the directory default with `xdg-mime default dev.noctalia.luciole.desktop inode/directory`. Stow `scripts` to install the two Luciole image clipboard actions. Use **Scripts → Copy image contents** on a selected image, or **Scripts → Paste clipboard image** on the folder background. Start Swayward with Noctalia and verify session environment and portal activation.
4. Sign into Chrome Stable with a fresh profile and recreate the work PWAs. Restore native VS Code settings and extensions. NixOS supplies Node.js, Codex, Pi, and the mu-crew tools. Test rootless Podman separately with `podman run --rm docker.io/library/alpine:latest true`. Start native Cider with a fresh profile and sign in. Leave `~/.config/sh.cider.genten` and the Flatpak OTA state in the backup. On Martin’s host, restoring that state made native Cider fail with “Failed to construct 'URL': Invalid URL.” Check that any Cider launcher runs `cider-2` and verify the NixOS Cider watchdog timer is waiting after login. Sign into Steam, reinstall a test game, and test it in Swayward. The backup omitted all Steam data. Sign into ChatGPT and open representative files in ONLYOFFICE.

Keep Swayward, Swaywardlock, and Luciole following the host flake’s `nixpkgs` when updating inputs. Martin saw GLIBC/Mesa mismatches when Swayward and Swaywardlock used a different nixpkgs revision from the host graphics stack. Use PATH-resolved Bash for future Make recipes that require Bash.

### 5. Validate and recover

- Check both HDMI outputs with the existing cables and refresh rates. Exercise display sleep/wake, suspend/resume, display mode changes, and a real Meet call with video and screen sharing. Record kernel, Mesa, and firmware versions. Keep `journalctl -k -b` excerpts around any AMDGPU timeouts. If the timeouts recur, compare against Linux 6.18 LTS on the same locked userspace, provided that kernel is available in the locked revision.
- Verify Luciole previews, both Dropbox mounts, image clipboard actions, Chrome and VS Code file dialogs, audio, and the Satty screenshot shortcut (capture, annotate, save, and copy). Verify sensor writes, Cider playback and media keys, and a Steam game with a controller. Test Zoom audio, camera, and screen sharing. Use the Zoom Web App in Chrome if the desktop client has trouble.
- For later changes, build from the maintained checkout with `nix build --no-link "$HOME/dotfiles/nix#nixosConfigurations.gardenpc.config.system.build.toplevel"`, then apply with `nh os switch "$HOME/dotfiles/nix"`. For a boot-only change, run `sudo nixos-rebuild boot --flake "$HOME/dotfiles/nix#gardenpc"`. `/etc/nixos` is the installer copy, not the maintained flake. To roll back, select the previous generation from systemd-boot. Keep the installer USB and access to the Bubba backup for recovery. If no generation boots, boot the USB, remount root and EFI, repair the flake or reinstall from the backup copy.

### Post-cutover decisions

- Run `sudo root-drift` to compare the live Btrfs root with the read-only baseline snapshot at `/.root-clean`. It reports changes without writing to either filesystem. Exit status 0 means clean, 1 means differences, and 2 means the audit could not run.

- The PostgreSQL Quadlet, container, image, and live `pg_data` volume were removed from gardenpc. The private SQL recovery dump is kept outside the checkout under `~/.local/state/postgres-retired-*/`. Keep Podman for other workloads.
- On 2026-12-10, gardenpc moved both Dropbox mounts, Google Drive, Rex, and the
  sensor logger into the [NixOS host module](../nix/hosts/gardenpc/default.nix).
  Google Drive is enabled at graphical login and needs reauthorization with
  `rclone config reconnect GDrive:`. The warmup timer was retired. Museum keeps
  its user-local timer, installed by `museum init` through `crew-init`.
- The same cleanup removed system-wide `nodejs`, `sqlite`, `tokei`, and
  `swaywardlock`. Both compositors use Noctalia's lock action. The dotfiles dev
  shell supplies `nodejs-slim` for language servers, and SQLite and tokei are
  available on demand.
- Recreate the Chrome web apps from Chrome when ready. Do not restore the Fedora launchers that call `/var/home/hadijatrojer/.local/bin/chrome-launch`.
