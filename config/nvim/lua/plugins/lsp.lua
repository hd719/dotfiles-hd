-- tabout reports nothing about whether it moved, so compare the cursor. Standing
-- still means there was no pair to jump out of and blink should carry on down the
-- chain to a real indent. See the tabout spec in `lua/plugins/editing.lua`.
local function tabout(direction)
  if vim.fn.mode() ~= "i" then
    return false
  end

  local ok, plugin = pcall(require, "tabout")
  if not ok then
    return false
  end

  local before = vim.api.nvim_win_get_cursor(0)
  if direction == "forward" then
    plugin.tabout()
  else
    plugin.taboutBack()
  end
  local after = vim.api.nvim_win_get_cursor(0)

  if after[1] == before[1] and after[2] == before[2] then
    return false
  end

  -- blink binds these keys as expressions, and Neovim restores the cursor once
  -- one returns, which would undo the jump. Hand the move back as keys so it
  -- lands after the mapping finishes.
  return vim.api.nvim_replace_termcodes(
    ("<Cmd>lua vim.api.nvim_win_set_cursor(0, { %d, %d })<CR>"):format(after[1], after[2]),
    true,
    false,
    true
  )
end

return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    lazy = false,
    dependencies = {
      "rafamadriz/friendly-snippets",
    },
    opts = {
      keymap = {
        preset = "enter",
        ["<C-Space>"] = false,
        ["<Tab>"] = {
          "snippet_forward",
          function()
            return tabout("forward")
          end,
          "fallback",
        },
        ["<S-Tab>"] = {
          "snippet_backward",
          function()
            return tabout("backward")
          end,
          "fallback",
        },
      },
      cmdline = {
        keymap = {
          preset = "cmdline",
          ["<C-Space>"] = false,
        },
      },
      appearance = {
        nerd_font_variant = "mono",
      },
      completion = {
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 500,
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      fuzzy = {
        implementation = "prefer_rust",
      },
    },
    opts_extend = { "sources.default" },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = {
      "saghen/blink.cmp",
      "b0o/schemastore.nvim",
    },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = {
              version = "LuaJIT",
            },
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
              },
            },
          },
        },
      })

      vim.lsp.config("vtsls", {
        settings = {
          vtsls = {
            autoUseWorkspaceTsdk = true,
          },
        },
      })

      local function set_marksman_diagnostics(client_id, bufnr, enabled)
        local namespace = vim.lsp.diagnostic.get_namespace(client_id, false)
        vim.diagnostic.enable(enabled, { bufnr = bufnr, ns_id = namespace })
      end

      vim.api.nvim_create_user_command("MarksmanToggleCurrent", function()
        local bufnr = vim.api.nvim_get_current_buf()
        if not vim.list_contains({ "markdown", "markdown.mdx" }, vim.bo[bufnr].filetype) then
          vim.notify("Marksman can toggle only in a Markdown file", vim.log.levels.WARN)
          return
        end

        local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "marksman" })
        if #clients > 0 then
          for _, client in ipairs(clients) do
            if vim.tbl_count(client.attached_buffers) == 1 then
              client:stop()
            else
              vim.lsp.buf_detach_client(bufnr, client.id)
            end
          end
          vim.notify("Marksman stopped for this file")
          return
        end

        local config = vim.deepcopy(vim.lsp.config.marksman)
        config.root_dir = vim.fs.root(bufnr, config.root_markers or {})
        if vim.lsp.start(config, { bufnr = bufnr, reuse_client = config.reuse_client }) then
          vim.notify("Marksman started for this file")
        end
      end, { desc = "Toggle Marksman for the current Markdown file" })

      vim.api.nvim_create_autocmd("FileType", {
        desc = "Add Marksman mappings for Markdown",
        pattern = { "markdown", "markdown.mdx" },
        callback = function(args)
          local function map(key, action, desc)
            vim.keymap.set("n", "<leader>" .. key, action, { buffer = args.buf, desc = desc })
          end

          map("mm", "<cmd>MarksmanToggleCurrent<cr>", "Toggle Marksman for file")
          map("oma", vim.lsp.buf.code_action, "Marksman actions")
          map("omd", function()
            Snacks.picker.lsp_definitions()
          end, "Marksman definition")
          map("omh", function()
            vim.lsp.buf.hover({ border = "rounded" })
          end, "Marksman hover")
          map("omm", "<cmd>MarksmanDiagnosticsToggle<cr>", "Marksman diagnostics")
          map("omn", vim.lsp.buf.rename, "Marksman rename")
          map("omr", function()
            Snacks.picker.lsp_references()
          end, "Marksman references")
          map("oms", function()
            Snacks.picker.lsp_symbols()
          end, "Marksman symbols")
        end,
      })

      vim.api.nvim_create_user_command("MarksmanDiagnosticsToggle", function()
        local bufnr = vim.api.nvim_get_current_buf()
        local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "marksman" })
        if #clients == 0 then
          vim.notify("Marksman is not attached to this buffer", vim.log.levels.WARN)
          return
        end

        local namespace = vim.lsp.diagnostic.get_namespace(clients[1].id, false)
        local enabled = not vim.diagnostic.is_enabled({ bufnr = bufnr, ns_id = namespace })
        for _, client in ipairs(clients) do
          set_marksman_diagnostics(client.id, bufnr, enabled)
        end
        vim.notify("Marksman diagnostics " .. (enabled and "shown" or "muted") .. " for this note")
      end, { desc = "Toggle Marksman diagnostics for the current note" })

      -- The Work Mac runbook installs graphql-lsp at a fixed path.
      -- The project's GraphQL config supplies the schema.
      vim.lsp.config("graphql", {
        cmd = {
          vim.fn.expand("~/.local/graphql-lsp/bin/graphql-lsp"),
          "server",
          "-m",
          "stream",
        },
        filetypes = { "graphql" },
      })

      -- JSON with SchemaStore catalogs (package.json, tsconfig.json, etc.).
      -- The jsonls/cssls/html servers ship with vscode-langservers-extracted,
      -- which is already installed for ESLint.
      vim.lsp.config("jsonls", {
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
          },
        },
      })

      vim.lsp.enable({
        "bashls",
        "cssls",
        "eslint",
        "gopls",
        "graphql",
        "html",
        "jsonls",
        "lua_ls",
        "vtsls",
      })

      vim.diagnostic.config({
        severity_sort = true,
        -- Show the message inline at the end of the line (VSCode/Zed-style), and
        -- name the source when more than one server reports on a line.
        virtual_text = { spacing = 2, source = "if_many" },
        float = {
          border = "rounded",
        },
      })
    end,
  },
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>p",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format",
      },
    },
    opts = {
      formatters_by_ft = {
        go = { "gofmt" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        lua = { "stylua" },
        markdown = { "mdformat" },
        python = { "ruff_format" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
    },
  },
}
