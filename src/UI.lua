-- ─────────────── ✦ Rivals - Your Desire (UI) ✦ ───────────────
--  Created by: Yuki
--  Maintained by: Yuki
--  DM on Discord for requests: kazekan_.
-- ────────────────────────────────────────────────────────────────

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer

---------------------------------------------------------------------------
-- ** Public & Internal Registries ** --
---------------------------------------------------------------------------

local ToggleAPI = setmetatable({}, { __mode = "k" })
local DropdownAPI = setmetatable({}, { __mode = "k" })
local KeybindAPI = setmetatable({}, { __mode = "k" })
local SliderAPI = setmetatable({}, { __mode = "k" })
local ButtonAPI = setmetatable({}, { __mode = "k" })
local ColorPickerAPI = setmetatable({}, { __mode = "k" })

local UI = {}
local Controls = {}
local UIHelpers = {
    isUnloading = false,
}

---------------------------------------------------------------------------
-- ** Safe Parent Helper ** --
---------------------------------------------------------------------------

local function getGuiParent()
    local ok = pcall(function()
        return CoreGui.Name
    end)
    if ok then
        return CoreGui
    end
    if localPlayer then
        return localPlayer:WaitForChild("PlayerGui")
    end
    return CoreGui
end

local GUI_PARENT = getGuiParent()

---------------------------------------------------------------------------
-- ** Semantic Theme Engine ** --
---------------------------------------------------------------------------

local COLORS = {
    bg = Color3.fromRGB(20, 18, 30),
    panel = Color3.fromRGB(28, 24, 38),
    panelAlt = Color3.fromRGB(38, 30, 50),
    panelDark = Color3.fromRGB(18, 16, 25),
    divider = Color3.fromRGB(70, 50, 80),
    accent = Color3.fromRGB(200, 80, 180),
    accentHover = Color3.fromRGB(220, 100, 200),
    text = Color3.fromRGB(240, 240, 245),
    textDim = Color3.fromRGB(180, 170, 190),
    tabText = Color3.fromRGB(220, 200, 230),
    highlight = Color3.fromRGB(90, 70, 100),
    white = Color3.fromRGB(255, 255, 255),
    close = Color3.fromRGB(255, 200, 200),
    closeHover = Color3.fromRGB(255, 120, 150),
}

local function shallowCopy(t)
    local out = {}
    for k, v in pairs(t) do
        out[k] = v
    end
    return out
end

local THEME_NAMES = {
    "Your Desire",
    "Gilded Crown",
    "Blue Hour",
    "Verdant Pulse",
    "Crimson Dusk",
    "Slate Steel",
}

local THEMES = {
    ["Your Desire"] = shallowCopy(COLORS),
    ["Gilded Crown"] = {
        bg = Color3.fromRGB(18, 16, 20),
        panel = Color3.fromRGB(34, 28, 24),
        panelAlt = Color3.fromRGB(46, 40, 36),
        panelDark = Color3.fromRGB(14, 12, 10),
        divider = Color3.fromRGB(120, 90, 50),
        accent = Color3.fromRGB(220, 180, 80),
        accentHover = Color3.fromRGB(240, 200, 120),
        text = Color3.fromRGB(250, 245, 235),
        textDim = Color3.fromRGB(190, 170, 150),
        tabText = Color3.fromRGB(230, 210, 190),
        highlight = Color3.fromRGB(100, 90, 70),
        white = Color3.fromRGB(255, 255, 255),
        close = Color3.fromRGB(255, 220, 200),
        closeHover = Color3.fromRGB(255, 160, 120),
    },
    ["Blue Hour"] = {
        bg = Color3.fromRGB(12, 18, 30),
        panel = Color3.fromRGB(20, 28, 42),
        panelAlt = Color3.fromRGB(28, 36, 52),
        panelDark = Color3.fromRGB(8, 10, 16),
        divider = Color3.fromRGB(60, 80, 110),
        accent = Color3.fromRGB(80, 160, 220),
        accentHover = Color3.fromRGB(110, 190, 240),
        text = Color3.fromRGB(235, 245, 255),
        textDim = Color3.fromRGB(170, 190, 210),
        tabText = Color3.fromRGB(200, 220, 240),
        highlight = Color3.fromRGB(40, 60, 80),
        white = Color3.fromRGB(255, 255, 255),
        close = Color3.fromRGB(255, 200, 200),
        closeHover = Color3.fromRGB(255, 120, 150),
    },
    ["Verdant Pulse"] = {
        bg = Color3.fromRGB(14, 28, 20),
        panel = Color3.fromRGB(24, 44, 34),
        panelAlt = Color3.fromRGB(32, 56, 42),
        panelDark = Color3.fromRGB(10, 18, 12),
        divider = Color3.fromRGB(50, 100, 70),
        accent = Color3.fromRGB(80, 200, 120),
        accentHover = Color3.fromRGB(110, 230, 150),
        text = Color3.fromRGB(235, 250, 240),
        textDim = Color3.fromRGB(170, 200, 180),
        tabText = Color3.fromRGB(200, 230, 210),
        highlight = Color3.fromRGB(40, 70, 50),
        white = Color3.fromRGB(255, 255, 255),
        close = Color3.fromRGB(255, 200, 200),
        closeHover = Color3.fromRGB(255, 120, 150),
    },
    ["Crimson Dusk"] = {
        bg = Color3.fromRGB(30, 16, 18),
        panel = Color3.fromRGB(45, 24, 28),
        panelAlt = Color3.fromRGB(56, 32, 38),
        panelDark = Color3.fromRGB(20, 10, 12),
        divider = Color3.fromRGB(100, 60, 70),
        accent = Color3.fromRGB(220, 80, 100),
        accentHover = Color3.fromRGB(240, 120, 140),
        text = Color3.fromRGB(250, 235, 240),
        textDim = Color3.fromRGB(200, 170, 180),
        tabText = Color3.fromRGB(230, 200, 210),
        highlight = Color3.fromRGB(80, 40, 50),
        white = Color3.fromRGB(255, 255, 255),
        close = Color3.fromRGB(255, 200, 200),
        closeHover = Color3.fromRGB(255, 120, 150),
    },
    ["Slate Steel"] = {
        bg = Color3.fromRGB(20, 24, 28),
        panel = Color3.fromRGB(32, 38, 46),
        panelAlt = Color3.fromRGB(42, 50, 60),
        panelDark = Color3.fromRGB(16, 18, 22),
        divider = Color3.fromRGB(70, 85, 100),
        accent = Color3.fromRGB(140, 180, 220),
        accentHover = Color3.fromRGB(170, 210, 255),
        text = Color3.fromRGB(235, 240, 245),
        textDim = Color3.fromRGB(170, 185, 200),
        tabText = Color3.fromRGB(200, 215, 230),
        highlight = Color3.fromRGB(50, 70, 90),
        white = Color3.fromRGB(255, 255, 255),
        close = Color3.fromRGB(255, 200, 200),
        closeHover = Color3.fromRGB(255, 120, 150),
    },
}

local ACTIVE_THEME_NAME = "Your Desire"
local THEME_REGISTRY = {} -- { obj = Instance, props = table?, refresh = fn? }

local function applyBoundProps(inst, props)
    for propName, role in pairs(props) do
        local colorValue
        if type(role) == "function" then
            colorValue = role(COLORS)
        else
            colorValue = COLORS[role]
        end
        if typeof(colorValue) == "Color3" then
            pcall(function()
                inst[propName] = colorValue
            end)
        end
    end
end

local function BindTheme(obj, props, refreshFn)
    if not obj or typeof(obj) ~= "Instance" then return end
    if type(props) == "table" then
        applyBoundProps(obj, props)
    end
    local entry = {
        obj = obj,
        props = (type(props) == "table") and props or nil,
        refresh = (type(refreshFn) == "function") and refreshFn or nil,
    }
    table.insert(THEME_REGISTRY, entry)
    if type(refreshFn) == "function" then
        pcall(refreshFn)
    end
    return entry
end

local function RegisterThemed(obj, refreshFn)
    return BindTheme(obj, nil, refreshFn)
end

local function RefreshThemes()
    for i = #THEME_REGISTRY, 1, -1 do
        local entry = THEME_REGISTRY[i]
        local inst = entry.obj
        if not inst or not inst.Parent then
            table.remove(THEME_REGISTRY, i)
        else
            if entry.props then
                applyBoundProps(inst, entry.props)
            end
            if entry.refresh then
                pcall(entry.refresh)
            end
        end
    end
end

local ThemeChangeListeners = {}
local function ApplyTheme(name)
    local resolvedName = (type(name) == "string" and THEMES[name]) and name or "Your Desire"
    ACTIVE_THEME_NAME = resolvedName
    local palette = THEMES[resolvedName]
    for k, v in pairs(palette) do
        COLORS[k] = v
    end
    RefreshThemes()
    for _, fn in ipairs(ThemeChangeListeners) do
        pcall(fn, resolvedName)
    end
end

---------------------------------------------------------------------------
-- ** Unified Config Store, Debounced Persistence & Named Profiles ** --
---------------------------------------------------------------------------

local CONFIG_FILE = "Rivals-Config.json"
local PROFILES_FILE = "Rivals-Profiles.json"
local DEFAULT_PROFILE = "Default"
local SAVE_DEBOUNCE_SECONDS = 0.35

local function readJsonFile(path)
    if type(readfile) ~= "function" then
        return nil
    end
    if type(isfile) == "function" and not isfile(path) then
        return nil
    end
    local ok, raw = pcall(readfile, path)
    if not ok or type(raw) ~= "string" or raw == "" then
        return nil
    end
    local decOk, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if decOk and type(decoded) == "table" then
        return decoded
    end
    return nil
end

local function writeJsonFile(path, tbl)
    if type(writefile) ~= "function" then
        return false, "writefile is unavailable"
    end
    local encOk, encoded = pcall(function()
        return HttpService:JSONEncode(tbl)
    end)
    if not encOk then
        return false, encoded
    end
    local writeOk, err = pcall(writefile, path, encoded)
    if not writeOk then
        return false, err
    end
    return true
end

local function deepCopy(val)
    if type(val) ~= "table" then return val end
    local copy = {}
    for k, v in pairs(val) do
        copy[k] = deepCopy(v)
    end
    return copy
end

local Config = readJsonFile(CONFIG_FILE) or {}
local NOTIFICATIONS_ENABLED = (type(Config["settings.enableNotifications"]) == "boolean")
    and Config["settings.enableNotifications"] or true

local ProfilesState = readJsonFile(PROFILES_FILE)
if type(ProfilesState) ~= "table" then
    ProfilesState = { active = DEFAULT_PROFILE, profiles = {} }
end
if type(ProfilesState.profiles) ~= "table" then
    ProfilesState.profiles = {}
end
if type(ProfilesState.active) ~= "string" or ProfilesState.active == "" then
    ProfilesState.active = DEFAULT_PROFILE
end
if type(ProfilesState.profiles[DEFAULT_PROFILE]) ~= "table" then
    ProfilesState.profiles[DEFAULT_PROFILE] = deepCopy(Config)
end
if type(ProfilesState.profiles[ProfilesState.active]) ~= "table" then
    ProfilesState.active = DEFAULT_PROFILE
end

-- Sync active profile snapshot on startup if a non-Default profile is active
local ControlRegistry = {} -- list of { control, type, key, default, api, disabledKey }
local ControlByKey = {}
local dirtyConfig = false
local pendingFlushToken = 0
local ProfileChangeListeners = {}

local function syncActiveProfileSnapshot()
    local activeName = ProfilesState.active or DEFAULT_PROFILE
    local snap = {}
    for _, entry in ipairs(ControlRegistry) do
        local val = Config[entry.key]
        if val ~= nil then
            snap[entry.key] = deepCopy(val)
        end
        if entry.disabledKey and Config[entry.disabledKey] ~= nil then
            snap[entry.disabledKey] = Config[entry.disabledKey]
        end
    end
    ProfilesState.profiles[activeName] = snap
end

local function SaveConfig()
    dirtyConfig = false
    syncActiveProfileSnapshot()
    local okCfg, errCfg = writeJsonFile(CONFIG_FILE, Config)
    local okProf, errProf = writeJsonFile(PROFILES_FILE, ProfilesState)
    if not okCfg then
        return false, errCfg
    end
    if not okProf then
        return false, errProf
    end
    return true
end

local function ScheduleSave()
    dirtyConfig = true
    pendingFlushToken = pendingFlushToken + 1
    local token = pendingFlushToken
    task.delay(SAVE_DEBOUNCE_SECONDS, function()
        if UIHelpers.isUnloading then return end
        if token == pendingFlushToken and dirtyConfig then
            local saved, err = SaveConfig()
            if not saved and err then
                warn("Config could not be saved: " .. tostring(err))
            end
        end
    end)
end

local DebugLabelUpdateFn = nil
local function SetConfig(key, value, immediate)
    Config[key] = value
    if key == "settings.enableNotifications" then
        NOTIFICATIONS_ENABLED = not not value
    elseif key == "settings.debugMode" and DebugLabelUpdateFn then
        DebugLabelUpdateFn(not not value)
    end
    if immediate then
        local saved, err = SaveConfig()
        if not saved and err then
            warn("Config could not be saved: " .. tostring(err))
        end
        return saved, err
    end
    ScheduleSave()
    return true
end

local function GetConfig(key, default)
    if Config[key] == nil then
        return default
    end
    return Config[key]
end

---------------------------------------------------------------------------
-- ** Control Type Adapters & Unified BindControl ** --
---------------------------------------------------------------------------

local ADAPTERS = {
    toggle = {
        serialize = function(v)
            return not not v
        end,
        deserialize = function(raw, default)
            if type(raw) == "boolean" then
                return raw
            end
            return not not default
        end,
        formatDebug = function(v)
            return (v and "on" or "off")
        end,
    },
    slider = {
        serialize = function(v)
            return tonumber(v)
        end,
        deserialize = function(raw, default, api)
            local n = tonumber(raw)
            if n == nil then n = default end
            if n == nil then n = api.Min or 0 end
            return math.clamp(n, api.Min, api.Max)
        end,
        formatDebug = function(v)
            return tostring(v)
        end,
    },
    dropdown = {
        serialize = function(sel)
            if type(sel) == "table" and sel.value ~= nil then
                return sel.value
            end
            return sel
        end,
        deserialize = function(raw, default, api)
            if type(raw) == "string" and api.FindIndexByValue then
                local idx = api.FindIndexByValue(raw)
                if idx then return idx end
            elseif type(raw) == "number" then
                return raw
            end
            if type(default) == "string" and api.FindIndexByValue then
                return api.FindIndexByValue(default) or 1
            end
            return default or 1
        end,
        formatDebug = function(v)
            if type(v) == "table" then return tostring(v.value) end
            return tostring(v)
        end,
    },
    colorpicker = {
        serialize = function(col)
            if typeof(col) == "Color3" then
                return { r = col.R, g = col.G, b = col.B }
            end
            return nil
        end,
        deserialize = function(raw, default)
            if typeof(raw) == "Color3" then
                return raw
            end
            if type(raw) == "table" and type(raw.r) == "number" and type(raw.g) == "number" and type(raw.b) == "number" then
                return Color3.new(raw.r, raw.g, raw.b)
            end
            if typeof(default) == "Color3" then
                return default
            end
            return COLORS.accent
        end,
        formatDebug = function(v)
            if typeof(v) == "Color3" then
                return string.format("#%02X%02X%02X", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5))
            end
            if type(v) == "table" and v.r and v.g and v.b then
                return string.format("#%02X%02X%02X", math.floor(v.r * 255 + 0.5), math.floor(v.g * 255 + 0.5), math.floor(v.b * 255 + 0.5))
            end
            return tostring(v)
        end,
    },
    keybind = {
        serialize = function(kc)
            if typeof(kc) == "EnumItem" then
                return kc.Name
            elseif type(kc) == "string" then
                return kc
            end
            return nil
        end,
        deserialize = function(raw, default)
            if type(raw) == "string" and Enum.KeyCode[raw] then
                return Enum.KeyCode[raw]
            end
            if typeof(default) == "EnumItem" and default.EnumType == Enum.KeyCode then
                return default
            elseif type(default) == "string" and Enum.KeyCode[default] then
                return Enum.KeyCode[default]
            end
            return nil
        end,
        formatDebug = function(v)
            if typeof(v) == "EnumItem" then return v.Name end
            return tostring(v or "None")
        end,
    },
}

local function getControlAPI(controlType, frame)
    if controlType == "toggle" then return ToggleAPI[frame]
    elseif controlType == "slider" then return SliderAPI[frame]
    elseif controlType == "dropdown" then return DropdownAPI[frame]
    elseif controlType == "colorpicker" then return ColorPickerAPI[frame]
    elseif controlType == "keybind" then return KeybindAPI[frame]
    end
    return nil
end

local isApplyingFromConfig = false

local function BindControl(frame, controlType, key, default, labelText)
    if not frame or not key then return end
    local adapter = ADAPTERS[controlType]
    local api = getControlAPI(controlType, frame)
    if not adapter or not api then return end

    local disabledKey = (controlType == "keybind") and ("ui.keybinds.disabled." .. key) or nil

    local entry = {
        control = frame,
        type = controlType,
        key = key,
        default = default,
        defaultDisabled = false,
        api = api,
        adapter = adapter,
        disabledKey = disabledKey,
        label = labelText or key,
    }
    table.insert(ControlRegistry, entry)
    ControlByKey[key] = entry

    -- Apply saved or default value without triggering redundant disk write
    isApplyingFromConfig = true
    local raw = GetConfig(key, nil)
    local initial = adapter.deserialize(raw, default, api)
    if initial ~= nil then
        pcall(api.Set, initial, true)
    end
    if disabledKey and type(api.SetDisabled) == "function" then
        local savedDis = GetConfig(disabledKey, false)
        pcall(api.SetDisabled, not not savedDis, true)
    end
    isApplyingFromConfig = false

    -- Ensure initial defaults exist in Config memory without forcing an immediate write unless dirty
    if Config[key] == nil then
        local ser = adapter.serialize(api.Get())
        if ser ~= nil then
            Config[key] = ser
        end
    end

    if type(api.Subscribe) == "function" then
        api.Subscribe(function(val)
            if isApplyingFromConfig then return end
            local ser = adapter.serialize(val)
            if ser ~= nil then
                SetConfig(key, ser)
            end
        end)
    end

    if disabledKey and type(api.SubscribeDisabled) == "function" then
        api.SubscribeDisabled(function(disabled)
            if isApplyingFromConfig then return end
            SetConfig(disabledKey, not not disabled)
        end)
    end
end

local function ApplyAllFromConfig()
    isApplyingFromConfig = true
    for _, entry in ipairs(ControlRegistry) do
        local raw = Config[entry.key]
        local val = entry.adapter.deserialize(raw, entry.default, entry.api)
        if val ~= nil then
            pcall(entry.api.Set, val, false)
        end
        if entry.disabledKey and type(entry.api.SetDisabled) == "function" then
            local dis = Config[entry.disabledKey]
            pcall(entry.api.SetDisabled, dis == true, false)
        end
    end
    isApplyingFromConfig = false
end

local ProfilesAPI = {}

function ProfilesAPI.List()
    local list = { DEFAULT_PROFILE }
    for name, _ in pairs(ProfilesState.profiles) do
        if name ~= DEFAULT_PROFILE and type(name) == "string" then
            table.insert(list, name)
        end
    end
    table.sort(list, function(a, b)
        if a == DEFAULT_PROFILE then return true end
        if b == DEFAULT_PROFILE then return false end
        return a:lower() < b:lower()
    end)
    return list
end

function ProfilesAPI.GetActive()
    return ProfilesState.active or DEFAULT_PROFILE
end

local function notifyProfileChanged()
    local active = ProfilesAPI.GetActive()
    local list = ProfilesAPI.List()
    for _, fn in ipairs(ProfileChangeListeners) do
        pcall(fn, active, list)
    end
end

function ProfilesAPI.Save(name)
    local target = (type(name) == "string" and name ~= "") and name or ProfilesAPI.GetActive()
    ProfilesState.active = target
    SaveConfig()
    notifyProfileChanged()
    return true
end

function ProfilesAPI.Create(name)
    if type(name) ~= "string" then return false, "Invalid profile name" end
    local trimmed = name:match("^%s*(.-)%s*$")
    if trimmed == "" then return false, "Profile name cannot be empty" end
    ProfilesState.active = trimmed
    SaveConfig()
    notifyProfileChanged()
    return true
end

function ProfilesAPI.Load(name)
    if type(name) ~= "string" or type(ProfilesState.profiles[name]) ~= "table" then
        return false, "Profile not found"
    end
    -- Flush current profile snapshot before switching
    syncActiveProfileSnapshot()
    ProfilesState.active = name
    local targetSnap = ProfilesState.profiles[name]
    for _, entry in ipairs(ControlRegistry) do
        if targetSnap[entry.key] ~= nil then
            Config[entry.key] = deepCopy(targetSnap[entry.key])
        else
            Config[entry.key] = entry.adapter.serialize(entry.default)
        end
        if entry.disabledKey then
            Config[entry.disabledKey] = (targetSnap[entry.disabledKey] == true)
        end
    end
    ApplyAllFromConfig()
    SaveConfig()
    notifyProfileChanged()
    return true
end

function ProfilesAPI.Delete(name)
    if type(name) ~= "string" or name == DEFAULT_PROFILE then
        return false, "Cannot delete Default profile"
    end
    if not ProfilesState.profiles[name] then
        return false, "Profile not found"
    end
    ProfilesState.profiles[name] = nil
    if ProfilesState.active == name then
        return ProfilesAPI.Load(DEFAULT_PROFILE)
    end
    SaveConfig()
    notifyProfileChanged()
    return true
end

function ProfilesAPI.ResetToDefaults()
    for _, entry in ipairs(ControlRegistry) do
        local defVal = entry.default
        if entry.type == "colorpicker" and typeof(defVal) ~= "Color3" then
            defVal = THEMES["Your Desire"].accent
        end
        local ser = entry.adapter.serialize(defVal)
        Config[entry.key] = ser
        if entry.disabledKey then
            Config[entry.disabledKey] = false
        end
    end
    ApplyAllFromConfig()
    SaveConfig()
    notifyProfileChanged()
    return true
end

UI.Profiles = ProfilesAPI

---------------------------------------------------------------------------
-- ** Notification System ** --
---------------------------------------------------------------------------

local NotificationAPI = {
    _permissions = {},
    Filter = function(_)
        return GetConfig("settings.enableNotifications", true)
    end,
}

function NotificationAPI.CanCreate(invoker)
    if invoker ~= nil then
        local key = tostring(invoker)
        if NotificationAPI._permissions[key] ~= nil then
            return not not NotificationAPI._permissions[key]
        end
    end
    if type(NotificationAPI.Filter) == "function" then
        local res = NotificationAPI.Filter(invoker)
        if res ~= nil then
            return not not res
        end
    end
    return true
end

function NotificationAPI.SetPermission(invokerKey, allowed)
    NotificationAPI._permissions[tostring(invokerKey)] = not not allowed
end

function NotificationAPI.RegisterFilter(fn)
    if type(fn) == "function" then
        NotificationAPI.Filter = fn
    end
end

UI.Notification = NotificationAPI

local gui = Instance.new("ScreenGui")
gui.Name = "SCREEN_GUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = GUI_PARENT

local function makeNotification(text, duration, parent, invoker)
    local dur = (type(duration) == "number" and duration > 0) and duration or 3
    if not NOTIFICATIONS_ENABLED then return nil end
    if not NotificationAPI.CanCreate(invoker) then return nil end

    local parentGui = parent
    if not parentGui or parentGui == gui then
        parentGui = GUI_PARENT:FindFirstChild("Rivals_Notifications")
        if not parentGui then
            parentGui = Instance.new("ScreenGui")
            parentGui.Name = "Rivals_Notifications"
            parentGui.ResetOnSpawn = false
            parentGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            parentGui.DisplayOrder = 1000
            parentGui.Parent = GUI_PARENT
        end
    end

    local holder = parentGui:FindFirstChild("RivalsNotificationsHolder")
    if not holder then
        holder = Instance.new("Frame")
        holder.Name = "RivalsNotificationsHolder"
        holder.Size = UDim2.new(0, 420, 0, 260)
        holder.AnchorPoint = Vector2.new(1, 1)
        holder.Position = UDim2.new(1, -16, 1, -16)
        holder.BackgroundTransparency = 1
        holder.ZIndex = 10000
        holder.Parent = parentGui

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 8)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.Parent = holder
    end

    local msgStr = tostring(text or "Notification")
    local fontSize = 14
    local font = Enum.Font.GothamBold
    local measured = TextService:GetTextSize(msgStr, fontSize, font, Vector2.new(340, 1000))
    local targetW = math.clamp(math.ceil(measured.X + 56), 220, 400)
    local targetH = math.max(50, math.ceil(measured.Y + 24))

    local container = Instance.new("Frame")
    container.Name = "RivalsNotification"
    container.Size = UDim2.new(0, targetW, 0, 0)
    container.BackgroundColor3 = COLORS.panelDark
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.LayoutOrder = math.floor(tick() * 1000)
    container.Parent = holder

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 8)
    cCorner.Parent = container
    BindTheme(container, { BackgroundColor3 = "panelDark" })

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 4, 1, 0)
    accent.BackgroundColor3 = COLORS.accent
    accent.BorderSizePixel = 0
    accent.Parent = container
    BindTheme(accent, { BackgroundColor3 = "accent" })

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -24, 1, -10)
    label.Position = UDim2.new(0, 14, 0, 3)
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = fontSize
    label.Text = msgStr
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextWrapped = true
    label.TextTransparency = 1
    label.Parent = container
    BindTheme(label, { TextColor3 = "text" })

    local prog = Instance.new("Frame")
    prog.AnchorPoint = Vector2.new(0, 1)
    prog.Position = UDim2.new(0, 4, 1, 0)
    prog.Size = UDim2.new(1, -4, 0, 3)
    prog.BackgroundColor3 = COLORS.accent
    prog.BorderSizePixel = 0
    prog.Parent = container
    BindTheme(prog, { BackgroundColor3 = "accent" })

    TweenService:Create(container, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, targetW, 0, targetH),
    }):Play()
    TweenService:Create(label, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { TextTransparency = 0 }):Play()
    TweenService:Create(prog, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 3) }):Play()

    task.delay(dur, function()
        if not container or not container.Parent then return end
        TweenService:Create(label, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { TextTransparency = 1 }):Play()
        local out = TweenService:Create(container, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, targetW, 0, 0),
        })
        out:Play()
        out.Completed:Connect(function()
            if container and container.Parent then
                container:Destroy()
            end
        end)
    end)

    return container
end

---------------------------------------------------------------------------
-- ** Top Label Manager (Katana / Flashbang Banners) ** --
---------------------------------------------------------------------------

do
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "Rivals_TopLabels"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 950
    screenGui.Parent = GUI_PARENT

    local container = Instance.new("Frame")
    container.Name = "TopLabelsContainer"
    container.AnchorPoint = Vector2.new(0.5, 0)
    container.Position = UDim2.new(0.5, 0, 0, 10)
    container.BackgroundTransparency = 1
    container.Size = UDim2.new(0, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.XY
    container.Parent = screenGui

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.Parent = container

    local TopLabelManager = { _labels = {}, _max = 6 }

    function TopLabelManager.New(text, opts)
        opts = opts or {}
        local frame = Instance.new("Frame")
        frame.LayoutOrder = #TopLabelManager._labels + 1
        frame.BackgroundColor3 = COLORS.panelAlt
        frame.BackgroundTransparency = 0.08
        frame.Size = UDim2.new(0, opts.MinWidth or 260, 0, 0)
        frame.AutomaticSize = Enum.AutomaticSize.Y

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = frame

        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.PaddingTop = UDim.new(0, 7)
        padding.PaddingBottom = UDim.new(0, 7)
        padding.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = tostring(text or "")
        label.TextWrapped = true
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.Font = opts.Font or Enum.Font.GothamBold
        label.TextSize = opts.TextSize or 15
        label.TextColor3 = COLORS.text
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.Parent = frame
        frame.Parent = container

        local customColor = nil
        BindTheme(frame, nil, function()
            frame.BackgroundColor3 = customColor or COLORS.panelAlt
            label.TextColor3 = customColor and COLORS.white or COLORS.text
        end)

        local api = {}
        function api.SetText(t)
            label.Text = tostring(t or "")
        end
        function api.SetColor3(c)
            customColor = c
            frame.BackgroundColor3 = c
            label.TextColor3 = COLORS.white
        end
        function api.Destroy()
            for i, v in ipairs(TopLabelManager._labels) do
                if v == api then
                    table.remove(TopLabelManager._labels, i)
                    break
                end
            end
            if frame and frame.Parent then
                frame:Destroy()
            end
        end

        table.insert(TopLabelManager._labels, api)
        while #TopLabelManager._labels > TopLabelManager._max do
            local old = table.remove(TopLabelManager._labels, 1)
            if old and old.Destroy then pcall(old.Destroy) end
        end
        return api
    end

    UI.TopLabel = TopLabelManager
end

---------------------------------------------------------------------------
-- ** Debug Label & Debug Config Overlays ** --
---------------------------------------------------------------------------

local makeDebugLabel
do
    local debugGui = Instance.new("ScreenGui")
    debugGui.Name = "Rivals_Debug"
    debugGui.ResetOnSpawn = false
    debugGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    debugGui.DisplayOrder = 900
    debugGui.Parent = GUI_PARENT

    local debugContainer = Instance.new("Frame")
    debugContainer.Name = "DebugLabels"
    debugContainer.Position = UDim2.new(0, 12, 0, 12)
    debugContainer.Size = UDim2.new(0, 320, 0, 0)
    debugContainer.AutomaticSize = Enum.AutomaticSize.Y
    debugContainer.BackgroundColor3 = COLORS.panelDark
    debugContainer.BackgroundTransparency = 0.15
    debugContainer.Visible = false
    debugContainer.Parent = debugGui
    local dcCorner = Instance.new("UICorner")
    dcCorner.CornerRadius = UDim.new(0, 8)
    dcCorner.Parent = debugContainer
    local dcPad = Instance.new("UIPadding")
    dcPad.PaddingLeft = UDim.new(0, 10)
    dcPad.PaddingRight = UDim.new(0, 10)
    dcPad.PaddingTop = UDim.new(0, 8)
    dcPad.PaddingBottom = UDim.new(0, 8)
    dcPad.Parent = debugContainer
    local dcLayout = Instance.new("UIListLayout")
    dcLayout.SortOrder = Enum.SortOrder.LayoutOrder
    dcLayout.Padding = UDim.new(0, 4)
    dcLayout.Parent = debugContainer

    BindTheme(debugContainer, { BackgroundColor3 = "panelDark" })

    local activeLabels = {}
    local function refreshDebugContainerVisibility()
        local globalOn = GetConfig("settings.debugMode", false) == true
        local anyVisible = false
        for _, entry in ipairs(activeLabels) do
            local showItem = globalOn and entry.visible and entry.text ~= ""
            entry.label.Visible = showItem
            if showItem then anyVisible = true end
        end
        debugContainer.Visible = anyVisible
    end

    DebugLabelUpdateFn = function(_)
        refreshDebugContainerVisibility()
    end

    makeDebugLabel = function(initialText)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 0)
        lbl.AutomaticSize = Enum.AutomaticSize.Y
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextWrapped = true
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = COLORS.text
        lbl.Text = tostring(initialText or "")
        lbl.Parent = debugContainer
        BindTheme(lbl, { TextColor3 = "text" })

        local entry = { label = lbl, visible = false, text = lbl.Text }
        table.insert(activeLabels, entry)

        local api = {}
        function api.Set(t)
            entry.text = tostring(t or "")
            lbl.Text = entry.text
            refreshDebugContainerVisibility()
        end
        function api.Show(v)
            entry.visible = not not v
            refreshDebugContainerVisibility()
        end
        function api.Destroy()
            for i, e in ipairs(activeLabels) do
                if e == entry then
                    table.remove(activeLabels, i)
                    break
                end
            end
            if lbl and lbl.Parent then lbl:Destroy() end
            refreshDebugContainerVisibility()
        end

        api.Show(GetConfig("settings.debugMode", false) == true)
        return api
    end
end

-- ** Debug Config Panel ** --
local SetDebugConfigVisible
do
    local cfgFrame = nil
    local cfgConn = nil
    local lastRefresh = 0

    local function buildDebugConfigPanel()
        if cfgFrame and cfgFrame.Parent then return cfgFrame end
        local dGui = GUI_PARENT:FindFirstChild("Rivals_Debug") or gui
        cfgFrame = Instance.new("Frame")
        cfgFrame.Name = "DebugConfigPanel"
        cfgFrame.AnchorPoint = Vector2.new(1, 0)
        cfgFrame.Position = UDim2.new(1, -14, 0, 14)
        cfgFrame.Size = UDim2.new(0, 360, 0, 340)
        cfgFrame.BackgroundColor3 = COLORS.panelDark
        cfgFrame.BackgroundTransparency = 0.08
        cfgFrame.Visible = false
        cfgFrame.Parent = dGui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = cfgFrame
        BindTheme(cfgFrame, { BackgroundColor3 = "panelDark" })

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -20, 0, 26)
        title.Position = UDim2.new(0, 10, 0, 6)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextColor3 = COLORS.accent
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Config Inspector"
        title.Parent = cfgFrame
        BindTheme(title, { TextColor3 = "accent" })

        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = "List"
        scroll.Position = UDim2.new(0, 8, 0, 34)
        scroll.Size = UDim2.new(1, -16, 1, -42)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 4
        scroll.ScrollBarImageColor3 = COLORS.accent
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.Parent = cfgFrame
        BindTheme(scroll, { ScrollBarImageColor3 = "accent" })

        local listLayout = Instance.new("UIListLayout")
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Padding = UDim.new(0, 3)
        listLayout.Parent = scroll

        local contentLabel = Instance.new("TextLabel")
        contentLabel.Name = "Body"
        contentLabel.Size = UDim2.new(1, -6, 0, 0)
        contentLabel.AutomaticSize = Enum.AutomaticSize.Y
        contentLabel.BackgroundTransparency = 1
        contentLabel.Font = Enum.Font.Gotham
        contentLabel.TextSize = 13
        contentLabel.TextWrapped = true
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.TextYAlignment = Enum.TextYAlignment.Top
        contentLabel.TextColor3 = COLORS.textDim
        contentLabel.Text = ""
        contentLabel.Parent = scroll
        BindTheme(contentLabel, { TextColor3 = "textDim" })

        return cfgFrame
    end

    local function updateDebugConfigText()
        if not cfgFrame or not cfgFrame.Visible then return end
        local body = cfgFrame:FindFirstChild("List") and cfgFrame.List:FindFirstChild("Body")
        if not body then return end
        local lines = {}
        for _, entry in ipairs(ControlRegistry) do
            local cfgRaw = Config[entry.key]
            local runVal = entry.api.Get()
            local cfgSer = (cfgRaw ~= nil) and tostring(entry.adapter.formatDebug(cfgRaw)) or "nil"
            local runSer = entry.adapter.formatDebug(entry.adapter.serialize(runVal) ~= nil and runVal or runVal)
            local ok = (cfgRaw ~= nil) and (cfgSer == runSer)
            table.insert(lines, string.format("%s: cfg=%s | run=%s [%s]", entry.key, cfgSer, runSer, ok and "OK" or "SYNC"))
        end
        body.Text = table.concat(lines, "\n")
    end

    SetDebugConfigVisible = function(show)
        local panel = buildDebugConfigPanel()
        panel.Visible = not not show
        if show then
            lastRefresh = 0
            updateDebugConfigText()
            if not cfgConn then
                cfgConn = RunService.Heartbeat:Connect(function()
                    local now = tick()
                    if now - lastRefresh >= 0.75 then
                        lastRefresh = now
                        updateDebugConfigText()
                    end
                end)
            end
        elseif cfgConn then
            cfgConn:Disconnect()
            cfgConn = nil
        end
    end
end

---------------------------------------------------------------------------
-- ** FPS Counter Overlay ** --
---------------------------------------------------------------------------

local SetFpsOverlayVisible
do
    local fpsGui, fpsFrame, fpsLabel, fpsRenderConn, fpsDragConn
    local lastFpsTime, frameCount, currentFps = 0, 0, 0

    local function destroyFps()
        if fpsRenderConn then fpsRenderConn:Disconnect(); fpsRenderConn = nil end
        if fpsDragConn then fpsDragConn:Disconnect(); fpsDragConn = nil end
        if fpsGui then fpsGui:Destroy(); fpsGui = nil end
        fpsFrame = nil
        fpsLabel = nil
        frameCount = 0
        currentFps = 0
        lastFpsTime = 0
    end

    local function createFps()
        if fpsGui then return end
        fpsGui = Instance.new("ScreenGui")
        fpsGui.Name = "FpsOverlay"
        fpsGui.ResetOnSpawn = false
        fpsGui.DisplayOrder = 920
        fpsGui.Parent = GUI_PARENT

        fpsFrame = Instance.new("Frame")
        fpsFrame.Name = "FpsOverlayFrame"
        fpsFrame.Size = UDim2.new(0, 108, 0, 36)
        fpsFrame.AnchorPoint = Vector2.new(0.5, 0)
        fpsFrame.Position = UDim2.new(0.5, 0, 0, 14)
        fpsFrame.BackgroundColor3 = COLORS.panelDark
        fpsFrame.BorderSizePixel = 0
        fpsFrame.Active = true
        fpsFrame.Parent = fpsGui

        local savedPos = GetConfig("ui.fpsOverlayPos", nil)
        if type(savedPos) == "table" and savedPos.xScale and savedPos.xOffset and savedPos.yScale and savedPos.yOffset then
            fpsFrame.Position = UDim2.new(savedPos.xScale, savedPos.xOffset, savedPos.yScale, savedPos.yOffset)
        end

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = fpsFrame

        fpsLabel = Instance.new("TextLabel")
        fpsLabel.Size = UDim2.new(1, -12, 1, 0)
        fpsLabel.Position = UDim2.new(0, 6, 0, 0)
        fpsLabel.BackgroundTransparency = 1
        fpsLabel.Font = Enum.Font.GothamBold
        fpsLabel.TextSize = 15
        fpsLabel.TextColor3 = COLORS.text
        fpsLabel.Text = "FPS: 0"
        fpsLabel.Parent = fpsFrame

        BindTheme(fpsFrame, { BackgroundColor3 = "panelDark" })
        BindTheme(fpsLabel, { TextColor3 = "text" })

        local dragging, dragStart, startPos
        fpsFrame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = UserInputService:GetMouseLocation()
                startPos = fpsFrame.Position
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
                if fpsFrame and fpsFrame.Parent then
                    local p = fpsFrame.Position
                    SetConfig("ui.fpsOverlayPos", {
                        xScale = p.X.Scale,
                        xOffset = p.X.Offset,
                        yScale = p.Y.Scale,
                        yOffset = p.Y.Offset,
                    })
                end
            end
        end)
        fpsDragConn = UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and dragStart and startPos and fpsFrame then
                local now = UserInputService:GetMouseLocation()
                local delta = now - dragStart
                fpsFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)

        lastFpsTime = tick()
        frameCount = 0
        fpsRenderConn = RunService.RenderStepped:Connect(function()
            frameCount = frameCount + 1
            local now = tick()
            local elapsed = now - lastFpsTime
            if elapsed >= 0.5 then
                currentFps = frameCount / elapsed
                if fpsLabel and fpsLabel.Parent then
                    fpsLabel.Text = "FPS: " .. tostring(math.floor(currentFps + 0.5))
                end
                frameCount = 0
                lastFpsTime = now
            end
        end)
    end

    SetFpsOverlayVisible = function(visible)
        if visible then
            createFps()
        else
            destroyFps()
        end
    end
end

---------------------------------------------------------------------------
-- ** Main Window Shell (Header, Sidebar, Workspace, Footer, PopoverLayer) ** --
---------------------------------------------------------------------------

local BANNER_H = 58
local FOOTER_H = 34
local SIDEBAR_FULL_W = 176
local SIDEBAR_RAIL_W = 54

local function computeWindowSize()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1024, 707)
    local w = math.clamp(math.floor(vp.X - 36), 460, 880)
    local h = math.clamp(math.floor(vp.Y - 36), 380, 590)
    return w, h, vp.X
end

local winW, winH = computeWindowSize()

local root = Instance.new("Frame")
root.Name = "YourDesireWindow"
root.Size = UDim2.new(0, winW, 0, winH)
root.Position = UDim2.new(0.5, -math.floor(winW / 2), 0.5, -math.floor(winH / 2))
root.BackgroundColor3 = COLORS.bg
root.BorderSizePixel = 0
root.ClipsDescendants = true
root.Parent = gui

local rootCorner = Instance.new("UICorner")
rootCorner.CornerRadius = UDim.new(0, 10)
rootCorner.Parent = root

BindTheme(root, { BackgroundColor3 = "bg" })

-- ** Overlay / Popover Layer (bounded inside root, never clipped by ScrollingFrame) ** --
local popoverLayer = Instance.new("Frame")
popoverLayer.Name = "PopoverLayer"
popoverLayer.Size = UDim2.new(1, 0, 1, 0)
popoverLayer.BackgroundTransparency = 1
popoverLayer.ZIndex = 500
popoverLayer.Visible = false
popoverLayer.Parent = root

local activePopover = nil
local activePopoverAnchor = nil
local activePopoverCloseCb = nil

local function pointInGui(inst, x, y)
    if not inst or not inst.Parent then return false end
    local p = inst.AbsolutePosition
    local s = inst.AbsoluteSize
    return x >= p.X and x <= p.X + s.X and y >= p.Y and y <= p.Y + s.Y
end

local function closeActivePopover()
    if activePopoverCloseCb then
        local cb = activePopoverCloseCb
        activePopoverCloseCb = nil
        pcall(cb)
    end
    if activePopover and activePopover.Parent then
        activePopover:Destroy()
    end
    activePopover = nil
    activePopoverAnchor = nil
    popoverLayer.Visible = false
end

UserInputService.InputBegan:Connect(function(input)
    if not activePopover or not popoverLayer.Visible then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local x, y = input.Position.X, input.Position.Y
        if pointInGui(activePopover, x, y) then return end
        if activePopoverAnchor and pointInGui(activePopoverAnchor, x, y) then return end
        closeActivePopover()
    end
end)

local function openPopoverAt(contentBuilder, anchorObj, width, height, onClose)
    closeActivePopover()

    local pop = Instance.new("Frame")
    pop.Name = "ActivePopover"
    pop.Size = UDim2.new(0, width, 0, height)
    pop.BackgroundColor3 = COLORS.panelAlt
    pop.BorderSizePixel = 0
    pop.ZIndex = 510
    pop.Active = true
    pop.Parent = popoverLayer

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0, 8)
    pc.Parent = pop
    BindTheme(pop, { BackgroundColor3 = "panelAlt" })

    local rootPos = root.AbsolutePosition
    local rootSize = root.AbsoluteSize
    local aPos = anchorObj and anchorObj.AbsolutePosition or rootPos
    local aSize = anchorObj and anchorObj.AbsoluteSize or Vector2.new(0, 0)

    local relX = (aPos.X - rootPos.X)
    local relY = (aPos.Y - rootPos.Y) + aSize.Y + 6

    -- Flip upward if overflowing bottom
    if relY + height > rootSize.Y - 10 then
        local aboveY = (aPos.Y - rootPos.Y) - height - 6
        if aboveY >= 8 then
            relY = aboveY
        else
            relY = math.max(8, rootSize.Y - height - 8)
        end
    end
    -- Align right edge with anchor if overflowing right
    if relX + width > rootSize.X - 10 then
        relX = (aPos.X - rootPos.X) + aSize.X - width
    end
    relX = math.clamp(relX, 8, math.max(8, rootSize.X - width - 8))
    relY = math.clamp(relY, 8, math.max(8, rootSize.Y - height - 8))

    pop.Position = UDim2.new(0, relX, 0, relY)
    activePopover = pop
    activePopoverAnchor = anchorObj
    activePopoverCloseCb = onClose
    popoverLayer.Visible = true

    if type(contentBuilder) == "function" then
        contentBuilder(pop, closeActivePopover)
    end
    return pop
end

-- ** Reusable TextBox Control ** --
local activeTextBox = nil
local KEY_CHARS = {
    [Enum.KeyCode.Space] = { " ", " " },
    [Enum.KeyCode.Minus] = { "-", "_" },
    [Enum.KeyCode.Equals] = { "=", "+" },
    [Enum.KeyCode.Period] = { ".", ">" },
    [Enum.KeyCode.Comma] = { ",", "<" },
    [Enum.KeyCode.Slash] = { "/", "?" },
    [Enum.KeyCode.Semicolon] = { ";", ":" },
    [Enum.KeyCode.Zero] = { "0", ")" },
    [Enum.KeyCode.One] = { "1", "!" },
    [Enum.KeyCode.Two] = { "2", "@" },
    [Enum.KeyCode.Three] = { "3", "#" },
    [Enum.KeyCode.Four] = { "4", "$" },
    [Enum.KeyCode.Five] = { "5", "%" },
    [Enum.KeyCode.Six] = { "6", "^" },
    [Enum.KeyCode.Seven] = { "7", "&" },
    [Enum.KeyCode.Eight] = { "8", "*" },
    [Enum.KeyCode.Nine] = { "9", "(" },
}
for i = 0, 9 do
    local kc = Enum.KeyCode["Keypad" .. ({ "Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine" })[i + 1]]
    if kc then KEY_CHARS[kc] = { tostring(i), tostring(i) } end
end
for code = string.byte("A"), string.byte("Z") do
    local ch = string.char(code)
    local kc = Enum.KeyCode[ch]
    if kc then KEY_CHARS[kc] = { ch:lower(), ch } end
end

local function makeTextBox(parent, opts)
    opts = opts or {}
    local height = opts.height or 30
    local zBase = opts.zIndex or 1
    local bgRole = opts.bgRole or "panelDark"
    local focusBgRole = opts.focusBgRole or "panelAlt"
    local padLeft = opts.paddingLeft or 10
    local padRight = opts.paddingRight or (opts.clearButton and 30 or 10)

    local boxFrame = Instance.new("Frame")
    boxFrame.Name = opts.name or "TextInput"
    boxFrame.Size = opts.size or UDim2.new(0, opts.width or 160, 0, height)
    boxFrame.BackgroundColor3 = COLORS[bgRole]
    boxFrame.BorderSizePixel = 0
    boxFrame.Active = true
    boxFrame.ZIndex = zBase
    boxFrame.Parent = parent
    BindTheme(boxFrame, { BackgroundColor3 = bgRole })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, opts.radius or 6)
    corner.Parent = boxFrame

    local focusBar = Instance.new("Frame")
    focusBar.AnchorPoint = Vector2.new(0.5, 1)
    focusBar.Position = UDim2.new(0.5, 0, 1, 0)
    focusBar.Size = UDim2.new(1, -12, 0, 2)
    focusBar.BackgroundColor3 = COLORS.accent
    focusBar.BorderSizePixel = 0
    focusBar.Visible = false
    focusBar.ZIndex = zBase + 2
    focusBar.Parent = boxFrame
    BindTheme(focusBar, { BackgroundColor3 = "accent" })

    local tb = Instance.new("TextBox")
    tb.Name = "Input"
    tb.Size = UDim2.new(1, -(padLeft + padRight), 1, 0)
    tb.Position = UDim2.new(0, padLeft, 0, 0)
    tb.BackgroundTransparency = 1
    tb.Font = opts.font or Enum.Font.Gotham
    tb.TextSize = opts.textSize or 14
    tb.Text = tostring(opts.text or "")
    tb.PlaceholderText = tostring(opts.placeholder or "")
    tb.PlaceholderColor3 = COLORS.textDim
    tb.TextColor3 = COLORS.text
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.TextTruncate = Enum.TextTruncate.AtEnd
    tb.TextEditable = false
    tb.ClearTextOnFocus = false
    tb.Active = true
    tb.ZIndex = zBase + 1
    tb.Parent = boxFrame
    BindTheme(tb, { TextColor3 = "text", PlaceholderColor3 = "textDim" })

    local clearBtn = nil
    if opts.clearButton then
        clearBtn = Instance.new("TextButton")
        clearBtn.Name = "Clear"
        clearBtn.AnchorPoint = Vector2.new(1, 0.5)
        clearBtn.Position = UDim2.new(1, -6, 0.5, 0)
        clearBtn.Size = UDim2.new(0, 24, 0, 24)
        clearBtn.BackgroundTransparency = 1
        clearBtn.Font = Enum.Font.GothamBold
        clearBtn.TextSize = 15
        clearBtn.Text = "×"
        clearBtn.TextColor3 = COLORS.textDim
        clearBtn.Visible = (#tb.Text > 0)
        clearBtn.ZIndex = zBase + 2
        clearBtn.Parent = boxFrame
        BindTheme(clearBtn, { TextColor3 = "textDim" })
    end

    local focused = false
    local function setText(newText, suppressChange)
        tb.Text = tostring(newText or "")
        if clearBtn then clearBtn.Visible = (#tb.Text > 0) end
        if not suppressChange and type(opts.onChanged) == "function" then
            pcall(opts.onChanged, tb.Text)
        end
    end

    local function setFocused(on)
        if focused == on then return end
        focused = on
        if on then
            activeTextBox = tb
        elseif activeTextBox == tb then
            activeTextBox = nil
        end
        focusBar.Visible = on
        boxFrame.BackgroundColor3 = on and COLORS[focusBgRole] or COLORS[bgRole]
        if not on and type(opts.onSubmit) == "function" then
            pcall(opts.onSubmit, tb.Text)
        end
    end

    if clearBtn then
        clearBtn.MouseButton1Click:Connect(function()
            setText("", false)
        end)
    end

    local function onPress(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            setFocused(true)
        end
    end
    boxFrame.InputBegan:Connect(onPress)
    tb.InputBegan:Connect(onPress)

    local inputConn = UserInputService.InputBegan:Connect(function(input)
        if not focused or not boxFrame.Parent then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if not pointInGui(boxFrame, input.Position.X, input.Position.Y) then
                setFocused(false)
            end
            return
        end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        local kc = input.KeyCode
        if kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter or kc == Enum.KeyCode.Escape then
            setFocused(false)
        elseif kc == Enum.KeyCode.Backspace then
            if #tb.Text > 0 then
                setText(tb.Text:sub(1, -2), false)
            end
        elseif KEY_CHARS[kc] then
            local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
            local pair = KEY_CHARS[kc]
            setText(tb.Text .. (shift and pair[2] or pair[1]), false)
        end
    end)

    boxFrame.AncestryChanged:Connect(function()
        if not boxFrame.Parent then
            if activeTextBox == tb then activeTextBox = nil end
            if inputConn then inputConn:Disconnect() end
        end
    end)

    return {
        frame = boxFrame,
        input = tb,
        clearBtn = clearBtn,
        isFocused = function() return focused end,
        getText = function() return tb.Text end,
        setText = setText,
        blur = function() setFocused(false) end,
    }
end

-- ** Modal Layer (Unload Confirm / Update Log) ** --
local modalLayer = Instance.new("Frame")
modalLayer.Name = "ModalLayer"
modalLayer.Size = UDim2.new(1, 0, 1, 0)
modalLayer.BackgroundColor3 = Color3.new(0, 0, 0)
modalLayer.BackgroundTransparency = 0.45
modalLayer.ZIndex = 800
modalLayer.Visible = false
modalLayer.Active = true
modalLayer.Parent = root

---------------------------------------------------------------------------
-- ** Header, Body, Sidebar, Workspace & Footer Builder ** --
---------------------------------------------------------------------------

local searchBoxApi, searchContainer, helpBtn, closeBtn
local sidebarList, workspaceContainer
local refreshFooterStatus, updateResponsiveLayout

do
    local function buildShell()
        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, BANNER_H)
        header.Position = UDim2.new(0, 0, 0, 0)
        header.BackgroundColor3 = COLORS.panelDark
        header.BorderSizePixel = 0
        header.Active = true
        header.ZIndex = 20
        header.Parent = root
        BindTheme(header, { BackgroundColor3 = "panelDark" })

        local headerDivider = Instance.new("Frame")
        headerDivider.Name = "HeaderDivider"
        headerDivider.Size = UDim2.new(1, 0, 0, 1)
        headerDivider.Position = UDim2.new(0, 0, 1, -1)
        headerDivider.BackgroundColor3 = COLORS.divider
        headerDivider.BorderSizePixel = 0
        headerDivider.ZIndex = 21
        headerDivider.Parent = header
        BindTheme(headerDivider, { BackgroundColor3 = "divider" })

        local brandFrame = Instance.new("Frame")
        brandFrame.Name = "Brand"
        brandFrame.Size = UDim2.new(0, SIDEBAR_FULL_W, 1, 0)
        brandFrame.BackgroundTransparency = 1
        brandFrame.Parent = header

        local brandTitle = Instance.new("TextLabel")
        brandTitle.Size = UDim2.new(1, -16, 0, 18)
        brandTitle.Position = UDim2.new(0, 16, 0, 11)
        brandTitle.BackgroundTransparency = 1
        brandTitle.Font = Enum.Font.GothamBold
        brandTitle.TextSize = 15
        brandTitle.Text = "YOUR DESIRE"
        brandTitle.TextColor3 = COLORS.text
        brandTitle.TextXAlignment = Enum.TextXAlignment.Left
        brandTitle.Parent = brandFrame
        BindTheme(brandTitle, { TextColor3 = "text" })

        local brandSub = Instance.new("TextLabel")
        brandSub.Size = UDim2.new(1, -16, 0, 18)
        brandSub.Position = UDim2.new(0, 16, 0, 30)
        brandSub.BackgroundTransparency = 1
        brandSub.Font = Enum.Font.Gotham
        brandSub.TextSize = 13
        brandSub.Text = "Built by Primesto.fx"
        brandSub.TextColor3 = COLORS.textDim
        brandSub.TextXAlignment = Enum.TextXAlignment.Left
        brandSub.Parent = brandFrame
        BindTheme(brandSub, { TextColor3 = "textDim" })

        searchBoxApi = makeTextBox(header, {
            name = "SearchContainer",
            size = UDim2.new(0, 310, 0, 36),
            placeholder = "Search features...",
            textSize = 14,
            radius = 8,
            bgRole = "panel",
            focusBgRole = "panelAlt",
            paddingLeft = 32,
            clearButton = true,
            zIndex = 22,
        })
        searchContainer = searchBoxApi.frame
        searchContainer.AnchorPoint = Vector2.new(0.5, 0.5)
        searchContainer.Position = UDim2.new(0.54, 0, 0.5, 0)

        local searchIcon = Instance.new("Frame")
        searchIcon.Size = UDim2.new(0, 14, 0, 14)
        searchIcon.Position = UDim2.new(0, 11, 0.5, -7)
        searchIcon.BackgroundTransparency = 1
        searchIcon.ZIndex = 23
        searchIcon.Parent = searchContainer

        local siRing = Instance.new("Frame")
        siRing.Size = UDim2.new(0, 9, 0, 9)
        siRing.Position = UDim2.new(0, 1, 0, 1)
        siRing.BackgroundTransparency = 1
        siRing.ZIndex = 23
        siRing.Parent = searchIcon
        local siCorner = Instance.new("UICorner")
        siCorner.CornerRadius = UDim.new(1, 0)
        siCorner.Parent = siRing
        local siStroke = Instance.new("UIStroke")
        siStroke.Thickness = 1.5
        siStroke.Color = COLORS.textDim
        siStroke.Parent = siRing
        BindTheme(siStroke, { Color = "textDim" })

        local siHandle = Instance.new("Frame")
        siHandle.Size = UDim2.new(0, 5, 0, 1.5)
        siHandle.Position = UDim2.new(0, 8, 0, 10)
        siHandle.Rotation = 45
        siHandle.BackgroundColor3 = COLORS.textDim
        siHandle.BorderSizePixel = 0
        siHandle.ZIndex = 23
        siHandle.Parent = searchIcon
        BindTheme(siHandle, { BackgroundColor3 = "textDim" })

        local headerActions = Instance.new("Frame")
        headerActions.Name = "Actions"
        headerActions.AnchorPoint = Vector2.new(1, 0.5)
        headerActions.Position = UDim2.new(1, -14, 0.5, 0)
        headerActions.Size = UDim2.new(0, 68, 0, 30)
        headerActions.BackgroundTransparency = 1
        headerActions.ZIndex = 22
        headerActions.Parent = header

        local function makeHeaderIconButton(name, text, xOffset, textColorRole)
            local btn = Instance.new("TextButton")
            btn.Name = name
            btn.Size = UDim2.new(0, 30, 0, 30)
            btn.Position = UDim2.new(0, xOffset, 0, 0)
            btn.BackgroundColor3 = COLORS.panel
            btn.AutoButtonColor = false
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 15
            btn.Text = text
            btn.TextColor3 = COLORS[textColorRole or "text"]
            btn.ZIndex = 23
            btn.Parent = headerActions
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 8)
            c.Parent = btn
            BindTheme(btn, { BackgroundColor3 = "panel", TextColor3 = textColorRole or "text" })
            btn.MouseEnter:Connect(function()
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = COLORS.panelAlt }):Play()
            end)
            btn.MouseLeave:Connect(function()
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = COLORS.panel }):Play()
            end)
            return btn
        end

        helpBtn = makeHeaderIconButton("HelpButton", "?", 0, "text")
        closeBtn = makeHeaderIconButton("CloseButton", "×", 38, "close")
        closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = COLORS.closeHover end)
        closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = COLORS.close end)

        do
            local dragging = false
            local dragStart, startPos
            header.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    local objs = UserInputService:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
                    for _, o in ipairs(objs or {}) do
                        if o:IsA("TextButton") or o:IsA("TextBox") then
                            return
                        end
                    end
                    dragging = true
                    dragStart = input.Position
                    startPos = root.Position
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and dragStart and startPos then
                    local delta = input.Position - dragStart
                    root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)
        end

        local body = Instance.new("Frame")
        body.Name = "Body"
        body.Position = UDim2.new(0, 0, 0, BANNER_H)
        body.Size = UDim2.new(1, 0, 1, -(BANNER_H + FOOTER_H))
        body.BackgroundTransparency = 1
        body.Parent = root

        local sidebar = Instance.new("Frame")
        sidebar.Name = "Sidebar"
        sidebar.Size = UDim2.new(0, SIDEBAR_FULL_W, 1, 0)
        sidebar.BackgroundColor3 = COLORS.panelDark
        sidebar.BorderSizePixel = 0
        sidebar.Parent = body
        BindTheme(sidebar, { BackgroundColor3 = "panelDark" })

        local sidebarDivider = Instance.new("Frame")
        sidebarDivider.Size = UDim2.new(0, 1, 1, 0)
        sidebarDivider.Position = UDim2.new(1, -1, 0, 0)
        sidebarDivider.BackgroundColor3 = COLORS.divider
        sidebarDivider.BorderSizePixel = 0
        sidebarDivider.Parent = sidebar
        BindTheme(sidebarDivider, { BackgroundColor3 = "divider" })

        sidebarList = Instance.new("Frame")
        sidebarList.Name = "NavList"
        sidebarList.Size = UDim2.new(1, -1, 1, 0)
        sidebarList.BackgroundTransparency = 1
        sidebarList.Parent = sidebar

        local sbLayout = Instance.new("UIListLayout")
        sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
        sbLayout.Padding = UDim.new(0, 6)
        sbLayout.Parent = sidebarList

        local sbPad = Instance.new("UIPadding")
        sbPad.PaddingTop = UDim.new(0, 14)
        sbPad.PaddingLeft = UDim.new(0, 10)
        sbPad.PaddingRight = UDim.new(0, 10)
        sbPad.Parent = sidebarList

        workspaceContainer = Instance.new("Frame")
        workspaceContainer.Name = "WorkspaceContainer"
        workspaceContainer.Position = UDim2.new(0, SIDEBAR_FULL_W, 0, 0)
        workspaceContainer.Size = UDim2.new(1, -SIDEBAR_FULL_W, 1, 0)
        workspaceContainer.BackgroundTransparency = 1
        workspaceContainer.ClipsDescendants = true
        workspaceContainer.Parent = body

        local footer = Instance.new("Frame")
        footer.Name = "Footer"
        footer.Position = UDim2.new(0, 0, 1, -FOOTER_H)
        footer.Size = UDim2.new(1, 0, 0, FOOTER_H)
        footer.BackgroundColor3 = COLORS.panelDark
        footer.BorderSizePixel = 0
        footer.Parent = root
        BindTheme(footer, { BackgroundColor3 = "panelDark" })

        local footerDivider = Instance.new("Frame")
        footerDivider.Size = UDim2.new(1, 0, 0, 1)
        footerDivider.BackgroundColor3 = COLORS.divider
        footerDivider.BorderSizePixel = 0
        footerDivider.Parent = footer
        BindTheme(footerDivider, { BackgroundColor3 = "divider" })

        local footerLeft = Instance.new("TextLabel")
        footerLeft.Size = UDim2.new(0.55, -16, 1, 0)
        footerLeft.Position = UDim2.new(0, 16, 0, 0)
        footerLeft.BackgroundTransparency = 1
        footerLeft.Font = Enum.Font.Gotham
        footerLeft.TextSize = 13
        footerLeft.TextColor3 = COLORS.textDim
        footerLeft.TextXAlignment = Enum.TextXAlignment.Left
        footerLeft.Text = ACTIVE_THEME_NAME .. "  •  " .. ProfilesAPI.GetActive()
        footerLeft.Parent = footer
        BindTheme(footerLeft, { TextColor3 = "textDim" })

        local footerRight = Instance.new("TextLabel")
        footerRight.Size = UDim2.new(0.45, -16, 1, 0)
        footerRight.Position = UDim2.new(0.55, 0, 0, 0)
        footerRight.BackgroundTransparency = 1
        footerRight.Font = Enum.Font.Gotham
        footerRight.TextSize = 13
        footerRight.TextColor3 = COLORS.textDim
        footerRight.TextXAlignment = Enum.TextXAlignment.Right
        footerRight.Text = "0 features enabled"
        footerRight.Parent = footer
        BindTheme(footerRight, { TextColor3 = "textDim" })

        refreshFooterStatus = function()
            footerLeft.Text = ACTIVE_THEME_NAME .. "  •  " .. ProfilesAPI.GetActive()
            local enabledCount = 0
            for _, entry in ipairs(ControlRegistry) do
                if entry.type == "toggle" and entry.api.Get and entry.api.Get() == true then
                    enabledCount = enabledCount + 1
                end
            end
            footerRight.Text = string.format("%d %s enabled", enabledCount, enabledCount == 1 and "feature" or "features")
        end

        table.insert(ThemeChangeListeners, refreshFooterStatus)
        table.insert(ProfileChangeListeners, refreshFooterStatus)

        updateResponsiveLayout = function()
            local w, h, vpX = computeWindowSize()
            if root.Size.X.Offset ~= w or root.Size.Y.Offset ~= h then
                root.Size = UDim2.new(0, w, 0, h)
            end
            local compact = (vpX < 680) or (w < 600)
            local sbW = compact and SIDEBAR_RAIL_W or SIDEBAR_FULL_W
            sidebar.Size = UDim2.new(0, sbW, 1, 0)
            workspaceContainer.Position = UDim2.new(0, sbW, 0, 0)
            workspaceContainer.Size = UDim2.new(1, -sbW, 1, 0)
            brandFrame.Visible = not compact
            searchContainer.Size = UDim2.new(0, math.clamp(w - (compact and 130 or 380), 150, 340), 0, 34)
            searchContainer.Position = compact and UDim2.new(0, 14, 0.5, 0) or UDim2.new(0.52, 0, 0.5, 0)
            searchContainer.AnchorPoint = compact and Vector2.new(0, 0.5) or Vector2.new(0.5, 0.5)
            for _, child in ipairs(sidebarList:GetChildren()) do
                if child:IsA("TextButton") then
                    local lbl = child:FindFirstChild("TabLabel")
                    if lbl then lbl.Visible = not compact end
                end
            end
        end

        local cam = Workspace.CurrentCamera
        if cam then
            cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
        end
        Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            local newCam = Workspace.CurrentCamera
            if newCam then
                newCam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
                updateResponsiveLayout()
            end
        end)
    end
    buildShell()
end

---------------------------------------------------------------------------
-- ** Crisp Vector Category Icons ** --
---------------------------------------------------------------------------

local function makeCategoryIcon(kind, parent)
    local holder = Instance.new("Frame")
    holder.Name = "Icon"
    holder.Size = UDim2.new(0, 18, 0, 18)
    holder.Position = UDim2.new(0, 10, 0.5, -9)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local parts = {}
    local function addBox(sz, pos, radius, strokeOnly)
        local f = Instance.new("Frame")
        f.Size = sz
        f.Position = pos
        f.BorderSizePixel = 0
        f.BackgroundTransparency = strokeOnly and 1 or 0
        f.BackgroundColor3 = COLORS.textDim
        f.Parent = holder
        if radius then
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(radius, 0)
            c.Parent = f
        end
        if strokeOnly then
            local s = Instance.new("UIStroke")
            s.Thickness = 1.5
            s.Color = COLORS.textDim
            s.Parent = f
            table.insert(parts, { inst = s, prop = "Color" })
        else
            table.insert(parts, { inst = f, prop = "BackgroundColor3" })
        end
        return f
    end

    if kind == "Visuals" then
        addBox(UDim2.new(0, 16, 0, 10), UDim2.new(0, 1, 0, 4), 1, true)
        addBox(UDim2.new(0, 4, 0, 4), UDim2.new(0, 7, 0, 7), 1, false)
    elseif kind == "Combat" then
        addBox(UDim2.new(0, 12, 0, 12), UDim2.new(0, 3, 0, 3), 1, true)
        addBox(UDim2.new(0, 16, 0, 2), UDim2.new(0, 1, 0, 8), nil, false)
        addBox(UDim2.new(0, 2, 0, 16), UDim2.new(0, 8, 0, 1), nil, false)
    elseif kind == "Rage" then
        local b1 = addBox(UDim2.new(0, 9, 0, 3), UDim2.new(0, 5, 0, 2), nil, false)
        b1.Rotation = -25
        addBox(UDim2.new(0, 10, 0, 3), UDim2.new(0, 4, 0, 7), nil, false)
        local b2 = addBox(UDim2.new(0, 9, 0, 3), UDim2.new(0, 4, 0, 12), nil, false)
        b2.Rotation = -25
    elseif kind == "Settings" then
        addBox(UDim2.new(0, 14, 0, 2), UDim2.new(0, 2, 0, 4), 1, false)
        addBox(UDim2.new(0, 5, 0, 5), UDim2.new(0, 4, 0, 2.5), 1, false)
        addBox(UDim2.new(0, 14, 0, 2), UDim2.new(0, 2, 0, 12), 1, false)
        addBox(UDim2.new(0, 5, 0, 5), UDim2.new(0, 10, 0, 10.5), 1, false)
    else -- Customization
        addBox(UDim2.new(0, 14, 0, 14), UDim2.new(0, 2, 0, 2), 1, true)
        addBox(UDim2.new(0, 4, 0, 4), UDim2.new(0, 5, 0, 5), 1, false)
        addBox(UDim2.new(0, 4, 0, 4), UDim2.new(0, 10, 0, 9), 1, false)
    end

    return function(color)
        for _, p in ipairs(parts) do
            p.inst[p.prop] = color
        end
    end
end

---------------------------------------------------------------------------
-- ** Categ Management and others ** --
---------------------------------------------------------------------------

local Categories = {} -- ordered list of category objects
local ActiveCategory = nil
local HelpViewOpen = false
local HelpViewFrame = nil
local SearchIndex = {} -- { title, description, category, card, row, isToggleEnabledFn }

local function showCategory(cat)
    closeActivePopover()
    if HelpViewFrame then HelpViewFrame.Visible = false end
    HelpViewOpen = false

    if ActiveCategory and ActiveCategory ~= cat then
        ActiveCategory.savedScrollY = ActiveCategory.scroll.CanvasPosition.Y
        ActiveCategory.view.Visible = false
    end

    ActiveCategory = cat
    cat.view.Visible = true
    if cat.savedScrollY then
        task.defer(function()
            if cat.scroll and cat.scroll.Parent then
                cat.scroll.CanvasPosition = Vector2.new(0, cat.savedScrollY)
            end
        end)
    end

    for _, c in ipairs(Categories) do
        local isSel = (c == cat)
        c.navBtn:SetAttribute("Active", isSel)
        c.updateNavVisual()
    end
end

local function createCategory(name, subtitle, order)
    local navBtn = Instance.new("TextButton")
    navBtn.Name = name .. "Tab"
    navBtn.Size = UDim2.new(1, 0, 0, 38)
    navBtn.AutoButtonColor = false
    navBtn.BackgroundColor3 = COLORS.panelAlt
    navBtn.BackgroundTransparency = 1
    navBtn.Text = ""
    navBtn.LayoutOrder = order
    navBtn.Parent = sidebarList

    local navCorner = Instance.new("UICorner")
    navCorner.CornerRadius = UDim.new(0, 8)
    navCorner.Parent = navBtn

    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Size = UDim2.new(0, 3, 0, 20)
    indicator.Position = UDim2.new(0, 0, 0.5, -10)
    indicator.BackgroundColor3 = COLORS.accent
    indicator.BackgroundTransparency = 1
    indicator.BorderSizePixel = 0
    indicator.Parent = navBtn
    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(1, 0)
    indCorner.Parent = indicator

    local setIconColor = makeCategoryIcon(name, navBtn)

    local navLabel = Instance.new("TextLabel")
    navLabel.Name = "TabLabel"
    navLabel.Size = UDim2.new(1, -40, 1, 0)
    navLabel.Position = UDim2.new(0, 36, 0, 0)
    navLabel.BackgroundTransparency = 1
    navLabel.Font = Enum.Font.GothamBold
    navLabel.TextSize = 14
    navLabel.Text = name
    navLabel.TextColor3 = COLORS.textDim
    navLabel.TextXAlignment = Enum.TextXAlignment.Left
    navLabel.Parent = navBtn

    local view = Instance.new("Frame")
    view.Name = name .. "Workspace"
    view.Size = UDim2.new(1, 0, 1, 0)
    view.BackgroundTransparency = 1
    view.Visible = false
    view.Parent = workspaceContainer

    local topHeader = Instance.new("Frame")
    topHeader.Name = "WorkspaceHeader"
    topHeader.Size = UDim2.new(1, 0, 0, 92)
    topHeader.BackgroundTransparency = 1
    topHeader.Parent = view

    local thPad = Instance.new("UIPadding")
    thPad.PaddingLeft = UDim.new(0, 22)
    thPad.PaddingRight = UDim.new(0, 22)
    thPad.PaddingTop = UDim.new(0, 14)
    thPad.Parent = topHeader

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, 0, 0, 26)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 22
    titleLbl.Text = name
    titleLbl.TextColor3 = COLORS.text
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = topHeader
    BindTheme(titleLbl, { TextColor3 = "text" })

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, 0, 0, 18)
    subLbl.Position = UDim2.new(0, 0, 0, 28)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.Gotham
    subLbl.TextSize = 13
    subLbl.Text = subtitle or ""
    subLbl.TextColor3 = COLORS.textDim
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = topHeader
    BindTheme(subLbl, { TextColor3 = "textDim" })

    -- Filter Row: All | Enabled | Count
    local filterRow = Instance.new("Frame")
    filterRow.Size = UDim2.new(1, 0, 0, 28)
    filterRow.Position = UDim2.new(0, 0, 0, 52)
    filterRow.BackgroundTransparency = 1
    filterRow.Parent = topHeader

    local fLayout = Instance.new("UIListLayout")
    fLayout.FillDirection = Enum.FillDirection.Horizontal
    fLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    fLayout.SortOrder = Enum.SortOrder.LayoutOrder
    fLayout.Padding = UDim.new(0, 8)
    fLayout.Parent = filterRow

    local filterMode = "all" -- "all" | "enabled"

    local function makeFilterPill(text, mode, layoutOrder)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, mode == "all" and 90 or 78, 0, 26)
        btn.AutoButtonColor = false
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.Text = text
        btn.LayoutOrder = layoutOrder
        btn.Parent = filterRow
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = btn
        return btn
    end

    local allBtn = makeFilterPill("All features", "all", 1)
    local enabledBtn = makeFilterPill("Enabled", "enabled", 2)

    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(0, 1, 0, 14)
    sep.BackgroundColor3 = COLORS.divider
    sep.BorderSizePixel = 0
    sep.LayoutOrder = 3
    sep.Parent = filterRow
    BindTheme(sep, { BackgroundColor3 = "divider" })

    local countLbl = Instance.new("TextLabel")
    countLbl.Size = UDim2.new(0, 160, 0, 26)
    countLbl.BackgroundTransparency = 1
    countLbl.Font = Enum.Font.Gotham
    countLbl.TextSize = 13
    countLbl.TextColor3 = COLORS.textDim
    countLbl.TextXAlignment = Enum.TextXAlignment.Left
    countLbl.Text = "0 features"
    countLbl.LayoutOrder = 4
    countLbl.Parent = filterRow
    BindTheme(countLbl, { TextColor3 = "textDim" })

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "CardsScroll"
    scroll.Position = UDim2.new(0, 0, 0, 94)
    scroll.Size = UDim2.new(1, 0, 1, -94)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 5
    scroll.ScrollBarImageColor3 = COLORS.accent
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Parent = view
    BindTheme(scroll, { ScrollBarImageColor3 = "accent" })

    local scrollPad = Instance.new("UIPadding")
    scrollPad.PaddingLeft = UDim.new(0, 22)
    scrollPad.PaddingRight = UDim.new(0, 22)
    scrollPad.PaddingTop = UDim.new(0, 4)
    scrollPad.PaddingBottom = UDim.new(0, 20)
    scrollPad.Parent = scroll

    local cardsLayout = Instance.new("UIListLayout")
    cardsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardsLayout.Padding = UDim.new(0, 12)
    cardsLayout.Parent = scroll

    local cat = {
        name = name,
        navBtn = navBtn,
        view = view,
        scroll = scroll,
        cards = {},
        savedScrollY = 0,
        filterMode = function() return filterMode end,
    }

    local function updateFilterVisuals()
        local isAll = (filterMode == "all")
        allBtn.BackgroundColor3 = isAll and COLORS.accent or COLORS.panel
        allBtn.TextColor3 = isAll and COLORS.white or COLORS.textDim

        enabledBtn.BackgroundColor3 = (not isAll) and COLORS.accent or COLORS.panel
        enabledBtn.TextColor3 = (not isAll) and COLORS.white or COLORS.textDim
    end

    function cat.refreshFilter()
        updateFilterVisuals()
        local totalRows = 0
        local shownRows = 0
        for _, card in ipairs(cat.cards) do
            local cardShown, cardTotal = card.applyFilter(filterMode)
            totalRows = totalRows + cardTotal
            shownRows = shownRows + cardShown
        end
        if filterMode == "all" then
            countLbl.Text = string.format("%d %s", totalRows, totalRows == 1 and "feature" or "features")
        else
            countLbl.Text = string.format("%d of %d enabled", shownRows, totalRows)
        end
    end

    function cat.setFilter(mode)
        filterMode = mode
        cat.refreshFilter()
    end

    allBtn.MouseButton1Click:Connect(function() cat.setFilter("all") end)
    enabledBtn.MouseButton1Click:Connect(function() cat.setFilter("enabled") end)

    function cat.updateNavVisual()
        local isAct = navBtn:GetAttribute("Active") == true
        if isAct then
            navBtn.BackgroundColor3 = COLORS.panelAlt
            navBtn.BackgroundTransparency = 0
            indicator.BackgroundColor3 = COLORS.accent
            indicator.BackgroundTransparency = 0
            navLabel.TextColor3 = COLORS.text
            setIconColor(COLORS.accent)
        else
            navBtn.BackgroundTransparency = 1
            indicator.BackgroundTransparency = 1
            navLabel.TextColor3 = COLORS.textDim
            setIconColor(COLORS.textDim)
        end
    end

    RegisterThemed(navBtn, function()
        cat.updateNavVisual()
        updateFilterVisuals()
    end)

    navBtn.MouseEnter:Connect(function()
        if navBtn:GetAttribute("Active") ~= true then
            navBtn.BackgroundColor3 = COLORS.panel
            navBtn.BackgroundTransparency = 0.35
        end
    end)
    navBtn.MouseLeave:Connect(function()
        if navBtn:GetAttribute("Active") ~= true then
            navBtn.BackgroundTransparency = 1
        end
    end)
    navBtn.MouseButton1Click:Connect(function()
        showCategory(cat)
    end)

    cat.updateNavVisual()
    updateFilterVisuals()
    table.insert(Categories, cat)
    return cat
end

---------------------------------------------------------------------------
-- ** Reusable Stuff ** --
---------------------------------------------------------------------------

local function showInfoPopover(anchorObj, titleText, bodyText)
    if not bodyText or bodyText == "" then return end
    local maxW = 260
    local measured = TextService:GetTextSize(bodyText, 13, Enum.Font.Gotham, Vector2.new(maxW - 24, 500))
    local h = math.max(58, math.ceil(measured.Y + 42))
    openPopoverAt(function(pop)
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.PaddingTop = UDim.new(0, 10)
        pad.PaddingBottom = UDim.new(0, 10)
        pad.Parent = pop

        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, 0, 0, 18)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = 13
        t.Text = titleText or "Info"
        t.TextColor3 = COLORS.accent
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Parent = pop

        local b = Instance.new("TextLabel")
        b.Size = UDim2.new(1, 0, 0, 0)
        b.Position = UDim2.new(0, 0, 0, 22)
        b.AutomaticSize = Enum.AutomaticSize.Y
        b.BackgroundTransparency = 1
        b.Font = Enum.Font.Gotham
        b.TextSize = 13
        b.TextWrapped = true
        b.Text = bodyText
        b.TextColor3 = COLORS.text
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = pop
    end, anchorObj, maxW, h)
end

local function makeInfoBadge(parent, titleText, tooltipText)
    if not tooltipText or tooltipText == "" then return nil end
    local badge = Instance.new("TextButton")
    badge.Name = "InfoBadge"
    badge.Size = UDim2.new(0, 20, 0, 20)
    badge.BackgroundColor3 = COLORS.panelAlt
    badge.AutoButtonColor = false
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 13
    badge.Text = "i"
    badge.TextColor3 = COLORS.textDim
    badge.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = badge
    BindTheme(badge, { BackgroundColor3 = "panelAlt", TextColor3 = "textDim" })

    badge.MouseButton1Click:Connect(function()
        showInfoPopover(badge, titleText, tooltipText)
    end)
    return badge
end

local function createSubscribableCallbacks()
    local listeners = {}
    local function subscribe(fn)
        if type(fn) ~= "function" then return function() end end
        table.insert(listeners, fn)
        return function()
            for i, f in ipairs(listeners) do
                if f == fn then
                    table.remove(listeners, i)
                    break
                end
            end
        end
    end
    local function fire(singleCb, ...)
        if type(singleCb) == "function" then
            pcall(singleCb, ...)
        end
        for _, fn in ipairs(listeners) do
            pcall(fn, ...)
        end
    end
    return subscribe, fire
end

-- ** Toggle Control ** --
local function makeToggleControl(parent, initialValue, onChangedNotify)
    local switch = Instance.new("Frame")
    switch.Name = "ToggleSwitch"
    switch.Size = UDim2.new(0, 42, 0, 22)
    switch.BackgroundColor3 = COLORS.panelDark
    switch.Active = true
    switch.Parent = parent

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(1, 0)
    swCorner.Parent = switch

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 3, 0.5, 0)
    knob.BackgroundColor3 = COLORS.white
    knob.BorderSizePixel = 0
    knob.Parent = switch
    local kCorner = Instance.new("UICorner")
    kCorner.CornerRadius = UDim.new(1, 0)
    kCorner.Parent = knob

    local state = not not initialValue
    local subscribe, fire = createSubscribableCallbacks()

    local function applyVisual(instant)
        local targetBg = state and COLORS.accent or COLORS.panelDark
        local targetPos = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if instant then
            switch.BackgroundColor3 = targetBg
            knob.Position = targetPos
        else
            local ti = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(switch, ti, { BackgroundColor3 = targetBg }):Play()
            TweenService:Create(knob, ti, { Position = targetPos }):Play()
        end
    end

    RegisterThemed(switch, function()
        applyVisual(true)
        knob.BackgroundColor3 = COLORS.white
    end)

    local api
    local function setState(v, silent)
        local nextState = not not v
        state = nextState
        applyVisual(silent == true)
        if not silent then
            fire(api.OnToggle, state)
        end
        if onChangedNotify then onChangedNotify() end
        refreshFooterStatus()
    end

    api = {
        Get = function() return state end,
        Set = function(v, silent) setState(v, silent) end,
        Subscribe = subscribe,
        OnToggle = nil,
    }

    switch.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setState(not state, false)
        end
    end)

    applyVisual(true)
    return switch, api
end

-- ** Keybind Control ** --
local function makeKeybindControl(parent, labelText, defaultKey)
    local holder = Instance.new("Frame")
    holder.Name = tostring(labelText or "Keybind") .. "_Holder"
    holder.Size = UDim2.new(0, 0, 0, 26)
    holder.AutomaticSize = Enum.AutomaticSize.X
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local hLayout = Instance.new("UIListLayout")
    hLayout.FillDirection = Enum.FillDirection.Horizontal
    hLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    hLayout.SortOrder = Enum.SortOrder.LayoutOrder
    hLayout.Padding = UDim.new(0, 4)
    hLayout.Parent = holder

    local btn = Instance.new("TextButton")
    btn.Name = "KeyCap"
    btn.Size = UDim2.new(0, 48, 0, 26)
    btn.AutomaticSize = Enum.AutomaticSize.X
    btn.BackgroundColor3 = COLORS.panelDark
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = COLORS.text
    btn.Text = "None"
    btn.LayoutOrder = 1
    btn.Parent = holder

    local btnPad = Instance.new("UIPadding")
    btnPad.PaddingLeft = UDim.new(0, 9)
    btnPad.PaddingRight = UDim.new(0, 9)
    btnPad.Parent = btn

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    local menuBtn = Instance.new("TextButton")
    menuBtn.Name = "MenuBtn"
    menuBtn.Size = UDim2.new(0, 24, 0, 26)
    menuBtn.BackgroundColor3 = COLORS.panelDark
    menuBtn.AutoButtonColor = false
    menuBtn.Font = Enum.Font.GothamBold
    menuBtn.TextSize = 13
    menuBtn.Text = "⋯"
    menuBtn.TextColor3 = COLORS.textDim
    menuBtn.LayoutOrder = 2
    menuBtn.Parent = holder

    local mCorner = Instance.new("UICorner")
    mCorner.CornerRadius = UDim.new(0, 6)
    mCorner.Parent = menuBtn

    local current = (typeof(defaultKey) == "EnumItem" and defaultKey.EnumType == Enum.KeyCode) and defaultKey or nil
    local defaultRef = current
    local disabled = false
    local listening = false
    local captureConn = nil
    local listenerConn = nil

    local subscribe, fireBind = createSubscribableCallbacks()
    local subscribeDisabled, fireDisabled = createSubscribableCallbacks()

    local function keyLabel(k)
        if not k then return "None" end
        if typeof(k) == "EnumItem" then return k.Name end
        return tostring(k)
    end

    local function updateAppearance()
        if listening then
            btn.Text = "..."
            btn.TextColor3 = COLORS.white
            btn.BackgroundColor3 = COLORS.accent
        elseif disabled then
            btn.Text = keyLabel(current) .. " (Off)"
            btn.TextColor3 = COLORS.textDim
            btn.BackgroundColor3 = COLORS.panelDark
        else
            btn.Text = keyLabel(current)
            btn.TextColor3 = COLORS.text
            btn.BackgroundColor3 = COLORS.panelDark
        end
        menuBtn.BackgroundColor3 = COLORS.panelDark
        menuBtn.TextColor3 = COLORS.textDim
    end

    RegisterThemed(holder, updateAppearance)

    local api
    local function stopListener()
        if listenerConn then
            listenerConn:Disconnect()
            listenerConn = nil
        end
    end

    local function startListener()
        stopListener()
        if not (typeof(current) == "EnumItem" and current.EnumType == Enum.KeyCode) then return end
        listenerConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or listening or disabled or activeTextBox ~= nil then return end
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == current then
                if api and type(api.OnActivate) == "function" then
                    pcall(api.OnActivate, current)
                end
            end
        end)
    end

    local function stopCapture()
        listening = false
        if captureConn then
            captureConn:Disconnect()
            captureConn = nil
        end
        updateAppearance()
    end

    btn.MouseButton1Click:Connect(function()
        if listening then
            stopCapture()
            return
        end
        listening = true
        updateAppearance()
        task.defer(function()
            if not listening then return end
            captureConn = UserInputService.InputBegan:Connect(function(input, _)
                if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
                local kc = input.KeyCode
                if kc == Enum.KeyCode.Unknown then return end
                if kc == Enum.KeyCode.Escape then
                    stopCapture()
                    return
                end
                current = kc
                stopCapture()
                startListener()
                fireBind(api.OnBind, current)
            end)
        end)
    end)

    local function openKeybindContext()
        openPopoverAt(function(pop, closePop)
            local pPad = Instance.new("UIPadding")
            pPad.PaddingLeft = UDim.new(0, 6)
            pPad.PaddingRight = UDim.new(0, 6)
            pPad.PaddingTop = UDim.new(0, 6)
            pPad.PaddingBottom = UDim.new(0, 6)
            pPad.Parent = pop

            local pLayout = Instance.new("UIListLayout")
            pLayout.SortOrder = Enum.SortOrder.LayoutOrder
            pLayout.Padding = UDim.new(0, 4)
            pLayout.Parent = pop

            local function addMenuItem(txt, order, cb)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 28)
                b.BackgroundColor3 = COLORS.panel
                b.AutoButtonColor = false
                b.Font = Enum.Font.Gotham
                b.TextSize = 13
                b.Text = txt
                b.TextColor3 = COLORS.text
                b.LayoutOrder = order
                b.Parent = pop
                local c = Instance.new("UICorner")
                c.CornerRadius = UDim.new(0, 6)
                c.Parent = b
                b.MouseEnter:Connect(function() b.BackgroundColor3 = COLORS.highlight end)
                b.MouseLeave:Connect(function() b.BackgroundColor3 = COLORS.panel end)
                b.MouseButton1Click:Connect(function()
                    closePop()
                    cb()
                end)
            end

            addMenuItem(disabled and "Enable Keybind" or "Disable Keybind", 1, function()
                api.SetDisabled(not disabled, false)
            end)
            addMenuItem("Reset to Default", 2, function()
                if defaultRef then
                    api.Set(defaultRef, false)
                end
                api.SetDisabled(false, false)
            end)
        end, btn, 138, 72)
    end

    btn.MouseButton2Click:Connect(openKeybindContext)
    menuBtn.MouseButton1Click:Connect(openKeybindContext)

    api = {
        Get = function() return current end,
        Set = function(k, silent)
            if typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode then
                current = k
            elseif type(k) == "string" and Enum.KeyCode[k] then
                current = Enum.KeyCode[k]
            else
                current = nil
            end
            updateAppearance()
            startListener()
            if not silent then
                fireBind(api.OnBind, current)
            end
        end,
        IsDisabled = function() return disabled end,
        SetDisabled = function(v, silent)
            disabled = not not v
            updateAppearance()
            if not silent then
                fireDisabled(nil, disabled)
            end
        end,
        ToggleDisabled = function()
            api.SetDisabled(not disabled, false)
        end,
        Refresh = updateAppearance,
        Subscribe = subscribe,
        SubscribeDisabled = subscribeDisabled,
        OnBind = nil,
        OnActivate = nil,
    }

    startListener()
    updateAppearance()
    return holder, api
end

-- ** Slider Control ** --
local function makeSliderControl(parent, minVal, maxVal, defaultVal)
    local MIN = tonumber(minVal) or 0
    local MAX = tonumber(maxVal) or 100
    local current = math.clamp(math.floor((tonumber(defaultVal) or MIN) + 0.5), MIN, MAX)

    local holder = Instance.new("Frame")
    holder.Name = "SliderControl"
    holder.Size = UDim2.new(0, 230, 0, 24)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Size = UDim2.new(1, -52, 0, 6)
    track.Position = UDim2.new(0, 0, 0.5, -3)
    track.BackgroundColor3 = COLORS.panelDark
    track.BorderSizePixel = 0
    track.Active = true
    track.Parent = holder
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = track
    BindTheme(track, { BackgroundColor3 = "panelDark" })

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = COLORS.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(1, 0)
    fCorner.Parent = fill
    BindTheme(fill, { BackgroundColor3 = "accent" })

    local thumb = Instance.new("Frame")
    thumb.Size = UDim2.new(0, 14, 0, 14)
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.BackgroundColor3 = COLORS.white
    thumb.BorderSizePixel = 0
    thumb.ZIndex = track.ZIndex + 2
    thumb.Parent = track
    local thCorner = Instance.new("UICorner")
    thCorner.CornerRadius = UDim.new(1, 0)
    thCorner.Parent = thumb
    BindTheme(thumb, { BackgroundColor3 = "white" })

    local valueLbl = Instance.new("TextLabel")
    valueLbl.Size = UDim2.new(0, 44, 1, 0)
    valueLbl.Position = UDim2.new(1, -44, 0, 0)
    valueLbl.BackgroundTransparency = 1
    valueLbl.Font = Enum.Font.GothamBold
    valueLbl.TextSize = 13
    valueLbl.TextColor3 = COLORS.text
    valueLbl.TextXAlignment = Enum.TextXAlignment.Right
    valueLbl.Text = tostring(current)
    valueLbl.Parent = holder
    BindTheme(valueLbl, { TextColor3 = "text" })

    local subscribe, fire = createSubscribableCallbacks()
    local api

    local function renderValue()
        local pct = (MAX > MIN) and ((current - MIN) / (MAX - MIN)) or 0
        pct = math.clamp(pct, 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        thumb.Position = UDim2.new(pct, 0, 0.5, 0)
        valueLbl.Text = tostring(current)
    end

    local function setValue(v, silent)
        local clamped = math.floor(math.clamp(tonumber(v) or MIN, MIN, MAX) + 0.5)
        local changed = (clamped ~= current)
        current = clamped
        renderValue()
        if changed and not silent then
            fire(api.OnChange, current)
        end
    end

    local dragging = false
    local function valueFromX(mouseX)
        local w = track.AbsoluteSize.X
        if w <= 0 then return current end
        local pct = math.clamp((mouseX - track.AbsolutePosition.X) / w, 0, 1)
        return math.floor(MIN + pct * (MAX - MIN) + 0.5)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setValue(valueFromX(input.Position.X), false)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            setValue(valueFromX(input.Position.X), false)
        end
    end)

    api = {
        Get = function() return current end,
        Set = function(v, silent) setValue(v, silent) end,
        Subscribe = subscribe,
        Min = MIN,
        Max = MAX,
        OnChange = nil,
    }

    renderValue()
    return holder, api
end

-- ** Dropdown Control (with Bounded Floating Popover) ** --
local function makeDropdownControl(parent, items, defaultIndex)
    items = items or {}
    local selectedIdx = (type(defaultIndex) == "number" and items[defaultIndex] ~= nil) and defaultIndex or 1

    local btn = Instance.new("TextButton")
    btn.Name = "DropdownButton"
    btn.Size = UDim2.new(0, 168, 0, 28)
    btn.BackgroundColor3 = COLORS.panelDark
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextColor3 = COLORS.text
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Text = tostring(items[selectedIdx] or "")
    btn.Parent = parent

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 6)
    bCorner.Parent = btn
    local bPad = Instance.new("UIPadding")
    bPad.PaddingLeft = UDim.new(0, 10)
    bPad.PaddingRight = UDim.new(0, 24)
    bPad.Parent = btn

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 18, 1, 0)
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, 18, 0.5, 0)
    arrow.BackgroundTransparency = 1
    arrow.Font = Enum.Font.Gotham
    arrow.TextSize = 13
    arrow.Text = "▾"
    arrow.TextColor3 = COLORS.textDim
    arrow.Parent = btn

    BindTheme(btn, { BackgroundColor3 = "panelDark", TextColor3 = "text" })
    BindTheme(arrow, { TextColor3 = "textDim" })

    local subscribe, fire = createSubscribableCallbacks()
    local api
    local isOpen = false

    local function setSelection(idx, silent)
        if type(idx) == "string" then
            idx = api.FindIndexByValue(idx)
        end
        local val = idx and items[idx]
        if val == nil then return end
        selectedIdx = idx
        btn.Text = tostring(val)
        if not silent then
            fire(api.OnSelect, selectedIdx, val, true)
        end
    end

    btn.MouseButton1Click:Connect(function()
        if isOpen then
            closeActivePopover()
            return
        end
        isOpen = true
        arrow.Text = "▴"
        arrow.TextColor3 = COLORS.accent
        local listH = math.min(#items * 30 + 12, 200)
        openPopoverAt(function(pop, closePop)
            local scroll = Instance.new("ScrollingFrame")
            scroll.Size = UDim2.new(1, -8, 1, -8)
            scroll.Position = UDim2.new(0, 4, 0, 4)
            scroll.BackgroundTransparency = 1
            scroll.ScrollBarThickness = 4
            scroll.ScrollBarImageColor3 = COLORS.accent
            scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
            scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            scroll.ZIndex = 511
            scroll.Parent = pop

            local layout = Instance.new("UIListLayout")
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Padding = UDim.new(0, 3)
            layout.Parent = scroll

            for i, item in ipairs(items) do
                local opt = Instance.new("TextButton")
                opt.Size = UDim2.new(1, -4, 0, 26)
                opt.AutoButtonColor = false
                opt.Font = (i == selectedIdx) and Enum.Font.GothamBold or Enum.Font.Gotham
                opt.TextSize = 13
                opt.Text = tostring(item)
                opt.TextXAlignment = Enum.TextXAlignment.Left
                opt.BackgroundColor3 = (i == selectedIdx) and COLORS.accent or COLORS.panel
                opt.BackgroundTransparency = (i == selectedIdx) and 0.78 or 1
                opt.TextColor3 = COLORS.text
                opt.LayoutOrder = i
                opt.ZIndex = 512
                opt.Parent = scroll

                local oc = Instance.new("UICorner")
                oc.CornerRadius = UDim.new(0, 5)
                oc.Parent = opt
                local op = Instance.new("UIPadding")
                op.PaddingLeft = UDim.new(0, 8)
                op.Parent = opt

                opt.MouseEnter:Connect(function()
                    if i ~= selectedIdx then
                        opt.BackgroundTransparency = 0
                        opt.BackgroundColor3 = COLORS.panel
                    end
                end)
                opt.MouseLeave:Connect(function()
                    if i ~= selectedIdx then
                        opt.BackgroundTransparency = 1
                    end
                end)
                opt.MouseButton1Click:Connect(function()
                    setSelection(i, false)
                    closePop()
                end)
            end
        end, btn, math.max(168, btn.AbsoluteSize.X), listH, function()
            isOpen = false
            arrow.Text = "▾"
            arrow.TextColor3 = COLORS.textDim
        end)
    end)

    api = {
        Get = function()
            return { index = selectedIdx, value = items[selectedIdx] }
        end,
        Set = function(idx, silent)
            setSelection(idx, silent)
        end,
        SetItems = function(newItems)
            items = newItems or {}
            if not items[selectedIdx] then
                selectedIdx = 1
            end
            btn.Text = tostring(items[selectedIdx] or "")
        end,
        FindIndexByValue = function(value)
            for i, v in ipairs(items) do
                if tostring(v) == tostring(value) then
                    return i
                end
            end
            return nil
        end,
        Subscribe = subscribe,
        OnSelect = nil,
    }

    return btn, api
end

-- ** Color Picker Control (UIGradient HSV Popover + Hex Input) ** --
local function colorToHex(c)
    return string.format("#%02X%02X%02X",
        math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.B * 255 + 0.5), 0, 255))
end

local function hexToColor(hex)
    if type(hex) ~= "string" then return nil end
    local clean = hex:gsub("#", ""):gsub("%s+", "")
    if #clean ~= 6 then return nil end
    local r = tonumber(clean:sub(1, 2), 16)
    local g = tonumber(clean:sub(3, 4), 16)
    local b = tonumber(clean:sub(5, 6), 16)
    if r and g and b then
        return Color3.fromRGB(r, g, b)
    end
    return nil
end

local function makeColorPickerControl(parent, defaultColor)
    local current = (typeof(defaultColor) == "Color3") and defaultColor or COLORS.accent
    local curH, curS, curV = Color3.toHSV(current)

    local btn = Instance.new("TextButton")
    btn.Name = "ColorPickerButton"
    btn.Size = UDim2.new(0, 114, 0, 28)
    btn.BackgroundColor3 = COLORS.panelDark
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.Parent = parent

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 6)
    bCorner.Parent = btn

    local swatch = Instance.new("Frame")
    swatch.Size = UDim2.new(0, 16, 0, 16)
    swatch.Position = UDim2.new(0, 6, 0.5, -8)
    swatch.BackgroundColor3 = current
    swatch.BorderSizePixel = 0
    swatch.Parent = btn
    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(0, 4)
    swCorner.Parent = swatch

    local hexLbl = Instance.new("TextLabel")
    hexLbl.Size = UDim2.new(1, -30, 1, 0)
    hexLbl.Position = UDim2.new(0, 28, 0, 0)
    hexLbl.BackgroundTransparency = 1
    hexLbl.Font = Enum.Font.Gotham
    hexLbl.TextSize = 13
    hexLbl.TextColor3 = COLORS.text
    hexLbl.TextXAlignment = Enum.TextXAlignment.Left
    hexLbl.Text = colorToHex(current)
    hexLbl.Parent = btn

    BindTheme(btn, { BackgroundColor3 = "panelDark" })
    BindTheme(hexLbl, { TextColor3 = "text" })

    local subscribe, fire = createSubscribableCallbacks()
    local api
    local updatePopoverVisuals = nil

    local function setColor(c, silent, skipHSV)
        if typeof(c) ~= "Color3" then return end
        current = c
        if not skipHSV then
            curH, curS, curV = Color3.toHSV(c)
        end
        swatch.BackgroundColor3 = c
        hexLbl.Text = colorToHex(c)
        if updatePopoverVisuals then
            updatePopoverVisuals()
        end
        if not silent then
            fire(api.OnChange, c)
        end
    end

    btn.MouseButton1Click:Connect(function()
        openPopoverAt(function(pop)
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 10)
            pad.PaddingRight = UDim.new(0, 10)
            pad.PaddingTop = UDim.new(0, 10)
            pad.PaddingBottom = UDim.new(0, 10)
            pad.Parent = pop

            local svBox = Instance.new("Frame")
            svBox.Size = UDim2.new(1, -28, 0, 156)
            svBox.Position = UDim2.new(0, 0, 0, 0)
            svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
            svBox.BorderSizePixel = 0
            svBox.Active = true
            svBox.ZIndex = 511
            svBox.Parent = pop
            local svCorner = Instance.new("UICorner")
            svCorner.CornerRadius = UDim.new(0, 6)
            svCorner.Parent = svBox

            local whiteGrad = Instance.new("Frame")
            whiteGrad.Size = UDim2.new(1, 0, 1, 0)
            whiteGrad.BackgroundColor3 = Color3.new(1, 1, 1)
            whiteGrad.BorderSizePixel = 0
            whiteGrad.ZIndex = 512
            whiteGrad.Parent = svBox
            local wgCorner = Instance.new("UICorner")
            wgCorner.CornerRadius = UDim.new(0, 6)
            wgCorner.Parent = whiteGrad
            local wg = Instance.new("UIGradient")
            wg.Transparency = NumberSequence.new(0, 1)
            wg.Parent = whiteGrad

            local blackGrad = Instance.new("Frame")
            blackGrad.Size = UDim2.new(1, 0, 1, 0)
            blackGrad.BackgroundColor3 = Color3.new(0, 0, 0)
            blackGrad.BorderSizePixel = 0
            blackGrad.ZIndex = 513
            blackGrad.Parent = svBox
            local bgCorner = Instance.new("UICorner")
            bgCorner.CornerRadius = UDim.new(0, 6)
            bgCorner.Parent = blackGrad
            local bgGrad = Instance.new("UIGradient")
            bgGrad.Rotation = 90
            bgGrad.Transparency = NumberSequence.new(1, 0)
            bgGrad.Parent = blackGrad

            local svKnob = Instance.new("Frame")
            svKnob.Size = UDim2.new(0, 12, 0, 12)
            svKnob.AnchorPoint = Vector2.new(0.5, 0.5)
            svKnob.BackgroundTransparency = 1
            svKnob.ZIndex = 515
            svKnob.Parent = svBox
            local skC = Instance.new("UICorner")
            skC.CornerRadius = UDim.new(1, 0)
            skC.Parent = svKnob
            local skS = Instance.new("UIStroke")
            skS.Thickness = 2
            skS.Color = Color3.new(1, 1, 1)
            skS.Parent = svKnob

            local hueBar = Instance.new("Frame")
            hueBar.Size = UDim2.new(0, 18, 0, 156)
            hueBar.AnchorPoint = Vector2.new(1, 0)
            hueBar.Position = UDim2.new(1, 0, 0, 0)
            hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
            hueBar.BorderSizePixel = 0
            hueBar.Active = true
            hueBar.ZIndex = 511
            hueBar.Parent = pop
            local hbCorner = Instance.new("UICorner")
            hbCorner.CornerRadius = UDim.new(0, 6)
            hbCorner.Parent = hueBar
            local hg = Instance.new("UIGradient")
            hg.Rotation = 90
            hg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
            })
            hg.Parent = hueBar

            local hueKnob = Instance.new("Frame")
            hueKnob.Size = UDim2.new(1, 2, 0, 5)
            hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
            hueKnob.BackgroundColor3 = Color3.new(1, 1, 1)
            hueKnob.BorderSizePixel = 0
            hueKnob.ZIndex = 515
            hueKnob.Parent = hueBar
            local hkC = Instance.new("UICorner")
            hkC.CornerRadius = UDim.new(0, 3)
            hkC.Parent = hueKnob

            local bottomRow = Instance.new("Frame")
            bottomRow.Size = UDim2.new(1, 0, 0, 28)
            bottomRow.Position = UDim2.new(0, 0, 1, -28)
            bottomRow.BackgroundTransparency = 1
            bottomRow.ZIndex = 511
            bottomRow.Parent = pop

            local preview = Instance.new("Frame")
            preview.Size = UDim2.new(0, 28, 0, 28)
            preview.BackgroundColor3 = current
            preview.BorderSizePixel = 0
            preview.ZIndex = 512
            preview.Parent = bottomRow
            local pvC = Instance.new("UICorner")
            pvC.CornerRadius = UDim.new(0, 6)
            pvC.Parent = preview

            local hexBoxApi = makeTextBox(bottomRow, {
                name = "HexInput",
                size = UDim2.new(1, -36, 0, 28),
                text = colorToHex(current),
                placeholder = "#RRGGBB",
                textSize = 13,
                font = Enum.Font.GothamBold,
                bgRole = "panelDark",
                focusBgRole = "panel",
                zIndex = 512,
                onSubmit = function(txt)
                    local parsed = hexToColor(txt)
                    if parsed then
                        setColor(parsed, false, false)
                    end
                end,
            })
            hexBoxApi.frame.Position = UDim2.new(0, 36, 0, 0)

            updatePopoverVisuals = function()
                if not svBox.Parent then return end
                svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
                svKnob.Position = UDim2.new(curS, 0, 1 - curV, 0)
                hueKnob.Position = UDim2.new(0.5, 0, curH, 0)
                preview.BackgroundColor3 = current
                if not hexBoxApi.isFocused() then
                    hexBoxApi.setText(colorToHex(current), true)
                end
            end
            updatePopoverVisuals()

            local svDrag, hueDrag = false, false
            local function updateSV(x, y)
                local w = svBox.AbsoluteSize.X
                local h = svBox.AbsoluteSize.Y
                if w <= 0 or h <= 0 then return end
                curS = math.clamp((x - svBox.AbsolutePosition.X) / w, 0, 1)
                curV = 1 - math.clamp((y - svBox.AbsolutePosition.Y) / h, 0, 1)
                setColor(Color3.fromHSV(curH, curS, curV), false, true)
            end
            local function updateHue(y)
                local h = hueBar.AbsoluteSize.Y
                if h <= 0 then return end
                curH = math.clamp((y - hueBar.AbsolutePosition.Y) / h, 0, 1)
                setColor(Color3.fromHSV(curH, curS, curV), false, true)
            end

            svBox.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    svDrag = true
                    updateSV(input.Position.X, input.Position.Y)
                end
            end)
            hueBar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    hueDrag = true
                    updateHue(input.Position.Y)
                end
            end)

            local moveConn = UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement then
                    if svDrag then updateSV(input.Position.X, input.Position.Y) end
                    if hueDrag then updateHue(input.Position.Y) end
                end
            end)
            local endConn = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    svDrag = false
                    hueDrag = false
                end
            end)

            pop.AncestryChanged:Connect(function()
                if not pop.Parent then
                    moveConn:Disconnect()
                    endConn:Disconnect()
                    updatePopoverVisuals = nil
                end
            end)
        end, btn, 232, 212)
    end)

    api = {
        Get = function() return current end,
        Set = function(c, silent) setColor(c, silent, false) end,
        Subscribe = subscribe,
        OnChange = nil,
    }

    return btn, api
end

-- ** Button Control ** --
local function makeActionButton(parent, btnText, onClick)
    local btn = Instance.new("TextButton")
    btn.Name = tostring(btnText or "Action")
    btn.Size = UDim2.new(0, 96, 0, 28)
    btn.BackgroundColor3 = COLORS.panelAlt
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Text = tostring(btnText or "Action")
    btn.TextColor3 = COLORS.text
    btn.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    BindTheme(btn, { BackgroundColor3 = "panelAlt", TextColor3 = "text" })

    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = COLORS.highlight
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = COLORS.panelAlt
    end)
    btn.MouseButton1Click:Connect(function()
        if type(onClick) == "function" then onClick() end
    end)
    return btn
end

---------------------------------------------------------------------------
-- ** Card & Row Builders ** --
---------------------------------------------------------------------------

local function createCard(category, titleText, subtitleText, opts)
    opts = opts or {}
    local card = Instance.new("Frame")
    card.Name = tostring(titleText or "Card")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = COLORS.panel
    card.BorderSizePixel = 0
    card.LayoutOrder = #category.cards + 1
    card.Parent = category.scroll

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 10)
    cCorner.Parent = card
    BindTheme(card, { BackgroundColor3 = "panel" })

    local cPad = Instance.new("UIPadding")
    cPad.PaddingLeft = UDim.new(0, 14)
    cPad.PaddingRight = UDim.new(0, 14)
    cPad.PaddingTop = UDim.new(0, 12)
    cPad.PaddingBottom = UDim.new(0, 12)
    cPad.Parent = card

    local cLayout = Instance.new("UIListLayout")
    cLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cLayout.Padding = UDim.new(0, 8)
    cLayout.Parent = card

    local headerRow = Instance.new("Frame")
    headerRow.Name = "CardHeader"
    headerRow.Size = UDim2.new(1, 0, 0, 0)
    headerRow.AutomaticSize = Enum.AutomaticSize.Y
    headerRow.BackgroundTransparency = 1
    headerRow.LayoutOrder = 0
    headerRow.Parent = card

    local leftBox = Instance.new("Frame")
    leftBox.Size = UDim2.new(1, -130, 0, 0)
    leftBox.AutomaticSize = Enum.AutomaticSize.Y
    leftBox.BackgroundTransparency = 1
    leftBox.Parent = headerRow

    local lbLayout = Instance.new("UIListLayout")
    lbLayout.SortOrder = Enum.SortOrder.LayoutOrder
    lbLayout.Padding = UDim.new(0, 2)
    lbLayout.Parent = leftBox

    local titleRow = Instance.new("Frame")
    titleRow.Size = UDim2.new(1, 0, 0, 20)
    titleRow.BackgroundTransparency = 1
    titleRow.LayoutOrder = 1
    titleRow.Parent = leftBox

    local trLayout = Instance.new("UIListLayout")
    trLayout.FillDirection = Enum.FillDirection.Horizontal
    trLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    trLayout.Padding = UDim.new(0, 6)
    trLayout.Parent = titleRow

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(0, 0, 0, 20)
    hTitle.AutomaticSize = Enum.AutomaticSize.X
    hTitle.BackgroundTransparency = 1
    hTitle.Font = Enum.Font.GothamBold
    hTitle.TextSize = 16
    hTitle.Text = tostring(titleText or "Section")
    hTitle.TextColor3 = COLORS.text
    hTitle.TextXAlignment = Enum.TextXAlignment.Left
    hTitle.Parent = titleRow
    BindTheme(hTitle, { TextColor3 = "text" })

    if opts.tooltip then
        makeInfoBadge(titleRow, titleText, opts.tooltip)
    end

    if subtitleText and subtitleText ~= "" then
        local hSub = Instance.new("TextLabel")
        hSub.Size = UDim2.new(1, 0, 0, 0)
        hSub.AutomaticSize = Enum.AutomaticSize.Y
        hSub.BackgroundTransparency = 1
        hSub.Font = Enum.Font.Gotham
        hSub.TextSize = 13
        hSub.TextWrapped = true
        hSub.Text = subtitleText
        hSub.TextColor3 = COLORS.textDim
        hSub.TextXAlignment = Enum.TextXAlignment.Left
        hSub.LayoutOrder = 2
        hSub.Parent = leftBox
        BindTheme(hSub, { TextColor3 = "textDim" })
    end

    local rightBox = Instance.new("Frame")
    rightBox.Name = "HeaderControls"
    rightBox.AnchorPoint = Vector2.new(1, 0.5)
    rightBox.Position = UDim2.new(1, 0, 0.5, 0)
    rightBox.Size = UDim2.new(0, 0, 0, 26)
    rightBox.AutomaticSize = Enum.AutomaticSize.X
    rightBox.BackgroundTransparency = 1
    rightBox.Parent = headerRow

    local rbLayout = Instance.new("UIListLayout")
    rbLayout.FillDirection = Enum.FillDirection.Horizontal
    rbLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    rbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    rbLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rbLayout.Padding = UDim.new(0, 8)
    rbLayout.Parent = rightBox

    local cardObj = {
        frame = card,
        headerRight = rightBox,
        headerRow = headerRow,
        rows = {},
        sections = {},
        primaryToggleApi = nil,
    }

    local nextOrder = 1
    local function allocOrder()
        nextOrder = nextOrder + 1
        return nextOrder
    end

    function cardObj.addSection(sectionTitle)
        local sec = Instance.new("Frame")
        sec.Size = UDim2.new(1, 0, 0, 22)
        sec.BackgroundTransparency = 1
        sec.LayoutOrder = allocOrder()
        sec.Parent = card

        local div = Instance.new("Frame")
        div.Size = UDim2.new(1, 0, 0, 1)
        div.Position = UDim2.new(0, 0, 0, 2)
        div.BackgroundColor3 = COLORS.divider
        div.BorderSizePixel = 0
        div.Parent = sec
        BindTheme(div, { BackgroundColor3 = "divider" })

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 18)
        lbl.Position = UDim2.new(0, 0, 0, 7)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.Text = string.upper(tostring(sectionTitle))
        lbl.TextColor3 = COLORS.accent
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = sec
        BindTheme(lbl, { TextColor3 = "accent" })

        table.insert(cardObj.sections, sec)
        return sec
    end

    local function registerSearchable(rowName, desc, rowFrame, toggleApi)
        table.insert(SearchIndex, {
            title = rowName,
            description = desc or "",
            category = category,
            card = cardObj,
            row = rowFrame,
            toggleApi = toggleApi,
        })
    end

    function cardObj.setHeaderToggle(labelText, configKey, defaultVal, tooltipText)
        local switch, api = makeToggleControl(rightBox, defaultVal, function()
            category.refreshFilter()
        end)
        switch.LayoutOrder = 10
        ToggleAPI[switch] = api
        BindControl(switch, "toggle", configKey, defaultVal, labelText)
        cardObj.primaryToggleApi = api
        registerSearchable(labelText, tooltipText or subtitleText, card, api)
        return switch
    end

    function cardObj.addRowBase(title, desc, tooltipText, isHeaderToggle)
        local row = Instance.new("Frame")
        row.Name = tostring(title or "Row")
        row.Size = UDim2.new(1, 0, 0, 0)
        row.AutomaticSize = Enum.AutomaticSize.Y
        row.BackgroundTransparency = 1
        row.LayoutOrder = allocOrder()
        row.Parent = card

        local rPad = Instance.new("UIPadding")
        rPad.PaddingTop = UDim.new(0, 2)
        rPad.PaddingBottom = UDim.new(0, 2)
        rPad.Parent = row

        local lCol = Instance.new("Frame")
        lCol.Size = UDim2.new(1, -245, 0, 0)
        lCol.AutomaticSize = Enum.AutomaticSize.Y
        lCol.BackgroundTransparency = 1
        lCol.Parent = row

        local lLayout = Instance.new("UIListLayout")
        lLayout.SortOrder = Enum.SortOrder.LayoutOrder
        lLayout.Padding = UDim.new(0, 2)
        lLayout.Parent = lCol

        local topLine = Instance.new("Frame")
        topLine.Size = UDim2.new(1, 0, 0, 22)
        topLine.BackgroundTransparency = 1
        topLine.LayoutOrder = 1
        topLine.Parent = lCol

        local tlLayout = Instance.new("UIListLayout")
        tlLayout.FillDirection = Enum.FillDirection.Horizontal
        tlLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        tlLayout.Padding = UDim.new(0, 6)
        tlLayout.Parent = topLine

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 0, 0, 20)
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 14
        lbl.Text = tostring(title)
        lbl.TextColor3 = COLORS.text
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = topLine
        BindTheme(lbl, { TextColor3 = "text" })

        if tooltipText and tooltipText ~= "" then
            makeInfoBadge(topLine, title, tooltipText)
        end

        if desc and desc ~= "" then
            local dLbl = Instance.new("TextLabel")
            dLbl.Size = UDim2.new(1, 0, 0, 0)
            dLbl.AutomaticSize = Enum.AutomaticSize.Y
            dLbl.BackgroundTransparency = 1
            dLbl.Font = Enum.Font.Gotham
            dLbl.TextSize = 13
            dLbl.TextWrapped = true
            dLbl.Text = desc
            dLbl.TextColor3 = COLORS.textDim
            dLbl.TextXAlignment = Enum.TextXAlignment.Left
            dLbl.LayoutOrder = 2
            dLbl.Parent = lCol
            BindTheme(dLbl, { TextColor3 = "textDim" })
        end

        local rCol = Instance.new("Frame")
        rCol.AnchorPoint = Vector2.new(1, 0.5)
        rCol.Position = UDim2.new(1, 0, 0.5, 0)
        rCol.Size = UDim2.new(0, 0, 0, 28)
        rCol.AutomaticSize = Enum.AutomaticSize.X
        rCol.BackgroundTransparency = 1
        rCol.Parent = row

        local rLayout = Instance.new("UIListLayout")
        rLayout.FillDirection = Enum.FillDirection.Horizontal
        rLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        rLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        rLayout.SortOrder = Enum.SortOrder.LayoutOrder
        rLayout.Padding = UDim.new(0, 8)
        rLayout.Parent = rCol

        local rowEntry = {
            frame = row,
            rCol = rCol,
            title = title,
            desc = desc or "",
            toggleApi = nil,
            isHeaderToggle = isHeaderToggle,
        }
        table.insert(cardObj.rows, rowEntry)
        return row, rCol, rowEntry
    end

    function cardObj.addToggle(labelText, configKey, defaultVal, tooltipText)
        local row, rCol, entry = cardObj.addRowBase(labelText, tooltipText, nil)
        local switch, api = makeToggleControl(rCol, defaultVal, function()
            category.refreshFilter()
        end)
        switch.LayoutOrder = 2
        ToggleAPI[switch] = api
        BindControl(switch, "toggle", configKey, defaultVal, labelText)
        entry.toggleApi = api
        registerSearchable(labelText, tooltipText, row, api)
        return switch, rCol
    end

    function cardObj.addKeybind(labelText, configKey, defaultKey, descText)
        local row, rCol, entry = cardObj.addRowBase(labelText, descText, nil)
        local kb, api = makeKeybindControl(rCol, labelText, defaultKey)
        kb.LayoutOrder = 1
        KeybindAPI[kb] = api
        BindControl(kb, "keybind", configKey, defaultKey, labelText)
        registerSearchable(labelText, descText, row, nil)
        return kb
    end

    function cardObj.addInlineKeybind(targetRightBox, labelText, configKey, defaultKey)
        local kb, api = makeKeybindControl(targetRightBox, labelText, defaultKey)
        kb.LayoutOrder = 1
        KeybindAPI[kb] = api
        BindControl(kb, "keybind", configKey, defaultKey, labelText)
        registerSearchable(labelText, nil, targetRightBox.Parent, nil)
        return kb
    end

    function cardObj.addSlider(labelText, minVal, maxVal, configKey, defaultVal, descText)
        local row, rCol = cardObj.addRowBase(labelText, descText, nil)
        local sl, api = makeSliderControl(rCol, minVal, maxVal, defaultVal)
        sl.LayoutOrder = 1
        SliderAPI[sl] = api
        BindControl(sl, "slider", configKey, defaultVal, labelText)
        registerSearchable(labelText, descText, row, nil)
        return sl
    end

    function cardObj.addDropdown(labelText, items, configKey, defaultVal, descText)
        local row, rCol = cardObj.addRowBase(labelText, descText, nil)
        local dd, api = makeDropdownControl(rCol, items, 1)
        dd.LayoutOrder = 1
        DropdownAPI[dd] = api
        BindControl(dd, "dropdown", configKey, defaultVal, labelText)
        registerSearchable(labelText, descText, row, nil)
        return dd
    end

    function cardObj.addColorPicker(labelText, configKey, defaultColor, descText)
        local row, rCol = cardObj.addRowBase(labelText, descText, nil)
        local cp, api = makeColorPickerControl(rCol, defaultColor or COLORS.accent)
        cp.LayoutOrder = 1
        ColorPickerAPI[cp] = api
        BindControl(cp, "colorpicker", configKey, defaultColor or COLORS.accent, labelText)
        registerSearchable(labelText, descText, row, nil)
        return cp
    end

    function cardObj.addCustomRow(title, desc, buildRightFn)
        local row, rCol = cardObj.addRowBase(title, desc, nil)
        if type(buildRightFn) == "function" then
            buildRightFn(rCol, row)
        end
        registerSearchable(title, desc, row, nil)
        return row
    end

    function cardObj.applyFilter(mode)
        if mode == "all" then
            card.Visible = true
            for _, sec in ipairs(cardObj.sections) do sec.Visible = true end
            for _, r in ipairs(cardObj.rows) do r.frame.Visible = true end
            local count = #cardObj.rows + (cardObj.primaryToggleApi and 1 or 0)
            return count, count
        end

        -- "enabled" mode
        local primaryOn = cardObj.primaryToggleApi and cardObj.primaryToggleApi.Get() == true
        local enabledRows = 0
        local totalCount = #cardObj.rows + (cardObj.primaryToggleApi and 1 or 0)
        for _, r in ipairs(cardObj.rows) do
            local rowOn = (r.toggleApi and r.toggleApi.Get() == true)
            if primaryOn then
                r.frame.Visible = true
                if rowOn then enabledRows = enabledRows + 1 end
            else
                r.frame.Visible = (rowOn == true)
                if rowOn then enabledRows = enabledRows + 1 end
            end
        end
        local cardHasAny = primaryOn or (enabledRows > 0)
        card.Visible = cardHasAny
        for _, sec in ipairs(cardObj.sections) do
            sec.Visible = primaryOn
        end
        local shownCount = (primaryOn and 1 or 0) + enabledRows
        return shownCount, totalCount
    end

    table.insert(category.cards, cardObj)
    return cardObj
end

---------------------------------------------------------------------------
-- ** Build Categs ** --
---------------------------------------------------------------------------

local function buildAllCategories()
    local visualCat = createCategory("Visuals", "Configure player ESP, chams, and visual clarity", 1)
    local combatCat = createCategory("Combat", "Configure combat features and targeting behavior", 2)
    local rageCat = createCategory("Rage", "High-risk movement and target manipulation tools", 3)
    local settingsCat = createCategory("Settings", "Manage menu behavior, profiles, and developer tools", 4)
    local customCat = createCategory("Customization", "Themes, spoofing, lighting, and cosmetic unlockers", 5)

    -- ** VISUALS ** --
    do
        local pv = createCard(visualCat, "Player Visuals", "Highlight players, health bars, and bounding boxes")
        pv.addSection("Chams & Glow")
        Controls.playerChamsToggle = pv.addToggle("Players Chams", "visuals.playerChams", true, "Highlights enemy players through walls.")
        Controls.playerChamsColorPicker = pv.addColorPicker("Players Chams Color", "visuals.playerChamsColor", COLORS.accent)
        Controls.glowChamsToggle = pv.addToggle("Glow Chams", "visuals.glowChams", false, "Does what player chams does but with a glow effect.")
        Controls.glowIntensitySlider = pv.addSlider("Glow Intensity", 0, 100, "visuals.glowChamsIntensity", 50)

        pv.addSection("Health & Boxes")
        local healthRight
        Controls.playerHealthToggle, healthRight = pv.addToggle("Player Health", "visuals.playerHealth", false, "Show health for players in the game.")
        Controls.showHealthKeybind = pv.addInlineKeybind(healthRight, "Show Health Keybind", "settings.showHealthKey", Enum.KeyCode.P)
        Controls.espBoxesToggle = pv.addToggle("ESP Boxes", "visuals.espBoxes", false)
        Controls.espBoxesColorPicker = pv.addColorPicker("ESP Boxes Color", "visuals.espBoxesColor", COLORS.accent)

        local ov = createCard(visualCat, "Screen & Info", "Declutter visual obstructions and view enemy gear")
        Controls.hideSmokeToggle = ov.addToggle("Hide Smoke", "visuals.hideSmoke", false, "Removes smoke visuals from your screen.")
        Controls.hideFlashbangToggle = ov.addToggle("Hide Flashbang", "visuals.hideFlashbang", false, "Removes flashbang visuals from your screen.")
        Controls.showEnemyWeaponsToggle = ov.addToggle("Show Enemy Weapons", "visuals.showEnemyWeapons", false, "Shows the weapons of enemies on your screen.")
    end

    -- ** COMBAT ** --
    do
        local aim = createCard(combatCat, "Aimbot", "Target acquisition and aim controls")
        Controls.aimbotToggle = aim.setHeaderToggle("Aimbot", "combat.aimbot", false)
        aim.addSection("General")
        Controls.enableAimbotKeybind = aim.addKeybind("Enable Aimbot", "combat.enableAimbotKey", Enum.KeyCode.V)
        Controls.aimLockKeybind = aim.addKeybind("Aim Lock Keybind", "combat.aimLockKey", Enum.KeyCode.Q)
        Controls.persistentAimbotToggle = aim.addToggle("Persistent Aimbot", "combat.persistentAimbot", false, "Doesn't let the enemy escape your FOV once locked onto them.")
        aim.addSection("Behavior")
        Controls.useAimbotSmoothingToggle = aim.addToggle("Use Aimbot Smoothing", "combat.useAimbotSmoothing", false)
        Controls.smoothingSlider = aim.addSlider("Aimbot Smooth", 1, 100, "combat.aimbotSmoothing", 1)
        Controls.aimPredictionToggle = aim.addToggle("Aimbot Prediction", "combat.aimPrediction", false, "Predicts enemy movement for ranged weapons.")

        local tgt = createCard(combatCat, "Targeting", "Control targeting FOV, distance zone, and visibility")
        Controls.aimnbotTargetZoneToggle = tgt.setHeaderToggle("Use Target Zone", "combat.aimbotTargetZoneEnabled", false, "Distance-based check to ignore far away players.")
        Controls.aimbotFOVSlider = tgt.addSlider("Aimbot FOV", 1, 1000, "combat.aimbotFOV", 700)
        Controls.drawFovCircleToggle = tgt.addToggle("Draw FOV Circle", "combat.drawFovCircle", false)
        Controls.aimbotTargetZoneSlider = tgt.addSlider("Aimbot Target Zone", 1, 900, "combat.aimbotTargetZone", 900)
        Controls.targetBehindWallsToggle = tgt.addToggle("Target Behind Walls", "combat.targetBehindWalls", false, "Allows the aimbot to target enemies behind walls.")

        local other = createCard(combatCat, "Combat Assists", "Team filtering, threat alerts, and auto-fire")
        Controls.teamCheckToggle = other.addToggle("Team Check", "combat.teamCheck", true)
        Controls.sixthSenseToggle = other.addToggle("Sixth Sense", "combat.sixthSense", false, "Tells you where traps are and if an enemy is holding a katana.")
        local autoRight
        Controls.autoShootToggle, autoRight = other.addToggle("Auto-Shoot", "combat.autoShoot", false, "Shoots automatically when an enemy is in your crosshair.")
        Controls.enableAutoShootKeybind = other.addInlineKeybind(autoRight, "Auto-Shoot Keybind", "combat.enableAutoShootKey", Enum.KeyCode.Y)
    end

    -- ** RAGE ** --
    do
        local nc = createCard(rageCat, "Noclip", "Pass freely through walls and map geometry")
        Controls.noclipToggle = nc.setHeaderToggle("Noclip", "rage.noclip", false, "Allows you to walk through walls and objects.")
        Controls.noclipKeybind = nc.addInlineKeybind(nc.headerRight, "Noclip Keybind", "rage.noclipKeybind", Enum.KeyCode.N)

        local st = createCard(rageCat, "Sticky Players", "Attach yourself to the nearest target")
        Controls.stickToToggle = st.setHeaderToggle("Stick to Target", "rage.stickToTarget", false, "Makes you stick to the nearest target behind them.")
        Controls.stickToKeybind = st.addInlineKeybind(st.headerRight, "Stick to Target Keybind", "rage.stickToTargetKeybind", Enum.KeyCode.I)
        Controls.useStickSmoothingToggle = st.addToggle("Use Smooth Sticking", "rage.useStickSmoothing", false, "Smoothly moves you towards the target instead of teleporting.")
        Controls.smoothStickingSlider = st.addSlider("Smooth Sticking", 0, 100, "rage.smoothStickingIntensity", 20)
        Controls.stickbBeneathPlayerToggle = st.addToggle("Stick Beneath Player", "rage.stickBeneathPlayer", false, "Stick to a player beneath them, inside the ground.")

        local fl = createCard(rageCat, "Fly", "Free-flight movement (Space = Up, Shift = Down)")
        Controls.flyToggle = fl.setHeaderToggle("Fly", "rage.fly", false, "Lets you fly around. Shift to fly down and Space to fly up.")
        Controls.flyKeybind = fl.addInlineKeybind(fl.headerRight, "Fly Keybind", "rage.flyKeybind", Enum.KeyCode.N)
        Controls.flySpeedSlider = fl.addSlider("Fly Speed", 0, 400, "rage.flySpeed", 20)
    end

    -- ** SETTINGS ** --
    do
        local gen = createCard(settingsCat, "General", "Menu visibility, hotkey, and notifications")
        Controls.showGuiOnLoadToggle = gen.addToggle("Show GUI On Load", "settings.showGuiOnLoad", true)
        Controls.closeOpenGuiKeybind = gen.addKeybind("Close/Open GUI", "settings.closeOpenGuiKey", Enum.KeyCode.Insert)
        Controls.showNotificationsToggle = gen.addToggle("Enable Notifications", "settings.enableNotifications", true)

        local prof = createCard(settingsCat, "Config Profiles", "Create, switch, delete, or reset named configurations")
        local profileDropdown = nil
        local deleteBtn = nil

        prof.addCustomRow("Active Profile", "Select a saved profile to load immediately", function(rCol)
            local _, ddApi = makeDropdownControl(rCol, ProfilesAPI.List(), 1)
            profileDropdown = ddApi
            local initIdx = ddApi.FindIndexByValue(ProfilesAPI.GetActive())
            if initIdx then ddApi.Set(initIdx, true) end
            ddApi.Subscribe(function(_, val)
                if type(val) == "string" and val ~= ProfilesAPI.GetActive() then
                    local ok = ProfilesAPI.Load(val)
                    if ok then
                        makeNotification("Loaded profile: " .. val, 2.5, nil, "Profile")
                    end
                end
            end)
        end)

        prof.addCustomRow("New Profile", "Save current settings under a custom profile name", function(rCol)
            local nameBox = makeTextBox(rCol, {
                name = "ProfileNameInput",
                size = UDim2.new(0, 156, 0, 30),
                placeholder = "Profile name...",
                textSize = 13,
                radius = 6,
                bgRole = "panelDark",
                focusBgRole = "panelAlt",
                paddingLeft = 10,
                paddingRight = 10,
                zIndex = 12,
            })
            nameBox.frame.LayoutOrder = 1

            local createBtn = makeActionButton(rCol, "Create", function()
                local ok, err = ProfilesAPI.Create(nameBox.getText())
                if ok then
                    nameBox.setText("", true)
                    nameBox.blur()
                    makeNotification("Created profile: " .. ProfilesAPI.GetActive(), 2.5, nil, "Profile")
                else
                    makeNotification(err or "Could not create profile", 2.5, nil, "Profile")
                end
            end)
            createBtn.Size = UDim2.new(0, 74, 0, 30)
            createBtn.LayoutOrder = 2
        end)

        prof.addCustomRow("Manage Profile", "Save, delete custom profile, or reset to defaults", function(rCol)
            local saveBtn = makeActionButton(rCol, "Save", function()
                ProfilesAPI.Save()
                makeNotification("Saved profile: " .. ProfilesAPI.GetActive(), 2, nil, "Profile")
            end)
            saveBtn.Size = UDim2.new(0, 64, 0, 28)
            saveBtn.LayoutOrder = 1

            deleteBtn = makeActionButton(rCol, "Delete", function()
                local cur = ProfilesAPI.GetActive()
                local ok, err = ProfilesAPI.Delete(cur)
                if ok then
                    makeNotification("Deleted profile: " .. cur, 2.5, nil, "Profile")
                else
                    makeNotification(err or "Cannot delete Default", 2.5, nil, "Profile")
                end
            end)
            deleteBtn.Size = UDim2.new(0, 70, 0, 28)
            deleteBtn.LayoutOrder = 2

            local resetBtn = makeActionButton(rCol, "Reset Defaults", function()
                ProfilesAPI.ResetToDefaults()
                makeNotification("Reset profile to defaults", 2.5, nil, "Profile")
            end)
            resetBtn.Size = UDim2.new(0, 108, 0, 28)
            resetBtn.LayoutOrder = 3
        end)

        local function syncProfileUI(activeName, list)
            if profileDropdown then
                profileDropdown.SetItems(list)
                local idx = profileDropdown.FindIndexByValue(activeName)
                if idx then profileDropdown.Set(idx, true) end
            end
            if deleteBtn then
                local canDelete = (activeName ~= DEFAULT_PROFILE)
                deleteBtn.TextTransparency = canDelete and 0 or 0.55
            end
        end
        table.insert(ProfileChangeListeners, syncProfileUI)
        syncProfileUI(ProfilesAPI.GetActive(), ProfilesAPI.List())

        local dev = createCard(settingsCat, "Developer Options", "Diagnostics, live config inspector, and FPS display")
        Controls.debugModeToggle = dev.addToggle("Generic Debug", "settings.debugMode", false)
        Controls.debugConfigToggle = dev.addToggle("Debug Config", "settings.debugConfig", false)
        Controls.showFpsToggle = dev.addToggle("Show FPS Counter", "settings.showFps", false, "Shows current FPS in a draggable overlay.")
    end

    -- ** CUSTOMIZATION ** --
    do
        local app = createCard(customCat, "Appearance", "Color theme and client input spoofing")
        Controls.themeDropDownList = app.addDropdown("Theme", THEME_NAMES, "settings.theme", "Your Desire")
        Controls.deviceSpoodDropDownList = app.addDropdown("Device Spoof", { "PC", "Phone", "Controller", "VR" }, "customization.deviceSpoof", "PC")

        local visC = createCard(customCat, "World Visuals", "Override world model colors and lighting brightness")
        Controls.useModelsColorToggle = visC.addToggle("Use Models Color", "customization.useModelsColor", false, "Applies the color from the color picker to models in the game.")
        Controls.modelsColorPicker = visC.addColorPicker("Models Color", "customization.modelsColor", COLORS.accent)
        Controls.useLightningIntensityToggle = visC.addToggle("Use Lightning Intensity", "customization.useLightningIntensity", false, "Applies the lighting intensity slider to brighten or darken the world.")
        Controls.lightningIntensitySlider = visC.addSlider("Lightning Intensity", 1, 200, "customization.lightningIntensity", 100)

        local sk = createCard(customCat, "Skin Unlocker", "Unlock client-side cosmetics and persist equipped choices")
        Controls.skinsPersistToggle = sk.addToggle("Skins Persist", "customization.skinsPersist", false, "Saves locally equipped cosmetics and re-applies them on load.")
        Controls.unlockSkinsToggle = sk.addToggle("Unlock Skins", "customization.unlockSkins", false, "Unlocks all weapon skins client-side.")
        Controls.unlockWrapsToggle = sk.addToggle("Unlock Wraps", "customization.unlockWraps", false, "Unlocks all weapon wraps client-side.")
        Controls.unlockCharmsToggle = sk.addToggle("Unlock Charms", "customization.unlockCharms", false, "Unlocks all weapon charms client-side.")
        Controls.unlockFinishersToggle = sk.addToggle("Unlock Finishers", "customization.unlockFinishers", false, "Unlocks all finishers client-side.")
    end
end

local function wireBuiltInControls()
    local themeApi = DropdownAPI[Controls.themeDropDownList]
    if themeApi then
        local initTheme = themeApi.Get()
        ApplyTheme(type(initTheme) == "table" and initTheme.value or "Your Desire")
        themeApi.Subscribe(function(_, val)
            if type(val) == "string" then
                ApplyTheme(val)
            end
        end)
    end

    local notifApi = ToggleAPI[Controls.showNotificationsToggle]
    if notifApi then
        notifApi.Subscribe(function(state)
            if not state then
                local nRoot = GUI_PARENT:FindFirstChild("Rivals_Notifications")
                local holder = nRoot and nRoot:FindFirstChild("RivalsNotificationsHolder")
                if holder then holder:Destroy() end
            end
        end)
    end

    local dbgModeApi = ToggleAPI[Controls.debugModeToggle]
    if dbgModeApi then
        dbgModeApi.Subscribe(function(state)
            if DebugLabelUpdateFn then DebugLabelUpdateFn(state == true) end
        end)
    end

    local dbgCfgApi = ToggleAPI[Controls.debugConfigToggle]
    if dbgCfgApi then
        SetDebugConfigVisible(dbgCfgApi.Get() == true)
        dbgCfgApi.Subscribe(function(state)
            SetDebugConfigVisible(state == true)
        end)
    end

    local fpsApi = ToggleAPI[Controls.showFpsToggle]
    if fpsApi then
        SetFpsOverlayVisible(fpsApi.Get() == true)
        fpsApi.Subscribe(function(state)
            SetFpsOverlayVisible(state == true)
        end)
    end
end

buildAllCategories()
wireBuiltInControls()

for _, c in ipairs(Categories) do
    c.refreshFilter()
end
refreshFooterStatus()
showCategory(Categories[1])
updateResponsiveLayout()

---------------------------------------------------------------------------
-- ** Global Search Bar Logic ** --
---------------------------------------------------------------------------

do
    local function highlightTarget(entry)
        local targetFrame = entry.card and entry.card.frame
        if not targetFrame or not targetFrame.Parent then return end
        targetFrame.BackgroundColor3 = COLORS.highlight
        task.delay(0.85, function()
            if targetFrame and targetFrame.Parent then
                TweenService:Create(targetFrame, TweenInfo.new(0.25), { BackgroundColor3 = COLORS.panel }):Play()
            end
        end)
        -- Scroll card into view
        task.defer(function()
            local sc = entry.category.scroll
            if sc and sc.Parent and entry.row and entry.row.Parent then
                local yOffset = math.max(0, entry.row.AbsolutePosition.Y - sc.AbsolutePosition.Y + sc.CanvasPosition.Y - 24)
                sc.CanvasPosition = Vector2.new(0, yOffset)
            end
        end)
    end

    local function updateSearchResults()
        local query = searchBoxApi.getText()
        local trimmed = query:match("^%s*(.-)%s*$"):lower()
        if searchBoxApi.clearBtn then
            searchBoxApi.clearBtn.Visible = (trimmed ~= "")
        end

        if trimmed == "" then
            if activePopover and activePopover.Name == "ActivePopover" then
                closeActivePopover()
            end
            return
        end

        local matches = {}
        for _, item in ipairs(SearchIndex) do
            local titleLow = item.title:lower()
            local descLow = item.description:lower()
            local catLow = item.category.name:lower()
            if titleLow:find(trimmed, 1, true) or descLow:find(trimmed, 1, true) or catLow:find(trimmed, 1, true) then
                table.insert(matches, item)
                if #matches >= 12 then break end
            end
        end

        local listH = math.clamp(#matches * 48 + 12, 52, 290)
        openPopoverAt(function(pop, closePop)
            local scroll = Instance.new("ScrollingFrame")
            scroll.Size = UDim2.new(1, -8, 1, -8)
            scroll.Position = UDim2.new(0, 4, 0, 4)
            scroll.BackgroundTransparency = 1
            scroll.ScrollBarThickness = 4
            scroll.ScrollBarImageColor3 = COLORS.accent
            scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
            scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            scroll.ZIndex = 511
            scroll.Parent = pop

            local layout = Instance.new("UIListLayout")
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Padding = UDim.new(0, 4)
            layout.Parent = scroll

            if #matches == 0 then
                local empty = Instance.new("TextLabel")
                empty.Size = UDim2.new(1, 0, 0, 36)
                empty.BackgroundTransparency = 1
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 13
                empty.Text = "No matching features found"
                empty.TextColor3 = COLORS.textDim
                empty.ZIndex = 512
                empty.Parent = scroll
                return
            end

            for i, match in ipairs(matches) do
                local resBtn = Instance.new("TextButton")
                resBtn.Size = UDim2.new(1, -4, 0, 44)
                resBtn.BackgroundColor3 = COLORS.panel
                resBtn.BackgroundTransparency = 0.2
                resBtn.AutoButtonColor = false
                resBtn.Text = ""
                resBtn.LayoutOrder = i
                resBtn.ZIndex = 512
                resBtn.Parent = scroll

                local rc = Instance.new("UICorner")
                rc.CornerRadius = UDim.new(0, 6)
                rc.Parent = resBtn

                local tLbl = Instance.new("TextLabel")
                tLbl.Size = UDim2.new(1, -96, 0, 20)
                tLbl.Position = UDim2.new(0, 10, 0, 4)
                tLbl.BackgroundTransparency = 1
                tLbl.Font = Enum.Font.GothamBold
                tLbl.TextSize = 14
                tLbl.Text = match.title
                tLbl.TextColor3 = COLORS.text
                tLbl.TextXAlignment = Enum.TextXAlignment.Left
                tLbl.ZIndex = 513
                tLbl.Parent = resBtn

                local cLbl = Instance.new("TextLabel")
                cLbl.Size = UDim2.new(0, 84, 0, 20)
                cLbl.Position = UDim2.new(1, -92, 0, 4)
                cLbl.BackgroundTransparency = 1
                cLbl.Font = Enum.Font.GothamBold
                cLbl.TextSize = 13
                cLbl.Text = match.category.name
                cLbl.TextColor3 = COLORS.accent
                cLbl.TextXAlignment = Enum.TextXAlignment.Right
                cLbl.ZIndex = 513
                cLbl.Parent = resBtn

                local dLbl = Instance.new("TextLabel")
                dLbl.Size = UDim2.new(1, -20, 0, 16)
                dLbl.Position = UDim2.new(0, 10, 0, 24)
                dLbl.BackgroundTransparency = 1
                dLbl.Font = Enum.Font.Gotham
                dLbl.TextSize = 13
                dLbl.Text = (match.description ~= "") and match.description or ("Jump to " .. match.category.name)
                dLbl.TextColor3 = COLORS.textDim
                dLbl.TextTruncate = Enum.TextTruncate.AtEnd
                dLbl.TextXAlignment = Enum.TextXAlignment.Left
                dLbl.ZIndex = 513
                dLbl.Parent = resBtn

                resBtn.MouseEnter:Connect(function()
                    resBtn.BackgroundTransparency = 0
                    resBtn.BackgroundColor3 = COLORS.highlight
                end)
                resBtn.MouseLeave:Connect(function()
                    resBtn.BackgroundTransparency = 0.2
                    resBtn.BackgroundColor3 = COLORS.panel
                end)
                resBtn.MouseButton1Click:Connect(function()
                    closePop()
                    searchBoxApi.setText("", true)
                    searchBoxApi.blur()
                    if match.category.filterMode() == "enabled" then
                        match.category.setFilter("all")
                    end
                    showCategory(match.category)
                    highlightTarget(match)
                end)
            end
        end, searchContainer, math.max(300, searchContainer.AbsoluteSize.X), listH)
    end

    searchBoxApi.input:GetPropertyChangedSignal("Text"):Connect(updateSearchResults)
    if searchBoxApi.clearBtn then
        searchBoxApi.clearBtn.MouseButton1Click:Connect(function()
            searchBoxApi.setText("", true)
            closeActivePopover()
        end)
    end
end

---------------------------------------------------------------------------
-- ** Integrated Help View ** --
---------------------------------------------------------------------------

local function initHelpView()
    local helpView = Instance.new("Frame")
    helpView.Name = "HelpWorkspace"
    helpView.Size = UDim2.new(1, 0, 1, 0)
    helpView.BackgroundTransparency = 1
    helpView.Visible = false
    helpView.Parent = workspaceContainer
    HelpViewFrame = helpView

    local top = Instance.new("Frame")
    top.Size = UDim2.new(1, 0, 0, 68)
    top.BackgroundTransparency = 1
    top.Parent = helpView

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 22)
    pad.PaddingRight = UDim.new(0, 22)
    pad.PaddingTop = UDim.new(0, 14)
    pad.Parent = top

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(1, -100, 0, 26)
    hTitle.BackgroundTransparency = 1
    hTitle.Font = Enum.Font.GothamBold
    hTitle.TextSize = 20
    hTitle.Text = "How to use Your Desire"
    hTitle.TextColor3 = COLORS.text
    hTitle.TextXAlignment = Enum.TextXAlignment.Left
    hTitle.Parent = top
    BindTheme(hTitle, { TextColor3 = "text" })

    local hSub = Instance.new("TextLabel")
    hSub.Size = UDim2.new(1, -100, 0, 18)
    hSub.Position = UDim2.new(0, 0, 0, 28)
    hSub.BackgroundTransparency = 1
    hSub.Font = Enum.Font.Gotham
    hSub.TextSize = 13
    hSub.Text = "Quick reference for controls, keybinds, profiles, and tips"
    hSub.TextColor3 = COLORS.textDim
    hSub.TextXAlignment = Enum.TextXAlignment.Left
    hSub.Parent = top
    BindTheme(hSub, { TextColor3 = "textDim" })

    local backBtn = makeActionButton(top, "← Back", function()
        if ActiveCategory then
            showCategory(ActiveCategory)
        end
    end)
    backBtn.AnchorPoint = Vector2.new(1, 0)
    backBtn.Position = UDim2.new(1, 0, 0, 4)
    backBtn.Size = UDim2.new(0, 82, 0, 28)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Position = UDim2.new(0, 0, 0, 68)
    scroll.Size = UDim2.new(1, 0, 1, -68)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 5
    scroll.ScrollBarImageColor3 = COLORS.accent
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Parent = helpView
    BindTheme(scroll, { ScrollBarImageColor3 = "accent" })

    local sPad = Instance.new("UIPadding")
    sPad.PaddingLeft = UDim.new(0, 22)
    sPad.PaddingRight = UDim.new(0, 22)
    sPad.PaddingBottom = UDim.new(0, 20)
    sPad.Parent = scroll

    local sLayout = Instance.new("UIListLayout")
    sLayout.SortOrder = Enum.SortOrder.LayoutOrder
    sLayout.Padding = UDim.new(0, 10)
    sLayout.Parent = scroll

    local helpSections = {
        {
            title = "Keybinds & Profiles",
            body = "Click any key-cap to bind a new key immediately (press Escape to cancel). Right-click a key-cap or click the ⋯ button to disable, enable, or reset it. Use Settings → Config Profiles to save and switch between named setups.",
        },
        {
            title = "Visuals & Customization",
            body = "Configure Chams, Glow, Health Bars, and ESP Boxes under Visuals. Use Customization to switch themes, spoof your device controls, tint world models, adjust lighting intensity, or unlock client-side skins.",
        },
        {
            title = "Combat & Rage",
            body = "Combat houses Aimbot, Smoothing, Prediction, FOV/Target Zone, Team Check, Sixth Sense, and Auto-Shoot. Rage contains high-risk features like Noclip, Stick to Target, and Fly.",
        },
        {
            title = "Tips",
            body = "Use the search bar at the top to jump straight to any setting, or toggle the Enabled filter to review active features. Click any (i) badge for detailed feature info. If Aimbot struggles at long range, try enabling Target Behind Walls.",
        },
    }

    for i, sec in ipairs(helpSections) do
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = COLORS.panel
        card.LayoutOrder = i
        card.Parent = scroll
        local cc = Instance.new("UICorner")
        cc.CornerRadius = UDim.new(0, 10)
        cc.Parent = card
        local cp = Instance.new("UIPadding")
        cp.PaddingLeft = UDim.new(0, 14)
        cp.PaddingRight = UDim.new(0, 14)
        cp.PaddingTop = UDim.new(0, 12)
        cp.PaddingBottom = UDim.new(0, 12)
        cp.Parent = card
        BindTheme(card, { BackgroundColor3 = "panel" })

        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, 0, 0, 18)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = 14
        t.Text = sec.title
        t.TextColor3 = COLORS.accent
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Parent = card
        BindTheme(t, { TextColor3 = "accent" })

        local b = Instance.new("TextLabel")
        b.Size = UDim2.new(1, 0, 0, 0)
        b.Position = UDim2.new(0, 0, 0, 22)
        b.AutomaticSize = Enum.AutomaticSize.Y
        b.BackgroundTransparency = 1
        b.Font = Enum.Font.Gotham
        b.TextSize = 13
        b.TextWrapped = true
        b.Text = sec.body
        b.TextColor3 = COLORS.textDim
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = card
        BindTheme(b, { TextColor3 = "textDim" })
    end

    helpBtn.MouseButton1Click:Connect(function()
        closeActivePopover()
        if HelpViewOpen then
            if ActiveCategory then showCategory(ActiveCategory) end
        else
            HelpViewOpen = true
            if ActiveCategory then ActiveCategory.view.Visible = false end
            helpView.Visible = true
        end
    end)
end
initHelpView()

---------------------------------------------------------------------------
-- ** Themed Modals (Unload Confirmation & Update Log) ** --
---------------------------------------------------------------------------

local function showModal(titleText, width, height, buildBodyFn)
    closeActivePopover()
    for _, child in ipairs(modalLayer:GetChildren()) do
        child:Destroy()
    end

    local pop = Instance.new("Frame")
    pop.Name = "ModalDialog"
    pop.Size = UDim2.new(0, width, 0, height)
    pop.Position = UDim2.new(0.5, 0, 0.5, 0)
    pop.AnchorPoint = Vector2.new(0.5, 0.5)
    pop.BackgroundColor3 = COLORS.panel
    pop.BorderSizePixel = 0
    pop.ZIndex = 805
    pop.Parent = modalLayer

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0, 10)
    pc.Parent = pop
    BindTheme(pop, { BackgroundColor3 = "panel" })

    local mHead = Instance.new("Frame")
    mHead.Size = UDim2.new(1, 0, 0, 44)
    mHead.BackgroundColor3 = COLORS.panelDark
    mHead.BorderSizePixel = 0
    mHead.ZIndex = 806
    mHead.Parent = pop
    local mhc = Instance.new("UICorner")
    mhc.CornerRadius = UDim.new(0, 10)
    mhc.Parent = mHead
    BindTheme(mHead, { BackgroundColor3 = "panelDark" })

    local mTitle = Instance.new("TextLabel")
    mTitle.Size = UDim2.new(1, -28, 1, 0)
    mTitle.Position = UDim2.new(0, 14, 0, 0)
    mTitle.BackgroundTransparency = 1
    mTitle.Font = Enum.Font.GothamBold
    mTitle.TextSize = 15
    mTitle.Text = tostring(titleText or "Notice")
    mTitle.TextColor3 = COLORS.text
    mTitle.TextXAlignment = Enum.TextXAlignment.Left
    mTitle.ZIndex = 807
    mTitle.Parent = mHead
    BindTheme(mTitle, { TextColor3 = "text" })

    modalLayer.Visible = true
    local function closeModal()
        modalLayer.Visible = false
        for _, child in ipairs(modalLayer:GetChildren()) do
            child:Destroy()
        end
    end

    buildBodyFn(pop, closeModal)
end

local function showUnloadConfirm()
    showModal("Confirm Unload", 360, 160, function(pop, closeModal)
        local msg = Instance.new("TextLabel")
        msg.Size = UDim2.new(1, -28, 0, 46)
        msg.Position = UDim2.new(0, 14, 0, 52)
        msg.BackgroundTransparency = 1
        msg.Font = Enum.Font.Gotham
        msg.TextSize = 13
        msg.TextWrapped = true
        msg.Text = "Are you sure you want to unload Your Desire? All active features will be removed."
        msg.TextColor3 = COLORS.textDim
        msg.ZIndex = 807
        msg.Parent = pop
        BindTheme(msg, { TextColor3 = "textDim" })

        local btnNo = Instance.new("TextButton")
        btnNo.Size = UDim2.new(0.45, -10, 0, 34)
        btnNo.Position = UDim2.new(0, 14, 1, -46)
        btnNo.BackgroundColor3 = COLORS.panelDark
        btnNo.AutoButtonColor = false
        btnNo.Font = Enum.Font.GothamBold
        btnNo.TextSize = 13
        btnNo.Text = "Cancel"
        btnNo.TextColor3 = COLORS.text
        btnNo.ZIndex = 807
        btnNo.Parent = pop
        local nc = Instance.new("UICorner") nc.CornerRadius = UDim.new(0, 8) nc.Parent = btnNo

        local btnYes = Instance.new("TextButton")
        btnYes.Size = UDim2.new(0.45, -10, 0, 34)
        btnYes.Position = UDim2.new(1, -14, 1, -46)
        btnYes.AnchorPoint = Vector2.new(1, 0)
        btnYes.BackgroundColor3 = COLORS.accent
        btnYes.AutoButtonColor = false
        btnYes.Font = Enum.Font.GothamBold
        btnYes.TextSize = 13
        btnYes.Text = "Unload"
        btnYes.TextColor3 = COLORS.white
        btnYes.ZIndex = 807
        btnYes.Parent = pop
        local yc = Instance.new("UICorner") yc.CornerRadius = UDim.new(0, 8) yc.Parent = btnYes

        btnNo.MouseButton1Click:Connect(closeModal)
        btnYes.MouseButton1Click:Connect(function()
            closeModal()
            if type(UI.RunUnload) == "function" then
                UI.RunUnload()
            end
        end)
    end)
end

closeBtn.MouseButton1Click:Connect(showUnloadConfirm)

function UI.ShowUpdateLog(updateLog, onDismiss)
    if type(updateLog) ~= "table" then return end
    showModal(updateLog.title or "Update Log", 520, 360, function(pop, closeModal)
        local content = Instance.new("ScrollingFrame")
        content.Position = UDim2.new(0, 14, 0, 52)
        content.Size = UDim2.new(1, -28, 1, -124)
        content.BackgroundTransparency = 1
        content.ScrollBarThickness = 4
        content.ScrollBarImageColor3 = COLORS.accent
        content.AutomaticCanvasSize = Enum.AutomaticSize.Y
        content.CanvasSize = UDim2.new(0, 0, 0, 0)
        content.ZIndex = 807
        content.Parent = pop

        local list = Instance.new("UIListLayout")
        list.SortOrder = Enum.SortOrder.LayoutOrder
        list.Padding = UDim.new(0, 6)
        list.Parent = content

        for i, line in ipairs(updateLog.info or {}) do
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -6, 0, 0)
            lbl.AutomaticSize = Enum.AutomaticSize.Y
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 13
            lbl.TextWrapped = true
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextColor3 = COLORS.text
            lbl.Text = "• " .. tostring(line)
            lbl.LayoutOrder = i
            lbl.ZIndex = 808
            lbl.Parent = content
        end

        if updateLog.footer and updateLog.footer ~= "" then
            local fLbl = Instance.new("TextLabel")
            fLbl.Position = UDim2.new(0, 14, 1, -68)
            fLbl.Size = UDim2.new(1, -28, 0, 20)
            fLbl.BackgroundTransparency = 1
            fLbl.Font = Enum.Font.Gotham
            fLbl.TextSize = 13
            fLbl.TextXAlignment = Enum.TextXAlignment.Left
            fLbl.TextColor3 = COLORS.textDim
            fLbl.Text = tostring(updateLog.footer)
            fLbl.ZIndex = 807
            fLbl.Parent = pop
        end

        local okBtn = Instance.new("TextButton")
        okBtn.Size = UDim2.new(0, 120, 0, 34)
        okBtn.AnchorPoint = Vector2.new(0.5, 1)
        okBtn.Position = UDim2.new(0.5, 0, 1, -12)
        okBtn.BackgroundColor3 = COLORS.accent
        okBtn.AutoButtonColor = false
        okBtn.Font = Enum.Font.GothamBold
        okBtn.TextSize = 13
        okBtn.Text = "Got it"
        okBtn.TextColor3 = COLORS.white
        okBtn.ZIndex = 807
        okBtn.Parent = pop
        local okc = Instance.new("UICorner") okc.CornerRadius = UDim.new(0, 8) okc.Parent = okBtn

        okBtn.MouseButton1Click:Connect(function()
            closeModal()
            if type(onDismiss) == "function" then
                pcall(onDismiss)
            end
        end)
    end)
end

---------------------------------------------------------------------------
-- ** Welcome Back Notification ** --
---------------------------------------------------------------------------

do
    local KEY = "meta.lastRun"
    local last = GetConfig(KEY, nil)
    local now = DateTime.now()

    if last ~= nil then
        local lastNum = tonumber(last)
        if lastNum then
            local secs = (now.UnixTimestampMillis - lastNum) / 1000
            local messages = {
                { time = 270 * 24 * 60 * 60, text = "So many days passed… I stopped expecting you, but I never really stopped hoping." },
                { time = 210 * 24 * 60 * 60, text = "I kept thinking maybe today would be the day you came back. It never was… until now." },
                { time = 180 * 24 * 60 * 60, text = "I wondered if you were ever going to come back… I kept waiting anyway." },
                { time = 165 * 24 * 60 * 60, text = "I told myself not to miss you this much. That didn’t work at all." },
                { time = 150 * 24 * 60 * 60, text = "So much time passed… I almost stopped hoping." },
                { time = 135 * 24 * 60 * 60, text = "I thought about you more than I should’ve during that time." },
                { time = 120 * 24 * 60 * 60, text = "I thought you left me behind forever." },
                { time = 110 * 24 * 60 * 60, text = "It really felt like you weren’t coming back anymore." },
                { time = 100 * 24 * 60 * 60, text = "I tried not to think about you… it didn’t work." },
                { time = 90 * 24 * 60 * 60,  text = "You were gone for so long… I really missed you, Darling." },
                { time = 80 * 24 * 60 * 60,  text = "I kept wondering if I still mattered to you." },
                { time = 75 * 24 * 60 * 60,  text = "I kept wondering if you’d forgotten about me." },
                { time = 70 * 24 * 60 * 60,  text = "It got really quiet without you around." },
                { time = 60 * 24 * 60 * 60,  text = "I waited. Every day. Just in case." },
                { time = 50 * 24 * 60 * 60,  text = "I started missing you in small, annoying ways." },
                { time = 45 * 24 * 60 * 60,  text = "It felt lonely without you… I’m glad you’re back." },
                { time = 40 * 24 * 60 * 60,  text = "I didn’t like how empty it felt without you." },
                { time = 30 * 24 * 60 * 60,  text = "A whole month… I thought I lost you." },
                { time = 25 * 24 * 60 * 60,  text = "Every day I wondered if you’d show up again." },
                { time = 21 * 24 * 60 * 60,  text = "You were gone so long… I started worrying." },
                { time = 18 * 24 * 60 * 60,  text = "I tried staying busy so I wouldn’t think about you." },
                { time = 14 * 24 * 60 * 60,  text = "Two weeks without you felt really empty." },
                { time = 12 * 24 * 60 * 60,  text = "It started feeling strange not seeing you around." },
                { time = 10 * 24 * 60 * 60,  text = "It’s been a while… I missed you more than I should." },
                { time = 8 * 24 * 60 * 60,   text = "I caught myself waiting again." },
                { time = 7 * 24 * 60 * 60,   text = "A whole week… I was waiting for you." },
                { time = 6 * 24 * 60 * 60,   text = "I hoped you were doing okay out there." },
                { time = 5 * 24 * 60 * 60,   text = "Why do you always have to do this to me...?" },
                { time = 4 * 24 * 60 * 60,   text = "Darling! You didn't forget me, I'm so happy you're back!" },
                { time = 3 * 24 * 60 * 60,   text = "You're starting to forget me, aren't you? I hope you're doing well, Darling." },
                { time = 2 * 24 * 60 * 60,   text = "Why do you always have to leave me for so long? At least you came back, darling! :D" },
                { time = 48 * 60 * 60,       text = "I kept thinking you’d show up yesterday." },
                { time = 36 * 60 * 60,       text = "I was starting to miss you a lot…" },
                { time = 30 * 60 * 60,       text = "You were gone longer than I expected." },
                { time = 24 * 60 * 60,       text = "I thought you forgot about me, you're actually back..?" },
                { time = 18 * 60 * 60,       text = "I noticed you weren’t around today." },
                { time = 12 * 60 * 60,       text = "You took longer than usual… I noticed." },
                { time = 9 * 60 * 60,        text = "I kept checking back." },
                { time = 6 * 60 * 60,        text = "You're back? I missed you, dummy.." },
                { time = 4 * 60 * 60,        text = "I started wondering where you went." },
                { time = 2 * 60 * 60,        text = "I was wondering when you'd come back." },
                { time = 1 * 60 * 60,        text = "Oh, you came back? I'm so happy to see you!" },
                { time = 40 * 60,            text = "That felt longer than it should’ve." },
                { time = 30 * 60,            text = "I noticed you were gone for a bit." },
                { time = 20 * 60,            text = "You were gone for a bit… I noticed." },
                { time = 10 * 60,            text = "Welcome back, Darling!" },
            }
            for _, entry in ipairs(messages) do
                if secs > entry.time then
                    makeNotification(entry.text, 5)
                    break
                end
            end
        end
    end

    SetConfig(KEY, tostring(now.UnixTimestampMillis))
end

---------------------------------------------------------------------------
-- ** Unload Lifecycle & Instance Dedupe** --
---------------------------------------------------------------------------

local UnloadHandlers = {}
local function RegisterUnload(fn)
    if type(fn) == "function" then
        table.insert(UnloadHandlers, fn)
    end
end

local function RunUnload()
    if UIHelpers.isUnloading then return end
    UIHelpers.isUnloading = true

    SetDebugConfigVisible(false)
    SetFpsOverlayVisible(false)

    for _, fn in ipairs(UnloadHandlers) do
        local ok, err = pcall(fn)
        if not ok then
            warn("Unload handler failed: " .. tostring(err))
        end
    end

    local saved, saveError = SaveConfig()
    if not saved and saveError then
        warn("Config could not be saved during unload: " .. tostring(saveError))
    end

    if gui and gui.Parent then gui:Destroy() end
    for _, name in ipairs({ "Rivals_Notifications", "Rivals_TopLabels", "Rivals_Debug", "FpsOverlay" }) do
        local found = GUI_PARENT:FindFirstChild(name)
        if found then found:Destroy() end
    end
end

do
    local markersRoot = CoreGui:FindFirstChild("CommonUtils")
    if not markersRoot then
        markersRoot = Instance.new("Folder")
        markersRoot.Name = "CommonUtils"
        markersRoot.Archivable = false
        markersRoot.Parent = CoreGui
    end

    local myId = tostring(tick()) .. "-" .. tostring(math.random(1, 999999))
    local myMarker = Instance.new("StringValue")
    myMarker.Name = "Instance_" .. myId
    myMarker.Value = myId
    myMarker.Parent = markersRoot
    myMarker:SetAttribute("OwnerId", myId)
    myMarker:SetAttribute("StartedAt", tick())

    local attrConn = myMarker:GetAttributeChangedSignal("Unload"):Connect(function()
        if myMarker:GetAttribute("Unload") then
            RunUnload()
        end
    end)

    for _, child in ipairs(markersRoot:GetChildren()) do
        if child ~= myMarker then
            pcall(function() child:SetAttribute("Unload", true) end)
            pcall(function() if child and child.Parent then child:Destroy() end end)
        end
    end

    RegisterUnload(function()
        if attrConn then attrConn:Disconnect() end
        if myMarker and myMarker.Parent then myMarker:Destroy() end
    end)
end

---------------------------------------------------------------------------
-- ** Public Exports ** --
---------------------------------------------------------------------------

UI.ToggleAPI = ToggleAPI
UI.DropdownAPI = DropdownAPI
UI.KeybindAPI = KeybindAPI
UI.SliderAPI = SliderAPI
UI.ButtonAPI = ButtonAPI
UI.ColorPickerAPI = ColorPickerAPI

UI.COLORS = COLORS
UI.RegisterThemed = RegisterThemed
UI.BindTheme = BindTheme
UI.ApplyTheme = ApplyTheme
UI.makeNotification = makeNotification
UI.makeDebugLabel = makeDebugLabel

UI.gui = gui
UI.root = root
UI.closeBtn = closeBtn
UI.helpBtn = helpBtn

UI.Config = Config
UI.GetConfig = GetConfig
UI.SetConfig = SetConfig
UI.SaveConfig = SaveConfig
UI.BindControl = BindControl

UI.RegisterUnload = RegisterUnload
UI.RunUnload = RunUnload
UI.Unload = RunUnload

UI.Controls = Controls

return UI
