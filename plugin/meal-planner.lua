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
}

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
end, { nargs = "+" })
