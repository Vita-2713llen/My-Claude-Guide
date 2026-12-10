#!/usr/bin/env bash
# Print the one-line terminal command that brings the given skills into the user's local clone of
# qoders-AI/claude-workflow-guide (this session has no GitHub access to that repo).
# Source = the public repo Vita-2713llen/My-Claude-Guide, branch main — run it only AFTER that merge.
#   bash qoders-command.sh <skill name>...
set -euo pipefail
# skills-sync itself is the user's personal tool: it never goes to qoders-AI.
set -- $(printf '%s\n' "$@" | grep -vx 'skills-sync' || true)
[[ $# -ge 1 ]] || { echo "Usage: bash qoders-command.sh <skill name>...  (skills-sync is never sent to qoders)" >&2; exit 1; }
paths=""; allow=""
for n in "$@"; do
  paths+=" .claude/skills/$n"
  allow+="grep -qx '!.claude/skills/$n/' .gitignore || printf '\\n!.claude/skills/$n/\\n!.claude/skills/$n/**\\n' >> .gitignore; "
done
cat <<CMD
D=\$(find ~/Documents ~/Desktop ~/GitHub ~/Developer ~/Projects -maxdepth 4 -path '*/.git/config' 2>/dev/null | while read -r f; do grep -qi 'qoders-AI/claude-workflow-guide' "\$f" && { dirname "\$(dirname "\$f")"; break; }; done); echo "Папка: \$D"; [ -n "\$D" ] && cd "\$D" && git checkout main && git fetch https://github.com/Vita-2713llen/My-Claude-Guide main && rm -rf$paths && git checkout FETCH_HEAD --$paths && { $allow} && git add .gitignore && git add -A -f$paths && git commit -m "Update skills: $*" && echo "✅ ГОТОВО — тепер Push origin у GitHub Desktop"
CMD
