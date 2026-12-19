# Installation and startup

Start here for download and permission problems. For a busy port, see [page 2](#is-the-casino-running). To resume a game, reset or reinstall, see [page 3](#restart-reset-or-reinstall).

## Where do I get the casino?

On your Kali, Debian or Ubuntu desktop or VM, open [networkmancer.github.io/academycoin-ctf/](https://networkmancer.github.io/academycoin-ctf/). Choose **Download Now!!!** and save `install_casino.sh` in **Downloads**. Use a regular account with Bash, Python 3.9 or newer, a browser and a text editor. If the browser blocks the download, ask your instructor.

## How do I install it?

<!-- pair 225 -->

Run one line at a time in Terminal 1. The last line installs the game in `~/casino` and starts the server.

```bash
cd ~/Downloads
chmod +x install_casino.sh
./install_casino.sh
```

<!-- next -->

![Successful installation in Terminal 1](../../screenshots/install.png)

<!-- end -->

> **Already have a casino folder?** / No or Enter cancels. **Yes deletes everything in ~/casino**, including unrelated files. Back up anything you need before continuing. To resume, see [page 3](#restart-reset-or-reinstall).

## What does the error mean?

| Message or symptom | What to do |
| --- | --- |
| No such file or directory | Run `pwd` and `ls`. Check where the browser saved the script. Look for a duplicate filename or a saved web page. Use the exact filename above. |
| Permission denied | From Downloads, run `chmod +x install_casino.sh` and try again. If local policy blocks execution, ask your instructor. |
| Python missing or too old | Run `python3 --version`. Use a Linux environment with Python 3.9 or newer. The installer does not add packages. |

## The browser didn’t open. What now?

**Cannot listen on TCP 7777?** See [page 2](#is-the-casino-running). If the server started, leave Terminal 1 open. Visit [http://127.0.0.1:7777/](http://127.0.0.1:7777/) on the same desktop or inside the VM. New games show **10 ACAD** and **0/4**.

---

# Is the casino running?

**Cannot listen on TCP 7777?** Use a second terminal on the same Linux desktop or VM. If you’re unsure, leave the program running and ask your instructor.

## What is using port 7777?

<!-- pair 245 -->

Run the first line. If `lsof` is missing or shows nothing, try the second. Look for **LISTEN** and a number under **PID** or after `pid=`.

<!-- next -->

```bash
lsof -nP -iTCP:7777 -sTCP:LISTEN
ss -ltnp 'sport = :7777'
```

<!-- end -->

<!-- pair 245 -->

A name like `python3` alone is inconclusive. Replace **126** in both commands with your own process number.

<!-- next -->

```bash
ps -p 126 -o args=
readlink /proc/126/cwd
```

<!-- end -->

![**Your casino** • Look for `.infrastructure/desk.py` and your own casino folder. Your PID and home directory will differ.](../../screenshots/port-check.png) <!-- width=450 -->

## What should I do next?

- **Your casino is active.** Reopen [the game](http://127.0.0.1:7777/) and look for a new request in the server terminal.
- **No listener.** If the port check ran without errors, resume your game using [page 3](#restart-reset-or-reinstall).
- **Another program or unclear result.** Leave it running and ask your instructor for help. Reinstalling won’t free a busy port.

## Is AcademyCoin responding?

```bash
curl -sS http://127.0.0.1:7777/ | grep '<title>'
```

![A response from the local AcademyCoin web server](../../screenshots/curl.png) <!-- width=400 -->

Look for **AcademyCoin Casino**. If `curl` is missing, check the browser and server terminal.

---

# Restart, reset or reinstall?

Closing the browser leaves the server running. Closing the server terminal or pressing Ctrl+C in it stops the game. Use the least disruptive option that fits.

## I closed Terminal 1. How do I resume?

<!-- pair 192 -->

```bash
cd ~/casino
./start.sh
```

<!-- next -->

Keep this terminal open and refresh [the local casino](http://127.0.0.1:7777/). **Casino already active** means another terminal is already serving your game. Go back to that window.

<!-- end -->

## How do I restart or recover a game?

In a free terminal, run `cd ~/casino`. Choose **one** command below. If you just made a typo, undo it and use **Check findings** first. Checking is free, even with an empty wallet.

| Command | What changes |
| --- | --- |
| `./reboot.sh` | Restarts the server. Keeps your game data and discoveries. |
| `./reset.sh` | Restores the opening wallet and game data. Replaces edits and keeps discoveries. Use this if you run out of coins. |
| `./reset.sh --all` | Restores game data and clears all discoveries. The log history stays. |

![**Read the prompt** • Press Enter to cancel either reset.](../../screenshots/reset-all.png) <!-- width=332 -->

> **The server changes terminals** / After a reboot or confirmed reset, leave the terminal that ran the command open. Use the other terminal for your next commands.

## How do I remove it or start completely fresh?

**Remove the game.** Stop the server. Run `cd ~/casino` and then `./uninstall.sh`. Review the list before confirming. This removes the listed files, including saves. Extra files stay in place.

**Reinstall.** Copy anything worth keeping outside `~/casino` first. Follow [page 1](#installation-and-startup). If the folder still exists, **Yes wipes the entire folder**, including unrelated files. No or Enter cancels.
