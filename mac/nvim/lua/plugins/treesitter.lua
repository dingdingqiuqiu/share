-- nvim-treesitter 已切换到 main 分支（Neovim 0.12+），旧的 nvim-treesitter.configs 接口不再可用
require("nvim-treesitter").setup({})

-- 安装语法解析器（异步执行，已安装的会跳过）
require("nvim-treesitter").install({
  "vim", "vimdoc", "bash", "c", "cpp", "javascript", "json", "lua",
  "python", "typescript", "tsx", "css", "rust", "markdown",
  "markdown_inline", "java",
})

-- 对已安装解析器的文件类型开启 treesitter 高亮与缩进
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- 不同括号颜色区分（替代已停止维护、与 treesitter main 分支不兼容的 p00f/nvim-ts-rainbow）
require("rainbow-delimiters.setup").setup({})
