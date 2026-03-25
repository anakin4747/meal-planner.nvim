vim.opt.rtp:prepend(".")
vim.cmd("runtime! plugin/*.lua")

local dev_dir = vim.fn.tempname() .. "-meal-planner-dev"
vim.fn.mkdir(dev_dir, "p")

require("meal-planner").setup({
    recipes_dir = dev_dir .. "/recipes",
    plans_dir   = dev_dir .. "/plans",
    db_path     = dev_dir .. "/recipes.db",
    data_repo   = dev_dir .. "/data-repo",
})
