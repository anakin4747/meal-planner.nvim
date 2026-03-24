vim.api.nvim_create_user_command("MealPlanner", function()
    require("meal-planner").open()
end, {})

vim.api.nvim_create_user_command("MealPlannerRecipes", function()
    require("meal-planner").open_recipes()
end, {})

vim.api.nvim_create_user_command("MealPlannerNewRecipe", function(opts)
    require("meal-planner").new_recipe(opts.args)
end, { nargs = 1 })
