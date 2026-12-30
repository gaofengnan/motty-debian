![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/motty-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/motty-debian)

# Motty for Debian and Ubuntu

> Fork of [dariogriffo/motty-debian](https://github.com/dariogriffo/motty-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts that produce **unofficial** Debian and
Ubuntu packages (`.deb`) of the latest [Motty](https://github.com/t8y2/motty)
release, hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz).

Motty is a native desktop SSH client: terminal tabs and splits, an SFTP file
panel, saved local, remote and SOCKS5 port forwards, VNC and RDP remote
desktops, Mosh, a resource monitor beside the shell and an AI assistant that
can read the terminal, all in one window drawn without a web view. Run it from
the application menu or with `motty`; it also opens `ssh://`, `sftp://` and
`telnet://` links.

Supported suites: Debian **bookworm, trixie, forky, sid** and Ubuntu **jammy,
noble, questing, resolute, stonking**. Architectures: **amd64 and arm64**, the
ones upstream builds. There is no i386 or armhf build.

## How it is built

- **Upstream's own release `.deb`s, repackaged.** One `.deb` per
  architecture for every suite, versioned `<version>-<build>~griffo`, from
  upstream's `motty_<version>_<arch>.deb`: the binary (byte-identical to
  upstream's), the `.desktop` entry, hicolor icons and a shared-mime-info file.
- **Updates come through apt.** Motty's built-in updater replaces a
  dpkg-owned `/usr/bin/motty` by running `pkexec dpkg --install` on upstream's
  own `.deb`, which would swap this package for upstream's. So the binary is
  installed as `/usr/lib/motty/motty`, with `/usr/bin/motty` a symlink to it:
  Motty resolves the link, sees a system-wide install and leaves updates to
  the package manager. It may still tell you a new release exists; turn that
  off under **Settings > About > Check automatically**.
- **Dependencies**: the binary is pure Go and loads its libraries at run
  time, so they are listed by hand: GTK 3, Cairo, Pango, fontconfig, GLib and
  libxcb, with the t64 alternatives, satisfied on every suite. Recommends
  `libvulkan1` (without it Motty draws on the CPU), `libxcb-cursor0` (cursor
  theme and size) and `xdg-utils`. Suggests `gnome-keyring`: saved passwords
  are kept in a vault whose key lives in the desktop's Secret Service, and
  without one Motty asks for a master password instead.
- **Tested before release**: each package is installed on jammy, bookworm,
  resolute and sid (arm64 on a native arm64 runner) and launched under Xvfb;
  it must open its window and keep running with no fatal error in its log.

## Install / Update

### The Debian way (apt)

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install motty
```

### Manual installation

1. Download the `.deb` for your architecture from the
   [Releases](https://github.com/gaofengnan/motty-debian/releases) page.
2. Install it:

```sh
sudo apt install ./motty_*.deb
```

## Building locally

Requires Docker and `dpkg-dev`:

```sh
./build_debian.sh 0.5.19 1 all   # -> motty_0.5.19-1~griffo_{amd64,arm64}.deb
./build_src.sh    0.5.19 1       # -> *.dsc / *.orig.tar.gz / *.debian.tar.xz
```

## How releases work

A scheduled workflow (`check-upstream.yml`) compares the latest Motty release
with the latest release published here and, once upstream's two Linux `.deb`s
are attached, dispatches `release.yml`. That validates the upstream licence
(Apache-2.0), builds the two packages and the source package, smoke-tests
them and publishes a GitHub Release tagged `<version>+<build>`.

## Disclaimer

- This is an unofficial community packaging project, not affiliated with
  Motty. For Motty itself, see [t8y2/motty](https://github.com/t8y2/motty).
- This repo is not for Motty bug reports, only for the Debian packaging.
- Inspired by the packaging approach of
  [neovim-debian](https://github.com/dariogriffo/neovim-debian).
