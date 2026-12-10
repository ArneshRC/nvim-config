local opt = vim.opt
local utils = require 'utils'

-- Table of BufEnter autocmds
local bufenter_autocmds = {
    {
        pattern = {'*.tex', '*.txt', '*.md'},
        callback = function ()
            opt.wrap = true
            opt.linebreak = true
        end
    },
    {
        pattern = {'*.vert', '*.frag'},
        callback = function ()
            opt.filetype = 'glsl'
        end
    },
    {
        pattern = {'tsconfig.json'},
        callback = function ()
            opt.filetype = 'jsonc'
        end
    }

}

-- Apply BufEnter autocmds
for _, config in pairs(bufenter_autocmds) do
    vim.api.nvim_create_autocmd({'BufEnter'}, {
        pattern = config.pattern,
        callback = config.callback
    })
end

-- Delete blank [No Name] buffers left behind when a file is
-- opened via bufadd()/nvim_win_set_buf() (e.g. LSP go-to-definition)
-- instead of :edit, which would have reused them
local function is_blank_buffer(buf)
    return vim.bo[buf].buflisted
        and vim.bo[buf].buftype == ''
        and vim.api.nvim_buf_get_name(buf) == ''
        and not vim.bo[buf].modified
        and vim.api.nvim_buf_line_count(buf) == 1
        and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ''
        and #vim.fn.win_findbuf(buf) == 0
end

vim.api.nvim_create_autocmd({'BufEnter'}, {
    callback = function(args)
        if vim.bo[args.buf].buftype ~= ''
            or vim.api.nvim_buf_get_name(args.buf) == '' then
            return
        end
        vim.schedule(function()
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if buf ~= args.buf
                    and vim.api.nvim_buf_is_valid(buf)
                    and is_blank_buffer(buf) then
                    pcall(vim.api.nvim_buf_delete, buf, {})
                end
            end
        end)
    end
})

-- Automatically show diagnostics
-- after `updatetime` ms
vim.api.nvim_create_autocmd({'CursorHold'}, {
    pattern = {'*'},
    callback = utils.show_diagnostics_window
})

