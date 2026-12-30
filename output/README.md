# motty

> Fork of [dariogriffo/motty-debian](https://github.com/dariogriffo/motty-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**A desktop SSH client: terminal, SFTP, port forwarding, VNC/RDP and an AI
assistant in one native window.**

Start it from the application menu (Motty) or run `motty`. It is a GUI
application: it needs an X11 or Wayland session and has no command-line mode.

- Hosts import from OpenSSH config, PuTTY, MobaXterm and others; `ssh://`,
  `sftp://` and `telnet://` links open in Motty.
- Saved passwords go to an AES-256-GCM vault whose key lives in the desktop's
  Secret Service (gnome-keyring, KWallet...). Without one, Motty asks for a
  master password instead.
- It draws with Vulkan when `libvulkan1` and a GPU driver are installed, and
  on the CPU otherwise.
- Settings, logs and data live in `~/.config/motty`.

Updates come through apt. The binary is installed in `/usr/lib/motty`, so
Motty treats this package as a system-wide install: it can still tell you a
new release exists (turn that off under **Settings > About > Check
automatically**), but it never downloads or installs one itself.

**[Upstream project](https://github.com/t8y2/motty)** ·
**[Documentation](https://motty.page/en/docs)**
