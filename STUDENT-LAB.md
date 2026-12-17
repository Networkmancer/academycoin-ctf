# AcademyCoin | Investor due diligence

**Your mission** · Find four different ways AcademyCoin trusts information it should have checked. You have permission to investigate your own local copy.

## Get in

1. Download `install_casino.sh` from the class page in your Linux VM. Keep the file in Downloads. If the browser flags it, pause and check with the instructor.
2. In a terminal, run these commands one line at a time. Inspect the file with `less` and press **Q** when done. Proceed only with a trusted copy.

```bash
cd ~/Downloads
less install_casino.sh
chmod +x install_casino.sh
./install_casino.sh
cd ~/casino
./start.sh
```

3. Leave the terminal running. Open `http://127.0.0.1:7777/` in the same VM if Firefox does not launch. Click **Spin** once. Take a moment to enjoy your financial genius. Click again.

## Investigate

Keep the game open. In a second terminal run `cd ~/casino` and `ls`. Start with what catches your attention. The company left a guide in `readme.txt`.

- You can read the installed files, try ordinary Linux commands, edit the game’s data and use the browser controls. Leave program code, scripts, tracking records and browser display alone. Stay inside your own lab. Use no personal information or real codes.
- Try one idea at a time. Save your change. Click **Check findings** or refresh. This costs nothing. If you see a message about changed data, check the new figures before spinning again.
- A numbered checkmark means the server recognized something new. Open **Details** to see what it observed. Repeating the same trick in another way still counts once.
- Pick a numbered slot for up to three optional hints. **Show me how** asks for confirmation before revealing only that walkthrough. Reading a hint or solution does not change your progress. Trying it yourself counts.
- The goal is **4/4 discovered**. Show the tracker and explain one observation in your own words. For example, describe what you did, what the browser displayed and what the terminal recorded. An unexpected fifth idea is worth sharing.

## Getting unstuck

| Symptom | Try this |
| --- | --- |
| File missing | Run `pwd` and `ls`. Check the actual download location and filename. |
| No browser | Use the exact local address above. Keep the original terminal running. |
| Address busy | Check your other terminals for the running lab. Use `./reboot.sh` for your copy only. |
| No new checkmark | Save the edit, read the server feedback and use Check findings. Check existing Details. |
| Error or empty balance | Undo your last edit or use Crypto Bankruptcy. |
| No more time | Stop with Ctrl+C. Resume later with `cd ~/casino` and `./start.sh`. |

From `~/casino`, **`./reset.sh`** restores the game and keeps discoveries. **`./reset.sh --all`** clears them too. Both ask first and reopen the game. **`./uninstall.sh`** offers save retention and shows what will be removed. Your browser download and personal notes remain.
