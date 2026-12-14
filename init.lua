if vim.fn.has("persistent_undo") == 1 then
	local target_path = vim.fn.expand("~/.filter_nvim_minimal/undo")

	if vim.fn.isdirectory(target_path) == 0 then
		vim.fn.mkdir(target_path, "p")
	end

	vim.opt.undodir = target_path
	vim.opt.undofile = true
end

local o = vim.o

o.swapfile = false
o.relativenumber = true
o.number = true
o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.mouse = "a"
o.ignorecase = true
o.smartcase = true
o.cursorline = true
o.termguicolors = true
o.background = "dark"
o.signcolumn = "yes"
vim.opt.clipboard:append("unnamedplus")
o.splitright = true
o.splitbelow = true
o.completeopt = "menuone,noselect"
o.laststatus = 2

function _G.MinimalGitBranch()
	local branch = vim.b.gitsigns_head
	return branch and branch ~= "" and (" " .. branch) or ""
end

o.winborder = "rounded"

vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		-- Add a custom format function to show error codes
		format = function(diagnostic)
			local code = diagnostic.code and string.format("[%s]", diagnostic.code) or ""
			return string.format("%s %s", code, diagnostic.message)
		end,
	},
	underline = true,
	update_in_insert = true,
	float = {
		source = true, -- Or "if_many"
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = " ",
		},
	},
})

local function transparent_diagnostics()
	for _, severity in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
		local name = "DiagnosticVirtualText" .. severity
		local highlight = vim.api.nvim_get_hl(0, { name = name, link = false })
		highlight.bg = nil
		highlight.ctermbg = nil
		vim.api.nvim_set_hl(0, name, highlight)
	end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("minimal-diagnostic-colors", { clear = true }),
	callback = transparent_diagnostics,
})
transparent_diagnostics()

local map = vim.keymap.set

vim.g.mapleader = " "

map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })

map("n", "<leader>dq", function()
	vim.diagnostic.setqflist()
end, { desc = "Diagnostics to quickfix" })

local function diag_jump_and_open_float(count)
	return function()
		vim.diagnostic.jump({
			count = count,
			on_jump = function()
				vim.diagnostic.open_float()
			end,
		})
	end
end

map("n", "]d", diag_jump_and_open_float(1), { desc = "Next Diagnostic" })
map("n", "[d", diag_jump_and_open_float(-1), { desc = "Prev Diagnostic" })

local function gh(user_repo)
	return "https://github.com/" .. user_repo
end

vim.pack.add({
	{ src = gh("Mofiqul/dracula.nvim") },
	"https://github.com/nvim-lualine/lualine.nvim",
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	{ src = gh("neovim/nvim-lspconfig") },
	{ src = gh("echasnovski/mini.pairs") },
	{ src = gh("folke/snacks.nvim") },
	{ src = gh("folke/todo-comments.nvim") },
	{ src = gh("nvim-lua/plenary.nvim") },
	{ src = gh("folke/noice.nvim") },
	{ src = gh("folke/which-key.nvim") },
	{ src = gh("MunifTanjim/nui.nvim") },
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1") },
	{ src = gh("rafamadriz/friendly-snippets") },
	{ src = gh("sindrets/diffview.nvim") },
	{ src = gh("stevearc/conform.nvim") },
	{ src = gh("nvim-tree/nvim-web-devicons") },
	{ src = gh("MeanderingProgrammer/render-markdown.nvim") },
	{ src = gh("stevearc/oil.nvim") },
	{ src = gh("lewis6991/gitsigns.nvim") },
})

require("dracula").setup({
	transparent_bg = false, -- поставьте true, если хотите прозрачный фон под Alacritty
	italic_comment = true,
	overrides = function(colors)
		return {
			DiffAdd = { bg = "#253b2b", fg = "NONE" },
			DiffDelete = { bg = "#3c2329", fg = "NONE" },
			DiffChange = { bg = "#2a2c3c", fg = "NONE" },
			DiffText = { bg = "#3d4059", fg = "NONE", bold = true },

			DiffviewDiffAddAsDelete = { bg = "#3c2329", fg = "NONE" },
			DiffviewDiffDeleteDim = { fg = colors.comment },
			DiffviewFilePanelTitle = { fg = colors.purple, bold = true },
			DiffviewFilePanelCounter = { fg = colors.pink, bold = true },
			DiffviewFilePanelFileName = { fg = colors.fg },
			DiffviewFilePanelPath = { fg = colors.comment },
			DiffviewFilePanelInsertions = { fg = colors.green },
			DiffviewFilePanelDeletions = { fg = colors.red },
			DiffviewStatusAdded = { fg = colors.green },
			DiffviewStatusModified = { fg = colors.orange },
			DiffviewStatusDeleted = { fg = colors.red },
		}
	end,
})
vim.cmd.colorscheme("dracula")

require("lualine").setup({
	options = {
		theme = "dracula",
		icons_enabled = true,
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
		globalstatus = true,
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch", "diff", "diagnostics" },
		lualine_c = { "filename" },
		lualine_x = { "filetype" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})

require("render-markdown").setup({})

map("n", "<leader>tm", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle Markdown Rendering" })

require("blink.cmp").setup({
	cmdline = {
		enabled = true,
		keymap = {
			preset = "none",
			["<Up>"] = {
				function(cmp)
					if cmp.is_menu_visible() then
						return cmp.select_prev()
					end
				end,
				"fallback",
			},
			["<Down>"] = {
				function(cmp)
					if cmp.is_menu_visible() then
						return cmp.select_next()
					end
				end,
				"fallback",
			},
			["<Tab>"] = { "show", "select_next", "fallback" },
			["<S-Tab>"] = { "select_prev", "fallback" },
			["<C-y>"] = { "accept", "fallback" },
			["<C-e>"] = { "hide", "fallback" },
		},
		completion = {
			list = { selection = { preselect = false, auto_insert = true } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
		},
	},
	keymap = {
		preset = "none",
		["<Up>"] = { "select_prev", "fallback" },
		["<Down>"] = { "select_next", "fallback" },
		["<M-Esc>"] = { "show", "show_documentation", "hide_documentation" },
		["<CR>"] = { "accept", "fallback" },
		["<Tab>"] = { "snippet_forward", "select_next", "fallback" },
		["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
		["<C-e>"] = { "hide", "fallback" },
	},
	appearance = {
		nerd_font_variant = "mono",
	},
	completion = {
		menu = {
			border = "rounded",
			draw = {
				columns = {
					{ "label", "label_description", gap = 1 },
					{ "kind_icon", "kind", gap = 1 },
					{ "source_name" },
				},
			},
		},
		documentation = {
			auto_show = true,
			window = { border = "rounded" },
		},
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
	},
	fuzzy = { implementation = "prefer_rust_with_warning" },
})

local lsp_profile = vim.env.NVIM_LSP
if not lsp_profile or lsp_profile == "" then
	lsp_profile = "all"
end

local ts = require("nvim-treesitter")
local parsers = { "lua", "vim", "vimdoc", "markdown", "markdown_inline", "bash" }
local parser_profiles = {
	all = { "rust", "javascript", "typescript", "tsx", "regex" },
	rust = { "rust" },
	react = { "javascript", "typescript", "tsx", "regex" },
	none = {},
}
vim.list_extend(parsers, parser_profiles[lsp_profile] or {})
ts.install(parsers)

vim.treesitter.language.register("bash", "zsh")

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("minimal-treesitter", { clear = true }),
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
		if lang and pcall(vim.treesitter.start, args.buf, lang) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("minimal-lsp-attach", { clear = true }),
	callback = function(event)
		local lmap = function(keys, func, desc, mode)
			mode = mode or "n"
			vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end
		local lsp = vim.lsp

		lmap("gd", function()
			Snacks.picker.lsp_definitions()
		end, "[G]oto [D]efinition")
		lmap("grr", function()
			Snacks.picker.lsp_references()
		end, "[G]oto [R]eferences")
		lmap("gri", function()
			Snacks.picker.lsp_implementations()
		end, "[G]oto [I]mplementation")
		lmap("grt", function()
			Snacks.picker.lsp_type_definitions()
		end, "[G]oto Type [D]efinition")

		lmap("K", lsp.buf.hover, "Hover Documentation")
		lmap("<leader>cr", lsp.buf.rename, "Rename Symbol")
		lmap("<leader>ca", lsp.buf.code_action, "[C]ode [A]ction", { "n", "x" })
		lmap("gD", function()
			Snacks.picker.lsp_declarations()
		end, "[G]oto [D]eclaration")

		local client = lsp.get_client_by_id(event.data.client_id)

		if client and client:supports_method(lsp.protocol.Methods.textDocument_documentHighlight) then
			local group = vim.api.nvim_create_augroup("minimal-lsp-highlight-" .. event.buf, { clear = true })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				buffer = event.buf,
				group = group,
				callback = lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				buffer = event.buf,
				group = group,
				callback = lsp.buf.clear_references,
			})
			vim.api.nvim_create_autocmd("LspDetach", {
				buffer = event.buf,
				group = group,
				callback = function()
					vim.schedule(function()
						if not vim.api.nvim_buf_is_valid(event.buf) then
							return
						end
						for _, attached in ipairs(lsp.get_clients({ bufnr = event.buf })) do
							if attached:supports_method(lsp.protocol.Methods.textDocument_documentHighlight) then
								return
							end
						end
						vim.api.nvim_clear_autocmds({ group = group, buffer = event.buf })
						vim.api.nvim_buf_call(event.buf, lsp.buf.clear_references)
					end)
				end,
			})
		end

		if client and client:supports_method(lsp.protocol.Methods.textDocument_inlayHint) then
			lmap("<leader>th", function()
				lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
			end, "[T]oggle Inlay [H]ints")
		end
	end,
})

vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = { command = "clippy" },
			inlayHints = { enable = true, showParameterNames = true },
		},
	},
})

vim.lsp.config("eslint", {
	settings = {
		codeActionOnSave = { enable = true, mode = "all" },
		format = false,
	},
})

vim.lsp.config("vtsls", {
	settings = {
		typescript = {
			inlayHints = {
				parameterNames = { enabled = "all" },
				variableTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
			},
		},
		javascript = {
			inlayHints = {
				parameterNames = { enabled = "all" },
				variableTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
			},
		},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			completion = { callSnippet = "Replace" },
			diagnostics = { globals = { "vim" } },
			workspace = {
				library = vim.list_extend(
					{ vim.env.VIMRUNTIME .. "/lua" },
					vim.tbl_map(function(p)
						return p.path .. "/lua"
					end, vim.pack.get())
				),
				checkThirdParty = false,
			},
		},
	},
})

local lsp_profiles = {
	all = { "vtsls", "rust_analyzer", "lua_ls", "html", "cssls", "jsonls", "yamlls", "eslint" },
	rust = { "rust_analyzer" },
	react = { "vtsls", "eslint", "html", "cssls", "jsonls" },
	none = {},
}
local servers = lsp_profiles[lsp_profile]
if servers then
	if #servers > 0 then
		vim.lsp.enable(servers)
	end
else
	vim.notify(
		"Unknown NVIM_LSP profile: " .. lsp_profile .. ". Use all, rust, react or none. LSP disabled.",
		vim.log.levels.WARN
	)
end

require("snacks").setup({
	picker = {
		enabled = true,
		ui_select = true,
		formatters = {
			file = {
				filename_first = true,
			},
		},
		win = {
			input = {
				keys = {
					["<C-j>"] = { "list_down", mode = { "i", "n" } },
					["<C-k>"] = { "list_up", mode = { "i", "n" } },
				},
			},
		},
		sources = {
			files = {
				layout = { preset = "dropdown", preview = true },
			},
		},
	},
	input = { enabled = true },
	notifier = { enabled = true },
	indent = { enabled = true },
	scroll = { enabled = false },
	statuscolumn = { enabled = true },
})

map("n", "<leader>ff", function()
	Snacks.picker.files()
end, { desc = "Find Files" })
map("n", "<leader>fg", function()
	Snacks.picker.grep()
end, { desc = "Live Grep" })
map("n", "<leader>bb", function()
	Snacks.picker.buffers()
end, { desc = "Buffers" })
map("n", "<leader>fr", function()
	Snacks.picker.resume()
end, { desc = "Resume Last Picker" })
map("n", "<leader>sd", function()
	Snacks.picker.lsp_symbols()
end, { desc = "Document Symbols" })
map("n", "<leader>sw", function()
	Snacks.picker.lsp_workspace_symbols()
end, { desc = "Workspace Symbols" })
map("n", "<leader>bd", function()
	Snacks.bufdelete()
end, { desc = "Delete Buffer" })

require("todo-comments").setup({})

map("n", "<leader>dd", function()
	Snacks.picker.diagnostics()
end, { desc = "Project Diagnostics" })
map("n", "<leader>db", function()
	Snacks.picker.diagnostics_buffer()
end, { desc = "Buffer Diagnostics" })
map("n", "<leader>ft", function()
	Snacks.picker.todo_comments()
end, { desc = "Find TODO Comments" })

require("noice").setup({
	presets = {
		bottom_search = true,
		command_palette = true,
		lsp_doc_border = true,
	},
	lsp = {
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = true,
			["vim.lsp.util.stylize_markdown"] = true,
		},
	},
})

vim.o.timeoutlen = 500

require("which-key").setup({})
require("which-key").add({
	{ "<leader>f", group = "Files" },
	{ "<leader>b", group = "Buffers" },
	{ "<leader>g", group = "Git" },
	{ "<leader>d", group = "Diagnostics" },
	{ "<leader>c", group = "Code" },
	{ "<leader>s", group = "Symbols" },
	{ "<leader>t", group = "Toggles" },
	{ "<leader>h", group = "Hunks" },
})

require("mini.pairs").setup()

require("diffview").setup({
	enhanced_diff_hl = true,
	hooks = {
		diff_buf_win_enter = function()
			vim.opt_local.wrap = false
		end,
	},
	view = {
		merge_tool = {
			layout = "diff3_mixed",
		},
	},
	file_panel = {
		listing_style = "tree",
		tree_options = {
			flatten_dirs = true,
			folder_statuses = "only_folded",
		},
		win_config = {
			position = "left",
			width = 35,
		},
	},
})

map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Open Git Diff / Conflicts" })
map("n", "<leader>gc", "<cmd>DiffviewClose<cr>", { desc = "Close Git Diff" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory<cr>", { desc = "Git History" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", { desc = "Git File History" })

local function eslint_fix_all(bufnr)
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr, name = "eslint" })) do
		local response, err = client:request_sync("workspace/executeCommand", {
			command = "eslint.applyAllFixes",
			arguments = { {
				uri = vim.uri_from_bufnr(bufnr),
				version = vim.lsp.util.buf_versions[bufnr],
			} },
		}, 3000, bufnr)
		if not response or response.err then
			vim.notify(
				"ESLint fix-all failed: " .. vim.inspect(err or (response and response.err)),
				vim.log.levels.WARN
			)
		end
	end
end

require("conform").setup({
	formatters_by_ft = {
		typescript = { "prettier" },
		typescriptreact = { "prettier" },
		javascript = { "prettier" },
		javascriptreact = { "prettier" },
		lua = { "stylua" },
		rust = { "rustfmt", lsp_format = "fallback" },
		["_"] = { "trim_whitespace" },
	},
	default_format_opts = {
		lsp_format = "fallback",
	},
	format_on_save = function(bufnr)
		eslint_fix_all(bufnr)
		return { lsp_format = "fallback", timeout_ms = 3000 }
	end,
	notify_on_error = true,
})

map("n", "<leader>cf", function()
	eslint_fix_all(vim.api.nvim_get_current_buf())
	require("conform").format({ async = true })
end, { desc = "Format Buffer" })

require("oil").setup({
	default_file_explorer = true,
	columns = {
		"icon",
	},
	skip_confirm_for_simple_edits = true,
	view_options = {
		show_hidden = true,
		is_hidden_file = function(name, _)
			return vim.startswith(name, "..")
		end,
	},
	keymaps = {
		["g?"] = "actions.show_help",
		["<C-p>"] = "actions.preview",
		["<C-c>"] = "actions.close",
		["-"] = "actions.parent",
	},
})

map("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

vim.api.nvim_create_autocmd("User", {
	pattern = "OilActionsPost",
	callback = function(event)
		if event.data.err then
			return
		end
		local oil_util = require("oil.util")
		for _, action in ipairs(event.data.actions) do
			if action.type == "move" then
				local src_scheme, src_path = oil_util.parse_url(action.src_url)
				local dest_scheme, dest_path = oil_util.parse_url(action.dest_url)
				if src_scheme == "oil://" and dest_scheme == "oil://" then
					Snacks.rename.on_rename_file(
						require("oil.fs").posix_to_os_path(src_path),
						require("oil.fs").posix_to_os_path(dest_path)
					)
				end
			end
		end
	end,
})

require("gitsigns").setup({
	signs = {
		add = { text = "▎" },
		change = { text = "▎" },
		delete = { text = "" },
		topdelete = { text = "" },
		changedelete = { text = "▎" },
	},
	-- Включаем "GitLens" эффект (автор строки в конце)
	current_line_blame = true,
	current_line_blame_opts = {
		delay = 500,
		virt_text_pos = "eol",
	},
	on_attach = function(bufnr)
		local gs = package.loaded.gitsigns

		local function map(mode, l, r, opts)
			opts = opts or {}
			opts.buffer = bufnr
			vim.keymap.set(mode, l, r, opts)
		end

		-- Навигация: Прыгаем по изменениям (Hunks)
		map("n", "]h", gs.next_hunk, { desc = "Next Git Hunk" })
		map("n", "[h", gs.prev_hunk, { desc = "Prev Git Hunk" })

		-- Быстрые действия с куском кода прямо в файле
		map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview Hunk" })
		map("n", "<leader>hr", gs.reset_hunk, { desc = "Reset Hunk" })
		map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage Hunk" })

		-- Детальный Blame (всплывающее окно с инфой о коммите)
		map("n", "<leader>hb", function()
			gs.blame_line({ full = true })
		end, { desc = "Blame Line" })
	end,
})
