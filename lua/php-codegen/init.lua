local M = {}

function M.setup(opts)
	vim.api.nvim_create_user_command("PhpGenerate", function()
		M.show_menu()
	end, { desc = "Generate PHP methods" })

	local key = (opts and opts.keymaps and opts.keymaps.show_menu) or "<leader>pg"
	vim.keymap.set("n", key, M.show_menu, { desc = "PHP: Show menu" })
end

function M.show_menu()
	local parser = require("php-codegen.parser")
	local writer = require("php-codegen.writer")

	local props = parser.get_properties()

	if #props == 0 then
		vim.notify("PHP Codegen: Properties not found", vim.log.levels.WARN)
		return
	end

	vim.ui.select({ "Constructor", "Getters", "Setters", "All" }, {
		prompt = "PHP Codegen Action:",
	}, function(choice)
		if choice then
			writer.generate(choice, props)
		end
	end)
end

return M
