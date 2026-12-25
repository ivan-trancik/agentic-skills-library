#!/usr/bin/env bash
# Installs the skills in skills/ for the current user, so Claude Code and
# Codex find them in every project, and adds the instruction block in
# instructions/ to both agents' per-user instruction files.
#
#   ./install.sh              install or update everything
#   ./install.sh --check      report whether the installed copies match this repository
#   ./install.sh --zip        refresh the rubric in both generated files and build
#                             claude-ai/project-review.zip for the manual upload
#   ./install.sh --uninstall  remove exactly what this script installed
#
# The audit rubric lives once, in skills/review-instructions/rubric.md. --zip
# splices it between the rubric markers in review-instructions' reviewer
# prompt and project-review's SKILL.md, stamps the latter with the rubric's
# content hash, and zips the one artifact this script cannot install: the
# project-review skill, which the user uploads to claude.ai by hand. --check
# reports when either generated file no longer matches the rubric, and notes
# when the zip is missing or older than what it should hold.
#
# Ownership: every installed copy carries a marker naming the commit it came
# from. Install refuses to replace a same-name skill that has no marker, and
# uninstall removes only marked copies and the marked block. Edit the source
# here and reinstall; edits made to the installed copies are overwritten.
#
# A skill that is renamed or dropped goes into retired_skills, so that install
# and uninstall remove its marked copy and --check reports one left behind.
# Retired skills are named rather than inferred from what this checkout lacks,
# because the marker doesn't say which checkout installed a copy: an install
# from an older worktree would otherwise delete a newer branch's skill.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
commit="$(git -C "$here" describe --always --dirty 2>/dev/null || echo unknown)"
marker_prefix="<!-- agentic-skills-library: managed copy"
marker="$marker_prefix of $commit, edit the source and reinstall -->"
block_start="<!-- agentic-skills-library:start -->"
block_end="<!-- agentic-skills-library:end -->"

agents_dir="$HOME/.agents/skills"       # read by Codex
claude_dir="$HOME/.claude/skills"       # read by Claude Code
codex_dir="$HOME/.codex/skills"         # also read by Codex, so a same-name skill there shadows ours
instruction_files=("$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md")
# ship became land when Claude Code 2.1.331 reserved /ship for a built-in command.
retired_skills="ship"  # space-separated, so an empty list is safe under set -u on bash 3.2

rubric="$here/skills/review-instructions/rubric.md"
rubric_targets=("$here/skills/review-instructions/reviewer-prompt.md" "$here/claude-ai/project-review/SKILL.md")
rubric_start="<!-- rubric:start -->"
rubric_end="<!-- rubric:end -->"

rubric_hash() { shasum "$rubric" | cut -c1-12; }

# Prints a file with the block between the rubric markers replaced by
# rubric.md, and the project-review stamp set to the rubric's hash.
splice_rubric() {
  awk -v s="$rubric_start" -v e="$rubric_end" -v f="$rubric" -v hash="$(rubric_hash)" '
    $0 == s { print; while ((getline line < f) > 0) print line; close(f); skip = 1; next }
    $0 == e { skip = 0 }
    /<!-- project-review: rubric / { sub(/rubric [0-9a-f]+/, "rubric " hash) }
    !skip { print }' "$1"
}

managed() { [ -f "$1/SKILL.md" ] && grep -qF "$marker_prefix" "$1/SKILL.md"; }

warn_shadow() {
  if [ -e "$codex_dir/$1" ]; then
    echo "warning: $codex_dir/$1 also exists, and Codex may load it instead of this one" >&2
  fi
}

install_skill() {
  local src="$1" name target link
  name="$(basename "$src")"; target="$agents_dir/$name"; link="$claude_dir/$name"
  if [ -e "$target" ] && ! managed "$target"; then
    echo "refusing to replace $target: it is not a copy made by this script" >&2
    return 1
  fi
  if [ -e "$link" ] && [ "$(readlink "$link" || true)" != "$target" ]; then
    echo "refusing to replace $link: it does not point at $target" >&2
    return 1
  fi
  rm -rf "$target"
  mkdir -p "$agents_dir" "$claude_dir"
  # -L copies what a symlink points at, so a script shared between skills
  # becomes a file of its own in each installed copy.
  cp -RL "$src" "$target"
  # The marker goes right after the front matter, so the skill's metadata stays first.
  awk -v m="$marker" 'BEGIN { n = 0 } { print } /^---$/ { n++; if (n == 2) print m }' "$src/SKILL.md" > "$target/SKILL.md"
  find "$target" -name '*.sh' -exec chmod +x {} +
  ln -sfn "$target" "$link"
  echo "installed $name"
  warn_shadow "$name"
}

uninstall_skill() {
  local src="$1" name target link
  name="$(basename "$src")"; target="$agents_dir/$name"; link="$claude_dir/$name"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then rm "$link"; fi
  if [ -e "$target" ]; then
    if managed "$target"; then rm -rf "$target"; echo "removed $name"
    else echo "left $target alone: it is not a copy made by this script" >&2; fi
  fi
}

# Removes the marked copy of a retired skill, and its link if it points there.
# Anything else under that name is left alone, without a word: it isn't ours.
remove_retired() {
  local name="$1" target="$agents_dir/$1" link="$claude_dir/$1"
  managed "$target" || return 0
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then rm "$link"; fi
  rm -rf "$target"
  echo "removed $name, which this repository no longer has"
}

# Prints current, changed, missing or "not ours" for an installed skill. The
# copy matches when it has the same files, with the same contents apart from
# the marker, and every file that is executable here is executable there.
skill_state() {
  local src="$1" name target file
  name="$(basename "$src")"; target="$agents_dir/$name"
  if [ ! -e "$target" ]; then echo missing; return; fi
  if ! managed "$target"; then echo "not ours"; return; fi
  if [ "$(readlink "$claude_dir/$name" || true)" != "$target" ] \
    || [ "$(cd "$src" && find -L . -type f | LC_ALL=C sort)" != "$(cd "$target" && find . -type f | LC_ALL=C sort)" ]; then
    echo changed; return
  fi
  while IFS= read -r file; do
    if [ -x "$src/$file" ] && [ ! -x "$target/$file" ]; then echo changed; return; fi
    if [ "$file" = ./SKILL.md ]; then
      grep -vF "$marker_prefix" "$target/SKILL.md" | cmp -s - "$src/SKILL.md" || { echo changed; return; }
    else
      cmp -s "$src/$file" "$target/$file" || { echo changed; return; }
    fi
  done < <(cd "$src" && find -L . -type f)
  echo current
}

# Writes the instruction block into a file, replacing an earlier block if present.
install_block() {
  local file="$1" tmp
  mkdir -p "$(dirname "$file")"
  touch "$file"
  tmp="$(mktemp)"
  awk -v s="$block_start" -v e="$block_end" '$0 == s { skip = 1 } !skip { print } $0 == e { skip = 0 }' "$file" > "$tmp"
  { cat "$tmp"; [ -s "$tmp" ] && echo; echo "$block_start"; cat "$here"/instructions/*.md; echo "$block_end"; } > "$file"
  rm -f "$tmp"
  echo "wrote instruction block to $file"
}

uninstall_block() {
  local file="$1" tmp
  [ -f "$file" ] || return 0
  grep -qF "$block_start" "$file" || return 0
  tmp="$(mktemp)"
  awk -v s="$block_start" -v e="$block_end" '$0 == s { skip = 1 } !skip { print } $0 == e { skip = 0 }' "$file" > "$tmp"
  mv "$tmp" "$file"
  echo "removed instruction block from $file"
}

block_state() {
  local file="$1"
  if [ ! -f "$file" ] || ! grep -qF "$block_start" "$file"; then echo missing; return; fi
  if awk -v s="$block_start" -v e="$block_end" '$0 == e { inside = 0 } inside { print } $0 == s { inside = 1 }' "$file" \
    | cmp -s - <(cat "$here"/instructions/*.md); then
    echo current
  else
    echo changed
  fi
}

# Says when a CLI differs from the version tests/live.sh last passed on.
version_notes() {
  local file="$here/research/verified-versions" cli verified installed
  [ -f "$file" ] || return 0
  while read -r cli verified; do
    # Unset, the Superset wrappers don't report these calls as the workspace's agent.
    case "$cli" in
      claude) installed="$(env -u SUPERSET_TERMINAL_ID -u SUPERSET_TAB_ID -u SUPERSET_PANE_ID claude --version 2>/dev/null | awk '{ print $1 }' || true)" ;;
      codex) installed="$(env -u SUPERSET_TERMINAL_ID -u SUPERSET_TAB_ID -u SUPERSET_PANE_ID codex --version 2>/dev/null | awk '{ print $NF }' || true)" ;;
      *) continue ;;
    esac
    if [ -n "$installed" ] && [ "$installed" != "$verified" ]; then
      echo "note: $cli is $installed, but the skills were last verified on $verified; run tests/live.sh"
    fi
  done < "$file"
}

case "${1:-install}" in
  install)
    status=0
    for name in $retired_skills; do remove_retired "$name"; done
    for src in "$here"/skills/*/; do install_skill "${src%/}" || status=1; done
    for file in "${instruction_files[@]}"; do install_block "$file"; done
    exit "$status"
    ;;
  --check|check)
    status=0
    for src in "$here"/skills/*/; do
      state="$(skill_state "${src%/}")"
      echo "$(basename "$src"): $state"
      if [ "$state" != current ]; then status=1; fi
      warn_shadow "$(basename "$src")"
    done
    for name in $retired_skills; do
      if managed "$agents_dir/$name"; then
        echo "$name: stale, a retired skill that ./install.sh removes"
        status=1
      fi
    done
    state=current
    for file in "${rubric_targets[@]}"; do
      splice_rubric "$file" | cmp -s - "$file" || state="changed, run ./install.sh --zip"
    done
    echo "rubric in review-instructions and project-review: $state"
    if [ "$state" != current ]; then status=1; fi
    zipfile="$here/claude-ai/project-review.zip"
    if [ ! -f "$zipfile" ]; then
      echo "note: claude-ai/project-review.zip is not built; run ./install.sh --zip and upload it to claude.ai"
    elif [ "$here/claude-ai/project-review/SKILL.md" -nt "$zipfile" ]; then
      echo "note: claude-ai/project-review.zip is older than project-review's SKILL.md; run ./install.sh --zip and upload the new zip"
    fi
    for file in "${instruction_files[@]}"; do
      state="$(block_state "$file")"
      echo "instruction block in $file: $state"
      if [ "$state" != current ]; then status=1; fi
    done
    version_notes
    exit "$status"
    ;;
  --zip|zip)
    for file in "${rubric_targets[@]}"; do
      tmp="$(mktemp)"
      splice_rubric "$file" > "$tmp"
      if cmp -s "$tmp" "$file"; then rm -f "$tmp"; else
        mv "$tmp" "$file"
        echo "refreshed ${file#"$here"/} from the rubric"
      fi
    done
    stage="$(mktemp -d)"
    mkdir "$stage/project-review"
    cp "$here/claude-ai/project-review/SKILL.md" "$stage/project-review/SKILL.md"
    # One fixed timestamp and no extra fields, so the same input zips to the same bytes.
    touch -t 202601010000 "$stage/project-review" "$stage/project-review/SKILL.md"
    rm -f "$here/claude-ai/project-review.zip"
    (cd "$stage" && TZ=UTC zip -X -q "$here/claude-ai/project-review.zip" project-review project-review/SKILL.md)
    rm -rf "$stage"
    echo "built claude-ai/project-review.zip, stamped with rubric $(rubric_hash)"
    echo "upload it by hand at claude.ai/customize/plugins, then walk claude-ai/project-review/CHECKLIST.md"
    ;;
  --uninstall|uninstall)
    for src in "$here"/skills/*/; do uninstall_skill "${src%/}"; done
    for name in $retired_skills; do remove_retired "$name"; done
    for file in "${instruction_files[@]}"; do uninstall_block "$file"; done
    ;;
  *)
    echo "usage: $0 [--check|--zip|--uninstall]" >&2
    exit 2
    ;;
esac
