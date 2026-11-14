local M = {}

M.options = {
    theme = 'material-hush',
    component_separators = ' '
}

M.sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', 'diff', 'diagnostics' },
    lualine_c = { 'filename' },
    lualine_x = { 'encoding', 'fileformat', 'filetype' },
    lualine_y = { 'progress' },
    lualine_z = { 'location' }
}

M.extensions = {
    'neo-tree'
}

return M
