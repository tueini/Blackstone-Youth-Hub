# Operational Rules & Standing Instructions

These standing rules govern all agent operations in this repository.

## 1. Strict File Fence (Scope Lock)
- **Scope Lock**: The agent is expressly forbidden from altering any file, line of code, or logic block that is not explicitly named in the Mission Objective or directly required to resolve the immediate task.
- **No Unprompted Refactoring**: Never "clean up," refactor, or modernize code that falls outside the exact scope of the mission. Existing variables, comments, and adjacent logic must be preserved exactly as they are found.
- **Native Editing Only**: Changes must be made using native IDE file-editing tools. Using terminal commands like `sed`, `awk`, or `echo` to modify files is strictly forbidden.
- **Terminal Autonomy**: Safe, read-only terminal commands (such as `grep`, `ls`, and `cat`) are pre-authorized without asking for confirmation, provided they fall strictly within the current Scope Lock and File Fence.

## 2. Autonomous Versioning & Documentation
- **Version Management**: The agent manages decimal version increments (Patch, Minor, Major) based on the human operator's defined level of update.
- **Mandatory Footer & Client Version Sync**: With every version increment, the agent MUST update `public/cfm-config.js` (`window.APP_VERSION_GLOBAL = "X.XX.XX"`), update the static fallback in `public/index.html`'s footer, and ensure the script tag has a cache-busting query parameter (`/cfm-config.js?v=X.XX.XX`) so the staging site footer immediately displays the new version upon deployment.
- **Documentation**: Every completed mission must conclude with updates to `PROJECT_STATE.md` and `CHANGELOG.md` reflecting the new version number and detailing the specific changes made.

## 3. Beta-First Execution
- **Development Workspace**: This Youth Hub project is developed in `zzWeb/BW_Youth/` (this folder). Do not work in or deploy from `Youth/Website-beta`, `Youth/Website`, or `zzWeb/BW_Website`.
- **Beta-First Deployment**: All new features, bug fixes, and architectural changes must be deployed to `test.blackstoneward.org` (`firebase deploy --only hosting:staging --project blackstoneward-b861c`) first, after the approval checkpoint below. Production deployment requires separate explicit approval (see Release Order). Direct production edits are strictly forbidden.

## 4. Code First, Deploy Second (Approval Gate)
- **No Local Bot Verification**: Do not launch local servers (`python3 -m http.server`, etc.) or utilize a headless browser subagent to verify work unless explicitly commanded.
- **Workflow**:
  1. Write the code locally.
  2. Stop and report: `"Code Complete. Awaiting deployment approval."`
  3. Wait for the human operator to test and explicitly reply `"Approved"`.
  4. Only execute deployment (e.g., `firebase deploy --only hosting:staging`) after receiving explicit approval.

## 5. Security & Credentials
- **No Hardcoded Secrets**: No passwords, hashes, or API keys are to be hardcoded into client-side JavaScript (`public/` directory). All sensitive logic must be deferred to Firebase Authentication, Cloud Functions, or Firestore Security Rules.

## 6. Shared Database Warning (Firestore Bleed Risk)
- **Shared Instance**: The Beta and Production environments share the exact same Firestore instance (`blackstoneward-b861c`).
- **No Destructive Testing**: Never run broad "Delete All" scripts in Beta, as they will wipe live production data.
- **Security Rule Bleed**: Any `firestore.rules` deployed from Beta instantly apply to the live Production site. Proceed with extreme caution.

## 7. Prompting Template (For Human Operator)
All missions should follow this structure to ensure compliance:

**Mission Objective:** @Workspace [State the goal or the specific bug to fix].

**Execution Plan:**
1. [Step 1]
2. [Step 2]
3. Update versioning and documentation (`PROJECT_STATE.md`, `CHANGELOG.md`).

**CRITICAL CONSTRAINTS (Scope Lock):**
- **File Fence:** You may ONLY modify [List specific files].
- **No Refactoring:** Do not alter any code unrelated to this specific objective.
- **Native Editing:** Do not use `sed` or terminal commands to edit files.

**Execution Checkpoint:** Do not launch a local server or browser subagent. Once the code is written locally, STOP and wait for my review. I will reply "Approved" when I am ready for you to run `firebase deploy`.

## 8. Automated GitHub Push Protocol (DevOps SOP)
GitHub authentication is securely handled via the system-authenticated GitHub CLI (`gh`) and macOS Keychain on this machine. Automated pushes are enabled.

### Phase 1: Agent Preparation & Push (IDE)
When instructed to push to GitHub (e.g., *"commit and push to GitHub"* or *"push to beta-admin"*), the agent stages, commits with the synchronized version number, and pushes directly to GitHub:
```bash
git add .
git commit -m "[Insert descriptive message here]"
git push origin beta-admin
```
No manual PAT tokens or external terminal commands are required from the human operator.

**Release Order governs push timing**: The "Release Order (locked, Duane 2026-11-27)" section below governs when a push happens. When Duane approves staging (in any wording, not a specific phrase), that approval also covers committing and pushing to GitHub — commit and push right away, with no extra prompt. Do not wait for a separate "push" instruction. The safety rules in this section (authenticated `gh` push to the hub's existing remote and branch) still apply.

### Phase 2: Pull Request (`gh`)
Where this hub uses a branch plus PR flow (push `beta-admin`, PR into `main`):
1. After the push in Phase 1, open or update the pull request yourself with `gh` (for example `gh pr create` or `gh pr view`).
2. Do not wait on a separate merge step unless Duane asks.
3. Production deploy still requires Duane's separate approval (Phase 4 / Release Order step 4). A merged PR is not production approval.

### Phase 4: Production Deploy (separate approval)
The old "sync local `Website/` from `origin/main`" step is retired. Canonical production files live in `zzWeb/BW_Youth`. Do not pull into or deploy from `Youth/Website`, `Youth/Website-beta`, or `zzWeb/BW_Website`.

Production deploy happens only after Duane separately approves it, per Release Order. Do not treat a staging approval, a GitHub push, or a merge to `main` as production approval. The `.agents/skills/production-release/` skill covers this step.

Before deploying, automatically check that `git status` is clean and that local HEAD matches the pushed remote. If anything is uncommitted or local does not match GitHub, refuse the production deploy. Never deploy production code that isn't on GitHub.

Production command (from this folder only):
`cd /Users/dharris/Documents/0Church/Blackstone_Ward/zzWeb/BW_Youth && firebase deploy --only hosting:youth --project blackstoneward-b861c` (`youth.blackstoneward.org`).
   - **WARNING (2026-11-19)**: NEVER use `--public ../Website/public`. It publishes the stale legacy `Youth/Website` folder and rolls production back. NEVER deploy production from `BW_Website`, `Youth/Website-beta` or `Youth/Website`. NEVER run `firebase deploy` without `--only hosting:<target>`, because a bare deploy also pushes Firestore rules and Functions to the shared `blackstoneward-b861c` project.
   - **config.js (7.19.18):** `public/js/config.js` is gitignored and required for Youth Admin. Hosting deploys run `scripts/ensure-youth-config.sh` as a Firebase predeploy hook (it copies the file into the deploy tree if missing; it never prints the file contents). Never commit `config.js`. To point at a specific copy, set `YOUTH_CONFIG_JS`.


## Release Order (locked, Duane 2026-11-27)
1. Work locally on the laptop, in the zzWeb/<hub> folder. Stop at "Code Complete. Awaiting deployment approval."
2. Staging: after Duane approves, deploy with `--only hosting:staging` (one hub, version bump, CHANGELOG.md and PROJECT_STATE.md). Duane tests it.
3. GitHub: when Duane approves staging (in any wording, not a specific phrase), that approval also covers committing and pushing to GitHub. Commit and push right away, with no extra prompt. Then confirm to Duane in one line: "Pushed <repo> <branch> @ <short hash>". Use the hub's existing remote and branch. Where a hub uses a branch plus PR flow, push the branch and open or update the PR yourself with `gh`. Merge to main right away per "Merging to main" below.

### Merging to main (locked, Duane 2026-11-28)
- main = production truth. Production deploys only from main.
- Feature work happens on a branch (e.g. the Handbook build); small fixes may commit straight to main after Duane approves staging.
- Duane's staging approval of what he tested on staging, in any wording (not a specific phrase), is also the merge approval: push the branch, open/update the PR with gh, and merge to main right away, no extra prompt. Confirm in one line: "Merged <branch> → main @ <short hash>".
- Only merge exactly what Duane tested on staging. If main moved since, rebase/merge main into the branch and re-stage before merging.
- Before production: main clean and matching GitHub; tag each production release with its version (e.g. v1.4.2) for easy rollback.
- Never force-push main; don't delete a branch until it's merged.

4. Production: only after Duane separately approves it. Before deploying, automatically check that `git status` is clean and that local HEAD matches the pushed remote. If anything is uncommitted or local does not match GitHub, refuse the production deploy. Never deploy production code that isn't on GitHub. Always use `--only hosting:<target>`.
5. Mac mini mirror: (placeholder, to be added later)

## Placeholder / Hint Text Consistency (standing rule, Duane, 2026-11-23 12:13 AM ET)
- When editing placeholder or hint text in form fields, keep the example pattern already used in this hub or across hubs. Do not replace specific example names (such as "e.g. Mahonri Moriancumer") with generic text, or generic text with specific names, unless Duane explicitly asks.
- Consistency with prior usage is required. Flag any deviation to Duane and get his approval before making it.
- Applies to both new code changes and deployment steps (check before staging or production that hint text has not drifted from the established pattern).
