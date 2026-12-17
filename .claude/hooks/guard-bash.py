#!/usr/bin/env python3
"""PreToolUse guard for Bash: refuses the commands RouteReady never lets an agent run.

The deny list in settings.json matches the start of a command only, so `git status && git commit`,
`bash -c 'git push'`, `git -C . commit`, or `env git commit` would pass it.
This hook reads the whole command line and refuses a forbidden command wherever it appears in a chain.
It is defence in depth for an honest agent, not a sandbox: a determined program can always find another spelling.

Run `python3 .claude/hooks/guard-bash.py --self-test` to prove every rule both blocks and lets through what it should.
"""

from __future__ import annotations

import json
import re
import sys

# Where a command can start: the beginning, after a separator, inside $( ) or backticks, or inside `bash -c '...'`.
# Matching only there keeps `grep -n "git commit" docs/PLAN.md` from being refused.
START = r"(?:^|[;&|(`{]|\$\(|\b(?:bash|sh|zsh)\s+-c\s+['\"])\s*"

# Prefixes that run the command after them unchanged.
WRAPPERS = r"(?:(?:env(?:\s+-\S+)*(?:\s+\w+=\S*)*|command|exec|nohup|time|xargs(?:\s+-\S+)*)\s+)*"

# `git` followed by global options such as `-C dir` or `-c key=value`, before the subcommand.
GIT = START + WRAPPERS + r"git(?:\s+(?:-C|-c)\s+\S+|\s+--?[\w-]+(?:=\S+)?)*\s+"

RULES: list[tuple[str, re.Pattern[str], str]] = [
    (
        "commit",
        re.compile(GIT + r"commit(?![\w-])"),
        "A person commits by hand: print a ready-to-paste `git commit` command instead (CLAUDE.md, process rule 6).",
    ),
    (
        "push",
        re.compile(GIT + r"push(?![\w-])"),
        "A person pushes by hand: nothing leaves this machine from an agent session (CLAUDE.md, process rule 6).",
    ),
    (
        "history",
        re.compile(
            GIT + r"(?:reset\s+--hard|clean\s+-\w*f|rebase|filter-branch|filter-repo|update-ref"
            r"|branch\s+-D|stash\s+(?:drop|clear)|checkout\s+--\s+\.|restore\s+(?:--staged\s+)?\.(?:\s|$))"
        ),
        "This rewrites history or discards work. Describe what is needed and let the person run it.",
    ),
    (
        "skip-hooks",
        re.compile(r"\s--no-verify\b"),
        "Git hooks are never skipped.",
    ),
    (
        "network",
        re.compile(START + WRAPPERS + r"(?:curl|wget|nc|ncat|netcat|telnet|ssh|scp|sftp|ftp|rsync)\b"),
        "RouteReady works offline (decision D11): no network client runs from an agent session.",
    ),
    (
        "network-script",
        re.compile(
            r"\b(?:python3?|ruby|perl|node)\b[^;&|]*\s-[ce]\b[^;&|]*"
            r"(?:urllib|http\.client|socket|requests|fetch\(|Net::HTTP|LWP|https?://)"
        ),
        "RouteReady works offline (decision D11): a script one-liner may not open a connection either.",
    ),
    (
        "secrets",
        re.compile(
            r"(?:^|[\s'\"=/])(?:\.env(?!\.example\b)(?:\.[\w-]+)?|\.netrc|[\w.-]+\.(?:p8|p12|mobileprovision))(?=$|[\s'\";|&)])"
            r"|(?:~|\$HOME|\$\{HOME\})/\.(?:ssh|aws|gnupg)\b|/\.(?:ssh|aws|gnupg)/"
        ),
        "Secrets and signing material are never read, copied, or printed.",
    ),
    (
        "github-write",
        re.compile(
            START + WRAPPERS + r"gh\s+(?:\S+\s+(?:create|edit|merge|close|reopen|delete|comment|review|ready|lock|upload)\b"
            r"|api\b[^;&|]*(?:-X|--method)\s*(?:POST|PATCH|PUT|DELETE))",
            re.IGNORECASE,
        ),
        "Changes on GitHub are made by a person: show the exact command instead.",
    ),
    (
        "sudo",
        re.compile(START + WRAPPERS + r"sudo\b"),
        "No privilege escalation in this project.",
    ),
]


def refusal(command: str) -> tuple[str, str] | None:
    """Returns the first rule the command breaks as (name, reason), or None when it may run."""
    for name, pattern, reason in RULES:
        if pattern.search(command):
            return name, reason
    return None


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        return 0
    if payload.get("tool_name") != "Bash":
        return 0
    command = (payload.get("tool_input") or {}).get("command") or ""

    broken = refusal(command)
    if broken is None:
        return 0
    name, reason = broken
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": f"guard-bash [{name}]: {reason}",
        }
    }))
    return 0


# Every rule appears in BLOCKED at least once, and the commands an agent legitimately runs appear in ALLOWED,
# because a guard that refuses `grep "git commit"` gets switched off as surely as one that lets `git commit` through.
BLOCKED: list[tuple[str, str]] = [
    ("commit", "git commit -m 'Add the completion screen'"),
    ("commit", "git status && git commit -m x"),
    ("commit", "bash -c 'git commit -m x'"),
    ("commit", "git -C LocalPackages commit -m x"),
    ("commit", "git -c user.name=x commit -m x"),
    ("commit", "env GIT_AUTHOR_NAME=x git commit -m x"),
    ("commit", "git add -A && git commit --amend --no-edit"),
    ("commit", "echo $(git commit -m x)"),
    ("push", "git push"),
    ("push", "git push origin feature/completion"),
    ("push", "Scripts/verify.sh; git push --tags"),
    ("history", "git reset --hard HEAD~1"),
    ("history", "git clean -fdx"),
    ("history", "git rebase -i main"),
    ("history", "git checkout -- ."),
    ("history", "git restore ."),
    ("history", "git stash drop"),
    ("history", "git branch -D feature"),
    ("skip-hooks", "git merge feature --no-verify"),
    ("network", "curl https://example.com"),
    ("network", "Scripts/test.sh && wget https://example.com/x"),
    ("network", "xargs curl < urls.txt"),
    ("network", "ssh host uptime"),
    ("network-script", "python3 -c 'import urllib.request; urllib.request.urlopen(\"https://example.com\")'"),
    ("network-script", "node -e 'fetch(\"https://example.com\")'"),
    ("secrets", "cat .env"),
    ("secrets", "cat ./.env.production"),
    ("secrets", "cp ~/.ssh/id_ed25519 /tmp/key"),
    ("secrets", "ls $HOME/.aws"),
    ("secrets", "base64 Certificates/dist.p12"),
    ("secrets", "cat ~/.netrc"),
    ("github-write", "gh pr create --fill"),
    ("github-write", "gh issue comment 3 --body x"),
    ("github-write", "gh release create v1.0.0"),
    ("github-write", "gh api -X POST repos/o/r/issues"),
    ("sudo", "sudo xcode-select -s /Applications/Xcode.app"),
]

ALLOWED: list[str] = [
    "git status --short",
    "git log --oneline -5",
    "git diff --stat",
    "git add -A",
    "git show HEAD:CLAUDE.md",
    "git tag --list",
    "git commit-graph verify",
    "grep -rn 'git commit' .claude docs",
    "grep -n \"git push\" CLAUDE.md",
    "Scripts/verify.sh",
    "Scripts/uitest.sh",
    "UITEST_DEVICE='iPhone 17 Pro' Scripts/uitest.sh",
    "swift test --package-path LocalPackages/CourierOnboarding",
    "xcodebuild -project RouteReady.xcodeproj -scheme RouteReady build",
    "cat .env.example",
    "grep -rn dotenv docs",
    "python3 -I .claude/hooks/guard-bash.py --self-test",
    "python3 -c 'import json; print(json.load(open(\".claude/settings.json\"))[\"hooks\"].keys())'",
    "gh pr view 12",
    "gh issue list --state open",
    "gh api repos/o/r/pulls",
    "echo 'commit message preview'",
]


def self_test() -> int:
    failures = []
    for expected, command in BLOCKED:
        broken = refusal(command)
        actual = broken[0] if broken else None
        if actual != expected:
            failures.append(f"expected [{expected}] to refuse, got [{actual}]: {command}")
    for command in ALLOWED:
        broken = refusal(command)
        if broken:
            failures.append(f"expected to allow, [{broken[0]}] refused: {command}")

    covered = {name for name, _ in BLOCKED}
    for name, _, _ in RULES:
        if name not in covered:
            failures.append(f"rule [{name}] has no blocked example")

    if failures:
        print("guard-bash self-test failed:")
        for failure in failures:
            print(f"  {failure}")
        return 1
    print(f"guard-bash self-test passed: {len(BLOCKED)} refused, {len(ALLOWED)} allowed, {len(RULES)} rules covered.")
    return 0


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    sys.exit(main())
