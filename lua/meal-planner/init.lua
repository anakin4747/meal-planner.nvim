local M = {}

local BUFFER_NAME = "meal-planner"
local RECIPES_BUFFER_NAME = "meal-planner-recipes"

local config = {
    recipes_dir = vim.fn.stdpath("config") .. "/meal-planner/recipes",
}

function M.setup(opts)
    config = vim.tbl_extend("force", config, opts or {})
end

function M.open()
    local bufnr = vim.fn.bufnr(BUFFER_NAME)

    if bufnr == -1 then
        bufnr = vim.api.nvim_create_buf(true, true)
        vim.api.nvim_buf_set_name(bufnr, BUFFER_NAME)
        vim.api.nvim_set_option_value("buftype", "nofile", { buf = bufnr })
    end

    vim.api.nvim_set_current_buf(bufnr)
end

local function recipe_names()
    local files = vim.fn.glob(config.recipes_dir .. "/*.yaml", false, true)
    local names = {}
    for _, path in ipairs(files) do
        local name = path:match("([^/]+)%.yaml$")
        if name then
            table.insert(names, name)
        end
    end
    return names
end

local function open_recipes_buf()
    local bufnr = vim.fn.bufnr(RECIPES_BUFFER_NAME)

    if bufnr == -1 then
        bufnr = vim.api.nvim_create_buf(true, true)
        vim.api.nvim_buf_set_name(bufnr, RECIPES_BUFFER_NAME)
        vim.api.nvim_set_option_value("buftype", "nofile", { buf = bufnr })
    end

    vim.api.nvim_set_option_value("modifiable", true, { buf = bufnr })
    local names = recipe_names()
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, names)
    vim.api.nvim_set_option_value("modifiable", false, { buf = bufnr })

    vim.api.nvim_set_current_buf(bufnr)
end

function M.open_recipes()
    open_recipes_buf()
end

function M.new_recipe(name)
    local path = config.recipes_dir .. "/" .. name .. ".yaml"
    vim.fn.mkdir(config.recipes_dir, "p")
    vim.fn.writefile({ "name: " .. name, "ingredients: []", "instructions: []" }, path)
    vim.cmd("edit " .. vim.fn.fnameescape(path))
end

return M
