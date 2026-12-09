-- Jai via Jacket: jailsp (diagnostics, hover, completion, semantic tokens), jaifmt, vim syntax.
-- Toolchain comes from Homebrew (`jacket`, `jailsp` on PATH), so no download, no Mason.
return {
	{
		"matteopolak/jacket.nvim",
		ft = "jai",
		init = function()
			vim.filetype.add({ extension = { jai = "jai" } })
		end,
		opts = {
			toolchain = { auto_download = "never" },
			format_on_save = true,
		},
	},
}
