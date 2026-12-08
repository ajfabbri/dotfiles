# Config Files for Life in the Command Prompt

## Installation

When I start working on a new machine, I simply:
```
cd ~
git clone https://github.com/ajfabbri/dotfiles.git
dotfiles/install.sh
```

## Python editing in Neovim

Requires Neovim 0.11+ and [uv](https://docs.astral.sh/uv/getting-started/installation/).
The Neovim config enables the servers, but does not install their executables.
Install the editor tools once, then restart Neovim:

```sh
~/dotfiles/install.sh --python-tools
```

This tools-only mode does not back up or relink dotfiles. It runs:

```sh
uv tool install ruff
uv tool install ty
```

uv is the installer for Python tools in this setup; Mason remains available for
other languages. `require('mason').setup()` alone does not install servers.
Avoid installing duplicate copies of Ruff/ty through both uv and Mason, since
Mason prepends its bin directory to Neovim's `PATH`.

Make sure uv's tool bin directory (normally `~/.local/bin`) is on Neovim's
`PATH`. The included zsh/bash configs already add it. You can update the tools
later with `uv tool upgrade ruff` and `uv tool upgrade ty`.

### Verify the setup

In a Python buffer, check:

```vim
:set filetype?
:echo exepath('ruff')
:echo exepath('ty')
:LspInfo
```

The filetype should be `python`, both executable paths should be nonempty,
and the attached clients should include `ruff` and `ty`. An empty executable path
means the tool is not installed or Neovim's inherited `PATH` is missing its bin
directory; `uv tool dir --bin` shows that directory. Restart Neovim from a shell
with the correct `PATH` after installation. If the paths are correct but no
clients attach, check `:messages` and `:LspLog` for startup errors.

Neovim warns when opening the first Python buffer if either tool is missing.
To confirm diagnostics work, try an unused `import os` (Ruff) and
`value: int = "not an int"` (ty). Formatting is manual with `<leader>fb`.

### Tools and project environments

- **Ruff**: live lint diagnostics, formatting, fixes, and import sorting.
- **ty**: type checking, completion, hover, and code navigation.
- **uv**: Python/dependency/environment management; no Neovim plugin is needed.

In an existing uv project, run `uv sync` to create/update `.venv` before editing.
For a new project, start with `uv init` and `uv sync`. ty discovers the project's
`.venv` automatically. An activated environment (`VIRTUAL_ENV`) takes precedence,
so deactivate unrelated environments before starting Neovim. For a nonstandard
environment location, set `python = "/path/to/venv"` under
`[tool.ty.environment]` in the project's `pyproject.toml`.

In a Python buffer:

| Key / command | Action |
| ------------- | ------ |
| `<leader>fb` | Format with Ruff via LSP |
| `<leader>ca` | Code actions from Ruff and ty |
| `:LspRuffOrganizeImports` | Sort imports with Ruff |
| `:LspRuffFixAll` | Apply Ruff fixes (safe by default) |
| `:Neoformat` | Format with Ruff (no Black/autopep8/YAPF fallback) |
| `:LspInfo` | Inspect attached clients; Python should show `ruff` and `ty` |

Formatting, import sorting, and fixes are manual, not run on save.
Project settings belong in `pyproject.toml` (`[tool.ruff]`, `[tool.ty]`),
`ruff.toml`/`.ruff.toml`, or `ty.toml`, so the editor and CLI agree. For example,
to also diagnose unsorted imports (not enabled by Ruff's default lint rules):

```toml
[tool.ruff.lint]
extend-select = ["I"]
```

## Neovim Keybindings

| Key(s)     | Binding         |
| ---------- | --------------- |
| gr | goto References (telescope) |
| \<leader\>rn | Rename (lsp) |
| \<leader\>fb | Format Buffer (lsp) |
| \<leader\>ca | Code Action (lsp) |
| ------------ | *Set via which-key* |
| \<leader\>ff | Find File (telescope) |
| \<leader\>ft | find File Text (telescope) |
| \<leader\>fr | File Recents (telescope) |
| \<leader\>sh | Search help (telescope) |
| \<leader\>sm | Search man pages (telescope) |
| \<leader\>sr | Search registers (telescope) |
| \<leader\>sk | Search keymaps (telescope) |
| \<leader\>sk | Search commands (telescope) |
| ------------ | *lsp-zero inherited defaults* |
| K          | lsp hover |
| gd         | goto definition |
| gD         | goto declaration |
| gi         | goto implemenations |
| go         | goto type defn of obj. |
| gr         | goto references |
| gs         | goto signature |
| gl         | goto list of diagnostics |
| [d         | previous diag. |
| ]d         | next diag. |
| \<C-y\> or \<CR\>?  | confirm selection |
| \<C-e\>     | cancel completion |
| \<Down\>     | Next item |
| \<Up\>     | Prev item |
| \<C-n\>     | Trigger completion / next item |
| \<C-p\>     | Trigger completion / prev item |
| \<C-u\>     | Scroll doc window up|
| \<C-d\>     | Scroll doc window down|
