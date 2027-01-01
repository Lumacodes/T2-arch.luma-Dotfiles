---
name: nexus
description: Persistent, file-isolated engineering context engine (SENTINEL, HIPPOCAMPUS, JANUS, CORTEX, PRISM, ECHO). Eliminates redundant repo reanalysis across sessions, enforces project/file isolation, validates files via SHA-256 and selective dependency invalidation, and minimizes token consumption.
---

# NEXUS — Persistent Engineering Context & Isolation

Use the deterministic NEXUS engine (`~/.config/nvim/lua/craftzdog/nexus/`) and strict context hygiene so every coding session resumes with maximum engineering continuity and minimum token burn.

## 1. Core Invariants
1. **Verify project identity first (SENTINEL)**:
   - Identify projects by canonical workspace root + Git remote (`~/.local/share/nvim/nexus/<name>-<sha256>/`), never by folder basename alone.
   - Never import or mix memory across separate repositories or identically named folders.
2. **Isolate the active working set (CORTEX + PRISM)**:
   - Scope strictly to the active file, direct 1-hop dependencies/interfaces, and required tests/configs.
   - Never bleed assumptions, symbols, or stale edits from unrelated earlier files into the active task.
   - Never modify unrelated files opportunistically.
3. **Never reread unchanged files unnecessarily (JANUS + REFLEX)**:
   - Check the NEXUS verified context block / `files/<sha>.json` note first.
   - If a file's SHA-256 hash matches and `status: VALID`, reuse its stored responsibility, exports, and dependency graph instead of re-reading the entire file.
   - Only re-inspect source lines when the file changed, is marked `NEEDS_VALIDATION`, or the task requires line-level detail.
4. **Selective invalidation only**:
   - When one file changes, refresh only that file's note.
   - Mark reverse dependents (`graph.json` `rdeps`) stale only if exported interfaces changed — never invalidate the whole repository.
5. **Source of truth priority**:
   - Current source code > current runtime/config > current Git state > verified NEXUS memory > assumptions.

## 2. Four-Tier Memory Structure (`~/.local/share/nvim/nexus/<project-id>/`)
- **Tier 1 (`index.md`, ≤ 40 lines)**: Project identity, languages, manifests, directory overview, build/test commands.
- **Tier 2 (`files/<sha>.json`)**: Relative path, SHA-256 hash, responsibility, exports, imports, 1-hop dependencies, validation status.
- **Tier 3 (`decisions.md`)**: Architectural decisions and rationale (when applicable).
- **Tier 4 (`continuity.md`, ≤ 30 lines)**: Active task, modified files, verified checks, next actionable step (never raw chat transcripts).

## 3. Neovim & Workflow Commands
- `:Nexus` (`Space+n+x`) — Open NEXUS Context Inspector (project ID, cache hits, working set, tracked files, token savings).
- `:Nexus sync` (`Space+n+s`) — Refresh Tier 1 index and validate/hash the active file at 0 LLM tokens.
- `:Nexus checkpoint` (`Space+n+c`) — Save a compact continuity checkpoint for the next session.
- `:Nexus test` — Run automated verification suite (Tests A–G).
- `:agy new` (`Space+a+n`) — Start a clean, file-isolated Antigravity session with zero bleed from previous files.

## 4. Token Economics & Tooling
- Prefer targeted line reads (`StartLine`/`EndLine`) over whole-file reads.
- Keep `rtk` and `headroom` active for CLI output and context compression.
- Never claim tests passed or memory saved without running verification.
