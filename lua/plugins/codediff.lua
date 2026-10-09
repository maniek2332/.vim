-- Show code changes and conflicts resolution
--
-- TAG:codediff
-- TAG:git
-- TAG:ui-window

return {
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    config = {
      highlights = {
        char_delete = "#491a35",
        char_insert = "#0a4048",
      },
      diff = {
        compact = true,
        compact_context_lines = 7,
        compact_sync_folds = true,
      },
    }
  }
}
