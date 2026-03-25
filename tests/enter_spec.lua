local tmp_dir = vim.fn.tempname()

local function write_plan(week_str, lines)
    vim.fn.writefile(lines, tmp_dir .. "/" .. week_str .. ".md")
end

local function feedkeys(keys)
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "x", false)
end

describe("MealPlanner week enter keymap", function()
    before_each(function()
        vim.fn.mkdir(tmp_dir, "p")
        require("meal-planner").setup({ plans_dir = tmp_dir })
        write_plan("2026-W13", {
            "# 2026-W13",
            "",
            "## Sunday",
            "Dinner: soup",
            "",
            "## Monday",
            "Dinner: pasta",
        })
    end)

    after_each(function()
        vim.cmd("silent! bwipeout! meal-planner-view")
        vim.cmd("silent! bwipeout! 2026-W13.md")
        vim.fn.delete(tmp_dir, "rf")
        vim.fn.mkdir(tmp_dir, "p")
    end)

    it("pressing enter on a meal row opens the week plan file", function()
        vim.cmd("MealPlanner week 2026-W13")
        -- Row 4 = Breakfast. Mon column starts at offset 20 (label=10, Sun=10..19, Mon=20..29)
        vim.api.nvim_win_set_cursor(0, { 4, 20 })
        feedkeys("<CR>")
        assert.equals("2026-W13.md", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)

    it("pressing enter on Mon column positions cursor at ## Monday", function()
        vim.cmd("MealPlanner week 2026-W13")
        vim.api.nvim_win_set_cursor(0, { 4, 20 }) -- Mon column offset 20
        feedkeys("<CR>")
        local row = vim.api.nvim_win_get_cursor(0)[1]
        local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
        assert.equals("## Monday", line)
    end)

    it("pressing enter on Sun column positions cursor at ## Sunday", function()
        vim.cmd("MealPlanner week 2026-W13")
        vim.api.nvim_win_set_cursor(0, { 4, 10 }) -- Sun column offset 10
        feedkeys("<CR>")
        local row = vim.api.nvim_win_get_cursor(0)[1]
        local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
        assert.equals("## Sunday", line)
    end)

    it("creates the plan file if it does not exist then opens it", function()
        vim.cmd("MealPlanner week 2026-W99")
        vim.api.nvim_win_set_cursor(0, { 4, 20 })
        feedkeys("<CR>")
        assert.equals("2026-W99.md", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
        assert.equals(1, vim.fn.filereadable(tmp_dir .. "/2026-W99.md"))
    end)
end)

describe("MealPlanner month enter keymap", function()
    before_each(function()
        vim.fn.mkdir(tmp_dir, "p")
        require("meal-planner").setup({ plans_dir = tmp_dir })
        -- March 2 2026 is a Monday in 2026-W10
        write_plan("2026-W10", {
            "# 2026-W10",
            "",
            "## Monday",
            "Dinner: pasta",
        })
    end)

    after_each(function()
        vim.cmd("silent! bwipeout! meal-planner-view")
        vim.cmd("silent! bwipeout! 2026-W10.md")
        vim.fn.delete(tmp_dir, "rf")
        vim.fn.mkdir(tmp_dir, "p")
    end)

    it("pressing enter on a day cell opens the week plan file", function()
        vim.cmd("MealPlanner month 2026-03")
        -- Day 2 (Monday Mar 2) is row 4, Mon column offset 10 (Sun=0..9, Mon=10..19)
        vim.api.nvim_win_set_cursor(0, { 4, 10 })
        feedkeys("<CR>")
        assert.equals("2026-W10.md", vim.api.nvim_buf_get_name(0):match("[^/]+$"))
    end)

    it("pressing enter on a day cell positions cursor at the correct day heading", function()
        vim.cmd("MealPlanner month 2026-03")
        vim.api.nvim_win_set_cursor(0, { 4, 10 }) -- Mon, March 2 -> ## Monday in 2026-W10
        feedkeys("<CR>")
        local row = vim.api.nvim_win_get_cursor(0)[1]
        local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
        assert.equals("## Monday", line)
    end)
end)
