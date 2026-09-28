return {
  {
    "milanglacier/minuet-ai.nvim",
    main = "minuet", -- pin explicitly so `opts` reliably resolves to require("minuet").setup(opts)
    cmd = { "Minuet" }, -- so :Minuet virtualtext toggle etc. work even before a buffer loads
    -- NOT "InsertEnter": minuet's virtualtext auto-trigger is armed by a `FileType`
    -- autocmd registered inside its own setup(). If setup() only runs on InsertEnter,
    -- the current buffer's FileType event has *already* fired by then (filetype is
    -- detected on read, long before you press `i`), so the auto-trigger flag never
    -- gets set for that buffer -- ghost text silently never appears. Loading on
    -- BufReadPre/BufNewFile instead guarantees setup() runs before FileType fires.
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      provider = "openai_fim_compatible",

      -- Tuning below was measured against ollama-local (CPU-only, ~20 tok/s).
      -- FIM traffic now routes to ollama-remote instead (qwen2.5-coder:3b was
      -- moved off ollama-local - see LOCAL_OLLAMA_MODELS in bridge-services-midgard/.env),
      -- which should be faster/bigger, but these numbers haven't been
      -- re-measured against it yet. If completions feel sluggish or arrive
      -- too eagerly-truncated, redo the curl timing test described below and
      -- adjust request_timeout/num_predict/debounce to match.
      n_completions = 1, -- each one is a separate concurrent curl job; don't fan out
      context_window = 512, -- minuet's own recipes for local/CPU models start here
      request_timeout = 15, -- seconds; stream=false means a timeout yields ZERO results,
      -- and default (3s) is too short for unstreamed CPU inference
      debounce = 500, -- default 400ms, nudged up to ease load on the single CPU worker
      notify = "warn",

      provider_options = {
        openai_fim_compatible = {
          api_key = "LLM_GATEWAY_API_KEY", -- same env var codecompanion.lua already reads
          name = "LLM",
          -- LLM_GATEWAY_URL is exported from ~/.profile.local, same variable
          -- codecompanion.lua reads -- see the comment there for why (not localhost;
          -- this config also runs from other machines on the network).
          end_point = (os.getenv("LLM_GATEWAY_URL") or "http://192.168.23.19:23929") .. "/api/generate", -- native Ollama passthrough,
          -- NOT /v1/... -- gateway has no /v1/completions and rejects streaming
          -- Not in LOCAL_OLLAMA_MODELS, so the gateway routes this to
          -- ollama-remote (better suited to coding than the CPU-only local
          -- instance) rather than ollama-local. "-base" (not instruct) is
          -- the correct variant for raw fill-in-middle completion.
          model = "qwen2.5-coder:7b-base",
          stream = false, -- gateway 400s on stream:true

          optional = {
            -- `optional` merges at the TOP LEVEL of the request body, so nesting
            -- `options` here produces exactly Ollama-native
            -- {model, prompt, suffix, stream, options: {...}} -- no transform needed.
            options = {
              -- These num_predict/stop values were tuned against ollama-local's
              -- ~20 tok/s CPU throughput (50 tokens -> ~3s worst case). Re-verify
              -- with curl against ollama-remote and adjust once you know its
              -- actual throughput - it may support a higher num_predict for
              -- longer suggestions without blowing the latency budget.
              num_predict = 50,
              stop = { "\n\n" },
            },
          },

          get_text_fn = {
            -- Default parser is json.choices[1].text (OpenAI shape). Ollama's native
            -- non-streaming /api/generate returns {response = "...", done = true, ...}.
            no_stream = function(json)
              return json.response
            end,
          },
        },
      },

      virtualtext = {
        -- old copilot.lua effectively enabled all filetypes (markdown/gitcommit
        -- were always-on, everything else fell through to a filename check).
        -- Reproduce that by enabling everywhere and gating via enable_predicates.
        auto_trigger_ft = { "*" },
        keymap = {
          -- `accept` deliberately left unset: <Tab> now does accept, wired through
          -- blink.cmp's own keymap chain in plugins/init.lua instead (see there for
          -- why -- it composes with blink's existing Tab behavior instead of
          -- fighting over a single global mapping).
          next = "<M-]>",
          prev = "<M-[>",
        },
      },

      -- Gates auto-trigger for BOTH virtualtext and the blink/cmp source (manual
      -- invocation always bypasses this).
      enable_predicates = {
        function()
          local ft = vim.bo.filetype
          if ft == "markdown" or ft == "gitcommit" then
            return true -- always-on carve-out, ported from old copilot.lua
          end
          local fname = vim.fs.basename(vim.api.nvim_buf_get_name(0))
          local disable_patterns = { "%.env", "conf", "secret", "private", "license" }
          for _, pattern in ipairs(disable_patterns) do
            if fname:match(pattern) then
              return false
            end
          end
          return true
        end,
      },
    },
  },
}
