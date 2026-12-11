if _G.ESP_RUNNING and _G.ShutdownESP then pcall(_G.ShutdownESP) end
_G.ESP_RUNNING = true

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer

local EXACT = {
    RushMoving=true, AmbushMoving=true,
    FigureRig=true, FigureRagdoll=true, Figure=true,
    GrumbleRig=true, SeekMoving=true,
    Giggles=true, GloombatSwarm=true,
    Eyes=true, Dread=true, Halt=true,
}
local EXCLUDED = { SeekDam=true, Screech=true, Timothy=true, Spider=true, Hide=true, Dupe=true }

local enabled = true
local gammaOn = true
local tracked = {}
local trackedCount = 0
local MAX_TRACKED = 30
local conns = {}

local function addConn(c) table.insert(conns, c) return c end

local hlFolder = Instance.new("Folder")
hlFolder.Name = "ESP_HL"
local ok = pcall(function() hlFolder.Parent = CoreGui end)
if not ok then hlFolder.Parent = LP:WaitForChild("PlayerGui") end

local bbFolder = Instance.new("Folder")
bbFolder.Name = "ESP_BB"
local ok2 = pcall(function() bbFolder.Parent = CoreGui end)
if not ok2 then bbFolder.Parent = LP:WaitForChild("PlayerGui") end

if not _G.ESP_SAVED then
    _G.ESP_SAVED = {
        B = Lighting.Brightness, C = Lighting.ClockTime,
        F = Lighting.FogEnd, FS = Lighting.FogStart, GS = Lighting.GlobalShadows,
    }
end

local killedLights = {}
local killedEffects = {}
local lightConn = nil
local effectConn = nil

local function isLight(v)
    return v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") or v:IsA("Fire")
end

local function isEffect(v)
    return v:IsA("Atmosphere") or v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect")
end

local function killLight(v)
    if killedLights[v] ~= nil then return end
    killedLights[v] = v.Enabled
    pcall(function() v.Enabled = false end)
end

local function killEffect(v)
    if killedEffects[v] ~= nil then return end
    local s = {}
    if v:IsA("Atmosphere") then
        s.density = v.Density
        pcall(function() v.Density = 0.1 end)
    else
        s.enabled = v.Enabled
        pcall(function() v.Enabled = false end)
    end
    killedEffects[v] = s
end

local function applyGamma()
    Lighting.Brightness = 1.0
    Lighting.ClockTime = 15
    Lighting.FogEnd = 3000
    Lighting.FogStart = 500
    Lighting.GlobalShadows = false
    for _, v in ipairs(workspace:GetDescendants()) do
        if isLight(v) then killLight(v) end
    end
    for _, v in ipairs(Lighting:GetChildren()) do
        if isEffect(v) then killEffect(v) end
    end
    if not lightConn then
        lightConn = addConn(workspace.DescendantAdded:Connect(function(d)
            if gammaOn and isLight(d) then killLight(d) end
        end))
    end
    if not effectConn then
        effectConn = addConn(Lighting.DescendantAdded:Connect(function(d)
            if gammaOn and isEffect(d) then killEffect(d) end
        end))
    end
end

local function restoreGamma()
    local s = _G.ESP_SAVED
    Lighting.Brightness = s.B
    Lighting.ClockTime = s.C
    Lighting.FogEnd = s.F
    Lighting.FogStart = s.FS
    Lighting.GlobalShadows = s.GS
    for light, was in pairs(killedLights) do
        if light and light.Parent then pcall(function() light.Enabled = was end) end
    end
    for eff, st in pairs(killedEffects) do
        if eff and eff.Parent then
            pcall(function()
                if st.density ~= nil then eff.Density = st.density end
                if st.enabled ~= nil then eff.Enabled = st.enabled end
            end)
        end
    end
    killedLights = {}
    killedEffects = {}
    if lightConn then lightConn:Disconnect() lightConn = nil end
    if effectConn then effectConn:Disconnect() effectConn = nil end
end

applyGamma()

task.spawn(function()
    while true do
        task.wait(3)
        if gammaOn then
            if Lighting.Brightness ~= 1.0 then Lighting.Brightness = 1.0 end
            if Lighting.ClockTime ~= 15 then Lighting.ClockTime = 15 end
            if Lighting.FogEnd ~= 3000 then Lighting.FogEnd = 3000 end
            if Lighting.FogStart ~= 500 then Lighting.FogStart = 500 end
            if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
            for light in pairs(killedLights) do
                if not light.Parent then killedLights[light] = nil end
            end
            for eff in pairs(killedEffects) do
                if not eff.Parent then killedEffects[eff] = nil end
            end
        end
    end
end)
local function alive(m)
    return m and m.Parent and m:IsDescendantOf(workspace)
end

local function hasEntityParent(m)
    local p = m.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and EXACT[p.Name] then return true end
        p = p.Parent
    end
    return false
end

local function getAnchor(m)
    if m:IsA("BasePart") then return m end
    local h = m:FindFirstChild("Head")
    if h and h:IsA("BasePart") then return h end
    local ok, bcf = pcall(function() return m:GetBoundingBox() end)
    if ok and bcf then
        local c = bcf.Position
        local best, bd = nil, math.huge
        for _, v in ipairs(m:GetDescendants()) do
            if v:IsA("BasePart") then
                local d = (v.Position - c).Magnitude
                if d < bd then best, bd = v, d end
            end
        end
        if best then return best end
    end
    return m:FindFirstChildWhichIsA("BasePart")
end

local function removeE(e)
    if e.hl then pcall(function() e.hl:Destroy() end) end
    if e.bb then pcall(function() e.bb:Destroy() end) end
end

local function track(m)
    if not enabled then return end
    if not m or not m:IsA("Model") then return end
    if not alive(m) then return end
    if tracked[m] then return end
    if trackedCount >= MAX_TRACKED then return end
    if not EXACT[m.Name] then return end
    if EXCLUDED[m.Name] then return end
    if Players:GetPlayerFromCharacter(m) then return end
    if hasEntityParent(m) then return end

    local a = getAnchor(m)
    if not a then return end

    local hl = Instance.new("Highlight")
    hl.FillColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.6
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = m
    hl.Parent = hlFolder

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(180, 24)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = a
    bb.Parent = bbFolder

    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 1
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextStrokeTransparency = 0.3
    t.TextScaled = true
    t.Font = Enum.Font.Code
    t.Text = m.Name
    t.Parent = bb

    tracked[m] = {hl = hl, bb = bb, a = a}
    trackedCount = trackedCount + 1
end

local function untrack(m)
    local e = tracked[m]
    if e then
        removeE(e)
        tracked[m] = nil
        trackedCount = trackedCount - 1
    end
end
local function scanAll()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") then track(v) end
    end
end

scanAll()

addConn(workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Model") and EXACT[d.Name] then
        task.spawn(function()
            local tries = 0
            while tries < 5 and not tracked[d] and alive(d) do
                task.wait(0.15)
                tries = tries + 1
                track(d)
            end
        end)
    elseif d:IsA("BasePart") then
        local p = d.Parent
        if p and p:IsA("Model") and EXACT[p.Name] and not tracked[p] then
            task.defer(function() track(p) end)
        end
    end
end))

addConn(workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Model") then untrack(d) end
end))

task.spawn(function()
    while true do
        task.wait(10)
        if not enabled then continue end
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("Model") and EXACT[v.Name] and not tracked[v] then
                track(v)
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.3)
        if not enabled then continue end
        local ch = LP.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local pos = hrp.Position
        for m, e in pairs(tracked) do
            if not alive(m) then
                untrack(m)
            elseif not EXACT[m.Name] or EXCLUDED[m.Name] then
                untrack(m)
            elseif not e.hl or not e.hl.Parent then
                untrack(m)
                track(m)
            elseif not e.a or not e.a.Parent then
                local newA = getAnchor(m)
                e.a = newA
                if newA and e.bb then e.bb.Adornee = newA end
            else
                local d = (pos - e.a.Position).Magnitude
                local v = d <= 1200
                if e.hl then e.hl.Enabled = v end
                if e.bb then e.bb.Enabled = v end
            end
        end
    end
end)

addConn(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.R then
        enabled = not enabled
        for _, e in pairs(tracked) do removeE(e) end
        tracked = {}
        trackedCount = 0
        if enabled then scanAll() end
    elseif i.KeyCode == Enum.KeyCode.G then
        gammaOn = not gammaOn
        if gammaOn then applyGamma() else restoreGamma() end
    end
end))

_G.ShutdownESP = function()
    _G.ESP_RUNNING = false
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    conns = {}
    for _, e in pairs(tracked) do removeE(e) end
    tracked = {}
    trackedCount = 0
    restoreGamma()
    pcall(function() hlFolder:Destroy() end)
    pcall(function() bbFolder:Destroy() end)
end
