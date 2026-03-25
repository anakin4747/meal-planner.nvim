local tmp_db   = vim.fn.tempname() .. ".db"
local tmp_repo = vim.fn.tempname()

describe("meal-planner sync", function()
    local db
    local sync

    before_each(function()
        -- Set up a bare git repo to act as the data repo
        vim.fn.mkdir(tmp_repo, "p")
        vim.fn.system("git -C " .. vim.fn.shellescape(tmp_repo) .. " init")
        vim.fn.system("git -C " .. vim.fn.shellescape(tmp_repo) .. " config user.email 'test@test.com'")
        vim.fn.system("git -C " .. vim.fn.shellescape(tmp_repo) .. " config user.name 'Test'")

        db = require("meal-planner.db").new(tmp_db)
        db:init()

        sync = require("meal-planner.sync").new(tmp_db, tmp_repo)
    end)

    after_each(function()
        vim.fn.delete(tmp_db)
        vim.fn.delete(tmp_repo, "rf")
        package.loaded["meal-planner.db"]   = nil
        package.loaded["meal-planner.sync"] = nil
    end)

    it("exports a recipes.sql file into the data repo", function()
        db:upsert_meal({
            id = 1, name = "Pasta", category = "Pasta", area = "Italian",
            instructions = "Cook it.", thumbnail_url = nil, youtube_url = nil,
            source_url = nil, tags = nil, source = "themealdb",
        })
        sync:export()
        assert.equals(1, vim.fn.filereadable(tmp_repo .. "/recipes.sql"))
    end)

    it("recipes.sql contains the meal name", function()
        db:upsert_meal({
            id = 1, name = "Pasta", category = "Pasta", area = "Italian",
            instructions = "Cook it.", thumbnail_url = nil, youtube_url = nil,
            source_url = nil, tags = nil, source = "themealdb",
        })
        sync:export()
        local content = table.concat(vim.fn.readfile(tmp_repo .. "/recipes.sql"), "\n")
        assert.truthy(content:find("Pasta"))
    end)

    it("commits the exported sql file", function()
        db:upsert_meal({
            id = 1, name = "Soup", category = "Starter", area = "British",
            instructions = "Boil.", thumbnail_url = nil, youtube_url = nil,
            source_url = nil, tags = nil, source = "themealdb",
        })
        sync:export()
        sync:commit("test: add soup")
        local log = vim.fn.system("git -C " .. vim.fn.shellescape(tmp_repo) .. " log --oneline")
        assert.truthy(log:find("test: add soup"))
    end)

    it("commit returns true on success", function()
        db:upsert_meal({
            id = 2, name = "Salad", category = "Side", area = "British",
            instructions = "Toss.", thumbnail_url = nil, youtube_url = nil,
            source_url = nil, tags = nil, source = "themealdb",
        })
        sync:export()
        local ok = sync:commit("test: add salad")
        assert.is_true(ok)
    end)

    it("commit returns false when there is nothing to commit", function()
        db:upsert_meal({
            id = 3, name = "Rice", category = "Side", area = "Asian",
            instructions = "Boil.", thumbnail_url = nil, youtube_url = nil,
            source_url = nil, tags = nil, source = "themealdb",
        })
        sync:export()
        sync:commit("first")
        -- No changes since last commit
        local ok = sync:commit("second")
        assert.is_false(ok)
    end)
end)
