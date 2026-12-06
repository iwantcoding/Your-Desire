-- ─────────────── ✦ Rivals - Your Desire ✦ ───────────────
--  Created by: Yuki
--  Maintained by: Yuki
--  DM on Discord for requests: kazekan_.
-- ────────────────────────────────────────────────────────────────

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

---------------------------------------------------------------------------

-- ** Interactables API ** --

local ToggleAPI = setmetatable({}, { __mode = "k" })
local DropdownAPI = setmetatable({}, { __mode = "k" })
local KeybindAPI = setmetatable({}, { __mode = "k" })
local SliderAPI = setmetatable({}, { __mode = "k" })
local ButtonAPI = setmetatable({}, { __mode = "k" })
local ColorPickerAPI = setmetatable({}, { __mode = "k" })
local NotificationAPI 
local UIHelpers = {}
local UI = {}

--------------------------------------------------------------------------

-- ** Notification tracking ** --

local RECENT_NOTIFS = setmetatable({}, { __mode = "k" })

---------------------------------------------------------------------------

-- ** Color palette (Screen_GUI) **
local COLORS = {
    bg = Color3.fromRGB(20,18,30),     
    panel = Color3.fromRGB(28,24,38),       
    panelAlt = Color3.fromRGB(38,30,50),    
    panelDark = Color3.fromRGB(18,16,25),   
    divider = Color3.fromRGB(70,50,80),    
    accent = Color3.fromRGB(200,80,180),    
    accentHover = Color3.fromRGB(220,100,200), 
    text = Color3.fromRGB(240,240,245),     
    textDim = Color3.fromRGB(180,170,190),  
    tabText = Color3.fromRGB(220,200,230),  
    highlight = Color3.fromRGB(90,70,100),  
    white = Color3.fromRGB(255,255,255),
    close = Color3.fromRGB(255,200,200),   
    closeHover = Color3.fromRGB(255,120,150), 
}


-------------------------------------------------------

local function shallowCopy(t)
    local o = {}
    for k,v in pairs(t) do o[k] = v end
    return o
end

local LAST_THEME = nil

local THEMES = {
    ["Your Desire"] = shallowCopy(COLORS),
    ["Gilded Crown"] = {
        bg = Color3.fromRGB(18,16,20), panel = Color3.fromRGB(34,28,24), panelAlt = Color3.fromRGB(46,40,36),
        panelDark = Color3.fromRGB(14,12,10), divider = Color3.fromRGB(120,90,50), accent = Color3.fromRGB(220,180,80),
        accentHover = Color3.fromRGB(240,200,120), text = Color3.fromRGB(250,245,235), textDim = Color3.fromRGB(190,170,150),
        tabText = Color3.fromRGB(230,210,190), highlight = Color3.fromRGB(100,90,70), white = Color3.fromRGB(255,255,255),
        close = Color3.fromRGB(255,220,200), closeHover = Color3.fromRGB(255,160,120),
    },
    ["Blue Hour"] = {
        bg = Color3.fromRGB(12,18,30), panel = Color3.fromRGB(20,28,42), panelAlt = Color3.fromRGB(28,36,52),
        panelDark = Color3.fromRGB(8,10,16), divider = Color3.fromRGB(60,80,110), accent = Color3.fromRGB(80,160,220),
        accentHover = Color3.fromRGB(110,190,240), text = Color3.fromRGB(235,245,255), textDim = Color3.fromRGB(170,190,210),
        tabText = Color3.fromRGB(200,220,240), highlight = Color3.fromRGB(40,60,80), white = Color3.fromRGB(255,255,255),
        close = Color3.fromRGB(255,200,200), closeHover = Color3.fromRGB(255,120,150),
    },
    ["Verdant Pulse"] = {
        bg = Color3.fromRGB(14,28,20), panel = Color3.fromRGB(24,44,34), panelAlt = Color3.fromRGB(32,56,42),
        panelDark = Color3.fromRGB(10,18,12), divider = Color3.fromRGB(50,100,70), accent = Color3.fromRGB(80,200,120),
        accentHover = Color3.fromRGB(110,230,150), text = Color3.fromRGB(235,250,240), textDim = Color3.fromRGB(170,200,180),
        tabText = Color3.fromRGB(200,230,210), highlight = Color3.fromRGB(40,70,50), white = Color3.fromRGB(255,255,255),
        close = Color3.fromRGB(255,200,200), closeHover = Color3.fromRGB(255,120,150),
    },
    ["Crimson Dusk"] = {
        bg = Color3.fromRGB(30,16,18), panel = Color3.fromRGB(45,24,28), panelAlt = Color3.fromRGB(56,32,38),
        panelDark = Color3.fromRGB(20,10,12), divider = Color3.fromRGB(100,60,70), accent = Color3.fromRGB(220,80,100),
        accentHover = Color3.fromRGB(240,120,140), text = Color3.fromRGB(250,235,240), textDim = Color3.fromRGB(200,170,180),
        tabText = Color3.fromRGB(230,200,210), highlight = Color3.fromRGB(80,40,50), white = Color3.fromRGB(255,255,255),
        close = Color3.fromRGB(255,200,200), closeHover = Color3.fromRGB(255,120,150),
    },
    ["Slate Steel"] = {
        bg = Color3.fromRGB(20,24,28), panel = Color3.fromRGB(32,38,46), panelAlt = Color3.fromRGB(42,50,60),
        panelDark = Color3.fromRGB(16,18,22), divider = Color3.fromRGB(70,85,100), accent = Color3.fromRGB(140,180,220),
        accentHover = Color3.fromRGB(170,210,255), text = Color3.fromRGB(235,240,245), textDim = Color3.fromRGB(170,185,200),
        tabText = Color3.fromRGB(200,215,230), highlight = Color3.fromRGB(50,70,90), white = Color3.fromRGB(255,255,255),
        close = Color3.fromRGB(255,200,200), closeHover = Color3.fromRGB(255,120,150),
    },
}


-- ** Apply Theme ** --

local function ApplyTheme(name)
    local prev = shallowCopy(COLORS)
    LAST_THEME = prev
    local theme = (type(name) == "string" and THEMES[name]) and THEMES[name] or THEMES["Your Desire"]
    COLORS = shallowCopy(theme)

    local map = {}
    for k,v in pairs(prev) do if COLORS[k] then map[v] = COLORS[k] end end

    local function safeLerp(a,b,t)
        if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then return nil end
        return a:Lerp(b, t)
    end
    pcall(function()
        local pv, nv = prev, COLORS
        local a1 = safeLerp(pv.panel or pv.bg, pv.text, 0.18)
        local b1 = safeLerp(nv.panel or nv.bg, nv.text, 0.18)
        if a1 and b1 then map[a1] = b1 end
        local a2 = safeLerp(pv.accent or pv.text, pv.white or Color3.new(1,1,1), 0.18)
        local b2 = safeLerp(nv.accent or nv.text, nv.white or Color3.new(1,1,1), 0.18)
        if a2 and b2 then map[a2] = b2 end
        local a3 = safeLerp(pv.panel or pv.bg, pv.text, 0.14)
        local b3 = safeLerp(nv.panel or nv.bg, nv.text, 0.14)
        if a3 and b3 then map[a3] = b3 end
        for i=1,3 do
            local oldSurf = (pv.bg or pv.panel or pv.panelAlt)
            local newSurf = (nv.bg or nv.panel or nv.panelAlt)
            if oldSurf and newSurf and a2 and b2 then
                local oldT = safeLerp(oldSurf, a2, 0.06)
                local newT = safeLerp(newSurf, b2, 0.06)
                if oldT and newT then map[oldT] = newT end
            end
        end
    end)

    local function colorDist(a,b)
        local dr = a.r - b.r
        local dg = a.g - b.g
        local db = a.b - b.b
        return dr*dr + dg*dg + db*db
    end

    local function findMapped(col)
        if not col or typeof(col) ~= "Color3" then return nil end
        for old,new in pairs(map) do if old == col then return new end end
        local best, bestd = nil, 1e9
        for old,new in pairs(map) do
            local d = colorDist(old, col)
            if d < bestd then bestd = d; best = new end
        end
        if best and bestd < 0.006 then 
            return best
        end
        return nil
    end

    if gui and gui.Parent then
        pcall(function()
            for _,obj in ipairs(gui:GetDescendants()) do
                if obj:IsA("GuiObject") then
                    pcall(function()
                        local ok, bg = pcall(function() return obj.BackgroundColor3 end)
                        if ok and typeof(bg) == "Color3" then
                            local m = findMapped(bg)
                            if m then obj.BackgroundColor3 = m end
                        end
                    end)
                    pcall(function()
                        local ok2, tx = pcall(function() return obj.TextColor3 end)
                        if ok2 and typeof(tx) == "Color3" then
                            local m2 = findMapped(tx)
                            if m2 then obj.TextColor3 = m2 end
                        end
                    end)
                end
                if obj:IsA("UIStroke") then
                    pcall(function()
                        local ok3, c = pcall(function() return obj.Color end)
                        if ok3 and typeof(c) == "Color3" then
                            local m3 = findMapped(c)
                            if m3 then obj.Color = m3 end
                        end
                    end)
                end
            end
            if root and root:IsA("GuiObject") then root.BackgroundColor3 = COLORS.bg end
            if tabsUnderlay and tabsUnderlay:IsA("GuiObject") then tabsUnderlay.BackgroundColor3 = COLORS.panel end
            if tabsBar and tabsBar:IsA("GuiObject") then
                for _,c in ipairs(tabsBar:GetChildren()) do
                    if c:IsA("TextButton") then c.BackgroundColor3 = COLORS.bg; c.TextColor3 = COLORS.tabText end
                end
            end
            if closeBtn and closeBtn:IsA("GuiObject") then closeBtn.TextColor3 = COLORS.close end
        end)
    end

end

-- ** Themed Registry ** --

local THEME_REGISTRY = {}
local TAB_WARNING_HANDLERS = {}

local function snapshotColors(obj)
    local t = {}
    pcall(function()
        if obj:IsA("GuiObject") then
            if obj.BackgroundColor3 ~= nil then t.bg = obj.BackgroundColor3 end
            if obj.TextColor3 ~= nil then t.text = obj.TextColor3 end
        end
        for _,c in ipairs(obj:GetChildren()) do
            if c:IsA("UIStroke") then
                t.stroke = t.stroke or {}
                table.insert(t.stroke, c.Color)
            end
        end
    end)
    return t
end

local function RegisterThemed(obj, refreshFn)
    if not obj or typeof(obj) ~= "Instance" then return end
    local entry = { obj = obj, snapshot = snapshotColors(obj), refresh = (type(refreshFn) == "function") and refreshFn or nil }
    table.insert(THEME_REGISTRY, entry)
    return entry
end

local function RefreshRegisteredThemed()
    if #THEME_REGISTRY == 0 then return end
    pcall(function()
        local prev = LAST_THEME or {}
        local cur = COLORS or {}
        local map = {}
        for k,v in pairs(prev) do if cur[k] then map[v] = cur[k] end end

        local function safeLerp(a,b,t)
            if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then return nil end
            return a:Lerp(b, t)
        end
        pcall(function()
            local a1 = safeLerp(prev.panel or prev.bg, prev.text, 0.18)
            local b1 = safeLerp(cur.panel or cur.bg, cur.text, 0.18)
            if a1 and b1 then map[a1] = b1 end
            local a2 = safeLerp(prev.accent or prev.text, prev.white or Color3.new(1,1,1), 0.18)
            local b2 = safeLerp(cur.accent or cur.text, cur.white or Color3.new(1,1,1), 0.18)
            if a2 and b2 then map[a2] = b2 end
            local a3 = safeLerp(prev.panel or prev.bg, prev.text, 0.14)
            local b3 = safeLerp(cur.panel or cur.bg, cur.text, 0.14)
            if a3 and b3 then map[a3] = b3 end
            for i=1,3 do
                local oldSurf = (prev.bg or prev.panel or prev.panelAlt)
                local newSurf = (cur.bg or cur.panel or cur.panelAlt)
                if oldSurf and newSurf and a2 and b2 then
                    local oldT = safeLerp(oldSurf, a2, 0.06)
                    local newT = safeLerp(newSurf, b2, 0.06)
                    if oldT and newT then map[oldT] = newT end
                end
            end
        end)

        local function colorDist(a,b)
            local dr = a.r - b.r
            local dg = a.g - b.g
            local db = a.b - b.b
            return dr*dr + dg*dg + db*db
        end

        local function findMapped(col)
            if not col or typeof(col) ~= "Color3" then return nil end
            for old,new in pairs(map) do if old == col then return new end end
            local best, bestd = nil, 1e9
            for old,new in pairs(map) do
                local d = colorDist(old, col)
                if d < bestd then bestd = d; best = new end
            end
            if best and bestd < 0.006 then return best end
            local nearest, nd = nil, 1e9
            for k,v in pairs(cur) do
                local d = colorDist(v, col)
                if d < nd then nd = d; nearest = v end
            end
            if nearest then return nearest end
            return nil
        end

        for _,e in ipairs(THEME_REGISTRY) do
            local o = e.obj
            local s = e.snapshot
            if o and o.Parent then
                pcall(function()
                    if s.bg and pcall(function() return o.BackgroundColor3 end) then
                        local m = findMapped(s.bg)
                        if m then o.BackgroundColor3 = m end
                    end
                    if s.text and pcall(function() return o.TextColor3 end) then
                        local m = findMapped(s.text)
                        if m then o.TextColor3 = m end
                    end
                    if pcall(function() return o.ImageColor3 end) then
                        local ok, curVal = pcall(function() return o.ImageColor3 end)
                        if ok and typeof(curVal) == "Color3" then
                            local m = findMapped(curVal)
                            if m then o.ImageColor3 = m end
                        end
                    end
                    if pcall(function() return o.BorderColor3 end) then
                        local ok2, curVal2 = pcall(function() return o.BorderColor3 end)
                        if ok2 and typeof(curVal2) == "Color3" then
                            local m2 = findMapped(curVal2)
                            if m2 then o.BorderColor3 = m2 end
                        end
                    end
                end)

                if s.stroke and #s.stroke > 0 then
                    local strokes = {}
                    for _,c in ipairs(o:GetChildren()) do if c:IsA("UIStroke") then table.insert(strokes, c) end end
                    for i,old in ipairs(s.stroke) do
                        local target = strokes[i]
                        if target and typeof(old) == "Color3" then
                            local m = findMapped(old)
                            if m then pcall(function() target.Color = m end) end
                        end
                    end
                end
                if type(e.refresh) == "function" then
                    pcall(e.refresh)
                end
            end
        end
    end)
end

function UIHelpers.refreshControlTheme(apiRegistry, callbackName)
    for _, api in pairs(apiRegistry) do
        if type(api) == "table" and type(api.Set) == "function" and type(api.Get) == "function" then
            local value = api.Get()
            local previousCallback = api[callbackName]
            api[callbackName] = nil
            local ok, err = pcall(api.Set, value)
            api[callbackName] = previousCallback
            if not ok then
                warn("Could not refresh themed control: " .. tostring(err))
            end
        end
    end
end

function UIHelpers.refreshDropdownTheme()
    for _, api in pairs(DropdownAPI) do
        if type(api) == "table" and type(api.Set) == "function" and type(api.Get) == "function" then
            local selected = api.Get()
            if type(selected) == "table" and selected.index then
                api.Set(selected.index)
            end
        end
    end
end

do
    local applyThemeColors = ApplyTheme
    ApplyTheme = function(name)
        applyThemeColors(name)
        RefreshRegisteredThemed()
        UIHelpers.refreshControlTheme(ToggleAPI, "OnToggle")
        UIHelpers.refreshControlTheme(SliderAPI, "OnChange")
        UIHelpers.refreshControlTheme(ColorPickerAPI, "OnChange")
        UIHelpers.refreshDropdownTheme()
    end
end


-----------------------------------------------------------------------------
local player = Players.LocalPlayer
local FIRST_TAB = nil -- ** select first tab
local gui = Instance.new("ScreenGui")
gui.Name = "SCREEN_GUI"
gui.ResetOnSpawn = false


local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not ok then
    if player then
        gui.Parent = player:WaitForChild("PlayerGui")
    else
        gui.Parent = game:GetService("CoreGui")
    end
end

-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-- ** Helper functions start here


function UIHelpers.makeTabWarningHandler(page, warningText)
    local warningOverlay = nil
    local function showWarning()
        if not warningText or type(warningText) ~= "string" then return end
        if warningOverlay and warningOverlay.Parent then
            warningOverlay.Visible = true
            return
        end
        warningOverlay = Instance.new("Frame")
        warningOverlay.Name = "TabWarningBackdrop"
        warningOverlay.BackgroundColor3 = COLORS.panelAlt or Color3.fromRGB(10,10,10)
        warningOverlay.BackgroundTransparency = 0.6
        warningOverlay.BorderSizePixel = 0
        warningOverlay.ZIndex = 10000
        local pageAbsX = page.AbsolutePosition.X
        local pageAbsY = page.AbsolutePosition.Y
        local pageAbsW = page.AbsoluteSize.X
        local pageAbsH = page.AbsoluteSize.Y
        warningOverlay.Position = UDim2.new(0, pageAbsX, 0, pageAbsY)
        warningOverlay.Size = UDim2.new(0, pageAbsW, 0, pageAbsH)
        warningOverlay.Parent = gui

        local modal = Instance.new("Frame")
        modal.Name = "TabWarningModal"
        modal.Size = UDim2.new(0.9, 0, 0.86, 0)
        modal.Position = UDim2.new(0.5, 0, 0, 8)
        modal.AnchorPoint = Vector2.new(0.5, 0)
        modal.BackgroundColor3 = COLORS.panel
        modal.BorderSizePixel = 0
        modal.ZIndex = warningOverlay.ZIndex + 1
        modal.Parent = warningOverlay
        local modalCorner = Instance.new("UICorner") modalCorner.CornerRadius = UDim.new(0, 12) modalCorner.Parent = modal
        local modalStroke = Instance.new("UIStroke") modalStroke.Color = COLORS.divider modalStroke.Thickness = 1 modalStroke.Parent = modal
        RegisterThemed(modal)

        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.Size = UDim2.new(1, -36, 0, 40)
        title.Position = UDim2.new(0, 18, 0, 12)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 20
        title.Text = "Warning"
        title.TextColor3 = COLORS.accent
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.ZIndex = modal.ZIndex + 1
        title.Parent = modal
        RegisterThemed(title)

        local msg = Instance.new("TextLabel")
        msg.Name = "Message"
        msg.Size = UDim2.new(1, -36, 1, -120)
        msg.Position = UDim2.new(0, 18, 0, 64)
        msg.BackgroundTransparency = 1
        msg.Font = Enum.Font.Gotham
        msg.TextSize = 16
        msg.TextColor3 = COLORS.text
        msg.TextWrapped = true
        msg.Text = warningText
        msg.TextXAlignment = Enum.TextXAlignment.Center
        msg.TextYAlignment = Enum.TextYAlignment.Center
        msg.ZIndex = modal.ZIndex + 1
        msg.Parent = modal
        RegisterThemed(msg)

        local actionBtn = Instance.new("TextButton")
        actionBtn.Name = "CloseBtn"
        actionBtn.Size = UDim2.new(0, 160, 0, 40)
        actionBtn.Position = UDim2.new(0.5, 0, 1, -56)
        actionBtn.AnchorPoint = Vector2.new(0.5, 0.5)
        actionBtn.BackgroundColor3 = COLORS.accent
        actionBtn.Font = Enum.Font.GothamBold
        actionBtn.TextSize = 16
        actionBtn.TextColor3 = COLORS.white
        actionBtn.Text = "Okey"
        actionBtn.ZIndex = modal.ZIndex + 2
        actionBtn.Parent = modal
        local actionCorner = Instance.new("UICorner") actionCorner.CornerRadius = UDim.new(0, 8) actionCorner.Parent = actionBtn
        RegisterThemed(actionBtn)

        actionBtn.MouseButton1Click:Connect(function()
            if warningOverlay and warningOverlay.Parent then warningOverlay:Destroy() end
        end)
    end

    TAB_WARNING_HANDLERS[page] = showWarning
    return showWarning
end

function UIHelpers.makeTabColumn(page, name, layoutOrder, headerText, headerOrder)
    local column = Instance.new("Frame")
    column.Name = name
    column.Size = UDim2.new(1, 0, 0, 0)
    column.BackgroundTransparency = 1
    column.Parent = page
    column.AutomaticSize = Enum.AutomaticSize.Y
    column.LayoutOrder = layoutOrder
    RegisterThemed(column)
    column.ClipsDescendants = false

    local list = Instance.new("UIListLayout")
    list.Parent = column
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 8)

    local padding = Instance.new("UIPadding")
    padding.Parent = column
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 8)

    if headerText then
        local header = Instance.new("TextLabel")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 20)
        header.BackgroundTransparency = 1
        header.Font = Enum.Font.GothamBold
        header.TextSize = 14
        header.Text = tostring(headerText)
        header.TextColor3 = COLORS.accent
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.LayoutOrder = headerOrder
        header.Parent = column
        RegisterThemed(header)
    end

    return column
end

function UIHelpers.makeCustomTabColumn(page, colName, size, pos, headerText)
    local column = Instance.new("Frame")
    column.Name = colName or "Col"
    column.Size = size or UDim2.new(0.5, -12, 1, -12)
    column.Position = pos or UDim2.new(0.5, 8, 0, 8)
    column.BackgroundColor3 = COLORS.panel
    column.Parent = page
    column.ClipsDescendants = true
    local layout = Instance.new("UIListLayout")
    layout.Parent = column
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    if headerText then
        local header = Instance.new("TextLabel")
        header.Name = "Header"
        header.Size = UDim2.new(1, -12, 0, 24)
        header.Position = UDim2.new(0, 6, 0, 6)
        header.BackgroundTransparency = 1
        header.Font = Enum.Font.GothamBold
        header.TextSize = 16
        header.Text = tostring(headerText)
        header.TextColor3 = COLORS.textDim
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.LayoutOrder = 0
        header.Parent = column
    end

    return column
end

function UIHelpers.makeTabButton(name, parent)
    local button = Instance.new("TextButton")
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button
    button.Name = name .. "Tab"
    button.Size = UDim2.new(1, -12, 0, 32)
    button.AutoButtonColor = false
    button.Font = Enum.Font.GothamBold
    button.TextSize = 16
    button.Text = name
    button.BackgroundColor3 = COLORS.panel
    button.TextColor3 = COLORS.tabText
    button.BorderSizePixel = 0
    button.TextXAlignment = Enum.TextXAlignment.Left
    local padding = Instance.new("UIPadding")
    padding.Parent = button
    padding.PaddingLeft = UDim.new(0, 12)
    button.ZIndex = 10
    button:SetAttribute("TabActive", false)
    button.ClipsDescendants = true

    local indicator = Instance.new("Frame")
    indicator.Name = "ActiveIndicator"
    indicator.Size = UDim2.new(0, 4, 1, -8)
    indicator.Position = UDim2.new(1, -6, 0, 4)
    indicator.BackgroundColor3 = COLORS.accent
    indicator.BackgroundTransparency = 1
    indicator.ZIndex = button.ZIndex - 1
    local indicatorCorner = Instance.new("UICorner")
    indicatorCorner.CornerRadius = UDim.new(0, 2)
    indicatorCorner.Parent = indicator
    indicator.Parent = button

    if parent then button.Parent = parent end
    RegisterThemed(button, function()
        pcall(function()
            local activeIndicator = button:FindFirstChild("ActiveIndicator")
            local isActive = button:GetAttribute("TabActive") == true
            if isActive then
                button.TextColor3 = COLORS.white
                button.BackgroundColor3 = COLORS.accent
                if activeIndicator then activeIndicator.BackgroundColor3 = COLORS.accent end
                if activeIndicator then activeIndicator.BackgroundTransparency = 0 end
            else
                button.TextColor3 = COLORS.tabText
                button.BackgroundColor3 = COLORS.panel
                if activeIndicator then activeIndicator.BackgroundColor3 = COLORS.accent end
                if activeIndicator then activeIndicator.BackgroundTransparency = 1 end
            end
        end)
    end)

    return button
end

function UIHelpers.makeTabPage(name, parent)
    local page = Instance.new("Frame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout")
    layout.Parent = page
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 0)
    local padding = Instance.new("UIPadding")
    padding.Parent = page
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 8)

    if parent then page.Parent = parent end
    RegisterThemed(page, function()
        pcall(function()
            if page and page:IsA("GuiObject") then
                page.BackgroundTransparency = 1
            end
        end)
    end)

    return page
end

function UIHelpers.connectTabButton(button, page, onSelect, showWarning)
    button.MouseButton1Click:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        local x = math.clamp(mousePos.X - button.AbsolutePosition.X, 0, button.AbsoluteSize.X)
        local y = math.clamp(mousePos.Y - button.AbsolutePosition.Y, 0, button.AbsoluteSize.Y)
        local ripple = Instance.new("Frame")
        ripple.Size = UDim2.new(0, 0, 0, 0)
        ripple.Position = UDim2.new(0, x, 0, y)
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.BackgroundColor3 = (COLORS.accent or COLORS.text):Lerp(COLORS.white or Color3.new(1,1,1), 0.22)
        ripple.BackgroundTransparency = 0.6
        ripple.BorderSizePixel = 0
        ripple.ZIndex = button.ZIndex + 5
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = ripple
        ripple.Parent = button
        local maxDim = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y)
        local finalSize = UDim2.new(0, maxDim * 2, 0, maxDim * 2)
        local tween = TweenService:Create(ripple, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = finalSize,
            BackgroundTransparency = 1,
        })
        tween:Play()
        tween.Completed:Connect(function()
            if ripple and ripple.Parent then ripple:Destroy() end
        end)
        if type(onSelect) == "function" then pcall(onSelect, button, page) end
        showWarning()
    end)

    page:GetPropertyChangedSignal("Visible"):Connect(function()
        if page.Visible then showWarning() end
    end)

    button.MouseEnter:Connect(function()
        local isActive = button:GetAttribute("TabActive") == true
        local targetBg = isActive and COLORS.accentHover or COLORS.panelAlt
        local targetText = isActive and COLORS.white or COLORS.tabText
        pcall(function()
            TweenService:Create(button, TweenInfo.new(0.12), {
                BackgroundColor3 = targetBg,
                TextColor3 = targetText,
            }):Play()
        end)
    end)
    button.MouseLeave:Connect(function()
        local isActive = button:GetAttribute("TabActive") == true
        local targetBg = isActive and COLORS.accent or COLORS.panel
        local targetText = isActive and COLORS.white or COLORS.tabText
        pcall(function()
            TweenService:Create(button, TweenInfo.new(0.12), {
                BackgroundColor3 = targetBg,
                TextColor3 = targetText,
            }):Play()
        end)
    end)
end

-- ** makeTab

local function makeTab(name, tabsParent, pagesParent, onSelect, colHeaders, warningText)
    local btn = UIHelpers.makeTabButton(name, tabsParent)
    local page = UIHelpers.makeTabPage(name, pagesParent)
    local showWarning = UIHelpers.makeTabWarningHandler(page, warningText)
    UIHelpers.connectTabButton(btn, page, onSelect, showWarning)

-- ** Col Stuff

    local leftCol = UIHelpers.makeTabColumn(page, "LeftCol", 0, colHeaders and colHeaders.Left, 0)
    local rightCol = UIHelpers.makeTabColumn(page, "RightCol", 2, colHeaders and colHeaders.Right, 1)

    -- ** Horizontal divider between cols
    local divider = Instance.new("Frame")
    divider.Name = "Divider"
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.BackgroundColor3 = COLORS.divider
    divider.Parent = page
    divider.BorderSizePixel = 0
    divider.LayoutOrder = 1
    RegisterThemed(divider)
    divider.AnchorPoint = Vector2.new(0, 0.5)
    RegisterThemed(divider)

    local tab = {
        button = btn,
        page = page,
        LeftCol = leftCol,
        RightCol = rightCol,
        MakeCol = function(colName, size, pos, headerText)
            return UIHelpers.makeCustomTabColumn(page, colName, size, pos, headerText)
        end,
    }

    pcall(function()
        if FIRST_TAB == nil then
            FIRST_TAB = { button = btn, page = page }
        end
    end)

    return tab
end
---------------------------------------------------------------------------

-- ** makeToggle

local function makeToggle(parent, labelText, tooltipText)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 36)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.72, -6, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText or "Toggle"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 17
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    RegisterThemed(label)

    local tooltip = nil
    local tooltipShowTimer = nil
    if tooltipText and type(tooltipText) == "string" then
        tooltip = Instance.new("TextLabel")
        tooltip.Name = "Tooltip"
        tooltip.Text = tooltipText
        tooltip.Font = Enum.Font.Gotham
        tooltip.TextSize = 14
        tooltip.TextColor3 = COLORS.text
        tooltip.TextWrapped = true
        tooltip.BackgroundColor3 = COLORS.panel
        tooltip.BorderSizePixel = 0
        tooltip.AnchorPoint = Vector2.new(0.5, 0)
        tooltip.BackgroundTransparency = 1
        tooltip.TextTransparency = 1
        tooltip.Visible = false
        tooltip.ZIndex = 10000
        tooltip.Parent = frame
        local tooltipCorner = Instance.new("UICorner")
        tooltipCorner.CornerRadius = UDim.new(0, 6)
        tooltipCorner.Parent = tooltip
        local tooltipPad = Instance.new("UIPadding")
        tooltipPad.PaddingLeft = UDim.new(0, 8)
        tooltipPad.PaddingRight = UDim.new(0, 8)
        tooltipPad.PaddingTop = UDim.new(0, 6)
        tooltipPad.PaddingBottom = UDim.new(0, 6)
        tooltipPad.Parent = tooltip
        local tooltipStroke = Instance.new("UIStroke")
        tooltipStroke.Color = COLORS.divider
        tooltipStroke.Thickness = 1
        tooltipStroke.Parent = tooltip
        RegisterThemed(tooltip)
    end

    local surfaceColor = COLORS.panel or COLORS.bg or COLORS.panelAlt
    local bgColor = COLORS.bg or COLORS.panel or surfaceColor
    local lightStroke = (COLORS.panel or COLORS.bg):Lerp(COLORS.text, 0.18)

    local toggle = Instance.new("Frame")
    toggle.Size = UDim2.new(0, 56, 0, 28)
    toggle.AnchorPoint = Vector2.new(1, 0.5)
    toggle.Position = UDim2.new(1, -8, 0.5, 0)
    toggle.BackgroundColor3 = surfaceColor
    toggle.ClipsDescendants = true
    toggle.Parent = frame
    RegisterThemed(toggle)

    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(0, 14)
    toggleCorner.Parent = toggle

    local toggleStroke = Instance.new("UIStroke")
    toggleStroke.Thickness = 1
    toggleStroke.Color = lightStroke
    toggleStroke.Transparency = 0.85
    toggleStroke.Parent = toggle

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.Position = UDim2.new(0, 0, 0, 0)
    local accentVisible = (COLORS.accent or COLORS.text):Lerp(COLORS.white or Color3.new(1,1,1), 0.18)
    fill.BackgroundColor3 = accentVisible
    fill.BackgroundTransparency = 1
    fill.Parent = toggle
    RegisterThemed(fill)
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 14)
    fillCorner.Parent = fill

    local knobShadow = Instance.new("Frame")
    knobShadow.Size = UDim2.new(0, 26, 0, 26)
    knobShadow.AnchorPoint = Vector2.new(0, 0.5)
    knobShadow.Position = UDim2.new(0, 4, 0.5, 0)
    knobShadow.BackgroundColor3 = (bgColor or surfaceColor):Lerp(COLORS.white or Color3.new(1,1,1), 0.9)
    knobShadow.BackgroundTransparency = 0.9
    knobShadow.ZIndex = 1
    knobShadow.Parent = toggle
    RegisterThemed(knobShadow)
    local ksCorner = Instance.new("UICorner")
    ksCorner.CornerRadius = UDim.new(0, 13)
    ksCorner.Parent = knobShadow

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 22, 0, 22)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 6, 0.5, 0)
    knob.BackgroundColor3 = COLORS.white or Color3.new(1,1,1)
    knob.ZIndex = 2
    knob.Parent = toggle
    RegisterThemed(knob)
    local kCorner = Instance.new("UICorner")
    kCorner.CornerRadius = UDim.new(0, 11)
    kCorner.Parent = knob

    local kStroke = Instance.new("UIStroke")
    kStroke.Thickness = 1
    kStroke.Color = (COLORS.panel or COLORS.bg):Lerp(COLORS.text, 0.14)
    kStroke.Transparency = 0.9
    kStroke.Parent = knob

    local inner = Instance.new("Frame")
    inner.Size = UDim2.new(0, 8, 0, 8)
    inner.AnchorPoint = Vector2.new(0.5, 0.5)
    inner.Position = UDim2.new(0.5, 0.5, 0.5, 0)
    inner.BackgroundColor3 = accentVisible
    inner.BackgroundTransparency = 1
    inner.ZIndex = 3
    inner.Parent = knob
    RegisterThemed(inner)
    local innerCorner = Instance.new("UICorner")
    innerCorner.CornerRadius = UDim.new(1, 0)
    innerCorner.Parent = inner

    RegisterThemed(frame, function()
        pcall(function()
            local api = ToggleAPI[frame]
            local curState = api and api.Get and api.Get() or state
            local surfaceColor = COLORS.panel or COLORS.bg or COLORS.panelAlt
            local bgColor = COLORS.bg or COLORS.panel or surfaceColor
            local lightStroke = (COLORS.panel or COLORS.bg):Lerp(COLORS.text, 0.18)
            local accentVisible = (COLORS.accent or COLORS.text):Lerp(COLORS.white or Color3.new(1,1,1), 0.18)
            if label then label.TextColor3 = COLORS.text end
            if fill then fill.BackgroundColor3 = accentVisible end
            if kStroke then kStroke.Color = (COLORS.panel or COLORS.bg):Lerp(COLORS.text, 0.14) end
            if knob then knob.BackgroundColor3 = COLORS.white or Color3.new(1,1,1) end
            if knobShadow then knobShadow.BackgroundColor3 = (bgColor or surfaceColor):Lerp(COLORS.white or Color3.new(1,1,1), 0.9) end
            if toggleStroke then toggleStroke.Color = curState and accentVisible or lightStroke end
            if curState then
                if fill then fill.Size = UDim2.new(1,0,1,0); fill.BackgroundTransparency = 0.45 end
                if knob then knob.Position = UDim2.new(1, -30, 0.5, 0) end
                if knobShadow then knobShadow.Position = UDim2.new(1, -34, 0.5, 0) end
                if inner then inner.Size = UDim2.new(0,10,0,10); inner.BackgroundTransparency = 0 end
            else
                if fill then fill.Size = UDim2.new(0,0,1,0); fill.BackgroundTransparency = 1 end
                if knob then knob.Position = UDim2.new(0,6,0.5,0) end
                if knobShadow then knobShadow.Position = UDim2.new(0,4,0.5,0) end
                if inner then inner.Size = UDim2.new(0,8,0,8); inner.BackgroundTransparency = 1 end
            end
        end)
    end)

    local state = false
    local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function setVisual(on)
        state = not not on

        if state then
            TweenService:Create(fill, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.45}):Play()
            local targetBg = surfaceColor:Lerp(accentVisible, 0.06)
            TweenService:Create(toggle, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = targetBg}):Play()
            TweenService:Create(knob, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(1, -30, 0.5, 0)}):Play()
            TweenService:Create(knobShadow, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(1, -34, 0.5, 0), BackgroundTransparency = 0.92}):Play()
            TweenService:Create(inner, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 10, 0, 10), BackgroundTransparency = 0}):Play()
            toggleStroke.Color = accentVisible
            TweenService:Create(kStroke, TweenInfo.new(0.18), {Transparency = 1}):Play()
        else
            TweenService:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1}):Play()
            TweenService:Create(toggle, tweenInfo, {BackgroundColor3 = surfaceColor}):Play()
            TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0, 6, 0.5, 0)}):Play()
            TweenService:Create(knobShadow, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0, 4, 0.5, 0), BackgroundTransparency = 0.9}):Play()
            TweenService:Create(inner, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1}):Play()
            toggleStroke.Color = lightStroke
            TweenService:Create(kStroke, TweenInfo.new(0.18), {Transparency = 0.9}):Play()
        end

        local api = ToggleAPI[frame]
        if api and type(api.OnToggle) == "function" then
            pcall(api.OnToggle, state)
        end
    end

    ToggleAPI[frame] = {
        Set = function(v) setVisual(v) end,
        Get = function() return state end,
        OnToggle = nil,
    }

    toggle.MouseEnter:Connect(function()
        TweenService:Create(knob, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 24, 0, 24)}):Play()
        
        if tooltip then
            tooltipShowTimer = tick()
            delay(0.5, function()
                if tooltipShowTimer and (tick() - tooltipShowTimer) >= 0.5 and tooltip and tooltip.Parent then
                    tooltip.Visible = true
                    tooltip.Size = UDim2.new(0, 200, 0, 50)
                    tooltip.AnchorPoint = Vector2.new(0.5, 0)
                    tooltip.Position = UDim2.new(0.5, 0, 0.8, 0)
                    tooltip.BackgroundTransparency = 1
                    tooltip.TextTransparency = 1
                    TweenService:Create(tooltip, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
                    TweenService:Create(tooltip, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
                end
            end)
        end
    end)
    toggle.MouseLeave:Connect(function()
        TweenService:Create(knob, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 22, 0, 22)}):Play()
        
        if tooltip then
            tooltipShowTimer = nil
            TweenService:Create(tooltip, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
            TweenService:Create(tooltip, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
            delay(0.14, function()
                if tooltip and tooltip.Parent then tooltip.Visible = false end
            end)
        end
    end)

    toggle.Active = true
    toggle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setVisual(not state)
            local s = (state and 1.03) or 0.97
            TweenService:Create(knob, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 22 * s, 0, 22 * s)}):Play()
            delay(0.07, function()
                pcall(function()
                    TweenService:Create(knob, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 22, 0, 22)}):Play()
                end)
            end)
        end
    end)

    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c ~= frame and (c:IsA("Frame") or c:IsA("TextLabel")) then
            maxOrder = math.max(maxOrder, c.LayoutOrder or 0)
        end
    end
    frame.LayoutOrder = maxOrder + 1

    setVisual(false)
    return frame
end

--------------------------------------------------------------------------

-- ** makeNotification
local function makeNotification(text, duration, parent, invoker)
    local dur = (type(duration) == "number" and duration > 0) and duration or 3
    local okCheck, allowed = pcall(function()
        if type(NotificationAPI) == "table" and type(NotificationAPI.CanCreate) == "function" then
            return NotificationAPI.CanCreate(invoker)
        end
        return true
    end)
    if not okCheck or not allowed then return nil end
    local parentGui
    do
        local Players = game:GetService("Players")
        local CoreGui = game:GetService("CoreGui")
        local lp = Players and Players.LocalPlayer
        if parent and parent ~= gui then
            parentGui = parent
        else
            parentGui = CoreGui:FindFirstChild("Rivals_Notifications")
            if not parentGui then
                local created = Instance.new("ScreenGui")
                created.Name = "Rivals_Notifications"
                created.ResetOnSpawn = false
                created.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                local ok = pcall(function() created.Parent = CoreGui end)
                if not ok then
                    if lp and lp:FindFirstChild("PlayerGui") then
                        created.Parent = lp:WaitForChild("PlayerGui")
                    else
                        pcall(function() created.Parent = CoreGui end)
                    end
                end
                pcall(function() created.DisplayOrder = 1000 end)
                parentGui = created
            end
        end
    end

    if NOTIFICATIONS_ENABLED == false then return nil end
    if type(NotificationAPI) == "table" and type(NotificationAPI.CanCreate) == "function" then
        if not NotificationAPI.CanCreate(invoker) then return nil end
    end

    local holder = parentGui:FindFirstChild("RivalsNotificationsHolder")
    if not holder then
        holder = Instance.new("Frame")
        holder.Name = "RivalsNotificationsHolder"
        holder.Size = UDim2.new(0, 420, 0, 200)
        holder.AnchorPoint = Vector2.new(1, 1)
        holder.Position = UDim2.new(1, -12, 1, -12)
        holder.BackgroundTransparency = 1
        holder.ZIndex = 10000
        holder.Parent = parentGui
        local layout = Instance.new("UIListLayout")
        layout.Name = "RivalsNotificationsLayout"
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 8)
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.Parent = holder
        local pad = Instance.new("UIPadding") pad.Parent = holder
        pad.PaddingRight = UDim.new(0, 0)
        pad.PaddingBottom = UDim.new(0, 0)
    end

    local TextService = game:GetService("TextService")
    local msgStr = tostring(text or "Notification")
    local fontSize = 16
    local font = Enum.Font.GothamBold
    local screenW = 760
    pcall(function() if gui and gui.Parent and gui.AbsoluteSize and gui.AbsoluteSize.X then screenW = gui.AbsoluteSize.X end end)
    local maxAllowed = math.max(240, screenW - 24)
    local maxContentW = math.min(600, maxAllowed - 80)
    local measured = TextService:GetTextSize(msgStr, fontSize, font, Vector2.new(maxContentW, 10000))
    local _tmpW = math.ceil(measured.X + 80)
    local targetW = math.min(math.max(_tmpW, 240), maxAllowed)
    local targetH = math.max(56, math.ceil(measured.Y + 24))

    local container = Instance.new("Frame")
    container.Name = "RivalsNotification"
    container.Size = UDim2.new(0, targetW, 0, targetH)
    container.BackgroundColor3 = COLORS.panelDark
    container.BorderSizePixel = 0
    container.ZIndex = holder.ZIndex
    container.LayoutOrder = math.floor(tick() * 1000)
    container.Parent = holder
    pcall(function()
        local hX = holder.Size.X.Offset or 420
        if targetW > hX then
            holder.Size = UDim2.new(0, targetW, holder.Size.Y.Scale, holder.Size.Y.Offset)
        end
    end)
    RegisterThemed(container)
    local cCorner = Instance.new("UICorner") cCorner.CornerRadius = UDim.new(0,10) cCorner.Parent = container
    local cStroke = Instance.new("UIStroke") cStroke.Color = COLORS.divider; cStroke.Thickness = 1; cStroke.Parent = container

    -- ** accent bar
    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 6, 1, 0)
    accent.Position = UDim2.new(0, 0, 0, 0)
    accent.BackgroundColor3 = COLORS.accent
    accent.BorderSizePixel = 0
    accent.ZIndex = container.ZIndex + 2
    accent.Parent = container
    local aCorner = Instance.new("UICorner") aCorner.CornerRadius = UDim.new(0,4) aCorner.Parent = accent
    RegisterThemed(accent)

    local inner = Instance.new("Frame")
    inner.Size = UDim2.new(1, -20, 1, -12)
    inner.Position = UDim2.new(0, 12, 0, 6)
    inner.BackgroundTransparency = 1
    inner.ZIndex = container.ZIndex + 1
    inner.Parent = container

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 28, 0, 28)
    icon.Position = UDim2.new(0, 0, 0.5, -14)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 18
    icon.TextColor3 = COLORS.accent
    icon.Text = "🔔"
    icon.ZIndex = inner.ZIndex + 1
    icon.Parent = inner

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -36, 1, 0)
    label.Position = UDim2.new(0, 36, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = fontSize
    label.Text = msgStr
    label.TextColor3 = COLORS.text
    label.TextStrokeTransparency = 0.7
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextWrapped = true
    label.ZIndex = inner.ZIndex + 1
    label.Parent = inner

    -- ** progress bar
    local barHolder = Instance.new("Frame")
    barHolder.Size = UDim2.new(1, -20, 0, 6)
    barHolder.Position = UDim2.new(0, 10, 1, -10)
    barHolder.BackgroundTransparency = 1
    barHolder.ZIndex = container.ZIndex + 1
    barHolder.Parent = container

    local prog = Instance.new("Frame")
    prog.AnchorPoint = Vector2.new(1, 0)
    prog.Position = UDim2.new(1, 0, 0, 0)
    prog.Size = UDim2.new(1, 0, 1, 0)
    prog.BackgroundColor3 = COLORS.accent
    prog.BorderSizePixel = 0
    prog.ZIndex = container.ZIndex + 2
    prog.Parent = barHolder
    local progCorner = Instance.new("UICorner") progCorner.CornerRadius = UDim.new(0,3) progCorner.Parent = prog

    -- ** entrance animation (pop)
    pcall(function()
        container.Size = UDim2.new(0, targetW, 0, 0)
        container.Position = container.Position
        TweenService:Create(container, TweenInfo.new(0.34, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Size = UDim2.new(0, targetW, 0, targetH)}):Play()
        -- ** fade/slide inner
        label.TextTransparency = 1
        icon.TextTransparency = 1
        TweenService:Create(label, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
        TweenService:Create(icon, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
    end)

    -- ** prog bar tween
    local progTween = TweenService:Create(prog, TweenInfo.new(dur, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)})
    progTween:Play()

    -- ** auto destroy after duration with exit animation
    task.delay(dur, function()
        pcall(function()
            TweenService:Create(label, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {TextTransparency = 1}):Play()
            TweenService:Create(icon, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {TextTransparency = 1}):Play()
            TweenService:Create(container, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {Size = UDim2.new(0, 420, 0, 0)}):Play()
        end)
        task.delay(0.32, function()
            pcall(function() container:Destroy() end)
        end)
    end)

    return container
end


spawn(function()
    for i=1,60 do
        local api = ToggleAPI[enableNotificationsToggle]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then pcall(prev, state) end
                if not state then
                    pcall(function()
                        local CoreGui = game:GetService("CoreGui")
                        local Players = game:GetService("Players")
                        local root = CoreGui:FindFirstChild("Rivals_Notifications")
                        if not root and Players and Players.LocalPlayer then
                            local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
                            if pg then root = pg:FindFirstChild("Rivals_Notifications") end
                        end
                        if root then
                            local holder = root:FindFirstChild("RivalsNotificationsHolder")
                            if holder then holder:Destroy() end
                        end
                    end)
                end
            end
            break
        end
        task.wait(0.1)
    end
end)

--------------------------------------------------------------------------

-- ** makeButton
local function makeButton(parent, labelText)
    local frame = Instance.new("Frame")
    frame.Name = tostring(labelText or "Button")
    frame.Size = UDim2.new(1, 0, 0, 34)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.72, -6, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText or "Button"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 84, 0, 26)
    btn.AnchorPoint = Vector2.new(1,0.5)
    btn.Position = UDim2.new(1, -8, 0.5, 0)
    btn.BackgroundColor3 = COLORS.panelDark
    btn.AutoButtonColor = true
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 16
    btn.TextColor3 = COLORS.text
    btn.Text = "Click"
    btn.Parent = frame
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0,6)
    btnCorner.Parent = btn

    -- ** Register API entry
    if type(ButtonAPI) ~= "table" then
        ButtonAPI = setmetatable({}, { __mode = "k" })
    end
    ButtonAPI[frame] = {
        OnClick = nil,
        Click = function()
            local api = ButtonAPI[frame]
            if api and type(api.OnClick) == "function" then pcall(api.OnClick) end
        end,
    }

    btn.MouseButton1Click:Connect(function()
        local api = ButtonAPI[frame]
        if api and type(api.OnClick) == "function" then pcall(api.OnClick) end
    end)

    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c ~= frame and (c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton")) then
            maxOrder = math.max(maxOrder, c.LayoutOrder or 0)
        end
    end
    frame.LayoutOrder = maxOrder + 1

    return frame
end

--------------------------------------------------------------------------

-- ** Collapsible group helper
local TweenService = game:GetService("TweenService")
local function makeCollapsibleGroup(parent, title, defaultOpen, builderFn)
    local headerHeight = 36
    local extraWidth = 8 
    local extraX = -10 
    local grp = Instance.new("Frame")
    grp.Name = tostring(title or "Group")
    grp.BackgroundTransparency = 1
    grp.Size = UDim2.new(1, extraWidth, 0, headerHeight)
    grp.Position = UDim2.new(0, extraX, 0, 0)
    grp.Parent = parent

    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c ~= grp and (c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton")) then
            maxOrder = math.max(maxOrder, c.LayoutOrder or 0)
        end
    end
    grp.LayoutOrder = maxOrder + 1

    local header = Instance.new("TextButton")
    header.Size = UDim2.new(1, 0, 0, headerHeight)
    header.Position = UDim2.new(0,0,0,0)
    header.BackgroundColor3 = COLORS.panelAlt or COLORS.panel
    header.AutoButtonColor = false
    header.Font = Enum.Font.GothamBold
    header.TextSize = 18
    header.Text = tostring(title or "Group")
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.TextColor3 = COLORS.text
    header.Parent = grp
    header.ZIndex = 50
    local hp = Instance.new("UIPadding") hp.Parent = header hp.PaddingLeft = UDim.new(0,12); hp.PaddingRight = UDim.new(0,28)
    local hcorner = Instance.new("UICorner") hcorner.CornerRadius = UDim.new(0,6) hcorner.Parent = header
    local hstroke = Instance.new("UIStroke") hstroke.Parent = header hstroke.Color = COLORS.panelStroke or COLORS.panel
    RegisterThemed(header)

    local caret = Instance.new("TextLabel")
    caret.Size = UDim2.new(0, 18, 0, 18)
    caret.AnchorPoint = Vector2.new(1, 0.5)
    caret.Position = UDim2.new(1, -12, 0.5, 0)
    caret.BackgroundTransparency = 1
    caret.Font = Enum.Font.Gotham
    caret.TextSize = 16
    caret.Text = "▾"
    caret.TextColor3 = COLORS.textDim
    caret.ZIndex = header.ZIndex + 1
    caret.Parent = header
    RegisterThemed(caret)

    local bodyClip = Instance.new("Frame")
    bodyClip.Name = "BodyClip"
    bodyClip.BackgroundTransparency = 1
    bodyClip.Position = UDim2.new(0,0,0,headerHeight)
    bodyClip.Size = UDim2.new(1,0,0,0)
    bodyClip.ClipsDescendants = true
    bodyClip.Parent = grp

    local inner = Instance.new("Frame")
    inner.Name = "Inner"
    inner.BackgroundTransparency = 1
    inner.Size = UDim2.new(1,0,0,0)
    inner.AutomaticSize = Enum.AutomaticSize.Y
    inner.Parent = bodyClip

    local innerLayout = Instance.new("UIListLayout") innerLayout.Parent = inner
    innerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    innerLayout.Padding = UDim.new(0,6)
    local innerPad = Instance.new("UIPadding") innerPad.Parent = inner
    innerPad.PaddingLeft = UDim.new(0,4); innerPad.PaddingRight = UDim.new(0,4); innerPad.PaddingTop = UDim.new(0,8); innerPad.PaddingBottom = UDim.new(0,8)
    RegisterThemed(inner)

    if type(builderFn) == "function" then
        pcall(builderFn, inner)
    end

    local opened = not not defaultOpen
    local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function refreshSizes()
        local contentH = innerLayout.AbsoluteContentSize.Y
        bodyClip.ClipsDescendants = not opened
        if opened then
            grp.Size = UDim2.new(1, extraWidth, 0, headerHeight + contentH)
            bodyClip.Size = UDim2.new(1,0,0, contentH)
            caret.Text = "▾"
            caret.Rotation = 0
        else
            grp.Size = UDim2.new(1, extraWidth, 0, headerHeight)
            bodyClip.Size = UDim2.new(1,0,0,0)
            caret.Text = "▸"
            caret.Rotation = -90
        end
    end

    task.defer(refreshSizes)

    local function setOpen(open)
        opened = not not open
        bodyClip.ClipsDescendants = not opened
        local contentH = innerLayout.AbsoluteContentSize.Y
        if opened then
            TweenService:Create(grp, tweenInfo, {Size = UDim2.new(1, extraWidth, 0, headerHeight + contentH)}):Play()
            TweenService:Create(bodyClip, tweenInfo, {Size = UDim2.new(1,0,0, contentH)}):Play()
            TweenService:Create(caret, tweenInfo, {Rotation = 0}):Play()
            caret.Text = "▾"
        else
            TweenService:Create(grp, tweenInfo, {Size = UDim2.new(1, extraWidth, 0, headerHeight)}):Play()
            TweenService:Create(bodyClip, tweenInfo, {Size = UDim2.new(1,0,0,0)}):Play()
            TweenService:Create(caret, tweenInfo, {Rotation = -90}):Play()
            caret.Text = "▸"
        end
        if bottomDivider then
            if opened then
                pcall(function() TweenService:Create(bottomDivider, tweenInfo, {BackgroundTransparency = 0}):Play() end)
            else
                pcall(function() TweenService:Create(bottomDivider, tweenInfo, {BackgroundTransparency = 1}):Play() end)
            end
        end
    end

    header.MouseButton1Click:Connect(function()
        setOpen(not opened)
    end)

    local bottomDivider = Instance.new("Frame")
    bottomDivider.Name = "BottomDivider"
    bottomDivider.Size = UDim2.new(1, 0, 0, 1)
    bottomDivider.Position = UDim2.new(0, 0, 1, 6)
    bottomDivider.AnchorPoint = Vector2.new(0, 1)
    bottomDivider.BackgroundColor3 = COLORS.divider or (COLORS.panel or COLORS.bg)
    bottomDivider.BorderSizePixel = 0
    bottomDivider.ZIndex = 1
    bottomDivider.Parent = grp
    bottomDivider.BackgroundTransparency = (opened and 0 or 1)
    RegisterThemed(bottomDivider, function()
        pcall(function() bottomDivider.BackgroundColor3 = COLORS.divider or (COLORS.panel or COLORS.bg) end)
    end)

    return {
        SetOpen = setOpen,
        Toggle = function() setOpen(not opened) end,
        Add = function(fn) if type(fn) == "function" then pcall(fn, inner) end end,
        Header = header,
        Body = inner,
        Frame = grp,
    }
end

-- ** makeSlider

local function makeSlider(parent, labelText, minVal, maxVal, defaultVal)
    local MIN = (type(minVal) == "number") and minVal or 1
    local MAX = (type(maxVal) == "number") and maxVal or 100
    local initial = (type(defaultVal) == "number") and defaultVal or math.floor((MIN + MAX) / 2)

    local frame = Instance.new("Frame")
    frame.Name = tostring(labelText or "Slider")
    frame.Size = UDim2.new(1, 0, 0, 34)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    RegisterThemed(frame)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.4, -6, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText or "Slider"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local holder = Instance.new("Frame")
    holder.AnchorPoint = Vector2.new(1, 0)
    holder.Position = UDim2.new(1, -8, 0, 2)
    holder.Size = UDim2.new(0.6, -8, 1, -4)
    holder.BackgroundTransparency = 1
    holder.Parent = frame

    local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.Size = UDim2.new(1, 0, 0, 12)
    bar.Position = UDim2.new(0, 0, 0.5, -6)
    bar.BackgroundColor3 = COLORS.panelDark
    bar.BorderSizePixel = 0
    bar.Parent = holder
    RegisterThemed(bar)
    local barCorner = Instance.new("UICorner") barCorner.CornerRadius = UDim.new(0,6) barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = COLORS.accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    RegisterThemed(fill)
    local fillCorner = Instance.new("UICorner") fillCorner.CornerRadius = UDim.new(0,6) fillCorner.Parent = fill

    local handle = Instance.new("TextButton")
    handle.Name = "Handle"
    handle.Size = UDim2.new(0, 16, 0, 16)
    handle.Position = UDim2.new(0, -8, 0.5, -8)
    handle.AnchorPoint = Vector2.new(0.5, 0.5)
    handle.AutoButtonColor = false
    handle.BackgroundColor3 = COLORS.panel
    handle.Text = ""
    handle.Parent = bar
    RegisterThemed(handle)
    local handleCorner = Instance.new("UICorner") handleCorner.CornerRadius = UDim.new(0,8) handleCorner.Parent = handle

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Name = "Value"
    valueLabel.Size = UDim2.new(0.5, 0, 1, 0)
    valueLabel.Position = UDim2.new(0.25, 0, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 14
    valueLabel.TextColor3 = COLORS.text
    valueLabel.Text = tostring(initial)
    valueLabel.Parent = holder
    valueLabel.TextXAlignment = Enum.TextXAlignment.Center
    valueLabel.TextYAlignment = Enum.TextYAlignment.Center

    -------------------- Continue from UI --------------------

    -- ** internal state
    local dragging = false
    local current = math.clamp(initial, MIN, MAX)

    local function setValue(v)
        v = math.floor(math.clamp(v or MIN, MIN, MAX))
        local prev = current
        current = v
        local pct = 0
        if MAX > MIN then pct = (current - MIN) / (MAX - MIN) end
        fill.Size = UDim2.new(pct, 0, 1, 0)
        handle.Position = UDim2.new(pct, 0, 0.5, 0)
        valueLabel.Text = tostring(current)
        if current ~= prev then
            local api = SliderAPI[frame]
            if api and type(api.OnChange) == "function" then pcall(api.OnChange, current) end
        end
    end

    local function inputToValue(inputX)
        local absPos = inputX - bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        local pct = 0
        if w > 0 then pct = math.clamp(absPos / w, 0, 1) end
        local v = math.floor(MIN + pct * (MAX - MIN) + 0.5)
        return v
    end

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            pcall(function() handle:CaptureFocus() end)
        end
    end)

    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            pcall(function() handle:ReleaseFocus() end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            local v = inputToValue(input.Position.X)
            setValue(v)
        end
    end)

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local v = inputToValue(input.Position.X)
            setValue(v)
        end
    end)

    -- ** API
    SliderAPI[frame] = {
        Get = function() return current end,
        Set = function(v) setValue(v) end,
        OnChange = nil,
        Min = MIN,
        Max = MAX,
    }

    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c ~= frame and (c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton")) then
            maxOrder = math.max(maxOrder, c.LayoutOrder or 0)
        end
    end
    frame.LayoutOrder = maxOrder + 1

    if bar.AbsoluteSize and bar.AbsoluteSize.X > 0 then
        pcall(setValue, current)
    else
        local conn
        conn = bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if bar.AbsoluteSize and bar.AbsoluteSize.X > 0 then
                pcall(setValue, current)
                pcall(function() if conn and conn.Disconnect then conn:Disconnect() end end)
            end
        end)
        task.delay(0.1, function()
            pcall(setValue, current)
            pcall(function() if conn and conn.Disconnect then conn:Disconnect() end end)
        end)
    end
    return frame
end

--------------------------------------------------------------------------


-- ** makeKeyBindButton
function UIHelpers.bindKeybindContextMenu(frame, button, userInputService, isDisabled, toggleDisabled)
    local popup, popupConn, leaveConn
    local function closePopup()
        if popupConn and typeof(popupConn) == "RBXScriptConnection" then popupConn:Disconnect() end
        if leaveConn and typeof(leaveConn) == "RBXScriptConnection" then leaveConn:Disconnect() end
        popupConn = nil
        leaveConn = nil
        if popup and popup.Parent then popup:Destroy() end
        popup = nil
    end

    button.MouseButton2Click:Connect(function()
        closePopup()

        popup = Instance.new("Frame")
        popup.Size = UDim2.new(0, 100, 0, 36)
        popup.Position = UDim2.new(1, -4, 0, 28)
        popup.AnchorPoint = Vector2.new(1, 0)
        popup.BackgroundColor3 = COLORS.panelDark
        popup.Parent = frame
        popup.ZIndex = 9999
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = popup

        local actionFrame = makeButton(popup, "")
        actionFrame.Size = UDim2.new(0, 40, 0, 20)
        actionFrame.BackgroundTransparency = 1
        actionFrame.Position = UDim2.new(0.5, 0, 0, 8)
        actionFrame.AnchorPoint = Vector2.new(0.5, 0)
        local actionButton = actionFrame:FindFirstChildWhichIsA("TextButton")
        if actionButton then
            actionButton.Size = UDim2.new(1, 0, 1, 0)
            actionButton.Text = isDisabled() and "Enable" or "Disable"
            actionButton.ZIndex = 9999
            actionButton.BackgroundColor3 = COLORS.panel
            actionButton.MouseButton1Click:Connect(function()
                toggleDisabled()
                closePopup()
            end)
        end

        local closeFrame = makeButton(popup, "")
        closeFrame.Size = UDim2.new(0, 18, 0, 18)
        closeFrame.Position = UDim2.new(1, -6, 0, 6)
        closeFrame.AnchorPoint = Vector2.new(1, 0)
        local closeButton = closeFrame:FindFirstChildWhichIsA("TextButton")
        if closeButton then
            closeButton.Size = UDim2.new(1, 0, 1, 0)
            closeButton.Text = "X"
            closeButton.ZIndex = 9999
            closeButton.BackgroundTransparency = 1
            closeButton.MouseButton1Click:Connect(closePopup)
        end

        local activePopup = popup
        leaveConn = popup.MouseLeave:Connect(function()
            task.delay(2, function()
                if popup == activePopup then closePopup() end
            end)
        end)

        popupConn = userInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if popup and popup.Parent then
                    local pos = userInputService:GetMouseLocation()
                    local function containsPoint(instance)
                        local position = instance.AbsolutePosition
                        local size = instance.AbsoluteSize
                        return pos.X >= position.X and pos.X <= position.X + size.X
                            and pos.Y >= position.Y and pos.Y <= position.Y + size.Y
                    end
                    if not (containsPoint(popup) or containsPoint(button)) then
                        closePopup()
                    end
                end
            end
        end)
    end)
end

local function makeKeyBindButton(parent, title, defaultKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1,0,0,34)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, -6, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = title or "Keybind"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Name = frame.Name .. "_Bind"
    btn.Size = UDim2.new(0.5, -8, 1, 0)
    btn.AnchorPoint = Vector2.new(1,0)
    btn.Position = UDim2.new(1, -8, 0, 0)
    btn.BackgroundColor3 = COLORS.panelDark
    btn.AutoButtonColor = true
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 16
    btn.TextColor3 = COLORS.text
    btn.Text = "None"
    btn.Parent = frame
    local btnCorner = Instance.new("UICorner") btnCorner.CornerRadius = UDim.new(0,6) btnCorner.Parent = btn

    local function keyName(k)
        if not k then return "None" end
        if typeof(k) == "EnumItem" then return k.Name end
        return tostring(k)
    end

    local current = nil
    if defaultKey then
        if typeof(defaultKey) == "EnumItem" then current = defaultKey end
    end

    local listening = false
    local pending = nil
    local inputConn = nil
    local UserInputService = game:GetService("UserInputService")
    local keyListenerConn = nil
    local function isDisabled()
        local api = KeybindAPI[frame]
        if api and type(api.IsDisabled) == "function" then
            return api.IsDisabled()
        end
        return DisabledKeybinds and DisabledKeybinds[frame] == true or false
    end

    local function toggleDisabled()
        local api = KeybindAPI[frame]
        if api and type(api.ToggleDisabled) == "function" then
            api.ToggleDisabled()
        elseif api and type(api.SetDisabled) == "function" and type(api.IsDisabled) == "function" then
            api.SetDisabled(not api.IsDisabled())
        else
            DisabledKeybinds = DisabledKeybinds or {}
            DisabledKeybinds[frame] = not DisabledKeybinds[frame]
            if api and type(api.SetDisabledAppearance) == "function" then
                api.SetDisabledAppearance(DisabledKeybinds[frame])
            end
        end
        if api and type(api.Refresh) == "function" then api.Refresh() end
    end

    local function stopKeyListener()
        if keyListenerConn and keyListenerConn.Disconnect then keyListenerConn:Disconnect() end
        keyListenerConn = nil
    end
    local function startKeyListener(bound)
        stopKeyListener()
        if not (typeof(bound) == "EnumItem" and bound.EnumType == Enum.KeyCode) then return end
        keyListenerConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local api = KeybindAPI[frame]
            if input.KeyCode == bound and not isDisabled() then
                if api and type(api.OnActivate) == "function" then
                    api.OnActivate(bound)
                end
            end
        end)
    end

    

    local function updateText()
        if listening then
            btn.Text = 'Press enter to save keybind to "' .. (title or "keybind") .. '"!'
        else
            if isDisabled() then
                btn.Text = keyName(current) .. " (Disabled)"
                btn.TextColor3 = (COLORS and COLORS.divider) or Color3.fromRGB(150,150,150)
            else
                btn.Text = keyName(current)
                btn.TextColor3 = COLORS.text
            end
        end
    end

    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        pending = nil
        updateText()
        task.wait(0.05)
        inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local kc = input.KeyCode
            if kc == Enum.KeyCode.Unknown then return end
            if kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter then
                if pending then
                    current = pending
                    local api = KeybindAPI[frame]
                    if api and type(api.OnBind) == "function" then
                        pcall(api.OnBind, current)
                    end
                end
                listening = false
                if inputConn then inputConn:Disconnect() inputConn = nil end
                updateText()
            elseif kc == Enum.KeyCode.Escape then
                listening = false
                pending = nil
                if inputConn then inputConn:Disconnect() inputConn = nil end
                updateText()
            else
                pending = kc
                btn.Text = kc.Name .. " (Press Enter to save)"
            end
        end)
    end)

    KeybindAPI[frame] = {
        Get = function() return current end,
        Set = function(k)
            if typeof(k) == "EnumItem" then current = k else current = nil end
            updateText()
            startKeyListener(current)
        end,
        OnBind = nil,
        OnActivate = nil,
    }

    KeybindAPI[frame].Refresh = updateText

    startKeyListener(current)

    UIHelpers.bindKeybindContextMenu(frame, btn, UserInputService, isDisabled, toggleDisabled)

    KeybindAPI[frame].SetDisabledAppearance = function(disabled)
        if disabled then
            btn.TextColor3 = (COLORS and COLORS.divider) or Color3.fromRGB(150,150,150)
        else
            btn.TextColor3 = COLORS.text
        end
    end

    -- ** layout order
    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton") then
            if c.LayoutOrder and c.LayoutOrder > maxOrder then maxOrder = c.LayoutOrder end
        end
    end
    frame.LayoutOrder = maxOrder + 1

    updateText()
    return frame
end


--------------------------------------------------------------------------

-- ** makeDropDownList
local function makeDropDownList(parent, labelText, items, defaultIndex)
    local frame = Instance.new("Frame")
    frame.Name = tostring(labelText or "DropDown")
    frame.Size = UDim2.new(1, 0, 0, 34)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    RegisterThemed(frame)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.4, -6, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText or "Select"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local display = Instance.new("TextButton")
    display.Name = frame.Name .. "_Display"
    display.Size = UDim2.new(0.4, -8, 1, 0)
    display.AnchorPoint = Vector2.new(1, 0)
    display.Position = UDim2.new(1, -8, 0, 0)
    display.BackgroundColor3 = COLORS.panelDark
    display.AutoButtonColor = false
    display.Font = Enum.Font.Gotham
    display.TextSize = 16
    display.TextColor3 = COLORS.text
    display.Text = ""
    display.TextXAlignment = Enum.TextXAlignment.Left
    display.Parent = frame
    RegisterThemed(display)
    local displayCorner = Instance.new("UICorner") displayCorner.CornerRadius = UDim.new(0,6) displayCorner.Parent = display
    local displayPad = Instance.new("UIPadding") displayPad.Parent = display
    displayPad.PaddingLeft = UDim.new(0,8)
    displayPad.PaddingRight = UDim.new(0,28)
    display.Active = true

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 24, 1, 0)
    arrow.AnchorPoint = Vector2.new(1,0.5)
    arrow.Position = UDim2.new(1, -4, 0.5, 0)
    arrow.BackgroundTransparency = 1
    arrow.Font = Enum.Font.Gotham
    arrow.TextSize = 18
    arrow.TextColor3 = COLORS.textDim
    arrow.Text = "▾"
    arrow.Parent = display

    local drop = Instance.new("Frame")
    drop.Size = UDim2.new(1, 0, 0, 0)
    drop.Position = UDim2.new(0, 0, 1, 6)
    drop.BackgroundColor3 = COLORS.panelAlt
    drop.ClipsDescendants = true
    drop.Visible = false
    local DROP_ZINDEX = 50
    drop.ZIndex = DROP_ZINDEX
    drop.Parent = frame
    RegisterThemed(drop)
    local dropCorner = Instance.new("UICorner") dropCorner.CornerRadius = UDim.new(0,8) dropCorner.Parent = drop
    local dropStroke = Instance.new("UIStroke") dropStroke.Thickness = 1; dropStroke.Color = COLORS.divider; dropStroke.Parent = drop

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -12, 1, -12)
    scroll.Position = UDim2.new(0, 6, 0, 6)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 8
    pcall(function() scroll.ScrollBarImageColor3 = COLORS.accent end)
    scroll.Parent = drop
    scroll.ZIndex = DROP_ZINDEX
    local layout = Instance.new("UIListLayout") layout.Parent = scroll
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 4)
    local scrollPad = Instance.new("UIPadding") scrollPad.Parent = scroll
    scrollPad.PaddingTop = UDim.new(0,4); scrollPad.PaddingBottom = UDim.new(0,4)

    items = items or {}
    local selected = nil
    local btnRefs = {}
    local selectedIndices = {}

    local function populate()
        for _,c in ipairs(scroll:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for i, v in ipairs(items) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 28)
            btn.BackgroundTransparency = 1
            btn.AutoButtonColor = false
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 16
            btn.TextColor3 = COLORS.text
            btn.Text = tostring(v)
            btn.LayoutOrder = i
            btn.Parent = scroll
            btn.ZIndex = DROP_ZINDEX + 1
            local btnCorner = Instance.new("UICorner") btnCorner.CornerRadius = UDim.new(0,6) btnCorner.Parent = btn
            local btnPad = Instance.new("UIPadding") btnPad.Parent = btn; btnPad.PaddingLeft = UDim.new(0,8)

            btnRefs[i] = btn
            selectedIndices[i] = false

            local function updateBtnVisual(idx)
                local b = btnRefs[idx]
                if not b then return end
                if selectedIndices[idx] then
                    b.BackgroundTransparency = 0
                    b.BackgroundColor3 = COLORS.highlight
                    b.TextColor3 = COLORS.white
                else
                    b.BackgroundTransparency = 1
                    b.BackgroundColor3 = COLORS.panel
                    b.TextColor3 = COLORS.text
                end
            end

            btn.MouseEnter:Connect(function()
                if selectedIndices[i] then return end
                pcall(function() TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundTransparency = 0, BackgroundColor3 = COLORS.panelAlt}):Play() end)
            end)
            btn.MouseLeave:Connect(function()
                if selectedIndices[i] then return end
                pcall(function() TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundTransparency = 1}):Play() end)
            end)

            btn.MouseButton1Click:Connect(function()
                    local singleSelect = (type(defaultIndex) == "number")
                    if singleSelect then
                        for k,_ in pairs(selectedIndices) do
                            selectedIndices[k] = false
                            if btnRefs[k] then
                                pcall(function()
                                    btnRefs[k].BackgroundTransparency = 1
                                    btnRefs[k].BackgroundColor3 = COLORS.panel
                                    btnRefs[k].TextColor3 = COLORS.text
                                end)
                            end
                        end
                        selectedIndices[i] = true
                        updateBtnVisual(i)
                    else
                        selectedIndices[i] = not selectedIndices[i]
                        updateBtnVisual(i)
                    end
                    selected = { index = i, value = v }
                    display.Text = tostring(v)
                    pcall(function() drop.Visible = false; TweenService:Create(drop, TweenInfo.new(0.12), {Size = UDim2.new(1,0,0,0)}):Play() end)
                    arrow.Text = "▾"
                    pcall(function() TweenService:Create(arrow, TweenInfo.new(0.12), {TextColor3 = COLORS.textDim}):Play() end)
                    local api = DropdownAPI[frame]
                    if api and type(api.OnSelect) == "function" then pcall(api.OnSelect, i, v, selectedIndices[i]) end
                end)
        end
        local total = #items * 28
        drop.Size = UDim2.new(1, 0, 0, math.min(total, 200))
    end

    display.MouseButton1Click:Connect(function()
        local open = not drop.Visible
        local total = #items * 28
        local target = math.min(total, 200)
        if open then
            drop.Visible = true
            TweenService:Create(drop, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1,0,0,target)}):Play()
            arrow.Text = "▴"
            pcall(function() TweenService:Create(arrow, TweenInfo.new(0.18), {TextColor3 = COLORS.accent}):Play() end)
        else
            local tween = TweenService:Create(drop, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(1,0,0,0)})
            tween:Play()
            tween.Completed:Connect(function()
                pcall(function() drop.Visible = false end)
            end)
            arrow.Text = "▾"
            pcall(function() TweenService:Create(arrow, TweenInfo.new(0.12), {TextColor3 = COLORS.textDim}):Play() end)
        end
    end)

    -- ** API
    DropdownAPI[frame] = {
        SetItems = function(tbl) items = tbl or {} populate() end,
        Set = function(idx)
            local v = items[idx]
            if v ~= nil then
                selected = { index = idx, value = v }
                display.Text = tostring(v)
                for k,_ in pairs(selectedIndices) do
                    selectedIndices[k] = false
                    if btnRefs[k] then
                        pcall(function()
                            btnRefs[k].BackgroundTransparency = 1
                            btnRefs[k].BackgroundColor3 = COLORS.panel
                            btnRefs[k].TextColor3 = COLORS.text
                        end)
                    end
                end
                selectedIndices[idx] = true
                if btnRefs[idx] then
                    pcall(function()
                        btnRefs[idx].BackgroundTransparency = 0
                        btnRefs[idx].BackgroundColor3 = COLORS.highlight
                        btnRefs[idx].TextColor3 = COLORS.white
                    end)
                end
            end
        end,
        Get = function() return selected end,
        FindIndexByValue = function(value)
            for index, item in ipairs(items) do
                if tostring(item) == tostring(value) then
                    return index
                end
            end
        end,
        SetSelected = function(idx, on)
            selectedIndices[idx] = (on == true)
            if btnRefs[idx] then
                if selectedIndices[idx] then
                    pcall(function()
                        btnRefs[idx].BackgroundTransparency = 0
                        btnRefs[idx].BackgroundColor3 = COLORS.highlight
                        btnRefs[idx].TextColor3 = COLORS.white
                    end)
                else
                    pcall(function()
                        btnRefs[idx].BackgroundTransparency = 1
                        btnRefs[idx].BackgroundColor3 = COLORS.panel
                        btnRefs[idx].TextColor3 = COLORS.text
                    end)
                end
            end
        end,
        IsSelected = function(idx) return selectedIndices[idx] == true end,
        OnSelect = nil,
    }

    populate()
    if defaultIndex then DropdownAPI[frame].Set(defaultIndex) end

    -- ** layout order
    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c ~= frame and (c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton")) then
            maxOrder = math.max(maxOrder, c.LayoutOrder or 0)
        end
    end
    frame.LayoutOrder = maxOrder + 1

    return frame
end


--------------------------------------------------------------------------

-- ** makeColorPicker

local function makeColorPicker(parent, labelText, defaultColor)
    local frame = Instance.new("Frame")
    frame.Name = tostring(labelText or "ColorPicker")
    frame.Size = UDim2.new(1, 0, 0, 34)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    RegisterThemed(frame)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, -6, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText or "Color"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local display = Instance.new("TextButton")
    display.Size = UDim2.new(0.48, 0, 1, 0)
    display.AnchorPoint = Vector2.new(1, 0)
    display.Position = UDim2.new(1, 0, 0, 0)
    display.BackgroundColor3 = COLORS.panelDark
    display.BorderSizePixel = 0
    display.AutoButtonColor = false
    display.Parent = frame
    RegisterThemed(display)
    local dispCorner = Instance.new("UICorner") dispCorner.CornerRadius = UDim.new(0,6) dispCorner.Parent = display
    local dispPad = Instance.new("UIPadding") dispPad.Parent = display; dispPad.PaddingLeft = UDim.new(0,8)

    local swatch = Instance.new("Frame")
    swatch.Size = UDim2.new(0, 20, 0, 20)
    swatch.Position = UDim2.new(0, 0, 0.5, -10)
    swatch.BackgroundColor3 = (type(defaultColor) == "Color3") and defaultColor or COLORS.accent
    swatch.BorderSizePixel = 0
    swatch.Parent = display
    RegisterThemed(swatch)
    local swCorner = Instance.new("UICorner") swCorner.CornerRadius = UDim.new(0,4) swCorner.Parent = swatch

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0,24,1,0)
    arrow.AnchorPoint = Vector2.new(1,0.5)
    arrow.Position = UDim2.new(1, -8, 0.5, 0)
    arrow.BackgroundTransparency = 1
    arrow.Font = Enum.Font.Gotham
    arrow.TextSize = 18
    arrow.TextColor3 = COLORS.textDim
    arrow.Text = "▾"
    arrow.Parent = display

    local palette = Instance.new("Frame")
    palette.Size = UDim2.new(1, 0, 0, 0)
    palette.Position = UDim2.new(0, 0, 1, 6)
    palette.BackgroundColor3 = COLORS.panelAlt
    palette.ClipsDescendants = true
    palette.Visible = false
    palette.Parent = frame
    local TOP_Z = 600
    palette.ZIndex = TOP_Z
    RegisterThemed(palette)
    local palCorner = Instance.new("UICorner") palCorner.CornerRadius = UDim.new(0,8) palCorner.Parent = palette
    local palStroke = Instance.new("UIStroke") palStroke.Thickness = 1; palStroke.Color = COLORS.divider; palStroke.Parent = palette

    local scroll = Instance.new("Frame")
    scroll.Size = UDim2.new(1, -12, 0, 56)
    scroll.Position = UDim2.new(0, 6, 0, 6)
    scroll.BackgroundTransparency = 1
    scroll.Parent = palette
    scroll.ZIndex = TOP_Z

    local slidersHolder = Instance.new("Frame")
    slidersHolder.Size = UDim2.new(1, -12, 0, 36 * 3)
    slidersHolder.Position = UDim2.new(0, 6, 0, 68)
    slidersHolder.BackgroundTransparency = 1
    slidersHolder.Parent = palette
    slidersHolder.ZIndex = TOP_Z

    local function colorToHSVtbl(c)
        local ok, h, s, v = pcall(function() return Color3.toHSV(c) end)
        if ok and h then return {h = h * 360, s = s * 100, v = v * 100} end
        return {h = 200, s = 100, v = 100}
    end

    local initialHSV = colorToHSVtbl((type(defaultColor) == "Color3") and defaultColor or COLORS.accent)

    -- track HSV components; value slider uses currentValue (0=black,1=full brightness)
    local currentHue, currentSat, currentValue = initialHSV.h / 360, initialHSV.s / 100, initialHSV.v / 100

    local current = swatch.BackgroundColor3

    local wheelSize = 180
    local wheelFrame = Instance.new("Frame")
    wheelFrame.Size = UDim2.new(0, wheelSize, 0, wheelSize)
    wheelFrame.Position = UDim2.new(0, 40, 0, 6)
    wheelFrame.BackgroundTransparency = 1
    wheelFrame.Parent = scroll
    wheelFrame.ZIndex = TOP_Z

    local RES = 64
    local cellSize = wheelSize / RES
    local half = wheelSize / 2
    local radius = half

    local intSize = math.ceil(cellSize) + 1
    for y = 0, RES - 1 do
        for x = 0, RES - 1 do
            local px = math.floor(x * cellSize)
            local py = math.floor(y * cellSize)
            local cx = (px + intSize * 0.5) - half
            local cy = (py + intSize * 0.5) - half
            local dist = math.sqrt(cx * cx + cy * cy)
            if dist <= radius + 1 then
                local ang = math.atan2(cy, cx)
                local hue = ((ang / (2 * math.pi)) + 0.5) % 1
                local sat = math.clamp(dist / radius, 0, 1)
                local val = 1
                local col = Color3.fromHSV(hue, sat, val)
                local cell = Instance.new("Frame")
                cell.Size = UDim2.new(0, intSize, 0, intSize)
                cell.Position = UDim2.new(0, px, 0, py)
                cell.BackgroundColor3 = col
                cell.BorderSizePixel = 0
                cell.Parent = wheelFrame
                cell.ZIndex = TOP_Z
            end
        end
    end

    local pointer = Instance.new("Frame")
    pointer.Size = UDim2.new(0, 12, 0, 12)
    pointer.AnchorPoint = Vector2.new(0.5, 0.5)
    pointer.BackgroundTransparency = 1
    pointer.Parent = wheelFrame
    local pCorner = Instance.new("UICorner") pCorner.CornerRadius = UDim.new(1,0) pCorner.Parent = pointer
    local pStroke = Instance.new("UIStroke") pStroke.Thickness = 2 pStroke.Color = Color3.new(0,0,0) pStroke.Parent = pointer
    pointer.ZIndex = TOP_Z + 1

    -- vertical brightness slider
    local valueSliderFrame = Instance.new("Frame")
    valueSliderFrame.Size = UDim2.new(0, 16, 0, wheelSize)
    valueSliderFrame.Position = UDim2.new(0, wheelSize + 8, 0, 6)
    valueSliderFrame.BackgroundColor3 = Color3.new(0.2,0.2,0.2)
    valueSliderFrame.BorderSizePixel = 0
    valueSliderFrame.Parent = scroll
    valueSliderFrame.ZIndex = TOP_Z

    local valueHandle = Instance.new("Frame")
    valueHandle.Size = UDim2.new(1,0,0,8)
    valueHandle.AnchorPoint = Vector2.new(0.5,0.5)
    valueHandle.BackgroundColor3 = Color3.new(1,1,1)
    valueHandle.BorderSizePixel = 0
    valueHandle.Parent = valueSliderFrame
    local vhCorner = Instance.new("UICorner"); vhCorner.CornerRadius = UDim.new(0,4); vhCorner.Parent = valueHandle
    -- initial position based on value component
    do
        local initY = (1 - currentValue) * wheelSize
        valueHandle.Position = UDim2.new(0.5,0,0,initY)
    end

    local sliderDragging = false

    local function setColor(c)
        if not c then return end
        current = c
        swatch.BackgroundColor3 = c
        if ColorPickerAPI[frame] and type(ColorPickerAPI[frame].OnChange) == "function" then
            ColorPickerAPI[frame].OnChange(c)
        end
    end

    local function updateValueFromY(y)
        local localY = math.clamp(y - valueSliderFrame.AbsolutePosition.Y, 0, wheelSize)
        currentValue = 1 - (localY / wheelSize)
        valueHandle.Position = UDim2.new(0.5,0,0,localY)
        local col = Color3.fromHSV(currentHue or 0, currentSat or 0, currentValue)
        setColor(col)
    end

    valueSliderFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliderDragging = true
            updateValueFromY(input.Position.Y)
        end
    end)
    valueSliderFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then sliderDragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliderDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateValueFromY(input.Position.Y)
        end
    end)

    local function posToColor(px, py)
        local cx = px - half
        local cy = py - half
        local dist = math.sqrt(cx * cx + cy * cy)
        local sat = math.clamp(dist / radius, 0, 1)
        local ang = math.atan2(cy, cx)
        local hue = ((ang / (2 * math.pi)) + 0.5) % 1
        local color = Color3.fromHSV(hue, sat, 1)
        return color, hue, sat
    end

    local dragging = false
    local function updatePointerAtScreenPos(screenX, screenY)
        local absPos = Vector2.new(screenX, screenY)
        local localPos = absPos - Vector2.new(wheelFrame.AbsolutePosition.X, wheelFrame.AbsolutePosition.Y)
        local lx = math.clamp(localPos.X, 0, wheelSize)
        local ly = math.clamp(localPos.Y, 0, wheelSize)
        local col, hue, sat = posToColor(lx, ly)
        currentHue, currentSat = hue, sat
        col = Color3.fromHSV(hue, sat, currentValue)
        setColor(col)
        pointer.Position = UDim2.new(0, lx, 0, ly)
    end

    wheelFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            updatePointerAtScreenPos(input.Position.X, input.Position.Y)
        end
    end)
    wheelFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            updatePointerAtScreenPos(input.Position.X, input.Position.Y)
        end
    end)

    display.Active = true
    display.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local open = not palette.Visible
        if open then
            palette.Visible = true
            arrow.Text = "▴"
            TweenService:Create(palette, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1,0,0,220)}):Play()
        else
            local tween = TweenService:Create(palette, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(1,0,0,0)})
            tween:Play()
            tween.Completed:Connect(function() palette.Visible = false; arrow.Text = "▾" end)
        end
    end)

    ColorPickerAPI[frame] = {
        Get = function() return current end,
        Set = function(c)
            setColor(c)
            local h,s,v = Color3.toHSV(c)
            currentHue, currentSat, currentValue = h, s, v
            local px = (math.cos(h * 2 * math.pi - math.pi) * (s * radius)) + half
            local py = (math.sin(h * 2 * math.pi - math.pi) * (s * radius)) + half
            pointer.Position = UDim2.new(0, px, 0, py)
            if valueSliderFrame and valueHandle then
                local sliderY = (1 - v) * wheelSize
                valueHandle.Position = UDim2.new(0.5,0,0,sliderY)
            end
        end,
        OnChange = nil,
    }

    pcall(function()
        local function setDescZ(obj)
            if not obj then return end
            if obj.IsA and obj:IsA("GuiObject") then
                obj.ZIndex = TOP_Z
            end
            for _,d in ipairs(obj:GetDescendants()) do
                if d.IsA and d:IsA("GuiObject") then
                    d.ZIndex = TOP_Z
                end
            end
        end
        setDescZ(palette)
        setDescZ(display)
        if swatch and swatch:IsA("GuiObject") then swatch.ZIndex = TOP_Z + 1 end
        if label and label:IsA("GuiObject") then label.ZIndex = TOP_Z + 1 end
    end)

    local maxOrder = 0
    for _,c in ipairs(parent:GetChildren()) do
        if c ~= frame and (c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton")) then
            maxOrder = math.max(maxOrder, c.LayoutOrder or 0)
        end
    end
    frame.LayoutOrder = maxOrder + 1

    return frame
end

--------------------------------------------------------------------------

-- ** makeDebugLabel


local makeDebugLabel_offset = 0
local DEBUG_LABELS = {}
local DEBUG_VISUALS = {}
local DEBUG_MAIN_BG = nil
local function ensureDebugContainer()
    if DEBUG_MAIN_BG and DEBUG_MAIN_BG.Remove == nil then DEBUG_MAIN_BG = nil end
    if DEBUG_MAIN_BG then return end
    DEBUG_MAIN_BG = Drawing.new("Square")
    DEBUG_MAIN_BG.Filled = true
    DEBUG_MAIN_BG.Color = (COLORS and COLORS.panel) or Color3.fromRGB(28,24,38)
    DEBUG_MAIN_BG.Transparency = 1
    DEBUG_MAIN_BG.Position = Vector2.new(6, 6)
    DEBUG_MAIN_BG.Size = Vector2.new(340, 24)
    DEBUG_MAIN_BG.ZIndex = 9998
    DEBUG_MAIN_BG.Visible = false
end

local function reflowDebugLabels()
    ensureDebugContainer()
    local pad = 6
    local xpad = 8
    local lineH = 18
    local y = 8
    local anyVisible = false
    local totalH = pad
    for i, api in ipairs(DEBUG_LABELS) do
        local vis = DEBUG_VISUALS[api]
        if vis then
            local lines = (vis.lines and vis.lines) or 1
            local itemH = math.max(20, lines * lineH + 8)
            if vis.bg and vis.bg.Remove then
                vis.bg.Position = Vector2.new(xpad, y)
                vis.bg.Size = Vector2.new(324, itemH)
                vis.bg.Visible = (vis.visible ~= false)
            end
            if vis.txt and vis.txt.Remove then
                vis.txt.Position = Vector2.new(xpad + 8, y + 6)
                vis.txt.Visible = (vis.visible ~= false)
            end
            if (vis.visible ~= false) then anyVisible = true end
            y = y + itemH + 4
            totalH = totalH + itemH + 4
        end
    end
    DEBUG_MAIN_BG.Size = Vector2.new(340, math.max(24, totalH))
    DEBUG_MAIN_BG.Visible = anyVisible
end

local function wrapTextToLines(text, maxChars)
    if not text or text == "" then return {""} end
    local words = {}
    for w in string.gmatch(tostring(text), "%S+") do table.insert(words, w) end
    local lines = {}
    local cur = ""
    for _, w in ipairs(words) do
        if #cur == 0 then cur = w
        elseif #cur + 1 + #w <= maxChars then cur = cur .. " " .. w
        else table.insert(lines, cur); cur = w end
    end
    if #cur > 0 then table.insert(lines, cur) end
    return lines
end

local function makeDebugLabel(initialText)
    ensureDebugContainer()
    local maxChars = 40
    local lines = wrapTextToLines(initialText or "", maxChars)
    local nlines = #lines

    local bg = Drawing.new("Square")
    bg.Filled = true
    bg.Color = (COLORS and COLORS.panelAlt) or Color3.fromRGB(20,20,20)
    bg.Transparency = 1
    bg.Size = Vector2.new(324, math.max(20, nlines * 18 + 8))
    bg.Position = Vector2.new(8, 8 + makeDebugLabel_offset)
    bg.ZIndex = 9999
    bg.Visible = false

    local txt = Drawing.new("Text")
    txt.Text = table.concat(lines, "\n")
    txt.Size = 14
    txt.Color = (COLORS and COLORS.text) or Color3.new(1,1,1)
    txt.Position = Vector2.new(16, 12 + makeDebugLabel_offset)
    txt.Visible = false
    txt.Center = false
    txt.Outline = true
    txt.ZIndex = 10000

    local api = {}
    api.Set = function(text)
        pcall(function()
            local newLines = wrapTextToLines(text or "", maxChars)
            txt.Text = table.concat(newLines, "\n")
            local vis = DEBUG_VISUALS[api]
            if vis then vis.lines = #newLines end
            reflowDebugLabels()
        end)
    end
    api.Show = function(v)
        local visb = not not v
        pcall(function()
            local vis = DEBUG_VISUALS[api]
            if vis then vis.visible = visb end
            reflowDebugLabels()
        end)
    end
    api.Destroy = function()
        pcall(function()
            local vis = DEBUG_VISUALS[api]
            if vis and vis.bg and vis.bg.Remove then vis.bg:Remove() end
            if vis and vis.txt and vis.txt.Remove then vis.txt:Remove() end
        end)
        for i, v in ipairs(DEBUG_LABELS) do
            if v == api then table.remove(DEBUG_LABELS, i); break end
        end
        DEBUG_VISUALS[api] = nil
        reflowDebugLabels()
    end

    table.insert(DEBUG_LABELS, api)
    DEBUG_VISUALS[api] = { bg = bg, txt = txt, lines = nlines, visible = false }
    makeDebugLabel_offset = makeDebugLabel_offset + 28
    local curState = false
    local ok, tApi = pcall(function() return (ToggleAPI and ToggleAPI[debugModeToggle]) end)
    if ok and tApi and type(tApi.Get) == "function" then
        local sOk, s = pcall(function() return tApi.Get() end)
        curState = sOk and not not s
    else
        local cfgOk, cfg = pcall(function() return GetConfig and GetConfig("settings.debugMode", false) end)
        curState = cfgOk and not not cfg
    end
    api.Show(curState)
    reflowDebugLabels()
    return api
end

-------------------------------------------------------------------------

-- ** makeTopLabel

do
    local CoreGui = game:GetService("CoreGui")
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Rivals_TopLabels"
    local okParent = pcall(function() ScreenGui.Parent = CoreGui end)

    local container = Instance.new("Frame")
    container.Name = "TopLabelsContainer"
    container.AnchorPoint = Vector2.new(0.5, 0)
    container.Position = UDim2.new(0.5, 0, 0, 8)
    container.BackgroundTransparency = 1
    container.Size = UDim2.new(0, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.XY
    container.Parent = ScreenGui
    container.ZIndex = (TOP_Z or 600) + 5

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.Parent = container

    local TopLabelManager = {
        _labels = {},
        _max = 6,
    }

    local function applyTheme(lblFrame, txtLabel, stroke)
        RegisterThemed(lblFrame, function()
            if lblFrame and lblFrame:IsA("GuiObject") then
                lblFrame.BackgroundColor3 = COLORS.panelAlt or COLORS.panel
                lblFrame.BackgroundTransparency = 0.12
                lblFrame.BorderSizePixel = 0
            end
            if stroke and stroke:IsA("UIStroke") then
                stroke.Color = COLORS.divider
            end
            if txtLabel and txtLabel:IsA("TextLabel") then
                txtLabel.TextColor3 = COLORS.tabText or COLORS.white
            end
        end)
        if lblFrame and lblFrame:IsA("GuiObject") and COLORS then
            lblFrame.BackgroundColor3 = COLORS.panelAlt or COLORS.panel
            lblFrame.BackgroundTransparency = 0.12
        end
        if stroke and stroke:IsA("UIStroke") and COLORS then
            stroke.Color = COLORS.divider
        end
        if txtLabel and txtLabel:IsA("TextLabel") and COLORS then
            txtLabel.TextColor3 = COLORS.tabText or COLORS.white
        end
    end

    function TopLabelManager.New(text, opts)
        opts = opts or {}
        local frame = Instance.new("Frame")
        frame.LayoutOrder = (#TopLabelManager._labels) + 1
        frame.BackgroundTransparency = 0
        frame.Size = UDim2.new(0, opts.MinWidth or 260, 0, 0)
        frame.AutomaticSize = Enum.AutomaticSize.Y

        local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 8); corner.Parent = frame
        local stroke = Instance.new("UIStroke") stroke.Thickness = 1; stroke.Color = COLORS.divider; stroke.Parent = frame

        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 10)
        padding.PaddingTop = UDim.new(0, 6)
        padding.PaddingBottom = UDim.new(0, 6)
        padding.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = tostring(text or "")
        label.TextWrapped = true
        label.RichText = false
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.Font = opts.Font or Enum.Font.GothamSemibold
        label.TextSize = opts.TextSize or 16
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.Parent = frame

        frame.Parent = container

        applyTheme(frame, label, stroke)

        local api = {}
        function api.SetText(t)
            label.Text = tostring(t or "")
        end
        function api.SetColor3(c)
            if frame and frame:IsA("GuiObject") then frame.BackgroundColor3 = c end
        end
        function api.Destroy()
            for i,v in ipairs(TopLabelManager._labels) do if v == api then table.remove(TopLabelManager._labels, i); break end end
            if frame then frame:Destroy() end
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


--------------------------------------------------------------------------

-- ** Utils 

-- ** Config Stuff
local CONFIG_FILE = "Rivals-Config.json"
local function readConfig()
    if type(readfile) ~= "function" then
        warn("Config could not be loaded: readfile is unavailable")
        return {}
    end

    local ok, contents = pcall(readfile, CONFIG_FILE)
    if not ok then
        warn("Config could not be read: " .. tostring(contents))
        return {}
    end
    if type(contents) ~= "string" or contents == "" then return {} end

    local decodedOk, decoded = pcall(function()
        return HttpService:JSONDecode(contents)
    end)
    if not decodedOk then
        warn("Config contains invalid JSON: " .. tostring(decoded))
        return {}
    end
    if type(decoded) ~= "table" then
        warn("Config must contain a JSON object")
        return {}
    end
    return decoded
end

local function writeConfig(tbl)
    if type(writefile) ~= "function" then
        return false, "writefile is unavailable"
    end

    local encodedOk, encoded = pcall(function()
        return HttpService:JSONEncode(tbl)
    end)
    if not encodedOk then return false, encoded end

    local writeOk, writeError = pcall(writefile, CONFIG_FILE, encoded)
    if not writeOk then return false, writeError end
    return true
end

local Config = readConfig()
local NOTIFICATIONS_ENABLED = nil

local function SaveConfig()
    return writeConfig(Config)
end

local function SetConfig(key, value)
    Config[key] = value
    if key == "settings.enableNotifications" then
        NOTIFICATIONS_ENABLED = not not value
    end

    if key == "settings.debugMode" then
        for _, api in ipairs(DEBUG_LABELS) do
            if api and type(api.Show) == "function" then
                api.Show(not not value)
            end
        end
    end

    local saved, saveError = SaveConfig()
    if not saved then
        warn("Config could not be saved: " .. tostring(saveError))
    end
    return saved, saveError
end

if type(Config["settings.enableNotifications"]) == "boolean" then
    NOTIFICATIONS_ENABLED = Config["settings.enableNotifications"]
else
    NOTIFICATIONS_ENABLED = true
end

local function GetConfig(key, default)
    if Config[key] == nil then return default end
    return Config[key]
end

----------------------------------------------------------------------

-- ** Shadow eff
-- to do: make it look less pixelated, also remember to add configurable layers, and transparency 

local function addDropShadow(target, offsetX, offsetY, transparency)
    if not target or not target.Parent then return nil end
    
    local layers = 8
    local ox = offsetX or 4
    local oy = offsetY or 4
    local base = transparency or 0.85
    
    local cornerRadius = 0
    local uc = target:FindFirstChildWhichIsA("UICorner")
    if uc and uc.CornerRadius then
        if typeof(uc.CornerRadius) == "UDim" then
            cornerRadius = uc.CornerRadius.Offset
        elseif type(uc.CornerRadius) == "number" then
            cornerRadius = uc.CornerRadius
        end
    end
    
    local container = Instance.new("Frame")
    container.Name = target.Name .. "Shadow"
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ZIndex = math.max(0, (target.ZIndex or 1) - 8)
    container.Parent = target.Parent
    
    local shadows = {}
    for i = 1, layers do
        local s = Instance.new("Frame")
        s.BackgroundColor3 = Color3.new(0, 0, 0)
        s.BorderSizePixel = 0
        s.ZIndex = container.ZIndex + i
        
        local progress = i / layers
        s.BackgroundTransparency = base + ((1 - base) * progress)
        
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, cornerRadius + (i * 0.5))
        rc.Parent = s
        
        s.Parent = container
        table.insert(shadows, s)
    end
    
    local function refresh()
        if not target or not target.Parent then return end
        if not container or not container.Parent then return end
        if not target.Visible then
            container.Visible = false
            return
        end
        
        container.Visible = true
        container.Size = target.Size
        container.Position = target.Position
        
        for i, s in ipairs(shadows) do
            if s then
                local offset = UDim2.new(0, ox * (i / layers), 0, oy * (i / layers))
                s.Size = target.Size
                s.Position = target.Position + offset
                s.ZIndex = math.max(0, (target.ZIndex or 1) - 8 + i)
            end
        end
    end
    
    target:GetPropertyChangedSignal("Position"):Connect(refresh)
    target:GetPropertyChangedSignal("Size"):Connect(refresh)
    target:GetPropertyChangedSignal("ZIndex"):Connect(refresh)
    target:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
    target:GetPropertyChangedSignal("Visible"):Connect(refresh)
    
    target.AncestryChanged:Connect(function()
        if not target.Parent then
            container:Destroy()
        end
    end)
    
    task.defer(refresh)
    return container
end

----------------------------------------------------------------------

local function BindToggleToConfig(toggleFrame, key, default)
    if not toggleFrame then return end
    local api = ToggleAPI[toggleFrame]
    if not api then return end
    local initial = GetConfig(key, default)
    api.Set(initial)
    api.OnToggle = function(state)
        SetConfig(key, state)
    end
end

local function BindKeybindToConfig(keybindFrame, key, default)
    if not keybindFrame then return end
    local api = KeybindAPI[keybindFrame]
    if not api then return end

    local saved = GetConfig(key, nil)
    if type(saved) == "string" and Enum.KeyCode[saved] then
        api.Set(Enum.KeyCode[saved])
    else
        if default and typeof(default) == "EnumItem" and default.EnumType == Enum.KeyCode then
            api.Set(default)
        elseif type(default) == "string" and Enum.KeyCode[default] then
            api.Set(Enum.KeyCode[default])
        end
    end

    do
        local prev = api.OnBind
        api.OnBind = function(k)
            local name = nil
            if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
            if name then SetConfig(key, name) end
            if type(prev) == "function" then
                pcall(prev, k)
            end
        end
    end
end

local function BindSliderToConfig(sliderFrame, key, default)
    if not sliderFrame then return end
    local api = SliderAPI[sliderFrame]
    if not api then return end

    local saved = GetConfig(key, nil)
    local n = nil
    if type(saved) == "number" then
        n = saved
    elseif type(saved) == "string" then
        n = tonumber(saved)
    end
    if n ~= nil then
        if api.Set then api.Set(n) end
    else
        if default ~= nil and api.Set then api.Set(default) end
    end

    do
        local prev = api.OnChange
        api.OnChange = function(v)
            SetConfig(key, v)
            if type(prev) == "function" then prev(v) end
        end
    end
end

local function BindDropDownToConfig(dropdownFrame, key, defaultIndex)
    if not dropdownFrame then return end
    local api = DropdownAPI[dropdownFrame]
    if not api then return end

    local saved = GetConfig(key, nil)
    local selectedIndex
    if type(saved) == "number" then
        selectedIndex = saved
    elseif type(saved) == "string" then
        selectedIndex = api.FindIndexByValue and api.FindIndexByValue(saved)
    else
        selectedIndex = defaultIndex
    end
    if selectedIndex and api.Set then
        api.Set(selectedIndex)
    end

    do
        local prev = api.OnSelect
        api.OnSelect = function(index, value, on)
            if type(value) == "string" then
                SetConfig(key, value)
            else
                SetConfig(key, index)
            end
            if type(prev) == "function" then pcall(prev, index, value, on) end
        end
    end
end
--------------------------------------------------------------------------
local function BindColorPickerToConfig(pickerFrame, key, defaultColor)
    if not pickerFrame then return end
    local api = ColorPickerAPI[pickerFrame]
    if not api then return end

    local saved = GetConfig and GetConfig(key, nil)
    local initColor = nil
    if typeof(saved) == "Color3" then
        initColor = saved
    elseif type(saved) == "table" and saved.r and saved.g and saved.b then
        initColor = Color3.new(saved.r, saved.g, saved.b)
    elseif defaultColor and typeof(defaultColor) == "Color3" then
        initColor = defaultColor
    end
    if initColor and api.Set then api.Set(initColor) end

    do
        local prev = api.OnChange
        api.OnChange = function(col)
            if col and typeof(col) == "Color3" and SetConfig then
                SetConfig(key, { r = col.R, g = col.G, b = col.B })
            end
            if prev then prev(col) end
        end
    end
end


-- ** Unsupported game check starts here ** --
local function showUnsupportedPopup()
    local warn = GetConfig("settings.warnIfUnsupportedGame", false)

    local ALLOWED_PLACE_IDS = {17625359962, 17625359963}
    local function isPlaceAllowed()
        for _, id in ipairs(ALLOWED_PLACE_IDS) do
            if game.PlaceId == id then return true end
        end
        return false
    end

    local allowed = isPlaceAllowed()

    if not warn or allowed then return end

    local t = THEMES[GetConfig("settings.theme", "Your Desire")] or COLORS

    local sg = Instance.new("ScreenGui")
    sg.Name = "Rivals_Unsupported"
    sg.ResetOnSpawn = false
    local okParent = pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if not okParent and Players.LocalPlayer then sg.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(2,0,2,0)
    overlay.Position = UDim2.new(-0.5,0,-0.5,0)
    overlay.BackgroundColor3 = Color3.new(0,0,0)
    overlay.BackgroundTransparency = 0.45
    overlay.ZIndex = 10000
    overlay.Parent = sg

    local pop = Instance.new("Frame")
    pop.Size = UDim2.new(0,420,0,160)
    pop.Position = UDim2.new(0.5,0,0.5,0)
    pop.AnchorPoint = Vector2.new(0.5,0.5)
    pop.BackgroundColor3 = t.panel
    pop.BorderSizePixel = 0
    pop.ZIndex = 10001
    pop.Parent = sg
    local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0,10) pc.Parent = pop
    local stroke = Instance.new("UIStroke") stroke.Color = t.divider stroke.Thickness = 1 stroke.Parent = pop


    local header = Instance.new("Frame") header.Size = UDim2.new(1,0,0,40) header.Position = UDim2.new(0,0,0,0) header.BackgroundColor3 = t.bg header.ZIndex = pop.ZIndex + 1 header.Parent = pop
    RegisterThemed(header)
    local icon = Instance.new("TextLabel") icon.Size = UDim2.new(0,36,1,0) icon.Position = UDim2.new(0,10,0,0) icon.BackgroundTransparency = 1 icon.Font = Enum.Font.GothamBold icon.TextSize = 20 icon.TextColor3 = t.accent icon.Text = "⚠" icon.TextXAlignment = Enum.TextXAlignment.Center icon.ZIndex = header.ZIndex + 1 icon.Parent = header
    RegisterThemed(icon)
    local title = Instance.new("TextLabel") title.Size = UDim2.new(1,-56,1,0) title.Position = UDim2.new(0,56,0,0) title.BackgroundTransparency = 1 title.Font = Enum.Font.GothamBold title.TextSize = 16 title.TextColor3 = t.text title.Text = "Script Run Check" title.TextXAlignment = Enum.TextXAlignment.Left title.ZIndex = header.ZIndex + 1 title.Parent = header
    RegisterThemed(title)

    local msg = Instance.new("TextLabel") msg.Size = UDim2.new(1,-24,0,72) msg.Position = UDim2.new(0,12,0,48) msg.BackgroundTransparency = 1 msg.Font = Enum.Font.Gotham msg.TextSize = 16 msg.TextColor3 = t.textDim msg.Text = "Are you sure you want to run the script?" msg.TextWrapped = true msg.TextXAlignment = Enum.TextXAlignment.Center msg.ZIndex = pop.ZIndex + 1 msg.Parent = pop
    RegisterThemed(msg)

    local btnNo = Instance.new("TextButton") btnNo.Size = UDim2.new(0.44,-8,0,40) btnNo.Position = UDim2.new(0,12,1,-52) btnNo.BackgroundColor3 = t.bg btnNo.Font = Enum.Font.GothamBold btnNo.TextSize = 16 btnNo.TextColor3 = t.text btnNo.Text = "No.." btnNo.ZIndex = pop.ZIndex + 1 btnNo.Parent = pop local noCorner = Instance.new("UICorner") noCorner.CornerRadius = UDim.new(0,8) noCorner.Parent = btnNo local noStroke = Instance.new("UIStroke") noStroke.Color = t.divider noStroke.Thickness = 1 noStroke.Parent = btnNo
    local btnYes = Instance.new("TextButton") btnYes.Size = UDim2.new(0.44,-8,0,40) btnYes.Position = UDim2.new(1,-12,1,-52) btnYes.AnchorPoint = Vector2.new(1,0) btnYes.BackgroundColor3 = t.accent btnYes.Font = Enum.Font.GothamBold btnYes.TextSize = 16 btnYes.TextColor3 = t.white btnYes.Text = "Yes!" btnYes.ZIndex = pop.ZIndex + 1 btnYes.Parent = pop local yesCorner = Instance.new("UICorner") yesCorner.CornerRadius = UDim.new(0,8) yesCorner.Parent = btnYes

    RegisterThemed(btnNo, function() pcall(function() btnNo.BackgroundColor3 = t.bg; btnNo.TextColor3 = t.text; if noStroke then noStroke.Color = t.divider end end) end)
    RegisterThemed(btnYes, function() pcall(function() btnYes.BackgroundColor3 = t.accent; btnYes.TextColor3 = t.white end) end)

    RegisterThemed(pop, function()
        pcall(function()
            pop.BackgroundColor3 = t.panel
            stroke.Color = t.divider
            if header and header:IsA("GuiObject") then header.BackgroundColor3 = t.bg end
            if icon and icon:IsA("TextLabel") then icon.TextColor3 = t.accent end
            if title and title:IsA("TextLabel") then title.TextColor3 = t.text end
            if msg and msg:IsA("TextLabel") then msg.TextColor3 = t.textDim end
            if btnNo and btnNo:IsA("TextButton") then btnNo.BackgroundColor3 = t.bg; btnNo.TextColor3 = t.text end
            if noStroke then noStroke.Color = t.divider end
            if btnYes and btnYes:IsA("TextButton") then btnYes.BackgroundColor3 = t.accent; btnYes.TextColor3 = t.white end
        end)
    end)

    RefreshRegisteredThemed()

    local choice
    btnNo.MouseButton1Click:Connect(function() choice = false end)
    btnYes.MouseButton1Click:Connect(function() choice = true end)

    while choice == nil do wait() end
    if choice == false then
        if sg and sg.Parent then sg:Destroy() end
        return false
    else
        if sg and sg.Parent then sg:Destroy() end
        return true
    end
end

-- ** Unsupported game check ends here **

if showUnsupportedPopup() == false then return end

--------------------------------------------------------------------------

-- ** Build UI
local root = Instance.new("Frame")
local bannerHeight = 28
local TOPBAR_SPACING = 17
root.Size = UDim2.new(0, 760, 0, 520 + bannerHeight + TOPBAR_SPACING)
root.Position = UDim2.new(0.5, -380, 0.5, -260 - (bannerHeight/2) - (TOPBAR_SPACING/2))
root.AnchorPoint = Vector2.new(0.0,0.0)
root.BackgroundColor3 = COLORS.bg
root.Parent = gui
local rootCorner = Instance.new("UICorner") rootCorner.Parent = root

RegisterThemed(root)

    local tabsBar = Instance.new("Frame")
    tabsBar.Size = UDim2.new(0, 160, 1, -(bannerHeight + TOPBAR_SPACING))
    tabsBar.Position = UDim2.new(0, 0, 0, bannerHeight + TOPBAR_SPACING)
    tabsBar.BackgroundColor3 = COLORS.panel
tabsBar.Parent = root
    addDropShadow(root, 10, 10, 0.72)
    addDropShadow(tabsBar, 6, 6, 0.78)
local tabsBarCorner = Instance.new("UICorner") tabsBarCorner.CornerRadius = UDim.new(0, 6) tabsBarCorner.Parent = tabsBar
local tabsBarLayout = Instance.new("UIListLayout") tabsBarLayout.Parent = tabsBar
tabsBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabsBarLayout.Padding = UDim.new(0, 6)
local tabsBarPad = Instance.new("UIPadding") tabsBarPad.Parent = tabsBar
tabsBarPad.PaddingTop = UDim.new(0, 8)
tabsBarPad.PaddingLeft = UDim.new(0, 6)
tabsBarPad.PaddingRight = UDim.new(0, 6)
RegisterThemed(tabsBar)

------------ Break for Dragable ------------
tabsBar.Active = true
do
    local dragging = false
    local dragStart, startPos
    tabsBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            -- ** dragable
            local overGui = false
            pcall(function()
                local objs = UserInputService:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
                for _, o in ipairs(objs or {}) do
                    if o and (o:IsA("TextButton") or o:IsA("ImageButton") or o:IsA("TextBox")) then
                        overGui = true
                        break
                    end
                end
            end)
            if overGui then return end
            dragging = true
            dragStart = input.Position
            startPos = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and dragStart and startPos then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

------------ Continue ------------

local pages = Instance.new("ScrollingFrame")
pages.Name = "Pages"
    pages.Size = UDim2.new(1, -160, 1, -(bannerHeight + TOPBAR_SPACING))
    pages.Position = UDim2.new(0, 160, 0, bannerHeight + math.floor(TOPBAR_SPACING/3))
pages.BackgroundTransparency = 1
pages.ScrollBarThickness = 10
pages.AutomaticCanvasSize = Enum.AutomaticSize.Y
pages.CanvasSize = UDim2.new(0, 0, 0, 0)
pages.ClipsDescendants = true
pages.Parent = root
RegisterThemed(pages)

-- top banner label
local banner = Instance.new("TextLabel")
banner.Name = "Banner"
banner.Size = UDim2.new(1, 0, 0, bannerHeight)
banner.Position = UDim2.new(0, 0, 0, 0)
banner.BackgroundTransparency = 1
banner.Font = Enum.Font.GothamBold
banner.TextSize = 14
banner.TextColor3 = COLORS.textDim
banner.Text = "Your Desires - Built By Primesto.fx"
banner.TextXAlignment = Enum.TextXAlignment.Center
banner.TextYAlignment = Enum.TextYAlignment.Center
banner.ZIndex = 60
banner.Parent = root
RegisterThemed(banner)

-------------------------------------------------------------

local topDivider = Instance.new("Frame")
topDivider.Name = "TopDivider"
topDivider.Size = UDim2.new(1, 0, 0, 1)
topDivider.Position = UDim2.new(0, 0, 0, bannerHeight + math.floor(TOPBAR_SPACING / 2))
topDivider.AnchorPoint = Vector2.new(0, 0)
topDivider.BackgroundColor3 = COLORS.divider or (COLORS.panel or COLORS.bg)
topDivider.BorderSizePixel = 0
topDivider.ZIndex = banner.ZIndex - 1
topDivider.Parent = root
RegisterThemed(topDivider, function()
    pcall(function() topDivider.BackgroundColor3 = COLORS.divider or (COLORS.panel or COLORS.bg) end)
end)

-------------------------------------------------------------

local helpBtn = Instance.new("TextButton")
helpBtn.Name = "HelpButton"
helpBtn.Size = UDim2.new(0, 72, 0, 28)
helpBtn.AnchorPoint = Vector2.new(0, 0)
helpBtn.Position = UDim2.new(0, 4, 0, 6)  
helpBtn.BackgroundColor3 = COLORS.panel
helpBtn.TextColor3 = COLORS.text
helpBtn.Font = Enum.Font.GothamBold
helpBtn.TextSize = 14
helpBtn.Text = "Help"
helpBtn.AutoButtonColor = false
helpBtn.ZIndex = banner.ZIndex + 1
local hbCorner = Instance.new("UICorner") hbCorner.CornerRadius = UDim.new(0,6) hbCorner.Parent = helpBtn
helpBtn.Parent = root
RegisterThemed(helpBtn)

-------------------------------------------------------------

    local tabsUnderlay = Instance.new("Frame")
    tabsUnderlay.Name = "TabsUnderlay"
    tabsUnderlay.Size = UDim2.new(0, 160, 1, -(bannerHeight + TOPBAR_SPACING))
    tabsUnderlay.Position = UDim2.new(0, 0, 0, bannerHeight + TOPBAR_SPACING)
    tabsUnderlay.BackgroundColor3 = COLORS.panel
tabsUnderlay.Parent = root
local tabsUnderCorner = Instance.new("UICorner") tabsUnderCorner.CornerRadius = UDim.new(0,4) tabsUnderCorner.Parent = tabsUnderlay
tabsUnderlay.ZIndex = 1
tabsBar.ZIndex = 2

RegisterThemed(tabsUnderlay)


---------------------------------------------------------------------------

-- ** close / unload UI
local function showUnloadConfirm()
    if root:FindFirstChild("UnloadConfirm") then return end
    local overlay = Instance.new("Frame")
    overlay.Name = "UnloadOverlay"
    overlay.Size = UDim2.new(2, 0, 2, 0)
    overlay.Position = UDim2.new(-0.5, 0, -0.5, 0)
    overlay.BackgroundColor3 = Color3.new(0,0,0)
    overlay.BackgroundTransparency = 0.45
    overlay.ZIndex = 10000
    overlay.Parent = gui

    local pop = Instance.new("Frame")
    pop.Name = "UnloadConfirm"
    pop.Size = UDim2.new(0, 380, 0, 152)
    pop.Position = UDim2.new(0.5, 0, 0.5, 0)
    pop.AnchorPoint = Vector2.new(0.5, 0.5)
    pop.BackgroundColor3 = COLORS.panel
    pop.BorderSizePixel = 0
    pop.ZIndex = 10001
    pop.Parent = gui
    local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0,10) pc.Parent = pop
    local stroke = Instance.new("UIStroke") stroke.Color = COLORS.divider; stroke.Thickness = 1; stroke.Parent = pop

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.Position = UDim2.new(0, 0, 0, 0)
    header.BackgroundColor3 = COLORS.bg
    header.ZIndex = pop.ZIndex + 1
    header.Parent = pop
    local hCorner = Instance.new("UICorner") hCorner.CornerRadius = UDim.new(0,8) hCorner.Parent = header

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 36, 1, 0)
    icon.Position = UDim2.new(0, 10, 0, 0)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 20
    icon.TextColor3 = COLORS.accent
    icon.Text = "⚠"
    icon.TextXAlignment = Enum.TextXAlignment.Center
    icon.ZIndex = header.ZIndex + 1
    icon.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -56, 1, 0)
    title.Position = UDim2.new(0, 56, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextColor3 = COLORS.text
    title.Text = "Confirm Unload"
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = header.ZIndex + 1
    title.Parent = header

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -24, 0, 72)
    msg.Position = UDim2.new(0,12,0,48)
    msg.BackgroundTransparency = 1
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 16
    msg.TextColor3 = COLORS.textDim
    msg.Text = "Are you sure you want to unload the script?"
    msg.TextWrapped = true
    msg.TextXAlignment = Enum.TextXAlignment.Center
    msg.ZIndex = pop.ZIndex + 1
    msg.Parent = pop

    local btnNo = Instance.new("TextButton")
    btnNo.Size = UDim2.new(0.44, -8, 0, 40)
    btnNo.Position = UDim2.new(0, 12, 1, -52)
    btnNo.BackgroundColor3 = COLORS.bg
    btnNo.Font = Enum.Font.GothamBold
    btnNo.TextSize = 16
    btnNo.TextColor3 = COLORS.text
    btnNo.Text = "Cancel"
    btnNo.ZIndex = pop.ZIndex + 1
    btnNo.Parent = pop
    local noCorner = Instance.new("UICorner") noCorner.CornerRadius = UDim.new(0,8) noCorner.Parent = btnNo
    local noStroke = Instance.new("UIStroke") noStroke.Color = COLORS.divider; noStroke.Thickness = 1; noStroke.Parent = btnNo
    btnNo.MouseEnter:Connect(function() TweenService:Create(btnNo, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.panelAlt}):Play() end)
    btnNo.MouseLeave:Connect(function() TweenService:Create(btnNo, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.panel}):Play() end)

    local btnYes = Instance.new("TextButton")
    btnYes.Size = UDim2.new(0.44, -8, 0, 40)
    btnYes.Position = UDim2.new(1, -12, 1, -52)
    btnYes.AnchorPoint = Vector2.new(1, 0)
    btnYes.BackgroundColor3 = COLORS.accent
    btnYes.Font = Enum.Font.GothamBold
    btnYes.TextSize = 16
    btnYes.TextColor3 = COLORS.white
    btnYes.Text = "Unload"
    btnYes.ZIndex = pop.ZIndex + 1
    btnYes.Parent = pop
    local yesCorner = Instance.new("UICorner") yesCorner.CornerRadius = UDim.new(0,8) yesCorner.Parent = btnYes
    btnYes.MouseEnter:Connect(function() TweenService:Create(btnYes, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.accentHover}):Play() end)
    btnYes.MouseLeave:Connect(function() TweenService:Create(btnYes, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.accent}):Play() end)

    btnNo.MouseButton1Click:Connect(function()
        if overlay and overlay.Parent then overlay:Destroy() end
        pop:Destroy()
    end)

    btnYes.MouseButton1Click:Connect(function()
        if overlay and overlay.Parent then overlay:Destroy() end

        -------------------- Break for Unload --------------------
        if type(UI.RunUnload) == "function" then
            UI.RunUnload()
        end
    end)
end

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0, 6)
closeBtn.AnchorPoint = Vector2.new(0,0)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.Text = "X"
closeBtn.TextColor3 = COLORS.close
closeBtn.Parent = root
closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = COLORS.closeHover end)
closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = COLORS.close end)
closeBtn.MouseButton1Click:Connect(function()
    showUnloadConfirm()
end)
RegisterThemed(closeBtn)

---------------------------------------------------------------------------

-- ** Lovely welcome back messages ** --

do
    local KEY = "meta.lastRun"
    local last = GetConfig(KEY, nil)
    local now = DateTime.now()

    if last ~= nil then
        local ok, lastNum = pcall(function() return tonumber(last) end)
        if ok and lastNum then
            local diffMs = now.UnixTimestampMillis - lastNum
            local secs = diffMs / 1000

            local messages = {
    -- very long absence 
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

    -- weeks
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

    -- days to hours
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

    -- short absence
    { time = 40 * 60,            text = "That felt longer than it should’ve." },
    { time = 30 * 60,            text = "I noticed you were gone for a bit." },
    { time = 20 * 60,            text = "You were gone for a bit… I noticed." },
    { time = 10 * 60,            text = "Welcome back, Darling!" },
}


            local message = nil

            for _, entry in ipairs(messages) do
                if secs > entry.time then
                    message = entry.text
                    break
                end
            end


            if message then
                local okNotif, res = pcall(function() return makeNotification(message, 5) end)
                if not okNotif or not res then
                    pcall(function()
                        if gui and gui.Parent then
                            local sg = gui
                            local holder = Instance.new("Frame")
                            holder.Name = "Rivals_WelcomeHolder"
                            holder.Size = UDim2.new(1,0,0,80)
                            holder.Position = UDim2.new(0,0,0.02,0)
                            holder.BackgroundTransparency = 1
                            holder.ZIndex = 100000
                            holder.Parent = sg

                            local label = Instance.new("TextLabel")
                            label.Size = UDim2.new(0.9,0,1,0)
                            label.Position = UDim2.new(0.05,0,0,0)
                            label.AnchorPoint = Vector2.new(0,0)
                            label.BackgroundColor3 = COLORS.accent
                            label.TextColor3 = COLORS.white
                            label.Font = Enum.Font.GothamBold
                            label.TextSize = 20
                            label.Text = message
                            label.TextWrapped = true
                            label.TextYAlignment = Enum.TextYAlignment.Center
                            label.ZIndex = holder.ZIndex + 1
                            label.Parent = holder

                            local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0,8) corner.Parent = label
                            delay(5, function()
                                pcall(function() holder:Destroy() end)
                            end)
                        end
                    end)
                end
            end
        end
    end

    pcall(function() SetConfig(KEY, tostring(now.UnixTimestampMillis)) end)
end

------------------------------------------------------------------------

-- ** tab selection
local function selectTab(button, page)
    local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    for _,c in ipairs(tabsBar:GetChildren()) do
        if c:IsA("TextButton") then
            pcall(function()
                local targetPos = UDim2.new(c.Position.X.Scale, c.Position.X.Offset, 0, 6)
                c:SetAttribute("TabActive", false)
                TweenService:Create(c, tweenInfo, {TextColor3 = COLORS.textDim, Position = targetPos, BackgroundColor3 = COLORS.panel}):Play()
                local ind = c:FindFirstChild("ActiveIndicator")
                if ind then TweenService:Create(ind, tweenInfo, {BackgroundTransparency = 1}):Play() end
            end)
        end
    end
    for _,p in ipairs(pages:GetChildren()) do
        if p:IsA("Frame") then p.Visible = false end
    end
    -- ** Active visual
    pcall(function()
        button:SetAttribute("TabActive", true)
        local tgtPos = UDim2.new(button.Position.X.Scale, button.Position.X.Offset, 0, -4)
        TweenService:Create(button, tweenInfo, {TextColor3 = COLORS.white, Position = tgtPos, BackgroundColor3 = COLORS.accent}):Play()
        local ind = button:FindFirstChild("ActiveIndicator")
        if ind then TweenService:Create(ind, tweenInfo, {BackgroundTransparency = 0}):Play() end
    end)
    page.Visible = true
    -- trigger any registered tab warning for this page
    local h = TAB_WARNING_HANDLERS[page]
    if type(h) == "function" then h() end
end


-- ** All Tabs **

-- Visuals Tab
local visualTab = makeTab("Visuals", tabsBar, pages, selectTab, { Left = "General", Right = "Advanced" })
visualTab.page.Parent = pages

-- ** Combat Tab
local combatTab = makeTab("Combat", tabsBar, pages, selectTab, { Left = "General", Right = "Advanced" })
combatTab.page.Parent = pages

-- ** Rage tab
local rageTab = makeTab("Rage", tabsBar, pages, selectTab, { Left = "General", Right = "Advanced" }, "Did you know that using rage cheats puts u at a higher risk of getting banned? im not gonna gaf if u get banned yk right")
rageTab.page.Parent = pages

-- Settings Tab
local settingsTab = makeTab("Settings", tabsBar, pages, selectTab, { Left = "General", Right = "Advanced" })
settingsTab.page.Parent = pages

-- Customization Tab
local customizationTab = makeTab("Customization", tabsBar, pages, selectTab, { Left = "General", Right = "Advanced" })
customizationTab.page.Parent = pages



-------------------- Break for Tab Selection --------------------


-- ** Select first tab by default
pcall(function()
    if FIRST_TAB and FIRST_TAB.button and FIRST_TAB.page then
        selectTab(FIRST_TAB.button, FIRST_TAB.page)
    end
end)


-------------------------------------------------------------------------

-- ** Visuals Tab Stuff 
local playerChamsToggle, playerChamsColorPicker, glowChamsToggle, glowIntensitySlider, playerHealthToggle, showHealthKeybind, espBoxesToggle, espBoxesColorPicker
local playerStuffGroup = makeCollapsibleGroup(visualTab.LeftCol, "Player Visuals", false, function (parent)
    playerChamsToggle = makeToggle(parent, "Players Chams")
    playerChamsColorPicker = makeColorPicker(parent, "Players Chams Color", initColor)
    glowChamsToggle = makeToggle(parent, "Glow Chams", "Does what player chams does but with a glow effect.")
    glowIntensitySlider = makeSlider(parent, "Glow Intensity", 0, 100, initialIntensity)
    playerHealthToggle = makeToggle(parent, "Player Health", "Show health for players in the game.")
    showHealthKeybind = makeKeyBindButton(parent, "Show Health Keybind", Enum.KeyCode.P)
    espBoxesToggle = makeToggle(parent, "ESP Boxes")
    espBoxesColorPicker = makeColorPicker(parent, "ESP Boxes Color", initColor)
end)

local hideSmokeToggle = makeToggle(visualTab.RightCol, "Hide Smoke", "Removes smoke visuals from your screen.")
local hideFlashbangToggle = makeToggle(visualTab.RightCol, "Hide Flashbang", "Removes flashbang visuals from your screen.")

local showEnemyWeaponsToggle = makeToggle(visualTab.RightCol, "Show Enemy Weapons", "Shows the weapons of enemies on your screen even.")


------------- Continue -------------

-- ** Save Visuals to Config **
BindToggleToConfig(playerChamsToggle, "visuals.playerChams", true)
BindToggleToConfig(glowChamsToggle, "visuals.glowChams", false)
BindToggleToConfig(playerHealthToggle, "visuals.playerHealth", false)
BindToggleToConfig(espBoxesToggle, "visuals.espBoxes", false)
BindToggleToConfig(showEnemyWeaponsToggle, "visuals.showEnemyWeapons", false)
BindColorPickerToConfig(playerChamsColorPicker, "visuals.playerChamsColor", initColor)
BindColorPickerToConfig(espBoxesColorPicker, "visuals.espBoxesColor", initColor)
BindToggleToConfig(hideSmokeToggle, "visuals.hideSmoke", false)
BindToggleToConfig(hideFlashbangToggle, "visuals.hideFlashbang", false)


---------------------------------------------------------------------------

-- ** Settings Tab Stuff

local showGuiOnLoadToggle = makeToggle(settingsTab.LeftCol, "Show GUI On Load")
local closeOpenGuiKeybind = makeKeyBindButton(settingsTab.LeftCol, "Close/Open GUI", Enum.KeyCode.Insert)
local warnIfUnsupportedGameToggle = makeToggle(settingsTab.RightCol, "Warn when executing")
local showNotificationsToggle = makeToggle(settingsTab.RightCol, "Enable Notifications")

local debugModeToggle, debugConfigToggle, showFpsToggle
local developerGroup = makeCollapsibleGroup(settingsTab.RightCol, "Developer Options", false, function(parent)
    debugModeToggle = makeToggle(parent, "Generic Debug")
    debugConfigToggle = makeToggle(parent, "Debug Config")
    showFpsToggle = makeToggle(parent, "Show FPS Counter", "Shows current FPS in the corner of the screen.")
end)


-- ** Save Settings to Config **
BindToggleToConfig(showGuiOnLoadToggle, "settings.showGuiOnLoad", true)
BindToggleToConfig(warnIfUnsupportedGameToggle, "settings.warnIfUnsupportedGame", true)
BindToggleToConfig(showNotificationsToggle, "settings.enableNotifications", true)
BindToggleToConfig(debugModeToggle, "settings.debugMode", false)
BindToggleToConfig(debugConfigToggle, "settings.debugConfig", false)
BindToggleToConfig(showFpsToggle, "settings.showFps", false)

---------------------------------------------------------------------------

-- ** Combat Tab Stuff

local initialSmoothing = GetConfig("combat.aimbotSmoothing", 1) or 1
local initialAimbotFOV = GetConfig("combat.aimbotFOV", 700) or 700
local initialZone = GetConfig("combat.aimbotTargetZone", 1) or 1500
local aimbotToggle, enableAimbotKeybind, useAimbotSmoothingToggle, smoothingSlider, aimbotFOVSlider, aimnbotTargetZoneToggle, aimbotTargetZoneSlider, aimLockKeybind, aimPredictionToggle, persistentAimbotToggle, targetBehindWallsToggle, drawFovCircleToggle

-- Aimbot: General settings
local aimbotGroup = makeCollapsibleGroup(combatTab.LeftCol, "Aimbot — General", false, function(parent)
    aimbotToggle = makeToggle(parent, "Aimbot")
    enableAimbotKeybind = makeKeyBindButton(parent, "Enable Aimbot", Enum.KeyCode.V)
    aimLockKeybind = makeKeyBindButton(parent, "Aim Lock Keybind", Enum.KeyCode.Q)
    persistentAimbotToggle = makeToggle(parent, "Persistent Aimbot", "Doesn't let the enemy escape ur fov once locked onto them even if they get out of FOV")
end)

-- Aimbot: Behavior / Smoothing
local aimbotBehaviorGroup = makeCollapsibleGroup(combatTab.LeftCol, "Aimbot — Behavior", false, function(parent)
    useAimbotSmoothingToggle = makeToggle(parent, "Use Aimbot Smoothing")
    smoothingSlider = makeSlider(parent, "Aimbot Smooth", 1, 100, initialSmoothing)
    aimPredictionToggle = makeToggle(parent, "Aimbot Prediction", "Tries to predict enemy movement, mostly for long ranged weapons.")
end)

-- Aimbot: FOV / Zone
local aimbotFOVGroup = makeCollapsibleGroup(combatTab.LeftCol, "Aimbot — Zone", false, function(parent)
    aimbotFOVSlider = makeSlider(parent, "Aimbot FOV", 1, 1000, initialAimbotFOV)
    drawFovCircleToggle = makeToggle(parent, "Draw FOV Circle")
    aimnbotTargetZoneToggle = makeToggle(parent, "Use Target Zone", "Distance based aimbot check to ignore ppl who r far away, depending on target zone")
    aimbotTargetZoneSlider = makeSlider(parent, "Aimbot Target Zone", 1, 900, initialZone)
    targetBehindWallsToggle = makeToggle(parent, "Target Behind Walls", "Allows the aimbot to target enemies behind walls.")
end)

-- Other combat toggles
local teamCheckToggle = makeToggle(combatTab.LeftCol, "Team Check")
local sixthSenseToggle = makeToggle(combatTab.RightCol, "Sixth Sense", "Tells u where traps are and if the enemy is holding a katana.")

local autoShootToggle = makeToggle(combatTab.LeftCol, "Auto-Shoot", "Shoots automatically when an enemy is in your crosshair.")
local enableAutoShootKeybind = makeKeyBindButton(combatTab.RightCol, "Auto-Shoot Keybind", Enum.KeyCode.Y)

-- ** Save Combat to Config **
BindToggleToConfig(aimbotToggle, "combat.aimbot", false)
BindToggleToConfig(useAimbotSmoothingToggle, "combat.useAimbotSmoothing", false)
BindToggleToConfig(drawFovCircleToggle, "combat.drawFovCircle", false)
BindToggleToConfig(targetBehindWallsToggle, "combat.targetBehindWalls", false)
BindToggleToConfig(teamCheckToggle, "combat.teamCheck", true)
BindToggleToConfig(sixthSenseToggle, "combat.sixthSense", false)
BindToggleToConfig(aimPredictionToggle, "combat.aimPrediction", false)
BindToggleToConfig(persistentAimbotToggle, "combat.persistentAimbot", false)
BindToggleToConfig(autoShootToggle, "combat.autoShoot", false)
BindToggleToConfig(aimnbotTargetZoneToggle, "combat.aimbotTargetZoneEnabled", false)

-------------------------------------------------------------------------

-- Rage Tab Stuff
local noclipToggle, noclipKeybind
local noclipGroup = makeCollapsibleGroup(rageTab.LeftCol, "Noclip Stuff", false, function(parent)
    noclipToggle = makeToggle(parent, "Noclip", "Allows you to walk through walls and objects.")
    noclipKeybind = makeKeyBindButton(parent, "Noclip Keybind", Enum.KeyCode.N)
end)

local stickToToggle, stickToKeybind, useStickSmoothingToggle, smoothStickingSlider, stickbBeneathPlayerToggle
local stickGroup = makeCollapsibleGroup(rageTab.RightCol, "Sticky Players", false, function(parent)
    stickToToggle = makeToggle(parent, "Stick to Target", "Makes you stick to the nearest target behind them")
    stickToKeybind = makeKeyBindButton(parent, "Stick to Target Keybind", Enum.KeyCode.I)
    useStickSmoothingToggle = makeToggle(parent, "Use Smooth Sticking", "Smoothly moves you towards the target instead of teleporting.")
    smoothStickingSlider = makeSlider(parent, "Smooth Sticking", 0, 100, initialIntensity)
    stickbBeneathPlayerToggle = makeToggle(parent, "Stick Beneath Player", "Stick to a player but beneath them, inside the ground.")
end)

-- Fly Group
local flyToggle, flyKeybind, flySpeedSlider
local flyGroup = makeCollapsibleGroup(rageTab.LeftCol, "Fly Stuff", false, function(parent)
     flyToggle = makeToggle(parent, "Fly", "Let's u fly around. SHIFT TO FLY DOWN AND SPACE TO FLY UP")
     flyKeybind = makeKeyBindButton(parent, "Fly Keybind", Enum.KeyCode.N)
     flySpeedSlider = makeSlider(parent, "Fly Speed", 0, 400, initialSpeed)
end)
     
--[[
local goToVoidToggle, goToVoidKeybind
local voidGroup = makeCollapsibleGroup(rageTab.RightCol, "Void Stuff", false, function(parent)
    goToVoidToggle = makeToggle(parent, "Go to Void", "Teleports you into the void")
    goToVoidKeybind = makeKeyBindButton(parent, "Go to Void Keybind", Enum.KeyCode.N)
end) ]]


-- ** Save Rage to Config **
BindToggleToConfig(noclipToggle, "rage.noclip", false)
BindKeybindToConfig(noclipKeybind, "rage.noclipKeybind", Enum.KeyCode.N)
BindToggleToConfig(stickToToggle, "rage.stickToTarget", false)
BindKeybindToConfig(stickToKeybind, "rage.stickToTargetKeybind", Enum.KeyCode.U)
BindToggleToConfig(useStickSmoothingToggle, "rage.useStickSmoothing", false)
BindSliderToConfig(smoothStickingSlider, "rage.smoothStickingIntensity", 20)
BindToggleToConfig(flyToggle, "rage.fly", false)
BindKeybindToConfig(flyKeybind, "rage.flyKeybind", Enum.KeyCode.N)
BindSliderToConfig(flySpeedSlider, "rage.flySpeed", 20)
BindToggleToConfig(stickbBeneathPlayerToggle, "rage.stickBeneathPlayer", false)
--[[BindToggleToConfig(goToVoidToggle, "rage.goToVoid", false) 
BindKeybindToConfig(goToVoidKeybind, "rage.goToVoidKeybind", Enum.KeyCode.N) ]]

---------------------------------------------------------------------------

-- ** Customization Tab Stuff

local themeDropDownList = makeDropDownList(customizationTab.LeftCol, "Theme", {"Your Desire","Gilded Crown","Blue Hour","Verdant Pulse","Crimson Dusk","Slate Steel"}, 1)
do
    local api = DropdownAPI[themeDropDownList]
    if api then
        api.OnSelect = function(idx, val)
            if type(val) == "string" then
                pcall(function() SetConfig("settings.theme", val) end)
                pcall(function() ApplyTheme(val) end)
            end
        end
        pcall(function()
            local saved = GetConfig("settings.theme", "Your Desire")
            if type(saved) == "string" then
                ApplyTheme(saved)
                for i, name in ipairs({"Your Desire","Gilded Crown","Blue Hour","Verdant Pulse","Crimson Dusk","Slate Steel"}) do
                    if name == saved then api.Set(i); break end
                end
            else
                ApplyTheme("Your Desire")
            end
        end)
    end
end

local deviceSpoodDropDownList = makeDropDownList(customizationTab.LeftCol, "Device Spoof", {"PC","Phone","Controller","VR"}, 1)
local modelsColorPicker = makeColorPicker(customizationTab.RightCol, "Models Color", initColor)
local useModelsColorToggle = makeToggle(customizationTab.RightCol, "Use Models Color", "Applies the color from the color picker to the models in the game.")
local lightningIntensitySlider = makeSlider(customizationTab.LeftCol, "Lightning Intensity", 1, 200, initialIntensity)
local useLightningIntensityToggle = makeToggle(customizationTab.LeftCol, "Use Lightning Intensity", "Applies the lightning intensity slider value to the game to make it brighter or darker.")
local skinsPersistToggle
local unlockSkinsToggle
local unlockWrapsToggle
local unlockCharmsToggle
local unlockFinishersToggle
local skinsGroup = makeCollapsibleGroup(customizationTab.LeftCol, "Skin Unlocker", false, function(parent)
    skinsPersistToggle = makeToggle(parent, "Skins Persist", "Saves locally equipped cosmetics and re-applies them on load.")
    unlockSkinsToggle = makeToggle(parent, "Unlock Skins", "Unlocks all weapon skins client-side.")
    unlockWrapsToggle = makeToggle(parent, "Unlock Wraps", "Unlocks all weapon wraps client-side.")
    unlockCharmsToggle = makeToggle(parent, "Unlock Charms", "Unlocks all weapon charms client-side.")
    unlockFinishersToggle = makeToggle(parent, "Unlock Finishers", "Unlocks all finishers client-side.")
end)


-- ** Save Customization to Config **
BindDropDownToConfig(deviceSpoodDropDownList, "customization.deviceSpoof", 1)
BindToggleToConfig(useModelsColorToggle, "customization.useModelsColor", false)
BindColorPickerToConfig(modelsColorPicker, "customization.modelsColor", initColor)
BindSliderToConfig(lightningIntensitySlider, "customization.lightningIntensity", 100)
BindToggleToConfig(useLightningIntensityToggle, "customization.useLightningIntensity", false)
BindToggleToConfig(skinsPersistToggle, "customization.skinsPersist", false)
BindToggleToConfig(unlockSkinsToggle, "customization.unlockSkins", false)
BindToggleToConfig(unlockWrapsToggle, "customization.unlockWraps", false)
BindToggleToConfig(unlockCharmsToggle, "customization.unlockCharms", false)
BindToggleToConfig(unlockFinishersToggle, "customization.unlockFinishers", false)

---------------------------------------------------------------------------

-- ** Public UI helpers
UI.ToggleAPI = ToggleAPI
UI.DropdownAPI = DropdownAPI
UI.KeybindAPI = KeybindAPI
UI.SliderAPI = SliderAPI
UI.ButtonAPI = ButtonAPI
UI.ColorPickerAPI = ColorPickerAPI
UI.COLORS = COLORS
UI.RegisterThemed = RegisterThemed
UI.makeNotification = makeNotification
UI.makeDebugLabel = makeDebugLabel
UI.makeToggle = makeToggle
UI.makeTab = makeTab
UI.makeDropDownList = makeDropDownList
UI.gui = gui
UI.root = root
UI.closeBtn = closeBtn
UI.helpBtn = helpBtn
UI.tabs = {
    Visuals = visualTab,
    Combat = combatTab,
    Rage = rageTab,
    Settings = settingsTab,
    Customization = customizationTab,
}
UI.RegisterUnload = nil
UI.RunUnload = nil
UI.Config = Config
UI.GetConfig = GetConfig
UI.SetConfig = SetConfig
UI.SaveConfig = SaveConfig
UI.BindToggleToConfig = BindToggleToConfig
UI.Notification = nil
UI.Controls = {
    playerChamsToggle = playerChamsToggle,
    playerChamsColorPicker = playerChamsColorPicker,
    glowChamsToggle = glowChamsToggle,
    glowIntensitySlider = glowIntensitySlider,
    playerHealthToggle = playerHealthToggle,
    showHealthKeybind = showHealthKeybind,
    espBoxesToggle = espBoxesToggle,
    espBoxesColorPicker = espBoxesColorPicker,
    hideSmokeToggle = hideSmokeToggle,
    hideFlashbangToggle = hideFlashbangToggle,
    showEnemyWeaponsToggle = showEnemyWeaponsToggle,
    showGuiOnLoadToggle = showGuiOnLoadToggle,
    closeOpenGuiKeybind = closeOpenGuiKeybind,
    debugModeToggle = debugModeToggle,
    aimbotToggle = aimbotToggle,
    enableAimbotKeybind = enableAimbotKeybind,
    useAimbotSmoothingToggle = useAimbotSmoothingToggle,
    smoothingSlider = smoothingSlider,
    aimbotFOVSlider = aimbotFOVSlider,
    aimnbotTargetZoneToggle = aimnbotTargetZoneToggle,
    aimbotTargetZoneSlider = aimbotTargetZoneSlider,
    aimLockKeybind = aimLockKeybind,
    aimPredictionToggle = aimPredictionToggle,
    persistentAimbotToggle = persistentAimbotToggle,
    targetBehindWallsToggle = targetBehindWallsToggle,
    drawFovCircleToggle = drawFovCircleToggle,
    teamCheckToggle = teamCheckToggle,
    sixthSenseToggle = sixthSenseToggle,
    autoShootToggle = autoShootToggle,
    enableAutoShootKeybind = enableAutoShootKeybind,
    initialZone = initialZone,
    noclipToggle = noclipToggle,
    noclipKeybind = noclipKeybind,
    stickToToggle = stickToToggle,
    stickToKeybind = stickToKeybind,
    useStickSmoothingToggle = useStickSmoothingToggle,
    smoothStickingSlider = smoothStickingSlider,
    stickbBeneathPlayerToggle = stickbBeneathPlayerToggle,
    flyToggle = flyToggle,
    flyKeybind = flyKeybind,
    flySpeedSlider = flySpeedSlider,
    goToVoidToggle = goToVoidToggle,
    goToVoidKeybind = goToVoidKeybind,
    deviceSpoodDropDownList = deviceSpoodDropDownList,
    modelsColorPicker = modelsColorPicker,
    useModelsColorToggle = useModelsColorToggle,
    lightningIntensitySlider = lightningIntensitySlider,
    useLightningIntensityToggle = useLightningIntensityToggle,
    skinsPersistToggle = skinsPersistToggle,
    unlockSkinsToggle = unlockSkinsToggle,
    unlockWrapsToggle = unlockWrapsToggle,
    unlockCharmsToggle = unlockCharmsToggle,
    unlockFinishersToggle = unlockFinishersToggle,
}

--  ** Notification API
NotificationAPI = {
    _permissions = {}, 
    Filter = function(inv) return GetConfig("settings.enableNotifications", true) end,
}

function NotificationAPI.CanCreate(invoker)
    if invoker == nil then
        if type(NotificationAPI.Filter) == "function" then
            local res = NotificationAPI.Filter(invoker)
            if res ~= nil then return not not res end
        end
        return true
    end
    local key = tostring(invoker)
    if NotificationAPI._permissions[key] ~= nil then
        return not not NotificationAPI._permissions[key]
    end
    if type(NotificationAPI.Filter) == "function" then
        local res = NotificationAPI.Filter(invoker)
        if res ~= nil then return not not res end
    end
    return true
end

function NotificationAPI.SetPermission(invokerKey, allowed)
    NotificationAPI._permissions[tostring(invokerKey)] = not not allowed
end

function NotificationAPI.RegisterFilter(fn)
    if type(fn) == "function" then NotificationAPI.Filter = fn end
end

UI.Notification = NotificationAPI

-------------- Break --------------------

local UnloadHandlers = {}
UIHelpers.isUnloading = false
local function RegisterUnload(fn)
    if type(fn) == "function" then
        table.insert(UnloadHandlers, fn)
    end
end

local function RunUnload()
    if UIHelpers.isUnloading then return end
    UIHelpers.isUnloading = true

    for _, fn in ipairs(UnloadHandlers) do
        local ok, err = pcall(fn)
        if not ok then
            warn("Unload handler failed: " .. tostring(err))
        end
    end

    local saved, saveError = SaveConfig()
    if not saved then
        warn("Config could not be saved during unload: " .. tostring(saveError))
    end

    if gui and gui.Parent then gui:Destroy() end

    local players = game:GetService("Players")
    local coreGui = game:GetService("CoreGui")
    local notificationRoot = coreGui:FindFirstChild("Rivals_Notifications")
    if notificationRoot then notificationRoot:Destroy() end

    local localPlayer = players.LocalPlayer
    local playerGui = localPlayer and localPlayer:FindFirstChild("PlayerGui")
    local playerNotificationRoot = playerGui and playerGui:FindFirstChild("Rivals_Notifications")
    if playerNotificationRoot then
        playerNotificationRoot:Destroy()
    end
end

UI.RegisterUnload = RegisterUnload
UI.RunUnload = RunUnload

do
    local CoreGui = game:GetService("CoreGui")
    local markersRoot = CoreGui:FindFirstChild("CommonUtils")
    if not markersRoot then
        markersRoot = Instance.new("Folder")
        markersRoot.Name = "CommonUtils"
        markersRoot.Archivable = false
        markersRoot.Parent = CoreGui
    end

    local myId = tostring(tick()) .. "-" .. tostring(math.random(1,999999))
    local myMarker = Instance.new("StringValue")
    myMarker.Name = "Instance_" .. myId
    myMarker.Value = myId
    myMarker.Parent = markersRoot
    myMarker:SetAttribute("OwnerId", myId)
    myMarker:SetAttribute("StartedAt", tick())

    local attrConn = nil
    if myMarker.GetAttributeChangedSignal then
        attrConn = myMarker:GetAttributeChangedSignal("Unload"):Connect(function()
            local v = myMarker:GetAttribute("Unload")
            if v then
                RunUnload()
            end
        end)
    end

    for _, child in ipairs(markersRoot:GetChildren()) do
        if child ~= myMarker then
            pcall(function()
                if child.SetAttribute then child:SetAttribute("Unload", true) end
            end)
            pcall(function() if child and child.Parent then child:Destroy() end end)
        end
    end

    RegisterUnload(function()
        pcall(function() if attrConn and attrConn.Disconnect then attrConn:Disconnect() end end)
        pcall(function() if myMarker and myMarker.Parent then myMarker:Destroy() end end)
    end)

    UI.Unload = RunUnload
end

--------------------------------------------------------------------------

return UI
