if _G.ESP_RUNNING and _G.ShutdownESP then pcall(_G.ShutdownESP) end
_G.ESP_RUNNING = true

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer

local CORE = {
    rush=true, ambush=true, figure=true, grumble=true,
    seek=true, giggles=true, gloombat=true,
    eyes=true, dread=true, halt=true, dupe=true,
}

local HIGH = {
    rush=true, ambush=true, figure=true, grumble=true, seek=true,
}

local EXCLUDED = {
    seekdam=true, damseek=true, screech=true,
    timothy=true, spider=true, hide=true, louie=true,
    figurepipe=true, pipefigure=true, figuepipe=true,
}

local DECOR = {
    pipe=true, piper=true, vent=true, duct=true,
    wall=true, floor=true, ceiling=true, door=true,
    prop=true, decor=true, decoration=true,
    statue=true, painting=true, poster=true, sign=true,
    machine=true, generator=true, wire=true, cable=true,
    button=true, lever=true, switch=true, panel=true,
    monitor=true, screen=true, window=true, frame=true,
    column=true, pillar=true, ladder=true, rail=true,
    fence=true, gate=true, crate=true, barrel=true,
    shelf=true, cabinet=true, table=true, chair=true,
    light=true, lamp=true, plant=true, tree=true, rock=true,
}

local MAX_E = 50
local DIST_LO = 800
local DIST_HI = 2000
local DIST_UNTRACK = 1200

local enabled = true
local gammaOn = true
local tracked = {}
local trackedDoors = {}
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
        A=Lighting.Ambient, OA=Lighting.OutdoorAmbient,
        ED=Lighting.EnvironmentDiffuseScale, ES=Lighting.EnvironmentSpecularScale,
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
    Lighting.Brightness = 1.6
    Lighting.ClockTime = 14
    Lighting.FogEnd = 4000
    Lighting.FogStart = 500
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(160, 160, 160)
    Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
    Lighting.EnvironmentDiffuseScale = 0.6
    Lighting.EnvironmentSpecularScale = 0.5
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
    Lighting.Ambient = s.A
    Lighting.OutdoorAmbient = s.OA
    Lighting.EnvironmentDiffuseScale = s.ED
    Lighting.EnvironmentSpecularScale = s.ES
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
            if Lighting.Brightness ~= 1.6 then Lighting.Brightness = 1.6 end
            if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
            if Lighting.FogEnd ~= 4000 then Lighting.FogEnd = 4000 end
            if Lighting.FogStart ~= 500 then Lighting.FogStart = 500 end
            if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
            for l in pairs(killedL) do if not l.Parent then killedL[l] = nil end end
            for e in pairs(killedE) do if not e.Parent then killedE[e] = nil end end
        end
    end
end)
local function normMatch(original, tbl)
    local lower = string.lower(original)
    for k in pairs(tbl) do
        if lower == k then return true end
        if lower:sub(1, #k) == k then
            local rest = original:sub(#k + 1)
            if rest == "" or rest:match("^[%u%d_]") then return true end
        end
    end
    return false
end

local function getCore(name)
    local lower = string.lower(name)
    for k in pairs(CORE) do
        if lower == k then return k end
        if lower:sub(1, #k) == k then
            local rest = name:sub(#k + 1)
            if rest == "" or rest:match("^[%u%d_]") then return k end
        end
    end
    return nil
end

local function isDecor(name)
    local lower = string.lower(name)
    for k in pairs(DECOR) do
        if string.find(lower, k, 1, true) then return true end
    end
    return false
end

local function matchEnt(name)
    local lower = string.lower(name)
    for ex in pairs(EXCLUDED) do
        if lower == ex or lower:sub(1, #ex + 1) == ex .. "_" then return false end
    end
    if isDecor(name) then return false end
    return normMatch(name, CORE)
end

local function alive(m)
    return m and m.Parent and m:IsDescendantOf(workspace)
end

local function hasEntParent(m)
    local p = m.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and normMatch(p.Name, CORE) then return true end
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

local function untrack(m)
    local e = tracked[m]
    if e then removeE(e); tracked[m] = nil end
end

local function countTracked()
    local n = 0
    for _ in pairs(tracked) do n = n + 1 end
    return n
end

local function evictWorst(myPos, isHighNew)
    if not myPos or not isHighNew then return false end
    local worst, worstD = nil, -1
    for m, e in pairs(tracked) do
        if not e.isHigh and e.a and e.a.Parent then
            local d = (myPos - e.a.Position).Magnitude
            if d > worstD then worstD = d; worst = m end
        end
    end
    if worst then untrack(worst); return true end
    return false
end

local function track(m, myPos)
    if not alive(m) then return end
    if tracked[m] then return end
    if not matchEnt(m.Name) or hasEntParent(m) then return end
    if Players:GetPlayerFromCharacter(m) then return end
    local core = getCore(m.Name)
    if not core then return end
    local isHigh = HIGH[core] == true
    if countTracked() >= MAX_E then
        if not evictWorst(myPos, isHigh) then return end
    end
    local a = getAnchor(m)
    if not a then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = Color3.new(1, 1, 1)
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.6
    hl.OutlineTransparency = 0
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
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextStrokeTransparency = 0.3
    t.TextScaled = true
    t.Font = Enum.Font.Code
    t.Text = m.Name
    t.Parent = bb
    tracked[m] = {hl=hl, bb=bb, a=a, core=core, isHigh=isHigh}
end

-- ===== DOOR HELPERS (chỉ Billboard, không Highlight) =====

local function getRoomNum(room)
    local n = tonumber(room.Name)
    if n then return n end
    for _, a in ipairs({"RoomNumber","Number","Index","Room","RoomIndex"}) do
        local v = room:GetAttribute(a)
        if v then return tonumber(v) end
    end
    for _, c in ipairs(room:GetChildren()) do
        if (c:IsA("NumberValue") or c:IsA("IntValue"))
           and (c.Name == "RoomNumber" or c.Name == "Number" or c.Name == "Index") then
            return c.Value
        end
    end
    return nil
end

local function getDoorNum(doorModel, room)
    local lower = string.lower(doorModel.Name)
    local n = lower:match("door%s*(%d+)")
    if n then return tonumber(n) end
    for _, a in ipairs({"RoomNumber","Number","DoorNumber","Index"}) do
        local v = doorModel:GetAttribute(a)
        if v then return tonumber(v) end
    end
    return getRoomNum(room)
end

local function findDoor(room)
    for _, v in ipairs(room:GetDescendants()) do
        if v:IsA("Model") or v:IsA("BasePart") then
            local lower = string.lower(v.Name)
            if string.find(lower, "door", 1, true)
               and not string.find(lower, "fake", 1, true)
               and not string.find(lower, "dupe", 1, true) then
                return v
            end
        end
    end
    return nil
end

local function removeDoorESP(d)
    if d.bb then pcall(function() d.bb:Destroy() end) end
end

local function trackDoor(doorModel, label)
    if trackedDoors[doorModel] then
        local d = trackedDoors[doorModel]
        if d.label ~= label and d.bb then
            local t = d.bb:FindFirstChildWhichIsA("TextLabel")
            if t then t.Text = label end
            d.label = label
        end
        return
    end
    local anchor = getAnchor(doorModel)
    if not anchor then return end
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(160, 26)
    bb.StudsOffset = Vector3.new(0, 4, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = anchor
    bb.Parent = bbF
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 1
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextStrokeTransparency = 0.3
    t.TextScaled = true
    t.Font = Enum.Font.Code
    t.Text = label
    t.Parent = bb
    trackedDoors[doorModel] = {bb=bb, a=anchor, label=label}
end

local function scanDoors()
    local cr = workspace:FindFirstChild("CurrentRooms")
    if not cr then return end
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local myPos = hrp.Position

    local rooms = {}
    for _, room in ipairs(cr:GetChildren()) do
        if room:IsA("Model") then
            local ok, bcf = pcall(function() return room:GetBoundingBox() end)
            if ok and bcf then
                table.insert(rooms, {model=room, z=bcf.Position.Z, center=bcf.Position})
            end
        end
    end
    if #rooms == 0 then return end
    table.sort(rooms, function(a,b) return a.z < b.z end)

    local pIdx, pD = nil, math.huge
    for i, r in ipairs(rooms) do
        local d = (r.center - myPos).Magnitude
        if d < pD then pD = d; pIdx = i end
    end
    if not pIdx then return end

    local keep = {}
    for offset = 0, 2 do
        local r = rooms[pIdx + offset]
        if r then
            local door = findDoor(r.model)
            if door then
                local num = getDoorNum(door, r.model)
                if num then
                    trackDoor(door, "Door " .. num)
                    keep[door] = true
                end
            end
        end
    end

    for door, d in pairs(trackedDoors) do
        if not keep[door] or not alive(door) then
            removeDoorESP(d)
            trackedDoors[door] = nil
        end
    end
end
local function getMyPos()
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.Position or nil
end

local function scanE()
    local pos = getMyPos()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and not tracked[v] and matchEnt(v.Name) then
            track(v, pos)
        end
    end
    scanDoors()
end

scanE()

addConn(workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Model") then
        task.spawn(function()
            local tries = 0
            while tries < 5 and not tracked[d] and alive(d) do
                task.wait(0.15)
                tries = tries + 1
                if matchEnt(d.Name) then track(d, getMyPos()) end
            end
        end)
    elseif d:IsA("BasePart") then
        local p = d.Parent
        if p and p:IsA("Model") and not tracked[p] and matchEnt(p.Name) then
            task.defer(function() track(p, getMyPos()) end)
        end
    end
end))

addConn(workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Model") then
        untrack(d)
        local de = trackedDoors[d]
        if de then removeDoorESP(de); trackedDoors[d] = nil end
    end
end))

local tick = 0
task.spawn(function()
    while _G.ESP_RUNNING do
        task.wait(0.3)
        if not enabled then continue end
        tick = tick + 1
        local pos = getMyPos()
        if not pos then continue end
        for m, e in pairs(tracked) do
            if not alive(m) then
                untrack(m)
            elseif not matchEnt(m.Name) then
                untrack(m)
            elseif not e.a or not e.a.Parent then
                local na = getAnchor(m)
                e.a = na
                if na and e.bb then e.bb.Adornee = na end
            else
                local d = (pos - e.a.Position).Magnitude
                local limit = e.isHigh and DIST_HI or DIST_LO
                if d > DIST_UNTRACK and not e.isHigh then
                    untrack(m)
                else
                    local v = d <= limit
                    if e.hl then e.hl.Enabled = v end
                    if e.bb then e.bb.Enabled = v end
                end
            end
        end
        for door, d in pairs(trackedDoors) do
            if not alive(door) then
                removeDoorESP(d)
                trackedDoors[door] = nil
            elseif not d.a or not d.a.Parent then
                local na = getAnchor(door)
                d.a = na
                if na and d.bb then d.bb.Adornee = na end
            end
        end
        if tick % 10 == 0 then
            scanDoors()
        end
        if tick % 30 == 0 then
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("Model") and not tracked[v] and matchEnt(v.Name) then
                    track(v, pos)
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
        for _, d in pairs(trackedDoors) do removeDoorESP(d) end
        trackedDoors = {}
        if enabled then scanE() end
    elseif i.KeyCode == Enum.KeyCode.G then
        gammaOn = not gammaOn
        if gammaOn then applyG() else restoreG() end
    end
end))

_G.ShutdownESP = function()
    _G.ESP_RUNNING = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    for m, e in pairs(tracked) do removeE(e) end
    tracked = {}
    for _, d in pairs(trackedDoors) do removeDoorESP(d) end
    trackedDoors = {}
    restoreG()
    pcall(function() hlF:Destroy() end)
    pcall(function() bbF:Destroy() end)
end
