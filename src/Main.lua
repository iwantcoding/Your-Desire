-- ─────────────── ✦ Rivals - Your Desire (Main) ✦ ───────────────
local UI = ...
assert(type(UI) == "table", "[YourDesire/Main] Expected UI table from launcher")
local C = UI.Controls

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local ToggleAPI = UI.ToggleAPI
local SliderAPI = UI.SliderAPI
local KeybindAPI = UI.KeybindAPI
local ColorPickerAPI = UI.ColorPickerAPI
local RegisterUnload = UI.RegisterUnload
local RegisterThemed = UI.RegisterThemed
local makeNotification = UI.makeNotification
local makeDebugLabel = UI.makeDebugLabel
local GetConfig = UI.GetConfig
local SetConfig = UI.SetConfig
local BindToggleToConfig = UI.BindToggleToConfig
local COLORS = UI.COLORS
local Config = UI.Config
local gui, root = UI.gui, UI.root
local closeBtn, helpBtn = UI.closeBtn, UI.helpBtn

-- ** In-game weapons ** --

local ResolveWeaponName
local GetFighterEquippedWeapon
local GetWeaponInfo
do
    local itemLibrary, cosmeticLibrary, fighterController
    local lowerLookup

    local function ensureGameModules()
        if not itemLibrary or not cosmeticLibrary then
            pcall(function()
                local modules = ReplicatedStorage:FindFirstChild("Modules")
                if modules then
                    local il = modules:FindFirstChild("ItemLibrary")
                    local cl = modules:FindFirstChild("CosmeticLibrary")
                    if il and not itemLibrary then itemLibrary = require(il) end
                    if cl and not cosmeticLibrary then cosmeticLibrary = require(cl) end
                end
            end)
        end
        if not fighterController then
            pcall(function()
                local lp = Players.LocalPlayer
                local ps = lp and lp:FindFirstChild("PlayerScripts")
                local controllers = ps and ps:FindFirstChild("Controllers")
                local fc = controllers and controllers:FindFirstChild("FighterController")
                if fc then fighterController = require(fc) end
            end)
        end
    end

    local function getLowerLookup()
        if lowerLookup then return lowerLookup end
        ensureGameModules()
        if not itemLibrary or not cosmeticLibrary then return nil end

        local map = {}
        if type(itemLibrary.Items) == "table" then
            for itemName in pairs(itemLibrary.Items) do
                if type(itemName) == "string" then
                    map[string.lower(itemName)] = itemName
                end
            end
        end
        if type(cosmeticLibrary.Cosmetics) == "table" then
            for cosName, cosData in pairs(cosmeticLibrary.Cosmetics) do
                if type(cosName) == "string" and type(cosData) == "table" and cosData.Type == "Skin" and type(cosData.ItemName) == "string" then
                    map[string.lower(cosName)] = cosData.ItemName
                end
            end
        end
        lowerLookup = map
        return lowerLookup
    end

    ResolveWeaponName = function(rawName)
        if not rawName or type(rawName) ~= "string" then return rawName end
        ensureGameModules()

        if itemLibrary and type(itemLibrary.Items) == "table" and itemLibrary.Items[rawName] then
            return rawName
        end
        if cosmeticLibrary and type(cosmeticLibrary.Cosmetics) == "table" then
            local cos = cosmeticLibrary.Cosmetics[rawName]
            if type(cos) == "table" and type(cos.ItemName) == "string" then
                return cos.ItemName
            end
        end

        local map = getLowerLookup()
        if map then
            local resolved = map[string.lower(rawName)]
            if resolved then return resolved end
        end

        return rawName
    end

    GetFighterEquippedWeapon = function(player)
        if not player then return nil end
        ensureGameModules()
        if not fighterController or type(fighterController.GetFighter) ~= "function" then
            return nil
        end

        local ok, fighter = pcall(function()
            return fighterController:GetFighter(player)
        end)
        if not ok or not fighter then return nil end

        local eq = fighter.EquippedItem
        if type(eq) == "table" and type(eq.Name) == "string" then
            return eq.Name, eq.Skin
        end
        return nil
    end

    GetWeaponInfo = function(weaponName)
        if not weaponName or type(weaponName) ~= "string" then return nil end
        ensureGameModules()
        if itemLibrary and type(itemLibrary.Items) == "table" then
            return itemLibrary.Items[weaponName]
        end
        return nil
    end
end


--------------------------------------------------------------------------

-- ** Code Starts Here ** --

-- ** Team Check API Logic Starts Here **
local teammateCache = {}
local TeamCheck = {}
do
    local teamApi = TeamCheck
    teamApi.GetCache = function() return teammateCache end

    local function resolvePlayer(playerOrName)
        if not playerOrName then return nil end
        local Players = game:GetService("Players")
        if type(playerOrName) == "string" then
            return Players:FindFirstChild(playerOrName)
        end
        return playerOrName
    end

    teamApi.IsTeammate = function(playerOrName)
        local pl = resolvePlayer(playerOrName)
        if not pl then return false end
        local entry = teammateCache[pl]
        if entry and entry.isTeam ~= nil then return entry.isTeam end

        local ok, isTeam = pcall(function()
            local Players = game:GetService("Players")
            local localTeam = Players.LocalPlayer and Players.LocalPlayer:GetAttribute("TeamID")
            local teamId = pl:GetAttribute("TeamID")
            if localTeam ~= nil and teamId ~= nil then
                local res = (tostring(localTeam) == tostring(teamId))
                teammateCache[pl] = { teamId = teamId, isTeam = res }
                return res
            end
            if Players.LocalPlayer and Players.LocalPlayer.Team and pl.Team then
                local res = (Players.LocalPlayer.Team == pl.Team)
                teammateCache[pl] = { teamId = teamId, isTeam = res }
                return res
            end
            teammateCache[pl] = { teamId = teamId, isTeam = false }
            return false
        end)
        return ok and isTeam or false
    end

    teamApi.IsEnemy = function(playerOrName)
        local pl = resolvePlayer(playerOrName)
        if not pl then return false end
        local ok, isTeam = pcall(teamApi.IsTeammate, pl)
        if ok and type(isTeam) == "boolean" then return not isTeam end
        local Players = game:GetService("Players")
        local lp = Players.LocalPlayer
        if lp and lp.Team and pl.Team then
            return lp.Team ~= pl.Team
        end
        return false
    end

    teamApi.GetTeammates = function()
        local Players = game:GetService("Players")
        local t = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= Players.LocalPlayer and teamApi.IsTeammate(pl) then table.insert(t, pl) end
        end
        return t
    end

    teamApi.Invalidate = function(playerOrName)
        if not playerOrName then
            for k in pairs(teammateCache) do teammateCache[k] = nil end
            return
        end
        local pl = resolvePlayer(playerOrName)
        if pl then teammateCache[pl] = nil end
    end
end

-- ** Team Check API Logic Ends Here **

-------------------------------------------------------

-- ** Visual Tab Parts 

-- ** Player Chams Logic Starts Here **

do
    local chams = {} 
    local charConns = {}
    local playerAddedConn, playerRemovingConn

    local function createHighlightForCharacter(char)
        if not char or not char:IsA("Model") then return nil end
        local ok, h = pcall(function()
            local inst = Instance.new("Highlight")
            inst.Name = "Rivals_PlayerChams"
            inst.Adornee = char
            local fillColor = COLORS.accent
            do
                local coltbl = GetConfig("visuals.playerChamsColor", nil)
                if type(coltbl) == "table" and coltbl.r and coltbl.g and coltbl.b then
                    fillColor = Color3.new(coltbl.r, coltbl.g, coltbl.b)
                end
            end
            inst.FillColor = fillColor
            inst.OutlineColor = COLORS.panelDark
            inst.Parent = gui
            return inst
        end)
        if ok then return h end
        return nil
    end

    local function removeChamsFromPlayer(p)
        if charConns[p] then
            pcall(function() charConns[p]:Disconnect() end)
            charConns[p] = nil
        end
        if chams[p] then
            pcall(function() chams[p]:Destroy() end)
            chams[p] = nil
        end
    end

    local function addChamsToPlayer(p)
        if not p or p == Players.LocalPlayer then return end
        removeChamsFromPlayer(p)
        local char = p.Character
        if char then
            chams[p] = createHighlightForCharacter(char)
        end
        charConns[p] = p.CharacterAdded:Connect(function(c)
            pcall(function()
                if chams[p] then chams[p]:Destroy() end
                chams[p] = createHighlightForCharacter(c)
            end)
        end)
    end

    local function enableChams()
        for _, p in ipairs(Players:GetPlayers()) do
            pcall(function() addChamsToPlayer(p) end)
        end
        playerAddedConn = Players.PlayerAdded:Connect(function(p) pcall(function() addChamsToPlayer(p) end) end)
        playerRemovingConn = Players.PlayerRemoving:Connect(function(p) pcall(function() removeChamsFromPlayer(p) end) end)
    end

    local function disableChams()
        if playerAddedConn then playerAddedConn:Disconnect() playerAddedConn = nil end
        if playerRemovingConn then playerRemovingConn:Disconnect() playerRemovingConn = nil end
        for p, conn in pairs(charConns) do
            pcall(function() conn:Disconnect() end)
            charConns[p] = nil
        end
        for p, h in pairs(chams) do
            pcall(function() if h and h.Destroy then h:Destroy() end end)
            chams[p] = nil
        end
    end

    local api = ToggleAPI[C.playerChamsToggle]
    if api then
        local prev = api.OnToggle
        api.OnToggle = function(state)
            if prev then pcall(prev, state) end
            if state then
                pcall(enableChams)
            else
                pcall(disableChams)
            end
        end
        pcall(function() if api.Get and api.Get() then enableChams() end end)
    end

    RegisterUnload(function()
        pcall(disableChams)
    end)
end

-- ** Player Chams Logic Ends Here **

----------------------------------------------------------------------------

-- ** Color Picker for ESP Chams Starts Here **

do
    local api = ColorPickerAPI[C.playerChamsColorPicker]
    if api then
        do
            local prev = api.OnChange
            api.OnChange = function(c)
                if prev then prev(c) end
                for _, inst in ipairs(gui:GetChildren()) do
                    if inst:IsA("Highlight") then
                        if inst.Name == "Rivals_PlayerChams" then
                            inst.FillColor = c
                        elseif inst.Name == "Rivals_GlowChams" then
                            inst.FillColor = c
                            inst.OutlineColor = c
                        end
                    end
                end
                for _, p in ipairs(Players:GetPlayers()) do
                    local ch = p.Character
                    if ch then
                        for _, d in ipairs(ch:GetDescendants()) do
                            if d:IsA("PointLight") and d.Name == "Rivals_GlowLight" then
                                d.Color = c
                            end
                        end
                    end
                end
            end
        end
    end
end

--- ** Color Picker for ESP Chams Ends Here **

---------------------------------------------------------------------------

-- ** ESP Boxes Logic Starts Here **

do
    if typeof(Drawing) == "table" and Drawing.new then
        local boxes = {}
        local renderConn, playerAddedConn, playerRemovingConn
        local charConns = {}
        local colorApi = nil
        local colorApiPrev = nil

        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local localPlayer = Players.LocalPlayer

        local MAX_CREATE_DISTANCE = 300
        local PAD = 8

        local function getBoxColor()
            local okE, eApi = pcall(function() return ColorPickerAPI[C.espBoxesColorPicker] end)
            if okE and eApi and eApi.Get then
                local c = eApi.Get()
                if typeof(c) == "Color3" then return c end
            end
            local tbl = GetConfig("visuals.espBoxesColor", nil)
            if typeof(tbl) == "Color3" then
                return tbl
            end
            if type(tbl) == "table" and tbl.r and tbl.g and tbl.b then
                return Color3.new(tbl.r, tbl.g, tbl.b)
            end
            local ok, api = pcall(function() return ColorPickerAPI[C.playerChamsColorPicker] end)
            if ok and api and api.Get then
                local c = api.Get()
                if typeof(c) == "Color3" then return c end
            end
            return COLORS.accent
        end

        local function makeBoxForPlayer(p)
            if boxes[p] then return boxes[p] end
            local ok, box = pcall(function() return Drawing.new("Square") end)
            if not ok or not box then return nil end
            box.Visible = false
            box.Filled = false
            box.Thickness = 2
            box.Color = getBoxColor()
            boxes[p] = box
            return box
        end

        local function removeBoxForPlayer(p)
            if boxes[p] then
                pcall(function() boxes[p]:Remove() end)
                boxes[p] = nil
            end
        end

        local function projectWorldPointsToScreen(cam, points)
            local minX, minY = math.huge, math.huge
            local maxX, maxY = -math.huge, -math.huge
            local anyOnScreen = false
            for _, worldPos in ipairs(points) do
                local ok, sx, sy, sz
                ok, sx, sy, sz = pcall(function() 
                    local xv = cam:WorldToViewportPoint(worldPos)
                    return xv.X, xv.Y, xv.Z
                end)
                if ok and sz and sz > 0 then
                    anyOnScreen = true
                    minX = math.min(minX, sx)
                    maxX = math.max(maxX, sx)
                    minY = math.min(minY, sy)
                    maxY = math.max(maxY, sy)
                end
            end
            return anyOnScreen and minX or nil, anyOnScreen and minY or nil, anyOnScreen and maxX or nil, anyOnScreen and maxY or nil
        end

        local function getImportantParts(ch)
            local parts = {}
            local function tryGet(name)
                local p = ch:FindFirstChild(name)
                if p and p:IsA("BasePart") then table.insert(parts, p) end
            end
            tryGet("HumanoidRootPart")
            tryGet("Head")
            tryGet("UpperTorso")
            tryGet("LowerTorso")
            return parts
        end

        local function updateBoxes()
            local cam = workspace.CurrentCamera
            if not cam then return end
            local color = getBoxColor()
            local camPos = cam.CFrame.Position

            for _, p in ipairs(Players:GetPlayers()) do
                if p == localPlayer then continue end
                local ch = p and p.Character
                if not ch or not ch.Parent then
                    removeBoxForPlayer(p)
                else
                    local root = ch.PrimaryPart or ch:FindFirstChild("HumanoidRootPart")
                    if not root then
                        removeBoxForPlayer(p)
                    else
                        local dist = (root.Position - camPos).Magnitude
                        if dist > MAX_CREATE_DISTANCE then
                            removeBoxForPlayer(p)
                        else
                            local box = boxes[p] or makeBoxForPlayer(p)
                            if not box then
                            else
                                local minX, minY, maxX, maxY
                                local ok, bboxCFrame, bboxSize = pcall(function() return ch:GetBoundingBox() end)
                                if ok and bboxCFrame and bboxSize then
                                    local hx, hy, hz = bboxSize.X / 2, bboxSize.Y / 2, bboxSize.Z / 2
                                    local corners = {
                                        bboxCFrame * CFrame.new(-hx, -hy, -hz),
                                        bboxCFrame * CFrame.new(-hx, -hy,  hz),
                                        bboxCFrame * CFrame.new(-hx,  hy, -hz),
                                        bboxCFrame * CFrame.new(-hx,  hy,  hz),
                                        bboxCFrame * CFrame.new( hx, -hy, -hz),
                                        bboxCFrame * CFrame.new( hx, -hy,  hz),
                                        bboxCFrame * CFrame.new( hx,  hy, -hz),
                                        bboxCFrame * CFrame.new( hx,  hy,  hz),
                                    }
                                    local points = {}
                                    for _, cf in ipairs(corners) do table.insert(points, cf.Position) end
                                    minX, minY, maxX, maxY = projectWorldPointsToScreen(cam, points)
                                else
                                    local parts = getImportantParts(ch)
                                    local points = {}
                                    for _, part in ipairs(parts) do table.insert(points, part.Position) end
                                    minX, minY, maxX, maxY = projectWorldPointsToScreen(cam, points)
                                end

                                if not minX then
                                    box.Visible = false
                                else
                                    local x = minX - PAD
                                    local y = minY - PAD
                                    local w = math.max(4, maxX - minX + PAD * 2)
                                    local h = math.max(4, maxY - minY + PAD * 2)
                                    box.Position = Vector2.new(x, y)
                                    box.Size = Vector2.new(w, h)
                                    box.Color = color
                                    box.Visible = true
                                end
                            end
                        end
                    end
                end
            end
        end

        local function enableBoxes()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= localPlayer then
                    if charConns[p] then pcall(function() charConns[p]:Disconnect() end) end
                    charConns[p] = p.CharacterAdded:Connect(function()
                        pcall(function() end) 
                    end)
                end
            end
            playerAddedConn = Players.PlayerAdded:Connect(function(p)
                if p ~= localPlayer then
                    if charConns[p] then pcall(function() charConns[p]:Disconnect() end) end
                    charConns[p] = p.CharacterAdded:Connect(function()
                        pcall(function() end)
                    end)
                end
            end)
            playerRemovingConn = Players.PlayerRemoving:Connect(function(p)
                if charConns[p] then pcall(function() charConns[p]:Disconnect() end) charConns[p] = nil end
                removeBoxForPlayer(p)
            end)
            pcall(function()
                colorApi = ColorPickerAPI[C.espBoxesColorPicker] or ColorPickerAPI[C.playerChamsColorPicker]
                if colorApi then
                    colorApiPrev = colorApi.OnChange
                    colorApi.OnChange = function(c)
                        if colorApiPrev then pcall(colorApiPrev, c) end
                        for _, b in pairs(boxes) do pcall(function() b.Color = c end) end
                    end
                end
            end)
            if not renderConn then renderConn = RunService.RenderStepped:Connect(updateBoxes) end
        end

        local function disableBoxes()
            if renderConn then pcall(function() renderConn:Disconnect() end) renderConn = nil end
            if playerAddedConn then pcall(function() playerAddedConn:Disconnect() end) playerAddedConn = nil end
            if playerRemovingConn then pcall(function() playerRemovingConn:Disconnect() end) playerRemovingConn = nil end
            for p,_ in pairs(charConns) do pcall(function() charConns[p]:Disconnect() end) charConns[p] = nil end
            for p,_ in pairs(boxes) do removeBoxForPlayer(p) end
            pcall(function()
                if colorApi and colorApi.OnChange then
                    colorApi.OnChange = colorApiPrev
                end
                colorApi = nil
                colorApiPrev = nil
            end)
        end

        local api = ToggleAPI[C.espBoxesToggle]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then pcall(prev, state) end
                if state then pcall(enableBoxes) else pcall(disableBoxes) end
            end
            pcall(function() if api.Get and api.Get() then enableBoxes() end end)
        end

        RegisterUnload(function()
            pcall(disableBoxes)
        end)
    end
end

-- ** ESP Boxes Logic Ends Here **

---------------------------------------------------------------------------

-- ** Glow Chams Logic Starts Here **
do
    local glow = {}
    local glowConns = {}
    local playerAddedConn, playerRemovingConn

    local function getSavedColor()
        local coltbl = GetConfig("visuals.playerChamsColor", nil)
        if type(coltbl) == "table" and coltbl.r and coltbl.g and coltbl.b then
            return Color3.new(coltbl.r, coltbl.g, coltbl.b)
        end
        return COLORS.accent
    end

    local function applyGlowToCharacter(char, intensity)
        if not char or not char:IsA("Model") then return nil end
        local ok, h = pcall(function()
            local inst = Instance.new("Highlight")
            inst.Name = "Rivals_GlowChams"
            inst.Adornee = char
            inst.FillColor = getSavedColor()
            inst.OutlineColor = getSavedColor()
            inst.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            inst.Parent = gui
            local t = math.clamp(1 - (intensity or 50) / 100, 0, 1)
            inst.FillTransparency = t * 0.6 
            inst.OutlineTransparency = t * 0.35 
            local lights = {}
            local function makeLight(part, scale)
                if not part or not part:IsA("BasePart") then return nil end
                local pl = Instance.new("PointLight")
                pl.Name = "Rivals_GlowLight"
                pl.Color = inst.FillColor
                local rng = 6 + (intensity or 50) / 100 * (24 * (scale or 1)) 
                local bri = 1 + (intensity or 50) / 100 * (4 * (scale or 1))   
                pl.Range = rng
                pl.Brightness = bri
                pl.Shadows = false
                pl.Parent = part
                return pl
            end
            local head = char:FindFirstChild("Head")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if head and head:IsA("BasePart") then table.insert(lights, makeLight(head, 1.0)) end
            if hrp and hrp:IsA("BasePart") then table.insert(lights, makeLight(hrp, 0.7)) end
            if #lights == 0 then
                for _,part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") then table.insert(lights, makeLight(part, 0.5)); break end
                end
            end
            return {hl = inst, lights = lights}
        end)
        if ok then return h end
        return nil
    end

    local function removeGlowFromPlayer(p)
        if glowConns[p] then
            pcall(function() glowConns[p]:Disconnect() end)
            glowConns[p] = nil
        end
        if glow[p] then
            pcall(function()
                local data = glow[p]
                if data.hl and data.hl.Destroy then data.hl:Destroy() end
                if data.lights and type(data.lights) == "table" then
                    for _,l in ipairs(data.lights) do
                        if l and l.Destroy then pcall(function() l:Destroy() end) end
                    end
                end
            end)
            glow[p] = nil
        end
    end

    local function addGlowToPlayer(p, intensity)
        if not p or p == player then return end
        removeGlowFromPlayer(p)
        if p.Character then
            glow[p] = applyGlowToCharacter(p.Character, intensity)
        end
        glowConns[p] = p.CharacterAdded:Connect(function(c)
            pcall(function() removeGlowFromPlayer(p) end)
            pcall(function() glow[p] = applyGlowToCharacter(c, intensity) end)
        end)
    end

    local function enableGlow()
        disableGlow = disableGlow 
        local intensity = GetConfig("visuals.glowChamsIntensity", 50)
        playerAddedConn = Players.PlayerAdded:Connect(function(p) addGlowToPlayer(p, intensity) end)
        playerRemovingConn = Players.PlayerRemoving:Connect(function(p) removeGlowFromPlayer(p) end)
        for _,p in ipairs(Players:GetPlayers()) do
            addGlowToPlayer(p, intensity)
        end
    end

    local function disableGlow()
        if playerAddedConn then pcall(function() playerAddedConn:Disconnect() end) playerAddedConn = nil end
        if playerRemovingConn then pcall(function() playerRemovingConn:Disconnect() end) playerRemovingConn = nil end
        for p,_ in pairs(glowConns) do
            pcall(function() glowConns[p]:Disconnect() end)
            glowConns[p] = nil
        end
        for p,data in pairs(glow) do
            pcall(function()
                if data and type(data) == "table" then
                    if data.hl and data.hl.Destroy then pcall(function() data.hl:Destroy() end) end
                    if data.lights and type(data.lights) == "table" then
                        for _,l in ipairs(data.lights) do if l and l.Destroy then pcall(function() l:Destroy() end) end end
                    end
                end
            end)
            glow[p] = nil
        end
    end

    local initialIntensity = GetConfig("visuals.glowChamsIntensity", 50)
    local sliderApi = SliderAPI[C.glowIntensitySlider]
    if sliderApi then
        sliderApi.OnChange = function(v)
            SetConfig("visuals.glowChamsIntensity", v)
            pcall(function()
                for _,data in pairs(glow) do
                            if data and type(data) == "table" then
                                local t = math.clamp(1 - v / 100, 0, 1)
                                if data.hl and data.hl.IsA and data.hl:IsA("Highlight") then
                                    data.hl.FillTransparency = t * 0.6
                                    data.hl.OutlineTransparency = t * 0.35
                                end
                                if data.lights and type(data.lights) == "table" then
                                    for _,l in ipairs(data.lights) do
                                        if l and l.IsA and l:IsA("PointLight") then
                                            l.Range = 6 + v / 100 * 24
                                            l.Brightness = 1 + v / 100 * 4
                                        end
                                    end
                                end
                            end
                        end
            end)
        end
        pcall(function() sliderApi.Set(initialIntensity) end)
    end

    BindToggleToConfig(C.glowChamsToggle, "visuals.glowChams", false)
    do
        local api = ToggleAPI[C.glowChamsToggle]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then pcall(prev, state) end
                if state then pcall(enableGlow) else pcall(disableGlow) end
            end
            pcall(function() if api.Get and api.Get() then enableGlow() end end)
        end
    end

    RegisterUnload(function()
        pcall(disableGlow)
    end)
end
-- ** Glow Chams Logic Ends Here **

---------------------------------------------------------------------------

-- ** Close/Open GUI on Keybind logic Starts Here **

            do
                local KEY_CONFIG = "settings.closeOpenGuiKey"
                local keyApi = KeybindAPI[C.closeOpenGuiKeybind]

                pcall(function()
                    local saved = GetConfig(KEY_CONFIG, "Insert")
                    if keyApi and type(saved) == "string" and Enum.KeyCode[saved] then
                        pcall(function() keyApi.Set(Enum.KeyCode[saved]) end)
                    end
                end)

                if keyApi then
                    keyApi.OnBind = function(k)
                        local name = nil
                        if typeof(k) == "EnumItem" then
                            name = k.Name
                        elseif type(k) == "string" then
                            name = tostring(k)
                        end
                        if name then SetConfig(KEY_CONFIG, name) end
                    end
                end

                if keyApi then
                    keyApi.OnActivate = function()
                        if keyApi.IsDisabled and keyApi.IsDisabled() then return end
                        pcall(function()
                            if root and root.Parent then
                                root.Visible = not root.Visible
                            end
                        end)
                    end
                    RegisterUnload(function()
                        if keyApi then keyApi.OnActivate = nil end
                    end)
                end
            end



-- ** Close/Open GUI on Keybind logic Ends Here **

---------------------------------------------------------------------------


-- ** Show GUI on Load logic Starts Here **
do
    local KEY = "settings.showGuiOnLoad"
    local api = ToggleAPI[C.showGuiOnLoadToggle]

    -- ** apply save config on load
    pcall(function()
        local show = GetConfig(KEY, true)
        if root and root.Parent then root.Visible = not not show end
    end)

    -- ** bind toggle to config and runtime
    if api then
        local prev = api.OnToggle
        api.OnToggle = function(state)
            if prev then pcall(prev, state) end
            pcall(function() if root and root.Parent then root.Visible = not not state end end)
        end
        pcall(function() if api.Get and api.Get() then root.Visible = true else root.Visible = false end end)
    end
end

-- ** Show GUI on Load logic Ends Here **

---------------------------------------------------------------------------

-- ** Player Health Logic Starts Here **

do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")

    local healthOverlays = {}
    local charConns = {}
    local humConns = {}

    local HEALTH_BASE_W, HEALTH_BASE_H = 140, 12  
    local MAX_CREATE_DISTANCE = 350
    local HEALTH_BAR_MIN_WIDTH = 60
    local HEALTH_BAR_MAX_WIDTH = 140

    local KEY_CONFIG = "settings.showHealthKey"

    local function safeDisconnect(c)
        if c and c.Disconnect then
            pcall(function() c:Disconnect() end)
        end
    end

    local function createHealthBar(p)
        if healthOverlays[p] then return healthOverlays[p] end
        
        local bg = Drawing.new("Square")
        local fill = Drawing.new("Square")
        local text = Drawing.new("Text")
        
        bg.Filled = true
        bg.Thickness = 1
        bg.Color = Color3.fromRGB(30, 30, 30)
        bg.ZIndex = 1
        bg.Visible = false
        
        fill.Filled = true
        fill.Thickness = 0
        fill.Color = Color3.fromRGB(0, 200, 80)
        fill.ZIndex = 2
        fill.Visible = false
        
        text.Center = true
        text.Outline = true
        text.Font = 2
        text.Size = 14  
        text.Color = Color3.new(1, 1, 1)
        text.ZIndex = 3
        text.Visible = false
        
        healthOverlays[p] = {
            bg = bg,
            fill = fill,
            text = text
        }
        
        return healthOverlays[p]
    end

    local function removeHealthBar(p)
        local data = healthOverlays[p]
        if not data then return end
        
        if data.bg then data.bg:Remove() end
        if data.fill then data.fill:Remove() end
        if data.text then data.text:Remove() end
        
        healthOverlays[p] = nil
    end

    local function updateHealthBar(p, data, cam, refPos)
        if not p.Character then 
            data.bg.Visible = false
            data.fill.Visible = false
            data.text.Visible = false
            return 
        end
        
        local root = p.Character.PrimaryPart or p.Character:FindFirstChild("HumanoidRootPart")
        if not root then 
            data.bg.Visible = false
            data.fill.Visible = false
            data.text.Visible = false
            return 
        end
        
        local dist = (root.Position - refPos).Magnitude
        if dist > MAX_CREATE_DISTANCE then
            data.bg.Visible = false
            data.fill.Visible = false
            data.text.Visible = false
            return
        end
        
        local ok, bboxCFrame, bboxSize = pcall(function() 
            return p.Character:GetBoundingBox() 
        end)
        
        if not ok then 
            data.bg.Visible = false
            data.fill.Visible = false
            data.text.Visible = false
            return 
        end
        
        local minX, minY = math.huge, math.huge
        local maxX, maxY = -math.huge, -math.huge
        
        local hx, hy, hz = bboxSize.X / 2, bboxSize.Y / 2, bboxSize.Z / 2
        local corners = {
            bboxCFrame * CFrame.new(-hx, -hy, -hz),
            bboxCFrame * CFrame.new(-hx, -hy,  hz),
            bboxCFrame * CFrame.new(-hx,  hy, -hz),
            bboxCFrame * CFrame.new(-hx,  hy,  hz),
            bboxCFrame * CFrame.new( hx, -hy, -hz),
            bboxCFrame * CFrame.new( hx, -hy,  hz),
            bboxCFrame * CFrame.new( hx,  hy, -hz),
            bboxCFrame * CFrame.new( hx,  hy,  hz),
        }
        
        local anyVisible = false
        for _, cf in ipairs(corners) do
            local screen = cam:WorldToViewportPoint(cf.Position)
            if screen.Z > 0 then
                anyVisible = true
                minX = math.min(minX, screen.X)
                maxX = math.max(maxX, screen.X)
                minY = math.min(minY, screen.Y)
                maxY = math.max(maxY, screen.Y)
            end
        end
        
        if not anyVisible then
            data.bg.Visible = false
            data.fill.Visible = false
            data.text.Visible = false
            return
        end
        
        local espWidth = maxX - minX
        
        local scaleFactor = math.clamp(1 - (dist / MAX_CREATE_DISTANCE) * 0.5, 0.3, 1.0)
        local healthBarWidth = math.clamp(espWidth * 0.8 * scaleFactor, HEALTH_BAR_MIN_WIDTH, HEALTH_BAR_MAX_WIDTH)
        local healthBarHeight = 10  
        
        local centerX = (minX + maxX) / 2
        local yPos = minY - healthBarHeight - 8
        
        local hum = p.Character:FindFirstChildOfClass("Humanoid")
        local pct = hum and math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) or 0
        
        data.bg.Size = Vector2.new(healthBarWidth, healthBarHeight)
        data.bg.Position = Vector2.new(centerX - healthBarWidth/2, yPos)
        data.bg.Visible = true
        
        local fillWidth = math.max(2, healthBarWidth * pct)
        data.fill.Size = Vector2.new(fillWidth, healthBarHeight)
        data.fill.Position = Vector2.new(centerX - healthBarWidth/2, yPos)
        data.fill.Visible = true
        
        local hp = math.floor((hum and hum.Health) or 0)
        local max = math.floor((hum and hum.MaxHealth) or 0)
        data.text.Text = string.format("%d/%d", hp, max)
        data.text.Position = Vector2.new(centerX, yPos + healthBarHeight/2 - 1)

        local textSize = math.clamp(math.floor(healthBarWidth / 6), 12, 16)  
        data.text.Size = textSize
        data.text.Visible = true
    end

    local renderConn
    local function onRender()
        local cam = workspace.CurrentCamera
        if not cam then return end
        
        local refPos = cam.CFrame.Position
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player == Players.LocalPlayer then continue end
            
            local data = healthOverlays[player]
            
            if not data then
                data = createHealthBar(player)
            end
            
            if data then
                updateHealthBar(player, data, cam, refPos)
            end
        end
    end

    local function addPlayer(p)
        if p == Players.LocalPlayer then return end
        
        charConns[p] = p.CharacterAdded:Connect(function()
            createHealthBar(p)
        end)
        
        humConns[p] = nil
        
        if p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                humConns[p] = hum.HealthChanged:Connect(function()
                end)
            end
        end
        
        local charAddedConn
        charAddedConn = p.CharacterAdded:Connect(function(char)
            task.wait(0.5)
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                humConns[p] = hum.HealthChanged:Connect(function()
                end)
            end
        end)
        
        if charConns[p] ~= charAddedConn then
            table.insert(charConns, charAddedConn)
        end
    end

    local function removePlayer(p)
        safeDisconnect(charConns[p])
        charConns[p] = nil
        
        safeDisconnect(humConns[p])
        humConns[p] = nil
        
        removeHealthBar(p)
    end

    local playerAddedConn, playerRemovingConn
    local function enableHealth()
        for _, p in ipairs(Players:GetPlayers()) do
            addPlayer(p)
        end
        
        playerAddedConn = Players.PlayerAdded:Connect(addPlayer)
        playerRemovingConn = Players.PlayerRemoving:Connect(removePlayer)
        
        if not renderConn then
            renderConn = RunService.RenderStepped:Connect(onRender)
        end
    end

    local function disableHealth()
        if renderConn then
            renderConn:Disconnect()
            renderConn = nil
        end
        
        if playerAddedConn then
            playerAddedConn:Disconnect()
            playerAddedConn = nil
        end
        
        if playerRemovingConn then
            playerRemovingConn:Disconnect()
            playerRemovingConn = nil
        end
        
        for p, _ in pairs(charConns) do
            safeDisconnect(charConns[p])
        end
        charConns = {}
        
        for p, _ in pairs(humConns) do
            safeDisconnect(humConns[p])
        end
        humConns = {}
        
        for p, _ in pairs(healthOverlays) do
            removeHealthBar(p)
        end
        healthOverlays = {}
    end

    local api = ToggleAPI[C.playerHealthToggle]
    if api then
        local prev = api.OnToggle
        api.OnToggle = function(state)
            if prev then pcall(prev, state) end
            if state then enableHealth() else disableHealth() end
        end
        if api.Get and api.Get() then
            enableHealth()
        end
    end

    local keyApi = KeybindAPI[C.showHealthKeybind]
    if keyApi then
        local saved = GetConfig(KEY_CONFIG, "P")
        if type(saved) == "string" and Enum.KeyCode[saved] then
            keyApi.Set(Enum.KeyCode[saved])
        end
        
        keyApi.OnBind = function(k)
            local name = k.Name or tostring(k)
            SetConfig(KEY_CONFIG, name)
        end
    end

    if keyApi then
        keyApi.OnActivate = function()
            if keyApi.IsDisabled and keyApi.IsDisabled() then return end
            local tapi = ToggleAPI[C.playerHealthToggle]
            if tapi and tapi.Get and tapi.Set then
                tapi.Set(not tapi.Get())
            end
        end
        RegisterUnload(function()
            if keyApi then keyApi.OnActivate = nil end
            disableHealth()
        end)
    else
        RegisterUnload(function()
            disableHealth()
        end)
    end
end

-- ** Player Health Logic Ends Here **

---------------------------------------------------------------------------

-- ** Aimbot Logic Starts Here **
local Aimbot = {}

do
    local KEY_CONFIG = "combat.enableAimbotKey"
    local fovMax = GetConfig("combat.aimbotFOV", 700) or 700
    local leftDown, rightDown = false, false
    local inputConnBegin, inputConnEnd, fovDrawConn

    local smoothingEnabled = false
    local smoothingValue = GetConfig("combat.aimbotSmoothing", 1) or 1
    local aimAccumX, aimAccumY = 0, 0
    local teamCheckEnabled = GetConfig("combat.teamCheck", true) or true
    local targetZone = GetConfig("combat.aimbotTargetZone", nil) or (C.initialZone or 1500)
    local useTargetZone = GetConfig("combat.aimbotTargetZoneEnabled", false) or false
    teammateCache = teammateCache or {}
    local aimHistory = {} 
    local projSpeedLocal = (type(projSpeed) == "number" and projSpeed) or 900
    local leadScaleLocal = (type(leadScale) == "number" and leadScale) or 1
    local aimPredictionEnabled = GetConfig("combat.aimPrediction", false) or false

    local t = ToggleAPI[C.aimbotToggle]
    if t then
        local p = t.OnToggle
        t.OnToggle = function(s)
            if type(p) == "function" then p(s) end
            makeNotification(s and "Aimbot is ON" or "Aimbot is OFF", 3, nil, "AimbotToggle")
        end
    end

    -- ** team check was moved from here btw
    do
        local Players = game:GetService("Players")
        local attrConns = {}
        local function onPlayerAttrChanged(pl)
            teammateCache[pl] = nil
        end
        Players.PlayerAdded:Connect(function(pl)
            if pl ~= Players.LocalPlayer then
                local ok, conn = pcall(function() return pl:GetAttributeChangedSignal("TeamID"):Connect(function() onPlayerAttrChanged(pl) end) end)
                if ok and conn then attrConns[pl] = conn end
            end
        end)
        Players.PlayerRemoving:Connect(function(pl)
            teammateCache[pl] = nil
            local c = attrConns[pl]
            if c and c.Disconnect then pcall(function() c:Disconnect() end) end
            attrConns[pl] = nil
        end)
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= Players.LocalPlayer then
                local ok, conn = pcall(function() return pl:GetAttributeChangedSignal("TeamID"):Connect(function() onPlayerAttrChanged(pl) end) end)
                if ok and conn then attrConns[pl] = conn end
            end
        end
    end

    if GetConfig("combat.aimbotSmoothing", nil) == nil then SetConfig("combat.aimbotSmoothing", smoothingValue) end
    if GetConfig("combat.aimbotFOV", nil) == nil then SetConfig("combat.aimbotFOV", fovMax) end
    if GetConfig("combat.useAimbotSmoothing", nil) == nil then SetConfig("combat.useAimbotSmoothing", smoothingEnabled) end

    local function safeDisconnect(c)
        if c and c.Disconnect then pcall(function() c:Disconnect() end) end
    end

    local keyApi = KeybindAPI[C.enableAimbotKeybind]
    pcall(function()
        local saved = GetConfig(KEY_CONFIG, "V")
        if keyApi and type(saved) == "string" and Enum.KeyCode[saved] then pcall(function() keyApi.Set(Enum.KeyCode[saved]) end) end
    end)
    if keyApi then
        keyApi.OnBind = function(k)
            local name = nil
            if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
            if name then SetConfig(KEY_CONFIG, name) end
        end

        keyApi.OnActivate = function(k)
            local t = ToggleAPI[C.aimbotToggle]
            if t and t.Get and t.Set then t.Set(not t.Get()) end
        end
        RegisterUnload(function()
            if keyApi then keyApi.OnActivate = nil end
        end)
    end

    do
        local tApi = ToggleAPI[C.useAimbotSmoothingToggle]
        local sApi = SliderAPI[C.smoothingSlider]
        if tApi then
            smoothingEnabled = tApi.Get and tApi.Get() or false
            local prev = tApi.OnToggle
            tApi.OnToggle = function(state)
                if prev then pcall(prev, state) end
                smoothingEnabled = not not state
                SetConfig("combat.useAimbotSmoothing", smoothingEnabled)
                pcall(function() if debugDelayLabel then debugDelayLabel.Show(debugModeEnabled and not smoothingEnabled) end end)
            end
        end
        if sApi then
            smoothingValue = sApi.Get and sApi.Get() or smoothingValue
            sApi.OnChange = function(v)
                smoothingValue = tonumber(v) or smoothingValue
                SetConfig("combat.aimbotSmoothing", smoothingValue)
            end
            pcall(function() sApi.Set(smoothingValue) end)
            pcall(function() if debugDelayLabel then debugDelayLabel.Show(debugModeEnabled and not smoothingEnabled) end end)
        end
    end

    do
        local tApi = ToggleAPI[C.teamCheckToggle]
        if tApi then
            teamCheckEnabled = tApi.Get and tApi.Get() or teamCheckEnabled
            local prev = tApi.OnToggle
            tApi.OnToggle = function(state)
                if prev then pcall(prev, state) end
                teamCheckEnabled = not not state
                SetConfig("combat.teamCheck", teamCheckEnabled)
                pcall(function()
                    for k in pairs(teammateCache) do teammateCache[k] = nil end
                end)
            end
        end
    end

    do
        local tApi = ToggleAPI[C.aimPredictionToggle]
        if tApi then
            aimPredictionEnabled = tApi.Get and tApi.Get() or aimPredictionEnabled
            local prev = tApi.OnToggle
            tApi.OnToggle = function(state)
                if prev then pcall(prev, state) end
                aimPredictionEnabled = not not state
                SetConfig("combat.aimPrediction", aimPredictionEnabled)
            end
        end
    end

    do
        local fApi = SliderAPI[C.aimbotFOVSlider]
        if fApi then
            fovMax = fApi.Get and fApi.Get() or fovMax
            fApi.OnChange = function(v)
                fovMax = tonumber(v) or fovMax
                SetConfig("combat.aimbotFOV", fovMax)
            end
            pcall(function() fApi.Set(fovMax) end)
        end
    end

    do
        local tzApi = SliderAPI[C.aimbotTargetZoneSlider]
        if tzApi then
            targetZone = tzApi.Get and tonumber(tzApi.Get()) or targetZone
            tzApi.OnChange = function(v)
                targetZone = tonumber(v) or targetZone
                SetConfig("combat.aimbotTargetZone", targetZone)
            end
            pcall(function() tzApi.Set(targetZone) end)
        end
    end

    do
        local tApi = ToggleAPI[C.aimnbotTargetZoneToggle]
        if tApi then
            useTargetZone = tApi.Get and tApi.Get() or useTargetZone
            local prev = tApi.OnToggle
            tApi.OnToggle = function(s)
                if prev then pcall(prev, s) end
                useTargetZone = not not s
                SetConfig("combat.aimbotTargetZoneEnabled", useTargetZone)
            end
        end
    end

    local drawCircle = nil
    local drawEnabled = false
    do
        local dApi = ToggleAPI[C.drawFovCircleToggle]
        if dApi then
            drawEnabled = dApi.Get and dApi.Get() or false
            local prev = dApi.OnToggle
            dApi.OnToggle = function(s)
                if prev then pcall(prev, s) end
                drawEnabled = not not s
                pcall(function()
                    if drawEnabled then
                        if not drawCircle and typeof(Drawing) == "table" and Drawing.new then
                            drawCircle = Drawing.new("Circle")
                            drawCircle.Color = Color3.fromRGB(255,255,255)
                            drawCircle.Thickness = 1
                            drawCircle.Filled = false
                            drawCircle.Visible = true
                        end
                        if not fovDrawConn then
                            fovDrawConn = RunService.RenderStepped:Connect(function()
                                if not drawCircle then return end
                                if not drawEnabled then
                                    pcall(function() drawCircle.Visible = false end)
                                    return
                                end
                                local cam = workspace.CurrentCamera
                                if not cam then pcall(function() drawCircle.Visible = false end); return end
                                local vs = cam.ViewportSize
                                pcall(function()
                                    drawCircle.Position = Vector2.new(vs.X * 0.5, vs.Y * 0.5)
                                    drawCircle.Radius = fovMax
                                    drawCircle.Visible = true
                                end)
                            end)
                        end
                    else
                        if fovDrawConn then pcall(function() fovDrawConn:Disconnect() end) fovDrawConn = nil end
                        if drawCircle and drawCircle.Remove then pcall(function() drawCircle:Remove() end) end
                        drawCircle = nil
                    end
                end)
            end
        end
        pcall(function()
            if drawEnabled and not drawCircle and typeof(Drawing) == "table" and Drawing.new then
                drawCircle = Drawing.new("Circle")
                drawCircle.Color = Color3.fromRGB(255,255,255)
                drawCircle.Thickness = 1
                drawCircle.Filled = false
                drawCircle.Visible = true
                if not fovDrawConn then
                    fovDrawConn = RunService.RenderStepped:Connect(function()
                        if not drawCircle then return end
                        if not drawEnabled then pcall(function() drawCircle.Visible = false end); return end
                        local cam = workspace.CurrentCamera
                        if not cam then pcall(function() drawCircle.Visible = false end); return end
                        local vs = cam.ViewportSize
                        pcall(function()
                            drawCircle.Position = Vector2.new(vs.X * 0.5, vs.Y * 0.5)
                            drawCircle.Radius = fovMax
                            drawCircle.Visible = true
                        end)
                    end)
                end
            end
        end)
    end

    local AIMBOT_BIND_NAME = "YourDesire_Aimbot"
    local loopActive = false
    local cameraController = nil
    local losRaycastParams = RaycastParams.new()
    losRaycastParams.FilterType = Enum.RaycastFilterType.Blacklist

    local function getCameraController()
        if cameraController then return cameraController end
        pcall(function()
            local lp = Players.LocalPlayer
            local ps = lp and lp:FindFirstChild("PlayerScripts")
            local controllers = ps and ps:FindFirstChild("Controllers")
            local cc = controllers and controllers:FindFirstChild("CameraController")
            if cc then cameraController = require(cc) end
        end)
        return cameraController
    end

    local function isLineOfSightClear(origin, targetPos, character)
        losRaycastParams.FilterDescendantsInstances = { character }
        local ray = workspace:Raycast(origin, targetPos - origin, losRaycastParams)
        if ray and ray.Instance and not ray.Instance:IsDescendantOf(character) then
            return false
        end
        return true
    end

    local function getWeaponProjectileSpeed()
        if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon) == "function" and type(GetWeaponInfo) == "function" then
            local ok, norm = pcall(function() return UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon() end)
            if ok and type(norm) == "string" then
                local info = GetWeaponInfo(norm)
                if type(info) == "table" then
                    if info.IsRaycast and not info.IsProjectile then
                        return nil -- hitscan: no projectile travel-time lead needed
                    end
                    if type(info.ProjectileSpeed) == "number" and info.ProjectileSpeed > 0 then
                        return info.ProjectileSpeed
                    end
                end
            end
        end
        return projSpeedLocal
    end

    local function shortestAngleDiff(a, b)
        return math.atan2(math.sin(b - a), math.cos(b - a))
    end

    local function applyAimRotation(targetPos, dt, allowBackwardsFallback)
        local cam = workspace.CurrentCamera
        if not cam then return end

        local cc = getCameraController()
        if cc and type(cc.SetRotation) == "function" and typeof(cc.Rotation) == "Vector2" then
            local origin = cam.CFrame.Position
            local rx, ry = CFrame.lookAt(origin, targetPos):ToEulerAnglesYXZ()
            rx = math.clamp(rx, -1.55334, 1.55334)

            if not smoothingEnabled then
                cc:SetRotation(Vector2.new(rx, ry))
            else
                local cur = cc.Rotation
                local sv = math.max(tonumber(smoothingValue) or 1, 0.01)
                local rate = 60 / sv
                local alpha = 1 - math.exp(-rate * math.clamp(dt or (1/60), 0.001, 0.25))
                local newPitch = cur.X + (rx - cur.X) * alpha
                local newYaw = cur.Y + shortestAngleDiff(cur.Y, ry) * alpha
                cc:SetRotation(Vector2.new(newPitch, newYaw))
            end
            return
        end

        -- Fallback to mousemoverel only if CameraController is unavailable
        local okP, p = pcall(function() return cam:WorldToViewportPoint(targetPos) end)
        if not okP or not p then return end
        local mousePos = UserInputService:GetMouseLocation()
        local dx = p.X - mousePos.X
        local dy = p.Y - mousePos.Y
        if p.Z and p.Z <= 0 then
            if allowBackwardsFallback then
                mousemoverel(dx, dy)
            end
            return
        end
        if smoothingEnabled then
            local dist = math.sqrt(dx * dx + dy * dy)
            if dist > 0.5 then
                local sv = math.max(tonumber(smoothingValue) or 1, 1)
                local stepScale = 1 - math.exp(-(60 / sv) * math.clamp(dt or (1/60), 0.001, 0.25))
                aimAccumX = aimAccumX + dx * stepScale
                aimAccumY = aimAccumY + dy * stepScale
                local toMoveX = (aimAccumX >= 1 and math.floor(aimAccumX)) or (aimAccumX <= -1 and math.ceil(aimAccumX)) or 0
                local toMoveY = (aimAccumY >= 1 and math.floor(aimAccumY)) or (aimAccumY <= -1 and math.ceil(aimAccumY)) or 0
                aimAccumX = aimAccumX - toMoveX
                aimAccumY = aimAccumY - toMoveY
                if toMoveX ~= 0 or toMoveY ~= 0 then
                    mousemoverel(math.clamp(toMoveX, -150, 150), math.clamp(toMoveY, -150, 150))
                end
            end
        else
            mousemoverel(dx, dy)
        end
    end

    local function findClosestHead()
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local vs = cam.ViewportSize
        local cx, cy = vs.X * 0.5, vs.Y * 0.5
        local origin = cam.CFrame.Position
        local tz = tonumber(targetZone) or (C.initialZone or 900)
        local best, bestDist = nil, math.huge
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= Players.LocalPlayer then
                local ch = pl.Character
                if ch and Aimbot.IsAlive(ch) then
                    local head = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
                    if head and head.Position then
                        local isTeammate = false
                        if teamCheckEnabled and TeamCheck and type(TeamCheck.IsTeammate) == "function" then
                            isTeammate = TeamCheck.IsTeammate(pl)
                        end
                        if not isTeammate then
                            local p = cam:WorldToViewportPoint(head.Position)
                            if p.Z > 0 then
                                local occluded = (not targetBehindWallsEnabled) and (not isLineOfSightClear(origin, head.Position, ch))
                                if not occluded then
                                    local dx = p.X - cx
                                    local dy = p.Y - cy
                                    local dist = math.sqrt(dx * dx + dy * dy)
                                    local worldDist = (head.Position - origin).Magnitude
                                    local passesZone = (not useTargetZone) or (worldDist <= tz)
                                    if dist < bestDist and dist <= fovMax and passesZone then
                                        bestDist = dist
                                        best = head
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return best, bestDist
    end

    local debugModeEnabled = GetConfig("settings.debugMode", false) or false
    local debugTrackerLabel, debugDelayLabel = nil, nil
    local aimbotInfoLabel = nil
    do
        debugTrackerLabel = makeDebugLabel("")
        debugDelayLabel = makeDebugLabel("")
        aimbotInfoLabel = makeDebugLabel("")
        local tApi = ToggleAPI[C.debugModeToggle]
        if tApi then
            debugModeEnabled = tApi.Get and tApi.Get() or debugModeEnabled
            local prev = tApi.OnToggle
            tApi.OnToggle = function(s)
                if prev then pcall(prev, s) end
                debugModeEnabled = not not s
                if debugTrackerLabel then debugTrackerLabel.Show(debugModeEnabled) end
                if debugDelayLabel then debugDelayLabel.Show(debugModeEnabled and not smoothingEnabled) end
                if aimbotInfoLabel then aimbotInfoLabel.Show(debugModeEnabled) end
            end
        end
        if debugTrackerLabel then debugTrackerLabel.Show(debugModeEnabled) end
        if debugDelayLabel then debugDelayLabel.Show(debugModeEnabled and not smoothingEnabled) end
        if aimbotInfoLabel then aimbotInfoLabel.Show(debugModeEnabled) end
        RegisterUnload(function()
            if debugTrackerLabel then debugTrackerLabel.Destroy() end
            if debugDelayLabel then debugDelayLabel.Destroy() end
            if aimbotInfoLabel then aimbotInfoLabel.Destroy() end
        end)
    end

    local persistentTarget = nil


    local aimbotInfo_lastTime = 0
    local _aim_lastTime = nil
    local function stepAimbot(stepDt)
        local forceActive = (Aimbot and Aimbot.ForceActive) or false
        if not leftDown and not forceActive then return end
        local api = ToggleAPI[C.aimbotToggle]
        local enabled = api and api.Get and api.Get()
        if not enabled and not forceActive then return end
        local cam = workspace.CurrentCamera
        if not cam then return end

        local head = findClosestHead()
        local pApi = ToggleAPI[C.persistentAimbotToggle]
        local persistentEnabled = pApi and pApi.Get and pApi.Get()
        local now = tick()
        local frameDt = stepDt or (_aim_lastTime and (now - _aim_lastTime)) or (1/60)
        _aim_lastTime = now

        if head and head.Position then
            if persistentEnabled then
                persistentTarget = { model = head.Parent, player = Players:GetPlayerFromCharacter(head.Parent), lastPos = head.Position, t = now }
                if Aimbot then Aimbot.PersistentTarget = persistentTarget end
            end
        else
            if persistentEnabled and persistentTarget and persistentTarget.model and persistentTarget.model.Parent then
                local model = persistentTarget.model
                local reacquire = model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart")
                if reacquire and reacquire.Position then
                    head = reacquire
                    persistentTarget.lastPos = reacquire.Position
                    persistentTarget.t = now
                else
                    local timeout = 3
                    if persistentTarget.lastPos and (now - (persistentTarget.t or 0) <= timeout) then
                        head = { Position = persistentTarget.lastPos }
                    else
                        persistentTarget = nil
                        if Aimbot then Aimbot.PersistentTarget = nil end
                    end
                end
            end
        end

        if head and head.Position then
            local predicted = head.Position
            local root = head.Parent and (head.Parent:FindFirstChild("HumanoidRootPart") or head.Parent:FindFirstChild("Torso"))
            local estVel = nil
            if root and root:IsA("BasePart") then
                estVel = root.AssemblyLinearVelocity or root.Velocity
            end
            local histId = (head.Parent and head.Parent.Name) or tostring(head)
            local prev = aimHistory[histId]
            if (not estVel or estVel.Magnitude < 0.001) and prev and prev.pos and prev.t then
                local dt = now - prev.t
                if dt > 0 and dt <= 0.05 then
                    estVel = (head.Position - prev.pos) / dt
                end
            end
            aimHistory[histId] = { pos = head.Position, t = now }

            if aimPredictionEnabled and estVel and root and root:IsA("BasePart") then
                local travel = getWeaponProjectileSpeed()
                if travel and travel > 0 then
                    local dir = head.Position - cam.CFrame.Position
                    local dist = dir.Magnitude
                    local tt = dist / travel
                    local dirUnit = (dist > 0) and (dir / dist) or Vector3.zero
                    local lateral = estVel - dirUnit * estVel:Dot(dirUnit)
                    local leadFactor = (tt < 0.04 and 0) or (tt < 0.12 and ((tt - 0.04) / 0.08)) or 1
                    predicted = predicted + lateral * tt * leadScaleLocal * leadFactor
                end
            end

            applyAimRotation(predicted, frameDt, persistentEnabled)

            if debugModeEnabled and aimbotInfoLabel and (now - (aimbotInfo_lastTime or 0) >= 0.2) then
                aimbotInfo_lastTime = now
                local okInfo, info = pcall(function()
                    local infoStr = "Aimbot: "
                    if head and head.Position then
                        local worldDist = (head.Position - cam.CFrame.Position).Magnitude
                        local okP2, vp = pcall(function() return cam:WorldToViewportPoint(head.Position) end)
                        local screenDist = 0
                        if okP2 and vp then
                            local vs = cam.ViewportSize
                            local dx2 = vp.X - vs.X * 0.5
                            local dy2 = vp.Y - vs.Y * 0.5
                            screenDist = math.sqrt(dx2 * dx2 + dy2 * dy2)
                        end
                        local occluded = head.Parent and (not isLineOfSightClear(cam.CFrame.Position, head.Position, head.Parent)) or false
                        local isTeam = false
                        if TeamCheck and type(TeamCheck.IsTeammate) == "function" and head.Parent then
                            local pl = Players:GetPlayerFromCharacter(head.Parent)
                            isTeam = pl and TeamCheck.IsTeammate(pl) or false
                        end
                        local name = (head.Parent and head.Parent.Name) or "model"
                        infoStr = infoStr .. string.format("Target=%s | screen=%.1f | world=%.1f | tz=%.1f | fov=%.1f | useTZ=%s | occluded=%s | team=%s", name, screenDist or 0, (worldDist or 0), (targetZone or 0), (fovMax or 0), (useTargetZone and "Y" or "N"), (occluded and "Y" or "N"), (isTeam and "Y" or "N"))
                    else
                        infoStr = infoStr .. string.format("no target | tz=%.1f | fov=%.1f | useTZ=%s", (targetZone or 0), (fovMax or 0), (useTargetZone and "Y" or "N"))
                    end
                    return infoStr
                end)
                if okInfo and info and aimbotInfoLabel then pcall(function() aimbotInfoLabel.Set(info) end) end
            end
        end

        if drawCircle and drawEnabled then
            pcall(function()
                local vs = cam.ViewportSize
                drawCircle.Position = Vector2.new(vs.X * 0.5, vs.Y * 0.5)
                drawCircle.Radius = fovMax
                drawCircle.Visible = true
            end)
        elseif drawCircle then
            pcall(function() drawCircle.Visible = false end)
        end
    end

    local function startLoop()
        if loopActive then return end
        loopActive = true
        _aim_lastTime = nil
        local cc = getCameraController()
        local priority = (cc and type(cc.GetRenderstepPriority) == "function" and (cc:GetRenderstepPriority() - 1)) or 199
        pcall(function() RunService:UnbindFromRenderStep(AIMBOT_BIND_NAME) end)
        RunService:BindToRenderStep(AIMBOT_BIND_NAME, priority, stepAimbot)
    end

    local function stopLoop()
        if not loopActive then return end
        loopActive = false
        _aim_lastTime = nil
        pcall(function() RunService:UnbindFromRenderStep(AIMBOT_BIND_NAME) end)
    end

    inputConnBegin = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            leftDown = true
            startLoop()
        end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            -- handled by KeybindAPI OnActivate; no direct compare here
        end
    end)

    inputConnEnd = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            leftDown = false
            persistentTarget = nil
            if not leftDown then stopLoop() end
        end
    end)

    RegisterUnload(function()
        safeDisconnect(inputConnBegin)
        safeDisconnect(inputConnEnd)
        stopLoop()
        safeDisconnect(fovDrawConn)
        if drawCircle and drawCircle.Remove then pcall(function() drawCircle:Remove() end) end
        if playerRemoveConn and playerRemoveConn.Disconnect then pcall(function() playerRemoveConn:Disconnect() end) end
        for p,_ in pairs(teammateCache) do teammateCache[p] = nil end
        if playerCharConns then
            for p, conn in pairs(playerCharConns) do
                pcall(function() if conn and conn.Disconnect then conn:Disconnect() end end)
                playerCharConns[p] = nil
            end
        end
    end)
    Aimbot.Start = startLoop
    Aimbot.Stop = stopLoop
    Aimbot.ForceActive = false
    Aimbot.IsEnabled = function()
        local api = ToggleAPI[C.aimbotToggle]
        return api and api.Get and api.Get()
    end
    Aimbot.Trigger = function()
        if persistentTarget and persistentTarget.model then
            if not Aimbot.IsAlive(persistentTarget.model) then
                pcall(function() Aimbot.ClearPersistentTarget() end)
                return
            end
        end
        Aimbot.ForceActive = true
        pcall(function() Aimbot.Start() end)
    end
    Aimbot.Release = function()
        Aimbot.ForceActive = false
        pcall(function() Aimbot.Stop() end)
    end
    Aimbot.GetPersistentTarget = function()
        return persistentTarget
    end
    Aimbot.HasPersistentTarget = function()
        return persistentTarget ~= nil
    end
    Aimbot.SetPersistentTarget = function(model)
        if not model then return end
        if not Aimbot.IsAlive(model) then return end
        persistentTarget = { model = model, player = Players:GetPlayerFromCharacter(model), lastPos = (model:FindFirstChild("Head") and model:FindFirstChild("Head").Position) or (model.PrimaryPart and model.PrimaryPart.Position), t = tick() }
        if Aimbot then Aimbot.PersistentTarget = persistentTarget end
    end

    Aimbot.IsAlive = function(target)
        local Players = game:GetService("Players")
        local ok, hum
        if type(target) == "string" then
            local pl = Players:FindFirstChild(target)
            if not pl or not pl.Character then return false end
            ok, hum = pcall(function() return pl.Character:FindFirstChildOfClass("Humanoid") end)
        elseif typeof(target) == "Instance" then
            if target:IsA("Player") or target:IsA("PlayerInstance") then
                local pl = target
                if pl.Character then ok, hum = pcall(function() return pl.Character:FindFirstChildOfClass("Humanoid") end) end
            elseif target:IsA("Model") then
                ok, hum = pcall(function() return target:FindFirstChildOfClass("Humanoid") end)
            else
                return false
            end
        elseif type(target) == "table" and target.model then
            ok, hum = pcall(function() return target.model:FindFirstChildOfClass("Humanoid") end)
        else
            return false
        end
        if not ok then return false end
        if not hum then return false end
        if hum.Health == nil then return true end
        return (hum.Health > 0)
    end
    Aimbot.ClearPersistentTarget = function()
        persistentTarget = nil
        if Aimbot then Aimbot.PersistentTarget = nil end
    end
end

-- ** Aimbot Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Target Behind Walls Logic Starts Here ** 

targetBehindWallsEnabled = false
do
    local ok, tApi = pcall(function() return ToggleAPI[C.targetBehindWallsToggle] end)
    if ok and tApi then
        pcall(function() targetBehindWallsEnabled = tApi.Get and tApi.Get() or false end)
        local prev = tApi.OnToggle
        tApi.OnToggle = function(state)
            if prev then pcall(prev, state) end
            targetBehindWallsEnabled = not not state
        end
    end
end


-- ** Target Behind Walls Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Aim Lock Keybind Logic Starts Here ** --
do
    local KEY_CONFIG = "combat.aimLockKey"

    local api = KeybindAPI[C.aimLockKeybind]
    if api then
        local saved = GetConfig(KEY_CONFIG, "Q")
        if type(saved) == "string" and Enum.KeyCode[saved] and api.Set then api.Set(Enum.KeyCode[saved]) end

        api.OnBind = function(k)
            local name = nil
            if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
            if name then SetConfig(KEY_CONFIG, name) end
        end

        local releaseConn
        api.OnActivate = function()
            if api.IsDisabled and api.IsDisabled() then return end
            if Aimbot then
                Aimbot.ForceActive = true
                Aimbot.Start()
            end
            if releaseConn and releaseConn.Disconnect then releaseConn:Disconnect() end
            releaseConn = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
                local bound = api.Get and api.Get()
                if bound and input.KeyCode == bound then
                    if Aimbot then Aimbot.ForceActive = false end
                    local leftHeld = false
                    if UserInputService.IsMouseButtonPressed then
                        leftHeld = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    end
                    if not leftHeld then if Aimbot then Aimbot.Stop() end end
                    if releaseConn and releaseConn.Disconnect then releaseConn:Disconnect() end
                    releaseConn = nil
                end
            end)
        end

        RegisterUnload(function()
            if releaseConn and releaseConn.Disconnect then releaseConn:Disconnect() end
            releaseConn = nil
            if Aimbot then
                Aimbot.ForceActive = false
                if type(Aimbot.Stop) == "function" then Aimbot.Stop() end
            end
            api.OnActivate = nil
            api.OnBind = nil
        end)
    end

end
-- ** Aim Lock Keybind Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Show Enemy Weapons Logic Starts Here **

do
    local LocalPlayer = Players.LocalPlayer
    local ViewModels = workspace:FindFirstChild("ViewModels")
    
    if not ViewModels then
        return
    end
    
    local isEnabled = false
    local labels = {}
    local lastUpdate = 0
    local updateInterval = 0.2
    local FirstPersonCache = nil
    local firstPersonCacheTime = 0

    local labelContainer = Instance.new("Frame")
    labelContainer.Name = "EnemyWeaponLabels"
    labelContainer.Size = UDim2.new(0, 200, 0, 140)
    labelContainer.Position = UDim2.new(1, -220, 0, 24)
    labelContainer.AnchorPoint = Vector2.new(0, 0)
    labelContainer.BackgroundColor3 = COLORS.panel
    labelContainer.BackgroundTransparency = 0.04
    labelContainer.Visible = false
    labelContainer.Parent = gui

    local containerCorner = Instance.new("UICorner") containerCorner.CornerRadius = UDim.new(0,6) containerCorner.Parent = labelContainer
    local containerStroke = Instance.new("UIStroke") containerStroke.Color = COLORS.divider containerStroke.Transparency = 0.8 containerStroke.Thickness = 1 containerStroke.Parent = labelContainer

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = labelContainer
    
    local function extractWeaponName(modelName)
        local parts = string.split(modelName, " - ")
        if #parts >= 3 then
            return parts[3]
        elseif #parts >= 2 then
            return parts[2]
        end
        return modelName
    end

    local function extractBaseWeaponName(modelName)
        -- ClientViewModel formats Model.Name as: PlayerName .. " - " .. ClientItem.Name .. " - " .. ViewModel.Name
        local parts = string.split(modelName, " - ")
        if #parts >= 2 and parts[2] ~= "" then
            return parts[2]
        end
        return nil
    end

    local function normalizeWeaponName(rawName, modelName)
        if type(modelName) == "string" then
            local baseFromModel = extractBaseWeaponName(modelName)
            if baseFromModel then
                return ResolveWeaponName(baseFromModel)
            end
        end
        return ResolveWeaponName(rawName)
    end
    
    local function extractPlayerName(modelName)
        local parts = string.split(modelName, " - ")
        if #parts >= 1 then
            return parts[1]
        end
        return "Unknown"
    end
    
    local function createWeaponLabel(playerName)
        local label = Instance.new("TextLabel")
        label.Name = "WeaponLabel_" .. playerName
        label.Size = UDim2.new(1, 0, 0, 26)
        label.BackgroundColor3 = COLORS.panelAlt or Color3.fromRGB(18,18,18)
        label.BackgroundTransparency = 0
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.TextColor3 = COLORS.text
        label.Text = ""
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.LayoutOrder = #labelContainer:GetChildren()
        label.Visible = false
        label.Parent = labelContainer

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = label

        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 8)
        padding.PaddingRight = UDim.new(0, 8)
        padding.Parent = label

        local stroke = Instance.new("UIStroke")
        stroke.Color = COLORS.divider
        stroke.Thickness = 1
        stroke.Transparency = 0.85
        stroke.Parent = label

        return label
    end
    
    local function updateWeaponDisplay()
        if not isEnabled then return end
        
        local currentTime = tick()
        if currentTime - lastUpdate < updateInterval then return end
        lastUpdate = currentTime
        
        local activePlayers = {}
        
        for _, weapon in pairs(ViewModels:GetChildren()) do
            if weapon:IsA("Model") then
                local playerName = extractPlayerName(weapon.Name)
                local weaponName = extractWeaponName(weapon.Name)
                
                if playerName == LocalPlayer.Name then
                    continue
                end
                
                local player = Players:FindFirstChild(playerName)
                if not player then
                    continue
                end

                local isTeammate = false
                if TeamCheck and type(TeamCheck.IsTeammate) == "function" then
                    pcall(function() isTeammate = TeamCheck.IsTeammate(player) end)
                end
                if isTeammate then
                    continue
                end
                
                local displayName = normalizeWeaponName(weaponName, weapon.Name)
                activePlayers[playerName] = displayName
                
                if not labels[playerName] then
                    labels[playerName] = createWeaponLabel(playerName)
                end
                
                local label = labels[playerName]
                label.Text = playerName .. " | " .. displayName
                label.Visible = true
            end
        end
        
        for playerName, label in pairs(labels) do
            if not activePlayers[playerName] then
                label.Visible = false
            end
        end
    end
    
    local function enableWeaponDisplay()
        if isEnabled then return end
        
        isEnabled = true
        labelContainer.Visible = true
        
        local updateConnection = RunService.Heartbeat:Connect(updateWeaponDisplay)
        
        UI.RegisterUnload(function()
            isEnabled = false
            labelContainer.Visible = false
            updateConnection:Disconnect()
            for _, label in pairs(labels) do
                label:Destroy()
            end
            labels = {}
            if labelContainer and labelContainer.Parent then
                labelContainer:Destroy()
            end
        end)
    end
    
    local function disableWeaponDisplay()
        if not isEnabled then return end
        
        isEnabled = false
        labelContainer.Visible = false
        for _, label in pairs(labels) do
            label.Visible = false
        end
    end
    
    local function onToggleChanged(state)
        if state then
            enableWeaponDisplay()
        else
            disableWeaponDisplay()
        end
    end
    
    local initialEnabled = GetConfig("visuals.showEnemyWeapons", false)
    onToggleChanged(initialEnabled)
    
    local toggleAPI = ToggleAPI[C.showEnemyWeaponsToggle]
    if toggleAPI then
        local prev = toggleAPI.OnToggle
        toggleAPI.OnToggle = function(state)
            if prev then pcall(prev, state) end
            onToggleChanged(state)
        end
    end

    local function GetEnemyHeldWeapon(playerOrName)
        local target = playerOrName
        if type(target) == "string" then target = Players:FindFirstChild(target) end
        if not target or target == LocalPlayer then return nil end
        for _, vm in ipairs(ViewModels:GetChildren()) do
            if vm:IsA("Model") then
                local pn = extractPlayerName(vm.Name)
                if pn == target.Name then
                    local raw = extractWeaponName(vm.Name)
                    local norm = normalizeWeaponName(raw, vm.Name)
                    return norm, raw, vm
                end
            end
        end
        local eqName, eqSkin = GetFighterEquippedWeapon(target)
        if eqName then
            return eqName, eqSkin or eqName, nil
        end
        return nil
    end

    local function GetAllEnemyHeldWeapons()
        local out = {}
        for _, vm in ipairs(ViewModels:GetChildren()) do
            if vm:IsA("Model") then
                local pn = extractPlayerName(vm.Name)
                local raw = extractWeaponName(vm.Name)
                out[pn] = { Normalized = normalizeWeaponName(raw, vm.Name), Raw = raw }
            end
        end
        return out
    end

    local function GetLocalPlayerHeldWeapon()
        if not LocalPlayer then return nil end
        local now = tick()
        if not FirstPersonCache or (now - firstPersonCacheTime) > 0.2 then
            FirstPersonCache = ViewModels:FindFirstChild("FirstPerson")
            firstPersonCacheTime = now
        end
        if FirstPersonCache then
            for _, child in ipairs(FirstPersonCache:GetChildren()) do
                if child:IsA("Model") then
                    local raw = extractWeaponName(child.Name)
                    local norm = normalizeWeaponName(raw, child.Name)
                    return norm, raw, child
                end
            end
        end
        local eqName, eqSkin = GetFighterEquippedWeapon(LocalPlayer)
        if eqName then
            return eqName, eqSkin or eqName, nil
        end
        return nil
    end

    pcall(function()
        if UI then
            UI.ShowEnemyWeapons = UI.ShowEnemyWeapons or {}
            UI.ShowEnemyWeapons.GetEnemyHeldWeapon = GetEnemyHeldWeapon
            UI.ShowEnemyWeapons.GetAllEnemyHeldWeapons = GetAllEnemyHeldWeapons
            UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon = GetLocalPlayerHeldWeapon
        end
    end)
end

-- ** Show Enemy Weapons Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Sixth Sense Logic Starts Here ** --

-- ** Subspace Tripmine Detection

do
    local labels = {}
    local labelCount = 0
    local childAddedConn, childRemovedConn, renderConn
    local pendingQueue = {}
    local pendingSet = {}
    local queueConn = nil
    local PROCESS_BATCH = 50
    local displayName = ("Subspace_Tripmine"):gsub("_"," ")
    local MAX_LABELS = 50
    local MAX_DIST = 300

    local function isTripminePart(part)
        if not part or not part:IsA("BasePart") then return false end
        local vm = Workspace:FindFirstChild("ViewModels")
        if vm and part:IsDescendantOf(vm) then return false end
        local cam = Workspace.CurrentCamera
        if cam and part:IsDescendantOf(cam) then return false end
        local name = string.lower(part.Name or "")
        if string.find(name, "tripmine") then return true end
        local anc = part:FindFirstAncestorOfClass("Model")
        if anc and string.find(string.lower(anc.Name or ""), "tripmine") then return true end
        return false
    end

    local function makeLabel(part)
        if labels[part] then return end
        if labelCount >= MAX_LABELS then return end
        if localPlayer and localPlayer.Character and part:IsDescendantOf(localPlayer.Character) then return end
        local cam = Workspace.CurrentCamera
        if cam and (part.Position - cam.CFrame.Position).Magnitude > MAX_DIST then return end

        local txt = Drawing.new("Text")
        part:SetAttribute("Rivals_Trap", true)
        part:SetAttribute("Rivals_TrapName", displayName)
        txt.Text = displayName
        txt.Size = 18
        txt.Color = (COLORS and COLORS.accent) or Color3.fromRGB(255,120,120)
        txt.Center = true
        txt.Outline = true
        txt.Visible = false
        labels[part] = txt
        labelCount = labelCount + 1
    end

    local function removeLabel(part)
        local d = labels[part]
        if not d then return end
        if d.Remove then d:Remove() end
        labels[part] = nil
        labelCount = labelCount - 1
        if part.SetAttribute then
            part:SetAttribute("Rivals_Trap", nil)
            part:SetAttribute("Rivals_TrapName", nil)
        end
    end

    local function scanAndCreate()
        local descs = Workspace:GetDescendants()
        task.spawn(function()
            for i = 1, #descs do
                if labelCount >= MAX_LABELS then break end
                local obj = descs[i]
                if obj and obj:IsA("BasePart") and isTripminePart(obj) then
                    if not pendingSet[obj] and not labels[obj] then
                        pendingSet[obj] = true
                        pendingQueue[#pendingQueue + 1] = obj
                    end
                end
                if (i % PROCESS_BATCH) == 0 then task.wait() end
            end
        end)
    end

    local function onDescendantAdded(desc)
        if desc:IsA("BasePart") then
            if isTripminePart(desc) and not pendingSet[desc] and not labels[desc] then
                pendingSet[desc] = true
                pendingQueue[#pendingQueue + 1] = desc
            end
        else
            task.spawn(function()
                for _, d in ipairs(desc:GetDescendants()) do
                    if labelCount >= MAX_LABELS then break end
                    if d:IsA("BasePart") and isTripminePart(d) and not pendingSet[d] and not labels[d] then
                        pendingSet[d] = true
                        pendingQueue[#pendingQueue + 1] = d
                    end
                end
            end)
        end
    end

    local function onDescendantRemoving(desc)
        if desc:IsA("BasePart") then
            removeLabel(desc)
        else
            for _, d in ipairs(desc:GetDescendants()) do
                if d:IsA("BasePart") then removeLabel(d) end
            end
        end
    end

    local function enable()
        if renderConn then return end
        scanAndCreate()
        childAddedConn = Workspace.DescendantAdded:Connect(onDescendantAdded)
        if Workspace.DescendantRemoving then childRemovedConn = Workspace.DescendantRemoving:Connect(onDescendantRemoving) end
        if not queueConn then
            queueConn = RunService.Heartbeat:Connect(function()
                if labelCount >= MAX_LABELS then return end
                local cam = Workspace.CurrentCamera
                local camPos = cam and cam.CFrame.Position or nil
                local toProcess = math.min(PROCESS_BATCH, #pendingQueue)
                for i = 1, toProcess do
                    local part = table.remove(pendingQueue, 1)
                    if part then pendingSet[part] = nil end
                    if not part or not part.Parent then
                    else
                        if isTripminePart(part) and not (camPos and (part.Position - camPos).Magnitude > MAX_DIST) then
                            makeLabel(part)
                        end
                    end
                    if labelCount >= MAX_LABELS then break end
                end
            end)
        end
        renderConn = RunService.RenderStepped:Connect(function()
            local cam = Workspace.CurrentCamera
            if not cam then
                for _, d in pairs(labels) do d.Visible = false end
                return
            end
            local camPos = cam.CFrame.Position
            for part, draw in pairs(labels) do
                if not part or not part.Parent then
                    removeLabel(part)
                else
                    local p, onScreen = cam:WorldToViewportPoint(part.Position)
                    if not onScreen or p.Z <= 0 or (part.Position - camPos).Magnitude > MAX_DIST then
                        draw.Visible = false
                    else
                        local dist = (part.Position - camPos).Magnitude
                        local ratio = math.clamp(50 / math.max(dist, 1), 0.125, 1)
                        draw.Size = math.floor(math.clamp(math.floor(32 * ratio), 12, 32))
                        draw.Position = Vector2.new(p.X, p.Y)
                        draw.Visible = true
                    end
                end
            end
        end)
    end

    local function disable()
        if renderConn then renderConn:Disconnect() renderConn = nil end
        if childAddedConn then childAddedConn:Disconnect() childAddedConn = nil end
        if childRemovedConn then childRemovedConn:Disconnect() childRemovedConn = nil end
        if queueConn then queueConn:Disconnect() queueConn = nil end
        pendingQueue = {}
        for p, _ in pairs(labels) do removeLabel(p) end
        labels = {}
        labelCount = 0
    end

    if GetConfig("combat.sixthSense", false) then enable() end

    local api = ToggleAPI and ToggleAPI[C.sixthSenseToggle]
    if api then
        local prev = api.OnToggle
        api.OnToggle = function(state)
            if prev then prev(state) end
            if state then enable() else disable() end
        end
        api.Set(GetConfig("combat.sixthSense", false))
    end

    if UI and type(UI.RegisterUnload) == "function" then
        UI.RegisterUnload(disable)
    else
        RegisterUnload(disable)
    end
end

-- ** Katana Detection

do
    local api = (UI and UI.ShowEnemyWeapons) or nil
    local katanaConn = nil
    local katanaExpiry = 0
    local KATANA_DIST = 150
    local KATANA_TIME = 1.0

    local katanaLabelApi = nil

    local function removeKatanaDraw()
        if katanaLabelApi and type(katanaLabelApi.Destroy) == "function" then
            katanaLabelApi:Destroy()
            katanaLabelApi = nil
        end
    end

    local function showKatanaMessage()
        if UI.TopLabel and type(UI.TopLabel.New) == "function" then
            if not katanaLabelApi then
                katanaLabelApi = UI.TopLabel.New("Enemy is holding Katana!", {TextSize = 18})
                if katanaLabelApi.SetColor3 and COLORS and COLORS.accent then
                    katanaLabelApi:SetColor3(COLORS.accent)
                end
            else
                if katanaLabelApi.SetText then katanaLabelApi:SetText("Enemy is holding Katana!") end
            end
            katanaExpiry = tick() + KATANA_TIME
        end
    end

    local function checkAndHideKatana()
        if katanaLabelApi and tick() > katanaExpiry then
            katanaLabelApi:Destroy()
            katanaLabelApi = nil
        end
    end

    local function detectKatana()
        if not GetConfig("combat.sixthSense", false) then
            removeKatanaDraw()
            return
        end

        local lp = Players.LocalPlayer
        local lpchar = lp and lp.Character
        local lpRoot = lpchar and (lpchar.PrimaryPart or lpchar:FindFirstChild("HumanoidRootPart"))
        if not lpRoot then
            checkAndHideKatana()
            return
        end

        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= lp then
                local isTeam = false
                if TeamCheck and type(TeamCheck.IsTeammate) == "function" then
                    pcall(function() isTeam = TeamCheck.IsTeammate(pl) end)
                end
                if isTeam then continue end

                local norm, raw, vm
                if api and type(api.GetEnemyHeldWeapon) == "function" then
                    norm, raw, vm = api.GetEnemyHeldWeapon(pl)
                else
                    for _, m in ipairs((workspace:FindFirstChild("ViewModels") or {}):GetChildren()) do
                        if m:IsA("Model") then
                            local pn = string.split(m.Name, " - ")[1]
                            if pn == pl.Name then
                                raw = (function()
                                    local parts = string.split(m.Name, " - ")
                                    if #parts >= 3 then return parts[3] elseif #parts >= 2 then return parts[2] end
                                    return m.Name
                                end)()
                                norm = raw
                                vm = m
                                break
                            end
                        end
                    end
                end

                if raw and (string.find(string.lower(raw), "katana") or (norm and string.find(string.lower(tostring(norm)), "katana"))) then
                    local ch = pl.Character
                    if ch and ch.Parent then
                        local hrp = ch.PrimaryPart or ch:FindFirstChild("HumanoidRootPart")
                        if hrp and (lpRoot.Position - hrp.Position).Magnitude <= KATANA_DIST then
                            local dir = (lpRoot.Position - hrp.Position)
                            if dir.Magnitude > 0 then
                                local dirUnit = dir.Unit
                                local forward = hrp.CFrame.LookVector
                                local dot = forward:Dot(dirUnit)
                                if dot >= 0.3 then
                                    showKatanaMessage()
                                    return
                                end
                            end
                        end
                    end
                end
            end
        end

        checkAndHideKatana()
    end

    katanaConn = RunService.Heartbeat:Connect(detectKatana)

    local function cleanupKatana()
        if katanaConn and katanaConn.Disconnect then pcall(function() katanaConn:Disconnect() end) end
        removeKatanaDraw()
    end

    if UI and type(UI.RegisterUnload) == "function" then
        UI.RegisterUnload(cleanupKatana)
    else
        RegisterUnload(cleanupKatana)
    end
end


-- ** Sixth Sense Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Debug Config Logic Starts Here ** --
do
    local MAX_LINES = 8
    local REFRESH_RATE = 1.5 -- seconds
    local collapse = {}
    local buffer = {}
    local lastUpdate = 0
    local visible = false
    local drawBg = nil
    local drawText = nil
    local posConn = nil
    local SHIFT_LEFT = 400
    
    local hbConn

    local function fmt(v)
        if v == nil then return "nil" end
        if type(v) == "boolean" then return (v and "on" or "off") end
        if type(v) == "string" then return v end
        if type(v) == "number" then return tostring(v) end
        if typeof and typeof(v) == "EnumItem" then return v.Name end
        return tostring(v)
    end

    local keys = {}
    local function isPrimitive(val)
        local t = type(val)
        if t == "boolean" or t == "number" or t == "string" then return true end
        if typeof and typeof(val) == "EnumItem" then return true end
        return false
    end

    local function humanize(key)
        local lbl = tostring(key):gsub("[_%./]", " ")
        lbl = lbl:gsub("%s+", " ")
        lbl = lbl:gsub("^%l", string.upper)
        return lbl
    end

    local function flatten(tbl, prefix)
        prefix = prefix or ""
        if type(tbl) ~= "table" then return end
        for k,v in pairs(tbl) do
            local full = (prefix == "") and tostring(k) or (prefix .. "." .. tostring(k))
            if isPrimitive(v) then
                table.insert(keys, { key = full, label = humanize(full), cfg = v })
            elseif type(v) == "table" then
                flatten(v, full)
            end
        end
    end

    flatten(Config)
    MAX_LINES = math.min(32, math.max(8, #keys))

    local function getRuntime(entry)
        local function tryTable(t)
            if type(t) ~= "table" then return nil end
            for _, api in pairs(t) do
                if type(api) == "table" and api.Get and type(api.Get) == "function" then
                    local v = api.Get()
                    if entry.cfg == nil then
                        if v ~= nil then return v end
                    else
                        if type(v) == type(entry.cfg) then return v end
                    end
                end
            end
            return nil
        end

        local v = tryTable(ToggleAPI)
        if v == nil then v = tryTable(SliderAPI) end
        if v == nil then v = tryTable(KeybindAPI) end
        return v
    end

    local function scanConfig()
        local out = {}
        for _, e in ipairs(keys) do
            local cfgv = e.cfg
            if GetConfig then cfgv = GetConfig(e.key, nil) end
            local runtime = getRuntime(e)
            table.insert(out, {label = e.label, key = e.key, cfg = cfgv, runtime = runtime})
        end
        return out
    end

    local function makeUI()
        drawBg = Drawing.new("Square")
        drawBg.Filled = true
        drawBg.Color = COLORS.panel
        drawBg.Transparency = 0.04
        drawBg.Size = Vector2.new(320, 24 + MAX_LINES * 18)
        drawBg.Visible = false
        drawBg.ZIndex = 9998

        drawText = Drawing.new("Text")
        drawText.Size = 14
        drawText.Color = COLORS.text
        drawText.Outline = true
        drawText.Center = false
        drawText.Text = ""
        drawText.Visible = false
        drawText.ZIndex = 9999

        posConn = RunService.RenderStepped:Connect(function()
            local cam = workspace.CurrentCamera
            if cam then
                local vs = cam.ViewportSize
                local margin = 8
                local desiredW = 320
                local availW = math.max(64, vs.X - margin*2)
                local w = math.min(desiredW, availW)
                drawBg.Size = Vector2.new(w, drawBg.Size.Y)
                local x = vs.X - margin - w - SHIFT_LEFT
                local y = margin
                if x < 0 then x = margin end
                drawBg.Position = Vector2.new(x, y)
                drawText.Position = Vector2.new(x + 8, y + 2)
            else
                drawBg.Position = Vector2.new(400, 8)
                drawText.Position = Vector2.new(408, 10)
            end
        end)
    end

    local function push(msg)
        if not msg then return end
        if buffer[#buffer] == msg then
            collapse[msg] = (collapse[msg] or 1) + 1
        else
            table.insert(buffer, msg)
        end
        while #buffer > MAX_LINES do table.remove(buffer, 1) end
    end

    local function buildMessages(list)
        for _, v in ipairs(list) do
            local cfgv = v.cfg
            local runv = v.runtime

            if cfgv == nil and runv == nil then

            elseif cfgv == nil and runv ~= nil then
                push(string.format("%s not present in config; runtime is %s", v.label, fmt(runv)))

            else
                if runv == nil then
                    push(string.format("%s is %s in config, but not present at runtime", v.label, fmt(cfgv)))
                else
                    local same = false
                    if type(cfgv) == type(runv) and cfgv == runv then
                        same = true
                    else
                        if tostring(cfgv) == tostring(runv) then same = true end
                    end

                    if same then
                        push(string.format("%s is %s in config and runtime (ok)", v.label, fmt(cfgv)))
                    else
                        push(string.format("%s is %s in config, but runtime is %s ; config didn't apply", v.label, fmt(cfgv), fmt(runv)))
                    end
                end
            end
        end
    end

    local function render()
        if not drawText then return end
        local lines = {}
        for i, s in ipairs(buffer) do
            local cnt = collapse[s]
            if cnt and cnt > 1 then
                s = string.format("%s  (x%d)", s, cnt)
            end
            table.insert(lines, s)
        end
        local text = (#lines > 0) and table.concat(lines, "\n") or ""
        drawText.Text = text
        drawText.Visible = text ~= ""
        drawBg.Visible = drawText.Visible
    end

    local function refresh()
        local now = tick()
        if now - lastUpdate < REFRESH_RATE then return end
        lastUpdate = now
        collapse = {}
        buffer = {}
        local list = scanConfig()
        buildMessages(list)
        render()
    end

    local function show(b)
        if b and not drawText then makeUI() end
        if drawText then drawText.Visible = b end
        if drawBg then drawBg.Visible = b end
        visible = b
        if b and not hbConn then
            hbConn = RunService.Heartbeat:Connect(function()
                refresh()
            end)
        elseif not b and hbConn then
            hbConn:Disconnect()
            hbConn = nil
        end
    end

    do
        local foundApi = nil
        if ToggleAPI then
            for frame, api in pairs(ToggleAPI) do
                if frame and type(frame) == "userdata" and frame:IsA("Frame") then
                    for _, child in ipairs(frame:GetChildren()) do
                        if child:IsA("TextLabel") and child.Text == "Debug Config" then
                            foundApi = api
                            break
                        end
                    end
                end
                if foundApi then break end
            end
        end

        if foundApi then
            local prev = foundApi.OnToggle
            foundApi.OnToggle = function(state)
                if prev then prev(state) end
                show(not not state)
            end
            if foundApi.Get and foundApi.Get() then show(true) else show(false) end
        else
            if GetConfig and GetConfig("settings.debugConfig", false) then show(true) end
        end
    end

    RegisterUnload(function()
        if hbConn and hbConn.Disconnect then hbConn:Disconnect() end
        if posConn and posConn.Disconnect then posConn:Disconnect() end
        if drawText and drawText.Remove then drawText:Remove() end
        if drawBg and drawBg.Remove then drawBg:Remove() end
    end)
end

-- ** Debug Config Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Auto Shoot Logic Starts Here ** --

do
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")

    local autoConn = nil
    local firing = false
    local lastInFov = 0
    local FOV_MISS_TIMEOUT = 1.5

    local KEY_CONFIG = "combat.enableAutoShootKey"
    local keyConn = nil
    
    local debugLabel = makeDebugLabel("AutoShoot: OFF")
    local lastDebugMsg = nil
    local persistentEngaged = false
    local katanaBlocked = false

    -- ** Aimlock keybind config
    do
        local api = KeybindAPI[C.aimLockKeybind]
        local saved = GetConfig("combat.aimLockKey", "Q")
        if api and type(saved) == "string" and Enum.KeyCode[saved] then
            api.Set(Enum.KeyCode[saved])
        end
        if api then
            api.OnBind = function(k)
                local name = nil
                if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
                if name then SetConfig("combat.aimLockKey", name) end
            end
        end
    end

    do
        local keyApi = KeybindAPI[C.enableAutoShootKeybind]
        local saved = GetConfig(KEY_CONFIG, "Y")
        if keyApi and type(saved) == "string" and Enum.KeyCode[saved] then keyApi.Set(Enum.KeyCode[saved]) end
        if keyApi then
            keyApi.OnBind = function(k)
                local name = nil
                if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
                if name then SetConfig(KEY_CONFIG, name) end
            end
            keyApi.OnActivate = function()
                if keyApi.IsDisabled and keyApi.IsDisabled() then return end
                local now = tick()
                local last = keyApi._lastToggleTime or 0
                if now - last < 0.15 then return end
                keyApi._lastToggleTime = now
                local tApi = ToggleAPI[C.autoShootToggle]
                local cur = (tApi and tApi.Get and tApi.Get()) or GetConfig("combat.autoShoot", false)
                local newState = not cur
                if tApi and tApi.Set then
                    tApi.Set(newState)
                else
                    SetConfig("combat.autoShoot", newState)
                end
            end
            RegisterUnload(function()
                if keyApi then keyApi.OnActivate = nil end
            end)
        end
    end

    local function isHeadInFOV(headInst)
        if not headInst or not headInst.Position then return false, nil end
        local cam = workspace.CurrentCamera
        if not cam then return false, nil end
        local p = cam:WorldToViewportPoint(headInst.Position)
        if not p or p.Z <= 0 then return false, nil end
        local vs = cam.ViewportSize
        local cx, cy = vs.X * 0.5, vs.Y * 0.5
        local dx = p.X - cx
        local dy = p.Y - cy
        local dist = math.sqrt(dx*dx + dy*dy)
        local fovRadius = GetConfig("combat.aimbotFOV", 700) or 700
        return (dist <= fovRadius), dist
    end

    local function isHoldingKatana(playerOrNil)
        if not playerOrNil then return false end
        if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetEnemyHeldWeapon) == "function" then
            local ok, norm, raw = pcall(function() return UI.ShowEnemyWeapons.GetEnemyHeldWeapon(playerOrNil) end)
            if ok and (type(norm) == "string" or type(raw) == "string") then
                local sraw = (type(raw) == "string") and string.lower(raw) or ""
                local snorm = (type(norm) == "string") and string.lower(norm) or ""
                if string.find(sraw, "katana") or string.find(snorm, "katana") then
                    return true
                end
            end
        end

        return false
    end

    local function isHoldingRiotShield(playerOrNil)
        if not playerOrNil or playerOrNil == Players.LocalPlayer then
            if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon) == "function" then
                local ok, norm, raw = pcall(function() return UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon() end)
                if ok then
                    local sraw = (type(raw) == "string") and string.lower(raw) or ""
                    local snorm = (type(norm) == "string") and string.lower(norm) or ""
                    if string.find(sraw, "riot shield") or string.find(snorm, "riot shield") or string.find(sraw, "shield") or string.find(snorm, "shield") then
                        return true
                    end
                end
            end
        else
            if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetEnemyHeldWeapon) == "function" then
                local ok, norm, raw = pcall(function() return UI.ShowEnemyWeapons.GetEnemyHeldWeapon(playerOrNil) end)
                if ok then
                    local sraw = (type(raw) == "string") and string.lower(raw) or ""
                    local snorm = (type(norm) == "string") and string.lower(norm) or ""
                    if string.find(sraw, "riot shield") or string.find(snorm, "riot shield") or string.find(sraw, "shield") or string.find(snorm, "shield") then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function isVisibleToCamera(headInst)
        if not headInst or not headInst.Parent then return false end
        local cam = workspace.CurrentCamera
        if not cam then return false end
        
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Blacklist
        rp.FilterDescendantsInstances = {headInst.Parent}
        
        local origin = cam.CFrame.Position
        local direction = headInst.Position - origin
        local ray = workspace:Raycast(origin, direction, rp)
        
        if ray and ray.Instance and not ray.Instance:IsDescendantOf(headInst.Parent) then
            return false
        end
        
        return true
    end

    local function isHoldingSniper()
        if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon) == "function" then
            local ok, norm, raw = pcall(function() return UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon() end)
            if ok and norm and string.find(string.lower(norm), "sniper") then
                return true
            end
        end
        return false
    end

    local rightClickPressTime = nil
    local rightClickConn = UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            rightClickPressTime = tick()
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            rightClickPressTime = nil
        end
    end)

    local function checkAndFire()
        local autoShootEnabled = GetConfig("combat.autoShoot", false)
        if not autoShootEnabled then 
            if firing then
                mouse1release()
                firing = false
                if Aimbot then
                    Aimbot.ForceActive = false
                    Aimbot.Stop()
                end
            end
            if debugLabel then debugLabel.Set("AutoShoot: OFF (disabled)") end
            return 
        end
        
        local debugMsg = "AutoShoot: Scanning..."
        local found = nil
        local persistentEnabled = GetConfig("combat.persistentAimbot", false)

        if not found then
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= Players.LocalPlayer then
                    local isTeam = false
                    if TeamCheck and type(TeamCheck.IsTeammate) == "function" then
                        isTeam = TeamCheck.IsTeammate(pl)
                    end
                    if isTeam then continue end

                    local char = pl.Character
                    if not char then continue end
                    local okAlive, aliveRes = pcall(function() return Aimbot.IsAlive(char) end)
                    if not okAlive or not aliveRes then continue end

                    local headInst = char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
                    if not headInst then continue end

                    local inFov, screenDist = isHeadInFOV(headInst)

                    if inFov then
                        debugMsg = "AutoShoot: " .. pl.Name .. " in FOV (dist=" .. tostring(math.floor(screenDist or 0)) .. ")"
                        local isVis = isVisibleToCamera(headInst)
                        if isVis then
                            found = {player = pl, head = headInst}
                            debugMsg = "AutoShoot: TARGET LOCKED - " .. pl.Name
                            break
                        else
                            debugMsg = "AutoShoot: " .. pl.Name .. " blocked by geometry"
                        end
                    end
                end
            end
        end

        if not found then
            local persistentEnabled = GetConfig("combat.persistentAimbot", false)
            if persistentEnabled and Aimbot and type(Aimbot.GetPersistentTarget) == "function" then
                local pt = Aimbot.GetPersistentTarget()
                if pt and pt.model and pt.model.Parent then
                    local headInst = pt.model:FindFirstChild("Head") or pt.model:FindFirstChild("UpperTorso") or pt.model:FindFirstChild("HumanoidRootPart")
                    if headInst and headInst.Position then
                        local pl = pt.player or Players:GetPlayerFromCharacter(pt.model)
                        local isTeam = false
                        if pl and TeamCheck and type(TeamCheck.IsTeammate) == "function" then
                            isTeam = TeamCheck.IsTeammate(pl)
                        end
                        if not isTeam then
                            local isVis = isVisibleToCamera(headInst)
                            if isVis then
                                found = {player = pl, head = headInst}
                                debugMsg = "AutoShoot: PERSISTENT TARGET LOCKED (out of FOV)"
                                if persistentEnabled and Aimbot and not persistentEngaged then
                                    persistentEngaged = true
                                    if type(Aimbot.SetPersistentTarget) == "function" then
                                        Aimbot.SetPersistentTarget(headInst.Parent)
                                    end
                                    if type(Aimbot.Trigger) == "function" then
                                        Aimbot.Trigger()
                                    end
                                end
                            else
                                if firing then
                                    mouse1release()
                                    firing = false
                                    if Aimbot then
                                        Aimbot.ForceActive = false
                                        Aimbot.Stop()
                                    end
                                end
                                debugMsg = "AutoShoot: Persistent target blocked by geometry"
                            end
                        else
                            debugMsg = "AutoShoot: Persistent target is teammate"
                        end
                    end
                end
            end
        end

        if found then
            lastInFov = tick()
            local localPlayerHasShield = false
            pcall(function() localPlayerHasShield = isHoldingRiotShield(Players.LocalPlayer) end)

            local holdingKat = false
            local holdingShield = false
            pcall(function() holdingKat = isHoldingKatana(found.player) end)
            pcall(function() holdingShield = isHoldingRiotShield(found.player) end)

            local holdingSpray = false
            pcall(function()
                if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon) == "function" then
                    local ok, norm, raw = pcall(function() return UI.ShowEnemyWeapons.GetLocalPlayerHeldWeapon() end)
                    if ok and norm and string.find(string.lower(norm), "spray") then
                        holdingSpray = true
                    end
                end
            end)

            local shouldBlock = (holdingKat or holdingShield or localPlayerHasShield) and not holdingSpray

            if shouldBlock then
                katanaBlocked = true
                local reason = ""
                if localPlayerHasShield then
                    reason = "Local player has Riot Shield"
                elseif holdingShield then
                    reason = "Target has Riot Shield"
                else
                    reason = "Target has Katana"
                end
                debugMsg = "AutoShoot: " .. reason .. " — Aim lock only: " .. (found.player and found.player.Name or "unknown")
                -- ** now trigger aimlock
                if Aimbot then
                    if type(Aimbot.SetPersistentTarget) == "function" then
                        pcall(function() Aimbot.SetPersistentTarget(found.head.Parent) end)
                        persistentEngaged = true
                    end
                    if type(Aimbot.Trigger) == "function" then
                        pcall(Aimbot.Trigger)
                    else
                        Aimbot.ForceActive = true
                        pcall(function() Aimbot.Start() end)
                    end
                end
                if firing then mouse1release(); firing = false end
            else
                katanaBlocked = false
                
                local holdingSniper = false
                pcall(function() holdingSniper = isHoldingSniper() end)
                
                if holdingSniper then
                    if Aimbot then
                        if type(Aimbot.SetPersistentTarget) == "function" then
                            pcall(function() Aimbot.SetPersistentTarget(found.head.Parent) end)
                            persistentEngaged = true
                        end
                        if type(Aimbot.Trigger) == "function" then
                            pcall(Aimbot.Trigger)
                        else
                            Aimbot.ForceActive = true
                            Aimbot.Start()
                        end
                    end
                    
                    if rightClickPressTime == nil then
                        debugMsg = "AutoShoot: Sniper - Aimlock active, waiting for right-click on " .. found.player.Name
                        if firing then mouse1release(); firing = false end
                    else
                        local timeSinceClick = tick() - rightClickPressTime
                        if timeSinceClick < 0.2 then
                            debugMsg = "AutoShoot: Sniper - Right-click delay (" .. string.format("%.2f", timeSinceClick) .. "s)"
                            if firing then mouse1release(); firing = false end
                        else
                            if not firing then
                                firing = true
                                debugMsg = "AutoShoot: FIRING (Sniper) at " .. found.player.Name
                                mouse1press()
                            else
                                debugMsg = "AutoShoot: Holding fire (Sniper) on " .. found.player.Name
                            end
                        end
                    end
                else
                    if not firing then
                        firing = true
                        debugMsg = "AutoShoot: FIRING at " .. found.player.Name
                        if Aimbot then
                            if type(Aimbot.SetPersistentTarget) == "function" then
                                pcall(function() Aimbot.SetPersistentTarget(found.head.Parent) end)
                                persistentEngaged = true
                            end
                            if type(Aimbot.Trigger) == "function" then
                                pcall(Aimbot.Trigger)
                            else
                                Aimbot.ForceActive = true
                                Aimbot.Start()
                            end
                        end
                        mouse1press()
                    else
                        debugMsg = "AutoShoot: Holding fire on " .. found.player.Name
                        if Aimbot then
                            if type(Aimbot.SetPersistentTarget) == "function" then
                                pcall(function() Aimbot.SetPersistentTarget(found.head.Parent) end)
                                persistentEngaged = true
                            end
                            if type(Aimbot.Trigger) == "function" then
                                pcall(Aimbot.Trigger)
                            else
                                Aimbot.ForceActive = true
                                Aimbot.Start()
                            end
                        end
                    end
                end
            end
        else
            if firing then
                mouse1release()
                firing = false
                debugMsg = "AutoShoot: Released fire"
                if Aimbot then
                    Aimbot.ForceActive = false
                    Aimbot.Stop()
                    if type(Aimbot.ClearPersistentTarget) == "function" then
                        pcall(Aimbot.ClearPersistentTarget)
                    end
                end
                if persistentEngaged then
                    persistentEngaged = false
                end
            else
                debugMsg = "AutoShoot: Waiting for target"
                if Aimbot then
                    Aimbot.ForceActive = false
                    Aimbot.Stop()
                    if type(Aimbot.ClearPersistentTarget) == "function" then
                        pcall(Aimbot.ClearPersistentTarget)
                    end
                end
                if persistentEngaged then
                    persistentEngaged = false
                end
            end
        
        end
        if debugLabel and debugMsg ~= lastDebugMsg then debugLabel.Set(debugMsg) lastDebugMsg = debugMsg end
    end

    if not (KeybindAPI and KeybindAPI[C.enableAutoShootKeybind] and type(KeybindAPI[C.enableAutoShootKeybind].OnActivate) == "function") then
        keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local bound = GetConfig(KEY_CONFIG, "Y")
            local target = bound and Enum.KeyCode[bound]
            if target and input.KeyCode == target then
                local currentState = GetConfig("combat.autoShoot", false)
                local newState = not currentState
                if type(SetConfig) == "function" then SetConfig("combat.autoShoot", newState) end
                local api = ToggleAPI[C.autoShootToggle]
                if api and api.Set then api.Set(newState) end
            end
        end)
    end

    local api = ToggleAPI[C.autoShootToggle]
    if api then
        pcall(function()
            if api.Get and api.Get() and not autoConn then autoConn = RunService.Heartbeat:Connect(checkAndFire) end
        end)
        local p = api.OnToggle
        api.OnToggle = function(state)
            if type(p) == "function" then p(state) end
            makeNotification(state and "Auto-Shoot is ON" or "Auto-Shoot is OFF", 3, nil, "AutoShootToggle")
            if state then
                if not autoConn then autoConn = RunService.Heartbeat:Connect(checkAndFire) end
                if debugLabel then debugLabel.Set("AutoShoot: ON") end
            else
                if autoConn then autoConn:Disconnect() autoConn = nil end
                if firing then mouse1release() firing = false end
                if Aimbot then
                    Aimbot.ForceActive = false
                    pcall(function() Aimbot.Stop() end)
                    if type(Aimbot.ClearPersistentTarget) == "function" then
                        pcall(Aimbot.ClearPersistentTarget)
                    end
                end
                persistentEngaged = false
                if debugLabel then debugLabel.Set("AutoShoot: OFF") end
            end
        end
    end

    RegisterUnload(function()
        if autoConn and autoConn.Disconnect then autoConn:Disconnect() end
        if keyConn and keyConn.Disconnect then keyConn:Disconnect() end
        if firing then mouse1release() end
        if debugLabel and debugLabel.Destroy then debugLabel.Destroy() end
    end)
end

-- ** Auto Shoot Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** No-Clip Logic Starts Here ** --

do
    local noclipEnabled = false
    local player = Players.LocalPlayer
    local currentKeybind = Enum.KeyCode.N
    local toggleApi = ToggleAPI[C.noclipToggle]
    local originalCollisionStates = {}
    local charAddedConn = nil
    local noclipLoopConn = nil
    
    local function getBodyParts()
        if not player or not player.Character then return {} end
        local char = player.Character
        local parts = {}
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                table.insert(parts, part)
            end
        end
        return parts
    end

    local function setNoclip(enabled)
        noclipEnabled = enabled
        
        if enabled then
            originalCollisionStates = {}
            local parts = getBodyParts()
            for _, part in ipairs(parts) do
                if part then
                    originalCollisionStates[part] = part.CanCollide
                    part.CanCollide = false
                end
            end
            
            if not noclipLoopConn then
                noclipLoopConn = RunService.Heartbeat:Connect(function()
                    if not noclipEnabled or not player or not player.Character then return end
                    
                    local parts = getBodyParts()
                    for _, part in ipairs(parts) do
                        if part then
                            if not originalCollisionStates[part] then
                                originalCollisionStates[part] = part.CanCollide
                            end
                            if part.CanCollide then
                                part.CanCollide = false
                            end
                        end
                    end
                end)
            end
        else
            if noclipLoopConn then
                noclipLoopConn:Disconnect()
                noclipLoopConn = nil
            end
            
            for part, originalState in pairs(originalCollisionStates) do
                if part and part.Parent then
                    part.CanCollide = originalState
                end
            end
            originalCollisionStates = {}
        end
        
        makeNotification(enabled and "Noclip is ON" or "Noclip is OFF", 3)
        SetConfig("rage.noclip", enabled)
    end

    if toggleApi then
        toggleApi.OnToggle = function(state) setNoclip(state) end
    end

    do
        local keyApi = KeybindAPI[C.noclipKeybind]
        local saved = GetConfig("rage.noclipKeybind", "N")
        if keyApi and type(saved) == "string" and Enum.KeyCode[saved] and keyApi.Set then keyApi.Set(Enum.KeyCode[saved]) end
        if keyApi then
            keyApi.OnBind = function(k)
                local name = nil
                if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
                if name then SetConfig("rage.noclipKeybind", name) end
            end
            keyApi.OnActivate = function()
                if keyApi.IsDisabled and keyApi.IsDisabled() then return end
                local currentState = GetConfig("rage.noclip", false)
                local newState = not currentState
                SetConfig("rage.noclip", newState)
                if toggleApi and toggleApi.Set then toggleApi.Set(newState) end
            end
            RegisterUnload(function()
                if keyApi then keyApi.OnActivate = nil end
            end)
        end
    end

    local function onCharacterAdded(char)
        originalCollisionStates = {}
        
        if noclipEnabled then
            for _, part in ipairs(char:GetDescendants()) do
                if part and part:IsA("BasePart") then
                    originalCollisionStates[part] = part.CanCollide
                    part.CanCollide = false
                end
            end
        end
    end
    if player then
        pcall(function()
            charAddedConn = player.CharacterAdded:Connect(onCharacterAdded)
        end)
    end

    do
        local savedState = GetConfig("rage.noclip", false)
        if toggleApi and toggleApi.Set then
            local prev = toggleApi.OnToggle
            toggleApi.OnToggle = nil
            pcall(toggleApi.Set, savedState)
            toggleApi.OnToggle = prev
        end
    end

    RegisterUnload(function()
        setNoclip(false)
        if charAddedConn then charAddedConn:Disconnect() end
        if noclipLoopConn then noclipLoopConn:Disconnect() end
    end)
end


-- ** No-Clip Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Stick to Target Logic Starts Here ** --

do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")

    local LocalPlayer = Players.LocalPlayer
    local stickEnabled = false
    local stickConn = nil
    
    local stickTarget = nil
    local respawnConns = {}
    local respawnWatcherActive = false
    local MAX_DISTANCE = 300 -- lower this if u tp to lobby
    local BEHIND_DISTANCE = 6 -- studs behind target

    local function isValidTarget(pl)
        if not pl or pl == LocalPlayer then return false end
        if not pl.Character then return false end
        local pp = pl.Character.PrimaryPart or pl.Character:FindFirstChild("HumanoidRootPart")
        if not pp or not pp.Parent then return false end
        local humanoid = pl.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid or type(humanoid.Health) ~= "number" then return false end
        if humanoid.Health <= 0 then return false end
        return true
    end

    local function isEnemyByTeamCheck(pl)
        if not pl or pl == LocalPlayer then return false end
        if TeamCheck then
            if type(TeamCheck.IsEnemy) == "function" then
                local ok, res = pcall(TeamCheck.IsEnemy, pl)
                if ok then return not not res end
                return nil
            elseif type(TeamCheck.IsTeammate) == "function" then
                local ok, isTeam = pcall(TeamCheck.IsTeammate, pl)
                if ok then return not not (not isTeam) end
                return nil
            end
        end
        return nil
    end

    local function findStickTarget()
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local look = cam.CFrame.LookVector
        local origin = cam.CFrame.Position
        local best, bestDist = nil, math.huge

        for _, pl in ipairs(Players:GetPlayers()) do
            local enemyCheck = isEnemyByTeamCheck(pl)
            if isValidTarget(pl) and enemyCheck == true then
                local pp = pl.Character.PrimaryPart or pl.Character:FindFirstChild("HumanoidRootPart")
                local toTarget = pp.Position - origin
                local dot = look:Dot(toTarget.Unit)
                if dot > 0.65 then
                    local dist = toTarget.Magnitude
                    if dist < MAX_DISTANCE and dist < bestDist then
                        best = pl
                        bestDist = dist
                    end
                end
            end
        end
        return best
    end

    local function stopRespawnWatcher()
        if not respawnWatcherActive then return end
        respawnWatcherActive = false
        for _,c in ipairs(respawnConns) do
            pcall(function() if c and c.Disconnect then c:Disconnect() end end)
        end
        respawnConns = {}
    end

    local function startRespawnWatcher()
        if respawnWatcherActive then return end
        respawnWatcherActive = true
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local function onChar(char)
                    if not p or p == LocalPlayer then return end
                    if isEnemyByTeamCheck(p) and isValidTarget(p) then
                        stickTarget = p
                        stopRespawnWatcher()
                    end
                end
                if p.Character then onChar(p.Character) end
                if p.CharacterAdded then table.insert(respawnConns, p.CharacterAdded:Connect(onChar)) end
            end
        end
        table.insert(respawnConns, Players.PlayerAdded:Connect(function(p)
            if p == LocalPlayer then return end
            local function onChar(char)
                if isEnemyByTeamCheck(p) and isValidTarget(p) then
                    stickTarget = p
                    stopRespawnWatcher()
                end
            end
            if p.Character then onChar(p.Character) end
            if p.CharacterAdded then table.insert(respawnConns, p.CharacterAdded:Connect(onChar)) end
        end))
    end

    local function isTargetHoldingKnife()
        if not stickTarget then return false end
        
        if UI and UI.ShowEnemyWeapons and type(UI.ShowEnemyWeapons.GetEnemyHeldWeapon) == "function" then
            local ok, norm, raw = pcall(function() return UI.ShowEnemyWeapons.GetEnemyHeldWeapon(stickTarget) end)
            if ok and (type(norm) == "string" or type(raw) == "string") then
                local sraw = (type(raw) == "string") and string.lower(raw) or ""
                local snorm = (type(norm) == "string") and string.lower(norm) or ""
                if string.find(sraw, "knife") or string.find(snorm, "knife") then
                    return true
                end
            end
        end
        return false
    end

    local function startStick()
        if stickConn then return end
        local lastSelect = 0
        local lastMove = 0
        local SELECT_INTERVAL = 0.25 -- seconds
        local MOVE_INTERVAL = 0 -- seconds 
        local prevHeartbeat = tick()
        local spinRotation = 0
        local isInKnifeDodgeMode = false
        local SPIN_SPEED = 12 -- radians per heartbeat
        local DODGE_DISTANCE = 15 -- studs away from target
        
        stickConn = RunService.Heartbeat:Connect(function()
            if not stickEnabled then return end
            if not LocalPlayer or not LocalPlayer.Character then return end
            local lpRoot = LocalPlayer.Character.PrimaryPart or LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not lpRoot then return end

            local now = tick()
            local dt = now - prevHeartbeat
            prevHeartbeat = now
            
            if not stickTarget and now - lastSelect >= SELECT_INTERVAL then
                stickTarget = findStickTarget()
                lastSelect = now
            end
            
            if stickTarget and (not isValidTarget(stickTarget) or not isEnemyByTeamCheck(stickTarget)) then
                stickTarget = nil
                isInKnifeDodgeMode = false
                spinRotation = 0
                return 
            end

            if not stickTarget then
                return 
            end

            if now - lastMove >= MOVE_INTERVAL then
                lastMove = now
                local tp = stickTarget.Character.PrimaryPart or stickTarget.Character:FindFirstChild("HumanoidRootPart")
                if tp and tp.Position then
                    local isHoldingKnife = isTargetHoldingKnife()

                    local backPos
                    if isHoldingKnife then
                        isInKnifeDodgeMode = true
                        spinRotation = spinRotation + SPIN_SPEED
                        
                        local pushDir = (lpRoot.Position - tp.Position).Unit
                        if pushDir.Magnitude == 0 then
                            pushDir = Vector3.new(1, 0, 0)
                        end
                        
                        backPos = tp.Position + (pushDir * DODGE_DISTANCE) + Vector3.new(0, 6.4, 0)
                    else
                        isInKnifeDodgeMode = false
                        spinRotation = 0
                        local targetPos = tp.Position + Vector3.new(0, 6.4, 0) 
                        backPos = targetPos - (tp.CFrame.LookVector.Unit * BEHIND_DISTANCE)
                    end
                    
                    local dest = CFrame.new(backPos, tp.Position)
                    
                    if isInKnifeDodgeMode then
                        dest = dest * CFrame.Angles(0, spinRotation, 0)
                    end
                    
                    if LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
                        local useSmoothing = false
                        local sToggleApi = ToggleAPI and ToggleAPI[C.useStickSmoothingToggle]
                        if sToggleApi and sToggleApi.Get then
                            useSmoothing = not not sToggleApi.Get()
                        else
                            useSmoothing = GetConfig("rage.useStickSmoothing", false)
                        end
                        if useSmoothing then
                            local intensity = nil
                            local sApi = SliderAPI and SliderAPI[C.smoothStickingSlider]
                            if sApi and sApi.Get then
                                intensity = sApi.Get()
                            else
                                intensity = GetConfig("rage.smoothStickingIntensity", 20)
                            end
                            if type(intensity) ~= "number" then intensity = 20 end
                            local alpha = math.clamp(intensity / 100, 0, 1)
                            local lerpAlpha = math.clamp(alpha * (dt * 8), 0, 1)
                            LocalPlayer.Character:SetPrimaryPartCFrame(LocalPlayer.Character.PrimaryPart.CFrame:Lerp(dest, lerpAlpha))
                        else
                            LocalPlayer.Character:SetPrimaryPartCFrame(dest)
                        end
                    end
                end
            end
        end)
    end

    local function stopStick()
        if stickConn then
            if stickConn.Disconnect then stickConn:Disconnect() end
            stickConn = nil
        end
        stickTarget = nil
        stopRespawnWatcher()
    end

    do
        local api = ToggleAPI and ToggleAPI[C.stickToToggle]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then prev(state) end
                stickEnabled = not not state
                if stickEnabled then
                    startStick()
                    makeNotification("Stick to Target is ON", 3)
                else
                    stopStick()
                    makeNotification("Stick to Target is OFF", 3)
                end
            end
            if api.Set then
                local prevOn = api.OnToggle
                api.OnToggle = nil
                pcall(api.Set, GetConfig("rage.stickToTarget", false))
                api.OnToggle = prevOn
            end
        end
    end

    do
        local keyApi = KeybindAPI and KeybindAPI[C.stickToKeybind]
        local saved = GetConfig("rage.stickToTargetKeybind", "I")
        if keyApi and type(saved) == "string" and Enum.KeyCode[saved] and keyApi.Set then keyApi.Set(Enum.KeyCode[saved]) end
        if keyApi then
            keyApi.OnBind = function(k)
                local name = nil
                if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
                if name then SetConfig("rage.stickToTargetKeybind", name) end
            end
            keyApi.OnActivate = function()
                if keyApi.IsDisabled and keyApi.IsDisabled() then return end
                local current = GetConfig("rage.stickToTarget", false)
                local newState = not current
                SetConfig("rage.stickToTarget", newState)
                local api = ToggleAPI and ToggleAPI[C.stickToToggle]
                if api and api.Set then api.Set(newState) end
            end
            RegisterUnload(function()
                if keyApi then keyApi.OnActivate = nil end
            end)
        end
    end

    RegisterUnload(function()
        stopStick()
    end)
end

-- ** Stick to Target Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Spoof Device Logic Starts Here ** --
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")

    local LOCAL_PLAYER = Players.LocalPlayer
    local interval = 1 
    local acc = 0
    local conn
    local lastSent = nil
    local remoteCache = nil

    local OPTIONS = {"PC","Phone","Controller","VR"}
    local MAP = {
        PC = "MouseKeyboard",
        Phone = "Touch",
        Controller = "Gamepad",
        VR = "VR",
    }

    local function findRemote()
        local ok, obj = pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            if not remotes then return nil end
            local replication = remotes:FindFirstChild("Replication")
            if not replication then return nil end
            local fighter = replication:FindFirstChild("Fighter")
            if not fighter then return nil end
            return fighter:FindFirstChild("SetControls")
        end)
        if ok then return obj end
        return nil
    end

    local function resolveSelection()
        local sel = nil
        if type(C.deviceSpoodDropDownList) == "table" and type(C.deviceSpoodDropDownList.Get) == "function" then
            local ok, v = pcall(C.deviceSpoodDropDownList.Get)
            if ok and v ~= nil then
                if type(v) == "string" then sel = v
                elseif type(v) == "number" then sel = OPTIONS[v]
                elseif type(v) == "table" then
                    if #v >= 1 then sel = v[1] end
                end
            end
        end
        if sel == nil and type(GetConfig) == "function" then
            local cfg = GetConfig("customization.deviceSpoof", nil)
            if type(cfg) == "string" then
                sel = cfg
            elseif type(cfg) == "number" then
                sel = OPTIONS[cfg]
            end
        end
        return sel
    end

    local function sendIfNeeded(mapped)
        if not mapped or mapped == "" then return end
        if remoteCache == nil then remoteCache = findRemote() end
        if remoteCache == nil then return end
        if lastSent == mapped then return end
        pcall(function()
            remoteCache:FireServer(mapped)
        end)
        lastSent = mapped
    end

    conn = RunService.Heartbeat:Connect(function(dt)
        acc = acc + dt
        if acc < interval then return end
        acc = acc - interval

        local sel = resolveSelection()
        if not sel then return end
        local mapped = MAP[sel] or sel
        sendIfNeeded(mapped)
    end)

    pcall(function()
        local sel = resolveSelection()
        if sel then
            local mapped = MAP[sel] or sel
            remoteCache = findRemote() or remoteCache
            if remoteCache then
                pcall(function() remoteCache:FireServer(mapped) end)
                lastSent = mapped
            end
        end
    end)

    RegisterUnload(function()
        if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
    end)
end

-- ** Spoof Device Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Fly Logic Starts Here ** --
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")

    local player = Players.LocalPlayer
    local flyEnabled = false
    local flyConn = nil
    local inputBeganConn = nil
    local inputEndedConn = nil
    local charAddedConn = nil
    local prevPlatformStand = nil
    local moveState = { W=false, A=false, S=false, D=false, Up=false, Down=false }
    local flyHeight = nil
    local flySpeed = GetConfig and GetConfig("rage.flySpeed", 20) or 20
    local flyDebugLabel = nil

    local function getSpeedFromSlider()
        if SliderAPI and SliderAPI[C.flySpeedSlider] and SliderAPI[C.flySpeedSlider].Get then
            local v = SliderAPI[C.flySpeedSlider].Get()
            if type(v) == "number" then
                flySpeed = v
                return
            end
        end
        flySpeed = GetConfig and GetConfig("rage.flySpeed", flySpeed) or flySpeed
    end

    local function setMovementFlag(key, down)
        if moveState[key] ~= nil then moveState[key] = not not down end
    end

    local function onInputBegan(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local k = input.KeyCode
        if k == Enum.KeyCode.W then setMovementFlag("W", true) end
        if k == Enum.KeyCode.S then setMovementFlag("S", true) end
        if k == Enum.KeyCode.A then setMovementFlag("A", true) end
        if k == Enum.KeyCode.D then setMovementFlag("D", true) end
        if k == Enum.KeyCode.Space then setMovementFlag("Up", true) end
        if k == Enum.KeyCode.LeftShift or k == Enum.KeyCode.RightShift then setMovementFlag("Down", true) end
    end

    local function onInputEnded(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local k = input.KeyCode
        if k == Enum.KeyCode.W then setMovementFlag("W", false) end
        if k == Enum.KeyCode.S then setMovementFlag("S", false) end
        if k == Enum.KeyCode.A then setMovementFlag("A", false) end
        if k == Enum.KeyCode.D then setMovementFlag("D", false) end
        if k == Enum.KeyCode.Space then setMovementFlag("Up", false) end
        if k == Enum.KeyCode.LeftShift or k == Enum.KeyCode.RightShift then setMovementFlag("Down", false) end
    end

    local function applyFly(dt)
        if not player or not player.Character then return end
        local root = player.Character.PrimaryPart or player.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local cam = workspace.CurrentCamera
        if not cam then return end

        local forward = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector

        local hor = Vector3.new(0,0,0)
        if moveState.W then hor = hor + Vector3.new(forward.X, 0, forward.Z) end
        if moveState.S then hor = hor - Vector3.new(forward.X, 0, forward.Z) end
        if moveState.D then hor = hor + Vector3.new(right.X, 0, right.Z) end
        if moveState.A then hor = hor - Vector3.new(right.X, 0, right.Z) end

        if flyHeight == nil then flyHeight = root.Position.Y end
        if moveState.Up then flyHeight = flyHeight + (flySpeed or 20) * dt end
        if moveState.Down then flyHeight = flyHeight - (flySpeed or 20) * dt end

        pcall(function()
            local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.PlatformStand = true end
            if root and root:IsA("BasePart") then
                root.AssemblyLinearVelocity = Vector3.new(0,0,0)
                root.Velocity = Vector3.new(0,0,0)
            end
        end)

        local horizontalMovement = Vector3.new(0,0,0)
        if hor.Magnitude > 0 then
            horizontalMovement = hor.Unit * (flySpeed or 20) * dt
        end

        local newPos = root.Position + horizontalMovement
        newPos = Vector3.new(newPos.X, flyHeight, newPos.Z)
        pcall(function()
            player.Character:SetPrimaryPartCFrame(CFrame.new(newPos, newPos + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)))
        end)
    end

    local function onCharacterAdded(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then prevPlatformStand = hum.PlatformStand end
        if flyEnabled and hum then hum.PlatformStand = true end
    end

    local function startFly()
        if flyConn then return end
        getSpeedFromSlider()
        flyConn = RunService.Heartbeat:Connect(function(dt)
            applyFly(dt)
        end)
        if player and player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                prevPlatformStand = hum.PlatformStand
                hum.PlatformStand = true
            end
            local root = player.Character.PrimaryPart or player.Character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                flyHeight = root.Position.Y
            end
        end
        if player then
            charAddedConn = player.CharacterAdded:Connect(onCharacterAdded)
        end
    end

    local function stopFly()
        if flyConn then flyConn:Disconnect(); flyConn = nil end
        if charAddedConn then charAddedConn:Disconnect(); charAddedConn = nil end
        if player and player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum and prevPlatformStand ~= nil then hum.PlatformStand = prevPlatformStand end
        end
        pcall(function() if flyDebugLabel and flyDebugLabel.Set then flyDebugLabel.Set("Fly: OFF (stop)") end end)
    end

    do
        local api = ToggleAPI and ToggleAPI[C.flyToggle]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then prev(state) end
                flyEnabled = not not state
                if flyEnabled then startFly() else stopFly() end
                pcall(function() if flyDebugLabel and flyDebugLabel.Set then flyDebugLabel.Set("Fly: " .. (flyEnabled and "ON (ui)" or "OFF (ui)")) end end)
                pcall(function() makeNotification("Fly is " .. (flyEnabled and "ON" or "OFF"), 2) end)
            end
            if api.Set then
                local prevOn = api.OnToggle
                api.OnToggle = nil
                pcall(api.Set, GetConfig("rage.fly", false))
                api.OnToggle = prevOn
            end
        end
    end

    do
        local sApi = SliderAPI and SliderAPI[C.flySpeedSlider]
        if sApi and sApi.Get and sApi.OnChange then
            pcall(function() sApi.Set(GetConfig("rage.flySpeed", flySpeed)) end)
            sApi.OnChange = function(v)
                flySpeed = tonumber(v) or flySpeed
                pcall(function() SetConfig("rage.flySpeed", flySpeed) end)
            end
        else
            flySpeed = GetConfig and GetConfig("rage.flySpeed", flySpeed) or flySpeed
        end
    end

    pcall(function() flyDebugLabel = makeDebugLabel("Fly: OFF") end)

    do
        local keyApi = KeybindAPI and KeybindAPI[C.flyKeybind]
        local saved = GetConfig and GetConfig("rage.flyKeybind", "N")
        if keyApi and type(saved) == "string" and Enum.KeyCode[saved] and keyApi.Set then keyApi.Set(Enum.KeyCode[saved]) end
        if keyApi then
            keyApi.OnBind = function(k)
                local name = nil
                if typeof(k) == "EnumItem" then name = k.Name elseif type(k) == "string" then name = tostring(k) end
                if name then SetConfig("rage.flyKeybind", name) end
            end
            keyApi.OnActivate = function()
                if keyApi.IsDisabled and keyApi.IsDisabled() then return end
                local currentState = GetConfig and GetConfig("rage.fly", false)
                local newState = not currentState
                if SetConfig then SetConfig("rage.fly", newState) end
                local api = ToggleAPI and ToggleAPI[C.flyToggle]
                if api and api.Set then api.Set(newState) end
                if flyDebugLabel and flyDebugLabel.Set then flyDebugLabel.Set("Fly: " .. (newState and "ON (keybind)" or "OFF (keybind)")) end
            end
            RegisterUnload(function()
                if keyApi then keyApi.OnActivate = nil end
            end)
        end
    end

    if not inputBeganConn then
        inputBeganConn = UserInputService.InputBegan:Connect(onInputBegan)
    end
    if not inputEndedConn then
        inputEndedConn = UserInputService.InputEnded:Connect(onInputEnded)
    end

    if GetConfig and GetConfig("rage.fly", false) then
        flyEnabled = true
        startFly()
    end

    RegisterUnload(function()
        stopFly()
        if inputBeganConn then inputBeganConn:Disconnect(); inputBeganConn = nil end
        if inputEndedConn then inputEndedConn:Disconnect(); inputEndedConn = nil end
        
        if flyDebugLabel then pcall(function()
            if flyDebugLabel.Destroy then flyDebugLabel.Destroy() elseif flyDebugLabel.Set then flyDebugLabel.Set("") end
        end) end
    end)
end

-- ** Fly Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Update Log Logic Starts Here ** --

do
    local url = "https://your-desire.vercel.app/api/changeLogs.js"
    local function get_request()
        if type(http_request) == "function" then return http_request end
        if type(request) == "function" then return request end
        if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
        if type(fluxus) == "table" and type(fluxus.request) == "function" then return fluxus.request end
        if type(http) == "table" and type(http.request) == "function" then return http.request end
        return nil
    end

    local reqfn = get_request()
    local body = nil
    if reqfn then
        local ok, res = pcall(function()
            return reqfn({ Url = url, Method = "GET" })
        end)
        if ok and res then
            if type(res) == "table" then
                body = res.Body or res.body or res.response or nil
            elseif type(res) == "string" then
                body = res
            end
        end
    end

    local function parse_js_object(js)
        if not js or type(js) ~= "string" then return nil end
        local s = js
        s = s:gsub("^%s*const%s+%w+%s*=", "")
        s = s:gsub(";%s*$", "")
        s = s:gsub("%[", "{")
        s = s:gsub("%]", "}")
        s = s:gsub('(%b"")%s*:', function(k) return "[" .. k .. "] =" end)
        s = s:gsub("%: null", "= nil")
        local prev = nil
        repeat
            prev = s
            s = s:gsub(",%s*([}%]])", "%1")
        until s == prev
        local chunk = "return " .. s
        local fn, err = loadstring(chunk)
        if not fn then return nil, err end
        local ok, tbl = pcall(fn)
        if not ok then return nil, tbl end
        return tbl
    end

    local updateLog = nil
    if body then
        local parsed, perr = parse_js_object(body)
        if parsed then updateLog = parsed end
    end

    if not updateLog then
        updateLog = {
            title = "Update",
            info = { "Could not fetch update log." },
            metadata = { id = "update_unknown", version = "0" }
        }
    end

    local seenKey = "updates.seen." .. (updateLog.metadata and updateLog.metadata.id or "unknown")
    local alreadySeen = false
    if GetConfig then
        local ok, val = pcall(function() return GetConfig(seenKey, false) end)
        if ok and val then alreadySeen = true end
    end

    if not alreadySeen then
        local playerGui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not playerGui and Players.LocalPlayer then
            playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
        end
        if not playerGui then
            pcall(function() playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") end)
        end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "UpdateLogScreenGui"
        screenGui.ResetOnSpawn = false
        screenGui.DisplayOrder = 9999
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.Parent = playerGui

        local overlay = Instance.new("Frame")
        overlay.Name = "UpdateLogOverlay"
        overlay.Size = UDim2.new(1,0,1,0)
        overlay.Position = UDim2.new(0,0,0,0)
        overlay.BackgroundColor3 = Color3.fromRGB(0,0,0)
        overlay.BackgroundTransparency = 0.45
        overlay.ZIndex = 1
        overlay.Active = true
        overlay.Parent = screenGui

        local shadow = Instance.new("Frame")
        shadow.Name = "UpdateShadow"
        shadow.Size = UDim2.new(0, 780, 0, 440)
        shadow.Position = UDim2.new(0.5, -390, 0.5, -220)
        shadow.AnchorPoint = Vector2.new(0,0)
        shadow.BackgroundColor3 = Color3.fromRGB(0,0,0)
        shadow.BackgroundTransparency = 0.7
        shadow.ZIndex = 1
        shadow.Parent = overlay

        local dialog = Instance.new("Frame")
        dialog.Name = "UpdateDialog"
        dialog.Size = UDim2.new(0, 760, 0, 420)
        dialog.Position = UDim2.new(0.5, -380, 0.5, -210)
        dialog.AnchorPoint = Vector2.new(0,0)
        dialog.BackgroundColor3 = COLORS and COLORS.panel or Color3.fromRGB(18,18,18)
        dialog.BackgroundTransparency = 0
        dialog.BorderSizePixel = 0
        dialog.ZIndex = 2
        dialog.Parent = overlay

        local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0,14) corner.Parent = dialog
        local stroke = Instance.new("UIStroke") stroke.Color = COLORS and COLORS.divider or Color3.fromRGB(60,60,60) stroke.Thickness = 1 stroke.Parent = dialog
        RegisterThemed(dialog)

        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 72)
        header.Position = UDim2.new(0, 0, 0, 0)
        header.BackgroundColor3 = COLORS and COLORS.accent or Color3.fromRGB(200,80,180)
        header.BorderSizePixel = 0
        header.ZIndex = 3
        header.Parent = dialog
        local headerCorner = Instance.new("UICorner") headerCorner.CornerRadius = UDim.new(0,12) headerCorner.Parent = header
        RegisterThemed(header)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -48, 0, 72)
        title.Position = UDim2.new(0, 24, 0, 0)
        title.BackgroundTransparency = 1
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Font = Enum.Font.GothamBold
        title.TextSize = 22
        title.TextColor3 = COLORS and COLORS.white or Color3.fromRGB(250,250,250)
        title.Text = updateLog.title or "Update"
        title.ZIndex = 4
        title.Parent = header
        RegisterThemed(title)

        local closeFrame = Instance.new("Frame")
        closeFrame.Name = "CloseButtonHolder"
        closeFrame.Size = UDim2.new(0,36,0,36)
        closeFrame.Position = UDim2.new(1, -44, 0, 12)
        closeFrame.AnchorPoint = Vector2.new(0,0)
        closeFrame.BackgroundTransparency = 1
        closeFrame.ZIndex = 4
        closeFrame.Parent = dialog
        RegisterThemed(closeFrame)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Name = "CloseBtn"
        closeBtn.Size = UDim2.new(0,32,0,32)
        closeBtn.Position = UDim2.new(1, -4, 0.5, 0)
        closeBtn.AnchorPoint = Vector2.new(1,0.5)
        closeBtn.Text = "X"
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 18
        closeBtn.BackgroundColor3 = COLORS and COLORS.panelDark or Color3.fromRGB(40,40,40)
        closeBtn.TextColor3 = COLORS and COLORS.text or Color3.fromRGB(220,220,220)
        closeBtn.BorderSizePixel = 0
        closeBtn.Parent = closeFrame
        local closeCorner = Instance.new("UICorner") closeCorner.CornerRadius = UDim.new(0,6) closeCorner.Parent = closeBtn
        RegisterThemed(closeBtn)
        closeBtn.MouseButton1Click:Connect(function()
            if SetConfig then pcall(function() SetConfig(seenKey, true) end) end
            if screenGui and screenGui.Destroy then screenGui:Destroy() end
        end)

        local content = Instance.new("ScrollingFrame")
        content.Name = "UpdateContent"
        content.Size = UDim2.new(1, -48, 0, 220)
        content.Position = UDim2.new(0,24,0,72)
        content.BackgroundTransparency = 1
        content.ScrollBarThickness = 8
        content.CanvasSize = UDim2.new(0,0,0,0)
        content.ZIndex = 2
        content.Parent = dialog

        local contentPadding = Instance.new("UIPadding")
        contentPadding.PaddingLeft = UDim.new(0,6)
        contentPadding.PaddingRight = UDim.new(0,6)
        contentPadding.PaddingTop = UDim.new(0,6)
        contentPadding.PaddingBottom = UDim.new(0,6)
        contentPadding.Parent = content

        local uiList = Instance.new("UIListLayout")
        uiList.Name = "UpdateList"
        uiList.Padding = UDim.new(0,8)
        uiList.SortOrder = Enum.SortOrder.LayoutOrder
        uiList.Parent = content
        uiList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            content.CanvasSize = UDim2.new(0, 0, 0, uiList.AbsoluteContentSize.Y + 12)
        end)

        for i, line in ipairs(updateLog.info or {}) do
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, 0, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.BackgroundTransparency = 1
            holder.Parent = content

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -12, 0, 0)
            lbl.AutomaticSize = Enum.AutomaticSize.Y
            lbl.BackgroundTransparency = 1
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextWrapped = true
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 16
            lbl.TextColor3 = COLORS and COLORS.text or Color3.fromRGB(230,230,230)
            lbl.Text = "• " .. tostring(line)
            lbl.LayoutOrder = i
            lbl.Parent = holder
        end

        local footer = Instance.new("TextLabel")
        footer.Size = UDim2.new(1, -48, 0, 48)
        footer.Position = UDim2.new(0,24,1,-88)
        footer.BackgroundTransparency = 1
        footer.Font = Enum.Font.Gotham
        footer.TextSize = 14
        footer.TextColor3 = Color3.fromRGB(180,180,180)
        footer.TextWrapped = true
        footer.Text = updateLog.footer or ""
        footer.TextXAlignment = Enum.TextXAlignment.Left
        footer.ZIndex = 3
        footer.Parent = dialog

        local okHolder = Instance.new("Frame")
        okHolder.Name = "OkButtonHolder"
        okHolder.Size = UDim2.new(0,140,0,40)
        okHolder.Position = UDim2.new(0.5, 0, 1, -48)
        okHolder.AnchorPoint = Vector2.new(0.5,0)
        okHolder.BackgroundTransparency = 1
        okHolder.Parent = dialog
        RegisterThemed(okHolder)

        local okBtn = Instance.new("TextButton")
        okBtn.Name = "OkBtn"
        okBtn.Size = UDim2.new(1, 0, 1, 0)
        okBtn.Position = UDim2.new(0, 0, 0, 0)
        okBtn.AnchorPoint = Vector2.new(0,0)
        okBtn.Text = "Ok"
        okBtn.Font = Enum.Font.GothamBold
        okBtn.TextSize = 16
        okBtn.TextColor3 = COLORS and COLORS.text or Color3.fromRGB(240,240,240)
        okBtn.BackgroundColor3 = COLORS and COLORS.accent or Color3.fromRGB(48,120,220)
        okBtn.BorderSizePixel = 0
        okBtn.Parent = okHolder
        local okCorner = Instance.new("UICorner") okCorner.CornerRadius = UDim.new(0,8) okCorner.Parent = okBtn
        RegisterThemed(okBtn)
        okBtn.MouseButton1Click:Connect(function()
            if SetConfig then pcall(function() SetConfig(seenKey, true) end) end
            if screenGui and screenGui.Destroy then screenGui:Destroy() end
        end)
    end
end

-- ** Update Log Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Go To Void Logic Starts Here ** --

-- this will remain disabled until i add silent aim otherwise its useless
-- u can uncomment it but its not gonna be useful for now

--[[ do
    local prevCFrame = nil
    local api = nil
    local tetherConn = nil
    local voidBasePosition = nil
    local charAddedConn = nil
    local savedY = nil
    local spinAngle = 0
    local SPIN_SPEED = 3

    local function startTether(pl)
        if not pl then return end
        if not voidBasePosition or not savedY then return end
        spinAngle = 0
        if tetherConn and tetherConn.Disconnect then tetherConn:Disconnect() end
        tetherConn = RunService.Heartbeat:Connect(function()
            if not pl or not pl.Character then return end
            local root = pl.Character.PrimaryPart or pl.Character:FindFirstChild("HumanoidRootPart")
            if root then
                spinAngle = spinAngle + SPIN_SPEED
                local quat = CFrame.Angles(0, math.rad(spinAngle), 0)
                local newCFrame = CFrame.new(voidBasePosition.X, savedY, voidBasePosition.Z) * quat
                pl.Character:SetPrimaryPartCFrame(newCFrame)
            end
        end)
    end

    local function stopTether()
        if tetherConn and tetherConn.Disconnect then tetherConn:Disconnect() end
        tetherConn = nil
        if charAddedConn and charAddedConn.Disconnect then charAddedConn:Disconnect() end
        charAddedConn = nil
        spinAngle = 0
        voidBasePosition = nil
        savedY = nil
    end

    task.defer(function()
        for i=1,60 do
            if ToggleAPI and goToVoidToggle then
                api = ToggleAPI[goToVoidToggle]
                if api then break end
            end
            task.wait(0.1)
        end
        if not api then return end
        local prevOn = api.OnToggle
        api.OnToggle = function(state)
            if prevOn then prevOn(state) end
            local pl = Players and Players.LocalPlayer
            if not pl then return end
            local char = pl.Character
            local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
            if state then
                if root then
                    prevCFrame = root.CFrame
                else
                    prevCFrame = nil
                end
                savedY = (root and root.Position.Y) or (prevCFrame and prevCFrame.Y) or 0
                local tx = (root and root.Position.X or 0) + math.random(-9999999, 9999999)
                local tz = (root and root.Position.Z or 0) + math.random(-9999999, 9999999)
                voidBasePosition = Vector3.new(tx, 0, tz)
                startTether(pl)
                charAddedConn = pl.CharacterAdded:Connect(function(c)
                    task.wait(0.1)
                    startTether(pl)
                end)
            else
                stopTether()
                if prevCFrame then
                    local pl2 = Players and Players.LocalPlayer
                    if pl2 and pl2.Character and (pl2.Character.PrimaryPart or pl2.Character:FindFirstChild("HumanoidRootPart")) then
                        pl2.Character:SetPrimaryPartCFrame(prevCFrame)
                    end
                    prevCFrame = nil
                end
            end
        end
    end)

    RegisterUnload(function()
        stopTether()
        if prevCFrame then
            local pl = Players and Players.LocalPlayer
            if pl and pl.Character and (pl.Character.PrimaryPart or pl.Character:FindFirstChild("HumanoidRootPart")) then
                pl.Character:SetPrimaryPartCFrame(prevCFrame)
            end
            prevCFrame = nil
        end
    end)
end ]]


-- ** Go To Void Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Model Colors Logic Starts Here ** --

do
    local modelsColorState = {}
    local lastAppliedColor = nil
    local colorHeartbeat = nil

    local function revertModelsColor()
        for part, originalColor in pairs(modelsColorState) do
            if part and part.Parent then
                part.Color = originalColor
            end
        end
        modelsColorState = {}
        lastAppliedColor = nil
    end

    local function applyModelsColor(color)
        if not color or typeof(color) ~= "Color3" then return end
        revertModelsColor()
        
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Color and obj.Transparency < 0.99 then
                modelsColorState[obj] = obj.Color
                obj.Color = color
            end
        end
        lastAppliedColor = color
    end

    task.defer(function()
        for i=1,60 do
            if ColorPickerAPI and C.modelsColorPicker then
                local colorApi = ColorPickerAPI[C.modelsColorPicker]
                if colorApi then
                    local toggleApi = ToggleAPI and ToggleAPI[C.useModelsColorToggle]
                    if toggleApi then

                        do
                            local prev = colorApi.OnChange
                            colorApi.OnChange = function(col)
                                if prev then prev(col) end
                                if toggleApi.Get and toggleApi.Get() then
                                    applyModelsColor(col)
                                end
                            end
                        end

                        local savedToggle = GetConfig and GetConfig("customization.useModelsColor", nil)
                        if type(savedToggle) == "boolean" then
                            toggleApi.Set(savedToggle)
                        end

                        do
                            local prev = toggleApi.OnToggle
                            local descConn = nil
                            toggleApi.OnToggle = function(state)
                                if prev then prev(state) end
                                if SetConfig then SetConfig("customization.useModelsColor", state) end
                                if state then
                                    if not descConn then
                                        descConn = workspace.DescendantAdded:Connect(function(desc)
                                            if toggleApi.Get and toggleApi.Get() and desc:IsA("BasePart") and desc.Color and desc.Transparency < 0.99 and not modelsColorState[desc] then
                                                local c = colorApi.Get and colorApi.Get()
                                                if c then
                                                    modelsColorState[desc] = desc.Color
                                                    desc.Color = c
                                                end
                                            end
                                        end)
                                    end
                                    local c = colorApi.Get and colorApi.Get()
                                    if c then applyModelsColor(c) end
                                else
                                    if descConn then descConn:Disconnect(); descConn = nil end
                                    revertModelsColor()
                                end
                            end
                        end

                        if toggleApi.Get and toggleApi.Get() then
                            local descConn = workspace.DescendantAdded:Connect(function(desc)
                                if toggleApi.Get and toggleApi.Get() and desc:IsA("BasePart") and desc.Color and desc.Transparency < 0.99 and not modelsColorState[desc] then
                                    local c = colorApi.Get and colorApi.Get()
                                    if c then
                                        modelsColorState[desc] = desc.Color
                                        desc.Color = c
                                    end
                                end
                            end)
                            colorHeartbeat = descConn
                            local c = colorApi.Get and colorApi.Get()
                            if c then applyModelsColor(c) end
                        end

                        break
                    end
                end
            end
            task.wait(0.1)
        end
    end)

    RegisterUnload(function()
        if colorHeartbeat and colorHeartbeat.Disconnect then colorHeartbeat:Disconnect() end
        revertModelsColor()
    end)
end


-- ** Model Colors Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Lightning Logic Starts Here ** --

do
    local Lighting = game:GetService("Lighting")
    local lightningIntensityApi = nil
    local lightningToggleApi = nil
    local savedLighting = nil

    local function saveOriginalLighting()
        if not savedLighting then
            savedLighting = {
                Brightness = Lighting.Brightness,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                GlobalShadows = Lighting.GlobalShadows,
            }
        end
    end

    local function restoreOriginalLighting()
        if not savedLighting then return end
        Lighting.Brightness = savedLighting.Brightness
        Lighting.Ambient = savedLighting.Ambient
        Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
        Lighting.GlobalShadows = savedLighting.GlobalShadows
        savedLighting = nil
    end

    local function applyIntensity(v)
        if type(v) ~= "number" then return end
        saveOriginalLighting()
        local mult = v / 100
        if mult < 0.01 then mult = 0.01 end
        if mult > 2 then mult = 2 end
        local baseB = (savedLighting and savedLighting.Brightness) or Lighting.Brightness
        local baseAmbient = (savedLighting and savedLighting.Ambient) or Lighting.Ambient
        local baseOutdoor = (savedLighting and savedLighting.OutdoorAmbient) or Lighting.OutdoorAmbient
        Lighting.Brightness = baseB * mult
        Lighting.Ambient = Color3.new(baseAmbient.R * mult, baseAmbient.G * mult, baseAmbient.B * mult)
        Lighting.OutdoorAmbient = Color3.new(baseOutdoor.R * mult, baseOutdoor.G * mult, baseOutdoor.B * mult)
    end

    task.defer(function()
        for i=1,60 do
            if SliderAPI and C.lightningIntensitySlider then lightningIntensityApi = SliderAPI[C.lightningIntensitySlider] end
            if ToggleAPI and C.useLightningIntensityToggle then lightningToggleApi = ToggleAPI[C.useLightningIntensityToggle] end
            if lightningIntensityApi and lightningToggleApi then break end
            task.wait(0.1)
        end
        if not lightningIntensityApi or not lightningToggleApi then return end

        do
            local prev = lightningIntensityApi.OnChange
            lightningIntensityApi.OnChange = function(v)
                if prev then prev(v) end
                if lightningToggleApi.Get and lightningToggleApi.Get() then
                    applyIntensity(v)
                end
            end
        end

        do
            local prev = lightningToggleApi.OnToggle
            lightningToggleApi.OnToggle = function(state)
                if prev then prev(state) end
                if state then
                    local v = lightningIntensityApi.Get and lightningIntensityApi.Get() or (GetConfig and GetConfig("customization.lightningIntensity", 100) or 100)
                    applyIntensity(v)
                else
                    restoreOriginalLighting()
                end
            end
        end

        if lightningToggleApi.Get and lightningToggleApi.Get() then
            local v = lightningIntensityApi.Get and lightningIntensityApi.Get() or (GetConfig and GetConfig("customization.lightningIntensity", 100) or 100)
            applyIntensity(v)
        end
    end)

    RegisterUnload(function()
        restoreOriginalLighting()
    end)
end

-- ** Lightning Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Show FPS Logic Starts Here ** --
local fpsOverlayGui = nil
local fpsOverlayFrame = nil
local fpsLabel = nil
local fpsRenderConn = nil
local fpsDragConn = nil
local lastFpsTime = 0
local frameCount = 0
local currentFps = 0
local fpsUpdateInterval = 0.5

local function CreateFpsOverlay()
    if fpsOverlayGui then return fpsOverlayGui end
    local ok
    fpsOverlayGui = Instance.new("ScreenGui")
    fpsOverlayGui.Name = "FpsOverlay"
    fpsOverlayGui.ResetOnSpawn = false
    if gui and gui.Parent then
        fpsOverlayGui.Parent = gui.Parent
    else
        fpsOverlayGui.Parent = game:GetService("CoreGui")
    end

    fpsOverlayFrame = Instance.new("Frame")
    fpsOverlayFrame.Name = "FpsOverlayFrame"
    fpsOverlayFrame.Size = UDim2.new(0, 120, 0, 50)
    fpsOverlayFrame.Position = UDim2.new(0.5, -60, 0, 15)
    fpsOverlayFrame.AnchorPoint = Vector2.new(0.5, 0)
    fpsOverlayFrame.BackgroundColor3 = COLORS.panelDark
    fpsOverlayFrame.BorderSizePixel = 0
    fpsOverlayFrame.Active = true
    fpsOverlayFrame.Parent = fpsOverlayGui

    local savedPos = GetConfig and GetConfig("ui.fpsOverlayPos", nil) or nil
    if type(savedPos) == "table" then
        local xs = savedPos.xScale or 0.5
        local xo = savedPos.xOffset or -60
        local ys = savedPos.yScale or 0
        local yo = savedPos.yOffset or 15
        fpsOverlayFrame.Position = UDim2.new(xs, xo, ys, yo)
    end

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = fpsOverlayFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = COLORS.accent
    stroke.Thickness = 2
    stroke.Parent = fpsOverlayFrame

    fpsLabel = Instance.new("TextLabel")
    fpsLabel.Name = "FpsLabel"
    fpsLabel.Size = UDim2.new(1, -10, 1, -10)
    fpsLabel.Position = UDim2.new(0, 5, 0, 5)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.TextColor3 = COLORS.accent
    fpsLabel.Font = Enum.Font.GothamBold
    fpsLabel.TextSize = 20
    fpsLabel.TextScaled = false
    fpsLabel.Text = "FPS: 0"
    fpsLabel.Parent = fpsOverlayFrame

    RegisterThemed(fpsOverlayFrame, function()
        fpsOverlayFrame.BackgroundColor3 = COLORS.panelDark
        if fpsLabel then fpsLabel.TextColor3 = COLORS.accent end
        local strokes = {}
        for _,c in ipairs(fpsOverlayFrame:GetChildren()) do
            if c:IsA("UIStroke") then table.insert(strokes, c) end
        end
        if strokes[1] then strokes[1].Color = COLORS.accent end
    end)

    local dragging, dragStart, startPos
    fpsOverlayFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = UserInputService:GetMouseLocation()
            startPos = fpsOverlayFrame.Position
        end
    end)
    fpsOverlayFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            if fpsOverlayFrame and fpsOverlayFrame.Position then
                local p = fpsOverlayFrame.Position
                if SetConfig then
                    SetConfig("ui.fpsOverlayPos", { xScale = p.X.Scale, xOffset = p.X.Offset, yScale = p.Y.Scale, yOffset = p.Y.Offset })
                end
            end
        end
    end)
    fpsDragConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and dragStart and startPos then
            local now = UserInputService:GetMouseLocation()
            local delta = now - dragStart
            fpsOverlayFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    return fpsOverlayGui
end

local function DestroyFpsOverlay()
    if fpsRenderConn then
        fpsRenderConn:Disconnect()
        fpsRenderConn = nil
    end
    if fpsDragConn then
        fpsDragConn:Disconnect()
        fpsDragConn = nil
    end
    if fpsOverlayGui then
        fpsOverlayGui:Destroy()
        fpsOverlayGui = nil
        fpsOverlayFrame = nil
        fpsLabel = nil
    end
    frameCount = 0
    currentFps = 0
    lastFpsTime = 0
end

local function UpdateFpsDisplay()
    if not fpsLabel or not fpsLabel.Parent then return end
    fpsLabel.Text = "FPS: " .. math.floor(currentFps or 0)
end

local api = showFpsToggle and ToggleAPI and ToggleAPI[showFpsToggle]
if api then
    local prev = api.OnToggle
    api.OnToggle = function(state)
        if state then
            CreateFpsOverlay()
            if fpsRenderConn then fpsRenderConn:Disconnect() end
            frameCount = 0
            lastFpsTime = tick()
            fpsRenderConn = RunService.RenderStepped:Connect(function()
                frameCount = frameCount + 1
                local now = tick()
                local elapsed = now - lastFpsTime
                if elapsed >= fpsUpdateInterval then
                    currentFps = frameCount / elapsed
                    UpdateFpsDisplay()
                    frameCount = 0
                    lastFpsTime = now
                end
            end)
        else
            DestroyFpsOverlay()
        end
        if type(prev) == "function" then prev(state) end
    end
    if api.Get and api.Get() then
        api.OnToggle(true)
    end
end

RegisterUnload(function()
    DestroyFpsOverlay()
end)


-- ** Show FPS Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Hide Smoke Visuals Logic Starts Here ** --

do
    local _hideSmokeRunning = false
    local _workerConn = nil

    local function handleSmoke(inst)
        if not inst or not inst.Parent then return end
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("ParticleEmitter") then
                d.Enabled = false
            elseif d:IsA("BasePart") then
                d.Transparency = 1
            elseif d:IsA("Decal") or d:IsA("Texture") then
                d.Transparency = 1
            end
        end
        task.defer(function()
            if inst and inst.Parent then
                inst:Destroy()
            end
        end)
    end

    local function startHideSmoke()
        if _hideSmokeRunning then return end
        _hideSmokeRunning = true
        if not _workerConn then
            _workerConn = workspace.DescendantAdded:Connect(function(child)
                if not _hideSmokeRunning then return end
                if typeof(child) == "Instance" and child.Name == "Smoke Grenade" then
                    handleSmoke(child)
                end
            end)
        end
        for _, v in ipairs(workspace:GetDescendants()) do
            if v and v.Name == "Smoke Grenade" then handleSmoke(v) end
        end
    end

    local function stopHideSmoke()
        _hideSmokeRunning = false
    end

    local tApi = (ToggleAPI and ToggleAPI[C.hideSmokeToggle]) or nil
    if tApi then
        local prev = tApi.OnToggle
        tApi.OnToggle = function(state)
            if type(prev) == "function" then pcall(prev, state) end
            if state then startHideSmoke() else stopHideSmoke() end
        end
        if tApi.Get and tApi.Get() then startHideSmoke() end
    else
        if GetConfig and GetConfig("visuals.hideSmoke", false) then startHideSmoke() end
    end

    RegisterUnload(function()
        _hideSmokeRunning = false
        if _workerConn then _workerConn:Disconnect() _workerConn = nil end
    end)
end

 -- ** Hide Smoke Visuals Logic Ends Here ** --

 ---------------------------------------------------------------------------



-- ** Hide Flashbang Visuals Logic Starts Here ** --


do
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
    local enabled = true
    local wsConn, guiConn

    local lastShow = 0
    local SHOW_THROTTLE = 0.5

    local function showFlashLabel()
        local now = tick()
        if now - lastShow < SHOW_THROTTLE then return end
        lastShow = now
        if UI.TopLabel and type(UI.TopLabel.New) == "function" then
            local lbl = UI.TopLabel.New("You are flashbanged currently", {TextSize = 14})
            task.delay(3.5, function()
                if lbl then lbl:Destroy() end
            end)
        end
    end

    local function handleFlashInstance(inst)
        if not enabled or not inst then return end
        local now = tick()
        if now - lastShow < SHOW_THROTTLE then
            inst:Destroy()
            return
        end
        inst:Destroy()
        showFlashLabel()
    end

    local function startRemover()
        if wsConn then return end
        wsConn = workspace.ChildAdded:Connect(function(child)
            if child and child.Name == "FlashbangEffect" then handleFlashInstance(child) end
        end)
        if playerGui then
            guiConn = playerGui.ChildAdded:Connect(function(child)
                if child and child.Name:lower():find("flash") then handleFlashInstance(child) end
            end)
        end
        repeat
            local found = workspace:FindFirstChild("FlashbangEffect", true)
            if found then handleFlashInstance(found) end
        until not found
        if playerGui then
            for _, v in ipairs(playerGui:GetDescendants()) do
                if v.Name:lower():find("flash") then
                    v:Destroy()
                end
            end
        end
    end

    local function stopRemover()
        if wsConn then wsConn:Disconnect() wsConn = nil end
        if guiConn then guiConn:Disconnect() guiConn = nil end
    end

    local tApi = (ToggleAPI and ToggleAPI[C.hideFlashbangToggle]) or nil
    if tApi then
        local prev = tApi.OnToggle
        tApi.OnToggle = function(state)
            if type(prev) == "function" then prev(state) end
            enabled = not not state
            if enabled then startRemover() else stopRemover() end
        end
        if tApi.Get and tApi.Get() then enabled = true startRemover() end
    else
        if GetConfig and GetConfig("visuals.hideFlashbang", false) then enabled = true startRemover() end
    end

    RegisterUnload(function()
        stopRemover()
    end)
end


-- ** Hide Flashbang Visuals Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Help Button Logic Starts here ** -- 

local _helpPanel = nil
local function CloseHelpPanel()
    if _helpPanel and _helpPanel.Destroy then
        pcall(function() _helpPanel:Destroy() end)
    end
    _helpPanel = nil
end

local function OpenHelpPanel()
    if _helpPanel and _helpPanel.Parent then
        return
    end
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "Rivals_HelpPanel"
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 10001
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if gui and gui.Parent then
        screenGui.Parent = gui.Parent
    else
        screenGui.Parent = game:GetService("CoreGui")
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "Overlay"
    overlay.AnchorPoint = Vector2.new(0,0)
    overlay.Size = UDim2.new(1,0,1,0)
    overlay.Position = UDim2.new(0,0,0,0)
    overlay.BackgroundColor3 = Color3.fromRGB(0,0,0)
    overlay.BackgroundTransparency = 0.45
    overlay.ZIndex = 1
    overlay.Parent = screenGui

    local dialog = Instance.new("Frame")
    dialog.Name = "HelpDialog"
    dialog.Size = UDim2.new(0, 700, 0, 420)
    dialog.Position = UDim2.new(0.5, -350, 0.5, -210)
    dialog.AnchorPoint = Vector2.new(0,0)
    dialog.BackgroundColor3 = COLORS.panel or Color3.fromRGB(24,24,24)
    dialog.BorderSizePixel = 0
    dialog.ZIndex = 2
    dialog.Parent = screenGui
    local dlgCorner = Instance.new("UICorner") dlgCorner.CornerRadius = UDim.new(0,12) dlgCorner.Parent = dialog
    local dlgStroke = Instance.new("UIStroke") dlgStroke.Thickness = 1 dlgStroke.Parent = dialog
    RegisterThemed(dialog, function()
        pcall(function()
            dialog.BackgroundColor3 = COLORS.panel or dialog.BackgroundColor3
            dlgStroke.Color = COLORS.divider or dlgStroke.Color
        end)
    end)

    local header = Instance.new("Frame") header.Name = "Header" header.Size = UDim2.new(1,0,0,60) header.Position = UDim2.new(0,0,0,0) header.Parent = dialog
    local headerCorner = Instance.new("UICorner") headerCorner.CornerRadius = UDim.new(0,10) headerCorner.Parent = header
    if COLORS and COLORS.accent then header.BackgroundColor3 = COLORS.accent end
    RegisterThemed(header)

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -96, 1, 0)
    title.Position = UDim2.new(0, 24, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.Text = "How to use Your Desire"
    title.TextColor3 = COLORS.white or Color3.fromRGB(240,240,240)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header
    if COLORS and COLORS.white then title.TextColor3 = COLORS.white end
    RegisterThemed(title)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UDim2.new(0,36,0,36)
    closeBtn.Position = UDim2.new(1, -44, 0.5, 0)
    closeBtn.AnchorPoint = Vector2.new(0,0.5)
    closeBtn.BackgroundColor3 = COLORS.panelDark or Color3.fromRGB(40,40,40)
    closeBtn.Text = "X"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 18
    closeBtn.TextColor3 = COLORS.text or Color3.fromRGB(230,230,230)
    closeBtn.Parent = header
    local closeCorner = Instance.new("UICorner") closeCorner.CornerRadius = UDim.new(0,8) closeCorner.Parent = closeBtn
    RegisterThemed(closeBtn, function() pcall(function() closeBtn.BackgroundColor3 = COLORS.panelDark; closeBtn.TextColor3 = COLORS.text end) end)
    closeBtn.MouseButton1Click:Connect(function() CloseHelpPanel() end)

    local content = Instance.new("ScrollingFrame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -48, 1, -80)
    content.Position = UDim2.new(0, 24, 0, 64)
    content.BackgroundTransparency = 1
    content.ScrollBarThickness = 8
    content.Parent = dialog
    local pad = Instance.new("UIPadding") pad.PaddingLeft = UDim.new(0,6) pad.PaddingRight = UDim.new(0,6) pad.PaddingTop = UDim.new(0,6) pad.PaddingBottom = UDim.new(0,6) pad.Parent = content

    local list = Instance.new("UIListLayout") list.Parent = content list.SortOrder = Enum.SortOrder.LayoutOrder list.Padding = UDim.new(0,8)

    local function addSection(titleText, bodyText)
        local holder = Instance.new("Frame") holder.Size = UDim2.new(1,0,0,0) holder.AutomaticSize = Enum.AutomaticSize.Y holder.BackgroundTransparency = 1 holder.Parent = content
        local h = Instance.new("TextLabel") h.Size = UDim2.new(1,0,0,22) h.BackgroundTransparency = 1 h.Font = Enum.Font.GothamBold h.TextSize = 16 h.Text = titleText h.TextColor3 = COLORS.text h.TextXAlignment = Enum.TextXAlignment.Left h.Parent = holder
        local b = Instance.new("TextLabel") b.Size = UDim2.new(1,-12,0,0) b.Position = UDim2.new(0,6,0,26) b.AutomaticSize = Enum.AutomaticSize.Y b.BackgroundTransparency = 1 b.Font = Enum.Font.Gotham b.TextSize = 14 b.TextWrapped = true b.Text = bodyText b.TextColor3 = COLORS.textDim b.TextXAlignment = Enum.TextXAlignment.Left b.Parent = holder
    end

    addSection("Keybinds and Customization", "You can customize keybinds by pressing on them and setting them to a custom key (remember to press enter to save). You can also disable keybinds and re-enable them back by right clicking on them and pressing the button.")
    addSection("Visuals", "You can customize the visuals of the game in the customization tab. You can change model colors, lightning intensity, spoof your device and even change the theme of the UI")
    addSection("Combat", "You can customize your combat settings in the combat tab. Aimbot, autoshoot and many other features are in there.")
    addSection("Rage", "You can find cool stuff like fly, noclip and my favourite stick to player in there, be careful how you use them tho.")
    addSection("Tips", "If you dont know what a toggle does hover over it for a bit, its gonna show you a tool tip. If your aimbot breaks when youre very far away from a player turn on target behind wals btw.")

    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        content.CanvasSize = UDim2.new(0,0,0, list.AbsoluteContentSize.Y + 12)
    end)

    _helpPanel = screenGui
    RegisterThemed(_helpPanel, function() end)
    RegisterUnload(function() CloseHelpPanel() end)
end

if helpBtn and helpBtn.MouseButton1Click then
    helpBtn.MouseButton1Click:Connect(function()
        OpenHelpPanel()
    end)
end

-- ** Help Button Logic Ends here ** --

---------------------------------------------------------------------------

-- ** Persist Disabled/Enabled Keybind Logic Starts Here ** --

do
    local function _countKeys(t)
        local c = 0
        if type(t) ~= "table" then return 0 end
        for _ in pairs(t) do c = c + 1 end
        return c
    end
    KeybindConfigIds = KeybindConfigIds or {}
    DisabledKeybinds = DisabledKeybinds or {}
    PendingKeybindSaves = PendingKeybindSaves or {}

    local function _sanitizeId(s)
        return tostring(s or ""):gsub("%s+","_"):gsub("[^%w_%-]", ""):lower()
    end

    local processed = 0
    for f, api in pairs(KeybindAPI or {}) do
        if (type(f) == "table" or typeof(f) == "Instance") and type(api) == "table" then
            local frameKey = f
            local apiLocal = api
            KeybindConfigIds[frameKey] = KeybindConfigIds[frameKey] or ("ui.keybinds.disabled." .. _sanitizeId(frameKey.Name or tostring(frameKey)))
            if type(apiLocal.IsDisabled) ~= "function" then
                apiLocal.IsDisabled = function() return DisabledKeybinds[frameKey] == true end
            end
            if type(apiLocal.SetDisabled) ~= "function" then
                apiLocal.SetDisabled = function(b)
                    DisabledKeybinds[frameKey] = not not b
                    if type(apiLocal.SetDisabledAppearance) == "function" then apiLocal.SetDisabledAppearance(DisabledKeybinds[frameKey]) end
                    if type(SetConfig) == "function" then
                        SetConfig(KeybindConfigIds[frameKey], DisabledKeybinds[frameKey])
                    end
                    if type(apiLocal.Refresh) == "function" then apiLocal.Refresh() end
                end
            end
            if type(apiLocal.ToggleDisabled) ~= "function" then
                apiLocal.ToggleDisabled = function() apiLocal.SetDisabled(not apiLocal.IsDisabled()) end
            end
            if type(GetConfig) == "function" then
                local v = GetConfig(KeybindConfigIds[frameKey], DisabledKeybinds[frameKey])
                DisabledKeybinds[frameKey] = not not v
            end
            if type(apiLocal.SetDisabled) == "function" then
                apiLocal.SetDisabled(DisabledKeybinds[frameKey])
            end
        end
    end
    
end

-- ** Persist Disabled/Enabled Keybind Logic Ends Here ** --

---------------------------------------------------------------------------

-- ** Stick Beneath Player Logic Starts Here ** --


do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")

    local LocalPlayer = Players.LocalPlayer
    local enabled = false
    local conn = nil
    local stickTarget = nil
    local respawnConns = {}
    local respawnWatcherActive = false
    local savedPlayerCFrame = nil
    local savedAutoRotate = nil

    local MAX_DISTANCE = 300
    local DEPTH_UNDER_FEET = 6.5
    local SPIN_RADIUS = 1
    local SPIN_SPEED = 120

    local function isValidTarget(pl)
        if not pl or pl == LocalPlayer then return false end
        if not pl.Character then return false end
        local pp = pl.Character.PrimaryPart or pl.Character:FindFirstChild("HumanoidRootPart")
        if not pp or not pp.Parent then return false end
        local humanoid = pl.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid or type(humanoid.Health) ~= "number" then return false end
        if humanoid.Health <= 0 then return false end
        return true
    end

    local function isEnemyByTeamCheck(pl)
        if not pl or pl == LocalPlayer then return false end
        local isEnemy = true
        if TeamCheck then
            if type(TeamCheck.IsEnemy) == "function" then
                local ok, res = pcall(TeamCheck.IsEnemy, pl)
                isEnemy = ok and not not res
            elseif type(TeamCheck.IsTeammate) == "function" then
                local ok, isTeam = pcall(TeamCheck.IsTeammate, pl)
                isEnemy = not (ok and isTeam)
            end
        end
        return isEnemy
    end

    local function findStickTarget()
        local cam = Workspace.CurrentCamera
        if not cam then return nil end
        local look = cam.CFrame.LookVector
        local origin = cam.CFrame.Position
        local best, bestDist = nil, math.huge
        for _, pl in ipairs(Players:GetPlayers()) do
            if isValidTarget(pl) and isEnemyByTeamCheck(pl) then
                local pp = pl.Character.PrimaryPart or pl.Character:FindFirstChild("HumanoidRootPart")
                local toTarget = pp.Position - origin
                local dot = look:Dot(toTarget.Unit)
                if dot > 0.5 then
                    local dist = toTarget.Magnitude
                    if dist < MAX_DISTANCE and dist < bestDist then
                        best = pl
                        bestDist = dist
                    end
                end
            end
        end
        return best
    end

    local function stopRespawnWatcher()
        if not respawnWatcherActive then return end
        respawnWatcherActive = false
        for _,c in ipairs(respawnConns) do
            pcall(function() if c and c.Disconnect then c:Disconnect() end end)
        end
        respawnConns = {}
    end

    local function startRespawnWatcher()
        if respawnWatcherActive then return end
        respawnWatcherActive = true
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local function onChar(char)
                    if not p or p == LocalPlayer then return end
                    if isEnemyByTeamCheck(p) and isValidTarget(p) then
                        stickTarget = p
                        stopRespawnWatcher()
                    end
                end
                if p.Character then onChar(p.Character) end
                if p.CharacterAdded then table.insert(respawnConns, p.CharacterAdded:Connect(onChar)) end
            end
        end
        table.insert(respawnConns, Players.PlayerAdded:Connect(function(p)
            if p == LocalPlayer then return end
            local function onChar(char)
                if isEnemyByTeamCheck(p) and isValidTarget(p) then
                    stickTarget = p
                    stopRespawnWatcher()
                end
            end
            if p.Character then onChar(p.Character) end
            if p.CharacterAdded then table.insert(respawnConns, p.CharacterAdded:Connect(onChar)) end
        end))
    end

    local originalCollisionStates = {}
    local function setCharacterCollisions(state)
        if not LocalPlayer or not LocalPlayer.Character then return end
        for _,part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                if state == nil then
                    originalCollisionStates[part] = part.CanCollide
                else
                    local prev = originalCollisionStates[part]
                    if prev ~= nil then
                        part.CanCollide = prev
                    else
                        part.CanCollide = not not state
                    end
                end
                if state ~= nil then
                    part.CanCollide = not not state
                end
            end
        end
    end

    local function moveToGroundAndRestore()
        if not LocalPlayer or not LocalPlayer.Character or not LocalPlayer.Character.PrimaryPart then return end
        local root = LocalPlayer.Character.PrimaryPart
        local origin = root.Position + Vector3.new(0, 50, 0)
        local ray = Workspace:Raycast(origin, Vector3.new(0, -200, 0))
        if ray and ray.Position then
            local targetPos = ray.Position + Vector3.new(0, 3, 0)
            LocalPlayer.Character:SetPrimaryPartCFrame(CFrame.new(targetPos))
        else
            LocalPlayer.Character:SetPrimaryPartCFrame(CFrame.new(root.Position + Vector3.new(0, 10, 0)))
        end
        setCharacterCollisions(true)
    end

    local spinRotation = 0
    local prevTick = tick()

    local function startBeneath()
        if conn then return end
        local lastSelect = 0
        local SELECT_INTERVAL = 0.25
        prevTick = tick()
        conn = RunService.Heartbeat:Connect(function()
            if not enabled then return end
            if not LocalPlayer or not LocalPlayer.Character or not LocalPlayer.Character.PrimaryPart then return end
            local now = tick()
            local dt = now - prevTick
            prevTick = now

            if not stickTarget and now - lastSelect >= SELECT_INTERVAL then
                stickTarget = findStickTarget()
                lastSelect = now
            end

            if stickTarget and (not isValidTarget(stickTarget) or not isEnemyByTeamCheck(stickTarget)) then
                stickTarget = nil
                if enabled then
                    stopBeneath()
                    local api = ToggleAPI and ToggleAPI[C.stickbBeneathPlayerToggle]
                    pcall(function()
                        if api and api.Set then api.Set(false) end
                        SetConfig("rage.stickBeneathPlayer", false)
                    end)
                end
                return
            end

            if not stickTarget then
                return
            end

            local tp = stickTarget.Character.PrimaryPart or stickTarget.Character:FindFirstChild("HumanoidRootPart")
            if tp and tp.Position then
                spinRotation = spinRotation + (dt * SPIN_SPEED)
                local ox = math.cos(spinRotation) * SPIN_RADIUS
                local oz = math.sin(spinRotation) * SPIN_RADIUS
                local beneathPos = tp.Position + Vector3.new(ox, -DEPTH_UNDER_FEET, oz)
                local dest = CFrame.new(beneathPos, tp.Position)

                local useSmoothing = false
                local sToggleApi = ToggleAPI and ToggleAPI[C.useStickSmoothingToggle]
                if sToggleApi and sToggleApi.Get then
                    useSmoothing = not not sToggleApi.Get()
                else
                    useSmoothing = GetConfig("rage.useStickSmoothing", false)
                end

                if useSmoothing then
                    local intensity = nil
                    local sApi = SliderAPI and SliderAPI[C.smoothStickingSlider]
                    if sApi and sApi.Get then
                        intensity = sApi.Get()
                    else
                        intensity = GetConfig("rage.smoothStickingIntensity", 20)
                    end
                    if type(intensity) ~= "number" then intensity = 20 end
                    local alpha = math.clamp(intensity / 100, 0, 1)
                    local lerpAlpha = math.clamp(alpha * (dt * 8), 0, 1)
                    LocalPlayer.Character:SetPrimaryPartCFrame(LocalPlayer.Character.PrimaryPart.CFrame:Lerp(dest, lerpAlpha))
                else
                    LocalPlayer.Character:SetPrimaryPartCFrame(dest)
                end
            end
        end)
    end

    local function stopBeneath()
        if conn then
            if conn.Disconnect then conn:Disconnect() end
            conn = nil
        end
        stickTarget = nil
        stopRespawnWatcher()
        
        do
            local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and savedAutoRotate ~= nil then
                pcall(function() humanoid.AutoRotate = savedAutoRotate end)
                savedAutoRotate = nil
            end
        end
        if savedPlayerCFrame and LocalPlayer and LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
            pcall(function()
                LocalPlayer.Character:SetPrimaryPartCFrame(savedPlayerCFrame)
            end)
            savedPlayerCFrame = nil
        else
            moveToGroundAndRestore()
        end
        
    end

    do
        local api = ToggleAPI and ToggleAPI[C.stickbBeneathPlayerToggle]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then pcall(prev, state) end
                enabled = not not state
                if enabled then
                    if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
                        pcall(function() savedPlayerCFrame = LocalPlayer.Character.PrimaryPart.CFrame end)
                    end
                
                    do
                        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                        if humanoid then
                            pcall(function()
                                savedAutoRotate = humanoid.AutoRotate
                                humanoid.AutoRotate = false
                            end)
                        end
                    end
                    
                    local otherApi = ToggleAPI and ToggleAPI[C.stickToToggle]
                    pcall(function()
                        if otherApi and otherApi.Set then otherApi.Set(false) end
                        SetConfig("rage.stickToTarget", false)
                    end)
                    setCharacterCollisions(false)
                    startRespawnWatcher()
                    startBeneath()
                    makeNotification("Stick Beneath Player is ON", 3)
                else
                    stopBeneath()
                    makeNotification("Stick Beneath Player is OFF", 3)
                end
            end
            if api.Set then
                local prevOn = api.OnToggle
                api.OnToggle = nil
                pcall(api.Set, GetConfig("rage.stickBeneathPlayer", false))
                api.OnToggle = prevOn
            end
        end
    end

    RegisterUnload(function()
        stopBeneath()
    end)
end


-- ** Stick Beneath Player Logic Ends Here ** --


---------------------------------------------------------------------------

-- ** Skin Unlocker Logic Starts Here ** --

do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Players.LocalPlayer
    local PERSIST_DATA_KEY = "customization.persistedCosmetics"
    local PERSIST_TOGGLE_KEY = "customization.skinsPersist"

    local categoryConfigs = {
        { typeName = "Skin", control = C.unlockSkinsToggle, configKey = "customization.unlockSkins" },
        { typeName = "Wrap", control = C.unlockWrapsToggle, configKey = "customization.unlockWraps" },
        { typeName = "Charm", control = C.unlockCharmsToggle, configKey = "customization.unlockCharms" },
        { typeName = "Finisher", control = C.unlockFinishersToggle, configKey = "customization.unlockFinishers" },
    }

    local unlockedTypes = {
        Skin = GetConfig("customization.unlockSkins", false) == true,
        Wrap = GetConfig("customization.unlockWraps", false) == true,
        Charm = GetConfig("customization.unlockCharms", false) == true,
        Finisher = GetConfig("customization.unlockFinishers", false) == true,
    }
    local skinsPersist = GetConfig(PERSIST_TOGGLE_KEY, false) == true

    local initialized = false
    local hooksInstalled = false
    local pdc, cosLib, cvmMod, equipRemote
    local realOwned = {}
    local fakeEquipped = {}
    local oldPlayerDataChanged, oldNamecall, oldCvmGet

    local function copyTable(src)
        if type(src) ~= "table" then return src end
        local dst = {}
        for k, v in pairs(src) do
            dst[k] = copyTable(v)
        end
        return dst
    end

    local function isReallyOwned(weaponName, cosName)
        if not cosName then return true end
        local entry = realOwned[cosName]
        if type(entry) ~= "table" then return false end
        return entry.IsUniversal == true or entry[weaponName] == true
    end

    local function anyUnlockEnabled()
        for _, v in pairs(unlockedTypes) do
            if v then return true end
        end
        return false
    end

    local function savePersistedCosmetics()
        if not skinsPersist then return end
        SetConfig(PERSIST_DATA_KEY, copyTable(fakeEquipped))
    end

    local function syncCosmeticInventory()
        if not initialized then return end
        local cosInv = pdc.CurrentData and pdc.CurrentData.Data and pdc.CurrentData.Data.CosmeticInventory
        if not cosInv then return end

        for cosName, info in pairs(cosLib.Cosmetics) do
            if unlockedTypes[info.Type] ~= nil then
                if unlockedTypes[info.Type] then
                    if type(cosInv[cosName]) ~= "table" then
                        cosInv[cosName] = {}
                    end
                    if info.ItemName then
                        cosInv[cosName][info.ItemName] = true
                    else
                        cosInv[cosName].IsUniversal = true
                    end
                else
                    cosInv[cosName] = copyTable(realOwned[cosName])
                end
            end
        end
    end

    local function applyFakeEquippedToWeaponData(weaponName, weaponData)
        local overrides = fakeEquipped[weaponName]
        if not overrides or not weaponData then return end
        for cosType, val in pairs(overrides) do
            if val == false then
                weaponData[cosType] = nil
            else
                weaponData[cosType] = copyTable(val)
            end
        end
    end

    local function reapplyAllFakeState()
        syncCosmeticInventory()
        for weaponName, _ in pairs(fakeEquipped) do
            local wd = pdc:GetWeaponData(weaponName)
            if wd then
                applyFakeEquippedToWeaponData(weaponName, wd)
            end
        end
    end

    local function getEffectiveCosmetics(weaponName)
        local wd = pdc:GetWeaponData(weaponName)
        local ov = fakeEquipped[weaponName]
        local skin = (ov and ov.Skin ~= nil) and (ov.Skin ~= false and ov.Skin or nil) or (wd and wd.Skin)
        local wrap = (ov and ov.Wrap ~= nil) and (ov.Wrap ~= false and ov.Wrap or nil) or (wd and wd.Wrap)
        local charm = (ov and ov.Charm ~= nil) and (ov.Charm ~= false and ov.Charm or nil) or (wd and wd.Charm)
        return skin, wrap, charm
    end

    local function ensureInitialized()
        if initialized then return true end
        local lp = LocalPlayer or Players.LocalPlayer
        local playerScripts = lp and (lp:FindFirstChild("PlayerScripts") or lp:WaitForChild("PlayerScripts", 15))
        if not playerScripts then return false end

        local ok = pcall(function()
            pdc = require(playerScripts.Controllers.PlayerDataController)
            pdc:WaitUntilLoaded()
            cosLib = require(ReplicatedStorage.Modules.CosmeticLibrary)
            cvmMod = require(playerScripts.Modules.ClientReplicatedClasses.ClientFighter.ClientItem.ClientViewModel)
            equipRemote = ReplicatedStorage.Remotes.Data.EquipCosmetic
        end)
        if not ok or not (pdc and cosLib and cvmMod and equipRemote) then
            return false
        end

        realOwned = copyTable(pdc.CurrentData.Data.CosmeticInventory)
        if skinsPersist then
            local saved = GetConfig(PERSIST_DATA_KEY, nil)
            if type(saved) == "table" then
                fakeEquipped = copyTable(saved)
            end
        end

        initialized = true
        return true
    end

    local function installHooks()
        if hooksInstalled or not ensureInitialized() then return end
        hooksInstalled = true

        oldPlayerDataChanged = hookfunction(pdc._PlayerDataChanged, newcclosure(function(self, ...)
            local res = oldPlayerDataChanged(self, ...)
            reapplyAllFakeState()
            return res
        end))

        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            if self == equipRemote and getnamecallmethod() == "FireServer" then
                local weaponName, cosmeticType, cosmeticValue = ...
                local cosName = type(cosmeticValue) == "table" and cosmeticValue.Name or cosmeticValue

                local weaponData = pdc:GetWeaponData(weaponName)
                local currentEquipped = weaponData and weaponData[cosmeticType]
                local currentName = type(currentEquipped) == "table" and currentEquipped.Name or nil

                local ownedTarget = isReallyOwned(weaponName, cosName)
                local unequippingFake = (cosName == nil and currentName ~= nil and not isReallyOwned(weaponName, currentName))

                if (not ownedTarget or unequippingFake) and weaponData then
                    fakeEquipped[weaponName] = fakeEquipped[weaponName] or {}
                    if cosName == nil then
                        fakeEquipped[weaponName][cosmeticType] = false
                        weaponData[cosmeticType] = nil
                    elseif type(cosmeticValue) == "table" then
                        fakeEquipped[weaponName][cosmeticType] = copyTable(cosmeticValue)
                        weaponData[cosmeticType] = copyTable(cosmeticValue)
                    else
                        local entry = { Name = cosName }
                        fakeEquipped[weaponName][cosmeticType] = entry
                        weaponData[cosmeticType] = entry
                    end

                    savePersistedCosmetics()
                    local sig = pdc:GetDataChangedSignal("WeaponInventory")
                    if sig and sig.Fire then
                        sig:Fire(pdc.CurrentData.Data.WeaponInventory)
                    end
                    return nil
                elseif ownedTarget and fakeEquipped[weaponName] then
                    fakeEquipped[weaponName][cosmeticType] = nil
                    savePersistedCosmetics()
                end
            end
            return oldNamecall(self, ...)
        end))

        oldCvmGet = cvmMod.Get
        cvmMod.Get = function(self, key, ...)
            local ci = rawget(self, "ClientItem")
            if ci and ci.ClientFighter and ci.ClientFighter.IsLocalPlayer then
                local skin, wrap, charm = getEffectiveCosmetics(ci.Name)
                if key == "Name" and skin and skin.Name then
                    return skin.Name
                elseif key == "Wrap" and wrap then
                    return wrap
                elseif key == "Charm" and charm then
                    return charm
                end
            end
            return oldCvmGet(self, key, ...)
        end
    end

    local function applyState()
        if not (skinsPersist or anyUnlockEnabled() or hooksInstalled) then return end
        if not ensureInitialized() then return end
        installHooks()
        reapplyAllFakeState()
        local sig = pdc:GetDataChangedSignal("WeaponInventory")
        if sig and sig.Fire then
            sig:Fire(pdc.CurrentData.Data.WeaponInventory)
        end
    end

    do
        local persistApi = ToggleAPI and ToggleAPI[C.skinsPersistToggle]
        if persistApi then
            local prev = persistApi.OnToggle
            persistApi.OnToggle = function(state)
                if prev then pcall(prev, state) end
                skinsPersist = not not state
                if skinsPersist then
                    applyState()
                    savePersistedCosmetics()
                end
            end
            if persistApi.Set then
                local prevOn = persistApi.OnToggle
                persistApi.OnToggle = nil
                pcall(persistApi.Set, skinsPersist)
                persistApi.OnToggle = prevOn
            end
        end
    end

    for _, cfg in ipairs(categoryConfigs) do
        local api = ToggleAPI and ToggleAPI[cfg.control]
        if api then
            local prev = api.OnToggle
            api.OnToggle = function(state)
                if prev then pcall(prev, state) end
                unlockedTypes[cfg.typeName] = not not state
                applyState()
            end
            if api.Set then
                local prevOn = api.OnToggle
                api.OnToggle = nil
                pcall(api.Set, unlockedTypes[cfg.typeName])
                api.OnToggle = prevOn
            end
        end
    end

    if skinsPersist or anyUnlockEnabled() then
        task.spawn(applyState)
    end

    RegisterUnload(function()
        if cvmMod and oldCvmGet then
            cvmMod.Get = oldCvmGet
        end
    end)
end

-- ** Skin Unlocker Logic Ends Here ** --


---------------------------------------------------------------------------

-- =================== Very end of Your Desire =================== --

-- ** Like a wise man once said, "Show me the client's state, and I'll show you the perfect hook." - some guy lol ** --