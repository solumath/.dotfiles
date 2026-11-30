-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Map Ctrl + / to toggle comments in Normal and Visual mode
vim.keymap.set("n", "<C-/>", "gcc", { remap = true, desc = "Toggle Comment" })
vim.keymap.set("n", "<C-_>", "gcc", { remap = true, desc = "Toggle Comment" }) -- backward compat alias
vim.keymap.set("n", "<C-S-/>", "gcc", { remap = true, desc = "Toggle Comment" })
vim.keymap.set("n", "<C-S-{>", "gcc", { remap = true, desc = "Toggle Comment" })
vim.keymap.set("v", "<C-/>", "gc", { remap = true, desc = "Toggle Comment" })
vim.keymap.set("v", "<C-_>", "gc", { remap = true, desc = "Toggle Comment" }) -- backward compat alias
vim.keymap.set("v", "<C-S-/>", "gc", { remap = true, desc = "Toggle Comment" })
vim.keymap.set("v", "<C-S-{>", "gc", { remap = true, desc = "Toggle Comment" })

-- Delete word backward/forward in Insert Mode
vim.keymap.set("i", "<C-Delete>", "<C-o>de", { noremap = true, silent = true })
vim.keymap.set("i", "<C-BS>", "<C-w>", { noremap = true, silent = true })
vim.keymap.set("i", "<C-H>", "<C-w>", { noremap = true, silent = true })

-- Jump words forward/backward in Insert Mode
vim.keymap.set("i", "<C-Left>", "<C-o>b", { noremap = true })
vim.keymap.set("i", "<C-Right>", "<C-o>w", { noremap = true })

-- Also useful for Normal Mode if you prefer the arrows
vim.keymap.set("n", "<C-Left>", "b", { noremap = true })
vim.keymap.set("n", "<C-Right>", "w", { noremap = true })

-- VSCode-style rename
vim.keymap.set({ "n", "i" }, "<F2>", vim.lsp.buf.rename, { desc = "Rename" })

-- Find all references to the symbol under the cursor
vim.keymap.set("n", "<F12>", "<leader>gr", { remap = true, desc = "References" })

-- Select all
vim.keymap.set("n", "<C-a>", "ggVG", { noremap = true, desc = "Select All" })

-- Indent / dedent like VSCode (whole line, any cursor pos)
vim.keymap.set("n", "<Tab>", ">>", { desc = "Indent line" })
vim.keymap.set("n", "<S-Tab>", "<<", { desc = "Dedent line" })
vim.keymap.set("v", "<Tab>", ">gv", { desc = "Indent selection" })
vim.keymap.set("v", "<S-Tab>", "<gv", { desc = "Dedent selection" })
