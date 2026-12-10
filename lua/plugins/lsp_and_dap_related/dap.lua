return {
	{
		"mfussenegger/nvim-dap",
		branch = "master", -- fixed an issue that was not patched on tag "0.10.0"
		config = function()
			local dap = require("dap")

			-- C / C++ / Rust (codelldb)
			dap.adapters.codelldb = {
				type = "server",
				port = "${port}",
				executable = {
					command = "codelldb",
					args = { "--port", "${port}" },
				},
			}

			local codelldb_configs = {
				{
					name = "Launch file",
					type = "codelldb", -- must match the key in dap.adapters
					request = "launch",
					program = function()
						return require("dap.utils").pick_file {
							path = vim.fn.getcwd(),
							filter = function(path)
								return vim.fn.executable(path) == 1
							end,
						}
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
				},
			}

			dap.configurations.c = codelldb_configs
			dap.configurations.cpp = codelldb_configs
			dap.configurations.rust = codelldb_configs
		end,
	},
	{
		"rcarriga/nvim-dap-ui",
		lazy = false,
		dependencies = {
			"mfussenegger/nvim-dap",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text", -- shows variable values right next to the variables
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dapui.setup()

			-- auto-generate the debug windows/elements
			-- stylua: ignore start
			dap.listeners.before.attach.dapui_config =           function() dapui.open()  end
			dap.listeners.before.launch.dapui_config =           function() dapui.open()  end
			dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
			dap.listeners.before.event_exited.dapui_config =     function() dapui.close() end
			-- stylua: ignore end

			require("nvim-dap-virtual-text").setup {
				virt_text_pos = "eol", -- end of line
			}

			------ Keymaps ------

			-- stylua: ignore start
			vim.keymap.set("n", "<leader>dc", dap.continue,  { desc = "DAP: Continue" })
			vim.keymap.set("n", "<leader>n",  dap.step_over, { desc = "DAP: Step Over" })
			vim.keymap.set("n", "<leader>db", dap.step_back, { desc = "DAP: Step Back" })
			vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "DAP: Step Into" })
			vim.keymap.set("n", "<leader>do", dap.step_out,  { desc = "DAP: Step Out" })
			-- stylua: ignore end

			vim.keymap.set("n", "<leader>dt", function()
				dap.terminate()
				dapui.close()
			end, { desc = "DAP: Terminate" })

			vim.keymap.set("n", "<leader>b", function()
				if vim.api.nvim_get_current_line() ~= "" then
					dap.toggle_breakpoint()
				end
			end, { desc = "DAP: Toggle Breakpoint" })

			vim.keymap.set("n", "<leader>B", function()
				if vim.api.nvim_get_current_line() ~= "" then
					vim.ui.input({ prompt = "Enter Condition:" }, function(condition)
						dap.toggle_breakpoint(condition)
					end)
				end
			end, { desc = "DAP: Toggle Conditional Breakpoint" })

			vim.keymap.set("n", "<Space>/", function()
				---@diagnostic disable-next-line: missing-fields
				dapui.eval(nil, { enter = true })
			end, { desc = "DAPUI: Eval var under cursor" })

			---------------------

			-- stylua: ignore start

			-- Highlights
			vim.api.nvim_set_hl(0, "BreakpointSymbol",          { fg = "#de525d", bg = "NONE" })
			vim.api.nvim_set_hl(0, "DapStopped",                { fg = "#6ed470", bg = "NONE" })
			vim.api.nvim_set_hl(0, "NvimDapVirtualText",        { fg = "#4f4e5c" })
			vim.api.nvim_set_hl(0, "NvimDapVirtualTextChanged", { fg = "#616073", bold = true })

			vim.fn.sign_define("DapBreakpoint",          { text = " ", texthl = "BreakpointSymbol" })
			vim.fn.sign_define("DapBreakpointCondition", { text = " ", texthl = "BreakpointSymbol" })
			vim.fn.sign_define("DapStopped",             { text = "",  texthl = "DapStopped" })
			vim.fn.sign_define("DapBreakpointRejected",  { text = " ",  texthl = "DiagnosticError" })

			-- stylua: ignore end
		end,
	},
}
