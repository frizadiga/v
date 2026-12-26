-- nvim-treesitter main branch only manages parsers/queries.
-- Highlighting and indentation are provided by Neovim core and must be enabled
-- per buffer via `vim.treesitter.start()` (see nvim-treesitter README).
local parsers = {
  'asm',
  'bash',
  'c',
  'cpp',
  'diff',
  'git_config',
  'gitignore',
  'go',
  'html',
  'javascript',
  'json',
  'jsonc',
  'lua',
  'make',
  'markdown',
  'markdown_inline',
  'pem',
  'powershell',
  'python',
  'query',
  'rust',
  'tmux',
  'toml',
  'typescript',
  'tsx',
  'vim',
  'vimdoc',
  'yaml',
  'zig',
}

return {
  {
    'folke/ts-comments.nvim',
    name = 'treesitter-comments',
    -- opts = {},
    event = 'VeryLazy',
  },
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main', -- main branch is required for Neovim 0.12+
    -- lazy-load for instant startup; startup Lua files still highlight via
    -- Neovim's built-in ftplugin
    event = 'VeryLazy',
    build = ':TSUpdate',
    config = function()
      local ok, ts = pcall(require, 'nvim-treesitter')
      if not ok then
        return
      end

      ts.setup({
        install_dir = vim.fs.joinpath(vim.fn.stdpath('data'), 'site'),
      })

      -- `tree-sitter` CLI is required to build missing parsers
      if vim.fn.executable('tree-sitter') == 1 then
        ts.install(parsers)
      end

      local max_filesize = 100 * 1024 -- 100 KB
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local buf = args.buf
          local ft = vim.bo[buf].filetype
          if ft == '' then
            return
          end

          local ok_stat, stats = pcall((vim.uv or vim.loop).fs_stat, vim.api.nvim_buf_get_name(buf))
          if ok_stat and stats and stats.size > max_filesize then
            return
          end

          local lang = vim.treesitter.language.get_lang(ft) or ft
          local ok_lang = pcall(vim.treesitter.language.add, lang)
          if not ok_lang then
            return
          end

          -- don't enable treesitter highlighting without highlight queries
          -- (keeps Vim regex syntax highlighting as fallback)
          local ok_query, query = pcall(vim.treesitter.query.get, lang, 'highlights')
          if not ok_query or not query then
            return
          end

          pcall(vim.treesitter.start, buf, lang)
        end,
      })
    end,
  },
}
