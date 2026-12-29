require('mason').setup({
    ui = {
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗"
        }
    }
})

require('mason-lspconfig').setup({
    -- A list of servers to automatically install if they're not already installed
    ensure_installed = { 
        'pylsp',        -- Python
        'clangd',       -- C/C++
        'jdtls'         -- Java
    },
})

-- 让上面安装的 LSP 真正生效（Neovim 0.11+ 新接口）
local ok_cmp, cmp_lsp = pcall(require, 'cmp_nvim_lsp')
if ok_cmp then
    vim.lsp.config('*', {
        capabilities = cmp_lsp.default_capabilities(),
    })
end

vim.lsp.enable({ 'clangd', 'pylsp', 'jdtls' })

