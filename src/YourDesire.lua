-- ─────────────── ✦ Rivals - Your Desire (Launcher) ✦ ───────────────
--  Created by: Yuki
--  Maintained by: Yuki
--  DM on Discord for requests: kazekan_.
-- ────────────────────────────────────────────────────────────────────

-- Your Desire doesn't work on low-end executors
if type(identifyexecutor) == "function" then
    local ok, executorName = pcall(identifyexecutor)
    if ok and type(executorName) == "string" then
        local name = executorName:lower()
        if name == "xeno" or name == "solara" then
            warn("[YourDesire] Your executor (" .. executorName .. ") is not supported.")
            return
        end
    end
end


local MISC_CONFIG_URL = "https://raw.githubusercontent.com/iwantcoding/Your-Desire/main/misc.json"

local isfileLocal = type(isfile) == "function" and isfile or nil
local readfileLocal = type(readfile) == "function" and readfile or nil
local loadstringLocal = type(loadstring) == "function" and loadstring or nil
local setfenvLocal = type(setfenv) == "function" and setfenv or nil
local getrenvLocal = type(getrenv) == "function" and getrenv or nil

local envAPI = {
    isfile = isfileLocal,
    readfile = readfileLocal,
    writefile = type(writefile) == "function" and writefile or nil,
    gethui = type(gethui) == "function" and gethui or nil,
    Drawing = Drawing,
    mousemoverel = type(mousemoverel) == "function" and mousemoverel or nil,
    mouse1press = type(mouse1press) == "function" and mouse1press or nil,
    mouse1release = type(mouse1release) == "function" and mouse1release or nil,
    -- request is sUNC defined? but we should check for the other ones anyway, some executors might implement them and not this one
    request = (type(http_request) == "function" and http_request)
        or (type(request) == "function" and request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
        or (type(http) == "table" and type(http.request) == "function" and http.request)
        or nil,
    hookfunction = type(hookfunction) == "function" and hookfunction or nil,
    hookmetamethod = type(hookmetamethod) == "function" and hookmetamethod or nil,
    getnamecallmethod = type(getnamecallmethod) == "function" and getnamecallmethod or nil,
    newcclosure = type(newcclosure) == "function" and newcclosure or nil,
    getconnections = type(getconnections) == "function" and getconnections or nil,
}

-- not all executors support these, so we check and if missing return

--[[
- Some executors stub these  instead of leaving them as nil, meaning 
-- that even if this passes the script might still fail regardless if the check passes
]]
local REQUIRED_ENV = {
    "isfile",
    "readfile",
    "writefile",
    "gethui",
    "Drawing",
    "mousemoverel",
    "mouse1press",
    "mouse1release",
    "request",
    "hookfunction",
    "hookmetamethod",
    "getnamecallmethod",
    "newcclosure",
    "getconnections",
}

do
    local missing = {}
    for _, key in ipairs(REQUIRED_ENV) do
        if envAPI[key] == nil then
            table.insert(missing, key)
        end
    end

    -- loadstring is required by loadChunk() but is not part of envAPI
    if loadstringLocal == nil then
        table.insert(missing, "loadstring")
    end

    if #missing > 0 then
        warn("[YourDesire] Your executor is missing required environment functions: "
            .. table.concat(missing, ", ")
            .. " — script will not run.")
        return
    end
end

---------------------------------------------------------------------------

local function httpGet(url)
    local ok, res = pcall(function()
        return envAPI.request({
            Url = url,
            Method = "GET",
        })
    end)

    if not ok then
        error("[YourDesire] request() failed for " .. url .. ": " .. tostring(res), 2)
    end

    if type(res) ~= "table" then
        error("[YourDesire] request() returned invalid response for " .. url .. ": " .. tostring(res), 2)
    end

    local status = res.StatusCode or res.Status or res.statusCode
    local body = res.Body or res.body

    if status and (status < 200 or status >= 300) then
        error("[YourDesire] HTTP " .. tostring(status) .. " fetching " .. url, 2)
    end

    if type(body) ~= "string" or #body == 0 then
        error("[YourDesire] Empty response body for " .. url, 2)
    end

    return body, status
end

local miscConfig
do
    local body = httpGet(MISC_CONFIG_URL)
    local ok, decoded = pcall(function()
        return game:GetService("HttpService"):JSONDecode(body)
    end)
    if not ok then
        error("[YourDesire] Failed to decode misc.json: " .. tostring(decoded), 2)
    end
    miscConfig = decoded
end

-- i know its simple and can be removed from the script, but this is just convenience for me.
if miscConfig.scriptState ~= true then
    warn("Your Desire is temporarily disabled for review, take a break and come back after a bit.")
    return
end

local renv = (getrenvLocal and getrenvLocal()) or _G
local cleanEnv = setmetatable({}, { __index = renv })

if setfenvLocal then
    setfenvLocal(1, cleanEnv)
end

local MODE = "Online" -- "Online" | "Offline"

local GITHUB_BASE = "https://raw.githubusercontent.com/iwantcoding/Your-Desire/main/src/"
local LOCAL_BASE = "YourDesire/"
local DEV_CONFIG_FILE = "YourDesire.dev.json"

if isfileLocal and readfileLocal and isfileLocal(DEV_CONFIG_FILE) then
    local ok, devConfig = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfileLocal(DEV_CONFIG_FILE))
    end)
    if ok and type(devConfig) == "table" and devConfig.forceOffline == true then
        MODE = "Offline"
    end
end

local function fetchSource(fileName)
    if MODE == "Offline" then
        assert(
            isfileLocal and readfileLocal,
            "[YourDesire] Your executor doesn't support readfile/isfile, offline mode will not work"
        )
        local path = LOCAL_BASE .. fileName
        assert(isfileLocal(path), "[YourDesire] Offline file not found in workspace: " .. path)
        return readfileLocal(path)
    elseif MODE == "Online" then
        return httpGet(GITHUB_BASE .. fileName)
    else
        error("[YourDesire] Invalid mode: " .. tostring(MODE) .. " (expected 'Online' or 'Offline')", 2)
    end
end

local function loadChunk(fileName)
    local src = fetchSource(fileName)
    assert(type(src) == "string" and #src > 0, "[YourDesire] Empty source for " .. fileName)

    local fn, err = loadstringLocal(src, "@" .. fileName)
    if not fn then
        error("[YourDesire] Syntax error in " .. fileName .. ": " .. tostring(err), 2)
    end
    if setfenvLocal then
        setfenvLocal(fn, cleanEnv)
    end
    return fn
end

-- need to execute in a given order so it works
local iconsChunk = loadChunk("Icons.lua")
local Icons = iconsChunk()
assert(type(Icons) == "table", "[YourDesire] Icons.lua did not return an Icons table")

local uiChunk = loadChunk("UI.lua")
local UI = uiChunk(Icons, envAPI)
assert(type(UI) == "table", "[YourDesire] UI.lua did not return a UI table")

local mainChunk = loadChunk("Main.lua")
mainChunk(UI, envAPI)
