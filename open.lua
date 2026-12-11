local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local CONFIG = {
    ToggleKey = Enum.KeyCode.R,
    FullbrightKey = Enum.KeyCode.G,
    AnchorRefresh = 20,
    SlowDebounce = 0.3,
    DistanceCull = 1000,
    MaxTracked = 40,
    LineThickness = 2,
    LineColor = Color3.fromRGB(255, 255, 255),
    TextColor = Color3.fromRGB(255, 255, 255),
    TextStroke = 0.35,
    BillboardWidth = 200,
    BillboardHeight = 22,
    BillboardOffset = Vector3.new(0, 2.5, 0),
    DistanceLabelWidth = 90,
    DistanceLabelHeight = 16,
    FullbrightBrightness = 1.0,
    FullbrightClockTime = 15,
    FullbrightFogEnd = 3000,
}

local enabled = true
local fullbrightEnabled = true
local tracked = {}
local dirtyModels = {}
local trackedCount = 0

local ENTITY_TAGS = {"Entity", "Monster", "Mob", "DoorsEntity"}
local EXCLUDE_TAGS = {"Friendly", "Harmless", "NPC", "Ally"}
local ENTITY_ATTRS = {"IsEntity", "Entity", "IsMonster"}

local NAME_MATCH = {
    rush = true, eyes = true, dread = true, halt = true,
    figure = true, seek = true,
    jack = true, glitch = true, shadow = true, void = true,
    window = true, lookman = true,
    timothy = true, spider = true, screech = true,
    grumble = true, giggles = true,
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
local billboardFolder = Instance.new("Folder")
billboardFolder.Name = "EntityESPLabels"
local ok = pcall(function() billboardFolder.Parent = CoreGui end)
if not ok then billboardFolder.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EntityESPLines"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 10
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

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

local removeESP, tryTrack, getAnchorPart, refreshAnchor, validateESP, isAnchorValid
local function safeDestroy(obj)
    if obj then pcall(function() obj:Destroy() end) end
end

local function isAlive(model)
    if not model or not model.Parent then return false end
    if not model:IsDescendantOf(workspace) then return false end
    return true
end

isAnchorValid = function(anchor, model)
    if not anchor or not anchor.Parent then return false end
    if not anchor:IsA("BasePart") then return false end
    if not anchor:IsDescendantOf(model) then return false end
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

local function matchesName(original)
    for key in pairs(NAME_MATCH) do
        if safeNameMatch(original, key) then return true end
    end
    return false
end

local function matchesPrefix(original)
    local lower = string.lower(original)
    for _, key in ipairs(PREFIX_NAMES) do
        if string.find(lower, key, 1, true) then return true end
    end
    return false
end

local function matchesBlacklist(original)
    for key in pairs(EXCLUDED_NAMES) do
        if safeNameMatch(original, key) then return true end
    end
    return false
end
local function hasAncestorTracked(model)
    local p = model.Parent
    while p and p ~= workspace do
        if tracked[p] then return true end
        p = p.Parent
    end
    return false
end

local function removeDescendantTracks(model)
    for otherModel, entry in pairs(tracked) do
        if otherModel ~= model and otherModel:IsDescendantOf(model) then
            removeESP(entry)
            tracked[otherModel] = nil
            trackedCount = trackedCount - 1
        end
    end
end

local function findCenterPart(model)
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
    local largest, size = nil, 0
    for _, child in ipairs(model:GetDescendants()) do
        if child:IsA("BasePart") then
            local s = child.Size.Magnitude
            if s > size then largest, size = child, s end
        end
    end
    return largest
end

getAnchorPart = function(model)
    if not model then return nil end
    if model:IsA("BasePart") then return model end
    local head = model:FindFirstChild("Head")
    if head and head:IsA("BasePart") then return head end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then return hrp end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.RootPart then return hum.RootPart end
    if model.PrimaryPart then return model.PrimaryPart end
    return findCenterPart(model)
end

local function hasDuplicatePrefix(model, myAnchorPos)
    local lower = string.lower(model.Name)
    local prefix = nil
    for key in pairs(NAME_MATCH) do
        if string.find(lower, key, 1, true) then prefix = key break end
    end
    if not prefix then
        for _, key in ipairs(PREFIX_NAMES) do
            if string.find(lower, key, 1, true) then prefix = key break end
        end
    end
    if not prefix then return false end

    for other, entry in pairs(tracked) do
        if other ~= model and entry.anchorPosition then
            if string.find(string.lower(other.Name), prefix, 1, true) then
                if (entry.anchorPosition - myAnchorPos).Magnitude < 15 then
                    return true
                end
            end
        end
    end
    return false
end

local function isEntity(model)
    if not model or not model:IsA("Model") then return false end
    if not isAlive(model) then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if hasAnyTag(model, EXCLUDE_TAGS) then return false end
    if hasAncestorTracked(model) then return false end
    if matchesBlacklist(model.Name) then return false end
    if hasAnyTag(model, ENTITY_TAGS) then return true end
    if hasAnyAttr(model, ENTITY_ATTRS) then return true end
    if matchesName(model.Name) then return true end
    if matchesPrefix(model.Name) then return true end
    return false
end
local function createBillboard(model, anchor)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EntityLabel"
    billboard.Size = UDim2.fromOffset(CONFIG.BillboardWidth, CONFIG.BillboardHeight)
    billboard.StudsOffset = CONFIG.BillboardOffset
    billboard.AlwaysOnTop = true
    billboard.Adornee = anchor
    billboard.Parent = billboardFolder
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = CONFIG.TextColor
    label.TextStrokeTransparency = CONFIG.TextStroke
    label.TextScaled = true
    label.Font = Enum.Font.Code
    label.Text = model.Name
    label.Parent = billboard
    return billboard, label
end

local function createLine()
    local line = Instance.new("Frame")
    line.Name = "EntityLine"
    line.BackgroundColor3 = CONFIG.LineColor
    line.BorderSizePixel = 0
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Visible = false
    line.Parent = screenGui
    return line
end

local function createDistanceLabel()
    local label = Instance.new("TextLabel")
    label.Name = "EntityDistance"
    label.Size = UDim2.fromOffset(CONFIG.DistanceLabelWidth, CONFIG.DistanceLabelHeight)
    label.BackgroundTransparency = 1
    label.TextColor3 = CONFIG.TextColor
    label.TextStrokeTransparency = CONFIG.TextStroke
    label.TextScaled = true
    label.Font = Enum.Font.Code
    label.AnchorPoint = Vector2.new(0.5, 0.5)
    label.Visible = false
    label.Parent = screenGui
    return label
end

removeESP = function(entry)
    if not entry then return end
    safeDestroy(entry.billboard)
    safeDestroy(entry.line)
    safeDestroy(entry.distLabel)
end

local function buildESP(model)
    local anchor = getAnchorPart(model)
    if not anchor then return nil end
    local billboard, nameLabel = createBillboard(model, anchor)
    return {
        model = model, anchor = anchor,
        anchorPosition = anchor.Position,
        billboard = billboard, nameLabel = nameLabel,
        line = createLine(), distLabel = createDistanceLabel(),
        lastAnchorUpdate = os.clock(),
    }
end

validateESP = function(model, entry)
    if not entry then return false end
    if not entry.billboard or not entry.billboard.Parent then
        safeDestroy(entry.billboard)
        local anchor = entry.anchor
        if not anchor or not anchor.Parent then anchor = getAnchorPart(model) end
        if not anchor then return false end
        local billboard, label = createBillboard(model, anchor)
        entry.billboard = billboard
        entry.nameLabel = label
        entry.anchor = anchor
        entry.anchorPosition = anchor.Position
    elseif not entry.nameLabel or not entry.nameLabel.Parent then
        safeDestroy(entry.nameLabel)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = CONFIG.TextColor
        label.TextStrokeTransparency = CONFIG.TextStroke
        label.TextScaled = true
        label.Font = Enum.Font.Code
        label.Text = model.Name
        label.Parent = entry.billboard
        entry.nameLabel = label
    end
    if not entry.line or not entry.line.Parent then
        safeDestroy(entry.line)
        entry.line = createLine()
    end
    if not entry.distLabel or not entry.distLabel.Parent then
        safeDestroy(entry.distLabel)
        entry.distLabel = createDistanceLabel()
    end
    return true
end

refreshAnchor = function(model, entry)
    if not entry then return end
    if not entry.billboard or not entry.billboard.Parent then return end
    local newAnchor = getAnchorPart(model)
    if newAnchor ~= entry.anchor then
        entry.anchor = newAnchor
        entry.billboard.Adornee = newAnchor
    end
    if newAnchor then entry.anchorPosition = newAnchor.Position end
    entry.lastAnchorUpdate = os.clock()
end
tryTrack = function(model)
    if not enabled then return end
    if not isAlive(model) then return end
    if tracked[model] then return end
    if hasAncestorTracked(model) then return end
    if trackedCount >= CONFIG.MaxTracked then return end
    if not isEntity(model) then return end

    local myAnchor = getAnchorPart(model)
    if not myAnchor then return end
    if hasDuplicatePrefix(model, myAnchor.Position) then return end

    local entry = buildESP(model)
    if entry then
        tracked[model] = entry
        trackedCount = trackedCount + 1
        removeDescendantTracks(model)
    end
end

local function markDirty(model)
    if not enabled or not model then return end
    if tracked[model] then return end

    if hasAnyTag(model, ENTITY_TAGS) or hasAnyAttr(model, ENTITY_ATTRS)
       or matchesName(model.Name) or matchesPrefix(model.Name) then
        local anchor = getAnchorPart(model)
        if anchor then
            tryTrack(model)
            return
        end
    end

    if dirtyModels[model] then return end
    dirtyModels[model] = true
    task.delay(CONFIG.SlowDebounce, function()
        dirtyModels[model] = nil
        if not enabled or not isAlive(model) then return end
        local entry = tracked[model]
        if entry then
            refreshAnchor(model, entry)
            validateESP(model, entry)
        else
            tryTrack(model)
        end
    end)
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

task.spawn(function()
    while true do
        task.wait(CONFIG.AnchorRefresh)
        if enabled then
            local now = os.clock()
            for model, entry in pairs(tracked) do
                if isAlive(model) then
                    if not isAnchorValid(entry.anchor, model)
                       or now - entry.lastAnchorUpdate > CONFIG.AnchorRefresh then
                        validateESP(model, entry)
                        refreshAnchor(model, entry)
                    end
                else
                    removeESP(entry)
                    tracked[model] = nil
                    trackedCount = trackedCount - 1
                end
            end
        end
    end
end)

workspace.DescendantAdded:Connect(function(desc)
    if not enabled then return end
    if desc:IsA("Model") then
        markDirty(desc)
    elseif desc:IsA("BasePart") then
        local parent = desc.Parent
        while parent and parent ~= workspace do
            if parent:IsA("Model") then
                if tracked[parent] then break end
                if hasAnyTag(parent, ENTITY_TAGS) or hasAnyAttr(parent, ENTITY_ATTRS)
                   or matchesName(parent.Name) or matchesPrefix(parent.Name) then
                    markDirty(parent)
                end
            end
            parent = parent.Parent
        end
    end
end)

workspace.DescendantRemoving:Connect(function(desc)
    if desc:IsA("Model") then
        local entry = tracked[desc]
        if entry then
            removeESP(entry)
            tracked[desc] = nil
            trackedCount = trackedCount - 1
        end
    end
end)

initialScan()

RunService.RenderStepped:Connect(function()
    if not enabled then return end
    if not Camera or not Camera.Parent then
        Camera = workspace.CurrentCamera
        if not Camera then return end
    end

    local myChar = LocalPlayer.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local my2D = nil
    local myPos = nil

    if myHrp then
        myPos = myHrp.Position
        local sp = Camera:WorldToViewportPoint(myPos)
        if sp.Z > 0 then my2D = Vector2.new(sp.X, sp.Y) end
    end

    for model, entry in pairs(tracked) do
        if not isAlive(model) then
            removeESP(entry)
            tracked[model] = nil
            trackedCount = trackedCount - 1
        elseif not my2D or not myPos then
            if entry.line then entry.line.Visible = false end
            if entry.distLabel then entry.distLabel.Visible = false end
            if entry.billboard then entry.billboard.Enabled = false end
        else
            if entry.billboard and not entry.billboard.Enabled then
                entry.billboard.Enabled = true
            end
            local anchor = entry.anchor
            if not anchor or not anchor.Parent then
                if entry.line then entry.line.Visible = false end
                if entry.distLabel then entry.distLabel.Visible = false end
                if entry.billboard then entry.billboard.Enabled = false end
            else
                local dist = (myPos - anchor.Position).Magnitude
                if dist > CONFIG.DistanceCull then
                    if entry.line then entry.line.Visible = false end
                    if entry.distLabel then entry.distLabel.Visible = false end
                    if entry.billboard then entry.billboard.Enabled = false end
                else
                    local ts = Camera:WorldToViewportPoint(anchor.Position)
                    if ts.Z < 0 then
                        if entry.line then entry.line.Visible = false end
                        if entry.distLabel then entry.distLabel.Visible = false end
                        if entry.billboard then entry.billboard.Enabled = false end
                    else
                        local t2D = Vector2.new(ts.X, ts.Y)
                        local d = t2D - my2D
                        local len = d.Magnitude
                        if len < 1 then
                            if entry.line then entry.line.Visible = false end
                            if entry.distLabel then entry.distLabel.Visible = false end
                        else
                            local mx = (my2D.X + t2D.X) / 2
                            local my = (my2D.Y + t2D.Y) / 2
                            entry.line.Position = UDim2.fromOffset(mx, my)
                            entry.line.Size = UDim2.fromOffset(len, CONFIG.LineThickness)
                            entry.line.Rotation = math.deg(math.atan2(d.Y, d.X))
                            entry.line.Visible = true
                            entry.distLabel.Position = UDim2.fromOffset(mx, my - 12)
                            entry.distLabel.Text = string.format("%d studs", math.floor(dist))
                            entry.distLabel.Visible = true
                        end
                    end
                end
            end
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == CONFIG.ToggleKey then
        enabled = not enabled
        for _, entry in pairs(tracked) do removeESP(entry) end
        tracked = {}
        trackedCount = 0
        for k in pairs(dirtyModels) do dirtyModels[k] = nil end
        if enabled then initialScan() end
    elseif input.KeyCode == CONFIG.FullbrightKey then
        if fullbrightEnabled then
            restoreLighting()
        else
            applyFullbright()
        end
    end
end)
