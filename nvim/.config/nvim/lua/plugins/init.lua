return {
  -- NvChad's own spec for this (nvchad/plugins/init.lua) doesn't declare either
  -- dependency, even though base46/init.lua requires both unconditionally:
  -- `require("nvconfig")` at the top of the file (nvconfig.lua ships inside the
  -- `nvchad/ui` plugin, not NvChad itself) and `require("plenary.reload")`
  -- inside its `build` step (base46.load_all_highlights). On a from-scratch
  -- install, dozens of plugins clone concurrently; if base46 (or its build)
  -- runs before either of these has finished cloning, the require fails, the
  -- cache never gets written, and nvim fails on every subsequent launch with
  -- `dofile(...nvchad/base46/defaults) No such file or directory` -- until
  -- `:Lazy build base46` is re-run by hand. lazy.nvim merges this fragment
  -- with NvChad's own base46 spec, so this just adds the missing dependencies
  -- without touching the vendored plugin.
  { "nvchad/base46", dependencies = { "nvim-lua/plenary.nvim", "nvchad/ui" } },

  -- which-key (override default)
  {
    "folke/which-key.nvim",
    event = "VeryLazy", -- fix to prevent which-key ignoring the first invocation
    -- NvChad lazy-loads on <c-w> too, which would undo disabling it in mappings.lua
    keys = function(_, keys)
      return vim.tbl_filter(function(key)
        return key ~= "<c-w>"
      end, keys)
    end,
    opts = {
      preset = "helix",
    },
  },

  -- signature
  {
    "kshenoy/vim-signature",
    lazy = false,
  },

  -- fugitive
  {
    "tpope/vim-fugitive",
    cmd = "Git"
  },

  -- get highlight group under cursor
  {
    "nvim-treesitter/playground",
    cmd = "TSCaptureUnderCursor",
    config = function()
      require("nvim-treesitter.configs").setup()
    end,
  },

  -- dim inactive windows
  {
    "andreadev-it/shade.nvim",
    keys = "<Bslash>",
    config = function()
      require("shade").setup {
        exclude_filetypes = { "NvimTree" },
      }
    end,
  },

  -- highlight whitespace
  {
    'johnfrankmorgan/whitespace.nvim',
    lazy = false,
    config = function ()
      require('whitespace-nvim').setup({
        -- `highlight` configures which highlight is used to display
        -- trailing whitespace
        highlight = 'DiffDelete',
        -- `ignored_filetypes` configures which filetypes to ignore when
        -- displaying trailing whitespace
        ignored_filetypes = { 'TelescopePrompt', 'Trouble', 'help', 'dashboard' },
        ignore_terminal = true,
        return_cursor = true,
      })
    end,
  },

  -- Log highlighting
  {
    "MTDL9/vim-log-highlighting",
    lazy = false,
  },

  -- blink
  { import = "nvchad.blink.lazyspec" },
  {
    "Saghen/blink.cmp",
    lazy = false,
    dependencies = {
      'saghen/blink.lib',
      'rafamadriz/friendly-snippets', -- if you already use this
    },
    -- NOT `require('blink.cmp').build():pwait()`: that Lua API was removed upstream
    -- (blink.cmp v1.7.0+ replaced it with the `:BlinkCmp build` command, which is
    -- what the old function used to shell out to). The old form silently errors as
    -- "attempt to call field 'build' (a nil value)" on any fresh install -- it went
    -- unnoticed on the original machine only because the native lib had already
    -- been built manually there before this was caught.
    build = ":BlinkCmp build",
    opts = {
      -- We already build the fuzzy matcher from source via `build` above. Without
      -- this, blink.cmp *also* tries to download a prebuilt binary from GitHub on
      -- every startup (`fuzzy.prebuilt_binaries.download` defaults to true), which
      -- is a second, redundant mechanism -- and a bad/corrupted fetch there fails
      -- checksum verification with a hard error, independent of whether the
      -- source-built binary is fine. Disabling it leaves exactly one, already-
      -- verified-working path.
      fuzzy = {
        prebuilt_binaries = { download = false },
      },
      keymap = {
        preset = "default",
        ["<Tab>"] = {
          -- Accept minuet's ghost-text suggestion if one is showing; otherwise
          -- fall through to the default preset's own Tab behavior (snippet jump,
          -- then literal tab). This is a plain closure, so `require` inside it
          -- only runs when Tab is actually pressed -- long after minuet has
          -- loaded -- unlike calling `require('minuet')` directly in this table,
          -- which would run immediately while lazy.nvim is still collecting
          -- plugin specs at startup and fail.
          function()
            local ok, virtualtext = pcall(require, "minuet.virtualtext")
            if ok and virtualtext.action.is_visible() then
              virtualtext.action.accept()
              return true
            end
            return false
          end,
          "snippet_forward",
          "fallback",
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer", "minuet" },
        providers = {
          minuet = {
            name = "minuet",
            module = "minuet.blink",
            async = true,
            timeout_ms = 15000, -- keep in sync with minuet's request_timeout (15s) * 1000
            score_offset = 50, -- prioritize minuet's suggestion among the popup's items
          },
        },
      },
      completion = {
        ghost_text = { enabled = false }, -- unchanged; minuet's own virtualtext owns ghost text
        trigger = { prefetch_on_insert = false },
      },
    },
  },
}
