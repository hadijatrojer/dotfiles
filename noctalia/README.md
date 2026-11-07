# Noctalia

This Stow module sets the idle behavior for Sway and Swayward and puts apps
launched from Noctalia in their own systemd services. Appearance starts from
Noctalia's defaults, with GUI preferences saved in its own state directory.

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
  ten minutes.

Check the shortcuts, notifications, lock and unlock, and logout in each
compositor.
