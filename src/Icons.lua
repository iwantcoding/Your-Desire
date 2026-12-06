-- ─────────────── ✦ Rivals - Your Desire (Icons) ✦ ───────────────
--  Vector UI icons built with Roblox GUI primitives
-- ────────────────────────────────────────────────────────────────

local Icons = {}

local function makeTintTracker(defaultColor)
    local parts = {}
    local current = defaultColor or Color3.new(1, 1, 1)

    local function register(inst, prop)
        inst[prop] = current
        table.insert(parts, { inst = inst, prop = prop })
    end

    local function setColor(color)
        current = color
        for _, p in ipairs(parts) do
            if p.inst and p.inst.Parent then
                p.inst[p.prop] = color
            end
        end
    end

    return register, setColor
end

local function makeBox(parent, register, sz, pos, radius, strokeOnly, thickness)
    local f = Instance.new("Frame")
    f.Size = sz
    f.Position = pos
    f.BorderSizePixel = 0
    f.BackgroundTransparency = strokeOnly and 1 or 0
    f.Parent = parent

    if radius then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(radius, 0)
        c.Parent = f
    end

    if strokeOnly then
        local s = Instance.new("UIStroke")
        s.Thickness = thickness or 1.5
        s.Parent = f
        register(s, "Color")
    else
        register(f, "BackgroundColor3")
    end

    return f
end

local function drawVisuals(holder, register)
    local clip = Instance.new("Frame")
    clip.Name = "EyeClip"
    clip.Size = UDim2.new(0, 16, 0, 12)
    clip.Position = UDim2.new(0, 1, 0, 3)
    clip.BackgroundTransparency = 1
    clip.ClipsDescendants = true
    clip.Parent = holder

    -- Symmetrical R=10 eyelid arcs meeting at (0, 6) and (16, 6) inside clip
    makeBox(clip, register, UDim2.new(0, 20, 0, 20), UDim2.new(0, -2, 0, 2), 1, true, 1.5)
    makeBox(clip, register, UDim2.new(0, 20, 0, 20), UDim2.new(0, -2, 0, -10), 1, true, 1.5)

    local pupil = makeBox(holder, register, UDim2.new(0, 5, 0, 5), UDim2.new(0, 9, 0, 9), 1, false)
    pupil.AnchorPoint = Vector2.new(0.5, 0.5)
end

local function drawCombat(holder, register)
    makeBox(holder, register, UDim2.new(0, 12, 0, 12), UDim2.new(0, 3, 0, 3), 1, true, 1.5)
    makeBox(holder, register, UDim2.new(0, 16, 0, 2), UDim2.new(0, 1, 0, 8), 1, false)
    makeBox(holder, register, UDim2.new(0, 2, 0, 16), UDim2.new(0, 8, 0, 1), 1, false)
end

local function drawRage(holder, register)
    -- Crossed blades + hilts
    local bladeA = makeBox(holder, register, UDim2.new(0, 16, 0, 2), UDim2.new(0, 9, 0, 9), 1, false)
    bladeA.AnchorPoint = Vector2.new(0.5, 0.5)
    bladeA.Rotation = -45

    local guardA = makeBox(holder, register, UDim2.new(0, 6, 0, 2), UDim2.new(0, 5, 0, 13), 1, false)
    guardA.AnchorPoint = Vector2.new(0.5, 0.5)
    guardA.Rotation = 45

    local bladeB = makeBox(holder, register, UDim2.new(0, 16, 0, 2), UDim2.new(0, 9, 0, 9), 1, false)
    bladeB.AnchorPoint = Vector2.new(0.5, 0.5)
    bladeB.Rotation = 45

    local guardB = makeBox(holder, register, UDim2.new(0, 6, 0, 2), UDim2.new(0, 13, 0, 13), 1, false)
    guardB.AnchorPoint = Vector2.new(0.5, 0.5)
    guardB.Rotation = -45
end

local function drawSettings(holder, register)
    makeBox(holder, register, UDim2.new(0, 14, 0, 2), UDim2.new(0, 2, 0, 4), 1, false)
    makeBox(holder, register, UDim2.new(0, 5, 0, 5), UDim2.new(0, 4, 0, 2.5), 1, false)
    makeBox(holder, register, UDim2.new(0, 14, 0, 2), UDim2.new(0, 2, 0, 12), 1, false)
    makeBox(holder, register, UDim2.new(0, 5, 0, 5), UDim2.new(0, 10, 0, 10.5), 1, false)
end

local function drawCustomization(holder, register)
    makeBox(holder, register, UDim2.new(0, 14, 0, 14), UDim2.new(0, 2, 0, 2), 1, true, 1.5)
    makeBox(holder, register, UDim2.new(0, 4, 0, 4), UDim2.new(0, 5, 0, 5), 1, false)
    makeBox(holder, register, UDim2.new(0, 4, 0, 4), UDim2.new(0, 10, 0, 9), 1, false)
end

local CATEGORY_BUILDERS = {
    Visuals = drawVisuals,
    Combat = drawCombat,
    Rage = drawRage,
    Settings = drawSettings,
    Customization = drawCustomization,
}

function Icons.Category(kind, parent, initialColor)
    local holder = Instance.new("Frame")
    holder.Name = "Icon"
    holder.Size = UDim2.new(0, 18, 0, 18)
    holder.Position = UDim2.new(0, 10, 0.5, -9)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local register, setColor = makeTintTracker(initialColor)
    local builder = CATEGORY_BUILDERS[kind] or drawCustomization
    builder(holder, register)
    return setColor
end

function Icons.Search(parent, initialColor, zIndex)
    local z = zIndex or 23
    local holder = Instance.new("Frame")
    holder.Name = "SearchIcon"
    holder.Size = UDim2.new(0, 14, 0, 14)
    holder.Position = UDim2.new(0, 11, 0.5, -7)
    holder.BackgroundTransparency = 1
    holder.ZIndex = z
    holder.Parent = parent

    local register, setColor = makeTintTracker(initialColor)

    local ring = makeBox(holder, register, UDim2.new(0, 9, 0, 9), UDim2.new(0, 1, 0, 1), 1, true, 1.5)
    ring.ZIndex = z

    local handle = makeBox(holder, register, UDim2.new(0, 5, 0, 1.5), UDim2.new(0, 8, 0, 10), nil, false)
    handle.Rotation = 45
    handle.ZIndex = z

    return {
        frame = holder,
        setColor = setColor,
    }
end

return Icons
