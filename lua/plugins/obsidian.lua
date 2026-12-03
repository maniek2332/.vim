-- Helper plugin for dealing with Obisidian vaults
--
-- TAG:obsidian
-- TAG:text-editing

local vault_path = "~/Nextcloud/Obsidian/Personal"

return {
  "obsidian-nvim/obsidian.nvim",
  version = "*", -- recommended, use latest release instead of latest commit
  -- Don't load the plugin at all on machines without the vault.
  cond = function()
    return vim.fn.isdirectory(vim.fn.expand(vault_path)) == 1
  end,
  ft = "markdown",
  cmd = { "Obsidian" },
  -- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
  -- event = {
  --   -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
  --   -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/*.md"
  --   -- refer to `:h file-pattern` for more examples
  --   "BufReadPre path/to/my-vault/*.md",
  --   "BufNewFile path/to/my-vault/*.md",
  -- },
  ---@module 'obsidian'
  ---@type obsidian.config
  config = function()
    require("obsidian").setup({
      legacy_commands = false,
      workspaces = {
        {
          name = "Personal",
          path = vault_path,
        },
      },

      -- see below for full list of options 👇
    })
  end,
}
