if vim.g.loaded_php_codegen then
	return
end

vim.g.loaded_php_codegen = true

vim.api.nvim_create_user_command("PhpGenerate", function()
	require("php-codegen").show_menu()
end, { desc = "Generate PHP Code" })
