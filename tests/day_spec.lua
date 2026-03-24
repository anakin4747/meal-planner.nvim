local tmp_dir = vim.fn.tempname()

local function plan_file(week_str)
    return tmp_dir .. "/" .. week_str .. ".md"
end

local function write_plan(week_str, lines)
    vim.fn.writefile(lines, plan_file(week_str))
end

describe("MealPlanner day", function()
    before_each(function()
        vim.fn.mkdir(tmp_dir, "p")
        require("meal-planner").setup({ plans_dir = tmp_dir })
    end)

    after_each(function()
        vim.cmd("silent! bwipeout meal-planner-view")
        vim.fn.delete(tmp_dir, "rf")
        vim.fn.mkdir(tmp_dir, "p")
    end)

    it("opens a buffer named meal-planner-view", function()
        vim.cmd("MealPlanner day 2026-03-23")
        assert.is_not_nil(vim.fn.bufnr("meal-planner-view"))
    end)

    it("opens a nofile buffer", function()
        vim.cmd("MealPlanner day 2026-03-23")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        assert.equals("nofile", vim.api.nvim_get_option_value("buftype", { buf = bufnr }))
    end)

    it("opens the view buffer in the current window", function()
        vim.cmd("MealPlanner day 2026-03-23")
        assert.equals("meal-planner-view", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)

    it("renders a header with the date", function()
        vim.cmd("MealPlanner day 2026-03-23")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)
        assert.equals("Monday, 23 March 2026", lines[1])
    end)

    it("renders empty meal slots when no plan file exists", function()
        vim.cmd("MealPlanner day 2026-03-23")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
        assert.is_true(vim.tbl_contains(lines, "Breakfast: "))
        assert.is_true(vim.tbl_contains(lines, "Lunch:     "))
        assert.is_true(vim.tbl_contains(lines, "Dinner:    "))
        assert.is_true(vim.tbl_contains(lines, "Snacks:    "))
    end)

    it("renders meal values from the plan file", function()
        write_plan("2026-W13", {
            "# 2026-W13",
            "",
            "## Monday",
            "Breakfast: eggs",
            "Lunch: salad",
            "Dinner: pasta",
            "Snacks: apple",
        })
        vim.cmd("MealPlanner day 2026-03-23")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
        assert.is_true(vim.tbl_contains(lines, "Breakfast: eggs"))
        assert.is_true(vim.tbl_contains(lines, "Lunch:     salad"))
        assert.is_true(vim.tbl_contains(lines, "Dinner:    pasta"))
        assert.is_true(vim.tbl_contains(lines, "Snacks:    apple"))
    end)

    it("only renders meals for the requested day", function()
        write_plan("2026-W13", {
            "# 2026-W13",
            "",
            "## Monday",
            "Dinner: pasta",
            "",
            "## Tuesday",
            "Dinner: chicken",
        })
        vim.cmd("MealPlanner day 2026-03-23")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        assert.is_truthy(content:find("pasta"))
        assert.is_falsy(content:find("chicken"))
    end)
end)
