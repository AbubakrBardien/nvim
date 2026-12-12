return {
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
}
