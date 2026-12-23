local augroup = vim.api.nvim_create_augroup("core", { clear = true })

vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  desc = "Restore cursor position",
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local last_line = vim.api.nvim_buf_line_count(0)

    if mark[1] > 0 and mark[1] <= last_line then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "gitcommit",
  desc = "Start at top for git commit messages",
  callback = function()
    vim.api.nvim_win_set_cursor(0, {1, 0})
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  desc = "Remove trailing whitespace on save",
  callback = function()
    local save_cursor = vim.fn.getpos(".")
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.setpos(".", save_cursor)
  end,
})

local ns = vim.api.nvim_create_namespace("color_highlights")

local function highlight_colors(buf)
    buf = buf or vim.api.nvim_get_current_buf()

    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

    for row, line in ipairs(lines) do
        for col, hex in line:gmatch("()#(%x%x%x)") do
            local r = tonumber(hex:sub(1, 1), 16)
            r = 16*r + r
            local g = tonumber(hex:sub(2, 2), 16)
            g = 16*g + g
            local b = tonumber(hex:sub(3, 3), 16)
            b = 16*b + b

            local group = "Color_" .. hex

            vim.api.nvim_set_hl(0, group, {
                bg = string.format("#%s%s", hex, hex),
                fg = (r * 0.299 + g * 0.587 + b * 0.114) > 150
                    and "#000000"
                    or "#ffffff",
            })

            vim.api.nvim_buf_set_extmark(buf, ns, row - 1, col - 1, {
                end_col = col + 3,
                hl_group = group,
            })
        end

        for col, hex in line:gmatch("()#(%x%x%x%x%x%x)") do
            local r = tonumber(hex:sub(1, 2), 16)
            local g = tonumber(hex:sub(3, 4), 16)
            local b = tonumber(hex:sub(5, 6), 16)

            local group = "Color_" .. hex

            vim.api.nvim_set_hl(0, group, {
                bg = string.format("#%s", hex),
                fg = (r * 0.299 + g * 0.587 + b * 0.114) > 150
                    and "#000000"
                    or "#ffffff",
            })

            vim.api.nvim_buf_set_extmark(buf, ns, row - 1, col - 1, {
                end_col = col + 6,
                hl_group = group,
            })
        end
    end
end

vim.api.nvim_create_autocmd({ "BufEnter", "TextChanged", "TextChangedI" }, {
    callback = function(args)
        highlight_colors(args.buf)
    end,
})
