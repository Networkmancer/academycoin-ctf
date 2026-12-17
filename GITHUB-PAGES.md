# Publish AcademyCoin on GitHub Pages

**What goes live** · A static classroom download page with the installer and checksum. Students run their own local game. You can close your computer after publishing. There is no EC2 instance, S3 bucket, application server or open class port to maintain.

## 1. Choose the public files

Extract **AcademyCoin-v3-public.zip**. Open the AcademyCoin folder. Its contents should include README.md, STUDENT-LAB.md, TEACHING.md, GITHUB-PAGES.md, build.py, src/ and docs/. The ready-to-use download is already in docs/.

Keep the private instructor ZIP, solution key, previous installers, test homes and any student data **outside** this folder. Public commit history can retain deleted files. To share the complete answer key with other instructors, use a separate restricted repository or share the instructor ZIP directly. The public teaching notes and in-game help are sufficient to run the lab.

## 2. Upload using the browser

1. Sign in to GitHub and open [New repository](https://github.com/new). Choose your account, use the name **academycoin**, and select **Public**. A short description could be “A fictional Linux and HTTP investigation for beginners. Four discoveries on one local VM.”
2. Leave the initial README, license and gitignore options empty. Create the repository. No license is selected in this project. Choose one yourself if you intend to grant reuse or redistribution rights.
3. In the empty repository choose **uploading an existing file**. In an initialized repository use **Add file → Upload files**.
4. Drag the **contents** of the extracted AcademyCoin folder into the upload area, including both folders. Do not upload the ZIP itself or nest the project inside another AcademyCoin directory.
5. Review the paths, add a commit message such as “Publish AcademyCoin classroom lab v3”, and commit to the main branch. If branch protection requires a pull request, merge it first.
6. Open the repository root. Check that **docs/index.html**, **docs/install_casino.sh** and **docs/install_casino.sh.sha256** exist. The separate **src/index.html** is the game interface. Leave it in src/.

## 3. Turn on Pages

1. In the repository open **Settings → Pages**. You need repository settings access.
2. Under **Build and deployment**, set **Source** to **Deploy from a branch**.
3. Select **main** (or your actual default branch), select **/docs** and click **Save**.
4. Open **Actions** to check the Pages deployment. When it succeeds, return to **Settings → Pages** and use **Visit site**. Enable **Enforce HTTPS** if offered.
5. Copy the URL displayed by GitHub. For an account named example-user and a repository named academycoin it usually looks like `https://example-user.github.io/academycoin/`. Use your actual URL. Add it to the repository’s About website field for a portfolio link.

## 4. Check the student experience

Open the Pages URL in a private browser window without signing in. Confirm the classroom banner appears, the green button saves a file named **install_casino.sh**, and **SHA-256** saves the adjacent checksum. If a file displays as text, save the linked file using its exact name. Do not use a GitHub HTML file-viewer page as the download.

On a test VM, use a fresh Downloads folder or check for duplicate filenames. Run one command at a time.

```bash
cd ~/Downloads
sha256sum -c install_casino.sh.sha256
less install_casino.sh
chmod +x install_casino.sh
./install_casino.sh
cd ~/casino
./start.sh
```

Expect `install_casino.sh: OK`. Stop if it fails. A same-site checksum checks file consistency. It cannot establish the publisher’s identity. Review the script before running it, then press Q to exit the viewer. No sudo. The browser should open **http://127.0.0.1:7777/** on the same VM. Verify that a click logs a POST, then stop with Ctrl+C. Share the HTTPS Pages URL with students.

## 5. Update a release

For changes to game files, edit `src/` and run the following from the extracted repository root on Linux.

```bash
python3 build.py
bash -n docs/install_casino.sh
(cd docs && sha256sum -c install_casino.sh.sha256)
```

Upload the changed source files plus both updated download files in their original locations. Editing only the public landing page requires changing only docs/index.html. Keep LF line endings. The generated Bash script includes readable Python and HTML. Never edit only the generated copy. Wait for a successful Pages deployment and repeat step 4.

Existing v3 users can stop the server and rerun the installer. It preserves their data. For the old v1 or v2 lab, stop the old server and move the old folder aside before installing. For example, if the destination does not already exist, use `mv -T -n ~/casino ~/casino-legacy` on Linux. Verify the backup before proceeding. This is a fresh v3 start. Never rerun the old installers as an upgrade.

## Troubleshooting and policy

- **404 at the site** — Check the branch, /docs selection, exact lowercase index.html and deployment status. A public repository is the simplest option for GitHub Free. Organization settings may restrict Pages.
- **Download 404** — Keep all three docs files together. The link starts with `./` so it respects the repository subpath.
- **Installer reports HTML** — Redownload from the green button and verify the checksum. Never suppress a browser warning to run a file.
- **Retire the site** — Use the unpublish control in Pages settings if available. To disable future branch publishing, set the publishing branch to None and save. Files in a public repository remain public. Existing downloads continue to work.

Keep the conspicuous simulation notice and the fictional nature of every claim clear. This project offers no real investment, gambling, payments, prizes or account access. The portal has no forms, trackers or automatic third-party requests. The optional, labeled YouTube link leaves the site. The simulated code field exists only on the local game. Hosting providers have their own request logging policies. A disclaimer cannot guarantee a particular moderation decision. Recheck the policies before publishing significant changes.

### Official references

- [Upload files to a repository](https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository)
- [Configure the Pages publishing source](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)
- [GitHub Pages limits and educational exercises](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits)
- [GitHub Acceptable Use Policies](https://docs.github.com/en/site-policy/acceptable-use-policies/github-acceptable-use-policies)
