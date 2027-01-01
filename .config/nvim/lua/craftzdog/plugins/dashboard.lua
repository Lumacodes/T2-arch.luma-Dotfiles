-- Spatial, Apple-inspired startup dashboard for .subha (github.com/Lumacodes)

local function apply_dashboard_highlights()
	local set = vim.api.nvim_set_hl
	local c = require("craftzdog.utils.dankcolors").load()
	set(0, "LumacodesHero", { fg = c.hero, bold = true })
	set(0, "LumacodesAccent", { fg = c.accent })
	set(0, "LumacodesRule", { fg = c.border })
	set(0, "LumacodesMuted", { fg = c.dim })
	set(0, "LumacodesBranch", { fg = c.accent, bold = true })
	set(0, "LumacodesClean", { fg = c.green })
	set(0, "LumacodesDirty", { fg = c.yellow })

	set(0, "SnacksDashboardHeader", { fg = c.hero, bold = true })
	set(0, "SnacksDashboardTitle", { fg = c.dim, bold = false })
	set(0, "SnacksDashboardDesc", { fg = c.muted })
	set(0, "SnacksDashboardIcon", { fg = c.accent })
	set(0, "SnacksDashboardKey", { bg = c.selection, fg = c.hero, bold = true })
	set(0, "SnacksDashboardDir", { fg = c.dim })
	set(0, "SnacksDashboardFile", { fg = c.hero })
	set(0, "SnacksDashboardFooter", { fg = c.dim })
	set(0, "SnacksDashboardSpecial", { fg = c.accent })
end

apply_dashboard_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("LumacodesDashboardHighlights", { clear = true }),
	callback = apply_dashboard_highlights,
})

local W = 46

local function git_summary_section()
	local root = Snacks.git.get_root()
	if not root then
		return nil
	end
	local head_path = root .. "/.git/HEAD"
	local branch = "HEAD"
	local hf = io.open(head_path, "r")
	if hf then
		local line = hf:read("*l") or ""
		hf:close()
		branch = line:match("^ref: refs/heads/(.+)$") or (line ~= "" and line:sub(1, 7) or "HEAD")
	end
	local status_lines = {}
	local res = vim.system({ "git", "-C", root, "status", "--short" }, { text = true }):wait(400)
	if res and res.code == 0 and res.stdout then
		for _, l in ipairs(vim.split(res.stdout, "\n", { trimempty = true })) do
			table.insert(status_lines, l)
		end
	end
	local repo_name = vim.fn.fnamemodify(root, ":t")
	local changed = #status_lines
	local state_text = changed == 0 and "clean" or string.format("%d changed", changed)
	local state_hl = changed == 0 and "LumacodesClean" or "LumacodesDirty"

	local text = {
		{ repo_name .. "  ", hl = "SnacksDashboardFile" },
		{ branch .. "  ", hl = "LumacodesBranch" },
		{ "● " .. state_text, hl = state_hl },
	}
	for i = 1, math.min(3, changed) do
		local line = status_lines[i]
		local code = line:sub(1, 2)
		local path = vim.trim(line:sub(4))
		if #path > 36 then
			path = "…" .. path:sub(-35)
		end
		table.insert(text, { "\n" .. code .. " ", hl = "LumacodesDirty" })
		table.insert(text, { path, hl = "SnacksDashboardDesc" })
	end
	if changed > 3 then
		table.insert(text, { string.format("\n+%d more", changed - 3), hl = "LumacodesMuted" })
	end

	return {
		pane = 2,
		padding = 1,
		text = text,
	}
end

local function workflow_keys_section()
	local rows = {
		{ "Luma AI sidebar", ":agy" },
		{ "Minimize / restore", "Alt-m" },
		{ "Inline AI edit", "C-k" },
		{ "Specialist prompts", "Space a k" },
		{ "File tree sidebar", "Space e" },
		{ "Lazygit", "; g" },
	}
	local text = {}
	for i, row in ipairs(rows) do
		local label, key = row[1], row[2]
		local gap = math.max(2, W - #label - #key)
		table.insert(text, { label, hl = "SnacksDashboardDesc" })
		table.insert(text, { string.rep(" ", gap), hl = "LumacodesMuted" })
		table.insert(text, { key .. (i < #rows and "\n" or ""), hl = "LumacodesMuted" })
	end
	return {
		pane = 2,
		padding = 1,
		text = text,
	}
end

return {
	enabled = true,
	width = W,
	pane_gap = 8,
	preset = {
		keys = {
			{ icon = "󰈞 ", key = "f", desc = "Find file", action = ":lua Snacks.picker.files()" },
			{ icon = "󰙅 ", key = "e", desc = "File tree", action = ":lua Snacks.explorer({ hidden = true })" },
			{ icon = "󰊄 ", key = "g", desc = "Live grep", action = ":lua Snacks.picker.grep()" },
			{ icon = "󱐋 ", key = "a", desc = "Luma AI", action = ":Agy" },
			{ icon = "󰋚 ", key = "r", desc = "Recent files", action = ":lua Snacks.picker.recent()" },
			{
				icon = "󰒓 ",
				key = "c",
				desc = "Configuration",
				action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })",
			},
			{ icon = "󰈆 ", key = "q", desc = "Quit", action = ":qa" },
		},
	},
	sections = {
		-- Left pane: calm typographic anchor + actions + environment line
		function()
			local v = vim.version()
			local ver = string.format("%d.%d.%d", v.major, v.minor, v.patch)
			local pad = string.rep(" ", W - 17 - #ver - 2)
			return {
				pane = 1,
				padding = 1,
				text = {
					{ "l u m a c o d e s", hl = "LumacodesHero" },
					{ pad, hl = "LumacodesMuted" },
					{ "● ", hl = "LumacodesAccent" },
					{ ver .. "\n", hl = "LumacodesMuted" },
					{ ".subha · github.com/Lumacodes\n", hl = "LumacodesMuted" },
					{ string.rep("─", W), hl = "LumacodesRule" },
				},
			}
		end,
		{ pane = 1, section = "keys", gap = 0, padding = 1 },
		function()
			local count = #vim.pack.get()
			local cwd_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
			if #cwd_name > 30 then
				cwd_name = "…" .. cwd_name:sub(-29)
			end
			local pkg = string.format("%d packages", count)
			return {
				pane = 1,
				padding = 1,
				text = {
					{ string.rep("─", W) .. "\n", hl = "LumacodesRule" },
					{ cwd_name, hl = "LumacodesMuted" },
					{ string.rep(" ", math.max(1, W - #cwd_name - #pkg)), hl = "LumacodesMuted" },
					{ pkg .. "\n", hl = "LumacodesMuted" },
					{ "icode, to survive", hl = "LumacodesMuted" },
				},
			}
		end,

		-- Right pane: workspace header aligned with left pane + recent files + key reference
		function()
			local cwd_short = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
			return {
				pane = 2,
				padding = 1,
				text = {
					{ "w o r k s p a c e", hl = "LumacodesHero" },
					{ string.rep(" ", math.max(1, W - 17 - #cwd_short)), hl = "LumacodesMuted" },
					{ cwd_short .. "\n", hl = "LumacodesMuted" },
					{ "Recent files & shortcuts\n", hl = "LumacodesMuted" },
					{ string.rep("─", W), hl = "LumacodesRule" },
				},
			}
		end,
		git_summary_section,
		{ pane = 2, section = "recent_files", limit = 5, padding = 1 },
		function()
			return {
				pane = 2,
				padding = 0,
				text = { { string.rep("─", W), hl = "LumacodesRule" } },
			}
		end,
		workflow_keys_section,
	},
}
