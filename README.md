# Vibe Skill for OpenCode

Delegate simple coding tasks from OpenCode to [Mistral Vibe CLI](https://github.com/mistralai/mistral-vibe) (powered by Devstral 2.1) for cost-efficient execution.

## Purpose

Enable OpenCode to invoke the Vibe CLI (`vibe --prompt`) for automated code generation, refactoring, test scaffolding, and other mechanical coding workflows — saving higher-cost model usage for tasks that actually need it.

## Prerequisites

- `vibe` CLI installed and available on `PATH`
- Mistral API key configured in `~/.vibe/.env` or as `MISTRAL_API_KEY` env var
- Confirm the installation by running `vibe --version`; resolve any errors before using the skill

### Install Vibe CLI

```bash
curl -LsSf https://mistral.ai/vibe/install.sh | bash
```

## Installation

OpenCode discovers skills from `~/.config/opencode/skills/<name>/SKILL.md` and project-local `.opencode/skills/<name>/SKILL.md`.

### Option 1: Clone and install locally (recommended)

```bash
git clone --depth 1 https://github.com/Nosenzor/vibe-plugin.git && \
cd vibe-plugin && \
./install.sh
```

### Option 2: One-line global install for OpenCode

```bash
curl -fsSL https://raw.githubusercontent.com/Nosenzor/vibe-plugin/main/install.sh | bash
```

This is convenient, but it runs a remote script from the current `main` branch. Use the clone
flow above if you want to inspect the installer before executing it.

This installs the skill to:

```text
~/.config/opencode/skills/vibe/SKILL.md
```

### Option 3: Project-local installation

Copy the skill directly into a repo so OpenCode loads it only for that project:

```bash
mkdir -p .opencode/skills/vibe && \
curl -fsSL https://raw.githubusercontent.com/Nosenzor/vibe-plugin/main/.opencode/skills/vibe/SKILL.md \
  -o .opencode/skills/vibe/SKILL.md
```

### Option 4: Symlink for development

If you want this repository to stay as the source of truth while you iterate:

```bash
./install.sh --symlink
```

## Verify the Install

After installing, confirm the skill file exists:

```bash
ls ~/.config/opencode/skills/vibe/SKILL.md
```

Then start a new OpenCode session and ask it to use the skill explicitly:

```text
Use vibe to add docstrings to the helper functions in src/
```

If OpenCode does not pick it up, verify the file path and that the directory name matches the
skill name exactly: `vibe`.

## Update or Uninstall

- Update the global install: rerun the install command
- Remove the global install:

```bash
rm -rf ~/.config/opencode/skills/vibe
```

- Remove a project-local install:

```bash
rm -rf .opencode/skills/vibe
```

## Repository Layout

The canonical OpenCode skill lives at:

```text
.opencode/skills/vibe/SKILL.md
```

Legacy Claude plugin metadata is still present in `plugins/` and `.claude-plugin/` for compatibility, but OpenCode is now the primary target.

## Usage

### Automatic delegation

OpenCode can load the `vibe` skill on demand and delegate simple tasks to Vibe when appropriate.
Tasks like boilerplate generation, simple refactors, test scaffolding, and documentation
updates can be routed to Devstral 2.1 via the Vibe CLI.

### Explicit delegation

You can explicitly ask OpenCode to use Vibe:

```
Use vibe to add JSDoc comments to all files in src/utils/
```

### Thinking tokens

By default, Vibe's thinking tokens (stderr) are suppressed with `2>/dev/null` to avoid
bloating the context window. If you want to see them for debugging, ask OpenCode
to show Vibe's thinking output.

## Cost

Devstral 2.1 API pricing: $0.40/M input tokens, $2.00/M output tokens.
Typical simple tasks cost $0.01-0.10 — significantly cheaper than using Claude for
mechanical work.

## How It Works

1. You give OpenCode a task
2. OpenCode evaluates if the task is simple enough to delegate
3. OpenCode constructs a specific prompt and runs `vibe --prompt "..." --max-turns N --max-price $X`
4. Vibe executes the task using Devstral 2.1
5. OpenCode reads the output, verifies the changes, and summarizes results
6. If Vibe fails, OpenCode falls back to handling it directly

## Compatibility Notes

- OpenCode-native install path: `~/.config/opencode/skills/vibe/SKILL.md`
- Project-local OpenCode path: `.opencode/skills/vibe/SKILL.md`
- OpenCode also understands Claude-compatible skill locations, but this repository now ships an OpenCode-native layout first
- The skill name is `vibe`, so the containing directory must also be named `vibe`

## License

MIT License
