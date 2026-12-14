local function use_treesitter_for_completion_docs()
  local open_docs = require("cmp.view.docs_view").open
  local preview_util = setmetatable({
    stylize_markdown = function(buf, lines)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.treesitter.start(buf, "markdown")
    end,
  }, { __index = vim.lsp.util })

  -- Scope the replacement to nvim-cmp's docs popup until upstream adopts Tree-sitter.
  local preview_vim = setmetatable({
    lsp = setmetatable({ util = preview_util }, { __index = vim.lsp }),
  }, { __index = vim })
  setfenv(open_docs, setmetatable({ vim = preview_vim }, { __index = getfenv(open_docs) }))
end

return {
  "hrsh7th/nvim-cmp",
  event = "InsertEnter",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "L3MON4D3/LuaSnip",
    "saadparwaiz1/cmp_luasnip",
    "rafamadriz/friendly-snippets",
  },
  config = function()
    local cmp = require("cmp")
    local snippets = require("luasnip")
    use_treesitter_for_completion_docs()
    require("luasnip.loaders.from_vscode").lazy_load()

    cmp.setup({
      preselect = cmp.PreselectMode.None,
      snippet = {
        expand = function(args)
          snippets.lsp_expand(args.body)
        end,
      },
      window = {
        completion = cmp.config.window.bordered(),
        documentation = cmp.config.window.bordered(),
      },
      mapping = require("keymaps").completion(cmp, snippets),
      sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "luasnip" },
        { name = "path" },
      }, { { name = "buffer" } }),
    })
  end,
}
