return {
  -- which-key (override default)
  {
    "folke/which-key.nvim",
    event = "VeryLazy", -- fix to prevent which-key ignoring the first invocation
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
    build = function()
      require('blink.cmp').build():pwait()
    end,
    opts = {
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
