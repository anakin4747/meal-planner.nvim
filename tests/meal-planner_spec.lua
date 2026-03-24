local meal_planner = require("meal-planner")

describe("meal-planner", function()
    after_each(function()
        vim.cmd("silent! bwipeout meal-planner")
    end)

    it("opens a buffer named meal-planner", function()
        meal_planner.open()
        assert.is_not_nil(vim.fn.bufnr("meal-planner"))
    end)

    it("opens a nofile buffer", function()
        meal_planner.open()
        local bufnr = vim.fn.bufnr("meal-planner")
        assert.equals("nofile", vim.api.nvim_get_option_value("buftype", { buf = bufnr }))
    end)

    it("opens buffer in the current window", function()
        meal_planner.open()
        assert.equals("meal-planner", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)
end)
