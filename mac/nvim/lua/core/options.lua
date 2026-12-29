local opt = vim.opt

-- 实用向
-- 光标距离窗口一定距离时，开始滚动屏幕内容
vim.o.scrolloff = 10
vim.o.sidescrolloff = 5

-- 行号
opt.relativenumber = true
opt.number = true

-- 缩进
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.autoindent = true

-- 自动换行
-- 便于显示
vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function()
        vim.opt_local.wrap = true
    end,
})
-- 防止包裹
vim.api.nvim_create_autocmd("FileType", {
    pattern = {"python", "c", "cpp", "java"},
    callback = function()
        vim.opt_local.wrap = false
    end,
})

-- 光标行
opt.cursorline = true

-- 启用鼠标
opt.mouse:append("a")

-- 系统剪贴板
opt.clipboard:append("unnamedplus")

-- 默认新窗口右和下
opt.splitright = true
opt.splitbelow = true

-- 搜索
opt.ignorecase = true
opt.smartcase = true

-- 外观
opt.signcolumn = "yes"

-- 真彩色探测：macOS 自带 Terminal.app 不支持 24 位真彩色（SGR 38;2;...），
-- 强行开启 termguicolors 会让所有语法高亮退化成黑白，所以按终端能力自动开关。
local env = vim.env
local term = env.TERM or ""
local truecolor = env.COLORTERM == "truecolor"
    or env.COLORTERM == "24bit"
    or term:find("direct") ~= nil
    or term:find("truecolor") ~= nil
opt.termguicolors = truecolor

-- 主题：TokyoNight（东京夜）
-- style = "night" 深色、light_style = "day" 浅色；不写死 vim.o.background，
-- 真彩终端下 Neovim 0.11+ 会用 OSC 11 询问终端背景色，自动跟随 macOS / iTerm2 的明暗外观。
local tokyonight_ok, tokyonight = pcall(require, "tokyonight")
if tokyonight_ok then
    tokyonight.setup({
        style = "night",
        light_style = "day",
        transparent = false, -- 固定绘制背景色，避免浅色终端透出来发白
        styles = { comments = { italic = true } },
    })
    vim.cmd.colorscheme("tokyonight")
else
    vim.cmd.colorscheme("retrobox") -- 插件缺失时用 Neovim 自带 256 色主题兜底
end

if not truecolor then
    -- 256 色终端（macOS 自带 Terminal.app）：TokyoNight 只定义了 gui 颜色，
    -- termguicolors 关闭后会被忽略而变黑白，这里换算成最接近的 256 色 cterm 值。
    require("core.cterm").enable()
end
