#!/usr/bin/env bash
#
# build-zip.sh: builds the uploadable packages for every plugin in this repo
#
# Why this exists:
#   The repo is the source of truth, but claude.ai and the desktop app install
#   from uploaded archives. This script turns the source folders into the files
#   people actually upload, so nobody ever has to zip anything by hand.
#
#   For each plugin in plugins/<plugin>/ it builds:
#
#   dist/<plugin>.plugin
#       The whole plugin. Upload it in Customize > Plugins > Add > Upload plugin,
#       or an Owner uploads it in Organization settings > Plugins & skills.
#       The archive must hold exactly one .claude-plugin/plugin.json, so it's
#       built from *inside* the plugin folder.
#
#   dist/<skill>.zip (one per skill in the plugin)
#       Just that skill, for anyone who'd rather add it under Customize > Skills
#       than install the plugin. The uploader expects the skill's own folder at
#       the top of the archive: <skill>/SKILL.md
#
#   A plugin whose skills aren't written yet (no SKILL.md anywhere) is skipped
#   with a note, so a plugin in progress never blocks building the others.
#
#   Run this after every edit to a plugin, then commit the source changes and
#   the rebuilt dist/ files together so the downloads always match the source.
#
# Usage (from anywhere):
#   ./scripts/build-zip.sh              builds every plugin
#   ./scripts/build-zip.sh <plugin>     builds just that one

# Stop on the first error, on use of an unset variable, and on a failure
# anywhere in a pipeline, so a half-built package never gets left behind.
set -euo pipefail

# Resolve paths from this script's own location, so it works no matter which
# directory it's called from.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$REPO_ROOT/dist"
mkdir -p "$OUT_DIR"

# Files that should never ship inside a package (macOS and editor junk).
EXCLUDES=("*.DS_Store" "*~" "*.swp")

build_plugin() {
  local plugin_dir="$1"
  local plugin_name
  plugin_name="$(basename "$plugin_dir")"
  local skills_dir="$plugin_dir/skills"
  local out_plugin="$OUT_DIR/$plugin_name.plugin"

  # A plugin can't be installed without its manifest, so treat a missing one
  # as a real error rather than something to skip.
  if [[ ! -f "$plugin_dir/.claude-plugin/plugin.json" ]]; then
    echo "error: missing $plugin_dir/.claude-plugin/plugin.json" >&2
    exit 1
  fi

  # Collect the skill folders that actually have a SKILL.md. Using nullglob so
  # an empty skills folder gives an empty list instead of a literal '*'.
  local skills=()
  shopt -s nullglob
  for skill_md in "$skills_dir"/*/SKILL.md; do
    skills+=("$(basename "$(dirname "$skill_md")")")
  done
  shopt -u nullglob

  if [[ ${#skills[@]} -eq 0 ]]; then
    echo "Skipping $plugin_name: no skills written yet"
    return
  fi

  # The skill loader reads the name and description from the YAML frontmatter
  # at the top of SKILL.md. A file that doesn't start with '---' won't be
  # recognized as a skill, so check every one before packaging.
  local skill
  for skill in "${skills[@]}"; do
    if [[ "$(head -n 1 "$skills_dir/$skill/SKILL.md")" != "---" ]]; then
      echo "error: $plugin_name/skills/$skill/SKILL.md must start with a '---' frontmatter block" >&2
      exit 1
    fi
  done

  # If the Claude Code CLI is installed, run its validator too. It checks the
  # manifest fields and skill layout the same way an install would. It's
  # optional, so the script still works on machines without Claude Code.
  if command -v claude >/dev/null 2>&1; then
    claude plugin validate "$plugin_dir" >/dev/null
    echo "$plugin_name passed 'claude plugin validate'"
  fi

  # Remove previous builds first. 'zip' adds to an existing archive instead
  # of replacing it, which would leave deleted files lingering in the package.
  rm -f "$out_plugin"

  # zip flags: -r include folders' contents, -X leave out extra file
  # attributes so builds don't differ between machines, -x skip junk files.

  # Plugin archive: zip the plugin folder's *contents*, so .claude-plugin/
  # sits at the top level of the archive.
  (cd "$plugin_dir" && zip -r -X "$out_plugin" . -x "${EXCLUDES[@]}" >/dev/null)
  echo "Built $out_plugin"
  unzip -l "$out_plugin"

  # Skill-only archives: zip from the skills folder, so each archive's top
  # level is the skill's own folder.
  for skill in "${skills[@]}"; do
    local out_skill="$OUT_DIR/$skill.zip"
    rm -f "$out_skill"
    (cd "$skills_dir" && zip -r -X "$out_skill" "$skill" -x "${EXCLUDES[@]}" >/dev/null)
    echo "Built $out_skill"
    unzip -l "$out_skill"
  done
}

if [[ $# -gt 0 ]]; then
  # Build just the named plugin.
  if [[ ! -d "$REPO_ROOT/plugins/$1" ]]; then
    echo "error: no plugin named '$1' in plugins/" >&2
    exit 1
  fi
  build_plugin "$REPO_ROOT/plugins/$1"
else
  # Build every plugin folder.
  for dir in "$REPO_ROOT"/plugins/*/; do
    build_plugin "${dir%/}"
  done
fi
