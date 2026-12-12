--------------------------------------------------------------------------------
-- Core Plugins Specification Module
-- Purpose: Defines specifications for core editor integrations.
-- What goes here:
--  * LSP server configurations, Mason installers, and cmp autocompletion setups.
--  * Syntax editing utilities (like nvim-surround, rainbow-delimiters).
--  * Native Treesitter configs.
--------------------------------------------------------------------------------
return {

  -- Treesitter: `master` is archived/frozen and its markdown injection query
  -- crashes on Neovim 0.12 for ANY fenced code block with a language/info
  -- string (not just Obsidian tags like ```chart). `main` is the actively
  -- maintained rewrite that relies on Neovim core's built-in highlighting.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        -- Data science / academic
        "python", "r", "julia", "sql",
        -- Systems / scripting
        "c", "lua", "bash",
        -- Web (new work)
        "typescript", "tsx", "javascript", "jsdoc", "html", "css",
        -- Config / data formats
        "yaml", "json", "toml",
        -- Markup / docs
        "markdown", "markdown_inline", "vim", "vimdoc", "regex",
      })

      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },

  -- LSP Management (Mason / Mason-lspconfig / Lspconfig)
  { "williamboman/mason.nvim", config = true },
  { "williamboman/mason-lspconfig.nvim" },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- Advertise nvim-cmp's completion capabilities to every LSP server.
      -- ('*' applies to all configs enabled via vim.lsp.enable / mason-lspconfig.)
      vim.lsp.config("*", {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
      })
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = { "clangd", "pyright", "r_language_server", "marksman" },
        automatic_enable = true,
      })
    end
  },

  -- Snippet Engine (LuaSnip + Friendly Snippets)
  {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      -- Load VSCode-style snippets (like friendly-snippets)
      require("luasnip.loaders.from_vscode").lazy_load()
    end,
  },

  -- Autocompletions (nvim-cmp)
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require('cmp')
      cmp.setup({
        -- Popup opens automatically but with NOTHING selected; it is ignored
        -- until <Tab>/<S-Tab> moves into it. Only then does <CR> accept.
        preselect = cmp.PreselectMode.None,
        completion = {
          completeopt = "menu,menuone,noselect",
        },
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm({ select = false }), -- plain newline unless an item was tabbed to
          ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif require("luasnip").expand_or_locally_jumpable() then
              require("luasnip").expand_or_jump()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif require("luasnip").locally_jumpable(-1) then
              require("luasnip").jump(-1)
            else
              fallback()
            end
          end, { 'i', 's' }),
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp', keyword_length = 2 },
          { name = 'luasnip', keyword_length = 2 },
        }, {
          { name = 'buffer', keyword_length = 3 },
          { name = 'path' },
        })
      })
    end
  },

  -- Surround operators
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    config = function()
      require("nvim-surround").setup({})
    end
  },

  -- Rainbow Delimiters (Treesitter version)
  { "HiPhish/rainbow-delimiters.nvim" },
}
