-- Splits empty `{|}` onto separate lines when pressing <CR> in Insert mode,
-- Placing the cursor indented on the middle line.

vim.opt.shiftwidth = 4

-- Enable C-style indentation for brace-delimited languages that use it
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "cpp", "java", "cs" },
	callback = function()
		vim.bo.cindent = true
	end,
})

-- Expand `{|}` into:
-- {
--     |
-- }
vim.keymap.set("i", "<CR>", function()
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2]
	local prev_char = col > 0 and line:sub(col, col) or ""
	local next_char = line:sub(col + 1, col + 1)

	if prev_char == "{" and next_char == "}" then
		return "<CR><Esc>O"
	end

	return "<CR>"
end, { expr = true, noremap = true, desc = "Split empty braces on Enter" })
