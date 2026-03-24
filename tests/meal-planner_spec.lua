local meal_planner = require("meal-planner")

describe("meal-planner", function()
    it("has a setup function", function()
        assert.is_function(meal_planner.setup)
    end)

    it("setup returns nil", function()
        assert.is_nil(meal_planner.setup({}))
    end)
end)

describe("MealPlanner command", function()
    before_each(function()
        meal_planner.setup({})
    end)

    after_each(function()
        vim.cmd("silent! bwipeout meal-planner")
    end)

    it("is registered after setup", function()
        assert.is_not_nil(vim.api.nvim_get_commands({})["MealPlanner"])
    end)

    it("opens a buffer named meal-planner", function()
        vim.cmd("MealPlanner")
        assert.is_not_nil(vim.fn.bufnr("meal-planner"))
    end)

    it("opens a nofile buffer", function()
        vim.cmd("MealPlanner")
        local bufnr = vim.fn.bufnr("meal-planner")
        assert.equals("nofile", vim.api.nvim_get_option_value("buftype", { buf = bufnr }))
    end)

    it("opens buffer in the current window", function()
        vim.cmd("MealPlanner")
        assert.equals("meal-planner", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)
end)
