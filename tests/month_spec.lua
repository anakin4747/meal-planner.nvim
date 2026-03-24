local tmp_dir = vim.fn.tempname()

local function write_plan(week_str, lines)
    vim.fn.writefile(lines, tmp_dir .. "/" .. week_str .. ".md")
end

describe("MealPlanner month", function()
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
        vim.cmd("MealPlanner month 2026-03")
        assert.is_not_nil(vim.fn.bufnr("meal-planner-view"))
    end)

    it("opens a nofile buffer", function()
        vim.cmd("MealPlanner month 2026-03")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        assert.equals("nofile", vim.api.nvim_get_option_value("buftype", { buf = bufnr }))
    end)

    it("opens the view buffer in the current window", function()
        vim.cmd("MealPlanner month 2026-03")
        assert.equals("meal-planner-view", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)

    it("renders the month name and year as a header", function()
        vim.cmd("MealPlanner month 2026-03")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)
        assert.equals("March 2026", lines[1])
    end)

    it("renders a column header row with day abbreviations", function()
        vim.cmd("MealPlanner month 2026-03")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        for _, day in ipairs({ "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" }) do
            assert.is_truthy(content:find(day))
        end
    end)

    it("renders day numbers for each day of the month", function()
        vim.cmd("MealPlanner month 2026-03")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        -- March has 31 days; check first and last
        assert.is_truthy(content:find("%f[%d]1%f[%D]"))
        assert.is_truthy(content:find("%f[%d]31%f[%D]"))
    end)

    it("renders dinner values inside day cells", function()
        write_plan("2026-W13", {
            "# 2026-W13",
            "",
            "## Monday",
            "Dinner: pasta",
        })
        vim.cmd("MealPlanner month 2026-03")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
        assert.is_truthy(content:find("pasta"))
    end)

    it("places day 1 of March 2026 in the Sunday column", function()
        vim.cmd("MealPlanner month 2026-03")
        local bufnr = vim.fn.bufnr("meal-planner-view")
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
        -- Find the row containing "1" as a day number; it should be the first calendar row
        -- Sunday is the last (7th) column. The line with "1" must have empty Mon-Sat cells.
        local day_row = nil
        for _, line in ipairs(lines) do
            if line:match("%f[%d]1%f[%D]") and not line:find("Mon") then
                day_row = line
                break
            end
        end
        assert.is_not_nil(day_row)
        -- The "1" should appear at the Sun position (end of the line)
        local sun_pos = day_row:find("%f[%d]1%f[%D]")
        assert.is_truthy(sun_pos > (#day_row / 2))
    end)
end)
