#!/usr/bin/env python3
"""Generate the recent Little World commit history inside CHANGELOG.md."""
from pathlib import Path
import os
import re
import subprocess

CHANGELOG = Path("CHANGELOG.md")
START = "<!-- LITTLEWORLD-AUTO-CHANGELOG:START -->"
END = "<!-- LITTLEWORLD-AUTO-CHANGELOG:END -->"

if not CHANGELOG.is_file():
    raise SystemExit("CHANGELOG.md is missing.")
original = CHANGELOG.read_text(encoding="utf-8")
if START not in original or END not in original:
    raise SystemExit("CHANGELOG.md is missing the auto-changelog markers.")

IGNORED_SUBJECTS = (
    "chore(changelog):",
    "Little World Auto Changelog:",
    "Trigger Little World",
    "Trigger Android build",
)
RELEVANT_PREFIXES = (
    "assets/",
    "builtsrc/",
    "data/",
    "docs/",
    "fastlane/",
    "release notes/",
    "scenes/",
    "scripts/",
    ".github/workflows/",
)
RELEVANT_FILES = {
    ".gitignore",
    ".ruby-version",
    "Gemfile",
    "README.md",
    "export_presets.cfg",
    "project.godot",
}


def run_git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def is_relevant(path):
    if path == "CHANGELOG.md":
        return False
    if path.startswith((".github/triggers/", ".github/scripts/")):
        return False
    if path == ".github/workflows/auto-changelog.yml":
        return False
    return path.startswith(RELEVANT_PREFIXES) or path in RELEVANT_FILES


raw_commits = run_git(
    "log",
    "-n", "250",
    "--no-merges",
    "--date=format-local:%Y-%m-%d",
    "--pretty=format:%H%x1f%h%x1f%ad%x1f%s",
)

entries = []
for line in raw_commits.splitlines():
    if not line.strip():
        continue

    full_sha, short_sha, day, subject = line.split("\x1f", 3)
    if subject.startswith(IGNORED_SUBJECTS):
        continue

    raw_changes = subprocess.check_output(
        [
            "git", "diff-tree", "--root", "--no-commit-id",
            "--name-status", "-r", "-M", full_sha,
        ],
        text=True,
    )

    changes = []
    for change in raw_changes.splitlines():
        columns = change.split("\t")
        if len(columns) < 2:
            continue

        status = columns[0]
        source = columns[1]
        destination = columns[2] if len(columns) > 2 else ""
        visible_paths = [source, destination] if status.startswith(("R", "C")) else [source]

        if not any(is_relevant(path) for path in visible_paths if path):
            continue

        if status.startswith("A"):
            label, filename = "➕ Added", source
        elif status.startswith("D"):
            label, filename = "➖ Deleted", source
        elif status.startswith("R"):
            label, filename = "🔀 Renamed / moved", f"{source} → {destination}"
        elif status.startswith("C"):
            label, filename = "📑 Copied", f"{source} → {destination}"
        elif status.startswith("M"):
            label, filename = "✏️ Updated", source
        else:
            label, filename = "🔧 Changed", source
        changes.append((label, filename))

    if changes:
        author = run_git("show", "-s", "--format=%an", full_sha)
        entries.append(
            {
                "sha": full_sha,
                "short": short_sha,
                "day": day,
                "subject": subject,
                "author": author,
                "changes": changes[:12],
            }
        )
    if len(entries) >= 15:
        break

lines = [START]
if entries:
    grouped = {}
    for entry in entries:
        grouped.setdefault(entry["day"], []).append(entry)

    repository = os.environ["GITHUB_REPOSITORY"]
    for day in sorted(grouped, reverse=True):
        lines.extend([f"## {day}", "", "### ✦ Recent changes", ""])
        for entry in grouped[day]:
            commit_url = f"https://github.com/{repository}/commit/{entry['sha']}"
            lines.append(
                f"- **{entry['subject']}** ([{entry['short']}]({commit_url})) "
                f"— By **{entry['author']}**"
            )
            for label, filename in entry["changes"]:
                lines.append(f"  - {label}: {filename}")
            lines.append("")
else:
    lines.extend(["", "_No relevant project changes were found yet._", ""])

lines.extend([END, ""])
block = "\n".join(lines)
pattern = re.compile(re.escape(START) + r".*?" + re.escape(END), re.S)
updated, count = pattern.subn(lambda _: block.rstrip("\n"), original, count=1)
if count != 1:
    raise SystemExit("Could not replace the generated changelog block safely.")

if updated != original:
    CHANGELOG.write_text(updated.rstrip() + "\n", encoding="utf-8")
    print(f"Generated {len(entries)} recent Little World commits.")
else:
    print("CHANGELOG.md is already current.")
