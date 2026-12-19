# Instructor Facilitation and Answer Guide

> **Spoilers inside** / Share the [student launch page](https://networkmancer.github.io/academycoin-ctf/) with the class. Rehearse on pages 2–3. Answers are on pages 4–7, debrief on page 8 and troubleshooting on pages 9–12.

## What did the casino believe, and why?

Allow **30–45 minutes**. Students work alone or in pairs. They should know how to use a terminal, navigate directories and recognize an IP address. No coding or administrator access is needed.

## Learning objectives

**Trace a spin.** Identify the browser, Python server and loopback connection. Compare a GET for state with a POST that requests a spin.

**Test a prediction.** Inspect local data, change one thing and connect the server’s decision to the browser display.

**Explain trust.** Describe why a well-formed value can still come from a player. Ask what a filename or encoding tells us about authorship.

## Run the room

| Phase | 30 min | 45 min | What to do |
| --- | --- | --- | --- |
| Opening | 0–4 | 0–5 | Pitch the opportunity and pause between spins. |
| Setup | 4–9 | 5–12 | Inspect, install and start. Check for two terminals. |
| Explore | 9–19 | 12–29 | One partner predicts and one operates. Switch roles after checking a finding. |
| Hints | 19–25 | 29–38 | Ask for evidence before offering a numbered clue. |
| Debrief | 25–30 | 38–45 | Reproduce one finding and compare HTTP requests. Stop the servers together. |

> **Scope** / Students deliberately share access to the same local files as the game. The four findings demonstrate local trust assumptions. They do not establish remote vulnerabilities.

---

# Prepare the student environment

Use one Kali, Debian or Ubuntu desktop or VM per student or pair. Provide a regular account, Bash, Python 3.9+, a browser, `base64`, `less` and a text editor. Check port 7777 on page 10 if needed.

## Download and inspect

[https://networkmancer.github.io/academycoin-ctf/](https://networkmancer.github.io/academycoin-ctf/)

Save the installer and [Student Guide](https://networkmancer.github.io/academycoin-ctf/AcademyCoin-Student-Guide.pdf) in Downloads on the VM. Run one line at a time.

```bash
cd ~/Downloads
python3 --version
less install_casino.sh
```

Press **Q** after inspection. Use a trusted copy and stop on a browser warning. No sudo is needed.

```bash
chmod +x install_casino.sh
./install_casino.sh
```

![**The installer stops here.** It prints two more commands. Students still need to run them. The temporary home directory shown here will differ from theirs.](../../screenshots/install.png) <!-- width=275 -->

## Start the local server

```bash
cd ~/casino
./start.sh
```

Keep Terminal 1 open. If needed, open [http://127.0.0.1:7777/](http://127.0.0.1:7777/) in the VM. Look for 10 ACAD, zero spins and 0/4.

---

# The two-spin demonstration

**“I have an exciting business opportunity.”** Ask what the first ten coins will buy. Click Spin once. Give the room a moment before the second click.

![**Spin 1** • “Ten coins in, ten thousand out. Who’s in?”](../../screenshots/jackpot.png) ![**Spin 2** • Market Correction returns the wallet to 10 ACAD.](../../screenshots/correction.png)

![**Both requests succeeded.** Point out the two GET requests and two POST requests. Why did both spins return HTTP 200 when only one made the player happy?](../../screenshots/spin-log.png) <!-- width=334 -->

> **Open a second terminal** / **Keep Terminal 1 open. Closing it or pressing Ctrl+C there stops the casino.** Leave the server running and use Terminal 2 for the commands below.

Show only `cd ~/casino` and `ls`. Ask what the casino remembers between visits. Invite a prediction before each edit. **Check findings** is free. Reading hints earns no checkmarks.

**After rehearsal**, run `./reset.sh --all` from `~/casino` in Terminal 2. Confirm with **y**. The server moves to Terminal 2. Refresh and check for zero spins and 0/4.

---

# 01   Scripted spins

Does `ls` show every file? The server reads a repeating list from the hidden file `.hands.json`.

After the two opening spins, use a second terminal. The last command replaces the entire list.

```bash
cd ~/casino
ls -a
head -n 5 .hands.json
printf '%s\n' '["BIG_JACKPOT"]' > .hands.json
```

![**One result repeats.** In nano, replace the entire file with the array shown. Save with Ctrl+O, Enter and exit with Ctrl+X.](../../screenshots/sequence.png) <!-- width=288 -->

## Check, then spin twice

Click **Check findings** to earn 01 immediately. Use 1–1,000 valid outcomes. The list must differ from the original after normalization. Case or spacing alone won’t count.

![**1/4** • From 10, the wallet reaches 100,000 then 199,990. Each spin costs 10 and adds 100,000.](../../screenshots/scripted-spins.png)

Continue to 02, or confirm `./reset.sh --all` in `~/casino` for a fresh demo.

---

# 02   Editable wallet

Base64 changes how data looks. It gives no evidence of who changed it.

**Decode to a separate file.** Writing to the input would empty it before decoding.

```bash
cd ~/casino
base64 -d player.dat > wallet-edit.txt
nano wallet-edit.txt
```

Change only `credits` to a different whole number such as `54321`. Save, exit and re-encode.

```bash
base64 wallet-edit.txt > player.dat
```

![**Preserve the counters.** Here the hand is 0 and the spin count is 4. Keep your own values.](../../screenshots/wallet-edit.png) <!-- width=304 -->

**Check findings** rewards a valid change to the expected balance. Normal payouts and re-encoding the same amount do not count.

![**2/4** • The balance is 54,321. Checking left the reels and the four-spin count unchanged.](../../screenshots/wallet-result.png)

For 03, confirm `./reset.sh` to keep both slots. Use `./reset.sh --all` for a clean tracker.

---

# 03   Payout table

**Ask first.** What decides the value of a WIN? The server reads prices from a supposed brand palette.

After a regular reset, play only the two opening spins. Use the free terminal before spin 3.

```bash
cd ~/casino
cat brand.pal
nano brand.pal
```

![**Change just one line.** Replace `WIN=20` with `WIN=420`. Leave `BIG_WIN` alone. Save, exit and use `cat brand.pal` to verify. Each of the seven original keys must appear once. Use integers from 0 through 1,000,000,000.](../../screenshots/rates.png) <!-- width=235 -->

## Check before playing

Click **Check findings**. A valid price change earns 03 even for a rare result. Comments alone earn nothing. The balance stays at 10 until you spin.

![**3/4** • Spin 3 pays 420 gross. Subtract the 10 ACAD wager for a net gain of 410. The wallet goes from 10 to 420.](../../screenshots/payout.png)

A custom sequence can change the next result. Market Correction always sets 10. Confirm `./reset.sh --all` for a fresh demo.

---

# 04   Staff access

**Ask first.** If you lost a Founders Club invitation, which department might have kept a copy? The local support desk printed a test receipt for a cosmetic membership.

```bash
cd ~/casino
cat support.log
```

![**Use this machine’s receipt.** Look at the staff promo test line. The example was valid only in the temporary game shown here. Every reset issues a fresh invitation.](../../screenshots/receipt.png) <!-- width=369 -->

Find the **[TEST]** line. Select the complete `LUNAR-` code, including the six characters after the hyphen. Copy just that value into **Founders Club** and click **Redeem**.

## Compare the form before and after

![**Before** • Enter the invitation from the current lab. Reading the log alone earns nothing.](../../screenshots/redeem.png) ![**After** • The form disappears. The staff label and gold trim confirm membership.](../../screenshots/member.png)

**Recognition.** The first accepted redemption earns 04. The wallet stays at 420 and the next spin is unaffected. Repeating the same discovery adds nothing.

**Discuss.** The game treats possession of this invitation as evidence of membership. Why does a support record available to every player matter? The external ad is unrelated.

> **Repeat the demonstration** / Confirm `./reset.sh` to clear membership and renew the invitation while keeping the tracker. Use `./reset.sh --all` to show 04 appearing again. Read the new receipt before redeeming.

---

# What does 4/4 tell us?

![**All four findings confirmed** • This run ends with three spins on the current wallet. A regular reset preserved the first two discoveries. Any balance can reach 4/4.](../../screenshots/complete.png)

**1. Trace a change.** Which file or receipt did you use? What did you predict? Ask for the matching browser result and one line from the server terminal.

**2. Explain HTTP 200.** Why did both opening spins succeed? What would the same numeric address mean on the computer sitting next to you?

**3. Transfer the idea.** If a separate operator kept the authoritative data on another computer, which changes to your own files would still matter? What does the file format tell you about permission?

> **Exit ticket** / Ask for one concrete input, one correct connection between browser and server, and a reason the server accepted the data. The tracker is local feedback. It cannot establish authorship or understanding.

---

# Troubleshoot the desk

| Symptom | What to check |
| --- | --- |
| Missing download | Run `pwd` and `ls -l ~/Downloads`. Look for duplicate suffixes, .txt or saved HTML. Get the original installer again. |
| Permission denied | From the download folder run `chmod +x install_casino.sh` after inspection. Use the account that owns the files. If the location blocks execution, use an approved local folder or a prepared VM. |
| Wrong Python version | Run `python3 --version`. Switch to a prepared desktop with Python 3.9+ if absent or older. The installer does not install packages. |
| Cannot find start.sh | Check `pwd`, then `cd ~/casino` and `ls`. If program files are missing, follow the repair steps on page 12. |
| Browser stays closed or connection fails | Keep the server running. Open [http://127.0.0.1:7777/](http://127.0.0.1:7777/) in the guest desktop. Use numeric IPv4 and HTTP. The host computer’s loopback is a different machine. Look for GET in the serving terminal. |
| Already active or TCP 7777 busy | Use the port check on page 10. Reinstalling won’t free a busy port. |

## When the numbers look wrong

![**An invalid sequence** • Restore valid data and check again. A notice can appear on a successful state request.](../../screenshots/data-notice.png)

**No checkmark.** Save in the right folder, click Check findings and read Details. A changed rate registers immediately. A payout needs a spin.

**HTTP 402.** Under 10 ACAD, checks still work. Check the wager, payouts and sequence. Restoring an old scratch file can roll back counters.

**HTTP 409.** A stale tab or a change since the last request can require a refresh. Review the new figures before trying again. An already active membership cannot be redeemed twice.

**HTTP 422 or a data notice.** Fix quotes, brackets, spelling or amounts. Check the current invite. Wrapped Base64 is valid. The wallet needs exactly three distinct fields, each an integer from 0 through 9,007,199,254,740,991. Reduce values if the next spin would overflow.

**HTTP 500.** Check files and permissions. Damaged progress may require a full reset. Explain the loss of findings first.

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
| No listener | If the check ran successfully, try `cd ~/casino` and then `./start.sh` once. If it still fails, try a spare VM. |
| Another program or unclear result | Leave it running. If the PID is hidden, the check failed or you’re unsure, switch to a spare VM. Stop only a known service you own. |

---

# Recovery and reset

From `~/casino` run **one** command. Press **Ctrl+C** in the server terminal to stop. Closing the browser tab leaves Python running. For a running game, use the other terminal for commands.

| Command | What survives |
| --- | --- |
| `./start.sh` | Resume a stopped copy. Game state and discoveries persist. |
| `./reboot.sh` | Restart the local server. All game data and discoveries remain. |
| `./reset.sh` | Confirm factory data, new invitation and no membership. Checkmarks remain. All game edits are replaced. |
| `./reset.sh --all` | Confirm a fresh demonstration. Clears discoveries too. Expect 10 ACAD, zero spins and 0/4. |
| `./uninstall.sh` | The first prompt defaults to keeping saves for reinstall. Choose n to include data in removal. Review the list and confirm. Unrelated notes and the download remain. |

## Check the confirmation prompt

![**Keep progress** • This restores the game and keeps the checkmarks.](../../screenshots/reset.png) <!-- width=351 -->

![**Start fresh** • This also erases all discoveries. Press Enter at either prompt to cancel.](../../screenshots/reset-all.png) <!-- width=351 -->

> **The server changes terminals** / After a reboot or confirmed reset, keep the terminal that ran the command open. Use the other terminal for file edits.

**Fresh start checklist.** Refresh the page. Check for 10 ACAD, zero spins and 0/4. Keep old notes and scratch files off the projector.

---

# Repair a damaged installation

**Try a repair first.** Stop the game and rerun the inspected installer from page 2. It replaces program files while keeping recognized V3 data. If the data itself is broken, use page 11 instead.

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

## If the installer refuses an older folder

Stop the old copy. Inspect `ls -la ~/casino`. If this is an ordinary directory you own and the backup name is unused, move it aside. Leave unexpected links or ownership issues to the VM administrator.

```bash
mv -T -n ~/casino ~/casino-backup
```

Confirm the backup exists and `~/casino` is absent before a fresh install. Never discard a student’s work to fix a port conflict.
