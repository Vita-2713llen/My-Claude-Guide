---
name: skills-sync
description: "Install new skills and update existing ones in all of the user's skill repositories when the user drops skill archives (.zip) or folders into the chat. Targets: Vita-2713llen/Claude-Workflow-Guide and Vita-2713llen/My-Claude-Guide (Claude pushes and merges into main itself) and qoders-AI/claude-workflow-guide (no GitHub access from Claude: Claude gives one terminal command, the user pushes it in GitHub Desktop). Also updates single files inside an installed skill. Use when the user uploads skill zips or says «нові скіли», «ось скіли», «заінсталь скіли», «онови скіли», «додай скіл у репо», «додай для кодерс», «онови файл у скілі», «update the skills», «install these skills»."
---

# skills-sync — new or updated skills → all three repos

The user only uploads archives and, for qoders, presses **Push origin** in GitHub Desktop. Everything else
is Claude's job. Talk to the user in Ukrainian, short, no git jargon. The user is a designer, not a developer.

| Repo | Who delivers | How |
|---|---|---|
| `Vita-2713llen/Claude-Workflow-Guide` | Claude | branch → PR → squash-merge into `main` |
| `Vita-2713llen/My-Claude-Guide` (public) | Claude | branch → PR → squash-merge into `main` |
| `qoders-AI/claude-workflow-guide` | the user | one terminal command (from `scripts/qoders-command.sh`), then **Push origin** in GitHub Desktop |

Claude has no access to the qoders-AI repo (the Claude GitHub App is not installed there, and it has the same
name as `Claude-Workflow-Guide`, so both cannot be attached to one session). That is why the qoders command
copies the skills from the public `My-Claude-Guide` `main`: **merge My-Claude-Guide first**, only then give the command.

## Procedure

1. **Unpack and look.** Each upload into its own new folder in the scratchpad. Read every `SKILL.md`
   frontmatter: the skill name comes from `name:` (the archive or folder name can differ, e.g.
   `wp-build-perrin.zip` holds `wp-build-playbook`). An archive can hold several skills, or a kit whose
   sub-skills live inside it (`wp-dev-kit/.claude/skills/*`) — those stay inside the kit.
   A file that is not a whole skill (e.g. `environment-guard.php`) → find where it lives in the installed
   skills (`git ls-tree -r --name-only origin/main | grep <file>`), replace only that file, confirm the path to the user.
2. **Attach and refresh both Vita repos.** If not in the session: `add_repo` (owner/repo above, access `push`),
   clone as the tool says. In each: `git fetch origin main`, work on the session's development branch
   brought up to date with `origin/main` (merge, never force-push).
3. **Apply** in each repo:
   `bash <this skill>/scripts/apply-skills.sh <repo dir> <zip or folder>...`
   It prints `NEW` / `UPDATED` / `SAME` per skill, replaces updated skills completely, keeps a repo-only
   per-skill `.gitignore`, adds the `.gitignore` allowlist for new skills and stages with `git add -f`.
   Check `git diff --cached --stat` looks sane (no `node_modules`, no `.bak`, no `__MACOSX`).
4. **Commit, push, PR, merge** in each repo: commit message `Install/update skills: <names>`; push the branch;
   create the PR and squash-merge it into `main` (`gh api` REST: `POST repos/{o}/{r}/pulls`, then
   `PUT repos/{o}/{r}/pulls/{n}/merge` with `merge_method=squash`). Then verify `main` with
   `git fetch origin main` + `diff -rq` against the unpacked source.
5. **qoders.** `bash <this skill>/scripts/qoders-command.sh <names...>` prints one line. Give it to the user
   with these steps (the user is on a Mac with GitHub Desktop; the command finds the clone by itself, no
   dragging folders, no keys — the source repo is public):
   1. Cmd + Space → `Terminal` → Enter.
   2. Paste the command → Enter.
   3. On **✅ ГОТОВО** → GitHub Desktop → **Push origin**.
   If «Папка:» prints nothing, the clone is elsewhere: ask for a screenshot of GitHub Desktop → **Show in Finder**.
   GitHub Desktop cannot commit these files itself (some skills carry a `.gitignore` that hides them) —
   that is why the command commits.
6. **Report** in Ukrainian: a table repo → status, which skills were new / updated / unchanged, PR links,
   and the qoders command. Point out anything odd you saw (e.g. a skill whose docs contradict a changed file)
   and ask before fixing it.

## Rules
- Never change the content of the user's skills beyond what was uploaded.
- Never delete a skill that was not in the upload (e.g. the old `page-check` in My-Claude-Guide) unless asked.
- Never force-push; never push to `main` directly — always PR + merge.
- No secrets, no personal data in commits.
- This skill is the user's personal tool: it lives only in the two Vita-2713llen repos and **never goes to
  qoders-AI** (`qoders-command.sh` drops it from the list by itself).
