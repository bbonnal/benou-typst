-- benou — Typst editing kit for neovim (lazy.nvim specs).
--
-- Install: copy or symlink this file into ~/.config/nvim/lua/plugins/
-- (any lazy.nvim setup that imports lua/plugins/*.lua, including LazyVim).
-- Full guide + troubleshooting: editors/nvim/README.md next to this file.
--
-- What you get, per .typ buffer:
--   - tinymist LSP: completion, diagnostics, goto-def into the package,
--     typstyle formatting (gq / vim.lsp.buf.format)
--   - <leader>tv  cursor-synced live preview in the browser (typst-preview)
--   - <leader>tp  pin this file as main (cross-file label completion)
--   - <leader>tc  build a git-stamped PDF via the `benou` CLI (the preview
--     compiles without git inputs, so the footer stamp only exists in PDFs
--     built this way or with `benou compile` in a shell)
--   - benou snippets (fig, grid, tab, kv, eq, …) via LuaSnip, if installed
--
-- Everything activates only for typst filetypes; the kit is inert elsewhere.
-- Requires neovim >= 0.11 (uses the native vim.lsp.config API).

-- Repo root = the directory that has .git; falls back to the file's folder so
-- stray .typ files outside a repo still get an LSP.
local function repo_root(path)
  return vim.fs.root(path, ".git") or vim.fs.dirname(path)
end

-- Snippets ship with the benou package, not the document repo (documents live
-- wherever their project lives). Override with vim.g.benou_snippets_dir.
local function snippets_dir()
  if vim.g.benou_snippets_dir then
    return vim.g.benou_snippets_dir
  end
  local data = os.getenv("XDG_DATA_HOME") or (vim.env.HOME .. "/.local/share")
  return data .. "/typst/packages/local/benou/editors/snippets"
end

-- Load the benou snippets (VSCode format) into LuaSnip the first time a typst
-- buffer opens. blink.cmp / vim.snippet users: see README.md for the
-- equivalent one-liner.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function()
    if vim.g.benou_typst_snippets_loaded then
      return
    end
    local dir = snippets_dir()
    if vim.fn.isdirectory(dir) == 1 then
      local ok, loader = pcall(require, "luasnip.loaders.from_vscode")
      if ok then
        vim.g.benou_typst_snippets_loaded = true
        loader.lazy_load({ paths = { dir } })
      end
    end
  end,
})

-- <leader>tc: async `benou compile` on this buffer. This is the only path
-- that produces a PDF from within nvim — the live preview never writes one —
-- so every PDF on disk carries git provenance.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function(ev)
    vim.keymap.set("n", "<leader>tc", function()
      local file = vim.api.nvim_buf_get_name(ev.buf)
      vim.cmd("silent! write")
      vim.notify("benou: compiling " .. vim.fn.fnamemodify(file, ":t") .. " …")
      vim.system({ "benou", "compile", file }, { cwd = repo_root(file) }, function(out)
        vim.schedule(function()
          if out.code == 0 then
            vim.notify("benou: wrote " .. vim.fn.fnamemodify(file, ":t:r") .. ".pdf")
          else
            vim.notify("benou: compile failed\n" .. (out.stderr or ""), vim.log.levels.ERROR)
          end
        end)
      end)
    end, { buffer = ev.buf, desc = "Typst: benou compile (git-stamped PDF)" })
  end,
})

return {
  -- ── LSP: tinymist ──────────────────────────────────────────────────────────
  -- nvim-lspconfig supplies the base tinymist config (via its lsp/ directory);
  -- vim.lsp.config extends it and vim.lsp.enable turns it on.
  {
    "neovim/nvim-lspconfig",
    ft = "typst",
    config = function()
      vim.lsp.config("tinymist", {
        root_dir = function(bufnr, on_dir)
          on_dir(repo_root(vim.api.nvim_buf_get_name(bufnr)))
        end,
        settings = {
          formatterMode = "typstyle",
          -- the `benou` CLI owns the PDF outputs; preview lives in the browser
          exportPdf = "never",
        },
      })
      vim.lsp.enable("tinymist")

      -- Cross-file label/reference completion needs a pinned main file.
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client or client.name ~= "tinymist" then
            return
          end
          vim.keymap.set("n", "<leader>tp", function()
            client:exec_cmd({
              title = "pin main",
              command = "tinymist.pinMain",
              arguments = { vim.api.nvim_buf_get_name(ev.buf) },
            }, { bufnr = ev.buf })
            vim.notify("tinymist: pinned " .. vim.fn.expand("%:t"))
          end, { buffer = ev.buf, desc = "Typst: pin as main file" })
        end,
      })
    end,
  },

  -- ── Live preview: browser, keystroke latency, bidirectional cursor sync ───
  {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    version = "1.*",
    config = function()
      require("typst-preview").setup({
        -- compile from the repo root — same contract as the `benou` CLI
        get_root = function(bufpath)
          return repo_root(bufpath)
        end,
      })
    end,
    keys = {
      { "<leader>tv", "<cmd>TypstPreviewToggle<cr>", desc = "Typst: toggle live preview" },
    },
  },
}
