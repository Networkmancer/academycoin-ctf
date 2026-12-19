<img src="assets/academycoin.svg" width="100" align="right" alt="AcademyCoin">

# AcademyCoin Casino

**A 30–45 minute Linux and networking investigation for beginners**

The founders have audited their own casino and declared it hacker-proof. Students get ten fictional coins, two spins and permission to check the founders’ work.

[Student launch page](https://networkmancer.github.io/academycoin-ctf/) · [Student Guide (PDF)](docs/AcademyCoin-Student-Guide.pdf) · [Instructor Guide (PDF, includes answers)](guides/AcademyCoin-Instructor-Guide.pdf)

![AcademyCoin at startup with 10 ACAD, zero spins and four undiscovered slots](screenshots/welcome.png)

## Why teach it?

A student clicks **Spin**. The browser reports HTTP 200. So does the next spin. The student’s opinion of the business may change considerably between those two requests.

That moment gives the class a question to investigate. What does a successful request actually mean? Students line up the browser with a running server terminal, then open a second terminal to look for the information the program uses. They predict, make one change, and check the result.

### Learning objectives

- Read a directory listing, inspect a text file and make a controlled edit.
- Distinguish a browser client from a Python server and explain why a local application still uses TCP and HTTP.
- Demonstrate one of four ways the casino trusts local information and explain why valid data can still be untrustworthy.

## What happens on the student’s computer?

The [student launch page](https://networkmancer.github.io/academycoin-ctf/) delivers the files over HTTPS. The game runs entirely on the student’s Linux desktop. The browser and server talk over IPv4 loopback at `127.0.0.1:7777`. The only external link in the game is optional.

```mermaid
sequenceDiagram
    participant B as Browser
    participant P as Local Python server
    participant D as Files in ~/casino
    B->>P: GET /api/state
    P->>D: Read game data and findings
    D-->>P: Current values
    P-->>B: Balance, spins and progress
    B->>P: POST /api/spin
    P->>D: Read inputs and save the result
    P-->>B: Outcome and updated balance
```

There is no registration, database, central scoreboard or remote game server. All four discoveries work offline. Students have local operator access by design. The findings concern trust in local data and do not demonstrate remote access.

### What students see in the terminal

![The Python server listening on 127.0.0.1 port 7777 receives two GET requests when the page opens](screenshots/server.png)

The first GET loads the page. The second asks for the current wallet and findings. **Spin** sends a POST. **Check findings** reads state again without spending coins.

<details>
<summary><strong>Instructor preview · opening and solution spoilers</strong></summary>

#### After two spins

![The second spin ends with Market Correction and 10 ACAD, with all four slots still open](screenshots/opening.png)

Ask students to find the last two POST requests. Both returned HTTP 200. How did the same status produce two very different reactions?

#### One change, one discovery

![The student replaces the repeating game sequence in the second terminal](screenshots/sequence.png)

![Two big jackpots bring the balance to 199,990 ACAD with one of four findings checked](screenshots/scripted-spins.png)

A six-figure balance and a single checkmark make a useful distinction. Ask what changed on disk and which decision the server made as a result.

#### All four discoveries

![Completed investigation with four checked slots and Founders Club membership](screenshots/complete.png)

The regular reset preserved discoveries midway through this run. The counter shows the three spins since that reset. The [illustrated instructor guide](guides/AcademyCoin-Instructor-Guide.pdf) follows the same run, one finding per page.

</details>

## Use it in class

Choose a desktop VM per student or pair. Students should know how to open a terminal and navigate directories. No programming experience, administrator privileges, Git or packet capture tools are necessary.

1. **Rehearse.** Use pages 2–3 of the [instructor guide](guides/AcademyCoin-Instructor-Guide.pdf) to check a fresh copy and reset it. Keep the answer key off the projector.
2. **Share the [launch page](https://networkmancer.github.io/academycoin-ctf/).** Pause between spins. Let students decide what to investigate first.
3. **Ask for a prediction.** Students can read the lab files, edit their own game data and use the browser controls. Leave software, progress records and the page display unchanged. **Check findings** is free. Each slot offers three hints and a separately confirmed walkthrough. The illustrated handout keeps the opening results and solutions hidden.
4. **Collect an explanation.** Ask a pair to connect a file, a server decision and an observed result. The local 4/4 tracker gives feedback. It cannot establish authorship or understanding.

## Run your own copy

Use a Kali, Debian or Ubuntu desktop with Bash, Python 3.9+, a browser and a text editor. Use the [launch page](https://networkmancer.github.io/academycoin-ctf/) to save `install_casino.sh` in Downloads on the VM. A local copy is also in `docs/`.

Run one line at a time. Read the script and check its source before running it.

```bash
cd ~/Downloads
python3 --version
less install_casino.sh
```

Press **Q** to exit. If you trust the copy, install it under your own account.

```bash
chmod +x install_casino.sh
./install_casino.sh
cd ~/casino
./start.sh
```

> [!IMPORTANT]
> **Keep Terminal 1 open. Closing it or pressing Ctrl+C there stops the casino.** Open a second terminal for your commands.

If needed, visit [the local casino](http://127.0.0.1:7777/) in the same VM. A new game starts at 10 ACAD with zero spins and 0/4 discoveries. Play twice, then run `cd ~/casino` in Terminal 2 and follow the [student handout](docs/AcademyCoin-Student-Guide.pdf).

### Pause, repair or reset

Press **Ctrl+C** in the serving terminal to stop. Closing a tab leaves the server running. From `~/casino` choose one command. Use a second terminal while the server is busy.

| Command | Effect |
| --- | --- |
| `./start.sh` | Resume after stopping. |
| `./reboot.sh` | Restart this server and keep all state. |
| `./reset.sh` | Confirm factory game data, keep checkmarks and restart. |
| `./reset.sh --all` | Confirm a full reset, clearing checkmarks too, and restart. |
| `./uninstall.sh` | Decide whether to retain saves, review the list and confirm removal. |

- **Missing installer** — Check `pwd` and `ls` for a renamed download or a saved HTML page. Download the installer again if needed. Keep browser protections enabled.
- **No connection** — Use the exact numeric HTTP address in the VM. Check the serving terminal. For a busy port, use the check below.
- **Edit rejected** — Save first, read the notice, undo the typo and use Check findings. Check Details in case the finding already counted.
- **Damaged program** — See [Repair or reinstall](#repair-or-reinstall) below. Back up an older or unknown folder separately before a fresh install.

### Is the casino already running?

Run `lsof -nP -iTCP:7777 -sTCP:LISTEN` in Terminal 2. If `lsof` is unavailable or shows nothing, try `ss -ltnp 'sport = :7777'`. Find the PID for the local listener. For example, if it is 1234, run `ps -p 1234 -o args=` and `readlink /proc/1234/cwd` with your actual PID. Look for `desk.py` and your own casino folder. Python alone is inconclusive.

If your copy is active, return to the game and check for a fresh request in the server terminal. If the port is free, start normally. If another program owns it or you can’t identify the process, leave it running and ask the instructor. Reinstalling won’t free a port.

### Repair or reinstall

For broken software, stop the server and rerun the inspected installer. To uninstall first, run `./uninstall.sh` from `~/casino`, choose **Y** to keep saves, review the file list and confirm. Then repeat the installation steps above. For damaged data, use the reset options instead. See the [student recovery steps](docs/AcademyCoin-Student-Guide.pdf).

## Maintain and verify

Change [the source](src/) and run these commands from the repository root as a normal Linux user with TCP 7777 free. The build refreshes the installer and its companion checksum in `docs/`. Keep LF line endings. The regression tests use temporary home directories and contain spoilers.

```bash
python3 build.py
bash -n docs/install_casino.sh
python3 tests/check.py docs/install_casino.sh
```

The [editable guides](guides/source/) use Markdown and local PNGs from [screenshots](screenshots/README.md). For PDF maintenance only, use Python with ReportLab 4 and Liberation Sans and Mono fonts on Linux. Run `python3 guides/source/render.py` and review both PDFs. A line containing `---` starts a page. The renderer rejects oversized pages. When changing filenames, review the student image list in the renderer to keep answers out of the handout.

### Testing status

This AI-assisted V3 revision passed automated checks on Debian 13 covering installation, 102 factory spins, all 24 discovery orders, data validation and recovery. A separate run used the installed game, two Bash terminals and WebKitGTK at the normal local address. It reached 4/4, retained the findings across a reload and returned to 0/4 after a full reset. The guides also include follow-up captures of the revised setup and port check.

The launch page and completed game were checked at six viewport widths from 320 to 1280 pixels. Firefox auto-launch on a classroom VM and a student beta remain unverified. See the [screenshot notes and optional Firefox checks](screenshots/README.md).

AcademyCoin is a fictional educational exercise. It involves no real cryptocurrency, gambling or financial transactions.
