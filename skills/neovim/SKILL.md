---
name: neovim
description: >-
  Configure and debug Neovim, with lazy.nvim as the plugin manager. Use
  whenever the user mentions neovim, nvim, init.lua, lazy.nvim, lazy-lock.json,
  a Neovim plugin, keymaps, autocmds, LSP, treesitter, completion, colorschemes,
  or wants to add, remove, configure or fix anything in their editor, even if
  they never say "lazy". Assume lazy.nvim unless the config clearly uses
  something else.
---

> **Git:** whenever this skill changes files in a git repo (branches, commits, PRs, merges), also follow the `git-workflow` skill.

# Neovim (lazy.nvim)

**lazy.nvim is the default plugin manager.** Write plugin specs for it. Do not
suggest packer, vim-plug, or paq unless the user's config already uses one:
check `~/.config/nvim` (or `$XDG_CONFIG_HOME/nvim`) first and match what is
there.

## Before editing

Read the existing config layout and follow it. Common shapes:

- `init.lua` -> `require("config.lazy")` + `lua/plugins/*.lua` (one spec file
  per plugin or topic; lazy merges every file in `lua/plugins/`)
- everything in one `init.lua` passed to `require("lazy").setup({...})`
- a distribution (LazyVim, kickstart, NvChad): extend it through its own
  override mechanism instead of replacing its defaults

Put a new plugin where similar ones already live. Do not restructure the config
unless asked.

## Plugin specs

```lua
return {
  "author/plugin.nvim",
  event = "VeryLazy",            -- or cmd / ft / keys; see below
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {},                     -- calls require("plugin").setup(opts)
}
```

- **Lazy-load by trigger**, since startup time is the point of lazy.nvim:
  `cmd` for commands, `ft` for filetypes, `keys` for mappings (a `keys` entry
  both defines the mapping and loads the plugin), `event` otherwise. Skip
  triggers for colorschemes and anything the UI needs at startup
  (`lazy = false`, `priority = 1000`).
- Prefer `opts` over `config = function() require(...).setup({...}) end`. Use
  `config` only when setup needs real logic.
- Override or extend another spec by returning a spec with the same name; `opts`
  tables merge. Use `opts = function(_, opts) ... end` to mutate a list.
- `build` for post-install steps (`build = ":TSUpdate"`), `version = "*"` or
  `tag` to pin, `enabled = false` to disable without deleting.
- Mappings: use `vim.keymap.set` with a `desc` so which-key and `:map` are
  readable.

## Workflow

- `:Lazy` opens the UI; `:Lazy sync` installs/updates/cleans; `:Lazy health`
  and `:checkhealth` diagnose problems. `lazy-lock.json` pins versions: commit it
  if the config is in git, and update it with `:Lazy update`, not by hand.
- After adding a plugin, tell the user to restart Neovim or run `:Lazy sync`;
  don't claim it works without checking.
- Test headless when possible: `nvim --headless "+Lazy! sync" +qa` installs
  plugins, and `nvim --headless -c "lua print(vim.inspect(...))" +qa` probes
  state. Do not run sync unprompted on a config you haven't read.
- Debug by bisecting: `nvim -u NONE` for a clean editor, comment out specs,
  read `:messages` and `:Lazy log`.

## Neovim API

Use the Lua API (`vim.opt`, `vim.api.nvim_create_autocmd`, `vim.keymap.set`,
`vim.lsp.config` / `vim.lsp.enable` on Neovim 0.11+), not Vimscript, unless
the user's config is Vimscript. Check `nvim --version` before using APIs that
depend on the version.
