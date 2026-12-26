local M = {}

M.defaults = {
	---@type string[]
	encodings = {
		"utf-8",
		"gb2312",
		"gb18030",
		"gbk",
		"big5",
		"euc-jp",
		"shift_jis",
		"iso-8859-1",
	},
	notify = true,
}

---@param spec_opts {encodings: string[], notify: boolean}
function M.setup(spec_opts)
	return vim.tbl_deep_extend("force", M.defaults, spec_opts or {})
end

return M
