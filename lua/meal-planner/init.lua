local M = {}

local BUFFER_NAME = "meal-planner"

function M.open()
    local bufnr = vim.fn.bufnr(BUFFER_NAME)

    if bufnr == -1 then
        bufnr = vim.api.nvim_create_buf(true, true)
        vim.api.nvim_buf_set_name(bufnr, BUFFER_NAME)
        vim.api.nvim_set_option_value("buftype", "nofile", { buf = bufnr })
    end

    vim.api.nvim_set_current_buf(bufnr)
end

return M
