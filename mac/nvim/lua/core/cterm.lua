-- 256 色终端兜底（macOS 自带 Terminal.app 等不支持 24 位真彩色的终端）：
-- 很多现代配色（TokyoNight 等）只定义 gui 颜色（fg/bg），termguicolors 关闭后会被忽略，
-- 于是整屏变成默认黑白。这里把每个高亮组的 gui 颜色换算成最接近的 xterm-256 色，
-- 写入同一个高亮组的 ctermfg/ctermbg，gui 颜色同时保留，真彩终端下不受影响。
local M = {}

local cube_vals = { 0, 95, 135, 175, 215, 255 }
local palette = {}
for i = 16, 231 do
    local k = i - 16
    palette[i] = {
        cube_vals[math.floor(k / 36) % 6 + 1],
        cube_vals[math.floor(k / 6) % 6 + 1],
        cube_vals[k % 6 + 1],
    }
end
for i = 232, 255 do
    local v = 8 + 10 * (i - 232)
    palette[i] = { v, v, v }
end

local cache = {}
local function to_cterm(color)
    local hit = cache[color]
    if hit then
        return hit
    end
    local r = math.floor(color / 65536) % 256
    local g = math.floor(color / 256) % 256
    local b = color % 256
    local best, best_dist = 16, math.huge
    for i = 16, 255 do
        local p = palette[i]
        local dr, dg, db = r - p[1], g - p[2], b - p[3]
        local dist = dr * dr + dg * dg + db * db
        if dist < best_dist then
            best_dist, best = dist, i
        end
    end
    cache[color] = best
    return best
end

local function apply()
    local groups = vim.api.nvim_get_hl(0, {})
    for name, attrs in pairs(groups) do
        if not attrs.link and not name:match("^%%") and (attrs.fg or attrs.bg) then
            local converted = vim.deepcopy(attrs)
            if attrs.fg then
                converted.ctermfg = to_cterm(attrs.fg)
            end
            if attrs.bg then
                converted.ctermbg = to_cterm(attrs.bg)
            end
            vim.api.nvim_set_hl(0, name, converted)
        end
    end
end

function M.enable()
    local function reapply()
        -- tokyonight 等配色在内置 theme.lua 里会强行打开 termguicolors，这里再关回去
        vim.o.termguicolors = false
        apply()
    end
    reapply()
    -- 配色重载、插件加载完后再补一次，保证插件新建的高亮组也有 cterm 值
    local group = vim.api.nvim_create_augroup("CtermFallback", { clear = true })
    vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
        group = group,
        callback = reapply,
    })
    -- lazy.nvim 加载完所有插件后发出的 User VeryLazy 事件
    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VeryLazy",
        callback = reapply,
    })
end

return M
