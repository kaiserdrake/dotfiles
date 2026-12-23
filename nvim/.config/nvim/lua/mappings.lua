require "nvchad.mappings"

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })

map("i", "jk", "<ESC>", { desc = "Escape insert mode" })

-- Telescope
map("n", "<leader>ff", ":Telescope find_files<CR>", { desc = "telescope find file"})
map("n", "<leader>fe", ":Telescope file_browser<CR>", { desc = "telescope file browser"})
map("n", "<leader>fn", ":Telescope find_files find_command=rg,-uu,--files,--follow cwd="..os.getenv("FILESTORE_PATH").."/notes<CR>", { desc = "telescope find notes"})
map("n", "<leader>fN", ":Telescope find_files find_command=rg,-uu,--files,--follow cwd=~/Nextcloud/Notes<CR>", { desc = "telescope find cloud notes"})
map("n", "<leader>fW", ":Telescope grep_string<CR>", { desc = "telescope grep string"})
map("n", "<leader>fp", ":lua require'telescope'.extensions.project.project{}<CR>", { desc = "telescope projects"})
map("n", "<leader>fm", ":Noice telescope<CR>", { desc = "telescope messages"})

-- muscle memory fallthrough
map("n", "<C-x>b", ":Telescope buffers<CR>", { desc = "telescope buffers"})
map("n", "<C-x>f", ":Telescope find_files<CR>", { desc = "telescope files"})
-- scratch shortcut
local scratch_pad = os.getenv("FILESTORE_PATH").."/notes/scratch.md"
map("n", "<C-x>n", ":e "..scratch_pad.."<CR>", { desc = "Open scratch file"})

-- Oil
map("n", "<C-x>o", ":Oil --float<CR>", { desc = "Open oil"})

-- Gitsigns
map("n", "]g", ":Gitsigns next_hunk<CR>", { desc = "next hunk"})
map("n", "[g", ":Gitsigns prev_hunk<CR>", { desc = "prev hunk"})
map("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "stage hunk"})
map("n", "<leader>gu", ":Gitsigns undu_stage_hunk<CR>", { desc = "undo stage hunk"})
map("n", "<leader>gv", ":Gitsigns preview_hunk<CR>", { desc = "preview hunk"})
map("n", "<leader>gr", ":Gitsigns reset_hunk<CR>", { desc = "reset hunk"})
map("n", "<leader>gb", ":Gitsigns blame_line<CR>", { desc = "blame line"})
map("n", "<leader>gB", ":Gitsigns toggle_current_line_blame<CR>", { desc = "toggle line blame"})
map("n", "<leader>gT", ":Gitsigns toggle_signs<CR>", { desc = "toggle signs"})

-- lspconfig
map("n", "]d", function() vim.diagnostic.goto_next() end, { desc = "next hunk"})
map("n", "[d", function() vim.diagnostic.goto_prev() end, { desc = "prev hunk"})
map({ "n", "v" }, "<leader>da", ":lua vim.lsp.buf.code_action()<CR>", { desc = "LSP code action"})
map({ "n", "i" }, "<C-k>", function() vim.diagnostic.open_float(0, {scope='line'}) end, { desc = "Show diagnostic message"})

-- Trouble
map("n", "<leader>tx", ":Trouble diagnostics toggle<CR>", { desc = "diagnostic toggle"})
map("n", "<leader>tX", ":Trouble diagnostics toggle filter.buf=0<CR>", { desc = "buffer diagnostic toggle"})
map("n", "<leader>ts", ":Trouble symbols toggle focus=false<CR>", { desc = "symbol list toggle"})
map("n", "<leader>tl", ":Trouble lsp toggle focus=false win.position=right<CR>", { desc = "LSP definitions/reference toggle"})
map("n", "<leader>tL", ":Trouble loclist toggle<CR>", { desc = "location list toggle"})
map("n", "<leader>tQ", ":Trouble qflist toggle<CR>", { desc = "quickfix list toggle"})

-- Noice
map("n", "<leader>sh", ":Noice telescope<CR>", { desc = "Noice messages history"})

-- Ctrl+w closes the tab when the terminal runs in a browser, so use Alt+w instead
map({ "n", "x" }, "<M-w>", "<C-w>", { desc = "window commands" })
map({ "i", "c" }, "<M-w>", "<C-w>", { desc = "delete word" })
-- a function rather than <Nop>, which which-key would override
map({ "n", "x", "i", "c" }, "<C-w>", function() end, { desc = "disabled, use Alt+w" })
