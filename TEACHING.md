# Facilitating AcademyCoin

A relief activity after introductory Linux and networking. Offer it as a bonus alongside catch-up labs. Students need one desktop VM each. The browser, data and server all live on that VM. A terminal-first demo works even when isolated VMs cannot reach one another.

## Before class

- Download the installer once on a representative VM. Start it as an ordinary user. Verify the browser reaches the address printed by Python. Confirm that TCP 7777 is free before starting.
- Try the opening twice, then run `./reset.sh --all` in a second terminal under `~/casino`. Confirm the fresh display before sharing your screen.
- Have an offline copy of the script ready. The external ad plays no part in solving the challenge.
- Share the Pages URL and [student brief](STUDENT-LAB.md). Keep the source tree and any separate answer key off screen to preserve discovery.

## Run the room

| Time | Facilitation |
| --- | --- |
| 0–5 min | Announce an exciting business opportunity. Open the portal, point out the educational notice and inspect the file before running it. Show the browser and terminal together. Pause between the first two spins. |
| 5–10 min | Let everyone reproduce the demo. Show a plain directory listing and ask what the server might need to remember. |
| 10–35 min | Invite students to follow an idea, predict the result, change one thing and check. Encourage pairs to compare reasoning. Hints and individual walkthroughs are available locally. |
| Final 5 min | Ask for a volunteer to reproduce one discovery. Compare an HTTP GET with the POST after a click. Close the server together. |

If someone says “I already did that,” have them open the checked slot. When a student finds an unexpected technique, ask what the server accepted. A novel method can demonstrate a familiar underlying problem.

## Debrief

Firefox presents the interface. The Python process reads local data and decides what happened. Both programs use TCP even though they run on the same computer. The address 127.0.0.1 goes back to the local machine. A browser on a different computer would be talking to its own loopback interface.

Hiding a detail from the screen can discourage casual inspection. It cannot establish whether data deserves trust. In this simulation the student has the same local access as the application operator. That is a deliberate teaching choice.

No central dashboard or grading service exists. Check progress locally. The installed app offers individual worked solutions behind confirmed reveals so instructors can run the activity using this public repository alone.
