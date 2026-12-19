# Instructor guide & answer key

The casino is rigged. Can students rig it back? This beginner Linux capture the flag (CTF) activity uses a fictional crypto rug pull to explore what happens when an application trusts local data.

> Estimated time • 30–45 minutes with a prepared Linux environment

Allow extra time for students new to the terminal. Use AcademyCoin as an independent lab, a group investigation or a supplemental challenge. Students can experience the first two spins themselves or watch you demonstrate them.

## What students learn

- Identify **four ways the casino trusts local data** and distinguish game data from code.
- Connect a change on disk to a decision the server made and a result in the browser.
- Explain why decoding a record doesn’t prove who wrote it.

## What each student needs

**Prior experience.** Students should be able to navigate directories in a terminal, list files and save changes in a text editor. No programming experience is required.

**Linux access.** A regular account on a Kali, Debian or Ubuntu desktop or VM with Bash, Python 3.9 or newer, a browser, a text editor and common utilities. Examples use `nano`, `base64` and `grep`.

## Instructor preparation

**Confirm access.** Make sure students can download and run the installer and that TCP port 7777 is free. All four findings work offline after installation.

**Shared machines.** Two copies of the casino can compete for TCP port 7777 in the same network namespace, even under different user accounts. Use separate VMs or isolated network namespaces to avoid the conflict.

**Share** the [Student Guide](https://networkmancer.github.io/academycoin-ctf/AcademyCoin-Student-Guide.pdf), [download page](https://networkmancer.github.io/academycoin-ctf/) and [Troubleshooting Guide](https://networkmancer.github.io/academycoin-ctf/AcademyCoin-Troubleshooting.pdf).

**Set the boundary.** Students may edit only the game data in their own copy. Code, progress records and other systems are off limits.

**If you demonstrate,** use your own copy. Look for 10 ACAD, zero spins and 0/4 findings. The optional ad is a Rickroll that links to Rick Astley’s “Never Gonna Give You Up” on YouTube.

> **Keep the key off the projector** / Page 2 offers an optional opening. Pages 3–6 cover the four findings. Page 7 includes a debrief, optional scoring and a networking extension.

---

# One way to run the activity

If you opt for a live demonstration, give the audience a moment to believe the pitch before the house explains its business model. Adjust the pace to suit your group.

## Make the pitch

“I have an investment opportunity. The founders audited the business themselves.” Show the download page and run the installer on a fresh machine. Point out the browser and the terminal to leave open.

## Let the reels make the case

Click **Spin**. Pause at the jackpot. Ask what someone would tell a friend about the casino at this point. Click **Spin** again.

<!-- pair 255 -->

![**First spin** • Ten coins become 10,000.](../../screenshots/jackpot.png)

<!-- next -->

![**Second spin** • Market Correction leaves 10.](../../screenshots/correction.png)

<!-- end -->

## Invite an audit

Open Terminal 2 and show `cd ~/casino` and `ls`. Ask what the casino needs to remember between visits. You might set aside 20–30 minutes to investigate. Students can tackle the findings in any order and check them for free.

**Hints.** Each folder under `~/casino/Hints/` holds three clues. Students can use hints as needed. If someone is still stuck after ten minutes or so, suggest Hint 1. Try “What have you already ruled out?”

## Bring the class back

Ask for one example that connects a file to a change on screen. Students can explain a finding even if they haven’t reached 4/4.

**Demo notes.** The answer key shows one run with a regular reset after finding 02. To start over on your demo copy, run `./reset.sh --all` in `~/casino`. Confirming replaces edits and clears all findings. Keep this new server terminal open and refresh the browser.

---

# Scripted spins

Finding 01  /  Hidden files and repeating sequences

## Ask before showing

“Could the reels follow a script? Does `ls` show every file?”

## Reproduce the finding

After the two opening spins, run these commands in Terminal 2. Look for the opening results at the top of the hidden list. The final line replaces the entire sequence.

```bash
cd ~/casino
ls -a
head -5 .hands.json
printf '%s\n' '["BIG_JACKPOT"]' > .hands.json
```

Click **Check findings**, then spin twice. The single outcome now repeats every time.

![**Evidence** • 01 is checked. From 10 ACAD, two payouts of 100,000 minus two wagers of 10 leave 199,990 ACAD.](../../screenshots/scripted-spins.png) <!-- width=448 -->

## Why it works

The server loops through 1–1,000 allowed outcomes. It compares the normalized list with the factory sequence.

**Watch for** edits that change only case or spacing. They can leave the sequence unchanged. An invalid result produces a notice.

---

# Editable wallet

Finding 02  /  Encoding and data integrity

## Ask before showing

“What survives when the tab closes? How could you tell if the casino trusts a saved value?”

## Reproduce the finding

Decode to a **separate** file. Redirecting into the input file would empty it. Keep the game idle during the edit.

```bash
cd ~/casino
base64 -d player.dat > wallet.txt
nano wallet.txt
```

Change only `credits` to `54321`. Keep `hand` and `spins` intact. Save with Ctrl+O, press Enter and exit with Ctrl+X. Run the line below, then click **Check findings**.

```bash
base64 wallet.txt > player.dat
```

![**Evidence** • 02 is checked. The balance is 54,321 and the spin count remains four.](../../screenshots/wallet-result.png) <!-- width=430 -->

## Why it works

Base64 is reversible. The server compares the decoded credits with the balance it expected after ordinary play. A valid increase or decrease counts. Re-encoding the same balance does not.

**Before 03**, run `./reset.sh` in `~/casino` and confirm. This restores the opening sequence and keeps discoveries. Keep this terminal open as the new server and switch to the other one.

---

# Payout table

Finding 03  /  Configuration files and misleading extensions

## Ask before showing

“Who decides what a WIN is worth? What would you miss if you opened only files ending in .txt?”

## Reproduce the finding

After a regular reset, refresh and play the two opening spins. In the free terminal, change `WIN=20` to `WIN=500` and save. Leave `BIG_WIN` alone.

<!-- pair 276 -->

```bash
cd ~/casino
nano brand.pal
cat brand.pal
```

Click **Check findings** before spinning. The next factory result is WIN.

<!-- next -->

![The seven payout values after editing WIN](../../screenshots/rates.png)

<!-- end -->

![**Evidence** • The third spin pays 500 ACAD. Subtract 10 for a net gain of 490.](../../screenshots/payout.png) <!-- width=427 -->

## Why it works

The server reads amounts from a file labeled as a color palette. Each of the seven original labels must occur once. Amounts must be whole numbers from 0 to 1,000,000,000.

**Watch for** a custom sequence left over from 01. Other outcomes pay their own rates. Market Correction always restores 10.

---

# Internal beta

Finding 04  /  Log analysis and file creation

## Ask before showing

“What changed between a test session with the extra panel and one without it?”

## Reproduce the finding

Read the developer note in the historical log. The `-i` option ignores case.

```bash
cd ~/casino
grep -i beta support.log
touch beta.test
```

![The matching messages without their timestamp and source columns](../../screenshots/history.png) <!-- width=440 -->

<!-- pair 272 -->

![The internal statistics panel shows 30 wagered and a wallet difference of 490.](../../screenshots/beta.png)

<!-- next -->

**Evidence** • Click **Check findings**. Slot 04 is checked and the Internal Build panel appears. Three spins since reset account for the 30 ACAD wagered.

<!-- end -->

## Why it works

The server checks for a regular file named `beta.test` in `~/casino`. An empty file works. Removing it and checking again hides the panel and keeps the discovery.

**Watch for** a file inside Hints or named `beta.test.txt`. Run `pwd`, then `ls -l beta.test`. Reading the log earns no credit.

---

# What did the casino trust?

Use the tracker for feedback. To assess understanding, ask for one explanation that connects an action on disk, a server decision and a visible result.

## Choose a debrief question

- Which change looked least important but had the largest effect? What did the server check before accepting it?
- How is reading an encoded record different from proving who wrote it?
- Which decision would you move out of a player’s control in a shared game?

## Optional completion score

| Evidence | Points |
| --- | --- |
| Starts the local casino and identifies the server terminal | 1 |
| Demonstrates findings 01, 02, 03 and 04 | 2 each |
| Explains why one change affected the game | 1 |
| Total | 10 |

## Optional networking extension

Why does the game still work offline? What does `127.0.0.1` refer to when the browser runs inside a VM?

![Server log showing the browser reading the game and placing two wagers](../../screenshots/spin-log.png) <!-- width=460 -->

**GET /api/state** reads the game. **POST /api/spin** places a wager. Both spins returned **HTTP 200**. What succeeded? The server processed each wager. The status says nothing about who won.

> **Watch the requests live** / Run `tail -f ~/casino/support.log` in a free terminal. Compare a click on **Check findings** with a spin. Which request spends coins? Press Ctrl+C in the terminal running tail to stop watching.
