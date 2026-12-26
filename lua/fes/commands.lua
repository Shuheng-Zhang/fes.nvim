local v_fn = vim.fn
local v_api = vim.api
local v_ui = vim.ui

local CMD = { RELOAD_FILE = "RELOAD_FILE", CONVERT_FILE = "CONVERT_FILE" }

local M = {}

--- Reload file with specified encoding
---
--- @param encoding string
--- @return boolean ok
--- @return string|nil encoding Applied target file encoding
function M._reload_with(encoding)
	if not encoding or encoding == "" then
		vim.notify("[file-encoding-selector]: No encoding specified", vim.log.levels.ERROR)
		return false, nil
	end

	local view = v_fn.winsaveview()

	-- WARN: Force reload the file and discard unsaved changes.
	--
	-- Force reload from disk using the specified encoding.
	-- Discard unsaved changes because the current buffer may
	-- contain incorrectly decoded text.
	vim.cmd("e! ++enc=" .. encoding)

	v_fn.winrestview(view)

	return true, encoding
end

--- Convert file with specified encoding
---
--- @param encoding string
--- @return boolean ok
--- @return string|nil encoding Applied target file encoding
function M._convert_to(encoding)
	if not encoding or encoding == "" then
		vim.notify("[file-encoding-selector]: No encoding specified", vim.log.levels.ERROR)
		return false, nil
	end

	local view = v_fn.winsaveview()

	-- NOTE: No auto-save after changing encoding
	--
	-- Change the encoding for the current buffer only.
	-- Leave saving to the user.
	vim.cmd("setlocal fileencoding=" .. encoding)

	v_fn.winrestview(view)

	return true, encoding
end

--- Show UI selector
---
--- @param cmd string
--- @param options string[]
--- @param notify boolean
function M.show_selector(cmd, options, notify)
	local title
	if cmd == CMD.RELOAD_FILE then
		title = "Reload with..."
	elseif cmd == CMD.CONVERT_FILE then
		title = "Convert to..."
	end

	v_ui.select(options, {
		prompt = title,
		format_item = function(item)
			return string.format("%-12s", item)
		end,
	}, function(choice)
		if choice then
			if cmd == CMD.RELOAD_FILE then
				local ok, encoding = M._reload_with(choice)
				if notify and ok then
					vim.notify(
						"[file-encoding-selector]: Reloaded file with encoding: " .. encoding .. ".",
						vim.log.levels.INFO
					)
				end
			elseif cmd == CMD.CONVERT_FILE then
				local ok, encoding = M._convert_to(choice)
				if notify and ok then
					vim.notify(
						"[file-encoding-selector]: File encoding set to: " .. encoding .. ". Save to apply changes.",
						vim.log.levels.INFO
					)
				end
			end
		end
	end)
end

--- Add commands to the runtime
--- @param opts { encodings: string[], notify: boolean }
function M.setup(opts)
	v_api.nvim_create_user_command("FileEncodingSelectorReload", function()
		M.show_selector(CMD.RELOAD_FILE, opts.encodings, opts.notify)
	end, {})

	v_api.nvim_create_user_command("FileEncodingSelectorConvert", function()
		M.show_selector(CMD.CONVERT_FILE, opts.encodings, opts.notify)
	end, {})
end

return M
