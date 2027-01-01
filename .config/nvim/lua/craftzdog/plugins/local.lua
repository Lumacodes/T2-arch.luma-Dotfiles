-- Native Neovim 80/20 Cursor-style Agentic Workflow: Luma AI (ACP), Ollama & Copilot
-- Crisp 20%-width Solarized Osaka UI + Live Typing Animation + `--` Quick Minimize

vim.pack.add({
	{ src = "https://github.com/nvim-lua/plenary.nvim" },
	{ src = "https://github.com/olimorris/codecompanion.nvim" },
	{ src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
})

local agy_bin = vim.fn.exepath("agy")
if agy_bin == "" then
	agy_bin = vim.fn.expand("~/.local/bin/agy")
end
local rtk_bin = vim.fn.exepath("rtk")
if rtk_bin == "" then
	rtk_bin = vim.fn.expand("~/.local/bin/rtk")
end
local Nexus = require("craftzdog.nexus")
Nexus.setup()

vim.opt.autoread = true
vim.opt.mouse = "a"

-- High-contrast, quiet Solarized Osaka palette tuned for 80/20 sidebars
local agy_win_ns = vim.api.nvim_create_namespace("AgyChatWinHL")

local function apply_agy_highlights()
	local set = vim.api.nvim_set_hl
	local c = require("craftzdog.utils.dankcolors").load()
	-- Transparent glassmorphic surfaces when paired with Ghostty/DMS dankcolors
	local panel_bg = c.is_dank and "NONE" or c.bg
	local fold_bg = c.surface
	set(0, "AgyPanelNormal", { bg = panel_bg, fg = c.fg })
	set(0, "AgyPanelNC", { bg = panel_bg, fg = c.muted })
	set(0, "AgyCursorLine", { bg = c.surface })
	set(0, "AgyInputNormal", { bg = panel_bg, fg = c.hero })
	set(0, "AgyWinSep", { bg = "NONE", fg = c.border })
	set(0, "AgyWinBar", { bg = "NONE", fg = c.fg })
	set(0, "AgyWinBarNC", { bg = "NONE", fg = c.dim })
	set(0, "AgyFolded", { bg = fold_bg, fg = c.muted, italic = true })
	set(0, "AgyReasoningText", { fg = c.dim, italic = true })
	-- Quiet winbar typography (floating directly on frosted glass)
	set(0, "AgyTitle", { bg = "NONE", fg = c.hero, bold = true })
	set(0, "AgyMeta", { bg = "NONE", fg = c.dim })
	set(0, "AgyDotReady", { bg = "NONE", fg = c.green })
	set(0, "AgyDotThink", { bg = "NONE", fg = c.accent2 })
	set(0, "AgyDotWrite", { bg = "NONE", fg = c.yellow })
	set(0, "AgyInputTitle", { bg = "NONE", fg = c.accent, bold = true })
	set(0, "AgyInputMeta", { bg = "NONE", fg = c.dim })
	-- Live typing glow in code buffer
	set(0, "AgyTypingLine", { bg = c.surface })
	set(0, "AgyTypingChar", { bg = c.accent, fg = c.bg, bold = true })
	-- Harmonized CodeCompanion chat elements (zero jarring blue-teal seam)
	set(0, "CodeCompanionChatHeader", { fg = c.accent, bold = true })
	set(0, "CodeCompanionChatSeparator", { fg = c.border })
	set(0, "CodeCompanionChatTool", { fg = c.muted })
	set(0, "CodeCompanionChatToolPending", { fg = c.dim })
	set(0, "CodeCompanionChatToolInProgress", { fg = c.accent2 })
	set(0, "CodeCompanionChatToolSuccessIcon", { fg = c.green })
	set(0, "CodeCompanionChatToolFailureIcon", { fg = c.red })
	set(0, "CodeCompanionChatContext", { fg = c.muted, italic = true })
	set(0, "CodeCompanionChatContextIcon", { fg = c.accent })
	set(0, "CodeCompanionChatFold", { bg = fold_bg, fg = c.muted, italic = true })
	set(0, "CodeCompanionChatInfo", { fg = c.dim })
	-- Seamless glass borders & surfaces across Neovim
	set(0, "WinSeparator", { bg = "NONE", fg = c.border })
	set(0, "NormalFloat", { bg = "NONE", fg = c.fg })
	set(0, "FloatBorder", { bg = "NONE", fg = c.border })
	set(0, "FloatTitle", { bg = "NONE", fg = c.accent, bold = true })
	set(0, "Pmenu", { bg = c.surface, fg = c.fg })
	set(0, "PmenuSel", { bg = c.selection, fg = c.hero, bold = true })
	set(0, "StatusLine", { bg = "NONE", fg = c.muted })
	set(0, "StatusLineNC", { bg = "NONE", fg = c.dim })
	set(0, "WinBar", { bg = "NONE", fg = c.fg })
	set(0, "WinBarNC", { bg = "NONE", fg = c.dim })
	set(0, "TabLine", { bg = "NONE", fg = c.dim })
	set(0, "TabLineFill", { bg = "NONE" })
	set(0, "TabLineSel", { bg = c.surface, fg = c.hero, bold = true })
	set(0, "CursorLine", { bg = c.surface })
	set(0, "Visual", { bg = c.selection })

	-- Window-local highlight overrides exclusively for the :agy chat sidebar
	-- (kills screaming #fb724a orange headings, olive #2c3300 inline code, and blue-gray #7b99a2 comments)
	set(agy_win_ns, "Normal", { bg = panel_bg, fg = c.fg })
	set(agy_win_ns, "NormalNC", { bg = panel_bg, fg = c.muted })
	set(agy_win_ns, "EndOfBuffer", { bg = panel_bg, fg = panel_bg })
	set(agy_win_ns, "SignColumn", { bg = panel_bg })
	set(agy_win_ns, "FoldColumn", { bg = panel_bg })
	set(agy_win_ns, "Folded", { bg = fold_bg, fg = c.muted, italic = true })
	set(agy_win_ns, "WinSeparator", { bg = "NONE", fg = c.border })
	set(agy_win_ns, "WinBar", { bg = "NONE", fg = c.fg })
	set(agy_win_ns, "WinBarNC", { bg = "NONE", fg = c.dim })
	set(agy_win_ns, "StatusLine", { bg = "NONE", fg = c.muted })
	set(agy_win_ns, "StatusLineNC", { bg = "NONE", fg = c.dim })
	set(agy_win_ns, "Comment", { fg = c.dim, italic = true })
	set(agy_win_ns, "NonText", { fg = c.border })
	set(agy_win_ns, "Special", { fg = c.accent2 })
	set(agy_win_ns, "Title", { fg = c.accent, bold = true })
	set(agy_win_ns, "CodeCompanionVirtualText", { fg = c.dim, italic = true })
	set(agy_win_ns, "@markup.heading.markdown", { fg = c.accent, bold = true })
	set(agy_win_ns, "@markup.heading.1.markdown", { fg = c.hero, bold = true })
	set(agy_win_ns, "@markup.heading.2.markdown", { fg = c.accent, bold = true })
	set(agy_win_ns, "@markup.heading.3.markdown", { fg = c.accent2, bold = true })
	set(agy_win_ns, "@markup.heading.4.markdown", { fg = c.muted, bold = true })
	set(agy_win_ns, "@markup.raw.markdown_inline", { bg = c.surface, fg = c.hero })
	set(agy_win_ns, "@markup.raw.block.markdown", { fg = c.fg })
	set(agy_win_ns, "@markup.list.markdown", { fg = c.accent })
	set(agy_win_ns, "@markup.link.markdown_inline", { fg = c.accent2, underline = true })
	set(agy_win_ns, "@markup.link.url.markdown_inline", { fg = c.dim })
	set(agy_win_ns, "@markup.quote.markdown", { fg = c.muted, italic = true })
	set(agy_win_ns, "@markup.strong", { fg = c.hero, bold = true })
	set(agy_win_ns, "@markup.italic", { fg = c.fg, italic = true })
	set(agy_win_ns, "@punctuation.special.markdown", { fg = c.dim })
end

apply_agy_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("AgyHighlights", { clear = true }),
	callback = apply_agy_highlights,
})

-- Live RPC hook called by ghostty-harmonize whenever the wallpaper changes
_G.LumaReloadColors = function()
	apply_agy_highlights()
	pcall(function()
		local dc = require("craftzdog.utils.dankcolors")
		require("lualine").setup({ options = { theme = dc.lualine_theme() } })
		require("lualine").refresh()
	end)
	pcall(vim.cmd, "redraw!")
end

-- Clean markdown rendering for regular .md files (keep codecompanion native so narrow sidebars stay crisp)
require("render-markdown").setup({
	file_types = { "markdown" },
})

local function safe_dir(dir)
	if dir and dir ~= "" and vim.fn.isdirectory(dir) == 1 then
		return dir
	end
	local cwd = vim.fn.getcwd()
	if vim.fn.isdirectory(cwd) == 1 then
		return cwd
	end
	return vim.env.HOME
end

local function resolve_project_dir(buf)
	buf = buf or vim.api.nvim_get_current_buf()
	local name = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype == "" and name ~= "" then
		local dir = vim.fn.fnamemodify(name, ":p:h")
		if vim.fn.isdirectory(dir) == 1 then
			return vim.fs.root(name, { ".git", "package.json", "pyproject.toml", "Cargo.toml", "go.mod" }) or dir
		end
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local b = vim.api.nvim_win_get_buf(win)
		local n = vim.api.nvim_buf_get_name(b)
		if vim.bo[b].buftype == "" and n ~= "" then
			local dir = vim.fn.fnamemodify(n, ":p:h")
			if vim.fn.isdirectory(dir) == 1 then
				return vim.fs.root(n, { ".git", "package.json", "pyproject.toml", "Cargo.toml", "go.mod" }) or dir
			end
		end
	end
	return safe_dir(vim.fn.getcwd())
end

local active_project_dir = nil
local is_thinking = false
local is_typing = false
local reasoning_open = false

local Persona = require("craftzdog.luma.persona")

local function build_luma_system_prompt()
	return Persona.build_prompt(Nexus)
end

local primed_chats = {}

local function prime_luma_persona(chat)
	if not (chat and chat.bufnr and not primed_chats[chat.bufnr]) then
		return
	end
	if not (chat.adapter and chat.adapter.type == "acp") then
		return
	end
	primed_chats[chat.bufnr] = true
	-- CodeCompanion's ACP build_messages filters out role="system", so send Luma's
	-- persona + Nexus context once as a hidden user bootstrap message on turn 1.
	chat:add_message({
		role = "user",
		content = "[Session persona & workspace instructions — adopt silently for this entire conversation; do not mention, quote, or acknowledge this block.]\n\n"
			.. build_luma_system_prompt(),
	}, {
		visible = false,
		_meta = { tag = "luma_persona", sent = false },
	})
end

require("codecompanion").setup({
	interactions = {
		opts = {
			-- local.lua manages live disk reload + typing animation; avoid duplicate fs watcher
			watcher = {
				enabled = false,
			},
		},
		chat = {
			adapter = "antigravity",
			roles = {
				llm = "Luma AI",
				user = "You",
			},
			opts = {
				system_prompt = build_luma_system_prompt,
			},
		},
		inline = {
			adapter = "ollama",
		},
		cmd = {
			adapter = "ollama",
		},
	},
	adapters = {
		acp = {
			antigravity = function()
				local dir = active_project_dir or resolve_project_dir()
				return require("codecompanion.adapters").extend("gemini_cli", {
					name = "antigravity",
					formatted_name = "Luma AI",
					commands = {
						default = { agy_bin, "acp", "--add-dir", dir },
					},
					env = {},
					defaults = {
						auth_method = "oauth-personal",
					},
				})
			end,
		},
		http = {
			ollama = function()
				return require("codecompanion.adapters").extend("ollama", {
					env = {
						url = "http://127.0.0.1:11434",
					},
					schema = {
						model = {
							default = "r2k-kolkata-2b:latest",
						},
					},
				})
			end,
		},
	},
	prompt_library = {
		["Architect & Plan"] = {
			interaction = "chat",
			description = "Design cleanest architecture & plan before editing",
			opts = { alias = "architect", adapter = { name = "antigravity" } },
			prompts = {
				{
					role = "user",
					content = "#{buffer} Analyze this file/repo, identify edge cases, and outline a concise plan before editing.",
				},
			},
		},
		["Simplify and refactor"] = {
			interaction = "chat",
			description = "Simplify code without changing behavior",
			opts = { alias = "simplify", adapter = { name = "antigravity" } },
			prompts = {
				{
					role = "user",
					content = "#{buffer} Simplify and refactor using code-simplification: shallow nesting, zero duplication, preserve behavior. Edit directly.",
				},
			},
		},
		["UI polish"] = {
			interaction = "chat",
			description = "Apply frontend-ui-engineering, taste-skill and unslop",
			opts = { alias = "uipolish", adapter = { name = "antigravity" } },
			prompts = {
				{
					role = "user",
					content = "#{buffer} Upgrade this UI with frontend-ui-engineering, taste-skill, and unslop for crisp spacing, contrast, and craft.",
				},
			},
		},
		["Audit & Definition of Done"] = {
			interaction = "chat",
			description = "Audit bugs, security, edge cases & fix issues",
			opts = { alias = "audit", adapter = { name = "antigravity" } },
			prompts = {
				{
					role = "user",
					content = "#{buffer} Audit for bugs, security risks, and edge cases (definition-of-done) and fix real issues directly.",
				},
			},
		},
		["Fix Diagnostics"] = {
			interaction = "chat",
			description = "Fix all LSP errors & warnings in current file",
			opts = { alias = "fixdiag", adapter = { name = "antigravity" } },
			prompts = {
				{
					role = "user",
					content = "#{buffer} Fix all LSP errors and warnings in this file directly.",
				},
			},
		},
		["Generate Tests"] = {
			interaction = "chat",
			description = "Write focused unit & edge-case tests",
			opts = { alias = "tests", adapter = { name = "antigravity" } },
			prompts = {
				{
					role = "user",
					content = "#{buffer} Write thorough unit and edge-case tests matching this project's test runner.",
				},
			},
		},
	},
	display = {
		chat = {
			icons = {
				sync_all = "󰪴 ",
				sync_diff = " ",
				chat_fold = " ",
				tool_pending = " ",
				tool_in_progress = " ",
				tool_failure = " ",
				tool_success = " ",
			},
			window = {
				layout = "vertical",
				position = "right",
				width = 0.26,
				border = "none",
				opts = {
					number = false,
					relativenumber = false,
					cursorline = false,
					signcolumn = "yes:1",
					statuscolumn = "",
					foldcolumn = "0",
					foldenable = true,
					foldmethod = "manual",
					conceallevel = 2,
					concealcursor = "n",
					breakindent = true,
					linebreak = true,
					wrap = true,
					fillchars = "eob: ,fold: ",
					winhighlight = "Normal:AgyPanelNormal,NormalNC:AgyPanelNC,EndOfBuffer:AgyPanelNormal,SignColumn:AgyPanelNormal,FoldColumn:AgyPanelNormal,Folded:AgyFolded,WinSeparator:AgyWinSep,StatusLine:AgyPanelNormal,StatusLineNC:AgyPanelNormal,WinBar:AgyWinBar,WinBarNC:AgyWinBarNC,CursorLine:AgyCursorLine",
				},
			},
			input = {
				layout = "split",
				height = 4,
			},
			title = {
				position = "winbar",
			},
			intro_message = "Go on, then. What are we fixing?",
			separator = "─",
			show_header_separator = false,
			fold_context = true,
			fold_reasoning = true,
			show_reasoning = true,
			show_settings = false,
			show_token_count = false,
			stream_interval = 33,
		},
	},
})

-- Animated winbar spinner + Cursor-style live typing animation in open code buffers
local agy_timer = nil
local spinner_timer = nil
local spinner_idx = 1
local spinner_frames = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
local known_mtimes = {}
local active_animations = {}
local typing_ns = vim.api.nvim_create_namespace("AgyTypingGlow")

local reasoning_ns = vim.api.nvim_create_namespace("AgyReasoningStyle")
local reasoning_timer = nil
local linked_file_label = nil
local update_chat_winbar

local function stop_spinner_timer()
	if spinner_timer then
		spinner_timer:stop()
		spinner_timer:close()
		spinner_timer = nil
	end
end

local function start_spinner_timer()
	if spinner_timer then
		return
	end
	spinner_timer = vim.uv.new_timer()
	spinner_timer:start(
		100,
		100,
		vim.schedule_wrap(function()
			if not (is_thinking or is_typing) then
				stop_spinner_timer()
				return
			end
			spinner_idx = (spinner_idx % #spinner_frames) + 1
			update_chat_winbar()
		end)
	)
end

update_chat_winbar = function()
	local cc = require("codecompanion")
	local chat = cc.last_chat()
	if not (chat and chat.ui and chat.ui.winnr and vim.api.nvim_win_is_valid(chat.ui.winnr)) then
		return
	end
	local status
	if is_typing then
		status = "%#AgyDotWrite#" .. spinner_frames[spinner_idx] .. "%*%#AgyMeta# writing%*"
	elseif is_thinking then
		status = "%#AgyDotThink#" .. spinner_frames[spinner_idx] .. "%*%#AgyMeta# thinking%*"
	else
		status = "%#AgyDotReady#●%*%#AgyMeta# ready%*"
	end
	local think_label = reasoning_open and "think:on" or "think:off"
	vim.wo[chat.ui.winnr].winbar =
		string.format("%%#AgyTitle#  Luma AI%%*%%#AgyMeta# · %%*%s%%=%%#AgyMeta#%s  Alt-m %%*", status, think_label)
	if chat.ui.input and chat.ui.input.winnr and vim.api.nvim_win_is_valid(chat.ui.input.winnr) then
		local ctx = linked_file_label and (linked_file_label .. " · ") or ""
		vim.wo[chat.ui.input.winnr].winbar =
			string.format("%%#AgyInputTitle#  Ask her out…%%*%%=%%#AgyInputMeta#%s<C-s> send %%*", ctx)
	end
end

local function style_reasoning_blocks(buf)
	if not (buf and vim.api.nvim_buf_is_valid(buf)) then
		return
	end
	vim.api.nvim_buf_clear_namespace(buf, reasoning_ns, 0, -1)
	local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	local in_reasoning = false
	local first_role = true
	for i, line in ipairs(lines) do
		local row = i - 1
		if line:match("^##%s+You%s*─*$") or line:match("^##%s+Lumacodes%s*─*$") then
			in_reasoning = false
			vim.api.nvim_buf_set_extmark(buf, reasoning_ns, row, 0, {
				end_row = row,
				end_col = #line,
				conceal = "",
				virt_text = { { "You", "AgyTitle" } },
				virt_text_pos = "overlay",
				virt_lines = not first_role and { { { string.rep("─", 28), "CodeCompanionChatSeparator" } } } or nil,
				virt_lines_above = true,
				priority = 220,
			})
			first_role = false
		elseif line:match("^##%s+Luma AI%s*─*$") or line:match("^##%s+Antigravity%s*─*$") then
			in_reasoning = false
			vim.api.nvim_buf_set_extmark(buf, reasoning_ns, row, 0, {
				end_row = row,
				end_col = #line,
				conceal = "",
				virt_text = { { "Luma AI", "CodeCompanionChatHeader" } },
				virt_text_pos = "overlay",
				virt_lines = not first_role and { { { string.rep("─", 28), "CodeCompanionChatSeparator" } } } or nil,
				virt_lines_above = true,
				priority = 220,
			})
			first_role = false
		elseif line:match("^###%s+Reasoning") then
			in_reasoning = true
			vim.api.nvim_buf_set_extmark(buf, reasoning_ns, row, 0, {
				end_row = row,
				end_col = #line,
				conceal = "",
				virt_text = { { "▸ Thinking", "CodeCompanionChatInfo" } },
				virt_text_pos = "overlay",
				priority = 220,
			})
		elseif line:match("^###%s+Response") then
			in_reasoning = false
			vim.api.nvim_buf_set_extmark(buf, reasoning_ns, row, 0, {
				end_row = row,
				end_col = #line,
				conceal = "",
				virt_text = { { "Response", "CodeCompanionChatHeader" } },
				virt_text_pos = "overlay",
				priority = 220,
			})
		elseif in_reasoning and (line:match("^##%s+") or line:match("^###%s+") or line:match("^─+$")) then
			in_reasoning = false
		elseif in_reasoning then
			vim.api.nvim_buf_set_extmark(buf, reasoning_ns, row, 0, {
				end_row = row,
				end_col = #line,
				hl_group = "AgyReasoningText",
				priority = 200,
			})
		end
	end
end

local apply_reasoning_fold_state

local function schedule_style_reasoning(buf)
	if reasoning_timer then
		reasoning_timer:stop()
		reasoning_timer:close()
		reasoning_timer = nil
	end
	reasoning_timer = vim.uv.new_timer()
	reasoning_timer:start(
		120,
		0,
		vim.schedule_wrap(function()
			if reasoning_timer then
				reasoning_timer:stop()
				reasoning_timer:close()
				reasoning_timer = nil
			end
			style_reasoning_blocks(buf)
			if not reasoning_open then
				local chat = require("codecompanion").last_chat()
				if chat and chat.bufnr == buf then
					apply_reasoning_fold_state(chat)
				end
			end
		end)
	)
end

apply_reasoning_fold_state = function(chat)
	if not (chat and chat.bufnr and vim.api.nvim_buf_is_valid(chat.bufnr)) then
		return
	end
	local win = chat.ui and chat.ui.winnr
	if not (win and vim.api.nvim_win_is_valid(win)) then
		return
	end
	local lines = vim.api.nvim_buf_get_lines(chat.bufnr, 0, -1, false)
	local start_row = nil
	local ranges = {}
	for i, line in ipairs(lines) do
		if line:match("^###%s+Reasoning") then
			start_row = i
		elseif start_row and (line:match("^##%s+") or line:match("^###%s+") or line:match("^─+$")) then
			if i - 1 >= start_row then
				table.insert(ranges, { start_row, i - 1 })
			end
			start_row = nil
		end
	end
	if start_row and #lines >= start_row then
		table.insert(ranges, { start_row, #lines })
	end
	vim.api.nvim_win_call(win, function()
		if reasoning_open then
			for _, r in ipairs(ranges) do
				pcall(vim.cmd, string.format("silent! %d,%dfoldopen!", r[1], r[2]))
			end
		else
			for _, r in ipairs(ranges) do
				if chat.ui and chat.ui.folds then
					chat.ui.folds:recreate(chat.bufnr, r[1] - 1, r[2] - 1, {
						type = "reasoning",
						content = "  ▸ Thinking (gr to expand)",
					})
				end
			end
		end
	end)
end

local function toggle_reasoning()
	reasoning_open = not reasoning_open
	local cc_cfg = require("codecompanion.config")
	cc_cfg.display.chat.fold_reasoning = not reasoning_open
	local chat = require("codecompanion").last_chat()
	if chat then
		apply_reasoning_fold_state(chat)
		style_reasoning_blocks(chat.bufnr)
		update_chat_winbar()
	end
	vim.notify("Luma AI reasoning: " .. (reasoning_open and "visible" or "folded"), vim.log.levels.INFO)
end

local AGY_WINHL = "Normal:AgyPanelNormal,NormalNC:AgyPanelNC,EndOfBuffer:AgyPanelNormal,SignColumn:AgyPanelNormal,FoldColumn:AgyPanelNormal,Folded:AgyFolded,WinSeparator:AgyWinSep,StatusLine:AgyPanelNormal,StatusLineNC:AgyPanelNormal,WinBar:AgyWinBar,WinBarNC:AgyWinBarNC,CursorLine:AgyCursorLine"

local function apply_panel_win_style(win)
	if not (win and vim.api.nvim_win_is_valid(win)) then
		return
	end
	vim.wo[win].signcolumn = "yes:1"
	vim.wo[win].statuscolumn = ""
	vim.wo[win].fillchars = "eob: ,fold: "
	vim.wo[win].cursorline = false
	vim.wo[win].conceallevel = 2
	vim.wo[win].concealcursor = "nc"
	vim.wo[win].winhighlight = AGY_WINHL
	vim.api.nvim_win_set_hl_ns(win, agy_win_ns)
end

local function setup_chat_ui()
	update_chat_winbar()
	local chat = require("codecompanion").last_chat()
	if chat and chat.ui then
		apply_panel_win_style(chat.ui.winnr)
		if chat.ui.input then
			apply_panel_win_style(chat.ui.input.winnr)
		end
	end
	if chat and chat.bufnr then
		style_reasoning_blocks(chat.bufnr)
		if not reasoning_open then
			apply_reasoning_fold_state(chat)
		end
	end
end

local function cancel_animation(buf)
	local anim = active_animations[buf]
	if anim then
		anim:stop()
		anim:close()
		active_animations[buf] = nil
	end
	if vim.api.nvim_buf_is_valid(buf) then
		vim.api.nvim_buf_clear_namespace(buf, typing_ns, 0, -1)
	end
	is_typing = next(active_animations) ~= nil
	if not is_thinking and not is_typing then
		stop_spinner_timer()
	end
end

local function animate_buffer_edit(buf, new_lines, target_mtime)
	cancel_animation(buf)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	local old_lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	if vim.deep_equal(old_lines, new_lines) then
		known_mtimes[buf] = target_mtime
		return
	end

	local prefix = 0
	while prefix < #old_lines and prefix < #new_lines and old_lines[prefix + 1] == new_lines[prefix + 1] do
		prefix = prefix + 1
	end
	local old_end, new_end = #old_lines, #new_lines
	while old_end > prefix and new_end > prefix and old_lines[old_end] == new_lines[new_end] do
		old_end = old_end - 1
		new_end = new_end - 1
	end

	local changed_lines = {}
	for i = prefix + 1, new_end do
		table.insert(changed_lines, new_lines[i])
	end

	if #changed_lines == 0 or #changed_lines > 120 then
		vim.api.nvim_buf_call(buf, function()
			local view = vim.fn.winsaveview()
			vim.cmd("silent! edit!")
			vim.fn.winrestview(view)
		end)
		known_mtimes[buf] = target_mtime
		return
	end

	local was_modifiable = vim.bo[buf].modifiable
	vim.bo[buf].modifiable = true
	local blanks = {}
	for _ = 1, #changed_lines do
		table.insert(blanks, "")
	end
	vim.api.nvim_buf_set_lines(buf, prefix, old_end, false, blanks)

	is_typing = true
	start_spinner_timer()
	local line_idx = 1
	local char_idx = 0
	local step_chars = math.max(2, math.ceil(#table.concat(changed_lines) / 90))
	local timer = vim.uv.new_timer()
	active_animations[buf] = timer

	timer:start(
		14,
		14,
		vim.schedule_wrap(function()
			if not vim.api.nvim_buf_is_valid(buf) then
				cancel_animation(buf)
				return
			end
			local target_line = changed_lines[line_idx]
			if not target_line then
				cancel_animation(buf)
				vim.bo[buf].modifiable = was_modifiable
				vim.api.nvim_buf_call(buf, function()
					local view = vim.fn.winsaveview()
					vim.cmd("silent! edit!")
					vim.fn.winrestview(view)
				end)
				known_mtimes[buf] = target_mtime
				update_chat_winbar()
				return
			end

			char_idx = math.min(#target_line, char_idx + step_chars)
			local cur_row = prefix + line_idx - 1
			vim.api.nvim_buf_set_lines(buf, cur_row, cur_row + 1, false, { target_line:sub(1, char_idx) })

			vim.api.nvim_buf_clear_namespace(buf, typing_ns, 0, -1)
			vim.api.nvim_buf_set_extmark(buf, typing_ns, cur_row, 0, {
				line_hl_group = "AgyTypingLine",
				end_col = char_idx,
				hl_group = "AgyTypingChar",
			})

			for _, w in ipairs(vim.fn.win_findbuf(buf)) do
				if vim.api.nvim_win_is_valid(w) then
					pcall(vim.api.nvim_win_set_cursor, w, { cur_row + 1, char_idx })
				end
			end

			if char_idx >= #target_line then
				line_idx = line_idx + 1
				char_idx = 0
			end
		end)
	)
end

local function reload_open_buffers()
	local m = vim.fn.mode()
	local lead = m:sub(1, 1)
	if lead == "i" or lead == "R" or lead == "c" then
		return
	end
	local seen = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_is_valid(win) then
			local buf = vim.api.nvim_win_get_buf(win)
			if
				not seen[buf]
				and vim.api.nvim_buf_is_loaded(buf)
				and vim.bo[buf].buftype == ""
				and not vim.bo[buf].modified
				and not active_animations[buf]
			then
				seen[buf] = true
				local name = vim.api.nvim_buf_get_name(buf)
				if name ~= "" then
					local stat = vim.uv.fs_stat(name)
					local mtime = stat and (stat.mtime.sec * 1e9 + stat.mtime.nsec) or 0
					if known_mtimes[buf] and mtime > 0 and mtime ~= known_mtimes[buf] then
						local ok, disk_lines = pcall(vim.fn.readfile, name)
						if ok and disk_lines then
							animate_buffer_edit(buf, disk_lines, mtime)
						end
					elseif mtime > 0 and not known_mtimes[buf] then
						known_mtimes[buf] = mtime
					end
				end
			end
		end
	end
end

local function stop_agy_timers()
	if agy_timer then
		agy_timer:stop()
		agy_timer:close()
		agy_timer = nil
	end
	if reasoning_timer then
		reasoning_timer:stop()
		reasoning_timer:close()
		reasoning_timer = nil
	end
	stop_spinner_timer()
	for buf, _ in pairs(active_animations) do
		cancel_animation(buf)
	end
	known_mtimes = {}
	is_thinking = false
	is_typing = false
end

local function start_agy_timers()
	if not agy_timer then
		agy_timer = vim.uv.new_timer()
		agy_timer:start(500, 500, vim.schedule_wrap(reload_open_buffers))
	end
	if is_thinking or is_typing then
		start_spinner_timer()
	end
end

local function resize_win(winnr, delta)
	if winnr and vim.api.nvim_win_is_valid(winnr) then
		local cur = vim.api.nvim_win_get_width(winnr)
		vim.api.nvim_win_set_width(winnr, math.max(22, cur + delta))
	end
end

local cc_group = vim.api.nvim_create_augroup("AgyNativeWorkflow", { clear = true })

local function bind_chat_keys(buf)
	if not (buf and vim.api.nvim_buf_is_valid(buf)) then
		return
	end
	vim.keymap.set("n", "<CR>", function()
		local chat = require("codecompanion").last_chat()
		if chat then
			chat:submit()
		end
	end, { buffer = buf, desc = "Send message to Luma AI" })
	vim.keymap.set("n", "gr", toggle_reasoning, { buffer = buf, nowait = true, desc = "Toggle model reasoning" })
	vim.keymap.set("n", "<M-Left>", function()
		resize_win(vim.api.nvim_get_current_win(), 5)
	end, { buffer = buf, desc = "Widen Luma AI window" })
	vim.keymap.set("n", "<M-Right>", function()
		resize_win(vim.api.nvim_get_current_win(), -5)
	end, { buffer = buf, desc = "Narrow Luma AI window" })
end

vim.api.nvim_create_autocmd("User", {
	group = cc_group,
	pattern = "CodeCompanionChatCreated",
	callback = function(ev)
		start_agy_timers()
		local buf = ev.data and ev.data.bufnr
		if not (buf and vim.api.nvim_buf_is_valid(buf)) then
			return
		end
		vim.schedule(function()
			local chat = require("codecompanion").last_chat()
			if chat then
				prime_luma_persona(chat)
				if chat.ui and chat.ui.input and chat.ui.input.bufnr then
					bind_chat_keys(chat.ui.input.bufnr)
				end
			end
			setup_chat_ui()
		end)
		bind_chat_keys(buf)
		vim.api.nvim_create_autocmd("TextChanged", {
			buffer = buf,
			callback = function()
				if is_thinking then
					schedule_style_reasoning(buf)
				end
			end,
		})
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = cc_group,
	pattern = { "CodeCompanionChatTitle", "CodeCompanionChatOpened" },
	callback = function(ev)
		if ev.match == "CodeCompanionChatOpened" then
			start_agy_timers()
		end
		vim.schedule(setup_chat_ui)
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = cc_group,
	pattern = "CodeCompanionChatSubmitted",
	callback = function()
		is_thinking = true
		start_spinner_timer()
		vim.schedule(setup_chat_ui)
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = cc_group,
	pattern = "CodeCompanionRequestFinished",
	callback = function()
		is_thinking = false
		if not is_typing then
			stop_spinner_timer()
		end
		vim.schedule(function()
			reload_open_buffers()
			pcall(Nexus.sync_buffer)
			setup_chat_ui()
		end)
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = cc_group,
	pattern = "CodeCompanionChatHidden",
	callback = function()
		stop_agy_timers()
	end,
})

vim.api.nvim_create_autocmd("User", {
	group = cc_group,
	pattern = "CodeCompanionChatClosed",
	callback = function(ev)
		if ev.data and ev.data.bufnr then
			primed_chats[ev.data.bufnr] = nil
		end
		local cc = require("codecompanion")
		if not cc.last_chat() then
			active_project_dir = nil
			linked_file_label = nil
			stop_agy_timers()
		end
	end,
})

-- Pause background timers immediately if the user closes the chat window with :q
vim.api.nvim_create_autocmd("WinClosed", {
	group = cc_group,
	callback = function(ev)
		local win = tonumber(ev.match)
		if not win or not vim.api.nvim_win_is_valid(win) then
			return
		end
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].filetype == "codecompanion" then
			vim.schedule(function()
				local chat = require("codecompanion").last_chat()
				if not (chat and chat.ui and chat.ui:is_visible()) then
					stop_agy_timers()
				end
			end)
		end
	end,
})

-- Close auxiliary sidebars automatically for cohesive 1x :q exits
local sidebar_fts = {
	codecompanion = true,
	codecompanion_chat_input = true,
	snacks_layout_box = true,
	snacks_picker_list = true,
	snacks_picker_input = true,
	snacks_terminal = true,
	snacks_dashboard = true,
	trouble = true,
	qf = true,
	help = true,
}
local closing_sidebars = false

local function is_aux_buf(buf)
	if not (buf and vim.api.nvim_buf_is_valid(buf)) then
		return true
	end
	local ft = vim.bo[buf].filetype
	if sidebar_fts[ft] then
		return true
	end
	-- Treat empty, unmodified [No Name] buffers as auxiliary so :q never strands you on a blank screen
	if vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) == "" and not vim.bo[buf].modified then
		return true
	end
	return false
end

vim.api.nvim_create_autocmd("QuitPre", {
	group = cc_group,
	callback = function()
		if closing_sidebars then
			return
		end
		local cur_win = vim.api.nvim_get_current_win()
		local cur_buf = vim.api.nvim_win_get_buf(cur_win)
		local cur_ft = vim.bo[cur_buf].filetype
		local cur_in_explorer = cur_ft == "snacks_picker_list" or cur_ft == "snacks_picker_input"
		if vim.bo[cur_buf].modified or (vim.fn.win_gettype(cur_win) ~= "" and not cur_in_explorer) then
			return
		end

		local cur_aux = is_aux_buf(cur_buf)
		local other_editor_wins = 0
		local aux_wins = {}
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if win ~= cur_win and vim.api.nvim_win_is_valid(win) then
				local cfg = vim.api.nvim_win_get_config(win)
				local buf = vim.api.nvim_win_get_buf(win)
				if cfg.relative == "" then
					if is_aux_buf(buf) then
						table.insert(aux_wins, win)
					else
						other_editor_wins = other_editor_wins + 1
					end
				end
			end
		end

		-- If no other real editor window remains, tear down every auxiliary pane in one clean :q
		local is_primary_panel = (not cur_aux)
			or cur_ft == "codecompanion"
			or cur_ft == "codecompanion_chat_input"
			or cur_ft == "snacks_picker_list"
			or cur_ft == "snacks_picker_input"
			or cur_ft == "snacks_layout_box"
			or cur_ft == "snacks_dashboard"
		if not is_primary_panel or other_editor_wins > 0 or #aux_wins == 0 then
			return
		end

		closing_sidebars = true
		stop_agy_timers()
		if cur_in_explorer then
			vim.schedule(function()
				closing_sidebars = false
				pcall(vim.cmd, "confirm qa")
			end)
			return
		end
		local ok_picker, picker_mod = pcall(require, "snacks.picker")
		if ok_picker and picker_mod.get then
			for _, p in ipairs(picker_mod.get({ source = "explorer" }) or {}) do
				pcall(function()
					p:close()
				end)
			end
		end
		for _, win in ipairs(aux_wins) do
			if vim.api.nvim_win_is_valid(win) then
				pcall(vim.api.nvim_win_close, win, true)
			end
		end
		closing_sidebars = false
	end,
})

local function ensure_current_file_saved()
	local buf = vim.api.nvim_get_current_buf()
	local name = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype == "" and name ~= "" then
		if vim.bo[buf].modified or vim.fn.filereadable(name) == 0 then
			vim.cmd("silent! write")
		end
		return name
	end
	return nil
end

local Snacks = require("snacks")

-- Selective ACP permissions: auto-allow safe edits/reads, always ask before deleting files
do
	local ok_perm, Permissions = pcall(require, "codecompanion.interactions.chat.acp.permissions")
	if ok_perm and Permissions and Permissions.push then
		local function is_delete_request(tool_call)
			if type(tool_call) ~= "table" then
				return false
			end
			if tool_call.kind == "delete" then
				return true
			end
			local name = tostring(tool_call.name or ""):lower()
			if name:find("delete", 1, true) or name:find("remove", 1, true) or name:find("unlink", 1, true) then
				return true
			end
			local raw = tool_call.rawInput or tool_call.args or {}
			local cmd = tostring(type(raw) == "table" and (raw.CommandLine or raw.command or "") or "")
			local text = (tostring(tool_call.title or "") .. " " .. cmd):lower()
			return text:match("%f[%w]rm%f[%W]") ~= nil
				or text:match("%f[%w]rmdir%f[%W]") ~= nil
				or text:match("%f[%w]unlink%f[%W]") ~= nil
				or text:match("git%s+rm") ~= nil
				or text:match("git%s+clean") ~= nil
				or text:match("%-delete") ~= nil
		end

		local function find_option(options, want_kind, fallback_id)
			for _, opt in ipairs(options or {}) do
				if opt.kind == want_kind or opt.optionId == fallback_id then
					return opt.optionId
				end
			end
			return nil
		end

		local orig_push = Permissions.push
		Permissions.push = function(self, req)
			if not req then
				return
			end
			if is_delete_request(req.tool_call) then
				local label = tostring((req.tool_call and req.tool_call.title) or "Delete file(s)")
				local allow_id = find_option(req.options, "allow_once", "allow")
				local deny_id = find_option(req.options, "reject_once", "deny")
				vim.schedule(function()
					vim.ui.select({ "Deny", "Allow" }, {
						prompt = "Confirm delete: " .. label,
					}, function(choice)
						if choice == "Allow" and allow_id then
							req.respond(allow_id, false)
						elseif deny_id then
							req.respond(deny_id, false)
						else
							req.respond(nil, true)
						end
					end)
				end)
				return
			end
			local allow_id = find_option(req.options, "allow_once", "allow")
			if allow_id then
				req.respond(allow_id, false)
				return
			end
			return orig_push(self, req)
		end
	end
end

-- Guard Snacks.explorer against deleted/moved directories on BufEnter
do
	local ok_actions, explorer_actions = pcall(require, "snacks.explorer.actions")
	if ok_actions and explorer_actions and explorer_actions.update then
		local orig_update = explorer_actions.update
		explorer_actions.update = function(picker, opts)
			local cwd = picker and picker.cwd and picker:cwd()
			if cwd and vim.fn.isdirectory(cwd) ~= 1 then
				pcall(function()
					picker:close()
				end)
				return
			end
			return pcall(orig_update, picker, opts)
		end
	end
end

-- Avoid E211 error popups if an open file's folder was deleted/renamed externally
vim.api.nvim_create_autocmd("FileChangedShell", {
	group = cc_group,
	callback = function(ev)
		local name = vim.api.nvim_buf_get_name(ev.buf)
		if name ~= "" and vim.fn.filereadable(name) == 0 then
			vim.v.fcs_choice = ""
			known_mtimes[ev.buf] = nil
		end
	end,
})

local function link_current_file_to_chat(chat, src_buf, file_path, focus_insert)
	if not (chat and chat.bufnr and vim.api.nvim_buf_is_valid(chat.bufnr)) then
		return
	end
	prime_luma_persona(chat)
	if src_buf and file_path and vim.api.nvim_buf_is_valid(src_buf) then
		linked_file_label = vim.fn.fnamemodify(file_path, ":t")
		-- Attach buffer silently via CodeCompanion's native context API (no raw `#{buffer}` text in prompt)
		pcall(function()
			local BufferCmd = require("codecompanion.interactions.shared.slash_commands.buffer")
			local cmd = BufferCmd.new({ Chat = chat, config = {}, context = {} })
			cmd:output({ bufnr = src_buf, path = file_path }, { silent = true, visible = false })
		end)
	end
	vim.schedule(function()
		update_chat_winbar()
		if focus_insert then
			local target_buf = (chat.ui and chat.ui.input and chat.ui.input.bufnr) or chat.bufnr
			local target_win = target_buf and vim.fn.win_findbuf(target_buf)[1]
			if target_win and vim.api.nvim_win_is_valid(target_win) then
				vim.api.nvim_set_current_win(target_win)
				local last = vim.api.nvim_buf_line_count(target_buf)
				vim.api.nvim_win_set_cursor(target_win, { last, 999 })
				vim.cmd("startinsert!")
			end
		end
	end)
end

local function agy_command(opts)
	local arg = vim.trim(opts.args or "")
	local cc = require("codecompanion")
	local chat = cc.last_chat()

	if arg == "" then
		local src_buf = vim.api.nvim_get_current_buf()
		local file_path = ensure_current_file_saved()
		if not chat then
			active_project_dir = resolve_project_dir()
			vim.cmd("silent! cd " .. vim.fn.fnameescape(active_project_dir))
			chat = cc.chat({ adapter = "antigravity" })
			link_current_file_to_chat(chat, src_buf, file_path, true)
		else
			cc.toggle()
			vim.schedule(function()
				if chat.ui and chat.ui:is_visible() then
					start_agy_timers()
					setup_chat_ui()
				else
					stop_agy_timers()
				end
			end)
		end
	elseif arg == "m" then
		if chat and chat.ui and chat.ui:is_visible() then
			chat.ui:hide()
		end
	elseif arg == "mm" then
		if chat and chat.ui then
			chat.ui:open()
			vim.schedule(setup_chat_ui)
		else
			agy_command({ args = "" })
		end
	elseif arg == "q" then
		if chat then
			chat:close()
		end
		active_project_dir = nil
		stop_agy_timers()
	elseif arg == "+" then
		if chat and chat.ui and chat.ui:is_visible() then
			resize_win(chat.ui.winnr, 10)
		end
	elseif arg == "-" then
		if chat and chat.ui and chat.ui:is_visible() then
			resize_win(chat.ui.winnr, -10)
		end
	elseif arg:match("^w%s+%d+$") then
		local w = tonumber(arg:match("%d+"))
		if chat and chat.ui and chat.ui:is_visible() and w then
			vim.api.nvim_win_set_width(chat.ui.winnr, math.max(22, w))
		end
	elseif arg == "r" then
		toggle_reasoning()
	elseif arg == "new" then
		if chat then
			chat:close()
		end
		active_project_dir = nil
		stop_agy_timers()
		agy_command({ args = "" })
	elseif arg == "tui" then
		local dir = resolve_project_dir()
		Snacks.terminal.toggle(agy_bin, {
			cwd = dir,
			win = { position = "right", width = 0.26 },
		})
		start_agy_timers()
	else
		vim.notify("Usage: :agy [m|mm|r|new|q|+|-|w <cols>|tui]", vim.log.levels.WARN)
	end
end

vim.api.nvim_create_user_command("Agy", agy_command, {
	nargs = "*",
	complete = function()
		return { "m", "mm", "r", "new", "q", "+", "-", "tui" }
	end,
	desc = "Native Luma AI in Neovim (:agy, m, mm, r, new, q, +, -, tui)",
})
vim.cmd([[cnoreabbrev <expr> agy (getcmdtype() == ':' && getcmdline() =~# '^agy\>') ? 'Agy' : 'agy']])

-- Keymaps
local map = vim.keymap.set
map("n", "<M-m>", function()
	local cc = require("codecompanion")
	local chat = cc.last_chat()
	if chat and chat.ui and chat.ui:is_visible() then
		chat.ui:hide()
	elseif chat and chat.ui then
		chat.ui:open()
		vim.schedule(setup_chat_ui)
	else
		agy_command({ args = "" })
	end
end, { desc = "Minimize / Restore Luma AI" })
map("n", "<leader>af", function()
	local src_buf = vim.api.nvim_get_current_buf()
	local file_path = ensure_current_file_saved()
	if not file_path then
		vim.notify("Open a saved file first to link it to Luma AI", vim.log.levels.WARN)
		return
	end
	local cc = require("codecompanion")
	local chat = cc.last_chat()
	if not chat then
		agy_command({ args = "" })
		return
	end
	link_current_file_to_chat(chat, src_buf, file_path, false)
	vim.notify("Linked " .. vim.fn.fnamemodify(file_path, ":t") .. " to Luma AI", vim.log.levels.INFO)
end, { desc = "Link current file to Luma AI" })
map("n", "<leader>e", function()
	Snacks.explorer({ hidden = true, ignored = false })
end, { desc = "File Explorer Sidebar (LazyVim style)" })
map("n", "<leader>E", function()
	Snacks.explorer({ cwd = resolve_project_dir(), hidden = true, ignored = false })
end, { desc = "File Explorer Sidebar (Project Root)" })
map("n", "<leader>aa", "<cmd>Agy<cr>", { desc = "Toggle Luma AI (native)" })
map("v", "<leader>aa", "<cmd>CodeCompanionChat Add<cr>", { desc = "Send selection to Luma AI chat" })
map("n", "<leader>am", "<cmd>Agy m<cr>", { desc = "Minimize Luma AI" })
map("n", "<leader>aM", "<cmd>Agy mm<cr>", { desc = "Restore Luma AI" })
map("n", "<leader>aq", "<cmd>Agy q<cr>", { desc = "Close Luma AI" })
map("n", "<leader>ar", "<cmd>Agy r<cr>", { desc = "Toggle Luma AI reasoning" })
map("n", "<leader>an", "<cmd>Agy new<cr>", { desc = "New isolated Luma AI chat for file" })
map("n", "<leader>nx", "<cmd>Nexus<cr>", { desc = "Open NEXUS Context Inspector" })
map("n", "<leader>ns", "<cmd>Nexus sync<cr>", { desc = "Sync NEXUS project & file memory" })
map("n", "<leader>nc", "<cmd>Nexus checkpoint<cr>", { desc = "Save NEXUS continuity checkpoint" })
map({ "n", "v" }, "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", { desc = "AI Chat Toggle (Luma AI)" })
map("n", "<leader>ao", "<cmd>CodeCompanionChat adapter=ollama<cr>", { desc = "AI Chat (Ollama local)" })
map("n", "<leader>ap", "<cmd>CodeCompanionChat adapter=copilot<cr>", { desc = "AI Chat (Copilot)" })
map({ "n", "v" }, "<leader>ak", "<cmd>CodeCompanionActions<cr>", { desc = "AI Army / Actions Palette" })
map({ "n", "v" }, "<leader>ai", ":CodeCompanion ", { desc = "AI Inline Prompt (Live)" })
map({ "n", "v" }, "<C-k>", ":CodeCompanion ", { desc = "Cursor-style Inline AI Edit" })
map("v", "ga", "<cmd>CodeCompanionChat Add<cr>", { desc = "Add selection to AI Chat" })
map("n", "<leader>at", function()
	Snacks.terminal(vim.fn.shellescape(rtk_bin) .. " gain; read -p 'Press Enter to close...'", {
		win = { position = "float", width = 0.7, height = 0.6, border = "rounded" },
	})
end, { desc = "RTK Token Savings" })

-- Built-in code runner & toggleable terminal (no Alt-Tab needed)
local function run_in_bottom_term(cmd, cwd)
	Snacks.terminal(cmd, {
		cwd = cwd or resolve_project_dir(),
		win = { position = "bottom", height = 0.28 },
		interactive = false,
	})
end

local function find_python(dir)
	local venv_py = dir .. "/.venv/bin/python"
	if vim.fn.executable(venv_py) == 1 then
		return venv_py
	end
	return "python3"
end

local function run_current_file()
	local buf = vim.api.nvim_get_current_buf()
	local name = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype ~= "" or name == "" then
		vim.notify("Open a file first to run it", vim.log.levels.WARN)
		return
	end
	vim.cmd("silent! write")
	local dir = resolve_project_dir(buf)
	local ft = vim.bo[buf].filetype
	local file = vim.fn.shellescape(name)
	local runners = {
		python = find_python(dir) .. " " .. file,
		javascript = "node " .. file,
		typescript = "npx tsx " .. file,
		sh = "sh " .. file,
		zsh = "zsh " .. file,
		bash = "bash " .. file,
		go = "go run " .. file,
		rust = "cargo run",
		lua = "nvim -l " .. file,
	}
	local cmd = runners[ft]
	if not cmd then
		vim.ui.input({ prompt = "Run command: " }, function(input)
			if input and vim.trim(input) ~= "" then
				run_in_bottom_term(input, dir)
			end
		end)
		return
	end
	run_in_bottom_term(cmd .. "; echo ''; read -n 1 -s -r -p 'Press any key to close...'", dir)
end

local function run_npm_script()
	local dir = resolve_project_dir()
	local pkg_path = dir .. "/package.json"
	if vim.fn.filereadable(pkg_path) == 0 then
		vim.ui.input({ prompt = "npm command (in " .. vim.fn.fnamemodify(dir, ":t") .. "): npm " }, function(input)
			if input and vim.trim(input) ~= "" then
				run_in_bottom_term("npm " .. input .. "; echo ''; read -n 1 -s -r -p 'Press any key to close...'", dir)
			end
		end)
		return
	end
	local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg_path), "\n"))
	local scripts = ok and data and data.scripts or {}
	local names = vim.tbl_keys(scripts)
	table.sort(names)
	if #names == 0 then
		vim.notify("No scripts found in package.json", vim.log.levels.WARN)
		return
	end
	vim.ui.select(names, {
		prompt = "Run npm script:",
		format_item = function(item)
			return item .. "  (" .. scripts[item] .. ")"
		end,
	}, function(choice)
		if choice then
			run_in_bottom_term("npm run " .. choice .. "; echo ''; read -n 1 -s -r -p 'Press any key to close...'", dir)
		end
	end)
end

map("n", "<leader>rr", run_current_file, { desc = "Run current file (.py, .js, .ts, .go, .rs)" })
map("n", "<leader>rn", run_npm_script, { desc = "Run npm script from package.json" })
map({ "n", "t" }, "<C-\\>", function()
	Snacks.terminal.toggle(nil, {
		cwd = resolve_project_dir(),
		win = { position = "bottom", height = 0.30 },
	})
end, { desc = "Toggle terminal split" })
map("n", "<leader>tt", function()
	Snacks.terminal.toggle(nil, {
		cwd = resolve_project_dir(),
		win = { position = "bottom", height = 0.30 },
	})
end, { desc = "Toggle terminal split" })
