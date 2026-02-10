local M = {}

local function as_list(v)
	if not v then
		return {}
	end
	if type(v) == "table" then
		return v
	end
	return { v }
end

function M.get_properties()
	local bufnr = vim.api.nvim_get_current_buf()

	local ok, parser = pcall(vim.treesitter.get_parser, bufnr, "php")
	if not ok then
		return {}
	end

	local tree = parser:parse()[1]
	local root = tree:root()

	local query = vim.treesitter.query.parse(
		"php",
		[[
        (
          property_declaration
            type: (type)? @type
            (property_element
              (variable_name) @name
            )+
        )
    ]]
	)

	local type_id, name_id
	for i, cap in ipairs(query.captures) do
		if cap == "type" then
			type_id = i
		elseif cap == "name" then
			name_id = i
		end
	end

	local properties = {}

	for _, match in query:iter_matches(root, bufnr, 0, -1) do
		local p_type = ""

		local type_nodes = as_list(type_id and match[type_id])
		if type_nodes[1] then
			p_type = vim.treesitter.get_node_text(type_nodes[1], bufnr)
		end

		for _, node in ipairs(as_list(name_id and match[name_id])) do
			if node then
				table.insert(properties, {
					name = vim.treesitter.get_node_text(node, bufnr):sub(2),
					type = p_type,
				})
			end
		end
	end

	return properties
end

return M
