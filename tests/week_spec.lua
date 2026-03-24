local tmp_dir = vim.fn.tempname()

local function plan_file(week_str)
    return tmp_dir .. "/" .. week_str .. ".md"
end

local function write_plan(week_str, lines)
    vim.fn.writefile(lines, plan_file(week_str))
end

describe("MealPlanner week", function()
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
        vim.cmd("MealPlanner week 2026-W13")
        assert.is_not_nil(vim.fn.bufnr("meal-planner-view"))
    end)

    it("opens a nofile buffer", function()
        vim.cmd("MealPlanner week 2026-W13")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        assert.equals("nofile", vim.api.nvim_get_option_value("buftype", { buf = bufnr }))
    end)

    it("opens the view buffer in the current window", function()
        vim.cmd("MealPlanner week 2026-W13")
        assert.equals("meal-planner-view", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)

    it("renders the week identifier as a header", function()
        vim.cmd("MealPlanner week 2026-W13")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)
        assert.equals("2026-W13", lines[1])
    end)

    it("renders a row for each meal slot", function()
        vim.cmd("MealPlanner week 2026-W13")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        assert.is_truthy(content:find("Breakfast"))
        assert.is_truthy(content:find("Lunch"))
        assert.is_truthy(content:find("Dinner"))
        assert.is_truthy(content:find("Snacks"))
    end)

    it("renders a column header for each day of the week", function()
        vim.cmd("MealPlanner week 2026-W13")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        for _, day in ipairs({ "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" }) do
            assert.is_truthy(content:find(day))
        end
    end)

    it("renders Sun as the first day column", function()
        vim.cmd("MealPlanner week 2026-W13")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        -- The column header line is after the blank line following the week header
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
        local header_line = nil
        for _, line in ipairs(lines) do
            if line:find("Sun") and line:find("Mon") then
                header_line = line
                break
            end
        end
        assert.is_not_nil(header_line)
        assert.is_truthy(header_line:find("Sun") < header_line:find("Mon"))
    end)

    it("renders meal values from the plan file", function()
        write_plan("2026-W13", {
            "# 2026-W13",
            "",
            "## Monday",
            "Dinner: pasta",
            "",
            "## Wednesday",
            "Dinner: tacos",
        })
        vim.cmd("MealPlanner week 2026-W13")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        assert.is_truthy(content:find("pasta"))
        assert.is_truthy(content:find("tacos"))
    end)
end)
