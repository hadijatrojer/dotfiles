# Noctalia

This Stow module tracks the desktop preferences for Sway and Swayward,
including the bar, widgets, theme mode, lock screen, wallpaper, and idle
behavior. Apps launched from Noctalia run in their own systemd services.

Noctalia saves GUI changes in `~/.local/state/noctalia/settings.toml`, which
takes precedence over the stowed file. To track later GUI changes, run
`noctalia config export merged` to a temporary file and review the diff
before copying the preferences into `dotfiles.toml`. Keep credentials and
machine-specific runtime state out of Git.

Gardenpc's NixOS desktop module installs Noctalia and runs its user service
under `sway-session.target`. Preview the user settings with
`stow -nv --no-folding noctalia` before applying them. Reload preferences with
`noctalia msg config-reload`.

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
