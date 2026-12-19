# AcademyCoin screenshots

**Contains instructor spoilers.** For a first playthrough, use the [Student Guide](../docs/AcademyCoin-Student-Guide.pdf).

The PNG files are real captures of the V3 classroom release on Debian 13. The launch page was served locally under `/academycoin-ctf/`. The installer ran in a temporary home directory under a regular user account. WebKitGTK 2.54.3 rendered the installed casino at `http://127.0.0.1:7777/`. The terminal views are Bash sessions in VTE. Some captures show a selected region of the screen for legibility. Addresses, balances, results and progress are unchanged.

## Student views

| Moment | Images |
| --- | --- |
| Download | [Launch page](launch-page.png) · [Download controls](downloads.png) |
| Install and start | [Installer output](install.png) · [Serving terminal](server.png) · [Port check](port-check.png) |
| First visit | [Full game](welcome.png) · [Reels and tracker](game-panel.png) |
| Explore | [Directory](directory.png) · [Hint controls](hints.png) · [Reset prompt](reset.png) |

## Instructor views

The sequence follows pages 3–8 of the [Instructor Guide](../guides/AcademyCoin-Instructor-Guide.pdf). A regular reset between 02 and 03 preserves two checkmarks while restoring the initial sequence. The sample invitation belongs to that one game and has since been reset.

| Moment | Images |
| --- | --- |
| Opening | [First spin](jackpot.png) · [Second spin](correction.png) · [Full game](opening.png) · [HTTP log](spin-log.png) |
| 01 | [Listing](hidden.png) · [Sequence](sequence.png) · [Result](scripted-spins.png) |
| 02 | [Wallet edit](wallet-edit.png) · [Result](wallet-result.png) |
| 03 | [Payout file](rates.png) · [Result](payout.png) |
| 04 | [Receipt](receipt.png) · [Redemption](redeem.png) · [Membership](member.png) |
| Completion and recovery | [4/4](complete.png) · [Data notice](data-notice.png) · [Full reset](reset-all.png) |

## Firefox follow-up

Use a spare classroom desktop VM. Check automatic startup, tab order, small windows, reduced motion and the confirmation before revealing a solution. Stop the server with Ctrl+C in its current terminal.

## Optional automated check

For maintainers who already have Python Playwright and its Firefox browser available, run this from the repository root. Read the local installer first. Choose a new output path. The test checks local downloads and then executes that copy in a temporary home directory. It does not touch an existing game.

```bash
python3 tests/browser_check.py screenshots/review
```

The optional check takes four comparison shots in the new directory. It follows a different solution order and leaves the images used by the guides intact. The test serves the launch page under `/academycoin-ctf/`, verifies both downloads, runs the game, checks widths from 320 to 1280 pixels, exercises hints and all findings, and checks console errors. Review each PNG for legibility and privacy. This headless check does not cover Firefox auto-launch or an actual student session.
