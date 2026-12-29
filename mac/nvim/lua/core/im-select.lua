-- 输入法自动切换：进入插入模式切到中文，离开插入模式（回到 normal）切回英文
local is_mac = vim.fn.has("mac") == 1
local is_windows = vim.fn.has("win32") == 1 or vim.fn.has("wsl") == 1

local cmd, insert_im, normal_im
if is_mac then
    -- macOS 使用 macism（brew install macism）切换输入源，也可自行安装 im-select
    if vim.fn.executable("macism") == 1 then
        cmd = "macism"
    else
        cmd = "im-select"
    end
    -- 输入源 ID 可通过不加参数的 macism / im-select 查看；按需改成自己的输入法
    insert_im = "com.apple.inputmethod.SCIM.ITABC" -- 简体拼音
    normal_im = "com.apple.keylayout.ABC"          -- ABC 英文
elseif is_windows then
    cmd = "im-select.exe"
    insert_im = "2052" -- 中文（简体）
    normal_im = "1033" -- 英文（美国）
else
    cmd = "im-select"
    insert_im = "2052"
    normal_im = "1033"
end

if vim.fn.executable(cmd) == 0 then
    -- 未安装输入法切换工具时直接跳过，避免每次进出插入模式都报错
    return
end

local group = vim.api.nvim_create_augroup("IMSelect", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
    group = group,
    callback = function()
        vim.fn.system({ cmd, insert_im })
    end
})

vim.api.nvim_create_autocmd("InsertLeave", {
    group = group,
    callback = function()
        vim.fn.system({ cmd, normal_im })
    end
})
