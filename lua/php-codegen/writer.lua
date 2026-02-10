local M = {}

local function studly(str)
	return str:gsub("(_%l)", function(s)
		return s:sub(2):upper()
	end):gsub("^%l", string.upper)
end

local function canonical_type(t)
	if not t or t == "" then
		return ""
	end

	if t:sub(1, 1) == "?" then
		return t
	end

	local a, b = t:match("^([^|]+)|([^|]+)$")
	if a and b then
		if a == "null" then
			return "?" .. b
		elseif b == "null" then
			return "?" .. a
		end
	end

	return t
end

function M.generate(choice, props)
	local lines = {}

	if choice == "Constructor" or choice == "All" then
		local params = {}
		local assignments = {}

		for _, prop in ipairs(props) do
			local t = canonical_type(prop.type)
			local prefix = t ~= "" and (t .. " ") or ""
			table.insert(params, prefix .. "$" .. prop.name)
			table.insert(assignments, "        $this->" .. prop.name .. " = $" .. prop.name .. ";")
		end

		vim.list_extend(lines, {
			"",
			"    public function __construct(" .. table.concat(params, ", ") .. ")",
			"    {",
		})
		vim.list_extend(lines, assignments)
		table.insert(lines, "    }")
	end

	for _, prop in ipairs(props) do
		local camel = studly(prop.name)
		local arg_type = canonical_type(prop.type)
		local ret_type = canonical_type(prop.type)

		local arg_prefix = arg_type ~= "" and (arg_type .. " ") or ""
		local ret_suffix = ret_type ~= "" and (": " .. ret_type) or ""

		if choice == "Getters" or choice == "All" then
			vim.list_extend(lines, {
				"",
				"    public function get" .. camel .. "()" .. ret_suffix,
				"    {",
				"        return $this->" .. prop.name .. ";",
				"    }",
			})
		end

		if (choice == "Setters" or choice == "All") and not prop.readonly then
			vim.list_extend(lines, {
				"",
				"    public function set" .. camel .. "(" .. arg_prefix .. "$" .. prop.name .. "): self",
				"    {",
				"        $this->" .. prop.name .. " = $" .. prop.name .. ";",
				"",
				"        return $this;",
				"    }",
			})
		end
	end

	if #lines == 0 then
		return
	end

	local last = vim.api.nvim_buf_line_count(0)
	vim.api.nvim_buf_set_lines(0, last - 1, last - 1, false, lines)
end

return M
