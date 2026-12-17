---
description: Close a RouteReady work block with verification, documentation sync, and a prepared commit command (usage — /finish-block 5)
---

Close block $ARGUMENTS.

1. Follow `/check-dod $ARGUMENTS`; do not continue with a failure.
2. Synchronize any touched decision, assumption, deferred item, architecture contract, configuration contract, or type ownership record.
3. Review `git diff --check`, `git diff --stat`, and `git status --short`.
4. Never run `git commit` or `git push`.
5. Print one ready-to-paste command in this form:

   `git add -A && git commit -m $'<concise imperative subject>\n\n<one sentence per line describing what changed and why>'`

   Use a single `-m` with an ANSI-C quoted string so the whole message is visible in the command, and escape a straight apostrophe as `\'`. Do not use a heredoc and do not write the message to a file.

6. Do not add `Co-Authored-By` or any AI-attribution footer.
7. End with what the block delivered and the next concrete action.
