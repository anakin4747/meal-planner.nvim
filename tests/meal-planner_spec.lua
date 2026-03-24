local meal_planner = require("meal-planner")

describe("meal-planner", function()
    it("has a setup function", function()
        assert.is_function(meal_planner.setup)
    end)

    it("setup returns nil", function()
        assert.is_nil(meal_planner.setup({}))
    end)
end)
