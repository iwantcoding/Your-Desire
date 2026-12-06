-- ─────────────── ✦ Rivals - Your Desire (Launcher) ✦ ───────────────
--  Created by: Yuki
--  Maintained by: Yuki
--  DM on Discord for requests: kazekan_.
-- ────────────────────────────────────────────────────────────────────

local canUse = false

if not canUse then
    warn("Your Desire is temporarily down and does not work, please wait for an update before trying again")
    return
end

local MODE = "Online" -- "Online" | "Offline"

local GITHUB_BASE = "https://raw.githubusercontent.com/iwantcoding/Your-Desire/main/src/"
local LOCAL_BASE = "YourDesire/"
local DEV_CONFIG_FILE = "YourDesire.dev.json"

if type(isfile) == "function" and type(readfile) == "function" and isfile(DEV_CONFIG_FILE) then
    local ok, devConfig = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile(DEV_CONFIG_FILE))
    end)
    if ok and type(devConfig) == "table" and devConfig.forceOffline == true then
        MODE = "Offline"
    end
end

local function fetchSource(fileName)
    if MODE == "Offline" then
        assert(
            type(isfile) == "function" and type(readfile) == "function",
            "[YourDesire] Your executor doesn't support readfile/isfile, offline mode will not work"
        )
        local path = LOCAL_BASE .. fileName
        assert(isfile(path), "[YourDesire] Offline file not found in workspace: " .. path)
        return readfile(path)
    elseif MODE == "Online" then
        return game:HttpGet(GITHUB_BASE .. fileName)
    else
        error("[YourDesire] Invalid mode: " .. tostring(MODE) .. " (expected 'Online' or 'Offline')", 2)
    end
end

local function loadChunk(fileName)
    local src = fetchSource(fileName)
    assert(type(src) == "string" and #src > 0, "[YourDesire] Empty source for " .. fileName)

    local fn, err = loadstring(src, "@" .. fileName)
    if not fn then
        error("[YourDesire] Syntax error in " .. fileName .. ": " .. tostring(err), 2)
    end
    return fn
end

-- need to execute in a given order so it works
local iconsChunk = loadChunk("Icons.lua")
local Icons = iconsChunk()
assert(type(Icons) == "table", "[YourDesire] Icons.lua did not return an Icons table")

local uiChunk = loadChunk("UI.lua")
local UI = uiChunk(Icons)
assert(type(UI) == "table", "[YourDesire] UI.lua did not return a UI table")

local mainChunk = loadChunk("Main.lua")
mainChunk(UI)