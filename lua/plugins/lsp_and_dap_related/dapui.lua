return {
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
			virt_text_pos = "eol", -- End Of Line
		}

		------ Keymaps ------

		local start_key = "<leader>ds"

		local function map_start()
			-- stylua: ignore
			vim.keymap.set("n", start_key, function() dap.continue() end, { desc = "DAP: Start" })
		end

		map_start()

		local keys = {
			-- stylua: ignore start
			n = { function() dap.step_over() end, "DAP: Step over" },
			s = { function() dap.step_into() end, "DAP: Step into" },
			o = { function() dap.step_out()  end, "DAP: Step out"  },
			c = { function() dap.continue()  end, "DAP: Continue"  },
			q = { function() dap.terminate() end, "DAP: Terminate" },
			-- stylua: ignore end

			e = {
				function()
					---@diagnostic disable-next-line: missing-fields
					dapui.eval(nil, { enter = true })
				end,
				"DAPUI: Eval variable under cursor",
			},
		}

		local active = false
		local saved = {}

		local function enable()
			-- stylua: ignore
			if active then return end

			active = true

			pcall(vim.keymap.del, "n", start_key)

			for lhs, def in pairs(keys) do
				local existing = vim.fn.maparg(lhs, "n", false, true)

				saved[lhs] = (not vim.tbl_isempty(existing)) and existing or nil

				vim.keymap.set("n", lhs, def[1], { desc = def[2] })
			end

			vim.notify("Debug keys ON")
		end

		local function disable()
			-- stylua: ignore
			if not active then return end

			active = false

			for lhs in pairs(keys) do
				pcall(vim.keymap.del, "n", lhs)
				if saved[lhs] then
					vim.fn.mapset("n", false, saved[lhs])
				end
			end

			saved = {}
			map_start()
			vim.notify("Debug keys OFF")
		end

		-- Auto on/off with the session
		dap.listeners.after.event_initialized["single_keys"] = enable
		dap.listeners.before.event_terminated["single_keys"] = disable
		dap.listeners.before.event_exited["single_keys"] = disable
		dap.listeners.after.disconnect["single_keys"] = disable

		-- Manual toggle, only while a session is running
		-- stylua: ignore start
		vim.keymap.set("n", "<leader>dm", function()
			if not dap.session() then
				vim.notify("No active debug session")
				return
			end
			if active then disable() else enable() end
		end, { desc = "DAP: toggle single-key mode" })
		-- stylua: ignore end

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

		vim.keymap.set("n", "<leader>dl", function()
			dap.list_breakpoints()
			vim.cmd("copen")
		end, { desc = "DAP: List breakpoints" })

		vim.keymap.set("n", "<leader>dB", function()
			dap.clear_breakpoints()
		end, { desc = "DAP: Clear all breakpoints" })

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
}
