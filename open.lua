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

local hlFolder = Instance.new("Folder")
hlFolder.Name = "ESP_HL"
local ok = pcall(function() hlFolder.Parent = CoreGui end)
if not ok then hlFolder.Parent = LP:WaitForChild("PlayerGui") end

local bbFolder = Instance.new("Folder")
bbFolder.Name = "ESP_BB"
local ok2 = pcall(function() bbFolder.Parent = CoreGui end)
if not ok2 then bbFolder.Parent = LP:WaitForChild("PlayerGui") end

local saved = {
    B = Lighting.Brightness, C = Lighting.ClockTime,
    F = Lighting.FogEnd, FS = Lighting.FogStart, GS = Lighting.GlobalShadows,
}
local killedLights = {}
local lightConn = nil

local function killLights()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") or v:IsA("Fire") then
            if killedLights[v] == nil then
                killedLights[v] = v.Enabled
                pcall(function() v.Enabled = false end)
            end
        end
    end
end

local function restoreLights()
    for light, was in pairs(killedLights) do
        if light and light.Parent then
            pcall(function() light.Enabled = was end)
        end
    end
    killedLights = {}
end

local function gammaOnFn()
    Lighting.Brightness = 1.0
    Lighting.ClockTime = 15
    Lighting.FogEnd = 3000
    Lighting.FogStart = 500
    Lighting.GlobalShadows = false
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") then v.Density = 0.1 end
        if v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") then
            v.Enabled = false
        end
    end
    killLights()
    if not lightConn then
        lightConn = workspace.DescendantAdded:Connect(function(d)
            if not gammaOn then return end
            if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") or d:IsA("Fire") then
                killedLights[d] = d.Enabled
                pcall(function() d.Enabled = false end)
            end
        end)
    end
end

local function gammaOff()
    Lighting.Brightness = saved.B
    Lighting.ClockTime = saved.C
    Lighting.FogEnd = saved.F
    Lighting.FogStart = saved.FS
    Lighting.GlobalShadows = saved.GS
    restoreLights()
    if lightConn then lightConn:Disconnect() lightConn = nil end
end

gammaOnFn()

task.spawn(function()
    while true do
        task.wait(3)
        if gammaOn and Lighting.Brightness ~= 1.0 then
            Lighting.Brightness = 1.0
            Lighting.ClockTime = 15
        end
    end
end)
local function alive(m)
    return m and m.Parent and m:IsDescendantOf(workspace)
end

local function isTarget(m)
    if not m or not m:IsA("Model") then return false end
    if not alive(m) then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    if EXCLUDED[m.Name] then return false end
    return EXACT[m.Name] == true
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
end
local function scanAll()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") then track(v) end
    end
end

scanAll()

workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Model") then
        task.defer(function() track(d) end)
    end
end)

workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Model") then
        local e = tracked[d]
        if e then removeE(e) tracked[d] = nil end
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
                removeE(e)
                tracked[m] = nil
            elseif e.a and e.a.Parent then
                local d = (pos - e.a.Position).Magnitude
                local v = d <= 1200
                if e.hl then e.hl.Enabled = v end
                if e.bb then e.bb.Enabled = v end
            else
                if e.hl then e.hl.Enabled = false end
                if e.bb then e.bb.Enabled = false end
            end
        end
    end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.R then
        enabled = not enabled
        for _, e in pairs(tracked) do removeE(e) end
        tracked = {}
        if enabled then scanAll() end
    elseif i.KeyCode == Enum.KeyCode.G then
        gammaOn = not gammaOn
        if gammaOn then gammaOnFn() else gammaOff() end
    end
end)
