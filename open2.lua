local genv = (getgenv and getgenv()) or _G
if genv.open2_unload then pcall(genv.open2_unload) end
local running = true

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService       = game:GetService("HttpService")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer

local EXACT = {
    rushmoving = "Rush", ambushmoving = "Ambush", seekmoving = "Seek",
    seekmovingnewclone = "Seek", rustmoving = "Rust", eyes = "Eyes",
    figurerig = "Figure", figureragdoll = "Figure", giggleceiling = "Giggle",
    gloombat = "Gloombat", gloombatswarm = "Gloombat Swarm",
    grumblerig = "Grumble", a60 = "A-60", a120 = "A-120",
}

local BASE = {
    rush = "Rush", ambush = "Ambush", seek = "Seek", rust = "Rust",
    figure = "Figure", grumble = "Grumble", giggle = "Giggle",
    giggles = "Giggle", gloombat = "Gloombat", eyes = "Eyes",
    dread = "Dread", halt = "Halt", dupe = "Dupe", snare = "Snare",
    jeff = "Jeff", a60 = "A-60", a120 = "A-120",
}

local EXCLUDE = {
    seekdem = true, seekdam = true, damseek = true,
    figurepipe = true, pipefigure = true, figuepipe = true,
    screech = true, timothy = true, spider = true, hide = true, louie = true,
}

local DECOR = {
    "pipe","vent","duct","door","prop","decor","statue","painting","poster",
    "sign","machine","generator","wire","cable","button","lever","switch",
    "panel","monitor","screen","window","frame","column","pillar","ladder",
    "rail","fence","gate","crate","barrel","shelf","cabinet","table","chair",
    "lamp","plant","tree","rock",
}

local ITEMS = {
    Lockpicks = "Lockpicks", Flashlight = "Flashlight", Lighter = "Lighter",
    Vitamins = "Vitamins", Bandage = "Bandage", BandagePack = "Bandage Pack",
    Battery = "Battery", BatteryPack = "Battery Pack", Candle = "Candle",
    Crucifix = "Crucifix", SkeletonKey = "Skeleton Key", Smoothie = "Smoothie",
    Shakelight = "Shakelight", Straplight = "Straplight", Bulklight = "Bulklight",
    Compass = "Compass", Flashbang = "Flashbang", Lantern = "Lantern",
    LiveHintBook = "Hint Book", HolyHandGrenade = "Holy Grenade",
    Fuse = "Fuse", FuseObtain = "Fuse", WaterPump = "Water Pump",
}

local ANCHORS = { MinesAnchor = "Anchor", Anchor = "Anchor" }

local HIDE_NAMES = {
    Wardrobe = true, Locker = true, Closet = true, Bed = true, DoubleBed = true,
    Toolshed = true, Dumpster = true, Rooms_Locker = true,
    Rooms_Locker_Fridge = true, Backdoor_Wardrobe = true,
}

local PICK = {
    ["collect"] = true, ["pick up"] = true, ["take"] = true,
    ["grab"] = true, ["loot"] = true,
}

local OPEN = { ["open"] = true, ["search"] = true }

local CONTAINER_WORDS = {
    "toolbox", "drawer", "chest", "crate", "box", "cabinet", "dresser",
    "nightstand", "desk",
}

local SKIP_MODELS = { Assets = true, Door = true }
local BRIDGE_MIN, BRIDGE_MAX = 141, 150

local S = {
    MonESP = true,
    MonHL = true,
    Tracers = false,
    Dist = true,
    DoorESP = true,
    HideESP = true,
    HideHL = true,
    ItemESP = true,
    ItemHL = true,
    ItemScan = true,
    Anchor = true,
    Floor2Only = true,
    Gamma = true,
    Notify = true,
    AlertInfo = true,
    Flash = false,
    FlLights = true,
    FlShadows = true,
    FlEffects = true,
    FlReflect = true,
    FlSky = true,
    FlParticles = true,
    FlGameHL = true,
    FlAnim = true,
    FlQuality = true,
    FlDecals = false,
    Instant = false,
    AutoCollect = false,
    SpeedOn = false,
    SpeedValue = 16,
    Noclip = false,
    Freecam = false,
    FreecamSpeed = 60,
    Bridge = false,
    TextSize = 17,
    UIScale = "Medium",
    MenuKey = "T",
}

local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end
local TRANSIENT = { "Freecam", "Noclip", "SpeedOn", "AutoCollect" }

local MAX_HL = 30
local DOOR_OFFSET = 1
local HEAD_SCALE = 1.25
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local GREY = Color3.fromRGB(150, 150, 150)
local C_BG = Color3.fromRGB(12, 12, 12)
local C_SIDE = Color3.fromRGB(17, 17, 17)
local C_ROW = Color3.fromRGB(22, 22, 22)
local C_LINE = Color3.fromRGB(44, 44, 44)
local C_SEL = Color3.fromRGB(38, 38, 38)
local C_OFF = Color3.fromRGB(48, 48, 48)

local CONFIG_FILE = "open2_config.json"
local fsOk = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

local function loadConfig()
    if not fsOk then return false end
    local ok, data = pcall(function()
        if isfile(CONFIG_FILE) then
            return HttpService:JSONDecode(readfile(CONFIG_FILE))
        end
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end
        end
        local kok, kc = pcall(function() return Enum.KeyCode[S.MenuKey] end)
        if not (kok and kc) then S.MenuKey = "T" end
        for _, k in ipairs(TRANSIENT) do S[k] = DEFAULTS[k] end
        return true
    end
    return false
end

local function saveConfig()
    if not fsOk then return false end
    local ok = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(S))
    end)
    return ok
end

local saveQueued = false
local function scheduleSave()
    if saveQueued or not fsOk then return end
    saveQueued = true
    task.delay(0.8, function()
        saveQueued = false
        if running then saveConfig() end
    end)
end

pcall(loadConfig)

local conns = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    conns[#conns + 1] = c
    return c
end

local parentKind = "PlayerGui"
local function guiParent()
    local ok, res = pcall(function() return gethui and gethui() end)
    if ok and res then
        parentKind = "gethui"
        return res
    end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then
        local probe = Instance.new("Folder")
        local okp = pcall(function() probe.Parent = cg end)
        probe:Destroy()
        if okp then
            parentKind = "CoreGui"
            return cg
        end
    end
    return LP:WaitForChild("PlayerGui")
end

local holder = Instance.new("Folder")
holder.Name = "open2_esp"
holder.Parent = guiParent()

local function isFloor2()
    if not S.Floor2Only then return true end
    local ok, v = pcall(function()
        return ReplicatedStorage.GameData.Floor.Value
    end)
    if ok and v then return v == "Mines" end
    return true
end

local function inCurrentRooms(inst)
    local cr = workspace:FindFirstChild("CurrentRooms")
    return cr ~= nil and inst:IsDescendantOf(cr)
end

local function getAnchor(m)
    if m.PrimaryPart then return m.PrimaryPart end
    local h = m:FindFirstChild("Head")
    if h and h:IsA("BasePart") then return h end
    local ok, cf = pcall(function() return m:GetBoundingBox() end)
    if ok and cf then
        local best, bd = nil, math.huge
        for _, v in ipairs(m:GetDescendants()) do
            if v:IsA("BasePart") then
                local d = (v.Position - cf.Position).Magnitude
                if d < bd then best, bd = v, d end
            end
        end
        if best then return best end
    end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

local function hasDecor(rest)
    for i = 1, #DECOR do
        if string.find(rest, DECOR[i], 1, true) then return true end
    end
    return false
end

local classifyCache = {}
local function classify(name)
    local c = classifyCache[name]
    if c ~= nil then return c or nil end
    local res = false
    local lower = string.lower(name)
    if not EXCLUDE[lower] then
        res = EXACT[lower] or false
        if not res then
            local word = name:match("^%u[%l%d]*")
            if word then
                local d = BASE[string.lower(word)]
                if d and not hasDecor(lower:sub(#word + 1)) then res = d end
            end
        end
    end
    classifyCache[name] = res
    return res or nil
end

local function humanize(name)
    return (name:gsub("(%l)(%u)", "%1 %2"))
end

local function isCoin(name)
    local l = string.lower(name)
    return l:find("gold", 1, true) ~= nil or l:find("coin", 1, true) ~= nil
end

local function chunkSize()
    return S.Flash and 250 or 500
end

local gui = Instance.new("ScreenGui")
gui.Name = "open2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protect_gui then protect_gui(gui) end end)
gui.Parent = guiParent()

local feed = Instance.new("Frame")
feed.Name = "Feed"
feed.AnchorPoint = Vector2.new(0, 1)
feed.Position = UDim2.new(0, 18, 1, -100)
feed.Size = UDim2.fromOffset(320, 250)
feed.BackgroundTransparency = 1
feed.Parent = gui

local feedLayout = Instance.new("UIListLayout", feed)
feedLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
feedLayout.SortOrder = Enum.SortOrder.LayoutOrder
feedLayout.Padding = UDim.new(0, 6)

local liveNotes = {}
local noteOrder = 0

local function dismissNote(n)
    if n.dead then return end
    n.dead = true
    liveNotes[n.key] = nil
    local t = TweenService:Create(n.frame, TweenInfo.new(0.35), { GroupTransparency = 1 })
    t:Play()
    t.Completed:Connect(function() n.frame:Destroy() end)
end

local function notify(msg, key)
    if not S.Notify then return end
    key = key or msg
    local n = liveNotes[key]
    if n and not n.dead then
        n.count = n.count + 1
        n.label.Text = msg .. "  x" .. n.count
        n.expire = os.clock() + 3.5
        return
    end
    local count = 0
    for _ in pairs(liveNotes) do count = count + 1 end
    if count >= 5 then
        local oldest
        for _, v in pairs(liveNotes) do
            if not oldest or v.order < oldest.order then oldest = v end
        end
        if oldest then dismissNote(oldest) end
    end
    noteOrder = noteOrder + 1
    local f = Instance.new("CanvasGroup")
    f.Size = UDim2.new(1, 0, 0, 36)
    f.BackgroundColor3 = BLACK
    f.BackgroundTransparency = 0.08
    f.BorderSizePixel = 0
    f.LayoutOrder = noteOrder
    f.GroupTransparency = 1
    f.Parent = feed
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, 0)
    bar.BackgroundColor3 = WHITE
    bar.BorderSizePixel = 0
    bar.Parent = f

    local lb = Instance.new("TextLabel")
    lb.BackgroundTransparency = 1
    lb.Position = UDim2.fromOffset(14, 0)
    lb.Size = UDim2.new(1, -20, 1, 0)
    lb.Font = Enum.Font.Nunito
    lb.TextSize = 16
    lb.TextColor3 = WHITE
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Text = msg
    lb.Parent = f

    TweenService:Create(f, TweenInfo.new(0.25), { GroupTransparency = 0 }):Play()

    local note = { key = key, frame = f, label = lb, count = 1, order = noteOrder, expire = os.clock() + 3.5 }
    liveNotes[key] = note
    task.spawn(function()
        while running and not note.dead and os.clock() < note.expire do
            task.wait(0.2)
        end
        dismissNote(note)
    end)
end

local function safe(tag, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        warn("[open2] " .. tag .. ": " .. tostring(err))
        pcall(notify, "Error: " .. tag, "err_" .. tag)
    end
    return ok
end

local function describe(part)
    local cam = workspace.CurrentCamera
    if not cam or not part then return "" end
    local v = part.Position - cam.CFrame.Position
    local rel = cam.CFrame:VectorToObjectSpace(v)
    local ang = math.deg(math.atan2(rel.X, -rel.Z))
    local dir
    if math.abs(ang) <= 45 then
        dir = "ahead"
    elseif math.abs(ang) >= 135 then
        dir = "behind"
    elseif ang > 0 then
        dir = "right"
    else
        dir = "left"
    end
    return dir .. ", " .. math.floor(v.Magnitude) .. "m"
end
local tracked = {}
local heads = {}
local doors = {}
local reconcile

local tracerFolder = Instance.new("Folder")
tracerFolder.Name = "Tracers"
tracerFolder.Parent = gui

local function makeBillboard(adornee, text, size)
    local bb = Instance.new("BillboardGui")
    bb.Adornee = adornee
    bb.AlwaysOnTop = true
    bb.Size = UDim2.fromOffset(230, 34)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.MaxDistance = math.huge
    bb.ResetOnSpawn = false
    bb.Enabled = false
    bb.Parent = holder
    local lb = Instance.new("TextLabel")
    lb.BackgroundTransparency = 1
    lb.Size = UDim2.fromScale(1, 1)
    lb.Font = Enum.Font.Nunito
    lb.TextSize = size
    lb.TextColor3 = WHITE
    lb.TextStrokeTransparency = 0.35
    lb.Text = text
    lb.Parent = bb
    return bb, lb
end

local function labelSize(kind)
    if kind == "item" or kind == "hide" then return S.TextSize - 3 end
    return S.TextSize
end

local function applyTextSize()
    for _, e in pairs(tracked) do
        if e.label then e.label.TextSize = labelSize(e.kind) end
    end
    for _, d in pairs(doors) do
        d.label.TextSize = S.TextSize - 2
    end
end

local function destroyHead(e)
    if e.head then
        heads[e] = nil
        e.head:Destroy()
        e.head = nil
    end
end

local function removeEntry(m)
    local e = tracked[m]
    if not e then return end
    tracked[m] = nil
    if e.conn then e.conn:Disconnect() end
    destroyHead(e)
    if e.hl then e.hl:Destroy() end
    if e.bb then e.bb:Destroy() end
    if e.sb then e.sb:Destroy() end
    if e.tracer then e.tracer:Destroy() end
    reconcile()
end

local function hasEntityAncestor(m)
    local p = m.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and tracked[p] then return true end
        p = p.Parent
    end
    return false
end

local function allInvisible(m)
    for _, p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency < 0.95 then return false end
    end
    return true
end

local function updateHead(m, e)
    if e.kind ~= "mon" or not e.part or not e.hl then return end
    if allInvisible(m) then
        local ok, cf = pcall(function() return (m:GetBoundingBox()) end)
        if ok and cf then
            e.offset = e.part.CFrame:ToObjectSpace(cf)
        else
            e.offset = e.offset or CFrame.new()
        end
        if not e.head then
            local h = Instance.new("Part")
            h.Name = "open2_head"
            h.Anchored = true
            h.CanCollide = false
            h.CanQuery = false
            h.CanTouch = false
            h.CastShadow = false
            h.Material = Enum.Material.SmoothPlastic
            h.Color = WHITE
            h.Size = Vector3.new(2, 1, 1)
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.Head
            mesh.Scale = Vector3.new(HEAD_SCALE, HEAD_SCALE, HEAD_SCALE)
            mesh.Parent = h
            h.CFrame = e.part.CFrame * e.offset
            h.Parent = workspace.CurrentCamera or workspace
            e.head = h
            heads[e] = true
        end
        e.target = e.head
        e.hl.Adornee = e.head
        e.hl.FillTransparency = 0
    else
        if e.head then destroyHead(e) end
        e.target = m
        e.hl.Adornee = m
        e.hl.FillTransparency = 0.3
    end
end

local function wants(e)
    if e.kind == "mon" then
        return S.MonHL, S.MonESP
    elseif e.kind == "item" then
        return S.ItemHL, S.ItemESP
    elseif e.kind == "hide" then
        return S.HideHL, S.HideESP
    end
    return S.Anchor, S.Anchor
end

reconcile = function()
    local list = {}
    for _, e in pairs(tracked) do
        e.hlOn = false
        e.want = false
        if e.hl then
            local hlWant, espWant = wants(e)
            e.bb.Enabled = espWant
            e.want = hlWant
            if hlWant then list[#list + 1] = e end
        end
    end
    if #list > MAX_HL then
        table.sort(list, function(a, b)
            if a.prio ~= b.prio then return a.prio < b.prio end
            return a.dist < b.dist
        end)
    end
    for i = 1, math.min(#list, MAX_HL) do list[i].hlOn = true end
    for _, e in pairs(tracked) do
        if e.hl then
            e.hl.Enabled = e.hlOn
            if e.want and not e.hlOn then
                if not e.sb then
                    local sb = Instance.new("SelectionBox")
                    sb.Color3 = WHITE
                    sb.LineThickness = 0.04
                    sb.SurfaceTransparency = 1
                    sb.Parent = holder
                    e.sb = sb
                end
                e.sb.Adornee = e.target
                e.sb.Visible = true
            elseif e.sb then
                e.sb.Visible = false
            end
        end
    end
end

local PRIO = { mon = 0, anchor = 1, item = 2, hide = 3 }
local FILLS = { mon = 0.3, anchor = 0.35, item = 0.5, hide = 0.6 }

local function addEntry(m, kind, display)
    if tracked[m] or hasEntityAncestor(m) then return end
    if Players:GetPlayerFromCharacter(m) then return end
    local e = { kind = kind, name = display, prio = PRIO[kind], dist = 0, target = m }
    tracked[m] = e

    local function build(anchor)
        if not tracked[m] then return end
        e.part = anchor

        local hl = Instance.new("Highlight")
        hl.Adornee = m
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillColor = WHITE
        hl.OutlineColor = WHITE
        hl.FillTransparency = FILLS[kind]
        hl.OutlineTransparency = 0
        hl.Enabled = false
        hl.Parent = holder
        e.hl = hl

        e.bb, e.label = makeBillboard(anchor, display, labelSize(kind))

        e.conn = m.AncestryChanged:Connect(function()
            if not m:IsDescendantOf(workspace) then removeEntry(m) end
        end)

        if kind == "mon" then updateHead(m, e) end
        reconcile()
        if kind == "mon" then
            local msg = display .. " spawned"
            if S.AlertInfo then msg = msg .. " - " .. describe(anchor) end
            notify(msg, display)
        end
    end

    local a = getAnchor(m)
    if a then
        build(a)
    else
        local done = false
        local c
        c = m.DescendantAdded:Connect(function(d)
            if not done and d:IsA("BasePart") then
                done = true
                c:Disconnect()
                task.defer(function()
                    local an = getAnchor(m)
                    if an then build(an) else tracked[m] = nil end
                end)
            end
        end)
        task.delay(8, function()
            if not done then
                done = true
                c:Disconnect()
                if tracked[m] and not e.hl then tracked[m] = nil end
            end
        end)
    end
end

local function removeDoor(room)
    local d = doors[room]
    if d then
        if d.bb then d.bb:Destroy() end
        doors[room] = nil
    end
end

local function findDoor(room)
    local d = room:FindFirstChild("Door")
    if d then return d end
    for _, v in ipairs(room:GetDescendants()) do
        if v:IsA("Model") then
            local l = string.lower(v.Name)
            if l:find("door", 1, true) and not l:find("fake", 1, true) and not l:find("dupe", 1, true) then
                return v
            end
        end
    end
end

local function signNumber(door)
    for _, v in ipairs(door:GetDescendants()) do
        if v:IsA("TextLabel") or v:IsA("TextBox") then
            local n = v.Text:match("^%s*(%d+)%s*$")
            if n then return tonumber(n) end
        end
    end
end

local function trackDoor(room)
    if doors[room] or not room:IsA("Model") then return end
    local n = tonumber(room.Name)
    if not n then return end
    task.spawn(function()
        local door, num
        for _ = 1, 20 do
            door = findDoor(room)
            if door and getAnchor(door) then
                num = signNumber(door)
                if num then break end
            end
            if not room.Parent then return end
            task.wait(0.1)
        end
        if not door or doors[room] then return end
        local anchor = getAnchor(door)
        if not anchor then return end
        local bb, lb = makeBillboard(anchor, "Door " .. (num or (n + DOOR_OFFSET)), S.TextSize - 2)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Enabled = S.DoorESP
        doors[room] = { bb = bb, label = lb }
        if not num then
            task.delay(3, function()
                if doors[room] and door.Parent then
                    local late = signNumber(door)
                    if late then lb.Text = "Door " .. late end
                end
            end)
        end
    end)
end

local function setDoorsVisible()
    for _, d in pairs(doors) do d.bb.Enabled = S.DoorESP end
end

local weak = { __mode = "k" }
local origL, origF, origQuality, flashSky, flashClouds
local savedLights  = setmetatable({}, weak)
local savedFx      = setmetatable({}, weak)
local flashFx      = setmetatable({}, weak)
local flashShadow  = setmetatable({}, weak)
local flashObjs    = setmetatable({}, weak)
local flashHL      = setmetatable({}, weak)
local flashDecal   = setmetatable({}, weak)
local savedPrompts = setmetatable({}, weak)
local autoPrompts  = setmetatable({}, weak)
local autoTried    = setmetatable({}, weak)
local origSpeeds   = setmetatable({}, weak)
local noclipParts  = setmetatable({}, weak)

local function lightsOff()
    return (S.Gamma and isFloor2()) or (S.Flash and S.FlLights)
end

local function killLight(v)
    if savedLights[v] == nil and (v:IsA("Light") or v:IsA("Fire")) then
        savedLights[v] = v.Enabled
        pcall(function() v.Enabled = false end)
    end
end

local function restoreLights()
    for v, en in pairs(savedLights) do
        if v.Parent then pcall(function() v.Enabled = en end) end
        savedLights[v] = nil
    end
end

local function sweepLights()
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if not lightsOff() then return end
        killLight(d)
        n = n + 1
        if n % chunkSize() == 0 then task.wait() end
    end
end

local function applyGamma()
    if not origL then
        origL = {
            Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
            GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ExposureCompensation = Lighting.ExposureCompensation,
        }
    end
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogStart = 1e6
    Lighting.FogEnd = 1e7
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(200, 200, 200)
    Lighting.OutdoorAmbient = Color3.fromRGB(210, 210, 210)
    Lighting.ExposureCompensation = 0.4
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") then
            if savedFx[v] == nil then savedFx[v] = { d = v.Density, h = v.Haze } end
            v.Density = 0.05
            v.Haze = 0
        elseif v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect")
            or v:IsA("ColorCorrectionEffect") or v:IsA("DepthOfFieldEffect") then
            if savedFx[v] == nil then savedFx[v] = { e = v.Enabled } end
            v.Enabled = false
        end
    end
end

local function restoreGamma()
    if origL then
        for k, v in pairs(origL) do pcall(function() Lighting[k] = v end) end
        origL = nil
    end
    for v, s in pairs(savedFx) do
        if v.Parent then
            pcall(function()
                if s.d then v.Density = s.d; v.Haze = s.h end
                if s.e ~= nil then v.Enabled = s.e end
            end)
        end
        savedFx[v] = nil
    end
end

local function setGamma(on)
    if on then
        if isFloor2() then
            applyGamma()
            task.spawn(sweepLights)
        end
    else
        restoreGamma()
        if not lightsOff() then restoreLights() end
    end
end
local function flashObject(inst)
    if inst:IsA("BasePart") then
        if S.FlShadows and inst.CastShadow and flashShadow[inst] == nil then
            flashShadow[inst] = true
            inst.CastShadow = false
        end
    elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
        if S.FlParticles and flashObjs[inst] == nil then
            flashObjs[inst] = inst.Enabled
            inst.Enabled = false
        end
    elseif inst:IsA("Highlight") then
        if S.FlGameHL and flashHL[inst] == nil then
            flashHL[inst] = inst.Enabled
            inst.Enabled = false
        end
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        if S.FlDecals and flashDecal[inst] == nil then
            flashDecal[inst] = inst.Transparency
            inst.Transparency = 1
        end
    end
end

local function setQuality(low)
    pcall(function()
        local r = settings().Rendering
        if low then
            if origQuality == nil then origQuality = r.QualityLevel end
            r.QualityLevel = Enum.QualityLevel.Level01
        elseif origQuality ~= nil then
            r.QualityLevel = origQuality
            origQuality = nil
        end
    end)
end

local function applyFlash()
    if S.FlShadows then
        origF = origF or {}
        if origF.GlobalShadows == nil then
            origF.GlobalShadows = Lighting.GlobalShadows
            pcall(function() origF.ShadowSoftness = Lighting.ShadowSoftness end)
        end
        Lighting.GlobalShadows = false
        pcall(function() Lighting.ShadowSoftness = 0 end)
    end
    if S.FlReflect then
        origF = origF or {}
        if origF.Diff == nil then
            pcall(function()
                origF.Diff = Lighting.EnvironmentDiffuseScale
                origF.Spec = Lighting.EnvironmentSpecularScale
            end)
        end
        pcall(function()
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
        end)
    end
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("Sky") then
            if S.FlSky and not flashSky then
                flashSky = { inst = v, parent = v.Parent }
                v.Parent = nil
            end
        elseif v:IsA("Atmosphere") then
            if S.FlSky then
                if flashFx[v] == nil then flashFx[v] = { d = v.Density, h = v.Haze } end
                v.Density = 0
                v.Haze = 0
            end
        elseif v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect")
            or v:IsA("ColorCorrectionEffect") or v:IsA("DepthOfFieldEffect") then
            if S.FlEffects then
                if flashFx[v] == nil then flashFx[v] = { e = v.Enabled } end
                v.Enabled = false
            end
        end
    end
    if S.FlSky then
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        local cl = terrain and terrain:FindFirstChildOfClass("Clouds")
        if cl and not flashClouds then
            flashClouds = { inst = cl, en = cl.Enabled }
            cl.Enabled = false
        end
    end
end

local function stopOtherAnimations()
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local hum = pl.Character:FindFirstChildOfClass("Humanoid")
            local an = hum and hum:FindFirstChildOfClass("Animator")
            if an then
                for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                    pcall(function() tr:Stop(0) end)
                end
            end
        end
    end
end

local function sweepFlash()
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if not S.Flash then return end
        flashObject(d)
        n = n + 1
        if n % chunkSize() == 0 then task.wait() end
    end
end

local function restoreFlash()
    if origF then
        pcall(function() if origF.GlobalShadows ~= nil then Lighting.GlobalShadows = origF.GlobalShadows end end)
        pcall(function() if origF.ShadowSoftness ~= nil then Lighting.ShadowSoftness = origF.ShadowSoftness end end)
        pcall(function()
            if origF.Diff ~= nil then
                Lighting.EnvironmentDiffuseScale = origF.Diff
                Lighting.EnvironmentSpecularScale = origF.Spec
            end
        end)
        origF = nil
    end
    if flashSky then
        pcall(function() flashSky.inst.Parent = flashSky.parent end)
        flashSky = nil
    end
    if flashClouds then
        pcall(function() flashClouds.inst.Enabled = flashClouds.en end)
        flashClouds = nil
    end
    for v, s in pairs(flashFx) do
        if v.Parent then
            pcall(function()
                if s.d then v.Density = s.d; v.Haze = s.h end
                if s.e ~= nil then v.Enabled = s.e end
            end)
        end
        flashFx[v] = nil
    end
    for p in pairs(flashShadow) do
        if p.Parent then pcall(function() p.CastShadow = true end) end
        flashShadow[p] = nil
    end
    for o, en in pairs(flashObjs) do
        if o.Parent then pcall(function() o.Enabled = en end) end
        flashObjs[o] = nil
    end
    for o, en in pairs(flashHL) do
        if o.Parent then pcall(function() o.Enabled = en end) end
        flashHL[o] = nil
    end
    for o, tr in pairs(flashDecal) do
        if o.Parent then pcall(function() o.Transparency = tr end) end
        flashDecal[o] = nil
    end
    setQuality(false)
end

local function refreshFlash()
    restoreFlash()
    if S.Flash then
        applyFlash()
        setQuality(S.FlQuality)
        task.spawn(sweepFlash)
        if lightsOff() then task.spawn(sweepLights) end
    end
    if not lightsOff() then restoreLights() end
end

local function setPrompt(p)
    if S.Instant then
        if savedPrompts[p] == nil then savedPrompts[p] = p.HoldDuration end
        p.HoldDuration = 0
    end
end

local function sweepPrompts(restore)
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            if restore then
                if savedPrompts[d] ~= nil then d.HoldDuration = savedPrompts[d]; savedPrompts[d] = nil end
            else
                setPrompt(d)
            end
        end
        n = n + 1
        if n % chunkSize() == 0 then task.wait() end
    end
end

local function promptPos(p)
    local par = p.Parent
    if not par then return nil end
    if par:IsA("BasePart") then return par.Position end
    if par:IsA("Attachment") then return par.WorldPosition end
    if par:IsA("Model") then return par:GetPivot().Position end
    return nil
end

local function autoCandidate(p)
    local a = string.lower(p.ActionText)
    if PICK[a] then return true end
    if OPEN[a] then
        local m = p:FindFirstAncestorOfClass("Model")
        local depth = 0
        while m and depth < 4 do
            local l = string.lower(m.Name)
            if l:find("door", 1, true) then return false end
            for _, w in ipairs(CONTAINER_WORDS) do
                if l:find(w, 1, true) then return true end
            end
            local par = m.Parent
            m = par and par:FindFirstAncestorOfClass("Model")
            depth = depth + 1
        end
    end
    return false
end

local function registerAuto(p)
    if inCurrentRooms(p) and autoCandidate(p) then autoPrompts[p] = true end
end

local function triggerPrompt(p)
    if type(fireproximityprompt) == "function" then
        if pcall(fireproximityprompt, p) then return end
    end
    pcall(function() p:InputHoldBegin() end)
    task.wait(p.HoldDuration + 0.05)
    pcall(function() p:InputHoldEnd() end)
end

local function autoStep()
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local now = os.clock()
    for p in pairs(autoPrompts) do
        if not p.Parent then
            autoPrompts[p] = nil
        elseif p.Enabled then
            local t = autoTried[p]
            if not t or (t.n < 3 and now - t.t > 2) then
                local pos = promptPos(p)
                if pos and (pos - root.Position).Magnitude <= p.MaxActivationDistance then
                    autoTried[p] = { t = now, n = (t and t.n or 0) + 1 }
                    task.spawn(triggerPrompt, p)
                end
            end
        end
    end
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function setSpeed(on)
    if not on then
        local h = getHum()
        if h and origSpeeds[h] ~= nil then
            h.WalkSpeed = origSpeeds[h]
            origSpeeds[h] = nil
        end
    end
end

local function setNoclip(on)
    if not on then
        for p in pairs(noclipParts) do
            if p.Parent then pcall(function() p.CanCollide = true end) end
            noclipParts[p] = nil
        end
    end
end

local function playerStep()
    if S.SpeedOn then
        local h = getHum()
        if h then
            if origSpeeds[h] == nil then origSpeeds[h] = h.WalkSpeed end
            if h.WalkSpeed ~= S.SpeedValue then h.WalkSpeed = S.SpeedValue end
        end
    end
    if S.Noclip then
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    noclipParts[p] = true
                    p.CanCollide = false
                end
            end
        end
    end
end

local fc = { active = false, yaw = 0, pitch = 0, pos = Vector3.new() }

local function setControls(on)
    pcall(function()
        local ps = LP:FindFirstChild("PlayerScripts")
        local mod = ps and ps:FindFirstChild("PlayerModule")
        if mod then
            local ctl = require(mod):GetControls()
            if on then ctl:Enable() else ctl:Disable() end
        end
    end)
end

local function freecamStep(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    if cam.CameraType ~= Enum.CameraType.Scriptable then
        cam.CameraType = Enum.CameraType.Scriptable
    end
    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        local d = UserInputService:GetMouseDelta()
        fc.yaw = fc.yaw - d.X * 0.003
        fc.pitch = math.clamp(fc.pitch - d.Y * 0.003, -1.5, 1.5)
    else
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
    local rot = CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
    local mx, my, mz = 0, 0, 0
    if UserInputService:GetFocusedTextBox() == nil then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then mz = mz - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then mz = mz + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then mx = mx - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then mx = mx + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) then my = my + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) then my = my - 1 end
    end
    local speed = S.FreecamSpeed
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 3 end
    local dir = rot:VectorToWorldSpace(Vector3.new(mx, 0, mz)) + Vector3.new(0, my, 0)
    fc.pos = fc.pos + dir * speed * dt
    cam.CFrame = CFrame.new(fc.pos) * rot
end

local function setFreecam(on)
    local cam = workspace.CurrentCamera
    if not cam then return end
    if on and not fc.active then
        fc.active = true
        fc.prevType = cam.CameraType
        local cf = cam.CFrame
        fc.pos = cf.Position
        local rx, ry = cf:ToOrientation()
        fc.pitch, fc.yaw = rx, ry
        cam.CameraType = Enum.CameraType.Scriptable
        setControls(false)
        RunService:BindToRenderStep("open2_freecam", Enum.RenderPriority.Last.Value, freecamStep)
    elseif (not on) and fc.active then
        fc.active = false
        pcall(function() RunService:UnbindFromRenderStep("open2_freecam") end)
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        setControls(true)
        cam.CameraType = fc.prevType or Enum.CameraType.Custom
        local h = getHum()
        if h then cam.CameraSubject = h end
    end
end

local bridgeFolder = Instance.new("Folder")
bridgeFolder.Name = "open2_bridge"
bridgeFolder.Parent = workspace
local bridgeParts = {}

local function removeBridge(room)
    local p = bridgeParts[room]
    if p then
        p:Destroy()
        bridgeParts[room] = nil
    end
end

local function hasBridgeName(inst, room)
    local cur = inst
    while cur and cur ~= room do
        if string.find(string.lower(cur.Name), "bridge", 1, true) then return true end
        cur = cur.Parent
    end
    return false
end

local function buildBridge(room)
    if not S.Bridge or bridgeParts[room] then return end
    local n = tonumber(room.Name)
    if not n or n < BRIDGE_MIN or n > BRIDGE_MAX then return end
    task.spawn(function()
        task.wait(1.5)
        if not S.Bridge or not room.Parent or bridgeParts[room] then return end
        local base = room:GetPivot()
        local minX, minZ, maxX, maxZ, maxY = math.huge, math.huge, -math.huge, -math.huge, -math.huge
        local found = 0
        for _, p in ipairs(room:GetDescendants()) do
            if p:IsA("BasePart") and hasBridgeName(p, room) then
                found = found + 1
                local rel = base:ToObjectSpace(p.CFrame)
                local h = p.Size / 2
                for sx = -1, 1, 2 do
                    for sy = -1, 1, 2 do
                        for sz = -1, 1, 2 do
                            local c = rel * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)
                            if c.X < minX then minX = c.X end
                            if c.X > maxX then maxX = c.X end
                            if c.Z < minZ then minZ = c.Z end
                            if c.Z > maxZ then maxZ = c.Z end
                            if c.Y > maxY then maxY = c.Y end
                        end
                    end
                end
            end
        end
        if found == 0 then
            notify("Bridge: no bridge parts in room " .. n, "bridge" .. n)
            return
        end
        local part = Instance.new("Part")
        part.Name = "open2_bridge"
        part.Anchored = true
        part.CanCollide = true
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Transparency = 1
        part.Size = Vector3.new(maxX - minX, 1, maxZ - minZ)
        part.CFrame = base * CFrame.new((minX + maxX) / 2, maxY - 0.5, (minZ + maxZ) / 2)
        part.Parent = bridgeFolder
        bridgeParts[room] = part
        notify("Bridge filled - room " .. n, "bridge" .. n)
    end)
end
local function setBridge(on)
    local cr = workspace:FindFirstChild("CurrentRooms")
    if not cr then return end
    if on then
        for _, r in ipairs(cr:GetChildren()) do buildBridge(r) end
    else
        for room in pairs(bridgeParts) do removeBridge(room) end
    end
end

local function tryPromptItem(p)
    if not isFloor2() or not inCurrentRooms(p) then return end
    local m = p:FindFirstAncestorOfClass("Model")
    if not m or tracked[m] or SKIP_MODELS[m.Name] or isCoin(m.Name) then return end
    if classify(m.Name) or ANCHORS[m.Name] then return end
    if m.Parent == workspace:FindFirstChild("CurrentRooms") then return end
    if #m:GetDescendants() > 80 then return end
    addEntry(m, "item", ITEMS[m.Name] or humanize(m.Name))
end

local function tryPromptHide(p)
    if not inCurrentRooms(p) then return end
    local m = p:FindFirstAncestorOfClass("Model")
    if not m or tracked[m] or SKIP_MODELS[m.Name] then return end
    if classify(m.Name) or ANCHORS[m.Name] or ITEMS[m.Name] then return end
    if m.Parent == workspace:FindFirstChild("CurrentRooms") then return end
    if #m:GetDescendants() > 300 then return end
    addEntry(m, "hide", humanize(m.Name))
end

local function handle(inst)
    if S.Flash then flashObject(inst) end
    if inst:IsA("Model") then
        local n = inst.Name
        local mon = classify(n)
        if mon then
            addEntry(inst, "mon", mon)
            return
        end
        local an = ANCHORS[n]
        if an then
            if isFloor2() and inCurrentRooms(inst) then addEntry(inst, "anchor", an) end
            return
        end
        local it = ITEMS[n]
        if it then
            if isFloor2() and inCurrentRooms(inst) then addEntry(inst, "item", it) end
            return
        end
        if HIDE_NAMES[n] and (S.HideESP or S.HideHL) and inCurrentRooms(inst) then
            addEntry(inst, "hide", humanize(n))
        end
    elseif inst:IsA("ProximityPrompt") then
        setPrompt(inst)
        local a = string.lower(inst.ActionText)
        if S.ItemScan and PICK[a] then
            tryPromptItem(inst)
        elseif (S.HideESP or S.HideHL) and a == "hide" then
            tryPromptHide(inst)
        end
        registerAuto(inst)
    elseif inst:IsA("Light") or inst:IsA("Fire") then
        if lightsOff() then killLight(inst) end
    end
end

local function watchRooms(cr)
    connect(cr.ChildAdded, function(room)
        trackDoor(room)
        buildBridge(room)
    end)
    connect(cr.ChildRemoved, function(room)
        removeDoor(room)
        removeBridge(room)
    end)
    for _, r in ipairs(cr:GetChildren()) do
        trackDoor(r)
        buildBridge(r)
    end
end

local function fullSweep()
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        handle(d)
        n = n + 1
        if n % chunkSize() == 0 then task.wait() end
    end
end

local function startLoops()
    connect(workspace.DescendantAdded, handle)

    local cr = workspace:FindFirstChild("CurrentRooms")
    if cr then
        watchRooms(cr)
    else
        local c
        c = workspace.ChildAdded:Connect(function(ch)
            if ch.Name == "CurrentRooms" then
                c:Disconnect()
                watchRooms(ch)
            end
        end)
        conns[#conns + 1] = c
    end

    local a1, a2, a3, a4, a5 = 0, 0, 0, 0, 0
    local wasF2 = false
    local tracersShown = false

    connect(RunService.Heartbeat, function(dt)
        a1, a2, a3, a4, a5 = a1 + dt, a2 + dt, a3 + dt, a4 + dt, a5 + dt
        local cam = workspace.CurrentCamera

        if a1 >= (S.Flash and 0.25 or 0.1) then
            a1 = 0
            local pos = cam and cam.CFrame.Position
            for m, e in pairs(tracked) do
                local part = e.part
                if part then
                    if not part:IsDescendantOf(workspace) then
                        local na = getAnchor(m)
                        if na then
                            e.part = na
                            part = na
                            e.bb.Adornee = na
                        end
                    end
                    if pos then
                        e.dist = (part.Position - pos).Magnitude
                        if e.label and e.bb.Enabled then
                            local d = math.floor(e.dist)
                            if d ~= e.lastD or e.lastShow ~= S.Dist then
                                e.lastD = d
                                e.lastShow = S.Dist
                                e.label.Text = S.Dist and (e.name .. "  [" .. d .. "m]") or e.name
                            end
                        end
                    end
                end
            end
        end

        if a2 >= 0.5 then
            a2 = 0
            for m, e in pairs(tracked) do
                if e.kind == "mon" then updateHead(m, e) end
            end
            reconcile()
        end

        if a3 >= 0.3 then
            a3 = 0
            local f2 = isFloor2()
            if S.Gamma and f2 then
                applyGamma()
                if not wasF2 then task.spawn(sweepLights) end
            end
            wasF2 = f2
        end

        if a4 >= 1 then
            a4 = 0
            if S.Flash then
                applyFlash()
                if S.FlAnim then stopOtherAnimations() end
                if S.FlGameHL then
                    for h in pairs(flashHL) do
                        if h.Parent and h.Enabled then h.Enabled = false end
                    end
                end
            end
        end

        if a5 >= 0.25 then
            a5 = 0
            if S.AutoCollect then autoStep() end
        end
    end)

    connect(RunService.Stepped, function()
        if S.SpeedOn or S.Noclip then playerStep() end
    end)

    connect(RunService.RenderStepped, function()
        for e in pairs(heads) do
            local p = e.part
            if p and e.head and p.Parent and e.offset then
                e.head.CFrame = p.CFrame * e.offset
            end
        end

        if S.Tracers then
            local cam = workspace.CurrentCamera
            if cam then
                tracersShown = true
                local vp = cam.ViewportSize
                local ox, oy = vp.X / 2, vp.Y
                for _, e in pairs(tracked) do
                    if e.kind == "mon" and e.part and e.hl and e.bb.Enabled then
                        local f = e.tracer
                        if not f then
                            f = Instance.new("Frame")
                            f.AnchorPoint = Vector2.new(0.5, 0.5)
                            f.BackgroundColor3 = WHITE
                            f.BackgroundTransparency = 0.35
                            f.BorderSizePixel = 0
                            f.Parent = tracerFolder
                            e.tracer = f
                        end
                        local pt = cam:WorldToViewportPoint(e.part.Position)
                        local x, y = pt.X, pt.Y
                        if pt.Z < 0 then
                            x = vp.X - x
                            y = vp.Y - y
                        end
                        x = math.clamp(x, 8, vp.X - 8)
                        y = math.clamp(y, 8, vp.Y - 8)
                        local dx, dy = x - ox, y - oy
                        local len = math.sqrt(dx * dx + dy * dy)
                        f.Position = UDim2.fromOffset(ox + dx / 2, oy + dy / 2)
                        f.Size = UDim2.fromOffset(len, 1.5)
                        f.Rotation = math.deg(math.atan2(dy, dx))
                        f.Visible = true
                    elseif e.tracer then
                        e.tracer.Visible = false
                    end
                end
            end
        elseif tracersShown then
            tracersShown = false
            for _, e in pairs(tracked) do
                if e.tracer then e.tracer.Visible = false end
            end
        end
    end)

    task.spawn(function()
        while running do
            task.wait(S.Flash and 60 or 30)
            if not running then break end
            safe("sweep", fullSweep)
        end
    end)

    task.spawn(function() safe("scan", fullSweep) end)
end

local function buildUI()
local WIN_W, WIN_H = 580, 340
local UI_SCALES = { Small = 0.85, Medium = 1, Large = 1.15 }

local FONT_BOLD
pcall(function()
    FONT_BOLD = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
end)

local function bold(lb)
    if FONT_BOLD then
        lb.FontFace = FONT_BOLD
    else
        lb.Font = Enum.Font.GothamBold
    end
end

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = o
    return c
end

local function outline(o, col)
    local s = Instance.new("UIStroke")
    s.Color = col or C_LINE
    s.Thickness = 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    return s
end

local function textLabel(parent, str, size, color, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Nunito
    l.Text = str
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local win = Instance.new("Frame")
win.Name = "Window"
win.AnchorPoint = Vector2.new(0.5, 0.5)
win.Position = UDim2.fromScale(0.5, 0.5)
win.Size = UDim2.fromOffset(WIN_W, WIN_H)
win.BackgroundColor3 = C_BG
win.BorderSizePixel = 0
win.ClipsDescendants = true
win.Active = true
win.Visible = false
win.Parent = gui
corner(win, 6)
outline(win)

local uiScale = Instance.new("UIScale")
uiScale.Parent = win

local function applyScale()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local fit = math.min(vp.X * 0.96 / WIN_W, vp.Y * 0.92 / WIN_H)
    uiScale.Scale = math.min(UI_SCALES[S.UIScale] or 1, fit)
end
applyScale()
do
    local cam = workspace.CurrentCamera
    if cam then connect(cam:GetPropertyChangedSignal("ViewportSize"), applyScale) end
end

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.BackgroundTransparency = 1
topBar.Parent = win

local divider = Instance.new("Frame")
divider.Position = UDim2.fromOffset(8, 36)
divider.Size = UDim2.new(1, -16, 0, 1)
divider.BackgroundColor3 = C_LINE
divider.BorderSizePixel = 0
divider.Parent = win

local function topButton(txt, xOff)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, xOff, 0.5, 0)
    b.Size = UDim2.fromOffset(24, 24)
    b.BackgroundTransparency = 1
    b.Font = Enum.Font.Nunito
    b.Text = txt
    b.TextColor3 = WHITE
    b.TextSize = 18
    b.Parent = topBar
    return b
end

local minBtn = topButton("—", -40)
local closeBtn = topButton("×", -10)

local body = Instance.new("Frame")
body.Position = UDim2.fromOffset(0, 37)
body.Size = UDim2.new(1, 0, 1, -37)
body.BackgroundTransparency = 1
body.Parent = win

local side = Instance.new("Frame")
side.Position = UDim2.fromOffset(8, 8)
side.Size = UDim2.new(0, 132, 1, -16)
side.BackgroundColor3 = C_SIDE
side.BorderSizePixel = 0
side.Parent = body
corner(side, 4)
outline(side)

local sidePad = Instance.new("UIPadding", side)
sidePad.PaddingTop = UDim.new(0, 6)
sidePad.PaddingLeft = UDim.new(0, 6)
sidePad.PaddingRight = UDim.new(0, 6)

local sideLayout = Instance.new("UIListLayout", side)
sideLayout.Padding = UDim.new(0, 4)
sideLayout.SortOrder = Enum.SortOrder.LayoutOrder

local contentHolder = Instance.new("Frame")
contentHolder.Position = UDim2.fromOffset(148, 8)
contentHolder.Size = UDim2.new(1, -156, 1, -16)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = body

local pages, tabButtons, tabCount = {}, {}, 0
local painters = {}
local pageOrder = {}

local function selectTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabButtons) do
        b.BackgroundColor3 = (n == name) and C_SEL or C_SIDE
        b.TextColor3 = (n == name) and WHITE or GREY
    end
end

local function newTab(name)
    tabCount = tabCount + 1
    local b = Instance.new("TextButton")
    b.LayoutOrder = tabCount
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = C_SIDE
    b.AutoButtonColor = false
    b.BorderSizePixel = 0
    b.Font = Enum.Font.Nunito
    b.Text = name
    b.TextSize = 15
    b.TextColor3 = GREY
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = side
    corner(b, 4)
    local pad = Instance.new("UIPadding", b)
    pad.PaddingLeft = UDim.new(0, 12)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = GREY
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = contentHolder
    local lay = Instance.new("UIListLayout", page)
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    local pp = Instance.new("UIPadding", page)
    pp.PaddingRight = UDim.new(0, 8)

    pages[name] = page
    tabButtons[name] = b
    pageOrder[page] = 0
    b.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

local function nextOrder(page)
    pageOrder[page] = pageOrder[page] + 1
    return pageOrder[page]
end

local function newRow(page, height)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, height)
    r.BackgroundColor3 = C_ROW
    r.BorderSizePixel = 0
    r.LayoutOrder = nextOrder(page)
    r.Parent = page
    corner(r, 4)
    outline(r)
    return r
end

local function rowTexts(r, title, sub)
    local t = textLabel(r, title, 15, WHITE)
    t.Position = UDim2.fromOffset(12, sub and 6 or 0)
    t.Size = UDim2.new(1, -90, 0, sub and 18 or 38)
    if sub then
        local s = textLabel(r, sub, 11, GREY)
        s.Position = UDim2.fromOffset(12, 24)
        s.Size = UDim2.new(1, -90, 0, 14)
    end
end

local function addSection(page, title)
    local l = textLabel(page, title, 16, WHITE)
    l.Size = UDim2.new(1, 0, 0, 24)
    l.LayoutOrder = nextOrder(page)
    bold(l)
end

local function addToggle(page, title, sub, key, cb)
    local r = newRow(page, sub and 46 or 38)
    rowTexts(r, title, sub)

    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -12, 0.5, 0)
    track.Size = UDim2.fromOffset(38, 20)
    track.BorderSizePixel = 0
    track.Parent = r
    corner(track, 5)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BorderSizePixel = 0
    knob.Parent = track
    corner(knob, 3)

    local function paint(animate)
        local on = S[key]
        local pos = on and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        local tcol = on and WHITE or C_OFF
        local kcol = on and BLACK or GREY
        if animate then
            TweenService:Create(knob, TweenInfo.new(0.12), { Position = pos, BackgroundColor3 = kcol }):Play()
            TweenService:Create(track, TweenInfo.new(0.12), { BackgroundColor3 = tcol }):Play()
        else
            knob.Position = pos
            knob.BackgroundColor3 = kcol
            track.BackgroundColor3 = tcol
        end
    end
    painters[key] = function() paint(false) end
    paint(false)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = r
    hit.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        paint(true)
        if cb then
            local on = S[key]
            task.spawn(function() safe(key, cb, on) end)
        end
        reconcile()
        scheduleSave()
    end)
end

local function addSlider(page, title, key, min, max, cb)
    local r = newRow(page, 54)
    local t = textLabel(r, title, 15, WHITE)
    t.Position = UDim2.fromOffset(12, 6)
    t.Size = UDim2.new(1, -90, 0, 18)
    local v = textLabel(r, "", 14, GREY, Enum.TextXAlignment.Right)
    v.AnchorPoint = Vector2.new(1, 0)
    v.Position = UDim2.new(1, -12, 0, 6)
    v.Size = UDim2.fromOffset(60, 18)

    local track = Instance.new("Frame")
    track.Position = UDim2.fromOffset(12, 34)
    track.Size = UDim2.new(1, -24, 0, 6)
    track.BackgroundColor3 = C_OFF
    track.BorderSizePixel = 0
    track.Parent = r
    corner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = WHITE
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, 3)

    local function paint()
        local a = (S[key] - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        v.Text = tostring(S[key])
    end
    painters[key] = paint
    paint()

    local hit = Instance.new("TextButton")
    hit.Position = UDim2.fromOffset(6, 24)
    hit.Size = UDim2.new(1, -12, 0, 26)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = r

    local dragging = false
    local function setFrom(x)
        local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(min + a * (max - min) + 0.5)
        if val ~= S[key] then
            S[key] = val
            paint()
            if cb then cb(val) end
        end
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFrom(i.Position.X)
        end
    end)
    connect(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setFrom(i.Position.X)
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            scheduleSave()
        end
    end)
end

local function newHead(box, height)
    local head = Instance.new("Frame")
    head.Size = UDim2.new(1, 0, 0, height)
    head.BackgroundColor3 = C_ROW
    head.BorderSizePixel = 0
    head.LayoutOrder = 1
    head.Parent = box
    corner(head, 4)
    outline(head)
    return head
end

local function newBox(page)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 0, 0)
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundTransparency = 1
    box.LayoutOrder = nextOrder(page)
    box.Parent = page
    local bl = Instance.new("UIListLayout", box)
    bl.Padding = UDim.new(0, 4)
    bl.SortOrder = Enum.SortOrder.LayoutOrder
    return box
end

local function addDropdown(page, title, options, key, cb)
    local box = newBox(page)
    local head = newHead(box, 38)
    rowTexts(head, title, nil)

    local val = Instance.new("TextButton")
    val.AnchorPoint = Vector2.new(1, 0.5)
    val.Position = UDim2.new(1, -8, 0.5, 0)
    val.Size = UDim2.fromOffset(116, 24)
    val.BackgroundColor3 = C_SIDE
    val.BorderSizePixel = 0
    val.Font = Enum.Font.Nunito
    val.TextSize = 14
    val.TextColor3 = WHITE
    val.AutoButtonColor = false
    val.Parent = head
    corner(val, 4)
    outline(val)

    local list = Instance.new("Frame")
    list.Size = UDim2.new(1, 0, 0, 0)
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.BackgroundTransparency = 1
    list.Visible = false
    list.LayoutOrder = 2
    list.Parent = box
    local ll = Instance.new("UIListLayout", list)
    ll.Padding = UDim.new(0, 4)
    ll.SortOrder = Enum.SortOrder.LayoutOrder

    local function paint()
        val.Text = S[key] .. "   " .. (list.Visible and "^" or "v")
    end
    painters[key] = paint

    for i, opt in ipairs(options) do
        local ob = Instance.new("TextButton")
        ob.LayoutOrder = i
        ob.Size = UDim2.new(1, 0, 0, 30)
        ob.BackgroundColor3 = C_ROW
        ob.BorderSizePixel = 0
        ob.AutoButtonColor = false
        ob.Font = Enum.Font.Nunito
        ob.Text = opt
        ob.TextSize = 14
        ob.TextColor3 = WHITE
        ob.Parent = list
        corner(ob, 4)
        outline(ob)
        ob.MouseButton1Click:Connect(function()
            S[key] = opt
            list.Visible = false
            paint()
            if cb then cb(opt) end
            scheduleSave()
        end)
    end

    val.MouseButton1Click:Connect(function()
        list.Visible = not list.Visible
        paint()
    end)
    paint()
end

local function addCollapsible(page, title, sub, builder)
    local box = newBox(page)
    local head = newHead(box, sub and 46 or 38)
    rowTexts(head, title, sub)

    local arrow = textLabel(head, "v", 14, GREY, Enum.TextXAlignment.Right)
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, -14, 0.5, 0)
    arrow.Size = UDim2.fromOffset(20, 20)

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.BackgroundTransparency = 1
    content.Visible = false
    content.LayoutOrder = 2
    content.Parent = box
    local cl = Instance.new("UIListLayout", content)
    cl.Padding = UDim.new(0, 4)
    cl.SortOrder = Enum.SortOrder.LayoutOrder
    local cp = Instance.new("UIPadding", content)
    cp.PaddingLeft = UDim.new(0, 10)
    pageOrder[content] = 0
    builder(content)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = head
    hit.MouseButton1Click:Connect(function()
        content.Visible = not content.Visible
        arrow.Text = content.Visible and "^" or "v"
    end)
end

local function addAction(page, title, sub, btnText, cb)
    local r = newRow(page, sub and 46 or 38)
    rowTexts(r, title, sub)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -10, 0.5, 0)
    b.Size = UDim2.fromOffset(84, 26)
    b.BackgroundColor3 = WHITE
    b.BorderSizePixel = 0
    b.Font = Enum.Font.Nunito
    b.Text = btnText
    b.TextSize = 14
    b.TextColor3 = BLACK
    b.Parent = r
    corner(b, 4)
    b.MouseButton1Click:Connect(function() task.spawn(cb, b) end)
    return b
end

local function addInfo(page, str)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 0)
    r.AutomaticSize = Enum.AutomaticSize.Y
    r.BackgroundColor3 = C_ROW
    r.BorderSizePixel = 0
    r.LayoutOrder = nextOrder(page)
    r.Parent = page
    corner(r, 4)
    outline(r)
    local pad = Instance.new("UIPadding", r)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    local l = textLabel(r, str, 12, GREY)
    l.Size = UDim2.new(1, 0, 0, 0)
    l.AutomaticSize = Enum.AutomaticSize.Y
    l.TextWrapped = true
    l.TextYAlignment = Enum.TextYAlignment.Top
end

local listeningKey = false
local keyBtn

local function menuKeyCode()
    local ok, kc = pcall(function() return Enum.KeyCode[S.MenuKey] end)
    if ok and kc then return kc end
    return Enum.KeyCode.T
end

local function refreshAll()
    for _, p in pairs(painters) do p() end
    if keyBtn then keyBtn.Text = S.MenuKey end
    applyScale()
    applyTextSize()
    setDoorsVisible()
    setGamma(S.Gamma)
    refreshFlash()
    setBridge(S.Bridge)
    setSpeed(S.SpeedOn)
    setNoclip(S.Noclip)
    setFreecam(S.Freecam)
    task.spawn(sweepPrompts, not S.Instant)
    reconcile()
end

local function rescanIf(on)
    if on then task.spawn(fullSweep) end
end

local function flashOpt()
    if S.Flash then task.spawn(refreshFlash) end
end

local pVis = newTab("Visuals")
local pFloor = newTab("Floor 2")
local pPlayer = newTab("Player")
local pEnt = newTab("Entities")
local pFlash = newTab("Flash")
local pSet = newTab("Settings")

safe("tab Visuals", function()
    addSection(pVis, "Entities")
    addToggle(pVis, "Monster ESP", "Name label above every entity", "MonESP")
    addToggle(pVis, "Monster Highlight", "White overlay, visible through walls", "MonHL")
    addToggle(pVis, "Tracers", "Lines from the screen bottom to entities", "Tracers")
    addToggle(pVis, "Show Distance", "Distance in meters on every label", "Dist")
    addSection(pVis, "Objects")
    addToggle(pVis, "Door ESP", "Door number read from the door sign", "DoorESP")
    addToggle(pVis, "Hiding Spot ESP", "Name labels on wardrobes and lockers", "HideESP", rescanIf)
    addToggle(pVis, "Hiding Spot Highlight", "White overlay on hiding spots", "HideHL", rescanIf)
    addSection(pVis, "Size")
    addSlider(pVis, "ESP Text Size", "TextSize", 12, 26, applyTextSize)
end)
    safe("tab Floor 2", function()
    addSection(pFloor, "Items")
    addToggle(pFloor, "Item ESP", "Name labels on items", "ItemESP")
    addToggle(pFloor, "Item Highlight", "White overlay on every item, coins excluded", "ItemHL")
    addToggle(pFloor, "Auto-detect Items", "Also detects anything with a Collect prompt", "ItemScan", rescanIf)
    addSection(pFloor, "The Mines")
    addToggle(pFloor, "Anchor Highlight", "White overlay on Anchor machines", "Anchor")
    addToggle(pFloor, "Bridge Fill", "Invisible floor over bridge gaps in rooms 141 to 150", "Bridge", setBridge)
    addToggle(pFloor, "Floor 2 Only", "Gamma and items only run on The Mines", "Floor2Only")
    addSection(pFloor, "Lighting")
    addToggle(pFloor, "Gamma (Full Light)", "No shadows, no dark effects, lights off", "Gamma", setGamma)
end)

safe("tab Player", function()
    addSection(pPlayer, "Movement")
    addToggle(pPlayer, "Custom Speed", "Off keeps your original speed", "SpeedOn", setSpeed)
    addSlider(pPlayer, "Speed Value", "SpeedValue", 0, 350)
    addToggle(pPlayer, "Noclip", "Walk through walls", "Noclip", setNoclip)
    addSection(pPlayer, "Camera")
    addToggle(pPlayer, "Freecam", "WASD move, Q/E down and up, right mouse to look, Shift faster", "Freecam", setFreecam)
    addSlider(pPlayer, "Freecam Speed", "FreecamSpeed", 10, 200)
    addSection(pPlayer, "Interaction")
    addToggle(pPlayer, "Instant Interact", "Hold prompts trigger instantly", "Instant", function(on)
        sweepPrompts(not on)
    end)
    addToggle(pPlayer, "Auto Item", "Opens boxes and drawers, collects items in range", "AutoCollect", function(on)
        if on then
            task.spawn(fullSweep)
            if type(fireproximityprompt) ~= "function" then
                notify("No fireproximityprompt, using fallback", "fpp")
            end
        end
    end)
end)

safe("tab Entities", function()
    addSection(pEnt, "Alerts")
    addToggle(pEnt, "Spawn Alerts", "Notification feed on the left side", "Notify")
    addToggle(pEnt, "Alert Details", "Show direction and distance in alerts", "AlertInfo")
end)

safe("tab Flash", function()
    addSection(pFlash, "Performance")
    addToggle(pFlash, "Frame", "Reduces frame rate jitter on low-end devices", "Flash", function() refreshFlash() end)
    addCollapsible(pFlash, "Settings", "Choose what Frame turns off", function(c)
        addToggle(c, "Lights", "Point, spot and surface lights", "FlLights", flashOpt)
        addToggle(c, "Shadows", "Global, soft and part shadows", "FlShadows", flashOpt)
        addToggle(c, "Shaders and Effects", "Bloom, blur, color and depth effects", "FlEffects", flashOpt)
        addToggle(c, "Reflections", "Environment reflections", "FlReflect", flashOpt)
        addToggle(c, "Sky and Fog", "Sky, clouds and atmosphere", "FlSky", flashOpt)
        addToggle(c, "Particles and Trails", "Smoke, sparks and trails", "FlParticles", flashOpt)
        addToggle(c, "Game Item Highlights", "Built-in highlights such as fuses", "FlGameHL", flashOpt)
        addToggle(c, "Animations", "Other players' animations", "FlAnim", flashOpt)
        addToggle(c, "Graphics Quality", "Lowest quality level", "FlQuality", flashOpt)
        addToggle(c, "Decals and Textures", "Hides surface images", "FlDecals", flashOpt)
    end)
    addInfo(pFlash, "Everything Frame changes is restored when it is turned off. Background scans also run less often while it is on.")
end)

safe("tab Settings", function()
    addSection(pSet, "Interface")
    local r = newRow(pSet, 38)
    rowTexts(r, "Menu Key", nil)
    keyBtn = Instance.new("TextButton")
    keyBtn.AnchorPoint = Vector2.new(1, 0.5)
    keyBtn.Position = UDim2.new(1, -10, 0.5, 0)
    keyBtn.Size = UDim2.fromOffset(84, 26)
    keyBtn.BackgroundColor3 = C_SIDE
    keyBtn.BorderSizePixel = 0
    keyBtn.Font = Enum.Font.Nunito
    keyBtn.Text = S.MenuKey
    keyBtn.TextSize = 14
    keyBtn.TextColor3 = WHITE
    keyBtn.Parent = r
    corner(keyBtn, 4)
    outline(keyBtn)
    keyBtn.MouseButton1Click:Connect(function()
        listeningKey = true
        keyBtn.Text = "Press key"
    end)
    addDropdown(pSet, "UI Scale", { "Small", "Medium", "Large" }, "UIScale", applyScale)
    addSection(pSet, "Config")
    addAction(pSet, "Save Config", fsOk and "Also saved automatically" or "Not supported by this executor", "Save", function()
        notify(saveConfig() and "Config saved" or "Config saving is not supported", "cfg")
    end)
    addAction(pSet, "Load Config", nil, "Load", function()
        if loadConfig() then
            refreshAll()
            notify("Config loaded", "cfg")
        else
            notify("No saved config found", "cfg")
        end
    end)
    addAction(pSet, "Reset Config", "Restore default settings", "Reset", function()
        for k, v in pairs(DEFAULTS) do S[k] = v end
        refreshAll()
        scheduleSave()
        notify("Settings reset", "cfg")
    end)
    addSection(pSet, "Script")
    addAction(pSet, "Rescan", "Scan the map again", "Scan", function()
        fullSweep()
        notify("Rescan complete", "rescan")
    end)
    addAction(pSet, "Unload", "Remove the script and restore the game", "Unload", function()
        genv.open2_unload()
    end)
    addInfo(pSet, "UI parent: " .. parentKind
        .. "   |   Config files: " .. (fsOk and "yes" or "no")
        .. "   |   fireproximityprompt: " .. (type(fireproximityprompt) == "function" and "yes" or "no"))
end)

selectTab("Visuals")

do
    local dragging, startPos, startIn
    topBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startIn, startPos = true, i.Position, win.Position
        end
    end)
    connect(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startIn
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    divider.Visible = not minimized
    win.Size = minimized and UDim2.fromOffset(WIN_W, 37) or UDim2.fromOffset(WIN_W, WIN_H)
end)

closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)

local function toggleMenu() win.Visible = not win.Visible end

connect(UserInputService.InputBegan, function(i)
    if listeningKey then
        if i.UserInputType == Enum.UserInputType.Keyboard then
            listeningKey = false
            if i.KeyCode ~= Enum.KeyCode.Escape then
                S.MenuKey = i.KeyCode.Name
                scheduleSave()
            end
            if keyBtn then keyBtn.Text = S.MenuKey end
        end
        return
    end
    if i.KeyCode == menuKeyCode() and UserInputService:GetFocusedTextBox() == nil then
        toggleMenu()
    end
end)

if not UserInputService.KeyboardEnabled then
    local mb = Instance.new("TextButton")
    mb.Size = UDim2.fromOffset(64, 28)
    mb.Position = UDim2.new(0, 10, 0.5, -14)
    mb.BackgroundColor3 = BLACK
    mb.BackgroundTransparency = 0.15
    mb.Text = "open2"
    mb.TextColor3 = WHITE
    mb.Font = Enum.Font.Nunito
    mb.TextSize = 14
    mb.Parent = gui
    corner(mb, 4)
    outline(mb)
    mb.MouseButton1Click:Connect(toggleMenu)
end    
end

genv.open2_unload = function()
    pcall(saveConfig)
    running = false
    genv.open2_unload = nil
    S.Gamma = false
    S.Flash = false
    S.Bridge = false
    pcall(setFreecam, false)
    pcall(setSpeed, false)
    pcall(setNoclip, false)
    pcall(restoreGamma)
    pcall(restoreFlash)
    pcall(restoreLights)
    pcall(function() sweepPrompts(true) end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for m in pairs(tracked) do pcall(removeEntry, m) end
    for room in pairs(doors) do pcall(removeDoor, room) end
    for room in pairs(bridgeParts) do pcall(removeBridge, room) end
    pcall(function() bridgeFolder:Destroy() end)
    pcall(function() holder:Destroy() end)
    pcall(function() gui:Destroy() end)
end

local okUI, errUI = pcall(buildUI)
if not okUI then
    warn("[open2] UI: " .. tostring(errUI))
    pcall(notify, "Error: UI", "errui")
end

safe("start", startLoops)
if S.Flash then safe("flash", refreshFlash) end
print("[open2] loaded - UI parent: " .. parentKind .. " - menu key: " .. S.MenuKey)
notify("open2 loaded - press " .. S.MenuKey .. " for menu", "loaded")
