-- Catppuccin Mocha with TokyoNight's color logic:
-- - keywords in pink italic (rendered with Victor Mono by kitty) instead of
--   catppuccin's flat mauve; the only italics in code, with markdown emphasis;
-- - tags red, attributes teal, strings green; types sapphire, properties
--   teal, parameters yellow (where catppuccin uses blue, yellow, yellow,
--   lavender and maroon);
-- - peach current line number, like the prompt's accents.
--
-- Set as LazyVim's colorscheme as `catppuccin-mocha`, not `catppuccin`:
-- Neovim 0.12+ ships its own static colors/catppuccin.vim, which wins over
-- this plugin and ignores the settings below. TokyoNight stays installed:
-- `:colorscheme tokyonight` to compare.
--
-- custom_highlights are deep-merged into catppuccin's own definitions, so an
-- empty `style` can't remove a style: drop italics through `styles` instead,
-- or list the styles to keep.
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavour = "mocha",
      styles = {
        comments = {},
        miscs = {}, -- tag attributes, modules, bash builtins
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

          -- Tags (HTML, JSX components and builtins).
          ["@tag"] = { fg = colors.red },
          ["@tag.builtin"] = { fg = colors.red },
          ["@tag.attribute"] = { fg = colors.teal },
          ["@tag.delimiter"] = { fg = colors.overlay2 },

          -- Types, properties, parameters.
          Type = { fg = colors.sapphire },
          ["@type.builtin"] = { fg = colors.blue },
          ["@property"] = { fg = colors.teal },
          ["@variable.member"] = { fg = colors.teal },
          ["@variable.parameter"] = { fg = colors.yellow },

          -- URLs: keep the underline, drop the italic.
          ["@string.special.url"] = { fg = colors.blue, style = { "underline" } },
          ["@markup.link.url"] = { fg = colors.blue, style = { "underline" } },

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
