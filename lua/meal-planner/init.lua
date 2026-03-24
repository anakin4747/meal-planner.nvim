local M = {}

local BUFFER_NAME = "meal-planner"

local function open_buffer()
    local bufnr = vim.fn.bufnr(BUFFER_NAME)

    if bufnr == -1 then
        bufnr = vim.api.nvim_create_buf(true, true)
        vim.api.nvim_buf_set_name(bufnr, BUFFER_NAME)
        vim.api.nvim_set_option_value("buftype", "nofile", { buf = bufnr })
    end

    vim.api.nvim_set_current_buf(bufnr)
end

function M.setup(opts)
    vim.api.nvim_create_user_command("MealPlanner", open_buffer, {})
end

return M
