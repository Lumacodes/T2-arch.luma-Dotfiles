<div align="center">

<br />

# luma.nvim

**A calm, fast Neovim `0.12` workspace with a live AI sidebar, local `SHA-256` memory, and built-in code runners.**

[Screenshots](#screenshots) · [Why](#why) · [Install](#install) · [Keys](#keys) · [Memory](https://github.com/Lumacodes/nexus-skill)

<br />

<img src="./assets/dashboard.png" alt="luma.nvim workspace showing file tree, code buffer, and live AI sidebar" width="100%" />

<sub><code>Spaces: Explorer · Buffer · Live AI Sidebar (80/20 split with visible reasoning)</code></sub>

</div>

<br />

## Why

Most editor setups make you choose between a fast terminal editor and an AI-native IDE that eats RAM, forgets your repo overnight, and forces you to Alt-Tab to run code.

**luma.nvim** keeps everything inside one Solarized Osaka Neovim `0.12` window (`vim.pack`, zero Lazy overhead):

- **Watch edits happen live** — The right-hand AI panel (`:agy`, `--` to hide) types changes into your open buffer at `14ms` per step while streaming its `### Reasoning` block live (`gr` to fold/unfold).
- **Safe by default** — File reads and edits run without nagging, while any file deletion (`rm`, `rmdir`, `git rm`, delete calls) pauses for a `Deny / Allow` confirmation.
- **Remembers your repo without re-scanning** — Backed by [nexus-skill](https://github.com/Lumacodes/nexus-skill), every project is hashed locally (`SHA-256` + 1-hop dependency graph under `~/.local/share/nvim/nexus/`). Unchanged files hit cache; edited git files send only the changed `git diff` hunk.
- **Zero Alt-Tabbing** — `Space+r+r` runs the active file (`.py` with `.venv` detection, `.js`, `.ts`, `.rs`, `.go`, `.sh`), `Space+r+n` picks `package.json` `npm` scripts, and `Ctrl+\` toggles a bottom shell.

---

## Screenshots

<div align="center">

<img src="./assets/workspace.png" alt="luma.nvim two-pane startup dashboard" width="100%" />

<sub>Two-pane startup screen (<code>dashboard.lua</code>) with recent files, git status, and keycaps</sub>

</div>

---

## Install

```sh
# 1. Back up your current config
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null || true

# 2. Clone luma.nvim
git clone https://github.com/Lumacodes/luma.nvim.git ~/.config/nvim

# 3. Bootstrap plugins (vim.pack), skills, and optional tools
chmod +x ~/.config/nvim/scripts/bootstrap.sh
~/.config/nvim/scripts/bootstrap.sh

# 4. Launch Neovim
nvim
```

> On first launch, `vim.pack` restores all 26 locked plugins from [nvim-pack-lock.json](./nvim-pack-lock.json) and Mason installs LSP servers & formatters (`vtsls`, `lua_ls`, `rust_analyzer`, `stylua`, `prettierd`, `oxlint`). Run `:checkhealth` to verify.

<details>
<summary><strong>Requirements &amp; optional CLI stack (macOS / Linux)</strong></summary>

### Core

| Tool | Purpose |
| --- | --- |
| **Neovim `>= 0.12`** | Built-in `vim.pack`, native LSP, extmark animations |
| **Git + C compiler (`clang`/`gcc`) + `make`** | Plugin sync and `nvim-treesitter` parsers |
| **`tree-sitter-cli` · `ripgrep` · `fd`** | Grammars, live grep (`;r`), file finder (`;f`) |
| **`node` / `npm` · `python3`** | LSP servers and in-editor code runner |
| **Nerd Font** | Icons (`PlemolJP Console NF` or `BlexMono Nerd Font`) |

### Optional AI, Git & Token Tools

| Tool | Purpose |
| --- | --- |
| **`lazygit`** | Git TUI (`;g`) |
| **`agy`** | ACP CLI backend for `:agy` |
| **`ollama` / Copilot** | Free local & cloud models (`Space+a+o`, `Space+a+p`, `Ctrl+k`) |
| **`rtk` & `headroom-ai`** | CLI output compression & MCP context pruning |

```sh
# macOS (MacPorts)
sudo port install neovim git ripgrep fd tree-sitter-cli lazygit jq

# macOS (Homebrew)
brew install neovim git ripgrep fd tree-sitter-cli lazygit jq
brew install --cask font-plemol-jp-nf font-blex-mono-nerd-font
```

</details>

---

## Keys

`<leader>` is `Space`.

| Context | Key / Command | Action |
| --- | --- | --- |
| **Explorer** | `Space+e` / `Space+E` | Toggle left file tree (`Snacks.explorer`) |
| **Explorer** | `sf` | Floating `oil.nvim` file manager |
| **Search** | `;f` / `;r` / `\\` | Find files / live grep / open buffers |
| **Git & Lint** | `;g` / `;e` | Lazygit / workspace diagnostics |
| **Run** | `Space+r+r` / `Space+r+n` | Run active file / pick `package.json` script |
| **Shell** | `Ctrl+\` / `Space+t+t` | Toggle bottom terminal split |
| **AI Sidebar** | `:agy` / `--` | Open sidebar / minimize & restore from Normal mode |
| **AI Sidebar** | `gr` / `Space+a+r` | Toggle `### Reasoning` visibility |
| **AI Sidebar** | `:agy new` / `:agy +` / `:agy -` / `:agy q` | Fresh file-isolated chat / resize / close |
| **Inline AI** | `Ctrl+k` / `ga` / `Space+a+k` | Inline edit / send selection / prompt library |
| **NEXUS Memory** | `Space+n+x` / `Space+n+s` / `Space+n+c` | Inspector / sync file hash / save checkpoint |

---

<div align="center">

<sub>Adapted from <a href="https://github.com/craftzdog/dotfiles">craftzdog/dotfiles</a> · Built by <a href="https://github.com/Lumacodes">.subha</a> · <a href="./LICENSE">MIT</a></sub>

</div>
