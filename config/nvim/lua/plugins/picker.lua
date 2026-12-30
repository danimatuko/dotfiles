return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    opts.picker.layout = vim.tbl_extend("force", opts.picker.layout or {}, {
      preset = "vscode",
    })

    table.insert(opts.dashboard.preset.keys, 3, {
      key = "p",
      desc = "Projects",
      icon = " ",
      action = "<Leader>fp",
    })
  end,
}
