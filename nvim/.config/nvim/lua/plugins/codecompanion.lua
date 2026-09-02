return {
  {
    "olimorris/codecompanion.nvim",
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter", -- yaml parser (ensure_installed) for markdown prompts
    },
    opts = {
      adapters = {
        http = {
          llm_gateway = function()
            return require("codecompanion.adapters").extend("openai_compatible", {
              env = {
                url = "http://localhost:23929", -- LLM_GATEWAY_PORT from bridge-services-midgard/.env
                api_key = "LLM_GATEWAY_API_KEY", -- exported via bridge-services-midgard/bin/export-gateway-key
              },
              opts = {
                stream = false, -- llm-gateway rejects stream:true with a 400
              },
              schema = {
                model = {
                  -- Not in LOCAL_OLLAMA_MODELS, so the gateway routes this to
                  -- the remote/bigger Ollama instance rather than ollama-local
                  -- or Gemini. Switchable per-chat with `ga` regardless.
                  default = "gpt-oss:20b",
                },
              },
            })
          end,
        },
      },
      interactions = {
        chat = {
          adapter = "llm_gateway",
        },
        -- inline left unset: llm-gateway can't power it (non-streaming only)
      },
      prompt_library = {
        markdown = {
          dirs = { vim.fn.stdpath("config") .. "/prompts" },
        },
      },
      display = {
        action_palette = {
          opts = {
            show_preset_prompts = false, -- Hide the plugin's builtin prompts, keep only ours
          },
        },
      },
    },
    keys = {
      { "<leader>cc", "<cmd>CodeCompanionChat<cr>", desc = "New Chat (CodeCompanion)", mode = { "n", "v" } },
      { "<leader>ct", "<cmd>CodeCompanionChat Toggle<cr>", desc = "Toggle Chat (CodeCompanion)", mode = { "n", "v" } },
      { "<leader>ca", "<cmd>CodeCompanionActions<cr>", desc = "Actions (CodeCompanion)", mode = { "n", "v" } },
    },
  },
}
