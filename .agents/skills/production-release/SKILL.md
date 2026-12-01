---
name: production-release
description: >-
  Production deploy workflow for the Youth Hub, used after Duane separately
  approves production (staging approval is not enough). Use this skill when
  the user approves a production deploy of youth.blackstoneward.org, or reports
  a merge to main and asks to deploy production.
---

# Production Release: Youth Hub Production Deploy

This skill deploys the Youth Hub to the live Firebase production site (`youth.blackstoneward.org`) from `zzWeb/BW_Youth` only, after a separate production approval. It follows "Release Order (locked, Duane 2026-11-27)" in AGENTS.md.

The old "sync local `Website/` from `origin/main`" step is retired. Canonical production files live in `zzWeb/BW_Youth`. Do not pull into or deploy from `Youth/Website`, `Youth/Website-beta`, or `zzWeb/BW_Website`.

## Trigger Conditions
Activate this skill whenever:
- Duane separately approves a Youth production deploy (after staging has already been approved and pushed per Release Order).
- The user reports any of: *"merge completed"*, *"merge done"*, *"PR done"*, *"PR completed"*, *"PR merged"*, *"Merged to main"*, and asks to deploy production.
- The user asks to deploy Youth to production.

A staging approval ("Approved" or "looks good") is not production approval.

---

## Approval Gate — Deploy to Firebase Production Site

### 1. Prompt for Approval
**NEVER** deploy to production automatically after a staging approval, a GitHub push, or a merge to main.
Prompt the user for a separate, explicit approval:

> *"Staging is approved and on GitHub. Would you like me to deploy to the Firebase production site (`youth.blackstoneward.org` / `hosting:youth`) from `zzWeb/BW_Youth`?"*

Stop and await the user's explicit reply. Do not treat a staging approval as production approval.

### 2. Execution (Upon Approval)
Once approved:
1. In `zzWeb/BW_Youth`, automatically check that `git status` is clean and that local HEAD matches the pushed remote. If either check fails, push first or stop and tell Duane. Never deploy production code that isn't on GitHub.
2. Deploy from `zzWeb/BW_Youth` only:
   ```bash
   cd /Users/dharris/Documents/0Church/Blackstone_Ward/zzWeb/BW_Youth && firebase deploy --only hosting:youth --project blackstoneward-b861c
   ```
   **WARNING (2026-11-19)**: NEVER use `--public ../Website/public`. It publishes the stale legacy `Youth/Website` folder and rolls production back. NEVER deploy production from `BW_Website`, `Youth/Website-beta` or `Youth/Website`. NEVER run `firebase deploy` without `--only hosting:<target>`, because a bare deploy also pushes Firestore rules and Functions to the shared `blackstoneward-b861c` project. A Firebase predeploy hook (`scripts/ensure-youth-config.sh`) copies gitignored `public/js/config.js` into the deploy tree if it is missing; it never prints the file contents. Never commit `config.js`. Set `YOUTH_CONFIG_JS` to choose the source copy.
3. Verify output confirms:
   - `✔ Deploy complete!`
   - Target is `youth-blackstoneward` (associated with `youth.blackstoneward.org`).
4. Report completion and remind the user to perform any live smoke test checks on the production URL (`https://youth.blackstoneward.org`).
