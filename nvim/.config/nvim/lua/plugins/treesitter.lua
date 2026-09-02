local ensure_installed = {
  "vim",
  "query",
  "html",
  "css",
  "javascript",
  "typescript",
  "json",
  "toml",
  "markdown",
  "markdown_inline",
  "c",
  "bash",
  "lua",
  "dockerfile",
  "xml",
  "yaml",
  "yang",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    -- The `main` branch dropped `ensure_installed` from `setup()` entirely (it's
    -- silently ignored) and doesn't support lazy-loading (per its own README) --
    -- parsers now only install via an explicit `.install()` call. `build =
    -- ':TSUpdate'` alone only updates already-installed parsers, it won't
    -- bootstrap ones that were never installed, so that's not enough on its own
    -- either.
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup()
      -- Blocking on first run (this is a no-op and returns instantly once
      -- everything is already installed) so a fresh install doesn't leave any
      -- buffer opened right after startup without its parser -- e.g.
      -- CodeCompanion's markdown prompt library needs `yaml`/`markdown` the
      -- moment `<leader>ca` is pressed, which can happen well before an async
      -- install would have finished.
      require("nvim-treesitter").install(ensure_installed):wait(300000)
    end,
  },
}
