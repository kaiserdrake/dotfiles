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
    "giuxtaposition/blink-cmp-copilot",
    lazy = false,
  },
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
      sources = {
        default = { "lsp", "path", "snippets", "buffer", "copilot" },
        providers = {
          copilot = {
            name = "copilot",
            module = "blink-cmp-copilot",
            score_offset = 100,
            async = true,
          },
        },
      },
      completion = {
        ghost_text = { enabled = false },
      },
    },
  },
}
