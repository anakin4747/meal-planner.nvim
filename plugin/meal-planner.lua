local subcommands = {
    open = function(_args)
        require("meal-planner").open()
    end,
    recipes = function(_args)
        require("meal-planner").open_recipes()
    end,
    ["new-recipe"] = function(args)
        require("meal-planner").new_recipe(args[1])
    end,
    day = function(args)
        require("meal-planner").open_day(args[1])
    end,
    week = function(args)
        require("meal-planner").open_week(args[1])
    end,
    month = function(args)
        require("meal-planner").open_month(args[1])
    end,
    sync = function(_args)
        require("meal-planner").sync_recipes()
    end,
}

local function complete(arglead, cmdline, _)
    if cmdline:match("^MealPlanner%s+%S+%s") then
        return {}
    end
    local matches = {}
    for name in pairs(subcommands) do
        if name:sub(1, #arglead) == arglead then
            table.insert(matches, name)
        end
    end
    table.sort(matches)
    return matches
end

vim.api.nvim_create_user_command("MealPlanner", function(opts)
    local fargs = opts.fargs
    local subcmd = fargs[1]
    local args = vim.list_slice(fargs, 2)
    local handler = subcommands[subcmd]

    if not handler then
        vim.notify("MealPlanner: unknown subcommand: " .. tostring(subcmd), vim.log.levels.ERROR)
        return
    end

    handler(args)
end, { nargs = "+", complete = complete })
