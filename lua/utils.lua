local M = {}

local function get_floating_window()
    local base_win_id = vim.api.nvim_get_current_win()
    local windows = vim.api.nvim_tabpage_list_wins(0)
    for _, win_id in ipairs(windows) do
        if win_id ~= base_win_id then
            local win_cfg = vim.api.nvim_win_get_config(win_id)
            if win_cfg.relative == "win" and win_cfg.zindex == 50 and win_cfg.win == base_win_id then
                return win_id
            end
        end
    end
    return nil
end

M.floating_window_open = function()
    return get_floating_window() ~= nil
end

-- Shows diagnostic window if there's no 
-- floating window open in any buffer
M.show_diagnostics_window = function()
    if M.floating_window_open() then return end
    require('hover').open({
        providers = { 'hover.providers.diagnostic' }
    })
end

-- Runs fn when running under neovide. Also covers neovide attaching
-- later to an nvim started in the terminal (neovide --server)
M.on_neovide = function(fn)
    if vim.g.neovide then
        fn()
        return
    end
    vim.api.nvim_create_autocmd('UIEnter', {
        callback = function()
            if not vim.g.neovide then return end
            fn()
            return true
        end,
    })
end

return M
