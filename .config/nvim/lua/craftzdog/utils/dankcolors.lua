-- Reads live DMS/Matugen colors from ~/.config/ghostty/themes/dankcolors
-- Falls back cleanly to Solarized Osaka vivid when dankcolors is absent (e.g. macOS).
local M = {}

local fallback = {
	bg = "#001419",
	fg = "#c2cdcd",
	hero = "#f4eeda",
	accent = "#34c5b9",
	accent2 = "#5aaefa",
	green = "#a2bb00",
	yellow = "#dba500",
	red = "#ff6c6a",
	border = "#063540",
	selection = "#063540",
	muted = "#7b99a2",
	dim = "#586e75",
	surface = "#00232c",
	is_dank = false,
}

local function hex_blend(a, b, t)
	local function parse(h)
		h = h:gsub("#", "")
		return tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
	end
	local ar, ag, ab = parse(a)
	local br, bg, bb = parse(b)
	return string.format(
		"#%02x%02x%02x",
		math.floor(ar + (br - ar) * t + 0.5),
		math.floor(ag + (bg - ag) * t + 0.5),
		math.floor(ab + (bb - ab) * t + 0.5)
	)
end

function M.load()
	local path = vim.fn.expand("~/.config/ghostty/themes/dankcolors")
	local f = io.open(path, "r")
	if not f then
		return vim.deepcopy(fallback)
	end
	local raw = {}
	for line in f:lines() do
		local k, v = line:match("^%s*([%w%-]+)%s*=%s*(#%x%x%x%x%x%x)")
		if k and v then
			raw[k] = v:lower()
		end
		local pi, pv = line:match("^%s*palette%s*=%s*(%d+)%s*=%s*(#%x%x%x%x%x%x)")
		if pi and pv then
			raw["p" .. pi] = pv:lower()
		end
	end
	f:close()
	if not (raw.background and raw.foreground) then
		return vim.deepcopy(fallback)
	end
	local bg = raw.background
	local fg = raw.foreground
	local sel = raw["selection-background"] or raw.p5 or "#375952"
	local accent = raw["cursor-color"] or raw.p6 or "#a9cec5"
	local muted = hex_blend(bg, raw.p7 or fg, 0.58)
	local dim = hex_blend(bg, fg, 0.42)
	local border = hex_blend(bg, sel, 0.72)
	local surface = hex_blend(bg, sel, 0.34)
	return {
		bg = bg,
		fg = raw.p7 or fg,
		hero = raw.p15 or fg,
		accent = accent,
		accent2 = raw.p4 or "#99c3b9",
		green = raw.p2 or "#2dd18b",
		yellow = raw.p1 or "#c4a84a",
		red = raw.p1 or "#fa746f",
		border = border,
		selection = sel,
		muted = muted,
		dim = dim,
		surface = surface,
		is_dank = true,
	}
end

function M.lualine_theme()
	local c = M.load()
	if not c.is_dank then
		return "auto"
	end
	return {
		normal = {
			a = { fg = c.bg, bg = c.accent, gui = "bold" },
			b = { fg = c.fg, bg = c.surface },
			c = { fg = c.muted, bg = "NONE" },
		},
		insert = {
			a = { fg = c.bg, bg = c.green, gui = "bold" },
			b = { fg = c.fg, bg = c.surface },
			c = { fg = c.muted, bg = "NONE" },
		},
		visual = {
			a = { fg = c.bg, bg = c.yellow, gui = "bold" },
			b = { fg = c.fg, bg = c.surface },
			c = { fg = c.muted, bg = "NONE" },
		},
		replace = {
			a = { fg = c.bg, bg = c.red, gui = "bold" },
			b = { fg = c.fg, bg = c.surface },
			c = { fg = c.muted, bg = "NONE" },
		},
		command = {
			a = { fg = c.bg, bg = c.accent2, gui = "bold" },
			b = { fg = c.fg, bg = c.surface },
			c = { fg = c.muted, bg = "NONE" },
		},
		inactive = {
			a = { fg = c.dim, bg = "NONE" },
			b = { fg = c.dim, bg = "NONE" },
			c = { fg = c.dim, bg = "NONE" },
		},
	}
end

return M
