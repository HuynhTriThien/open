local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local CONFIG = {
    ToggleKey = Enum.KeyCode.R,
    FullbrightKey = Enum.KeyCode.G,
    DistanceCull = 800,
    MaxTracked = 30,
    HighlightFill = Color3.fromRGB(255, 255, 255),
    HighlightFillTransparency = 0.5,
    HighlightOutline = Color3.fromRGB(255, 255, 255),
    HighlightOutlineTransparency = 0,
    BillboardWidth = 180,
    BillboardHeight = 25,
    BillboardOffset = Vector3.new(0, 2, 0),
    TextColor = Color3.fromRGB(255, 255, 255),
    TextStroke = 0.3,
    FullbrightBrightness = 1.0,
    FullbrightClockTime = 15,
    FullbrightFogEnd = 3000,
}

local enabled = true
local fullbrightEnabled = true
local tracked = {}
local trackedCount = 0

local ENTITY_TAGS = {"Entity", "Monster", "Mob", "DoorsEntity"}
local EXCLUDE_TAGS = {"Friendly", "Harmless", "NPC", "Ally"}
local ENTITY_ATTRS = {"IsEntity", "Entity", "IsMonster"}

local NAME_MATCH = {
    rush = true, eyes = true, dread = true, halt = true,
    figure = true, seek = true,
    jack = true, glitch = true, shadow = true, void = true,
    window = true, lookman = true,
    shy = true, giggles = true,
}

local PREFIX_NAMES = {
    "rushmoving", "rush_", "rushclone",
    "ambushmoving", "ambush_", "ambushclone",
    "seekmovingnewclone", "seekmoving", "seek_",
    "figurerig", "figurenew", "figure_",
    "grumblerig", "queengrumble",
    "giggleceiling", "giggle_",
    "gloombatswarm", "gloombat",
}

local EXCLUDED_NAMES = {
    ["dam seek"] = true, ["damseek"] = true, ["seek blob"] = true,
    seekdam = true, gloombategg = true, louie = true,
    doorfake = true, dupe = true, hide = true, ["hide monster"] = true,
    figureragdoll = true,
}
local highlightFolder = Instance.new("Folder")
highlightFolder.Name = "EntityESPHighlight"
local ok1 = pcall(function() highlightFolder.Parent = CoreGui end)
if not ok1 then highlightFolder.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local billboardFolder = Instance.new("Folder")
billboardFolder.Name = "EntityESPLabels"
local ok2 = pcall(function() billboardFolder.Parent = CoreGui end)
if not ok2 then billboardFolder.Parent = LocalPlayer:WaitForChild("PlayerGui") end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if workspace.CurrentCamera then Camera = workspace.CurrentCamera end
end)

local fullbrightSaved = nil
local lightsSaved = {}
local lightsConn = nil

local LIGHT_CLASSES = {PointLight = true, SpotLight = true, SurfaceLight = true}
local EFFECT_CLASSES = {
    BloomEffect = true, SunRaysEffect = true,
    BlurEffect = true, ColorCorrectionEffect = true,
}

local function saveLighting()
    fullbrightSaved = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        GlobalShadows = Lighting.GlobalShadows,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Ambient = Lighting.Ambient,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        atmosphereDensities = {},
        effectStates = {},
    }
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Atmosphere") then
            fullbrightSaved.atmosphereDensities[obj] = obj.Density
        elseif EFFECT_CLASSES[obj.ClassName] then
            fullbrightSaved.effectStates[obj] = obj.Enabled
        end
    end
end

local function killOneLight(light)
    if lightsSaved[light] then return end
    local state = {class = light.ClassName, Enabled = nil, Brightness = nil}
    if LIGHT_CLASSES[light.ClassName] then
        state.Enabled = light.Enabled
        state.Brightness = light.Brightness
        light.Enabled = false
    elseif light:IsA("Fire") then
        state.Enabled = light.Enabled
        light.Enabled = false
    end
    lightsSaved[light] = state
end

local function killAllLights()
    local count = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if LIGHT_CLASSES[obj.ClassName] or obj:IsA("Fire") then
            killOneLight(obj)
            count = count + 1
            if count % 100 == 0 then task.wait() end
        end
    end
end

local function restoreAllLights()
    for light, state in pairs(lightsSaved) do
        if light and light.Parent then
            pcall(function()
                if state.Enabled ~= nil then light.Enabled = state.Enabled end
                if state.Brightness ~= nil and LIGHT_CLASSES[state.class] then
                    light.Brightness = state.Brightness
                end
            end)
        end
    end
    lightsSaved = {}
end

local function applyFullbright()
    Lighting.Brightness = CONFIG.FullbrightBrightness
    Lighting.ClockTime = CONFIG.FullbrightClockTime
    Lighting.FogEnd = CONFIG.FullbrightFogEnd
    Lighting.FogStart = 500
    Lighting.GlobalShadows = false
    Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
    Lighting.Ambient = Color3.fromRGB(120, 120, 120)
    Lighting.EnvironmentDiffuseScale = 0.5
    Lighting.EnvironmentSpecularScale = 0.5
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Atmosphere") then
            obj.Density = 0.1
            obj.Haze = 0
            obj.Glare = 0
        elseif EFFECT_CLASSES[obj.ClassName] then
            obj.Enabled = false
        end
    end
    killAllLights()
    if not lightsConn then
        lightsConn = workspace.DescendantAdded:Connect(function(desc)
            if not fullbrightEnabled then return end
            if LIGHT_CLASSES[desc.ClassName] or desc:IsA("Fire") then
                killOneLight(desc)
            end
        end)
    end
    fullbrightEnabled = true
end

local function restoreLighting()
    if not fullbrightSaved then return end
    Lighting.Brightness = fullbrightSaved.Brightness
    Lighting.ClockTime = fullbrightSaved.ClockTime
    Lighting.FogEnd = fullbrightSaved.FogEnd
    Lighting.FogStart = fullbrightSaved.FogStart
    Lighting.GlobalShadows = fullbrightSaved.GlobalShadows
    Lighting.OutdoorAmbient = fullbrightSaved.OutdoorAmbient
    Lighting.Ambient = fullbrightSaved.Ambient
    Lighting.EnvironmentDiffuseScale = fullbrightSaved.EnvironmentDiffuseScale
    Lighting.EnvironmentSpecularScale = fullbrightSaved.EnvironmentSpecularScale
    for obj, density in pairs(fullbrightSaved.atmosphereDensities) do
        if obj and obj.Parent then obj.Density = density end
    end
    for obj, en in pairs(fullbrightSaved.effectStates) do
        if obj and obj.Parent then obj.Enabled = en end
    end
    restoreAllLights()
    if lightsConn then
        lightsConn:Disconnect()
        lightsConn = nil
    end
    fullbrightEnabled = false
end

saveLighting()
applyFullbright()

task.spawn(function()
    while true do
        task.wait(1)
        if fullbrightEnabled then
            Lighting.Brightness = CONFIG.FullbrightBrightness
            Lighting.ClockTime = CONFIG.FullbrightClockTime
        end
    end
end)
local function safeDestroy(obj)
    if obj then pcall(function() obj:Destroy() end) end
end

local function isAlive(model)
    if not model or not model.Parent then return false end
    if not model:IsDescendantOf(workspace) then return false end
    return true
end

local function hasAnyTag(obj, tags)
    for _, t in ipairs(tags) do
        if CollectionService:HasTag(obj, t) then return true end
    end
    return false
end

local function hasAnyAttr(obj, attrs)
    for _, a in ipairs(attrs) do
        if obj:GetAttribute(a) == true then return true end
    end
    return false
end

local function safeNameMatch(original, key)
    local lower = string.lower(original)
    if lower == key then return true end
    local start = 1
    while true do
        local s, e = string.find(lower, key, start, true)
        if not s then break end
        local before = s > 1 and lower:sub(s-1, s-1) or ""
        local after = e < #lower and lower:sub(e+1, e+1) or ""
        if (before == "" or not before:match("%w"))
           and (after == "" or not after:match("%w")) then return true end
        start = e + 1
    end
    if lower:sub(1, #key) == key then
        local nextChar = original:sub(#key + 1, #key + 1)
        if nextChar == "" then return true end
        if nextChar:match("%u") or nextChar:match("%d") then return true end
    end
    return false
end

local function matchesName(name)
    for k in pairs(NAME_MATCH) do
        if safeNameMatch(name, k) then return true end
    end
    return false
end

local function matchesPrefix(name)
    local lower = string.lower(name)
    for _, k in ipairs(PREFIX_NAMES) do
        if string.find(lower, k, 1, true) then return true end
    end
    return false
end

local function matchesBlacklist(name)
    for k in pairs(EXCLUDED_NAMES) do
        if safeNameMatch(name, k) then return true end
    end
    return false
end

local function isEntityModel(model)
    if not model or not model:IsA("Model") then return false end
    if not isAlive(model) then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if hasAnyTag(model, EXCLUDE_TAGS) then return false end
    if matchesBlacklist(model.Name) then return false end
    if hasAnyTag(model, ENTITY_TAGS) then return true end
    if hasAnyAttr(model, ENTITY_ATTRS) then return true end
    if matchesName(model.Name) then return true end
    if matchesPrefix(model.Name) then return true end
    return false
end

local function hasEntityAncestor(model)
    local p = model.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and isEntityModel(p) then return true end
        p = p.Parent
    end
    return false
end

local function getAnchorPart(model)
    if not model then return nil end
    if model:IsA("BasePart") then return model end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then return hrp end
    if model.PrimaryPart then return model.PrimaryPart end
    local head = model:FindFirstChild("Head")
    if head and head:IsA("BasePart") then return head end
    local ok, bcf = pcall(function() return model:GetBoundingBox() end)
    if ok and bcf then
        local center = bcf.Position
        local best, bestD = nil, math.huge
        for _, child in ipairs(model:GetDescendants()) do
            if child:IsA("BasePart") then
                local d = (child.Position - center).Magnitude
                if d < bestD then best, bestD = child, d end
            end
        end
        if best then return best end
    end
    return model:FindFirstChildWhichIsA("BasePart")
end

local function buildESP(model)
    local anchor = getAnchorPart(model)
    if not anchor then return nil end

    local hl = Instance.new("Highlight")
    hl.Name = "ESP_HL"
    hl.FillColor = CONFIG.HighlightFill
    hl.FillTransparency = CONFIG.HighlightFillTransparency
    hl.OutlineColor = CONFIG.HighlightOutline
    hl.OutlineTransparency = CONFIG.HighlightOutlineTransparency
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = model
    hl.Parent = highlightFolder

    local bb = Instance.new("BillboardGui")
    bb.Name = "ESP_BB"
    bb.Size = UDim2.fromOffset(CONFIG.BillboardWidth, CONFIG.BillboardHeight)
    bb.StudsOffset = CONFIG.BillboardOffset
    bb.AlwaysOnTop = true
    bb.Adornee = anchor
    bb.Parent = billboardFolder

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.fromScale(1, 1)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = CONFIG.TextColor
    txt.TextStrokeTransparency = CONFIG.TextStroke
    txt.TextScaled = true
    txt.Font = Enum.Font.Code
    txt.Text = model.Name
    txt.Parent = bb

    return {model = model, hl = hl, bb = bb, txt = txt, anchor = anchor}
end

local function removeESP(entry)
    if not entry then return end
    safeDestroy(entry.hl)
    safeDestroy(entry.bb)
end

local function tryTrack(model)
    if not enabled then return end
    if not isAlive(model) then return end
    if tracked[model] then return end
    if trackedCount >= CONFIG.MaxTracked then return end
    if hasEntityAncestor(model) then return end
    if not isEntityModel(model) then return end

    local entry = buildESP(model)
    if entry then
        tracked[model] = entry
        trackedCount = trackedCount + 1
    end
end
local function initialScan()
    local count = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") then
            tryTrack(obj)
            count = count + 1
            if count % 500 == 0 then task.wait() end
        end
    end
end

workspace.DescendantAdded:Connect(function(desc)
    if not enabled then return end
    if desc:IsA("Model") then
        task.wait(0.15)
        tryTrack(desc)
    end
end)

workspace.DescendantRemoving:Connect(function(desc)
    if desc:IsA("Model") then
        local e = tracked[desc]
        if e then
            removeESP(e)
            tracked[desc] = nil
            trackedCount = trackedCount - 1
        end
    end
end)

initialScan()

task.spawn(function()
    while true do
        task.wait(0.2)
        if not enabled then continue end
        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myHrp then continue end
        local myPos = myHrp.Position
        for model, entry in pairs(tracked) do
            if not isAlive(model) then
                removeESP(entry)
                tracked[model] = nil
                trackedCount = trackedCount - 1
            elseif entry.anchor and entry.anchor.Parent then
                local dist = (myPos - entry.anchor.Position).Magnitude
                local visible = dist <= CONFIG.DistanceCull
                if entry.hl then entry.hl.Enabled = visible end
                if entry.bb then entry.bb.Enabled = visible end
            else
                if entry.hl then entry.hl.Enabled = false end
                if entry.bb then entry.bb.Enabled = false end
            end
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == CONFIG.ToggleKey then
        enabled = not enabled
        for _, e in pairs(tracked) do removeESP(e) end
        tracked = {}
        trackedCount = 0
        if enabled then initialScan() end
    elseif input.KeyCode == CONFIG.FullbrightKey then
        if fullbrightEnabled then
            restoreLighting()
        else
            applyFullbright()
        end
    end
end)
