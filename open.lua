if _G.ESP_RUNNING and _G.ShutdownESP then pcall(_G.ShutdownESP) end
_G.ESP_RUNNING = true

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local CS = game:GetService("CollectionService")

local LP = Players.LocalPlayer

local CORE = {
    rush=true, ambush=true, figure=true, grumble=true,
    seek=true, giggles=true, gloombat=true,
    eyes=true, dread=true, halt=true, dupe=true,
}

local ITEM = {
    bulklight=true, straplight=true, glowstick=true,
    laser=true, pointer=true, shears=true,
    alarm=true, clock=true, battery=true,
    bandage=true, starlight=true, jug=true,
    fuse=true, lighter=true, flashlight=true,
    candle=true, lockpick=true, crucifix=true,
    skeleton=true, multitool=true, vitamin=true,
    gold=true, shakelight=true, smoothie=true,
    donut=true, gween=true, soda=true,
    key=true, pack=true,
}

local EXCLUDED = {
    seekdam=true, damseek=true, screech=true,
    timothy=true, spider=true, hide=true, louie=true,
}

local MAX_E, MAX_I = 25, 15

local enabled = true
local itemsEnabled = true
local gammaOn = true
local tracked = {}
local countE, countI = 0, 0
local conns = {}

local function addConn(c) table.insert(conns, c) return c end

local hlF = Instance.new("Folder")
hlF.Name = "ESP_HL"
local ok1 = pcall(function() hlF.Parent = CoreGui end)
if not ok1 then hlF.Parent = LP:WaitForChild("PlayerGui") end

local bbF = Instance.new("Folder")
bbF.Name = "ESP_BB"
local ok2 = pcall(function() bbF.Parent = CoreGui end)
if not ok2 then bbF.Parent = LP:WaitForChild("PlayerGui") end

if not _G.ESP_SAVED then
    _G.ESP_SAVED = {
        B=Lighting.Brightness, C=Lighting.ClockTime,
        F=Lighting.FogEnd, FS=Lighting.FogStart, GS=Lighting.GlobalShadows,
    }
end

local killedL, killedE = {}, {}
local lConn, eConn

local function isL(v)
    return v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") or v:IsA("Fire")
end

local function isE(v)
    return v:IsA("Atmosphere") or v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect")
end

local function killL(v)
    if killedL[v] ~= nil then return end
    killedL[v] = v.Enabled
    pcall(function() v.Enabled = false end)
end

local function killE(v)
    if killedE[v] ~= nil then return end
    local s = {}
    if v:IsA("Atmosphere") then
        s.d = v.Density
        pcall(function() v.Density = 0.1 end)
    else
        s.e = v.Enabled
        pcall(function() v.Enabled = false end)
    end
    killedE[v] = s
end

local function applyG()
    Lighting.Brightness = 1.4
    Lighting.ClockTime = 14
    Lighting.FogEnd = 3000
    Lighting.FogStart = 500
    Lighting.GlobalShadows = false
    for _, v in ipairs(workspace:GetDescendants()) do
        if isL(v) then killL(v) end
    end
    for _, v in ipairs(Lighting:GetChildren()) do
        if isE(v) then killE(v) end
    end
    if not lConn then
        lConn = addConn(workspace.DescendantAdded:Connect(function(d)
            if gammaOn and isL(d) then killL(d) end
        end))
    end
    if not eConn then
        eConn = addConn(Lighting.DescendantAdded:Connect(function(d)
            if gammaOn and isE(d) then killE(d) end
        end))
    end
end

local function restoreG()
    local s = _G.ESP_SAVED
    Lighting.Brightness = s.B
    Lighting.ClockTime = s.C
    Lighting.FogEnd = s.F
    Lighting.FogStart = s.FS
    Lighting.GlobalShadows = s.GS
    for l, w in pairs(killedL) do
        if l and l.Parent then pcall(function() l.Enabled = w end) end
    end
    for e, st in pairs(killedE) do
        if e and e.Parent then
            pcall(function()
                if st.d then e.Density = st.d end
                if st.e ~= nil then e.Enabled = st.e end
            end)
        end
    end
    killedL, killedE = {}, {}
    if lConn then lConn:Disconnect() lConn = nil end
    if eConn then eConn:Disconnect() eConn = nil end
end

applyG()

task.spawn(function()
    while _G.ESP_RUNNING do
        task.wait(3)
        if gammaOn then
            if Lighting.Brightness ~= 1.4 then Lighting.Brightness = 1.4 end
            if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
            if Lighting.FogEnd ~= 3000 then Lighting.FogEnd = 3000 end
            if Lighting.FogStart ~= 500 then Lighting.FogStart = 500 end
            if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
            for l in pairs(killedL) do if not l.Parent then killedL[l] = nil end end
            for e in pairs(killedE) do if not e.Parent then killedE[e] = nil end end
        end
    end
end)
local function normMatch(lower, tbl)
    for k in pairs(tbl) do
        if lower == k then return true end
        if lower:sub(1, #k) == k then
            local rest = lower:sub(#k + 1)
            if rest == "" or rest:match("^[%u%d_]") then return true end
        end
    end
    return false
end

local function matchEnt(name)
    local lower = string.lower(name)
    for ex in pairs(EXCLUDED) do
        if lower == ex or lower:sub(1, #ex + 1) == ex .. "_" then return false end
    end
    return normMatch(lower, CORE)
end

local function matchItem(name)
    return normMatch(string.lower(name), ITEM)
end

local function alive(m)
    return m and m.Parent and m:IsDescendantOf(workspace)
end

local function hasEntParent(m)
    local p = m.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and normMatch(string.lower(p.Name), CORE) then return true end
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

local function track(m, isItem)
    if not alive(m) then return end
    if tracked[m] then return end
    if isItem then
        if countI >= MAX_I or not itemsEnabled or not matchItem(m.Name) then return end
    else
        if countE >= MAX_E or not matchEnt(m.Name) or hasEntParent(m) then return end
        if Players:GetPlayerFromCharacter(m) then return end
    end
    local a = getAnchor(m)
    if not a then return end
    local color = isItem and Color3.fromRGB(0, 255, 0) or Color3.new(1, 1, 1)
    local hl = Instance.new("Highlight")
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.6
    hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = m
    hl.Parent = hlF
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(180, 24)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = a
    bb.Parent = bbF
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 1
    t.TextColor3 = color
    t.TextStrokeTransparency = 0.3
    t.TextScaled = true
    t.Font = Enum.Font.Code
    t.Text = m.Name
    t.Parent = bb
    tracked[m] = {hl=hl, bb=bb, a=a, isItem=isItem}
    if isItem then countI = countI + 1 else countE = countE + 1 end
end

local function untrack(m)
    local e = tracked[m]
    if e then
        removeE(e)
        tracked[m] = nil
        if e.isItem then countI = countI - 1 else countE = countE - 1 end
    end
end
local function scanE()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and not tracked[v] then track(v, false) end
    end
end

local function scanI()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and not tracked[v] and matchItem(v.Name) then
            track(v, true)
        end
    end
    for _, v in ipairs(CS:GetTagged("Item")) do
        if v:IsA("Model") and not tracked[v] then track(v, true) end
    end
end

scanE()
if itemsEnabled then scanI() end

addConn(workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Model") then
        task.spawn(function()
            local tries = 0
            while tries < 5 and not tracked[d] and alive(d) do
                task.wait(0.15)
                tries = tries + 1
                if matchEnt(d.Name) then track(d, false) end
                if itemsEnabled and matchItem(d.Name) then track(d, true) end
            end
        end)
    elseif d:IsA("BasePart") then
        local p = d.Parent
        if p and p:IsA("Model") and not tracked[p] then
            local isE = matchEnt(p.Name)
            local isI = itemsEnabled and matchItem(p.Name)
            if isE or isI then
                task.defer(function() track(p, isI and not isE) end)
            end
        end
    end
end))

addConn(workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Model") then untrack(d) end
end))

local scanTick = 0
task.spawn(function()
    while _G.ESP_RUNNING do
        task.wait(0.3)
        if not enabled then continue end
        scanTick = scanTick + 1
        local ch = LP.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local pos = hrp.Position
        for m, e in pairs(tracked) do
            if not alive(m) then
                untrack(m)
            elseif e.isItem then
                if not itemsEnabled or not matchItem(m.Name) then
                    untrack(m)
                elseif not e.hl or not e.hl.Parent then
                    untrack(m)
                    track(m, true)
                elseif not e.a or not e.a.Parent then
                    local na = getAnchor(m)
                    e.a = na
                    if na and e.bb then e.bb.Adornee = na end
                else
                    local d = (pos - e.a.Position).Magnitude
                    local v = d <= 400
                    if e.hl then e.hl.Enabled = v end
                    if e.bb then e.bb.Enabled = v end
                end
            else
                if not matchEnt(m.Name) then
                    untrack(m)
                elseif not e.hl or not e.hl.Parent then
                    untrack(m)
                    track(m, false)
                elseif not e.a or not e.a.Parent then
                    local na = getAnchor(m)
                    e.a = na
                    if na and e.bb then e.bb.Adornee = na end
                else
                    local d = (pos - e.a.Position).Magnitude
                    local v = d <= 1200
                    if e.hl then e.hl.Enabled = v end
                    if e.bb then e.bb.Enabled = v end
                end
            end
        end
        if scanTick % 30 == 0 then
            if itemsEnabled then scanI() end
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("Model") and not tracked[v] and matchEnt(v.Name) then
                    track(v, false)
                end
            end
        end
    end
end)

addConn(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.R then
        enabled = not enabled
        for m, e in pairs(tracked) do removeE(e) end
        tracked = {}
        countE, countI = 0, 0
        if enabled then
            scanE()
            if itemsEnabled then scanI() end
        end
    elseif i.KeyCode == Enum.KeyCode.G then
        gammaOn = not gammaOn
        if gammaOn then applyG() else restoreG() end
    elseif i.KeyCode == Enum.KeyCode.V then
        itemsEnabled = not itemsEnabled
        for m, e in pairs(tracked) do
            if e.isItem then untrack(m) end
        end
        if itemsEnabled and enabled then scanI() end
    end
end))

_G.ShutdownESP = function()
    _G.ESP_RUNNING = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    for m, e in pairs(tracked) do removeE(e) end
    tracked = {}
    countE, countI = 0, 0
    restoreG()
    pcall(function() hlF:Destroy() end)
    pcall(function() bbF:Destroy() end)
end
