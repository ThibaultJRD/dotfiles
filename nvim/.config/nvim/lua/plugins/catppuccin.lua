-- Catppuccin Mocha with TokyoNight's color logic:
-- - keywords in pink italic (rendered with Victor Mono by kitty) instead of
--   catppuccin's flat mauve; the only italics, with markdown emphasis (the
--   UI too: diagnostics, tabs, notifications are upright);
-- - tags red, attributes teal, strings yellow (catppuccin's green was too
--   close to teal); types sapphire, properties teal, parameters mauve (where
--   catppuccin uses blue, yellow, green, yellow, lavender and maroon);
-- - peach current line number, like the prompt's accents.
--
-- Set as LazyVim's colorscheme as `catppuccin-mocha`, not `catppuccin`:
-- Neovim 0.12+ ships its own static colors/catppuccin.vim, which wins over
-- this plugin and ignores the settings below. TokyoNight stays installed:
-- `:colorscheme tokyonight` to compare.
--
-- custom_highlights are deep-merged into catppuccin's own definitions; a
-- `style` list replaces the default one, so `style = {}` drops its italic.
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
      -- Diagnostics (end-of-line messages and signs) are italic by default.
      lsp_styles = {
        virtual_text = { errors = {}, hints = {}, warnings = {}, information = {}, ok = {} },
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

          -- Strings, including href/src values in HTML.
          String = { fg = colors.yellow },
          ["@string.special.url.html"] = { fg = colors.yellow },

          -- Types, constructors, properties, modules. Constructors and modules
          -- were yellow, like strings now: sapphire and sky, as TokyoNight.
          Type = { fg = colors.sapphire },
          ["@type.builtin"] = { fg = colors.blue },
          ["@constructor"] = { fg = colors.sapphire },
          ["@module"] = { fg = colors.sky },
          ["@property"] = { fg = colors.teal },
          ["@variable.member"] = { fg = colors.teal },

          -- Parameters: mauve, free since keywords went pink.
          ["@variable.parameter"] = { fg = colors.mauve },

          -- URLs: keep the underline, drop the italic.
          ["@string.special.url"] = { fg = colors.blue, style = { "underline" } },
          ["@markup.link.url"] = { fg = colors.blue, style = { "underline" } },

          CursorLineNr = { fg = colors.peach, style = { "bold" } },

          -- UI text catppuccin italicizes: command-line errors,
          -- notification titles, dashboard footer.
          ErrorMsg = { style = { "bold" } },
          NoiceCmdlineIcon = { style = {} },
          SnacksDashboardFooter = { style = {} },
          SnacksNotifierTitleError = { style = {} },
          SnacksNotifierTitleWarn = { style = {} },
          SnacksNotifierTitleInfo = { style = {} },
          SnacksNotifierTitleDebug = { style = {} },
          SnacksNotifierTitleTrace = { style = {} },
        }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin-mocha" },
  },
  {
    -- Tabs: the current buffer is bold italic by default. Runs after
    -- LazyVim's own catppuccin hook, which sets the same highlights.
    "akinsho/bufferline.nvim",
    optional = true,
    opts = function(_, opts)
      if (vim.g.colors_name or ""):find("catppuccin") then
        opts.highlights = require("catppuccin.special.bufferline").get_theme({ styles = { "bold" } })
      end
    end,
  },
}
