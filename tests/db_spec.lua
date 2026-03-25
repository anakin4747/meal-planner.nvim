local tmp_db = vim.fn.tempname() .. ".db"

describe("meal-planner db", function()
    local db

    before_each(function()
        db = require("meal-planner.db").new(tmp_db)
        db:init()
    end)

    after_each(function()
        vim.fn.delete(tmp_db)
        package.loaded["meal-planner.db"] = nil
    end)

    it("creates the meals table", function()
        local result = vim.fn.system(
            string.format("sqlite3 %s \".tables\"", vim.fn.shellescape(tmp_db))
        )
        assert.truthy(result:match("meals"))
    end)

    it("creates the ingredients table", function()
        local result = vim.fn.system(
            string.format("sqlite3 %s \".tables\"", vim.fn.shellescape(tmp_db))
        )
        assert.truthy(result:match("ingredients"))
    end)

    it("inserts a meal and retrieves it by id", function()
        db:upsert_meal({
            id = 1,
            name = "Pasta",
            category = "Pasta",
            area = "Italian",
            instructions = "Boil water. Cook pasta.",
            thumbnail_url = "https://example.com/pasta.jpg",
            youtube_url = nil,
            source_url = nil,
            tags = "easy",
            source = "themealdb",
        })
        local meal = db:get_meal(1)
        assert.equals("Pasta", meal.name)
        assert.equals("Italian", meal.area)
        assert.equals("themealdb", meal.source)
        assert.equals(0, meal.modified)
    end)

    it("inserts ingredients for a meal", function()
        db:upsert_meal({
            id = 2,
            name = "Tacos",
            category = "Miscellaneous",
            area = "Mexican",
            instructions = "Assemble tacos.",
            thumbnail_url = nil,
            youtube_url = nil,
            source_url = nil,
            tags = nil,
            source = "themealdb",
        })
        db:upsert_ingredients(2, {
            { name = "tortilla", measure = "2" },
            { name = "beef",     measure = "200g" },
        })
        local ingredients = db:get_ingredients(2)
        assert.equals(2, #ingredients)
        assert.equals("tortilla", ingredients[1].name)
        assert.equals("200g", ingredients[2].measure)
    end)

    it("replaces ingredients on upsert", function()
        db:upsert_meal({
            id = 3,
            name = "Soup",
            category = "Starter",
            area = "British",
            instructions = "Boil.",
            thumbnail_url = nil,
            youtube_url = nil,
            source_url = nil,
            tags = nil,
            source = "themealdb",
        })
        db:upsert_ingredients(3, { { name = "water", measure = "1L" } })
        db:upsert_ingredients(3, { { name = "stock", measure = "500ml" }, { name = "salt", measure = "pinch" } })
        local ingredients = db:get_ingredients(3)
        assert.equals(2, #ingredients)
        assert.equals("stock", ingredients[1].name)
    end)

    it("counts total meals", function()
        db:upsert_meal({ id = 10, name = "A", category = "", area = "", instructions = "",
            thumbnail_url = nil, youtube_url = nil, source_url = nil, tags = nil, source = "themealdb" })
        db:upsert_meal({ id = 11, name = "B", category = "", area = "", instructions = "",
            thumbnail_url = nil, youtube_url = nil, source_url = nil, tags = nil, source = "themealdb" })
        assert.equals(2, db:count_meals())
    end)

    it("marks a meal as modified", function()
        db:upsert_meal({
            id = 4,
            name = "Salad",
            category = "Side",
            area = "British",
            instructions = "Toss.",
            thumbnail_url = nil,
            youtube_url = nil,
            source_url = nil,
            tags = nil,
            source = "themealdb",
        })
        db:set_modified(4, true)
        local meal = db:get_meal(4)
        assert.equals(1, meal.modified)
    end)
end)
