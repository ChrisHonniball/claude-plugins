# Claude plugins by Chris Honniball

This repo holds all of Chris's Claude plugins in one place. It is also a plugin marketplace called "chrishonniball", so it can be added to Claude Code with one command or synced to a Team or Enterprise organization from GitHub. Every plugin in it updates from here.

## The plugins

- **testing-checklist** (v1.0.0): say "let's test this" to get an interactive, nested pass/fail checklist for any change or PR, and "let's keep testing" to carry progress into the next round. See [plugins/testing-checklist](plugins/testing-checklist).
- **chat-questions** (v1.0.1, shelved, not listed in the marketplace): asks questions in an interactive widget. Shelved because an inline widget resets to unanswered whenever the chat redraws. The code stays in [plugins/chat-questions](plugins/chat-questions) in case that changes.

## What's in this repo

```
.claude-plugin/
  marketplace.json          Lists every plugin in this repo (the marketplace "chrishonniball")
plugins/
  <plugin-name>/
    .claude-plugin/plugin.json   Plugin manifest: name, version, description
    skills/<skill>/SKILL.md      The plugin's skills
    README.md
dist/
  <plugin-name>.plugin      Each whole plugin, ready to upload to claude.ai
  <skill>.zip               Each skill on its own, for Customize > Skills
scripts/
  build-zip.sh              Rebuilds everything in dist/
```

## Install

### For a whole Team or Enterprise organization

An Owner adds it from **Organization settings > Plugins & skills**. Cowork and Skills both need to be turned on for the organization. There are two ways:

- **Sync this GitHub repository as the organization's marketplace (recommended).** Members get updates whenever changes are pushed here, with no re-uploading.
- **Upload a file from `dist/`**, such as `dist/testing-checklist.plugin`. This is quicker to set up, but every update has to be uploaded again by hand.

From there, the Owner chooses who can see each plugin and can install it for everyone.

### For yourself, on claude.ai or the desktop app

1. Download the plugin's `.plugin` file from `dist/`.
2. Go to **Customize > Plugins**, select **Add > Upload plugin**, and upload the file.
3. Turn it on.

Plugins added here are saved to your account, so they also work in Cowork and Claude Code.

### In Claude Code

```
/plugin marketplace add ChrisHonniball/claude-plugins
/plugin install testing-checklist@chrishonniball
```

Plugins installed this way stay on that machine and aren't added to your claude.ai account. The repo is private, so the machine's git needs access to it.

### Just a skill

If you'd rather not install a plugin, upload the skill's `.zip` from `dist/` under **Customize > Skills** instead.

## Making changes

1. Edit the plugin under `plugins/<plugin-name>/`.
2. Bump `version` in that plugin's `.claude-plugin/plugin.json`: patch (v1.0.1) for fixes, minor (v1.1.0) for new features. Installs use the version to tell that an update is available.
3. Rebuild the packages:
   ```bash
   ./scripts/build-zip.sh                 # every plugin
   ./scripts/build-zip.sh testing-checklist   # just one
   ```
   A plugin with no skills written yet is skipped. If Claude Code is installed, the script also runs `claude plugin validate` first.
4. Commit the source and the rebuilt `dist/` files together, and push. A GitHub-synced organization marketplace picks the change up from the repo.

### Adding a plugin

1. Create `plugins/<plugin-name>/` with `.claude-plugin/plugin.json`, a `skills/` folder and a README.
2. Add it to `.claude-plugin/marketplace.json` and to the list above.
3. Add it to the skills list in `ChrisHonniball/claude-setup` (`skills/README.md`) with "Sharing: marketplace".

### Rules for editing widget templates

The testing-checklist (and soon chat-questions) draws its widget from an HTML and JavaScript template inside its `SKILL.md`. When you change one:

- **No comments inside the template.** The chat's inline widget renderer rejects code comments. Put explanations in the surrounding Markdown instead.
- **Set button colors from JavaScript with `!important`.** The chat's own button styles override class-based colors. The testing-checklist's `paint()` function shows how.
- **Keep the results format stable.** The text a widget sends back to the chat is what Claude reads in the next round. Changing it means updating the skill's instructions to match.

## History

- 2026-12-01: this repo became the single marketplace. testing-checklist moved in from `ChrisHonniball/claude-plugin-testing-checklist` (its history stays there, archived), and chat-questions moved in from `ChrisHonniball/claude-plugin-chat-questions`.

## Changelog

### chat-questions v1.0.1

In threaded projects, a thread asks its questions in its own widget and the coordinator forwards only a short note with the letters and a link to the thread.

### chat-questions v1.0.0

First release, and Chris's standard way of being asked questions: lettered questions with numbered options and a "Recommended" tag; Other, Talk it through and Add a note; single-pick questions fold into one line once answered; pick-any questions; open questions carry over with the same letters and a "Still open" tag; counters at the bottom by the send button; answers sent back in a fixed format; no intro line in the chat, the widget is the only place the questions appear; plain text fallback where there is no widget.

### testing-checklist v1.0.0

First release as a plugin: the nested pass/fail checklist with notes per check and results sent back to the chat; "let's keep testing" with "Needs retest" and "New" tags; Skip and Later states, "How:" hints and colored selected buttons; note boxes that grow as you type; steps that fold themselves once every check is passed or skipped.
