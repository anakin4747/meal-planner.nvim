local M = {}

local BUFFER_NAME = "meal-planner"
local RECIPES_BUFFER_NAME = "meal-planner-recipes"
local VIEW_BUFFER_NAME = "meal-planner-view"

local MEALS = { "Breakfast", "Lunch", "Dinner", "Snacks" }
local DAY_NAMES = { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" }
-- Sunday-first column order
local DAY_ABBR = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" }
-- Map os.date("%u") value (1=Mon..7=Sun) to Sun-first column index (1=Sun..7=Sat)
local WDAY_TO_COL = { 2, 3, 4, 5, 6, 7, 1 }
-- Map Sun-first column index to day offset from Monday (Mon=0..Sun=6)
local COL_TO_MON_OFFSET = { 6, 0, 1, 2, 3, 4, 5 }
local MONTH_NAMES = {
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
}

local config = {
    recipes_dir = vim.fn.stdpath("config") .. "/meal-planner/recipes",
    plans_dir = vim.fn.stdpath("config") .. "/meal-planner/plans",
}

function M.setup(opts)
    config = vim.tbl_extend("force", config, opts or {})
end

-- ---------------------------------------------------------------------------
-- Date utilities
-- ---------------------------------------------------------------------------

-- Return the ISO week number and year for a given os.time timestamp.
local function iso_week(ts)
    -- %V = ISO week, %G = ISO year (year of the week)
    return os.date("%G-W%V", ts)
end

-- Parse "YYYY-MM-DD" -> os.time timestamp (noon to avoid DST issues)
local function parse_date(date_str)
    local y, m, d = date_str:match("^(%d%d%d%d)-(%d%d)-(%d%d)$")
    return os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 })
end

-- Parse "YYYY-WNN" -> os.time for Monday of that week
local function week_monday(week_str)
    local y, w = week_str:match("^(%d%d%d%d)-W(%d%d)$")
    y, w = tonumber(y), tonumber(w)
    -- Jan 4 is always in week 1 of ISO year y
    local jan4 = os.time({ year = y, month = 1, day = 4, hour = 12 })
    local jan4_wday = tonumber(os.date("%u", jan4)) -- 1=Mon
    local week1_monday = jan4 - (jan4_wday - 1) * 86400
    return week1_monday + (w - 1) * 7 * 86400
end

-- Return lowercase weekday name for a timestamp ("monday", "tuesday", ...)
local function weekday_lower(ts)
    local idx = tonumber(os.date("%u", ts)) -- 1=Mon, 7=Sun
    return DAY_NAMES[idx]:lower()
end

-- ---------------------------------------------------------------------------
-- Plan file I/O
-- ---------------------------------------------------------------------------

-- Load "YYYY-WNN.md" from plans_dir and return a table:
--   { monday = { breakfast="...", lunch="...", dinner="...", snacks="..." }, ... }
local function load_plan(week_str)
    local path = config.plans_dir .. "/" .. week_str .. ".md"
    if vim.fn.filereadable(path) == 0 then
        return {}
    end
    local plan = {}
    local current_day = nil
    for _, line in ipairs(vim.fn.readfile(path)) do
        local day = line:match("^## (%a+)$")
        if day then
            current_day = day:lower()
            plan[current_day] = {}
        elseif current_day then
            local meal, value = line:match("^(%a+):%s*(.*)$")
            if meal then
                plan[current_day][meal:lower()] = value
            end
        end
    end
    return plan
end

-- ---------------------------------------------------------------------------
-- View buffer helpers
-- ---------------------------------------------------------------------------

local function set_view(lines)
    local bufnr = vim.fn.bufnr(VIEW_BUFFER_NAME)
    if bufnr == -1 then
        bufnr = vim.api.nvim_create_buf(true, true)
        vim.api.nvim_buf_set_name(bufnr, VIEW_BUFFER_NAME)
        vim.api.nvim_set_option_value("buftype", "nofile", { buf = bufnr })
    end
    vim.api.nvim_set_option_value("modifiable", true, { buf = bufnr })
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
    vim.api.nvim_set_option_value("modifiable", false, { buf = bufnr })
    vim.api.nvim_set_current_buf(bufnr)
end

-- ---------------------------------------------------------------------------
-- Day view
-- ---------------------------------------------------------------------------

local function render_day(date_str)
    local ts = parse_date(date_str)
    local week_str = iso_week(ts)
    local plan = load_plan(week_str)
    local day_key = weekday_lower(ts)
    local day_data = plan[day_key] or {}

    local y, m, d = date_str:match("^(%d%d%d%d)-(%d%d)-(%d%d)$")
    local day_name = DAY_NAMES[tonumber(os.date("%u", ts))]
    local header = string.format("%s, %d %s %s", day_name, tonumber(d), MONTH_NAMES[tonumber(m)], y)

    return {
        header,
        "",
        string.format("Breakfast: %s", day_data.breakfast or ""),
        string.format("Lunch:     %s", day_data.lunch or ""),
        string.format("Dinner:    %s", day_data.dinner or ""),
        string.format("Snacks:    %s", day_data.snacks or ""),
    }
end

function M.open_day(date_str)
    set_view(render_day(date_str or os.date("%Y-%m-%d")))
end

-- ---------------------------------------------------------------------------
-- Week and month views
-- ---------------------------------------------------------------------------

local COL_W = 10 -- width of each day/cell column

local function pad(s, w)
    s = s or ""
    if #s > w then
        return s:sub(1, w)
    end
    return s .. string.rep(" ", w - #s)
end

local function render_week(week_str)
    local monday_ts = week_monday(week_str)
    -- Build per-column plan data keyed by Sun-first column index
    local day_data = {}
    for col = 1, 7 do
        local ts = monday_ts + COL_TO_MON_OFFSET[col] * 86400
        local wk = iso_week(ts)
        local plan = load_plan(wk)
        day_data[col] = plan[weekday_lower(ts)] or {}
    end

    -- Header row: label col + 7 day abbreviations
    local header = string.rep(" ", COL_W)
    for _, abbr in ipairs(DAY_ABBR) do
        header = header .. pad(abbr, COL_W)
    end

    local lines = { week_str, "", header }
    for _, meal in ipairs(MEALS) do
        local row = pad(meal, COL_W)
        for i = 1, 7 do
            local val = day_data[i][meal:lower()] or "-"
            row = row .. pad(val, COL_W)
        end
        table.insert(lines, row)
    end
    return lines
end

function M.open_week(week_str)
    set_view(render_week(week_str or iso_week(os.time())))
end

local function days_in_month(y, m)
    return os.date("*t", os.time({ year = y, month = m + 1, day = 0, hour = 12 })).day
end

local function render_month(month_str)
    local y, m = month_str:match("^(%d%d%d%d)-(%d%d)$")
    y, m = tonumber(y), tonumber(m)
    local total_days = days_in_month(y, m)

    -- Cache plans we load so we don't re-read files per day
    local plan_cache = {}
    local function get_plan(week_str)
        if not plan_cache[week_str] then
            plan_cache[week_str] = load_plan(week_str)
        end
        return plan_cache[week_str]
    end

    -- Column header row
    local col_header = ""
    for _, abbr in ipairs(DAY_ABBR) do
        col_header = col_header .. pad(abbr, COL_W)
    end

    local lines = { MONTH_NAMES[m] .. " " .. y, "", col_header }

    -- Build calendar: each week is two lines (day numbers + dinner)
    local current_row_nums = {}   -- day numbers for current row (nil = empty)
    local current_row_meals = {}  -- dinner values for current row

    local function flush_row()
        local num_line = ""
        local meal_line = ""
        for col = 1, 7 do
            if current_row_nums[col] then
                num_line = num_line .. pad(tostring(current_row_nums[col]), COL_W)
                meal_line = meal_line .. pad(current_row_meals[col] or "", COL_W)
            else
                num_line = num_line .. string.rep(" ", COL_W)
                meal_line = meal_line .. string.rep(" ", COL_W)
            end
        end
        table.insert(lines, num_line)
        table.insert(lines, meal_line)
        current_row_nums = {}
        current_row_meals = {}
    end

    for day = 1, total_days do
        local ts = os.time({ year = y, month = m, day = day, hour = 12 })
        local col = WDAY_TO_COL[tonumber(os.date("%u", ts))]

        -- When we reach Sunday (col 1) and it's not day 1, flush the previous row
        if col == 1 and day > 1 then
            flush_row()
        end

        local week_str = iso_week(ts)
        local plan = get_plan(week_str)
        local day_key = weekday_lower(ts)
        local dinner = (plan[day_key] or {}).dinner

        current_row_nums[col] = day
        current_row_meals[col] = dinner
    end
    -- Flush the last partial row
    flush_row()

    return lines
end

function M.open_month(month_str)
    set_view(render_month(month_str or os.date("%Y-%m")))
end

-- ---------------------------------------------------------------------------
-- Existing functionality
-- ---------------------------------------------------------------------------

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

function M.open_recipes()
    local bufnr = vim.fn.bufnr(RECIPES_BUFFER_NAME)

    if bufnr == -1 then
        bufnr = vim.api.nvim_create_buf(true, true)
        vim.api.nvim_buf_set_name(bufnr, RECIPES_BUFFER_NAME)
        vim.api.nvim_set_option_value("buftype", "nofile", { buf = bufnr })
    end

    vim.api.nvim_set_option_value("modifiable", true, { buf = bufnr })
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, recipe_names())
    vim.api.nvim_set_option_value("modifiable", false, { buf = bufnr })

    vim.api.nvim_set_current_buf(bufnr)
end

function M.new_recipe(name)
    local path = config.recipes_dir .. "/" .. name .. ".yaml"
    vim.fn.mkdir(config.recipes_dir, "p")
    vim.fn.writefile({ "name: " .. name, "ingredients: []", "instructions: []" }, path)
    vim.cmd("edit " .. vim.fn.fnameescape(path))
end

return M
