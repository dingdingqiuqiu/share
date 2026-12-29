-- 按<leader>ru编译运行C、C++、Java、Python和Shell脚本
vim.api.nvim_set_keymap('n', '<leader>ru', ':lua CompileRunGcc()<CR>', { noremap = true, silent = true })

local is_mac = vim.fn.has("mac") == 1

function CompileRunGcc()
    vim.cmd('w')  -- 保存文件
    local filetype = vim.bo.filetype
    local filename = vim.fn.expand('%:p')   -- 获取文件的完整路径
    local output = vim.fn.expand('%:p:r')   -- 获取文件的完整路径但不带扩展名
    if filetype == 'c' then
        if is_mac then
            -- macOS 上 gcc 是 clang 的别名，改用 clang 并去掉 GCC 专有参数
            vim.cmd('!clang -pipe -std=c17 -O2 "' .. filename .. '" -o "' .. output .. '" -lm -fdiagnostics-color=always -ferror-limit=256')
        else
            -- 编译C文件，处理路径中的空格和特殊字符
            vim.cmd('!gcc -pipe -std=c17 -O2 "' .. filename .. '" -o "' .. output .. '" -lm -fdiagnostics-color=always -fmax-errors=256')
        end
        -- 运行编译后的可执行文件
        vim.cmd('! "' .. output .. '"')
    elseif filetype == 'cpp' then
        if is_mac then
            -- macOS 默认没有 libntl / gmp，去掉这两个链接参数
            vim.cmd('!clang++ -pipe -std=c++17 -O2 "' .. filename .. '" -o "' .. output .. '" -fdiagnostics-color=always -ferror-limit=256')
        else
            -- 编译C++文件，处理路径中的空格和特殊字符
            vim.cmd('!g++ -pipe -std=c++17 -O2 "' .. filename .. '" -o "' .. output .. '" -fdiagnostics-color=always -fmax-errors=256 -lntl -lgmp -lgmpxx')
        end
        -- 运行编译后的可执行文件
        vim.cmd('! "' .. output .. '"')
    elseif filetype == 'java' then
        local dir = vim.fn.expand('%:p:h')  -- 获取源文件的目录路径
        -- 编译Java文件，处理路径中的空格和特殊字符
        vim.cmd('!javac -encoding UTF-8 -sourcepath "' .. dir .. '" -d "' .. dir .. '" "' .. filename .. '"')
        -- 运行编译后的Java类
        vim.cmd('!java -Dfile.encoding=UTF-8 -cp "' .. dir .. '" ' .. vim.fn.expand('%:t:r'))
    elseif filetype == 'sh' then
        -- 运行Shell脚本
        vim.cmd('!bash "' .. filename .. '"')
    elseif filetype == 'python' then
        -- 运行Python脚本
        vim.cmd('!python3 "' .. filename .. '"')
    end
end
