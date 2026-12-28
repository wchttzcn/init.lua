return {
  "hmdfrds/focal.nvim",
  event = "VeryLazy",
  dependencies = {
    "3rd/image.nvim", -- needs ImageMagick; focal falls back to chafa without graphics
  },
  opts = {
    enabled = true,
  },
  init = function()
    -- Default CursorHold delay is 4000ms (4 seconds); lower it for instant previews
    vim.o.updatetime = 300

    -- herdr passes Kitty graphics through to Ghostty, but focal doesn't know
    -- TERM_PROGRAM=herdr and would rule image.nvim out.
    if vim.env.HERDR_ENV then
      local term = require("focal.terminal").detect()
      term.has_graphics, term.protocol, term.terminal = true, "kitty", "herdr"
    end
  end,
  config = function(_, opts)
    -- focal places the float for its maximum size, then shrinks it to the image
    -- without moving it, so in a right-hand split narrow images end up over the
    -- left one. Always reserve the maximum size and slide left instead of
    -- flipping sides: every image then opens at the same spot, near the cursor.
    local geo = require("focal.lib.geometry")
    local adaptive_position = geo.adaptive_position
    local border = 2
    geo.adaptive_position = function(width, height, anchor, col_offset, row_offset, cols, lines)
      local max = geo.max_available(cols, lines, 50, 50, 80, 40, border) -- focal's default limits
      width, height = math.max(width, max.width), math.max(height, max.height)
      local pos = adaptive_position(width, height + border, anchor, col_offset, row_offset, cols, lines)
      pos.col = math.max(0, math.min(anchor.screen_col + col_offset, cols - width - border))
      return pos
    end

    -- Opening the float ends Visual mode, so selecting several files in oil was
    -- impossible. No previews while selecting; they come back afterwards.
    local focal = require("focal")
    local oil = require("focal.sources.oil")
    focal.register_source({
      filetype = oil.filetype,
      get_path = function()
        if not vim.fn.mode():match("^[vV\22]") then
          return oil.get_path()
        end
      end,
    })
    vim.api.nvim_create_autocmd("ModeChanged", {
      group = vim.api.nvim_create_augroup("FocalVisual", { clear = true }),
      pattern = "*:[vV\22]*",
      callback = function()
        if vim.bo.filetype == oil.filetype then
          focal.hide()
        end
      end,
    })

    focal.setup(opts)
  end,
}
