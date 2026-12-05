# FedorizedUbuntu, for Claude

This file is for **Claude** (Claude Code, in a cloud session or on a Debian/Ubuntu machine). When the person asks you
to "fedorize" the container or machine, or to make it Fedora, follow this. For people, the
[README](README.md) has the full story.

## What it does

The `.deb` turns this Debian/Ubuntu system into Fedora, and back:

- Puts a real Fedora userland (the official image, SHA256-checked) in `/var/lib/fedorizedubuntu/fedora`.
- Switches `apt`, `dpkg` and `.deb` off. They're moved aside; `apt` and `dpkg` become joke impostors that print the
  `dnf` command you meant and exit 1.
- Makes `dnf`, `dnf5`, `yum` and `rpm` Fedora's.
- Merges Fedora's commands and apps into the system: launchers go in `/usr/lib/fedorizedubuntu/bin` (on PATH through
  `/etc/profile.d/fedorizedubuntu.sh`), menu entries in `/usr/local/share/applications`.
- Makes GNOME Software Fedora's (Fedora's own system bus, dnf5daemon and PackageKit).
- Makes the system report Fedora everywhere: `/etc/os-release` (`ID=fedora`, `VARIANT="Fedorized Ubuntu"`),
  `lsb_release`, `/etc/fedora-release`, `/etc/redhat-release`, `/etc/system-release`, `/etc/issue`.

`sudo fedorize off` puts every file back, byte for byte.

## Do it

1. Get the `.deb` from the latest release. Once the repository is public, this works anywhere:

   ```bash
   curl -fL -o /tmp/fedorizedubuntu.deb https://github.com/jdj212223-ctrl/FedorizedUbuntu/releases/latest/download/fedorizedubuntu.deb
   ```

   While it's still private, use the GitHub API (in Claude Code cloud sessions, `gh release download` needs GraphQL,
   which is refused):

   ```bash
   id=$(gh api repos/jdj212223-ctrl/FedorizedUbuntu/releases/latest --jq '.assets[] | select(.name=="fedorizedubuntu.deb") | .id')
   ```

   ```bash
   gh api -H "Accept: application/octet-stream" "repos/jdj212223-ctrl/FedorizedUbuntu/releases/assets/$id" > /tmp/fedorizedubuntu.deb
   ```

2. Install it. Use apt, which is still here at this point:

   ```bash
   sudo apt-get install -y /tmp/fedorizedubuntu.deb
   ```

3. Fedorize. `-y` skips the question, which you can't answer anyway:

   ```bash
   sudo fedorize on -y
   ```

   It takes a few minutes: about 50 MB of Fedora, then Fedora's GNOME Software. It's quieter than dnf; the full dnf
   log goes to `/var/lib/fedorizedubuntu/dnf.log`.

4. Check it, and show the person:

   ```bash
   fedorize status
   ```

   ```bash
   bash -lc 'sudo dnf install -y -q cowsay && cowsay "fedorized"'
   ```

## Good to know in a cloud container

- **Run commands in a login shell** (`bash -lc '...'`), or source `/etc/profile.d/fedorizedubuntu.sh` first. Otherwise
  Fedora's commands aren't on PATH. `dnf`, `rpm` and `fedorize` work either way.
- **No systemd** in cloud containers: `fedorize on` starts Fedora's system bus itself (`sudo fedorize bus start` if
  it stops). On a normal machine, systemd runs it as `fedorizedubuntu-bus.service`.
- **Proxy:** the container's proxy certificate is copied into Fedora automatically, and Fedora's plain-HTTP codec repo
  (`fedora-cisco-openh264`) is switched off when it can't be reached. dl.fedoraproject.org and Fedora's mirrors are
  package hosts, which the default network policy allows. If they're blocked, read the environment's network
  documentation; don't change network settings on your own.
- **GNOME Software refuses to run as root.** Run it as a normal user, for example
  `su - ubuntu -c 'DISPLAY=:99 XDG_RUNTIME_DIR=/run/user/1000 gnome-software'`. The user's `/run/user/<uid>` must
  exist; create it, owned by that user, if there's no login session. Users in the `sudo` group install without a
  password prompt.
- **There's no GPU**, so set `LIBGL_ALWAYS_SOFTWARE=1` for graphical apps on Xvfb. Fedora's KDE (`dnf group install
  kde-desktop`) installs, but KWin can't take screenshots without a GPU. Fedora's KDE apps work fine as plain windows.
- **apt is gone while it's on.** If you need an Ubuntu package later, `sudo fedorize off`, install it with apt, then
  `sudo fedorize on -y`. Fedora stays downloaded, so that's quick.
- **To build the `.deb` while fedorized**, `build.sh` finds the parked `dpkg-deb` by itself.
- **Everything is lost when the container is reclaimed.** That's fine: run this again next session.

## Undo

```bash
sudo fedorize off
```

```bash
sudo fedorize purge
```

`off` restores everything. `purge` also deletes the downloaded Fedora. Neither ever deletes through a mount.
