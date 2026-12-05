<div align="center">

```
     _____        _            _              _    _  _                 _
    |  ___|__  __| | ___  _ __(_)_______  __| |  | | | |_ __  _   _ _ __ | |_ _   _
    | |_ / _ \/ _` |/ _ \| '__| |_  / _ \/ _` |  | | | | '_ \| | | | '_ \| __| | | |
    |  _|  __/ (_| | (_) | |  | |/ /  __/ (_| |  | |_| | |_) | |_| | | | | |_| |_| |
    |_|  \___|\__,_|\___/|_|  |_/___\___|\__,_|   \___/|_.__/ \__,_|_| |_|\__|\__,_|
```

### Ubuntu, but it identifies as Fedora.
*Please respect its pronouns: dnf/rpm.*

</div>

---

**FedorizedUbuntu** is a `.deb` package that turns your Debian or Ubuntu machine into Fedora.

Then it uninstalls the ability to install `.deb` packages.

Including itself.

We know.

## Install

Grab `fedorizedubuntu_*_all.deb` from [Releases](../../releases), then:

```bash
sudo apt install ./fedorizedubuntu_1.0.0_all.deb
```

(Enjoy that `apt`. It's the last one you'll type for a while.)

```bash
sudo fedorize on
```

> **Claude** (Claude Code): read [FOR-CLAUDE.md](FOR-CLAUDE.md). It's attached to every release, next to the `.deb`.

## What just happened to my computer

| Before | After |
|---|---|
| `sudo apt install cowsay` | `sudo dnf install cowsay` |
| `dpkg -i thing.deb` | `rpm`, my friend. `rpm`. |
| `apt` | *"apt? Never heard of her."* |
| `lsb_release -is` → `Ubuntu` | `lsb_release -is` → `Fedora` |
| `cat /etc/redhat-release` → *No such file* | `Fedora release 45 (Forty Five)` |
| GNOME Software recommends Ubuntu things | GNOME Software recommends Fedora things, installs them with dnf |
| You, happy | You, confused but somehow also happy |

In slightly more serious words, `sudo fedorize on`:

1. **Downloads real Fedora**: the official Fedora container image from dl.fedoraproject.org, newest release,
   SHA256-checked. It lives in `/var/lib/fedorizedubuntu/fedora`. Works on x86_64 and aarch64.
2. **Puts apt under the bed.** `apt`, `apt-get`, `dpkg`, `aptitude`, `gdebi` and Synaptic are moved aside (not
   deleted). Type `apt` and get a polite roast plus the `dnf` command you meant.
3. **Turns on dnf and rpm** (Fedora's real ones).
4. **Merges Fedora into your system.** Anything you install with `dnf`, or from GNOME Software, works as a normal
   command and shows up in your app menu. Fedora programs run **as you**, with your files, screen and sound
   (through bubblewrap). Installing needs sudo, like before.
5. **Gives GNOME Software a Fedora brain.** Fedora gets its own system bus (`fedorizedubuntu-bus.service`), so GNOME
   Software talks to dnf5's daemon and PackageKit-with-dnf. It offers Fedora apps and installs them. Your sudo users
   don't need a password for it.
6. **Lies to every app, convincingly.** `/etc/os-release` says `ID=fedora`. `lsb_release`, `/etc/fedora-release`,
   `/etc/redhat-release`, `/etc/system-release` and `/etc/issue` all agree. Apps that check "am I on Fedora?" say
   yes. (`os-release` does confess `VARIANT="Fedorized Ubuntu"`. We're not monsters.)

## Regret

```bash
sudo fedorize off
```

Everything goes back, byte for byte: apt, dpkg, your system's real name, your app menu. Fedora stays on disk, napping,
in case you change your mind again. To delete it too:

```bash
sudo fedorize purge
```

To remove the package itself, run `sudo fedorize off` **first** (dpkg is under the bed while it's on, so it can't
uninstall anything), then:

```bash
sudo apt purge fedorizedubuntu
```

## All the commands

| Command | What it does |
|---|---|
| `sudo fedorize on` | Fedorize. Add `-y` to skip the "are you sure" |
| `sudo fedorize off` | Unfedorize |
| `fedorize status` | What's going on, and what your system *thinks* is going on |
| `fedorize shell` | A shell on the Fedora side |
| `fedorize run CMD` | Run one Fedora program |
| `sudo fedorize sync` | Re-merge Fedora's commands and apps (happens by itself) |
| `sudo fedorize bus start` / `stop` | Fedora's system bus (systemd does this for you) |
| `sudo fedorize purge` | Unfedorize and delete Fedora |
| `fedorize moo` | Super Cow Powers, rpm edition |
| `fedorize why` | Honest answer |

## FAQ

**Is this a good idea?**
No.

**Is this a real Fedora?**
The userland is the real, official Fedora: real `dnf`, real `rpm`, real Fedora repos, real GNOME Software. The
kernel, drivers, login screen and desktop are still your Ubuntu's. A container can't swap kernels, and we didn't
want to be *that* evil.

**Will my Ubuntu still update?**
Not while it's fedorized: apt is under the bed. Run `sudo fedorize off`, update, then `sudo fedorize on`.
Please don't leave a machine you depend on fedorized forever.

**What if Fedora breaks something?**
Fedora is never mounted onto your system for good. Every way in uses private mounts that disappear when the program
ends, so even `purge` can't wander into your home folder.

**Why does `apt` still exist if it's switched off?**
That's not apt. That's a small script doing an impression of apt, badly, on purpose. The real apt is at
`/var/lib/fedorizedubuntu/parked/usr/bin/apt`.

**Can I go the other way and Ubuntu-ize a Fedora?**
Not yet. Pull requests welcome. You monster.

**Requirements?**
Debian or Ubuntu (or anything with dpkg) on x86_64 or aarch64, about 1 GB of disk, an internet connection, and
bubblewrap with unprivileged user namespaces. That's the default on Debian and Ubuntu.

## Building

```bash
sh build.sh
```

CI builds the `.deb` on every push. Then it does the scariest test it can: it fedorizes a real GitHub Ubuntu runner,
checks that it's convincingly Fedora, unfedorizes it, and checks that it's exactly Ubuntu again. Publishing a release (or pushing a `v*` tag)
attaches the tested `.deb` to it.

## License

MIT. Fedora itself is downloaded from the Fedora Project at run time and keeps its own licenses. Fedora is a
trademark of Red Hat, Inc., and Ubuntu is a trademark of Canonical Ltd. This project has nothing to do with either of
them, and they would probably like to keep it that way.
