local M = {}

local has_words_before = function()
    local col = vim.api.nvim_win_get_cursor(0)[2]
    if col == 0 then
        return false
    end
    local line = vim.api.nvim_get_current_line()
    return line:sub(col, col):match("%s") == nil
end

M.keymap = {
    preset = 'none',

    ['<Tab>'] = {
        function(cmp)
            if has_words_before() then
                return cmp.insert_next()
            end
        end,
        'fallback',
    },
    ['<S-Tab>'] = { 'insert_prev' },
    ['<CR>'] = { 'accept', 'fallback' },
    ['<C-e>'] = { 'cancel', 'fallback' },
    ['<C-space>'] = { 'show' }
}

M.appearance = {
    nerd_font_variant = 'mono'
}

M.completion = {
    documentation = { auto_show = false },
    accept = { auto_brackets = { enabled = true } },
    ghost_text = {
        enabled = true
    },
    menu = {
        draw = {
            columns = { { "kind_icon" }, { "label", gap = 1 } },
            components = {
                label = {
                    text = function(ctx)
                        return require('colorful-menu').blink_components_text(ctx)
                    end,
                    highlight = function(ctx)
                        return require('colorful-menu').blink_components_highlight(ctx)
                    end,
                },
                kind_icon = {
                    text = function(ctx)
                        local icon = ctx.kind_icon
                        if vim.tbl_contains({ "Path" }, ctx.source_name) then
                            local dev_icon, _ = require("nvim-web-devicons").get_icon(ctx.label)
                            if dev_icon then
                                icon = dev_icon
                            end
                        else
                            icon = require("lspkind").symbolic(ctx.kind, {
                                mode = "symbol",
                            })
                        end

                        return icon .. ctx.icon_gap
                    end,

                    highlight = function(ctx)
                        local hl = ctx.kind_hl
                        if vim.tbl_contains({ "Path" }, ctx.source_name) then
                            local dev_icon, dev_hl = require("nvim-web-devicons").get_icon(ctx.label)
                            if dev_icon then
                                hl = dev_hl
                            end
                        end
                        return hl
                    end,
                }
            },
        },
    },
}

local source_priority = {
    lsp = 4,
    path = 3,
    buffer = 2,
    snippets = 1,
}

M.fuzzy = {
    sorts = {
        function(a, b)
            -- sources not listed (cmdline, omni, ...) would be nil and crash the comparison
            local a_priority = source_priority[a.source_id] or 0
            local b_priority = source_priority[b.source_id] or 0
            if a_priority ~= b_priority then return a_priority > b_priority end
        end,
        'score',
        'sort_text'
    }
}

M.sources = {
    default = { 'lsp', 'path', 'buffer' },
}

M.signature = {
  enabled = false
}

return M
