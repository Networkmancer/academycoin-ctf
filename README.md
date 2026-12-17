# AcademyCoin Casino

**A fictional Linux and networking mini-CTF · 30–45 minutes · Beginner**

The founders say their casino is hacker-proof. You have one Linux desktop, a browser and permission to check their work. Find four different ways the business trusts its own data. A big balance is just a big number.

This classroom parody has no cash value, real gambling, cryptocurrency, account registration or investment offer. It is independent of any real coin, school or exchange.

## Play

Use your instructor’s download page or download [install_casino.sh](docs/install_casino.sh) via **Download raw file** on GitHub. Save it under that name in Downloads. You need a normal user account, Bash, Python 3.9+ and a browser on Kali, Debian or Ubuntu. No packages to install on a typical Kali desktop.

Read the script first. Press **Q** to leave the viewer. Only continue with a trusted copy.

```bash
cd ~/Downloads
less install_casino.sh
chmod +x install_casino.sh
./install_casino.sh
cd ~/casino
./start.sh
```

Leave that terminal open. Firefox should open [the local casino](http://127.0.0.1:7777/). Use the exact address shown if you open it yourself. Play two spins one at a time. Open a second terminal for the [student investigation](STUDENT-LAB.md).

## How it fits together

The public site delivers a single file over HTTPS. On the student’s computer a Python program listens on IPv4 loopback. Firefox requests the page, sends a POST for a spin, then displays the result the server calculated. Compare the last request in the browser with the server terminal. Everything works offline except the optional joke link to YouTube.

The aim is to connect local files, programs and web traffic before students administer a network. A single VM is enough. No coding, Git, Wireshark, root access or second computer is needed to play.

## Manage your copy

In the serving terminal, **Ctrl+C** stops the server. Run these commands individually from `~/casino` in a second terminal.

| Command | Effect |
| --- | --- |
| `./start.sh` | Start the server after stopping it |
| `./reboot.sh` | Restart with all data and findings |
| `./reset.sh` | Restore factory game data, keep discoveries and restart |
| `./reset.sh --all` | Clear discoveries too, for a fresh demo |
| `./uninstall.sh` | Choose whether to retain saves, preview removal and confirm |

## Teach or maintain

- [Facilitation notes](TEACHING.md) cover setup, timing and a short debrief without answers.
- [Publish with GitHub Pages](GITHUB-PAGES.md) explains deployment, verification, upgrades and rebuilding.
- `src/` contains editable sources. Run `python3 build.py` from the project root after changing them. The generated script and checksum live in `docs/` alongside the standalone portal.
- This is an open-book exercise. The code and opt-in help are readable. Anyone wanting the puzzle experience should start with the student guide.

Keep experiments inside the installed simulation. No data is reported to an instructor. For this exercise, a checkmark is feedback rather than proof of identity or authorship.
