-- Helper for integrating tmux pane-switching with vim window switching
--
-- TAG:smart_splits
-- TAG:tmux
-- TAG:navigation

return {
  {
    'mrjones2014/smart-splits.nvim',
    opts = {
      -- smart-splits has no Rex backend. When moving past the edge of nvim's
      -- splits inside Rex, hand focus to the neighbouring Rex pane instead of
      -- wrapping around inside nvim (Rex: ~/.config/rex/init.lua, smart_split).
      at_edge = function(ctx)
        if vim.env.TERM_PROGRAM == 'rex' and vim.fn.executable('rex') == 1 then
          vim.system({ 'rex', 'focus', ctx.direction })
        else
          ctx.wrap()
        end
      end,
    },
  }
}
