local M = {}

local Sync = {}
Sync.__index = Sync

local DUMP_FILE = "recipes.sql"

local function git(repo, args)
    local cmd = string.format("git -C %s %s 2>&1", vim.fn.shellescape(repo), args)
    return vim.fn.system(cmd)
end

function Sync:export()
    vim.fn.mkdir(self.repo, "p")
    local out_path = self.repo .. "/" .. DUMP_FILE
    local cmd = string.format(
        "sqlite3 %s .dump > %s 2>&1",
        vim.fn.shellescape(self.db_path),
        vim.fn.shellescape(out_path)
    )
    vim.fn.system(cmd)
end

function Sync:commit(message)
    git(self.repo, "add " .. vim.fn.shellescape(DUMP_FILE))
    local status = git(self.repo, "status --porcelain")
    if status:match("^%s*$") then
        return false
    end
    local needs_identity = git(self.repo, "config user.email"):match("^%s*$")
    if needs_identity then
        git(self.repo, "config user.email 'meal-planner@localhost'")
        git(self.repo, "config user.name 'meal-planner'")
    end
    local result = git(self.repo, "commit -m " .. vim.fn.shellescape(message))
    return result:find("master\\.\\.\\.") ~= nil
        or result:find("%[") ~= nil
end

function Sync:push()
    git(self.repo, "push")
end

function M.new(db_path, repo)
    return setmetatable({ db_path = db_path, repo = repo }, Sync)
end

return M
