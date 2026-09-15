local treesitter = require("nvim-treesitter")
treesitter.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

local ensure_installed = {
  "c", "css", "html", "javascript", "json", "lua", "markdown",
  "markdown_inline", "python", "query", "tsx", "typescript",
  "vim", "vimdoc", "vue", "yaml",
}

local function enable(buf)
  if not vim.api.nvim_buf_is_loaded(buf) then
    return
  end
  local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
  if not lang then
    return
  end
  -- Missing parsers return nil on Neovim 0.12 without raising an error.
  local ok, loaded = pcall(vim.treesitter.language.add, lang)
  if not ok or not loaded then
    return
  end

  -- Keep the existing 100 KB limit for syntax highlighting.
  local stats = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
  if not stats or stats.size <= 100 * 1024 then
    vim.treesitter.start(buf, lang)
  end
  if vim.treesitter.query.get(lang, "indents") then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local pending = {}
local function install(languages)
  local missing = {}
  local installed = treesitter.get_installed("parsers")
  local available = require("nvim-treesitter.parsers")
  for _, lang in ipairs(languages) do
    if available[lang] and available[lang].tier ~= 4
        and not pending[lang] and not vim.list_contains(installed, lang) then
      pending[lang] = true
      missing[#missing + 1] = lang
    end
  end
  if #missing == 0 then
    return
  end
  treesitter.install(missing):await(function(err)
    vim.schedule(function()
      for _, lang in ipairs(missing) do
        pending[lang] = nil
      end
      if err then
        vim.notify(tostring(err), vim.log.levels.ERROR)
        return
      end
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        enable(buf)
      end
    end)
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if lang then
      install({ lang })
      enable(args.buf)
    end
  end,
})

install(ensure_installed)
