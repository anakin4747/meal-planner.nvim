vim.api.nvim_create_user_command("MealPlanner", function()
    require("meal-planner").open()
end, {})
