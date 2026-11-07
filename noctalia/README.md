# Noctalia

This Stow module tracks the desktop preferences for Sway and Swayward,
including the bar, widgets, theme mode, lock screen, wallpaper, and idle
behavior. Apps launched from Noctalia run in their own systemd services.

Noctalia saves GUI changes in `~/.local/state/noctalia/settings.toml`, which
takes precedence over the stowed file. To track later GUI changes, run
`noctalia config export merged` to a temporary file and review the diff
before copying the preferences into `dotfiles.toml`. Keep credentials and
machine-specific runtime state out of Git.

On an existing Fedora Atomic host, layer Noctalia first:

```bash
rpm-ostree install --idempotent noctalia
```

Preview `stow -nv noctalia sway swayward systemd nautilus`. If Stow reports
existing local files, back them up and reconcile them before applying.
Reboot into the new deployment and apply the dotfiles before starting a
Noctalia session. Run `systemctl --user daemon-reload`, then log out and
back in to start the shell with the compositor environment.

- Super+Space opens the launcher, Super+V opens clipboard history, and
  Ctrl+Alt+L locks the session.
- On Sway, Super+Tab opens window search. Swayward uses its compositor
  window switcher on that chord.
- XF86Tools opens a small desktop action menu shared by both compositors.
- The idle defaults lock after five minutes and turn the display off after
  ten minutes. The default wallpaper uses a home-relative path so the file
  can be supplied locally.

Check the shortcuts, notifications, lock and unlock, and logout in each
compositor.
