-- Catppuccin Mocha, tuned to match the rest of the setup:
-- - keywords in pink italic (rendered with Victor Mono by kitty) instead of
--   catppuccin's flat mauve;
-- - no italic comments;
-- - peach current line number, like the prompt's accents.
--
-- Set as LazyVim's colorscheme as `catppuccin-mocha`, not `catppuccin`:
-- Neovim 0.12+ ships its own static colors/catppuccin.vim, which wins over
-- this plugin and ignores the settings below. TokyoNight stays installed:
-- `:colorscheme tokyonight` to compare.
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavour = "mocha",
      styles = {
        comments = {},
      },
      custom_highlights = function(colors)
        local keyword = { fg = colors.pink, style = { "italic" } }
        return {
          -- Every @keyword.* capture links to one of these, or is set directly.
          Keyword = keyword,
          Conditional = keyword,
          Repeat = keyword,
          Exception = keyword,
          Include = keyword,
          ["@keyword.function"] = keyword,
          ["@keyword.operator"] = keyword,
          ["@keyword.return"] = keyword,
          ["@keyword.export"] = keyword,
          CursorLineNr = { fg = colors.peach, style = { "bold" } },
        }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin-mocha" },
  },
}
