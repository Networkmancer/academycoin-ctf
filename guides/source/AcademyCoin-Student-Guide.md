# Student Investigation Guide

> **The founders audited themselves** / Perfect score, of course. You have ten coins and 30–45 minutes to find four ways the casino trusts information on your computer.

## 01   Download the lab

Use a **Kali, Debian or Ubuntu desktop** or virtual machine (VM) with Bash, Python 3.9+, a browser and a text editor. Stay on that machine and use your regular account.

[https://networkmancer.github.io/academycoin-ctf/](https://networkmancer.github.io/academycoin-ctf/)

![**Download the installer** into the VM’s Downloads folder. Keep this guide open beside the terminal.](../../screenshots/downloads.png) <!-- width=326 -->

## 02   Inspect the installer

Open **Terminal 1**. Run one line at a time. If a command fails, stop and turn to page 4.

```bash
cd ~/Downloads
python3 --version
less install_casino.sh
```

The installer creates or refreshes `~/casino` in your home directory. Scroll with **Space** and press **Q** to quit. Continue only if you trust the script. No sudo is needed.

## 03   Install and start

```bash
chmod +x install_casino.sh
./install_casino.sh
cd ~/casino
./start.sh
```

> **Keep Terminal 1 open** / This window runs the casino. Closing it stops the game. If the browser stays closed, open [http://127.0.0.1:7777/](http://127.0.0.1:7777/) on the same machine.

---

# Follow a spin

Your browser now talks to Python on the same computer. The address `127.0.0.1` loops back to this machine. The server listens on TCP port `7777`.

![**Before you spin** • Look for 10 ACAD, zero spins and 0/4 discovered.](../../screenshots/game-panel.png)

![**Terminal 1** • Look for the server address and two GET requests. Leave this window open.](../../screenshots/server.png) <!-- width=325 -->

> **Your first investment** / Click **Spin** once. Wait for the reels to settle. Check your balance and the newest terminal line. Take a moment to appreciate your financial instincts. Now spin again.

| Action | What to look for in the server terminal |
| --- | --- |
| Open the game | `GET /` loads the page. `GET /api/state` requests the current figures. |
| Spin | `POST /api/spin` asks the server to spend 10 ACAD and update the game. |
| Check findings | `GET /api/state` reads the data for free, even with an empty wallet. |

**Compare both spins.** Did the HTTP status code tell you whether you made money?

---

# Investigate the casino

> **Open a second terminal** / **Keep Terminal 1 open. Closing it or pressing Ctrl+C there stops the casino.** Leave the server running and use Terminal 2 for the commands below.

Open a new terminal window from your desktop menu. Look for a fresh prompt before typing.

```bash
cd ~/casino
ls
cat readme.txt
```

![**Terminal 2** • The prompt in this example shows the current folder. Run `pwd` if you’re unsure where you are. The order of the files can vary.](../../screenshots/directory.png) <!-- width=340 -->

Inspect your own lab files. Edit only **game data**. Leave programs, progress records and the browser display unchanged. All four findings work offline.

## Test one idea at a time

**Predict.** Choose a file. What might it control? Read a text file with `cat` followed by its name. Decide what you expect to change before editing anything.

**Try it.** Keep the game idle while you edit. If you use nano, save with **Ctrl+O**, press **Enter** to confirm the filename and exit with **Ctrl+X**.

**Check.** Select **Check findings**. Read any notice. Open a checked slot’s **Details** to see what the server recognized. Each kind of discovery counts once, even if you later undo it.

> **Finish at 4/4 discovered** / Show one finding to a partner. Explain what you changed or used, what the server accepted and what changed on screen. Your wallet balance earns no extra credit.

---

# Optional clues

Try your own idea first. If you get stuck, look up the number of the slot you’re working on.

| Slot | First nudge |
| --- | --- |
| **01** | Could the house already know what’s coming? |
| **02** | Where does your balance go when you close the tab? |
| **03** | Who decides what a result is worth? |
| **04** | Which perk is missing from your account? |

![**In the game** • Select a numbered slot to open its hints. Close the panel when you’re ready to test your idea.](../../screenshots/hints.png) <!-- width=308 -->

**Show me how** asks before revealing a walkthrough for one finding. Reading help costs nothing and earns no checkmarks.

## When the casino stops cooperating

**File missing or permission denied.** Run `pwd` and `ls`. Check the download location, duplicate filenames and the `chmod` step on page 1. If Python is older than 3.9 or your browser warns you, ask your instructor.

**Terminal 1 closed or no connection.** In the same VM, run `cd ~/casino` and then `./start.sh` if the server stopped. Keep that window open. If the port is busy, follow **page 5**.

**No checkmark.** Save your change in the right folder. Read any notice, undo typos and click Check findings again. Look at Details in case it already counted.

**Out of coins or damaged files.** You can still check for free. See **page 6** for reset, uninstall and reinstall options.

---

# Is port 7777 already in use?

**Casino already active** means this copy is running. Look for the original server terminal. Open [http://127.0.0.1:7777/](http://127.0.0.1:7777/) in the same VM and watch for a fresh GET request.

**Cannot listen on TCP 7777** means the game couldn’t open its port. Another program may be using it. Reinstalling won’t free a busy port.

## 1   Check for a listener

In a free terminal on the same machine, run the first command. If `lsof` is missing or shows nothing, try the second. Look for a row marked **LISTEN** on port 7777.

```bash
lsof -nP -iTCP:7777 -sTCP:LISTEN
ss -ltnp 'sport = :7777'
```

## 2   Identify the program

Find the process number under **PID** or after `pid=`. A name like `python3` alone isn’t enough. Replace **132** in both commands with your PID.

```bash
ps -p 132 -o args=
readlink /proc/132/cwd
```

![**Example from the lab** • Look for `desk.py` and your own casino folder. Your PID and home directory will differ.](../../screenshots/port-check.png) <!-- width=358 -->

## 3   Choose what to do

| What you found | Next step |
| --- | --- |
| Your casino | Reuse the browser tab. If necessary, run `./reboot.sh` from `~/casino` to restart your own copy. Leave its new terminal open. |
| No listener | If the check ran successfully, try `cd ~/casino` and then `./start.sh` once. If it still fails, ask for help. |
| Another program or unclear result | Leave it running. If the PID is hidden, the check failed or you’re unsure, ask the instructor. Don’t stop an unfamiliar process. |

---

# Resume, reset or reinstall

## Keep the work you want

Closing the browser leaves the server running. **Ctrl+C** in the server terminal stops it. From `~/casino` choose one command. For a running game, type it in your free terminal.

| Command | Effect |
| --- | --- |
| `./start.sh` | Resume a stopped game with your saved work. |
| `./reboot.sh` | Restart the server and keep everything. |
| `./reset.sh` | Restore factory game data and keep your discoveries. |
| `./reset.sh --all` | Restore factory data and erase all discoveries. |

![**Read the prompt.** Both resets replace your edits and restart the game. Press Enter to cancel.](../../screenshots/reset.png) <!-- width=328 -->

**After a reboot or reset**, the terminal that ran the command is now the server. Keep that window open. Use the other one to investigate.

## Uninstall and reinstall

First stop the game with **Ctrl+C** in the server terminal. Make sure you still have the trusted installer in Downloads. Run these commands one at a time.

```bash
cd ~/casino
./uninstall.sh
```

Choose **Y** to keep saves and discoveries. Choose **n** only for a fresh game that erases them. Review the list of files and confirm with **y**.

```bash
cd ~/Downloads
less install_casino.sh
chmod +x install_casino.sh
./install_casino.sh
cd ~/casino
./start.sh
```

Press **Q** after inspecting the script. Continue only if you trust it. Leave the new server terminal open and refresh [the casino](http://127.0.0.1:7777/).
