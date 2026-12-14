---
description: Review current changes (inline or via reviewer/security-reviewer) and save findings
argument-hint: [git range; default uncommitted changes]
allowed-tools: Bash(git diff:*), Bash(git ls-files:*), Bash(wc:*)
---
Range: $ARGUMENTS (default: uncommitted changes plus untracked files)
Changed: !`git diff --shortstat HEAD 2>/dev/null || echo "no commits yet"`
Untracked files: !`git ls-files --others --exclude-standard | wc -l`

1. If ≤300 changed lines and ≤5 files: review inline with the code-review-checklist skill. Read untracked files directly.
   Otherwise delegate to the `reviewer` agent.
2. If changes touch input parsing, auth, shell/exec, file paths, network, secrets, or dependencies, also delegate to `security-reviewer`. Never run more than 2 agents in parallel.
3. Save the combined findings (≤200 words) to `.work/review.md`.
4. Report the verdict and blocking items. Don't fix anything unless I ask.
