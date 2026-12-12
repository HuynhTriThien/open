-- open2 | DOORS Floor 2 helper for MY OWN private map (test tool, not for other people's games)
-- Run:  loadstring(game:HttpGet("https://raw.githubusercontent.com/<user>/<repo>/main/open2.lua"))()
-- R = open / close menu.  Edit MONSTERS / EXCLUDE / ITEMS below with EXACT model names.
local genv = (getgenv and getgenv()) or _G
if genv.open2_unload then pcall(genv.open2_unload) end
local running = true

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer

-- ===== MONSTERS: exact model name (lowercase) -> label shown on screen =====
-- ONLY these exact names are matched. Nothing is guessed from part of a name.
-- A monster is not highlighted? Its real name is not in this table yet:
-- use "Log new models" / "Dump names" in the menu, then add it here.
local MONSTERS = {
    rushmoving         = "Rush",
    ambushmoving       = "Ambush",
    seekmoving         = "Seek",
    seekmovingnewclone = "Seek",
    rustmoving         = "Rust",
    eyes               = "Eyes",
    figurerig          = "Figure",
    figureragdoll      = "Figure",
    giggleceiling      = "Giggle",
    gloombat           = "Gloombat",
    gloombatswarm      = "Gloombat Swarm",
    grumblerig         = "Grumble",
    a60                = "A-60",
    a120               = "A-120",
}

-- exact names (lowercase) that must NEVER get ESP/highlight (Seek boss, room 200)
local EXCLUDE = {
    seekdem = true,
}

local ITEMS = {
    Lockpicks = "Lockpicks", Flashlight = "Flashlight", Lighter = "Lighter",
    Vitamins = "Vitamins", Bandage = "Bandage", BandagePack = "Bandage Pack",
    Battery = "Battery", BatteryPack = "Battery Pack", Candle = "Candle",
    Crucifix = "Crucifix", SkeletonKey = "Skeleton Key", Smoothie = "Smoothie",
    Shakelight = "Shakelight", Straplight = "Straplight", Bulklight = "Bulklight",
    Compass = "Compass", Flashbang = "Flashbang", Lantern = "Lantern",
    GoldPile = "Gold", Gold = "Gold", LiveHintBook = "Hint Book",
    HolyHandGrenade = "Holy Grenade", Fuse = "Fuse", FuseObtain = "Fuse",
    WaterPump = "Water Pump",
}

local ANCHORS = {
    MinesAnchor = "Anchor",
    Anchor = "Anchor",
}

local PICK = {
    ["collect"] = true, ["pick up"] = true, ["take"] = true,
    ["grab"] = true, ["loot"] = true,
}

local SKIP_MODELS = { Assets = true, Door = true }

local S = {
    MonESP = true,
    MonHL = true,
    ItemESP = true,
    ItemHL = true,
    AutoItems = true,
    Anchor = true,
    DoorESP = true,
    Gamma = true,
    Dist = true,
    Notify = true,
    Instant = false,
    Floor2Only = true,
    Flash = false,
    Jitter = false,
    LogNew = false,
    FpsCap = 60,
    Tracers = false,
    Direction = true,
    HideESP = false,
    EspScale = 1,
}

-- config: saved to open2_config.json (needs writefile/readfile; silently skipped if the executor has none)
local HttpService = game:GetService("HttpService")
local CFG_FILE = "open2_config.json"

local function saveConfig()
    if not running or not writefile then return end
    pcall(function()
        local data = {}
        for k, v in pairs(S) do data[k] = v end
        writefile(CFG_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadConfig()
    if not (isfile and readfile) then return end
    local ok, data = pcall(function()
        if isfile(CFG_FILE) then return HttpService:JSONDecode(readfile(CFG_FILE)) end
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end
        end
    end
end
loadConfig()

local MAX_HL = 30
local DOOR_OFFSET = 1
local HEAD_SCALE = 1.25
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local DARK = Color3.fromRGB(24, 24, 24)
local GREY = Color3.fromRGB(140, 140, 140)

local conns = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    conns[#conns + 1] = c
    return c
end

local function guiParent()
    local ok, res = pcall(function() return gethui and gethui() end)
    if ok and res then return res end
    local ok2 = pcall(function() return game:GetService("CoreGui"):GetChildren() end)
    if ok2 then return game:GetService("CoreGui") end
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

local function classify(name)
    local lower = string.lower(name)
    if EXCLUDE[lower] then return nil end
    return MONSTERS[lower]
end

local gui = Instance.new("ScreenGui")
gui.Name = "open2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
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

local function notify(text, key)
    if not S.Notify then return end
    key = key or text
    local n = liveNotes[key]
    if n and not n.dead then
        n.count = n.count + 1
        n.label.Text = text .. "  x" .. n.count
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
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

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
    lb.Text = text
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

local tracked = {}
local heads = {}
local reconcile

local espLabels = setmetatable({}, { __mode = "k" })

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
    espLabels[lb] = size
    lb.TextSize = math.floor(size * S.EspScale + 0.5)
    lb.TextColor3 = WHITE
    lb.TextStrokeTransparency = 0.35
    lb.Text = text
    lb.Parent = bb
    return bb, lb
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
    if e.line then e.line:Destroy() end
    if e.arrow then e.arrow:Destroy() end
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
        return S.HideESP, S.HideESP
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
        hl.FillTransparency = (kind == "mon") and 0.3 or ((kind == "anchor") and 0.35 or 0.5)
        hl.OutlineTransparency = 0
        hl.Enabled = false
        hl.Parent = holder
        e.hl = hl

        e.bb, e.label = makeBillboard(anchor, display, (kind == "item" or kind == "hide") and 14 or 17)

        e.conn = m.AncestryChanged:Connect(function()
            if not m:IsDescendantOf(workspace) then removeEntry(m) end
        end)

        if kind == "mon" then updateHead(m, e) end
        reconcile()
        if kind == "mon" then notify(display .. " spawned", display) end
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

local doors = {}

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

local function trackDoor(room)
    if doors[room] or not room:IsA("Model") then return end
    local n = tonumber(room.Name)
    if not n then return end
    task.spawn(function()
        local door
        for _ = 1, 40 do
            door = findDoor(room)
            if door and getAnchor(door) then break end
            if not room.Parent then return end
            task.wait(0.1)
        end
        if not door or doors[room] then return end
        local anchor = getAnchor(door)
        if not anchor then return end
        local bb = makeBillboard(anchor, "Door " .. (n + DOOR_OFFSET), 15)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Enabled = S.DoorESP
        doors[room] = { bb = bb }
    end)
end

local function setDoorsVisible()
    for _, d in pairs(doors) do d.bb.Enabled = S.DoorESP end
end

-- ===== world + performance: Gamma and Flash share ONE snapshot, so they never fight =====
local origL
local curF2 = true
local savedEn      = setmetatable({}, { __mode = "k" })  -- original Enabled of lights / effects we switched off
local savedShadows = setmetatable({}, { __mode = "k" })  -- original Light.Shadows
local savedCast    = setmetatable({}, { __mode = "k" })  -- original BasePart.CastShadow
local savedFx      = setmetatable({}, { __mode = "k" })  -- Lighting post effects / atmosphere
local savedPrompts = setmetatable({}, { __mode = "k" })
local savedSky     = {}                                  -- strong refs on purpose (they have no parent while removed)
local savedMisc    = {}

local LIGHT_CLASS = { PointLight = true, SpotLight = true, SurfaceLight = true }
local HEAVY_LIGHT = { SpotLight = true, SurfaceLight = true }
local FX_CLASS = { ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Sparkles = true, Fire = true }
local GAMMA_FX = { BloomEffect = true, SunRaysEffect = true, BlurEffect = true, ColorCorrectionEffect = true, DepthOfFieldEffect = true }
local FLASH_FX = { BloomEffect = true, SunRaysEffect = true, BlurEffect = true, DepthOfFieldEffect = true }
local FPS_STEPS = { 30, 45, 60, 90, 120, 144 }

local function refreshF2() curF2 = isFloor2() end

local function wantOff(c)
    if S.Gamma and curF2 and (LIGHT_CLASS[c] or c == "Fire") then return true end
    if S.Flash and (HEAVY_LIGHT[c] or FX_CLASS[c]) then return true end
    return false
end

-- brings ONE instance in line with the current Gamma / Flash state (turns things off, or restores them)
local function syncInst(v)
    local c = v.ClassName
    if LIGHT_CLASS[c] or FX_CLASS[c] then
        if wantOff(c) then
            if savedEn[v] == nil then savedEn[v] = v.Enabled end
            if v.Enabled then pcall(function() v.Enabled = false end) end
        elseif savedEn[v] ~= nil then
            local en = savedEn[v]
            savedEn[v] = nil
            pcall(function() v.Enabled = en end)
        end
        if LIGHT_CLASS[c] then
            if S.Flash then
                if savedShadows[v] == nil then savedShadows[v] = v.Shadows end
                if v.Shadows then pcall(function() v.Shadows = false end) end
            elseif savedShadows[v] ~= nil then
                local sh = savedShadows[v]
                savedShadows[v] = nil
                pcall(function() v.Shadows = sh end)
            end
        end
    elseif S.Flash then
        if v:IsA("BasePart") then
            if savedCast[v] == nil then savedCast[v] = v.CastShadow end
            if v.CastShadow then v.CastShadow = false end
        end
    elseif savedCast[v] ~= nil then
        local cs = savedCast[v]
        savedCast[v] = nil
        pcall(function() v.CastShadow = cs end)
    end
end

-- everything we ever changed is in the saved tables, so restoring never needs a full workspace scan
local function syncSaved()
    for v in pairs(savedEn) do pcall(syncInst, v) end
    for v in pairs(savedShadows) do pcall(syncInst, v) end
    for v in pairs(savedCast) do pcall(syncInst, v) end
end

local sweepToken = 0
local function sweepWorld()
    sweepToken = sweepToken + 1
    local token = sweepToken
    refreshF2()
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if not running or token ~= sweepToken then return end
        pcall(syncInst, d)
        n = n + 1
        if n % 600 == 0 then task.wait() end
    end
end

local function applyLighting()
    local g = S.Gamma and curF2
    if not (g or S.Flash) then return end
    if not origL then
        origL = {
            Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
            GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ExposureCompensation = Lighting.ExposureCompensation,
        }
        pcall(function() origL.ShadowSoftness = Lighting.ShadowSoftness end)
    end
    if g then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogStart = 1e6
        Lighting.FogEnd = 1e7
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(210, 210, 210)
        Lighting.ExposureCompensation = 0.4
    end
    if S.Flash then
        Lighting.GlobalShadows = false
        pcall(function() Lighting.ShadowSoftness = 0 end)
    end
    for _, v in ipairs(Lighting:GetChildren()) do
        local c = v.ClassName
        if c == "Atmosphere" then
            if savedFx[v] == nil then savedFx[v] = { d = v.Density, h = v.Haze } end
            v.Density = S.Flash and 0 or 0.05
            v.Haze = 0
        elseif (g and GAMMA_FX[c]) or (S.Flash and FLASH_FX[c]) then
            if savedFx[v] == nil then savedFx[v] = { e = v.Enabled } end
            v.Enabled = false
        elseif c == "Sky" and S.Flash then
            savedSky[#savedSky + 1] = v
            v.Parent = nil
        end
    end
end

local function restoreLighting()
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
    for i = #savedSky, 1, -1 do
        local sk = savedSky[i]
        savedSky[i] = nil
        pcall(function() sk.Parent = Lighting end)
    end
end

local refreshWorld
refreshWorld = function()
    refreshF2()
    restoreLighting()
    applyLighting()
    syncSaved()
    if S.Gamma or S.Flash then sweepWorld() end
end

-- Flash: stop character animations (hooked, so the game cannot restart them while Flash is on)
local animConns = {}
local playerAddedConn

local function hookAnimator(an)
    if animConns[an] then return end
    pcall(function()
        for _, t in ipairs(an:GetPlayingAnimationTracks()) do t:Stop(0) end
    end)
    animConns[an] = an.AnimationPlayed:Connect(function(track)
        if S.Flash then pcall(function() track:Stop(0) end) end
    end)
end

local function hookCharacter(char)
    if animConns[char] then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Animator") then hookAnimator(d) end
    end
    animConns[char] = char.DescendantAdded:Connect(function(d)
        if d:IsA("Animator") then hookAnimator(d) end
    end)
end

local function hookPlayer(p)
    if animConns[p] then return end
    if p.Character then hookCharacter(p.Character) end
    animConns[p] = p.CharacterAdded:Connect(hookCharacter)
end

local function setAnimations(on)
    if on then
        for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
        if not playerAddedConn then playerAddedConn = Players.PlayerAdded:Connect(hookPlayer) end
    else
        if playerAddedConn then
            playerAddedConn:Disconnect()
            playerAddedConn = nil
        end
        for k, c in pairs(animConns) do
            pcall(function() c:Disconnect() end)
            animConns[k] = nil
        end
    end
end

-- Flash: engine-side savings (render quality, terrain decoration / water waves)
local function applyFlashMisc(on)
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if on then
        if savedMisc.q == nil then pcall(function() savedMisc.q = settings().Rendering.QualityLevel end) end
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        if terrain then
            if savedMisc.deco == nil then pcall(function() savedMisc.deco = terrain.Decoration end) end
            if savedMisc.wave == nil then pcall(function() savedMisc.wave = terrain.WaterWaveSize end) end
            pcall(function() terrain.Decoration = false end)
            pcall(function() terrain.WaterWaveSize = 0 end)
        end
    else
        if savedMisc.q ~= nil then
            local q = savedMisc.q
            savedMisc.q = nil
            pcall(function() settings().Rendering.QualityLevel = q end)
        end
        if terrain then
            if savedMisc.deco ~= nil then
                local d = savedMisc.deco
                savedMisc.deco = nil
                pcall(function() terrain.Decoration = d end)
            end
            if savedMisc.wave ~= nil then
                local w = savedMisc.wave
                savedMisc.wave = nil
                pcall(function() terrain.WaterWaveSize = w end)
            end
        end
    end
end

local function setFlash(on)
    setAnimations(on)
    applyFlashMisc(on)
    refreshWorld()
end

-- Reduce frame rate jitter: stable FPS cap + engine frame-rate manager off.
-- Depends on the executor (setfpscap); it cannot fix hitches caused by the game's own scripts.
local function applyJitter()
    if S.Jitter then
        if savedMisc.fps == nil and getfpscap then
            pcall(function() savedMisc.fps = getfpscap() end)
        end
        if setfpscap then
            pcall(setfpscap, S.FpsCap)
        else
            notify("This executor has no setfpscap", "nofps")
        end
        if savedMisc.frm == nil then
            pcall(function() savedMisc.frm = settings().Rendering.EnableFRM end)
        end
        pcall(function() settings().Rendering.EnableFRM = false end)
    else
        if setfpscap then pcall(setfpscap, savedMisc.fps or 0) end
        savedMisc.fps = nil
        if savedMisc.frm ~= nil then
            local f = savedMisc.frm
            savedMisc.frm = nil
            pcall(function() settings().Rendering.EnableFRM = f end)
        end
    end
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
        if n % 600 == 0 then task.wait() end
    end
end

local function tryPromptItem(p)
    if not PICK[string.lower(p.ActionText)] then return end
    if not isFloor2() or not inCurrentRooms(p) then return end
    local m = p:FindFirstAncestorOfClass("Model")
    if not m or tracked[m] or SKIP_MODELS[m.Name] then return end
    if classify(m.Name) or ANCHORS[m.Name] then return end
    if m.Parent == workspace:FindFirstChild("CurrentRooms") then return end
    if #m:GetDescendants() > 80 then return end
    addEntry(m, "item", ITEMS[m.Name] or (m.Name:gsub("(%l)(%u)", "%1 %2")))
end

-- hiding spots (wardrobe, bed, locker...) are found by their ProximityPrompt with ActionText "Hide"
local function tryPromptHide(p)
    if string.lower(p.ActionText) ~= "hide" then return end
    if not isFloor2() or not inCurrentRooms(p) then return end
    local m = p:FindFirstAncestorOfClass("Model")
    if not m or tracked[m] or SKIP_MODELS[m.Name] then return end
    if m.Parent == workspace:FindFirstChild("CurrentRooms") then return end
    addEntry(m, "hide", (m.Name:gsub("(%l)(%u)", "%1 %2")))
end

local loggedNames = {}
local function logNew(m)
    local n = m.Name
    if loggedNames[n] or MONSTERS[string.lower(n)] or ITEMS[n] or SKIP_MODELS[n] then return end
    if Players:GetPlayerFromCharacter(m) then return end
    local p = m.Parent
    local cr = workspace:FindFirstChild("CurrentRooms")
    if p == workspace or (cr and p and p.Parent == cr) then
        loggedNames[n] = true
        print("[open2] new model: " .. n .. "   (parent: " .. p.Name .. ")")
        notify("New model: " .. n, "log_" .. n)
    end
end

-- lists real model names so you can fill MONSTERS / ITEMS with exact names
local function dumpNames()
    local cr = workspace:FindFirstChild("CurrentRooms")
    local seenMon, rootN, roomN, promptN = {}, {}, {}, {}
    local function bump(t, k) t[k] = (t[k] or 0) + 1 end
    local count = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") then
            if not Players:GetPlayerFromCharacter(d) then
                local nm = d.Name
                local lower = string.lower(nm)
                if MONSTERS[lower] and not EXCLUDE[lower] then
                    bump(seenMon, nm)
                elseif not (MONSTERS[lower] or ITEMS[nm] or SKIP_MODELS[nm]) then
                    local p = d.Parent
                    if p == workspace then
                        bump(rootN, nm)
                    elseif cr and p and p.Parent == cr then
                        bump(roomN, nm)
                    end
                end
            end
        elseif d:IsA("ProximityPrompt") then
            local m = d:FindFirstAncestorOfClass("Model")
            if m and not (MONSTERS[string.lower(m.Name)] or ITEMS[m.Name] or SKIP_MODELS[m.Name]) then
                bump(promptN, m.Name)
            end
        end
        count = count + 1
        if count % 600 == 0 then task.wait() end
    end
    local out = { "== open2 name dump ==" }
    local function section(title, t)
        local names = {}
        for k in pairs(t) do names[#names + 1] = k end
        table.sort(names)
        out[#out + 1] = ""
        out[#out + 1] = title .. " (" .. #names .. ")"
        for i = 1, math.min(#names, 120) do
            out[#out + 1] = "  " .. names[i] .. "  x" .. t[names[i]]
        end
    end
    section("[matched monsters present now]", seenMon)
    section("[unmatched models at workspace root - possible monsters]", rootN)
    section("[unmatched models directly inside rooms - possible monsters]", roomN)
    section("[unmatched models with a prompt - possible items]", promptN)
    local text = table.concat(out, "\n")
    print(text)
    if setclipboard then pcall(setclipboard, text) end
    notify("Dump done: F9 console" .. (setclipboard and " + clipboard" or ""), "dump")
end

local function handle(inst)
    if inst:IsA("Model") then
        local n = inst.Name
        if S.LogNew then logNew(inst) end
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
        if it and isFloor2() and inCurrentRooms(inst) then addEntry(inst, "item", it) end
    elseif inst:IsA("ProximityPrompt") then
        setPrompt(inst)
        if S.AutoItems then tryPromptItem(inst) end
        tryPromptHide(inst)
    elseif S.Gamma or S.Flash then
        syncInst(inst)
    end
end

connect(workspace.DescendantAdded, handle)

local function watchRooms(cr)
    connect(cr.ChildAdded, function(room) trackDoor(room) end)
    connect(cr.ChildRemoved, function(room) removeDoor(room) end)
    for _, r in ipairs(cr:GetChildren()) do trackDoor(r) end
end

do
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
end

local function fullSweep()
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        handle(d)
        n = n + 1
        if n % 500 == 0 then task.wait() end
    end
end
task.spawn(fullSweep)

local a1, a2, a3 = 0, 0, 0
local wasF2 = false

connect(RunService.Heartbeat, function(dt)
    a1, a2, a3 = a1 + dt, a2 + dt, a3 + dt
    local cam = workspace.CurrentCamera

    if a1 >= 0.1 then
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
                if pos and e.label and e.bb.Enabled then
                    e.dist = (part.Position - pos).Magnitude
                    local d = math.floor(e.dist)
                    if d ~= e.lastD or e.lastShow ~= S.Dist then
                        e.lastD = d
                        e.lastShow = S.Dist
                        e.label.Text = S.Dist and (e.name .. "  [" .. d .. "m]") or e.name
                    end
                elseif pos then
                    e.dist = (part.Position - pos).Magnitude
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
        refreshF2()
        if curF2 ~= wasF2 then
            wasF2 = curF2
            task.spawn(refreshWorld)
        elseif (S.Gamma and curF2) or S.Flash then
            applyLighting()
        end
    end
end)

local layer = Instance.new("Frame")
layer.Name = "Layer"
layer.Size = UDim2.fromScale(1, 1)
layer.BackgroundTransparency = 1
layer.ZIndex = 0
layer.Parent = gui

local DIR_RANGE = 150

local function applyEspScale()
    for lb, base in pairs(espLabels) do
        pcall(function() lb.TextSize = math.floor(base * S.EspScale + 0.5) end)
    end
end

local function makeLine()
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.BackgroundColor3 = WHITE
    f.BackgroundTransparency = 0.3
    f.BorderSizePixel = 0
    f.Visible = false
    f.Parent = layer
    return f
end

local function makeArrow()
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.fromOffset(140, 44)
    f.BackgroundTransparency = 1
    f.Visible = false
    f.Parent = layer

    local a = Instance.new("TextLabel")
    a.AnchorPoint = Vector2.new(0.5, 0)
    a.Position = UDim2.new(0.5, 0, 0, 0)
    a.Size = UDim2.fromOffset(24, 24)
    a.BackgroundTransparency = 1
    a.Font = Enum.Font.GothamBold
    a.Text = "^"
    a.TextColor3 = WHITE
    a.TextSize = 26
    a.Parent = f

    local t = Instance.new("TextLabel")
    t.Position = UDim2.fromOffset(0, 24)
    t.Size = UDim2.new(1, 0, 0, 18)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.Nunito
    t.TextColor3 = WHITE
    t.TextStrokeTransparency = 0.35
    t.TextSize = 14
    t.Parent = f
    return f, a, t
end

-- tracers: line from bottom-center to each monster on screen
-- danger direction: arrow + name at the screen edge for monsters that are NOT on screen (left / right / behind)
local function updateOverlay()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local doT, doD = S.Tracers, S.Direction
    local vs = cam.ViewportSize
    local camPos = cam.CFrame.Position
    for _, e in pairs(tracked) do
        if e.kind == "mon" then
            local part = e.part
            if (doT or doD) and part and e.hl and part.Parent then
                local pos = part.Position
                local vp, onScreen = cam:WorldToViewportPoint(pos)
                if doT and onScreen then
                    local line = e.line
                    if not line then
                        line = makeLine()
                        e.line = line
                    end
                    local ox, oy = vs.X / 2, vs.Y
                    local dx, dy = vp.X - ox, vp.Y - oy
                    line.Position = UDim2.fromOffset(ox + dx / 2, oy + dy / 2)
                    line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2)
                    line.Rotation = math.deg(math.atan2(dy, dx))
                    line.Visible = true
                elseif e.line then
                    e.line.Visible = false
                end
                local dist = (pos - camPos).Magnitude
                if doD and not onScreen and dist <= DIR_RANGE then
                    if not e.arrow then
                        e.arrow, e.arrowA, e.arrowT = makeArrow()
                    end
                    local rel = cam.CFrame:PointToObjectSpace(pos)
                    local ang = math.atan2(rel.X, -rel.Z)
                    local rx = math.max(60, vs.X / 2 - 80)
                    local ry = math.max(60, vs.Y / 2 - 80)
                    e.arrow.Position = UDim2.fromOffset(vs.X / 2 + math.sin(ang) * rx, vs.Y / 2 - math.cos(ang) * ry)
                    e.arrowA.Rotation = math.deg(ang)
                    local txt = e.name .. "  " .. math.floor(dist) .. "m"
                    if e.arrowText ~= txt then
                        e.arrowText = txt
                        e.arrowT.Text = txt
                    end
                    e.arrow.Visible = true
                elseif e.arrow then
                    e.arrow.Visible = false
                end
            else
                if e.line then e.line.Visible = false end
                if e.arrow then e.arrow.Visible = false end
            end
        end
    end
end

connect(RunService.RenderStepped, function()
    updateOverlay()
    for e in pairs(heads) do
        local p = e.part
        if p and e.head and p.Parent and e.offset then
            e.head.CFrame = p.CFrame * e.offset
        end
    end
end)

task.spawn(function()
    while running do
        task.wait(60)
        if not running then break end
        fullSweep()
    end
end)

local menu = Instance.new("Frame")
menu.AnchorPoint = Vector2.new(0, 0.5)
menu.Size = UDim2.fromOffset(270, 200)
menu.Position = UDim2.new(0, 30, 0.5, 0)
menu.BackgroundColor3 = BLACK
menu.BackgroundTransparency = 0.05
menu.BorderSizePixel = 0
menu.Visible = false
menu.Active = true
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 14)
local mst = Instance.new("UIStroke", menu)
mst.Color = Color3.fromRGB(70, 70, 70)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 52)
header.BackgroundTransparency = 1
header.Active = true
header.Parent = menu

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Nunito
title.Text = "open2"
title.TextColor3 = WHITE
title.TextSize = 20
title.Parent = header

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, 0, 0, 14)
sub.Position = UDim2.fromOffset(0, 30)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Nunito
sub.Text = "R: toggle menu  |  drag here to move"
sub.TextColor3 = GREY
sub.TextSize = 11
sub.Parent = header

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(10, 52)
list.Size = UDim2.new(1, -20, 1, -60)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.ScrollBarImageColor3 = GREY
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = menu

local lay = Instance.new("UIListLayout", list)
lay.Padding = UDim.new(0, 6)
lay.SortOrder = Enum.SortOrder.LayoutOrder

local rows = 0
local function resize()
    local cam = workspace.CurrentCamera
    local maxH = cam and (cam.ViewportSize.Y - 80) or 480
    menu.Size = UDim2.fromOffset(270, math.clamp(lay.AbsoluteContentSize.Y + 66, 120, math.max(160, maxH)))
end
connect(lay:GetPropertyChangedSignal("AbsoluteContentSize"), resize)

local function addSection(text)
    rows = rows + 1
    local l = Instance.new("TextLabel")
    l.LayoutOrder = rows
    l.Size = UDim2.new(1, -6, 0, 22)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Nunito
    l.Text = "  " .. string.upper(text)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = GREY
    l.TextSize = 12
    l.Parent = list
end

local function addToggle(text, key, onChange)
    rows = rows + 1
    local b = Instance.new("TextButton")
    b.LayoutOrder = rows
    b.Size = UDim2.new(1, -6, 0, 30)
    b.BackgroundColor3 = DARK
    b.AutoButtonColor = false
    b.Font = Enum.Font.Nunito
    b.Text = "  " .. text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextColor3 = WHITE
    b.TextSize = 15
    b.Parent = list
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)

    local pill = Instance.new("TextLabel")
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -6, 0.5, 0)
    pill.Size = UDim2.fromOffset(42, 20)
    pill.Font = Enum.Font.Nunito
    pill.TextSize = 12
    pill.Parent = b
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)

    local function refresh()
        if S[key] then
            pill.Text, pill.BackgroundColor3, pill.TextColor3 = "ON", WHITE, BLACK
        else
            pill.Text, pill.BackgroundColor3, pill.TextColor3 = "OFF", Color3.fromRGB(50, 50, 50), GREY
        end
    end
    refresh()

    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        refresh()
        if onChange then task.spawn(onChange, S[key]) end
        reconcile()
        saveConfig()
    end)
end

local function addCycle(text, key, values, onChange)
    rows = rows + 1
    local b = Instance.new("TextButton")
    b.LayoutOrder = rows
    b.Size = UDim2.new(1, -6, 0, 30)
    b.BackgroundColor3 = DARK
    b.AutoButtonColor = false
    b.Font = Enum.Font.Nunito
    b.Text = "  " .. text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextColor3 = WHITE
    b.TextSize = 15
    b.Parent = list
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)

    local pill = Instance.new("TextLabel")
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -6, 0.5, 0)
    pill.Size = UDim2.fromOffset(42, 20)
    pill.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    pill.TextColor3 = WHITE
    pill.Font = Enum.Font.Nunito
    pill.TextSize = 12
    pill.Text = tostring(S[key])
    pill.Parent = b
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)

    b.MouseButton1Click:Connect(function()
        local idx = 0
        for i, v in ipairs(values) do
            if v == S[key] then idx = i end
        end
        S[key] = values[idx % #values + 1]
        pill.Text = tostring(S[key])
        if onChange then task.spawn(onChange, S[key]) end
        saveConfig()
    end)
end

local function addButton(text, fn)
    rows = rows + 1
    local b = Instance.new("TextButton")
    b.LayoutOrder = rows
    b.Size = UDim2.new(1, -6, 0, 30)
    b.BackgroundColor3 = WHITE
    b.Font = Enum.Font.Nunito
    b.Text = text
    b.TextColor3 = BLACK
    b.TextSize = 15
    b.Parent = list
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    b.MouseButton1Click:Connect(function() task.spawn(fn) end)
end

addSection("Monsters")
addToggle("Monster ESP",       "MonESP")
addToggle("Monster Highlight", "MonHL")
addToggle("Spawn Alerts",      "Notify")
addToggle("Tracers",           "Tracers")
addToggle("Danger Direction",  "Direction")

addSection("Items")
addToggle("Item ESP",          "ItemESP")
addToggle("Item Highlight",    "ItemHL")
addToggle("Auto-detect Items", "AutoItems", function(on)
    if on then fullSweep() end
end)
addToggle("Anchor Highlight",  "Anchor")
addToggle("Hiding Spots",      "HideESP")

addSection("World")
addToggle("Door ESP",          "DoorESP", setDoorsVisible)
addToggle("Gamma (full light)", "Gamma", function() refreshWorld() end)
addToggle("Show Distance",     "Dist")
addCycle("ESP text size",     "EspScale", { 0.8, 1, 1.25, 1.5 }, applyEspScale)
addToggle("Floor 2 Only",      "Floor2Only")

addSection("Performance")
addToggle("Flash (lag fix)",   "Flash", function(on) setFlash(on) end)
addToggle("Reduce FPS jitter", "Jitter", function() applyJitter() end)
addCycle("FPS cap",            "FpsCap", FPS_STEPS, function()
    if S.Jitter then applyJitter() end
end)

addSection("Tools")
addToggle("Instant Interact",  "Instant", function(on) sweepPrompts(not on) end)
addToggle("Log new models",    "LogNew")
addButton("Dump names (F9 + clipboard)", dumpNames)
addButton("Rescan", function()
    fullSweep()
    notify("Rescan complete", "rescan")
end)
resize()

do
    local dragging, startPos, startIn
    connect(header.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startIn, startPos = true, i.Position, menu.Position
        end
    end)
    connect(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startIn
            menu.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function toggleMenu() menu.Visible = not menu.Visible end

connect(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.R then toggleMenu() end
end)

if not UserInputService.KeyboardEnabled then
    local rb = Instance.new("TextButton")
    rb.Size = UDim2.fromOffset(34, 34)
    rb.Position = UDim2.new(0, 10, 0.5, -17)
    rb.BackgroundColor3 = BLACK
    rb.BackgroundTransparency = 0.2
    rb.Text = "R"
    rb.TextColor3 = WHITE
    rb.Font = Enum.Font.Nunito
    rb.TextSize = 16
    rb.Parent = gui
    Instance.new("UICorner", rb).CornerRadius = UDim.new(1, 0)
    rb.MouseButton1Click:Connect(toggleMenu)
end

genv.open2_unload = function()
    running = false
    genv.open2_unload = nil
    S.Gamma, S.Flash, S.Jitter = false, false, false
    pcall(setAnimations, false)
    pcall(applyFlashMisc, false)
    pcall(applyJitter)
    pcall(restoreLighting)
    pcall(syncSaved)
    pcall(function() sweepPrompts(true) end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for m in pairs(tracked) do pcall(removeEntry, m) end
    for room in pairs(doors) do pcall(removeDoor, room) end
    pcall(function() holder:Destroy() end)
    pcall(function() gui:Destroy() end)
end

addButton("Unload", function() genv.open2_unload() end)
notify("open2 loaded - press R for menu", "loaded")
if S.Flash then task.spawn(setFlash, true) end
if S.Jitter then task.spawn(applyJitter) end
