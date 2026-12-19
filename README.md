# AcademyCoin Casino

AcademyCoin pitches a once-in-a-lifetime crypto investment. **The casino is rigged against your students. Can they rig it back?**

In this beginner Linux capture the flag (CTF) activity, students run a fictional casino on their own computer. They play in a browser and use a terminal to investigate **four ways the casino trusts local data**.

**Estimated time** · 30–45 minutes with a prepared Linux environment. Completion times vary.

Use AcademyCoin as an independent lab, a group investigation or a supplemental challenge. Students can try their luck on the first two spins themselves, or you can demonstrate the opening.

[Open the investor welcome package (PDF)](docs/AcademyCoin-Student-Guide.pdf) · [Visit the download page](https://networkmancer.github.io/academycoin-ctf/)

![AcademyCoin at the start of a game with 10 ACAD and four undiscovered findings](screenshots/welcome.png)

## What students do

In this satire of a crypto rug pull, everyone starts with ten fictional coins, a chance to make millions and the founders’ assurance that the casino is hacker-proof. Students audit that claim.

The four findings can be completed in any order. Students explore their own copy, compare files with what they see in the browser and use **Check findings** to track progress. Progressive hints are available in `~/casino/Hints/`.

Along the way, students work with Linux directories, permissions, hidden files, encoded records, configuration files and logs. To explain a finding, they connect what changed on disk with what the server accepted and what appeared in the browser.

**Optional networking extension.** Students can compare browser actions with requests in the local server log and explain how two spins with different payouts both returned HTTP 200.

## What each student needs

- **Prior experience.** Students should be comfortable navigating directories in a terminal, listing files and saving changes in a text editor. No programming experience is required.
- **Environment.** A Kali, Debian or Ubuntu desktop or virtual machine (VM) with a regular user account, Bash, Python 3.9 or newer, common Linux utilities, a browser and a text editor.
- **Local access.** The installer starts a server at `127.0.0.1:7777`. Port 7777 must be available. Students leave that terminal open and investigate in a second one. If the casino runs in a VM, open the browser there too.

All four findings work offline after installation.

## Guides

| Resource | When to use it |
| --- | --- |
| [Student Guide](docs/AcademyCoin-Student-Guide.pdf) | Start here for installation, the investor pitch and the investigation. |
| [Troubleshooting Guide](docs/AcademyCoin-Troubleshooting.pdf) | Share with students for startup problems, a busy port or help resuming a game. |
| [Instructor Guide · spoilers](guides/AcademyCoin-Instructor-Guide.pdf) | Check preparation requirements, preview the optional opening and consult the answer key and debrief. |

**What did your students notice first?** [Share feedback or report a problem](https://github.com/Networkmancer/academycoin-ctf/issues). Please leave student names and personal details out of public posts.
