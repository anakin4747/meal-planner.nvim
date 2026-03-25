local M = {}

local SCHEMA = [[
CREATE TABLE IF NOT EXISTS meals (
    id            INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    category      TEXT,
    area          TEXT,
    instructions  TEXT,
    thumbnail_url TEXT,
    youtube_url   TEXT,
    source_url    TEXT,
    tags          TEXT,
    source        TEXT DEFAULT 'themealdb',
    modified      INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS ingredients (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    meal_id  INTEGER NOT NULL REFERENCES meals(id) ON DELETE CASCADE,
    name     TEXT NOT NULL,
    measure  TEXT
);
]]

-- Execute one or more SQL statements against the database file.
local function exec(db_path, sql)
    local cmd = string.format("sqlite3 %s %s",
        vim.fn.shellescape(db_path),
        vim.fn.shellescape(sql))
    return vim.fn.system(cmd)
end

-- Execute SQL and return rows as a list of tables keyed by column name.
-- col_names must be provided in the same order as the SELECT columns.
local function query(db_path, sql, col_names)
    local cmd = string.format("sqlite3 -separator '\t' %s %s",
        vim.fn.shellescape(db_path),
        vim.fn.shellescape(sql))
    local output = vim.fn.system(cmd)
    local rows = {}
    for line in (output .. "\n"):gmatch("([^\n]*)\n") do
        if line ~= "" then
            local row = {}
            local i = 1
            for field in (line .. "\t"):gmatch("([^\t]*)\t") do
                row[col_names[i]] = field
                i = i + 1
            end
            table.insert(rows, row)
        end
    end
    return rows
end

local Db = {}
Db.__index = Db

function Db:init()
    vim.fn.mkdir(vim.fn.fnamemodify(self.path, ":h"), "p")
    exec(self.path, SCHEMA)
end

function Db:upsert_meal(meal)
    local sql = string.format(
        [[INSERT INTO meals (id, name, category, area, instructions,
            thumbnail_url, youtube_url, source_url, tags, source, modified)
          VALUES (%d, %s, %s, %s, %s, %s, %s, %s, %s, %s, 0)
          ON CONFLICT(id) DO UPDATE SET
            name          = excluded.name,
            category      = excluded.category,
            area          = excluded.area,
            instructions  = excluded.instructions,
            thumbnail_url = excluded.thumbnail_url,
            youtube_url   = excluded.youtube_url,
            source_url    = excluded.source_url,
            tags          = excluded.tags,
            source        = excluded.source;]],
        meal.id,
        meal.name          and ("'" .. meal.name:gsub("'", "''") .. "'")          or "NULL",
        meal.category      and ("'" .. meal.category:gsub("'", "''") .. "'")      or "NULL",
        meal.area          and ("'" .. meal.area:gsub("'", "''") .. "'")          or "NULL",
        meal.instructions  and ("'" .. meal.instructions:gsub("'", "''") .. "'")  or "NULL",
        meal.thumbnail_url and ("'" .. meal.thumbnail_url:gsub("'", "''") .. "'") or "NULL",
        meal.youtube_url   and ("'" .. meal.youtube_url:gsub("'", "''") .. "'")   or "NULL",
        meal.source_url    and ("'" .. meal.source_url:gsub("'", "''") .. "'")    or "NULL",
        meal.tags          and ("'" .. meal.tags:gsub("'", "''") .. "'")          or "NULL",
        meal.source        and ("'" .. meal.source:gsub("'", "''") .. "'")        or "NULL"
    )
    exec(self.path, sql)
end

function Db:upsert_ingredients(meal_id, ingredients)
    local sql = string.format("DELETE FROM ingredients WHERE meal_id = %d;", meal_id)
    for _, ing in ipairs(ingredients) do
        sql = sql .. string.format(
            "INSERT INTO ingredients (meal_id, name, measure) VALUES (%d, %s, %s);",
            meal_id,
            ing.name    and ("'" .. ing.name:gsub("'", "''") .. "'")    or "NULL",
            ing.measure and ("'" .. ing.measure:gsub("'", "''") .. "'") or "NULL"
        )
    end
    exec(self.path, sql)
end

function Db:get_meal(id)
    local rows = query(self.path,
        string.format("SELECT id, name, category, area, instructions, thumbnail_url, youtube_url, source_url, tags, source, modified FROM meals WHERE id = %d;", id),
        { "id", "name", "category", "area", "instructions", "thumbnail_url", "youtube_url", "source_url", "tags", "source", "modified" }
    )
    if #rows == 0 then return nil end
    local row = rows[1]
    row.id       = tonumber(row.id)
    row.modified = tonumber(row.modified)
    return row
end

function Db:get_ingredients(meal_id)
    return query(self.path,
        string.format("SELECT id, meal_id, name, measure FROM ingredients WHERE meal_id = %d ORDER BY id;", meal_id),
        { "id", "meal_id", "name", "measure" }
    )
end

function Db:count_meals()
    local rows = query(self.path, "SELECT COUNT(*) FROM meals;", { "count" })
    if #rows == 0 then return 0 end
    return tonumber(rows[1].count) or 0
end

function Db:set_modified(id, flag)
    exec(self.path, string.format(
        "UPDATE meals SET modified = %d WHERE id = %d;",
        flag and 1 or 0, id
    ))
end

function M.new(db_path)
    return setmetatable({ path = db_path }, Db)
end

return M
