# AcademyCoin Casino

**The casino is rigged against your students. Can they rig it back?**

AcademyCoin promises new investors ten fictional coins and a chance to make millions. The founders have audited their own crypto casino. They’re pleased to report that it’s hacker-proof.

In this beginner Linux capture the flag (CTF) activity, students put that claim to the test. They play in a browser and use a terminal to find **four ways the casino trusts local data**.

Use AcademyCoin as an independent lab, a group investigation or a supplemental challenge.

**Estimated time** · 30–45 minutes with a prepared Linux environment.

## Get started

| Resource | What you’ll find |
| --- | --- |
| [Student Guide (PDF)](docs/AcademyCoin-Student-Guide.pdf) | The investor welcome package, with instructions for installing, playing and resuming the investigation. |
| [Download page](https://networkmancer.github.io/academycoin-ctf/) | The founders’ pitch and the Linux installer. |
| [Troubleshooting Guide (PDF)](docs/AcademyCoin-Troubleshooting.pdf) | Help with startup, port conflicts and recovery, without revealing the findings. |
| [Instructor Guide (PDF) · spoilers](guides/AcademyCoin-Instructor-Guide.pdf) | Preparation notes, an optional opening demonstration, the answer key and debrief questions. |

![A spin in the browser sets the reels in motion and updates the AcademyCoin wallet balance.](screenshots/AcademyCoin-Casino.gif)

## What students investigate

What does the casino remember between spins? Where does it get that information?

Each student runs a local copy of the casino and compares what happens on screen with what they find in hidden files, encoded records, configuration files and logs. To explain a finding, they trace a change on disk to a decision the server made and a result in the browser.

![The browser shows a jackpot and 0/4 discoveries while a student opens ~/casino in a Linux terminal and lists its files.](screenshots/AcademyCoin-Browser-Terminal.gif)

The browser says **Jackpot!** For the same spin, `~/casino/support.log` simply says `Spin recorded`.

![The last two lines of support.log show “Spin recorded” and a successful POST request to /api/spin.](screenshots/AcademyCoin-Investigation.gif)

Students can tackle the four findings in any order and use **Check findings** to track their progress. The casino’s entire investor support department lives in `~/casino/Hints/`, with three progressive hints for each finding.

**Optional networking extension** · Students compare browser actions with the local server log. How can two spins with very different payouts both return HTTP 200?

## What each student needs

- **Experience.** Students should be comfortable moving between directories, listing files in a terminal and saving changes in a text editor. No programming experience is required.
- **Linux environment.** A desktop or virtual machine (VM) running Kali Linux, Ubuntu, Debian or another compatible Debian-based distribution. Students need a regular user account and permission to run the installer.
- **Software.** Bash, Python 3.9 or newer, standard Linux utilities, a browser and a text editor.

The installer starts a local server at `127.0.0.1:7777`. TCP port 7777 must be available. If the casino runs in a VM, the browser needs to run inside it too. All four findings work offline after installation.

## Feedback

What did your students notice first? [Share feedback or report a problem](https://github.com/Networkmancer/academycoin-ctf/issues). Please leave student names and personal details out of public posts.
