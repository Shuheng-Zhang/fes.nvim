local M = {}

---@param opts {encodings: string[], notify: boolean}
function M.setup(opts)
	opts = require("fes.config").setup(opts)
	require("fes.commands").setup(opts)
end

return M
