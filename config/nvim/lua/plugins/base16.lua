return {
  "RRethy/base16-nvim",
  lazy = false,
  config = function()
    local path = vim.env.NVIM_THEME_FILE
    if not path or path == "" then path = vim.fn.stdpath "config" .. "/theme.json" end

    local last
    local function refresh()
      local readable, lines = pcall(vim.fn.readfile, path)
      if not readable then return end
      local raw = table.concat(lines, "\n")
      if raw == last then return end
      local ok, colors = pcall(vim.json.decode, raw)
      if not ok or type(colors) ~= "table" then return end
      local palette = {}
      for i, name in ipairs {
        "background", "surfaceContainer", "surfaceContainerHighest", "outline",
        "overSurfaceVariant", "overSurface", "overSurface", "overSurface",
        "red", "tertiary", "yellow", "green", "cyan", "primary", "magenta", "error",
      } do
        local color = colors[name]
        if type(color) ~= "string" or not color:match "^#%x%x%x%x%x%x$" then return end
        palette[("base%02X"):format(i - 1)] = color
      end
      require("base16-colorscheme").setup(palette)
      last = raw
      -- Base16 updates highlights directly; let AstroUI refresh its picker highlights.
      vim.api.nvim_exec_autocmds("ColorScheme", { pattern = vim.g.colors_name, modeline = false })
    end
    vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained" }, { callback = refresh })
  end,
}
