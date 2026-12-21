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
local VirtualUser       = game:GetService("VirtualUser")
local StatsService      = game:GetService("Stats")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer

local K = {
    VERSION = "V4", BRIDGE_MIN = 141, BRIDGE_MAX = 150, MAX_ENTRY_NAME = 40,
    DOOR_OFFSET = 1, HEAD_SCALE = 1.25, CONFIG_FILE = "open2_config.json",
}
local X = { errors = {} }
X.log = function(msg)
    msg = tostring(msg)
    for _, e in ipairs(X.errors) do if e == msg then return end end
    X.errors[#X.errors + 1] = msg
    if #X.errors > 30 then table.remove(X.errors, 1) end
end
local C = {
    BG = Color3.fromRGB(14, 14, 18), SIDE = Color3.fromRGB(30, 30, 37),
    ROW = Color3.fromRGB(40, 40, 48), HOVER = Color3.fromRGB(62, 62, 74),
    LINE = Color3.fromRGB(32, 32, 32), SEL = Color3.fromRGB(26, 26, 26),
    OFF = Color3.fromRGB(46, 46, 46),
}
local W = {}
for _, n in ipairs({ "savedLights", "savedFx", "flashFx", "flashShadow", "flashObjs", "flashHL", "flashDecal", "savedPrompts", "promptReg", "autoBusy", "autoTried", "reachOrig", "origSpeeds", "noclipParts" }) do
    W[n] = setmetatable({}, { __mode = "k" })
end


local D = {}

D.EXACT = {
    rushmoving = "Rush", ambushmoving = "Ambush", seekmoving = "Seek",
    seekmovingnewclone = "Seek", rustmoving = "Rust", eyes = "Eyes",
    figurerig = "Figure", figureragdoll = "Figure", giggleceiling = "Giggle",
    gloombat = "Gloombat", gloombatswarm = "Gloombat Swarm",
    grumblerig = "Grumble", a60 = "A-60", a120 = "A-120",
}

D.BASE = {
    rush = "Rush", ambush = "Ambush", seek = "Seek", rust = "Rust",
    figure = "Figure", grumble = "Grumble", giggle = "Giggle",
    giggles = "Giggle", gloombat = "Gloombat", eyes = "Eyes",
    dread = "Dread", halt = "Halt", dupe = "Dupe", snare = "Snare",
    jeff = "Jeff", queen = "Queen Grumble", a60 = "A-60", a120 = "A-120",
}

D.EXCLUDE = {
    seekdem = true, seekdam = true, damseek = true,
    figurepipe = true, pipefigure = true, figuepipe = true,
    screech = true, timothy = true, spider = true, hide = true, louie = true,
}

D.DECOR = {
    "pipe","vent","duct","door","prop","decor","statue","painting","poster",
    "sign","machine","generator","wire","cable","button","lever","switch",
    "panel","monitor","screen","window","frame","column","pillar","ladder",
    "rail","fence","gate","crate","barrel","shelf","cabinet","table","chair",
    "lamp","plant","tree","rock",
}

D.ITEMS = {
    lockpicks = "Lockpicks", lockpick = "Lockpicks", flashlight = "Flashlight",
    lighter = "Lighter", vitamins = "Vitamins", bandage = "Bandage",
    bandagepack = "Bandage Pack", bandagepacks = "Bandage Pack",
    battery = "Battery", batterypack = "Battery Pack", batterypacks = "Battery Pack",
    candle = "Candle", moonlightcandle = "Moonlight Candle",
    starlightjug = "Starlight Jug", crucifix = "Crucifix",
    skeletonkey = "Skeleton Key", smoothie = "Smoothie", shakelight = "Shakelight",
    straplight = "Straplight", bulklight = "Bulklight", spotlight = "Spotlight",
    glowstick = "Glowstick", shears = "Shears", alarmclock = "Alarm Clock",
    compass = "Compass", lantern = "Lantern", flashbang = "Flashbang",
    livehintbook = "Hint Book", holyhandgrenade = "Holy Grenade",
    fuse = "Fuse", fuseobtain = "Fuse", generatorfuse = "Fuse",
    electricalroomkey = "Electrical Room Key", keyobtain = "Key", donut = "Donut",
}

D.ITEM_BLACKLIST = {
    gold = true, goldpile = true, coin = true, coins = true, evildollar = true,
}

D.ANCHORS = { MinesAnchor = "Anchor", Anchor = "Anchor" }

D.HIDE_NAMES = {
    Wardrobe = true, Locker = true, Closet = true, Bed = true, DoubleBed = true,
    Toolshed = true, Dumpster = true, Rooms_Locker = true,
    Rooms_Locker_Fridge = true, Backdoor_Wardrobe = true,
}

D.PICK = {
    ["collect"] = true, ["pick up"] = true, ["take"] = true,
    ["grab"] = true, ["loot"] = true,
}

D.OPEN = { ["open"] = true, ["search"] = true }

D.OBJ_ACTIONS = {
    ["activate"] = true, ["pull"] = true, ["push"] = true, ["insert"] = true,
    ["place"] = true, ["use"] = true, ["turn"] = true, ["press"] = true,
    ["start"] = true, ["interact"] = true,
}

D.ITEM_BLOCK = {
    hide = true, activate = true, pull = true, push = true, insert = true,
    place = true, enter = true, leave = true, exit = true, use = true,
    unlock = true, talk = true, buy = true, trade = true, sit = true,
    ride = true, turn = true, press = true, start = true, interact = true,
    open = true, search = true,
}

D.OBJ_WORDS = {
    ["generator"] = "Generator", ["terminal"] = "Terminal",
    ["fuse box"] = "Fuse Box", ["lever"] = "Lever", ["valve"] = "Valve",
}

D.CONTAINER_WORDS = {
    "toolbox", "drawer", "chest", "crate", "box", "cabinet", "dresser",
    "nightstand", "desk",
}

D.OPEN_BLOCK_WORDS = { "door", "elevator", "gate", "exit", "lift" }
D.SKIP_MODELS = { Assets = true, Door = true }

D.GENERIC = {
    handle = true, hitbox = true, part = true, meshpart = true, model = true,
    item = true, pickup = true, moduleprompt = true, prompt = true, main = true,
    base = true, union = true,
}

D.PALETTE = {
    White = Color3.fromRGB(255, 255, 255), Red = Color3.fromRGB(255, 90, 90),
    Green = Color3.fromRGB(110, 255, 140), Blue = Color3.fromRGB(100, 160, 255),
    Yellow = Color3.fromRGB(255, 232, 120), Cyan = Color3.fromRGB(100, 235, 255),
    Magenta = Color3.fromRGB(255, 120, 230), Orange = Color3.fromRGB(255, 165, 80),
}
D.PALETTE_ORDER = { "White", "Red", "Green", "Blue", "Yellow", "Cyan", "Magenta", "Orange" }

local function sortedValues(...)
    local seen, out = {}, {}
    for _, t in ipairs({ ... }) do
        for _, v in pairs(t) do
            if not seen[v] then
                seen[v] = true
                out[#out + 1] = v
            end
        end
    end
    table.sort(out)
    return out
end

D.MON_LABELS = sortedValues(D.EXACT, D.BASE)
D.ITEM_LABELS = sortedValues(D.ITEMS)
D.CONT_LABELS = { "Cabinet", "Chest", "Crate", "Desk", "Drawer", "Dresser", "Nightstand", "Toolbox" }
D.HIDE_LABELS = { "Bed", "Closet", "Dumpster", "Locker", "Toolshed", "Wardrobe" }

local S = {
    Style = "Auto",
    Rev = 4,
    IslandKey = "H",
    Shader = false,
    ShPreset = "Realistic",
    ShBloom = 40,
    ShSoft = 20,
    ShReflect = 100,
    ShSat = 8,
    ShContrast = 15,
    ShExposure = 0,
    ShRays = 25,
    ShHaze = 25,
    StatX = -1,
    StatY = 14,
    MonESP = true,
    MonHL = true,
    Tracers = false,
    Dist = true,
    DoorESP = true,
    ItemESP = true,
    ItemHL = true,
    ItemScan = true,
    ContESP = true,
    ContHL = true,
    HideESP = true,
    HideHL = true,
    ObjESP = true,
    ObjHL = true,
    Anchor = true,
    NearRooms = true,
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
    ReachOn = false,
    ReachMult = 2,
    AutoCollect = false,
    AutoItems = true,
    AutoConts = true,
    AutoGold = true,
    AutoLook = false,
    AutoRange = 30,
    SpeedOn = false,
    SpeedValue = 16,
    Noclip = false,
    Freecam = false,
    FreecamSpeed = 60,
    FovOn = false,
    FovValue = 90,
    Bridge = false,
    Time = false,
    Stats = true,
    AntiAFK = true,
    TextSize = 17,
    ColMon = "White",
    ColItem = "White",
    ColCont = "White",
    ColHide = "White",
    ColObj = "White",
    Blur = true,
    Anim = true,
    DeviceMode = "Auto",
    WinW = 760,
    WinH = 430,
    MenuKey = "T",
    SoundAlert = true,
    RoomCounter = false,
    GoToRoom = 1,
    SkipAmount = 5,
    KeyNoclip = "",
    KeySpeed = "",
    KeyFreecam = "",
    KeyGamma = "",
    BridgeMode = "Follow",
    BridgeShow = false,
    Cfg = {},
}

local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local r = {}
    for k, v in pairs(t) do r[k] = deepCopy(v) end
    return r
end

local DEFAULTS = deepCopy(S)
local TRANSIENT = { "Freecam", "Noclip", "SpeedOn", "AutoCollect", "FovOn", "ReachOn" }

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local GREY = Color3.fromRGB(150, 150, 150)

local fsOk = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

local function loadConfig()
    if not fsOk then return false end
    local ok, data = pcall(function()
        if isfile(K.CONFIG_FILE) then
            return HttpService:JSONDecode(readfile(K.CONFIG_FILE))
        end
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end
        end
        if type(S.Cfg) ~= "table" then S.Cfg = {} end
        local kok, kc = pcall(function() return Enum.KeyCode[S.MenuKey] end)
        if not (kok and kc) then S.MenuKey = "T" end
        for _, k in ipairs({ "ColMon", "ColItem", "ColCont", "ColHide", "ColObj" }) do
            if not D.PALETTE[S[k]] then S[k] = "White" end
        end
        if S.Style ~= "Auto" and S.Style ~= "Chams" and S.Style ~= "Highlight" and S.Style ~= "Outline" then S.Style = "Auto" end
        if S.BridgeMode ~= "Scan" and S.BridgeMode ~= "Link" and S.BridgeMode ~= "Follow" then S.BridgeMode = "Follow" end
        if data.Rev ~= 4 then
            S.Style, S.Gamma, S.Stats, S.RoomCounter, S.BridgeMode = "Auto", true, true, false, "Follow"
        end
        for _, k in ipairs({ "KeyNoclip", "KeySpeed", "KeyFreecam", "KeyGamma" }) do
            if S[k] == S.IslandKey or S[k] == S.MenuKey then S[k] = "" end
        end
        for _, k in ipairs({ "KeyNoclip", "KeySpeed", "KeyFreecam", "KeyGamma" }) do
            if S[k] ~= "" then
                local ok2, kc2 = pcall(function() return Enum.KeyCode[S[k]] end)
                if not (ok2 and kc2) then S[k] = "" end
            end
        end
        if S.DeviceMode ~= "Auto" and S.DeviceMode ~= "PC" and S.DeviceMode ~= "Mobile" then S.DeviceMode = "Auto" end
        for _, k in ipairs(TRANSIENT) do S[k] = DEFAULTS[k] end
        return true
    end
    return false
end

local function saveConfig()
    if not fsOk then return false end
    local ok = pcall(function()
        writefile(K.CONFIG_FILE, HttpService:JSONEncode(S))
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

local MOBILE = false
local deviceName = "PC"
local HEAVY = { Tracers = true, Freecam = true, Blur = true }

local function detectDevice()
    local touch = UserInputService.TouchEnabled
    local kb = UserInputService.KeyboardEnabled
    if S.DeviceMode == "Mobile" then
        MOBILE = true
    elseif S.DeviceMode == "PC" then
        MOBILE = false
    else
        local found
        pcall(function()
            local p = UserInputService:GetPlatform()
            if p == Enum.Platform.Android or p == Enum.Platform.IOS then found = true
            elseif p == Enum.Platform.Windows or p == Enum.Platform.OSX then found = false end
        end)
        if found == nil then
            pcall(function()
                local p = UserInputService.PreferredInput
                if p == Enum.PreferredInput.Touch then found = true
                elseif p == Enum.PreferredInput.KeyboardAndMouse then found = false end
            end)
        end
        if found == nil then found = touch and not (kb and UserInputService.MouseEnabled) end
        MOBILE = found
    end
    deviceName = MOBILE and "Mobile" or "PC"
end
detectDevice()

local function allowed(key)
    return not (MOBILE and HEAVY[key])
end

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

local hlHolder = Instance.new("Folder")
hlHolder.Name = "open2_hl"
hlHolder.Parent = workspace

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
    if m:IsA("BasePart") then return m end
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
    for i = 1, #D.DECOR do
        if string.find(rest, D.DECOR[i], 1, true) then return true end
    end
    return false
end

local classifyCache = {}
local function classify(name)
    local c = classifyCache[name]
    if c ~= nil then return c or nil end
    local res = false
    local lower = string.lower(name)
    if not D.EXCLUDE[lower] then
        res = D.EXACT[lower] or false
        if not res then
            local word = name:match("^%u[%l%d]*")
            if word then
                local d = D.BASE[string.lower(word)]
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

local normCache = {}
local function norm(name)
    local c = normCache[name]
    if c then return c end
    c = (string.lower(name):gsub("[^%a]", ""))
    normCache[name] = c
    return c
end

local function blacklisted(name)
    return D.ITEM_BLACKLIST[norm(name)] == true or isCoin(name)
end

local function chunkSize()
    return (S.Flash or MOBILE) and 250 or 500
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
    local card = n.frame:FindFirstChildOfClass("CanvasGroup")
    local t = TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
        { Position = UDim2.new(-1.1, 0, 0, 0), GroupTransparency = 1 })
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
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 52)
    f.BackgroundTransparency = 1
    f.LayoutOrder = noteOrder
    f.Parent = feed
    local card = Instance.new("CanvasGroup")
    card.Size = UDim2.fromScale(1, 1)
    card.Position = UDim2.new(-1.1, 0, 0, 0)
    card.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    card.BackgroundTransparency = 0.18
    card.BorderSizePixel = 0
    card.GroupTransparency = 1
    card.Parent = f
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)
    local st = Instance.new("UIStroke", card)
    st.Color = WHITE
    st.Transparency = 0.75

    local head = Instance.new("TextLabel")
    head.BackgroundTransparency = 1
    head.Position = UDim2.fromOffset(16, 7)
    head.Size = UDim2.new(1, -24, 0, 13)
    head.Font = Enum.Font.GothamBold
    head.TextSize = 11
    head.TextColor3 = WHITE
    head.TextTransparency = 0.45
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.Text = "OPEN2  •  now"
    head.Parent = card

    local lb = Instance.new("TextLabel")
    lb.BackgroundTransparency = 1
    lb.Position = UDim2.fromOffset(16, 23)
    lb.Size = UDim2.new(1, -24, 0, 22)
    lb.Font = Enum.Font.GothamMedium
    lb.TextSize = 15
    lb.TextColor3 = WHITE
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.TextTruncate = Enum.TextTruncate.AtEnd
    lb.Text = msg
    lb.Parent = card

    TweenService:Create(card, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        { Position = UDim2.new(), GroupTransparency = 0 }):Play()
    if X.islandAlert and msg:find("spawned", 1, true) then X.islandAlert(msg) end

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
        X.log(tag .. ": " .. tostring(err))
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
local labelHook

local tracerFolder = Instance.new("Folder")
tracerFolder.Name = "Tracers"
tracerFolder.Parent = gui

local curRoom = nil

local function readCurrentRoom()
    local ok, v = pcall(function() return ReplicatedStorage.GameData.LatestRoom.Value end)
    if ok and type(v) == "number" then return v end
    return nil
end

local function roomNumberOf(inst)
    local cr = workspace:FindFirstChild("CurrentRooms")
    if not cr then return nil end
    local cur = inst
    while cur and cur.Parent do
        if cur.Parent == cr then return tonumber(cur.Name) end
        cur = cur.Parent
    end
    return nil
end

local function inWindow(inst)
    if not S.NearRooms or not curRoom then return true end
    local n = roomNumberOf(inst)
    if not n then return true end
    return math.abs(n - curRoom) <= 1
end

local DEFCFG = { e = true, h = true, a = true, t = true }

local function cfgGet(kind, label, field)
    local c = S.Cfg[kind]
    local t = c and c[label]
    if t and t[field] ~= nil then return t[field] end
    return DEFCFG[field]
end

local function cfgSet(kind, label, field, val)
    local c = S.Cfg[kind]
    if not c then
        c = {}
        S.Cfg[kind] = c
    end
    local t = c[label]
    if not t then
        t = {}
        c[label] = t
    end
    t[field] = val
end

local COLKEY = {
    mon = "ColMon", item = "ColItem", container = "ColCont", hide = "ColHide",
    object = "ColObj", hazard = "ColObj", anchor = "ColObj",
}

local function colorOf(kind)
    return D.PALETTE[S[COLKEY[kind]]] or WHITE
end

local function effStyle()
    local st = S.Style
    if st == "Auto" then return "Chams" end
    return st
end

local function visualCap()
    if effStyle() == "Highlight" then return MOBILE and 12 or 30 end
    return MOBILE and 30 or 120
end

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
    if kind == "mon" or kind == "anchor" then return S.TextSize end
    return S.TextSize - 3
end

local function applyTextSize()
    for _, e in pairs(tracked) do
        if e.label then e.label.TextSize = labelSize(e.kind) end
    end
    for _, d in pairs(doors) do
        d.label.TextSize = S.TextSize - 2
    end
end

local PRIO = { mon = 0, anchor = 1, hazard = 1, object = 2, item = 2, container = 3, hide = 4 }
local FILLS = { mon = 0.3, anchor = 0.35, hazard = 0.4, object = 0.45, item = 0.5, container = 0.55, hide = 0.6 }

local function destroyVisuals(e)
    if e.hl then
        e.hl:Destroy()
        e.hl = nil
    end
    if e.chams then
        for _, a in ipairs(e.chams) do a:Destroy() end
        e.chams = nil
    end
    if e.sb then
        e.sb:Destroy()
        e.sb = nil
    end
    e.style = nil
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
    destroyVisuals(e)
    destroyHead(e)
    if e.bb then e.bb:Destroy() end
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

local function chamParts(t)
    local out = {}
    if t:IsA("BasePart") then
        out[1] = t
        return out
    end
    for _, d in ipairs(t:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency < 0.9 and d.Size.Magnitude > 0.3 then
            out[#out + 1] = d
        end
    end
    return out
end

local function styleAdornment(a, color, transparency)
    a.AlwaysOnTop = true
    a.ZIndex = 5
    a.Transparency = transparency
    a.Color3 = color
    a.Visible = true
    a.Parent = hlHolder
end

local function buildChams(e)
    local list = {}
    local color = colorOf(e.kind)
    local fill = FILLS[e.kind]
    local t = e.target
    local parts = {}
    if e.head and t == e.head then
        local a = Instance.new("SphereHandleAdornment")
        a.Adornee = e.head
        a.Radius = 1.3 * K.HEAD_SCALE
        styleAdornment(a, color, 0.2)
        list[1] = a
    else
        parts = chamParts(t)
        if #parts > 40 and e.part and t:IsA("Model") then
            local ok, cf, size = pcall(function()
                local c, s = t:GetBoundingBox()
                return c, s
            end)
            if ok then
                local a = Instance.new("BoxHandleAdornment")
                a.Adornee = e.part
                a.Size = size
                a.CFrame = e.part.CFrame:ToObjectSpace(cf)
                styleAdornment(a, color, fill)
                list[1] = a
            end
        else
            for _, p in ipairs(parts) do
                local a = Instance.new("BoxHandleAdornment")
                a.Adornee = p
                a.Size = p.Size
                styleAdornment(a, color, fill)
                list[#list + 1] = a
            end
        end
    end
    e.chams = (#list > 0) and list or nil
    e.chamCount = #parts
end

local function buildHighlight(e)
    local color = colorOf(e.kind)
    local hl = Instance.new("Highlight")
    hl.Name = "open2_hl"
    hl.Adornee = e.target
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = (e.head and e.target == e.head) and 0 or FILLS[e.kind]
    hl.OutlineTransparency = 0
    hl.Parent = hlHolder
    e.hl = hl
end

local function buildOutline(e)
    local sb = Instance.new("SelectionBox")
    sb.Adornee = e.target
    sb.Color3 = colorOf(e.kind)
    sb.LineThickness = 0.04
    sb.SurfaceTransparency = 1
    sb.Parent = hlHolder
    e.sb = sb
end

local function setShown(e, show, over)
    local style = e.slot and "Highlight" or (over and "Chams") or effStyle()
    if e.style ~= style then
        destroyVisuals(e)
        e.style = style
    end
    if not show then
        if e.hl then e.hl:Destroy(); e.hl = nil end
        if e.chams then
            for _, a in ipairs(e.chams) do a.Visible = false end
        end
        if e.sb then e.sb.Visible = false end
        return
    end
    if style == "Highlight" then
        if not e.hl then buildHighlight(e) end
        e.hl.Enabled = true
    elseif style == "Chams" then
        if not e.chams then buildChams(e) end
        for _, a in ipairs(e.chams or {}) do a.Visible = true end
    else
        if not e.sb then buildOutline(e) end
        e.sb.Visible = true
    end
end

local function wantFlags(e)
    local k, n = e.kind, e.name
    if k == "mon" then
        return S.MonHL and cfgGet("mon", n, "h"), S.MonESP and cfgGet("mon", n, "e")
    elseif k == "item" then
        return S.ItemHL and cfgGet("item", n, "h"), S.ItemESP and cfgGet("item", n, "e")
    elseif k == "container" then
        return S.ContHL and cfgGet("container", n, "h"), S.ContESP and cfgGet("container", n, "e")
    elseif k == "hide" then
        return S.HideHL and cfgGet("hide", n, "h"), S.HideESP and cfgGet("hide", n, "e")
    elseif k == "anchor" then
        return S.Anchor, S.Anchor
    end
    return S.ObjHL and cfgGet("object", n, "h"), S.ObjESP and cfgGet("object", n, "e")
end

reconcile = function()
    local list = {}
    for _, e in pairs(tracked) do
        e.want = false
        e.over = false
        e.slot = false
        if e.bb then
            local hlWant, espWant = wantFlags(e)
            e.bb.Enabled = espWant and true or false
            e.label.TextColor3 = colorOf(e.kind)
            e.want = hlWant and true or false
            if e.want then list[#list + 1] = e end
        end
    end
    local cap = visualCap()
    table.sort(list, function(a, b)
        if a.prio ~= b.prio then return a.prio < b.prio end
        return a.dist < b.dist
    end)
    for i = cap + 1, #list do list[i].over = true end
    if S.Style == "Auto" then
        local slots = math.max(4, (MOBILE and 16 or 30) - (X.gameHL or 0))
        for i = 1, math.min(slots, #list) do list[i].slot = true end
    end
    for _, e in pairs(tracked) do
        if e.bb then setShown(e, e.want, e.over) end
    end
end

function X.validate()
    local dirty = false
    X.tick = (X.tick or 0) + 1
    for _, e in pairs(tracked) do
        if X.tick % 6 == 0 and e.chams and e.target ~= e.head and #chamParts(e.target) ~= e.chamCount then
            destroyVisuals(e)
            dirty = true
        end
        if e.hl and not e.hl.Parent then
            e.hl = nil
            dirty = true
        end
        if e.sb and not e.sb.Parent then
            e.sb = nil
            dirty = true
        end
        if e.chams then
            for _, a in ipairs(e.chams) do
                if not a.Parent then
                    for _, b in ipairs(e.chams) do pcall(function() b:Destroy() end) end
                    e.chams = nil
                    dirty = true
                    break
                end
            end
        end
    end
    if dirty then reconcile() end
end

local function retarget(e, t)
    e.target = t
    destroyVisuals(e)
end

local function recolorAll()
    for _, e in pairs(tracked) do
        destroyVisuals(e)
        if e.head then e.head.Color = colorOf(e.kind) end
    end
    reconcile()
end

local function updateHead(m, e)
    if e.kind ~= "mon" or not e.part or not e.bb then return end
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
            h.Color = colorOf("mon")
            h.Size = Vector3.new(2, 1, 1)
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.Head
            mesh.Scale = Vector3.new(K.HEAD_SCALE, K.HEAD_SCALE, K.HEAD_SCALE)
            mesh.Parent = h
            h.CFrame = e.part.CFrame * e.offset
            h.Parent = hlHolder
            e.head = h
            heads[e] = true
        end
        if e.target ~= e.head then retarget(e, e.head) end
    else
        if e.head then destroyHead(e) end
        if e.target ~= m then retarget(e, m) end
        if e.style == "Chams" and e.chams and #chamParts(m) ~= e.chamCount then
            destroyVisuals(e)
        end
    end
end

local function addEntry(m, kind, display)
    if tracked[m] or hasEntityAncestor(m) then return end
    if not inWindow(m) then return end
    if m:IsA("Model") and Players:GetPlayerFromCharacter(m) then return end
    if #display > K.MAX_ENTRY_NAME then display = display:sub(1, K.MAX_ENTRY_NAME) end
    local e = { kind = kind, name = display, prio = PRIO[kind], dist = 0, target = m }
    tracked[m] = e
    if labelHook then pcall(labelHook, kind, display) end

    local function build(anchor)
        if not tracked[m] then return end
        e.part = anchor
        e.bb, e.label = makeBillboard(anchor, display, labelSize(kind))
        e.conn = m.AncestryChanged:Connect(function()
            if not m:IsDescendantOf(workspace) then removeEntry(m) end
        end)
        if kind == "mon" then updateHead(m, e) end
        reconcile()
        if kind == "mon" and cfgGet("mon", display, "a") then
            local msg = display .. " spawned"
            if S.AlertInfo then msg = msg .. " - " .. describe(anchor) end
            notify(msg, display)
            X.playAlertSound()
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
                if tracked[m] and not e.bb then tracked[m] = nil end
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
    if not inWindow(room) then return end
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
        local bb, lb = makeBillboard(anchor, "Door " .. (num or (n + K.DOOR_OFFSET)), S.TextSize - 2)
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

local origL, origF, origQuality, flashSky, flashClouds

local function lightsOff()
    return (S.Gamma and isFloor2()) or (S.Flash and S.FlLights)
end

local function killLight(v)
    if W.savedLights[v] == nil and (v:IsA("Light") or v:IsA("Fire")) then
        W.savedLights[v] = v.Enabled
        pcall(function() v.Enabled = false end)
    end
end

local function restoreLights()
    for v, en in pairs(W.savedLights) do
        if v.Parent then pcall(function() v.Enabled = en end) end
        W.savedLights[v] = nil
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
            if W.savedFx[v] == nil then W.savedFx[v] = { d = v.Density, h = v.Haze } end
            v.Density = 0.05
            v.Haze = 0
        elseif v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect")
            or v:IsA("ColorCorrectionEffect") or v:IsA("DepthOfFieldEffect") then
            if W.savedFx[v] == nil then W.savedFx[v] = { e = v.Enabled } end
            v.Enabled = false
        end
    end
end

local function restoreGamma()
    if origL then
        for k, v in pairs(origL) do pcall(function() Lighting[k] = v end) end
        origL = nil
    end
    for v, s in pairs(W.savedFx) do
        if v.Parent then
            pcall(function()
                if s.d then v.Density = s.d; v.Haze = s.h end
                if s.e ~= nil then v.Enabled = s.e end
            end)
        end
        W.savedFx[v] = nil
    end
end

local function setGamma(on)
    if on and S.Shader and X.shader then X.shader(false) end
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
        if S.FlShadows and inst.CastShadow and W.flashShadow[inst] == nil then
            W.flashShadow[inst] = true
            inst.CastShadow = false
        end
    elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
        if S.FlParticles and W.flashObjs[inst] == nil then
            W.flashObjs[inst] = inst.Enabled
            inst.Enabled = false
        end
    elseif inst:IsA("Highlight") then
        if S.FlGameHL and W.flashHL[inst] == nil and inst.Parent ~= hlHolder then
            W.flashHL[inst] = inst.Enabled
            inst.Enabled = false
        end
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        if S.FlDecals and W.flashDecal[inst] == nil then
            W.flashDecal[inst] = inst.Transparency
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
                if W.flashFx[v] == nil then W.flashFx[v] = { d = v.Density, h = v.Haze } end
                v.Density = 0
                v.Haze = 0
            end
        elseif v:IsA("BloomEffect") or v:IsA("SunRaysEffect") or v:IsA("BlurEffect")
            or v:IsA("ColorCorrectionEffect") or v:IsA("DepthOfFieldEffect") then
            if S.FlEffects then
                if W.flashFx[v] == nil then W.flashFx[v] = { e = v.Enabled } end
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
    for v, s in pairs(W.flashFx) do
        if v.Parent then
            pcall(function()
                if s.d then v.Density = s.d; v.Haze = s.h end
                if s.e ~= nil then v.Enabled = s.e end
            end)
        end
        W.flashFx[v] = nil
    end
    for p in pairs(W.flashShadow) do
        if p.Parent then pcall(function() p.CastShadow = true end) end
        W.flashShadow[p] = nil
    end
    for o, en in pairs(W.flashObjs) do
        if o.Parent then pcall(function() o.Enabled = en end) end
        W.flashObjs[o] = nil
    end
    for o, en in pairs(W.flashHL) do
        if o.Parent then pcall(function() o.Enabled = en end) end
        W.flashHL[o] = nil
    end
    for o, tr in pairs(W.flashDecal) do
        if o.Parent then pcall(function() o.Transparency = tr end) end
        W.flashDecal[o] = nil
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
        if W.savedPrompts[p] == nil then W.savedPrompts[p] = p.HoldDuration end
        p.HoldDuration = 0
    end
end

local function sweepPrompts(restore)
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            if restore then
                if W.savedPrompts[d] ~= nil then d.HoldDuration = W.savedPrompts[d]; W.savedPrompts[d] = nil end
            else
                setPrompt(d)
            end
        end
        n = n + 1
        if n % chunkSize() == 0 then task.wait() end
    end
end

local evalPrompt, promptScan, autoStep, setReach, reachPrompt, countParts
local probeFps = nil

do
    local function promptPos(p)
        local par = p.Parent
        if not par then return nil end
        if par:IsA("BasePart") then return par.Position end
        if par:IsA("Attachment") then return par.WorldPosition end
        if par:IsA("Model") then return par:GetPivot().Position end
        return nil
    end

    countParts = function(x, limit)
        local n = 0
        for _, d in ipairs(x:GetDescendants()) do
            if d:IsA("BasePart") then
                n = n + 1
                if n > limit then return n end
            end
        end
        return n
    end

    local function containerName(l)
        for _, w in ipairs(D.CONTAINER_WORDS) do
            if l:find(w, 1, true) then return true end
        end
        return false
    end

    local function blockedName(l)
        for _, w in ipairs(D.OPEN_BLOCK_WORDS) do
            if l:find(w, 1, true) then return true end
        end
        return false
    end

    local function isItemPrompt(p, a)
        if D.PICK[a] then return true end
        if p.Name == "ModulePrompt" and a ~= "" and not D.ITEM_BLOCK[a] then return true end
        return false
    end

    local function pickTarget(p, limit)
        local par = p.Parent
        if not par then return nil end
        local part = par
        if par:IsA("Attachment") then part = par.Parent end
        if not part then return nil end
        local m
        if part:IsA("Model") then
            m = part
        else
            m = part:FindFirstAncestorOfClass("Model")
        end
        local cr = workspace:FindFirstChild("CurrentRooms")
        if m and m ~= cr and m.Parent ~= cr and not D.SKIP_MODELS[m.Name] then
            local l = string.lower(m.Name)
            if not l:find("door", 1, true) and not containerName(l) and countParts(m, limit) <= limit then
                return m
            end
        end
        if part:IsA("BasePart") then return part end
        return nil
    end

    local function labelFor(p, target)
        local ot = p.ObjectText
        if ot and ot ~= "" then return ot end
        for _, k in ipairs({ "PropType", "ItemName", "Pickup" }) do
            local v = target:GetAttribute(k)
            if type(v) == "string" and v ~= "" then return v end
        end
        local names = { target.Name }
        if target.Parent then names[2] = target.Parent.Name end
        for _, n in ipairs(names) do
            local key = norm(n)
            if D.ITEMS[key] then return D.ITEMS[key] end
            if key ~= "" and not D.GENERIC[key] then return humanize(n) end
        end
        return "Item"
    end

    local function known(target)
        return classify(target.Name) or D.ANCHORS[target.Name] or D.HIDE_NAMES[target.Name]
    end

    local function tryItem(p)
        if not isFloor2() or not inCurrentRooms(p) then return end
        local target = pickTarget(p, 40)
        if not target or tracked[target] or known(target) then return end
        local label = labelFor(p, target)
        if blacklisted(label) or blacklisted(target.Name) then return end
        addEntry(target, "item", label)
    end

    local function containerTarget(p)
        local cr = workspace:FindFirstChild("CurrentRooms")
        local m = p:FindFirstAncestorOfClass("Model")
        local depth = 0
        while m and m ~= cr and depth < 4 do
            if m.Parent == cr then return nil end
            local l = string.lower(m.Name)
            if blockedName(l) then return nil end
            if containerName(l) and countParts(m, 150) <= 150 then return m end
            local par = m.Parent
            m = par and par:FindFirstAncestorOfClass("Model")
            depth = depth + 1
        end
        return nil
    end

    local function tryContainer(p)
        if not p.Enabled or not inCurrentRooms(p) then return end
        local m = containerTarget(p)
        if not m or tracked[m] or known(m) then return end
        addEntry(m, "container", humanize(m.Name))
        local e = tracked[m]
        if e then e.prompt = p end
    end

    local function tryHide(p)
        if not inCurrentRooms(p) then return end
        local m = p:FindFirstAncestorOfClass("Model")
        if not m or tracked[m] or D.SKIP_MODELS[m.Name] then return end
        if classify(m.Name) or D.ANCHORS[m.Name] or D.ITEMS[norm(m.Name)] then return end
        if m.Parent == workspace:FindFirstChild("CurrentRooms") then return end
        if #m:GetDescendants() > 300 then return end
        addEntry(m, "hide", humanize(m.Name))
    end

    local function tryObject(p)
        if not inCurrentRooms(p) then return end
        local target = pickTarget(p, 250)
        if not target or tracked[target] or known(target) then return end
        if D.ITEMS[norm(target.Name)] then return end
        addEntry(target, "object", labelFor(p, target))
    end

    evalPrompt = function(p)
        local a = string.lower(p.ActionText)
        if a == "" then return end
        if a == "hide" then
            if S.HideESP or S.HideHL then tryHide(p) end
        elseif S.ItemScan and isItemPrompt(p, a) then
            tryItem(p)
        elseif D.OPEN[a] then
            if S.ContESP or S.ContHL then tryContainer(p) end
        elseif D.OBJ_ACTIONS[a] then
            if S.ObjESP or S.ObjHL then tryObject(p) end
        end
    end

    promptScan = function()
        for p, last in pairs(W.promptReg) do
            if not p.Parent then
                W.promptReg[p] = nil
            else
                local key = string.lower(p.ActionText) .. "|" .. p.ObjectText .. "|" .. tostring(p.Enabled)
                if key ~= last then
                    W.promptReg[p] = key
                    evalPrompt(p)
                end
            end
        end
    end

    local function isGoldPrompt(p)
        if isCoin(p.ObjectText) then return true end
        local m = p:FindFirstAncestorOfClass("Model")
        return m ~= nil and isCoin(m.Name)
    end

    local function autoKind(p, a)
        if isItemPrompt(p, a) then
            if isGoldPrompt(p) then return S.AutoGold end
            return S.AutoItems
        end
        if D.OPEN[a] and S.AutoConts then
            local m = p:FindFirstAncestorOfClass("Model")
            local depth = 0
            while m and depth < 4 do
                if blockedName(string.lower(m.Name)) then return false end
                local par = m.Parent
                m = par and par:FindFirstAncestorOfClass("Model")
                depth = depth + 1
            end
            return true
        end
        return false
    end

    local function lookOk(pos)
        if not S.AutoLook then return true end
        local cam = workspace.CurrentCamera
        if not cam then return true end
        local d = pos - cam.CFrame.Position
        if d.Magnitude < 4 then return true end
        return cam.CFrame.LookVector:Dot(d.Unit) > 0.3
    end

    local function trigger(p)
        if W.autoBusy[p] then return end
        W.autoBusy[p] = true
        local fired = false
        if type(fireproximityprompt) == "function" then
            local oh = p.HoldDuration
            if oh ~= 0 then pcall(function() p.HoldDuration = 0 end) end
            fired = pcall(fireproximityprompt, p)
            task.wait(0.05)
            if oh ~= 0 then pcall(function() p.HoldDuration = oh end) end
        end
        if not fired then
            local od, ol = p.MaxActivationDistance, p.RequiresLineOfSight
            pcall(function()
                p.MaxActivationDistance = math.max(od, S.AutoRange + 2)
                p.RequiresLineOfSight = false
            end)
            pcall(function() p:InputHoldBegin() end)
            task.wait(p.HoldDuration + 0.05)
            pcall(function() p:InputHoldEnd() end)
            pcall(function()
                p.MaxActivationDistance = od
                p.RequiresLineOfSight = ol
            end)
        end
        task.wait(0.1)
        W.autoBusy[p] = nil
    end

    autoStep = function()
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local now = os.clock()
        for p in pairs(W.promptReg) do
            if not p.Parent then
                W.promptReg[p] = nil
            elseif p.Enabled and not W.autoBusy[p] then
                local t = W.autoTried[p]
                if not t or (t.n < 8 and now - t.t > 0.8) then
                    local pos = promptPos(p)
                    if pos and (pos - root.Position).Magnitude <= S.AutoRange and lookOk(pos) then
                        if autoKind(p, string.lower(p.ActionText)) then
                            W.autoTried[p] = { t = now, n = (t and t.n or 0) + 1 }
                            task.spawn(trigger, p)
                        end
                    end
                end
            end
        end
    end

    reachPrompt = function(p)
        if S.ReachOn then
            if W.reachOrig[p] == nil then W.reachOrig[p] = p.MaxActivationDistance end
            p.MaxActivationDistance = W.reachOrig[p] * S.ReachMult
        end
    end

    setReach = function(on)
        task.spawn(function()
            local n = 0
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    if on then
                        reachPrompt(d)
                    elseif W.reachOrig[d] ~= nil then
                        pcall(function() d.MaxActivationDistance = W.reachOrig[d] end)
                        W.reachOrig[d] = nil
                    end
                end
                n = n + 1
                if n % chunkSize() == 0 then task.wait() end
            end
        end)
    end
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function setSpeed(on)
    if not on then
        local h = getHum()
        if h and W.origSpeeds[h] ~= nil then
            h.WalkSpeed = W.origSpeeds[h]
            W.origSpeeds[h] = nil
        end
    end
end

local function setNoclip(on)
    if not on then
        for p in pairs(W.noclipParts) do
            if p.Parent then pcall(function() p.CanCollide = true end) end
            W.noclipParts[p] = nil
        end
    end
end

local function playerStep()
    if S.SpeedOn then
        local h = getHum()
        if h then
            if W.origSpeeds[h] == nil then W.origSpeeds[h] = h.WalkSpeed end
            if h.WalkSpeed ~= S.SpeedValue then h.WalkSpeed = S.SpeedValue end
        end
    end
    if S.Noclip then
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    W.noclipParts[p] = true
                    p.CanCollide = false
                end
            end
        end
    end
end

local fc = { active = false, yaw = 0, pitch = 0, pos = Vector3.new() }
local menuOpen = false
local mouseBound = false

local function mouseStep()
    if menuOpen or X.islandOpen or X.termOpen then
        if fc.active and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        else
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
        UserInputService.MouseIconEnabled = true
    elseif fc.active then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    end
end

local function updateMouseBinding()
    local need = menuOpen or X.islandOpen or X.termOpen or fc.active
    if need and not mouseBound then
        mouseBound = true
        RunService:BindToRenderStep("open2_mouse", Enum.RenderPriority.Last.Value, mouseStep)
    elseif (not need) and mouseBound then
        mouseBound = false
        pcall(function() RunService:UnbindFromRenderStep("open2_mouse") end)
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
end

local function setMenuOpen(open)
    menuOpen = open
    updateMouseBinding()
end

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
    local look = (not (menuOpen or X.islandOpen or X.termOpen)) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    if look then
        local d = UserInputService:GetMouseDelta()
        fc.yaw = fc.yaw - d.X * 0.0035
        fc.pitch = math.clamp(fc.pitch - d.Y * 0.0035, -1.55, 1.55)
    end
    local rot = CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
    local mx, my, mz = 0, 0, 0
    if UserInputService:GetFocusedTextBox() == nil then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then mz = mz - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then mz = mz + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then mx = mx - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then mx = mx + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then my = my + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then my = my - 1 end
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
        updateMouseBinding()
    elseif (not on) and fc.active then
        fc.active = false
        pcall(function() RunService:UnbindFromRenderStep("open2_freecam") end)
        setControls(true)
        cam.CameraType = fc.prevType or Enum.CameraType.Custom
        local h = getHum()
        if h then cam.CameraSubject = h end
        updateMouseBinding()
    end
end

local origFov
local fovBound = false

local function fovStep()
    local cam = workspace.CurrentCamera
    if cam and cam.FieldOfView ~= S.FovValue then cam.FieldOfView = S.FovValue end
end

local function setFov(on)
    local cam = workspace.CurrentCamera
    if not cam then return end
    if on then
        if origFov == nil then origFov = cam.FieldOfView end
        if not fovBound then
            fovBound = true
            RunService:BindToRenderStep("open2_fov", Enum.RenderPriority.Last.Value, fovStep)
        end
    else
        if fovBound then
            fovBound = false
            pcall(function() RunService:UnbindFromRenderStep("open2_fov") end)
        end
        if origFov ~= nil then
            cam.FieldOfView = origFov
            origFov = nil
        end
    end
end

connect(LP.Idled, function()
    if S.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

local setStats
do
    local pill = Instance.new("TextButton")
    pill.Name = "Stats"
    pill.Position = S.StatX < 0 and UDim2.new(1, -164, 0, S.StatY) or UDim2.fromOffset(S.StatX, S.StatY)
    pill.Size = UDim2.fromOffset(150, 34)
    pill.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    pill.BackgroundTransparency = 0.25
    pill.AutoButtonColor = false
    pill.TextColor3 = WHITE
    pill.Font = Enum.Font.GothamMedium
    pill.TextSize = 13
    pill.Text = "- FPS    - ms"
    pill.Visible = false
    pill.Parent = gui
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    local st = Instance.new("UIStroke", pill)
    st.Color = WHITE
    st.Transparency = 0.75
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local from, origin
    local function press(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    pill.InputBegan:Connect(function(i)
        if press(i) then from, origin = i.Position, pill.AbsolutePosition - gui.AbsolutePosition end
    end)
    connect(UserInputService.InputChanged, function(i)
        if from and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - from
            pill.Position = UDim2.fromOffset(math.max(0, origin.X + d.X), math.max(0, origin.Y + d.Y))
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if from and press(i) then
            from = nil
            local at = pill.AbsolutePosition - gui.AbsolutePosition
            S.StatX, S.StatY = math.floor(at.X), math.floor(at.Y)
            scheduleSave()
        end
    end)

    local acc = 0
    connect(RunService.RenderStepped, function(dt)
        acc = acc + dt
        if acc >= 0.5 and pill.Visible then
            acc = 0
            pill.Text = (X.fps or 0) .. " FPS    " .. (X.ping or 0) .. " ms"
        end
    end)

    setStats = function(on)
        pill.Visible = on and true or false
    end
end

local bridgeFolder = Instance.new("Folder")
bridgeFolder.Name = "open2_bridge"
bridgeFolder.Parent = workspace
local bridgeParts = {}
local bridgeBusy = {}
local linkParts = {}
local linkBusy = false

local function newBridgePart(cf, size)
    local part = Instance.new("Part")
    part.Name = "open2_bridge"
    part.Anchored = true
    part.CanCollide = true
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.SmoothPlastic
    part.Color = Color3.fromRGB(220, 220, 220)
    part.Transparency = S.BridgeShow and 0.65 or 1
    part.Size = size
    part.CFrame = cf
    part.Parent = bridgeFolder
    return part
end

local function rayParams()
    local list = { bridgeFolder, hlHolder }
    if LP.Character then list[#list + 1] = LP.Character end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = list
    params.RespectCanCollide = true
    return params
end

local function removeBridge(room)
    local list = bridgeParts[room]
    if list then
        bridgeParts[room] = nil
        for _, p in ipairs(list) do pcall(function() p:Destroy() end) end
    end
end

local function bridgePath(room)
    local ent = room:FindFirstChild("RoomEntrance", true)
    local ext = room:FindFirstChild("RoomExit", true)
    if ent and ext and ent:IsA("BasePart") and ext:IsA("BasePart") then
        return ent.Position, ext.Position
    end
    local ok, cf, size = pcall(function()
        local c, s = room:GetBoundingBox()
        return c, s
    end)
    if not ok then return nil end
    local alongX = size.X >= size.Z
    local half = (alongX and size.X or size.Z) / 2
    local axis = alongX and cf.RightVector or cf.LookVector
    return cf.Position - axis * half, cf.Position + axis * half
end

local function fillRoom(room)
    local a, b = bridgePath(room)
    if not a then return 0 end
    local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
    local len = flat.Magnitude
    if len < 12 then return 0 end
    local dir = flat.Unit
    local side = Vector3.new(-dir.Z, 0, dir.X)
    local params = rayParams()
    local startHit = workspace:Raycast(Vector3.new(a.X, a.Y + 6, a.Z), Vector3.new(0, -60, 0), params)
    local refY = startHit and startHit.Position.Y or (a.Y - 3)

    local function solidAt(d)
        for _, off in ipairs({ 0, 3, -3 }) do
            local o = a + dir * d + side * off
            local r = workspace:Raycast(Vector3.new(o.X, refY + 6, o.Z), Vector3.new(0, -40, 0), params)
            if r and r.Position.Y > refY - 5 then return true end
        end
        return false
    end

    local spans, spanStart = {}, nil
    local step = 2
    local d = 6
    while d <= len - 6 do
        if solidAt(d) then
            if spanStart then
                spans[#spans + 1] = { spanStart, d - step }
                spanStart = nil
            end
        elseif not spanStart then
            spanStart = d
        end
        d = d + step
    end
    if spanStart then spans[#spans + 1] = { spanStart, d - step } end

    local list = {}
    for _, sp in ipairs(spans) do
        local s0, s1 = sp[1], sp[2]
        if s1 - s0 >= 3 then
            local c = a + dir * ((s0 + s1) / 2)
            local pos = Vector3.new(c.X, refY - 0.5, c.Z)
            list[#list + 1] = newBridgePart(CFrame.lookAt(pos, pos + dir), Vector3.new(18, 1, (s1 - s0) + 4))
        end
    end

    local old = bridgeParts[room]
    if old then
        for _, p in ipairs(old) do pcall(function() p:Destroy() end) end
    end
    bridgeParts[room] = (#list > 0) and list or nil
    return #list
end

local function clearLink()
    for _, p in ipairs(linkParts) do pcall(function() p:Destroy() end) end
    linkParts = {}
end

local function linkRooms()
    if linkBusy then return end
    linkBusy = true
    task.spawn(function()
        for _, delay in ipairs({ 1.5, 4 }) do
            task.wait(delay)
            if not S.Bridge or S.BridgeMode ~= "Link" then break end
            clearLink()
            local cr = workspace:FindFirstChild("CurrentRooms")
            if cr then
                local rooms = {}
                for _, r in ipairs(cr:GetChildren()) do
                    local n = tonumber(r.Name)
                    if n and n >= K.BRIDGE_MIN - 1 and n <= K.BRIDGE_MAX + 1 then
                        local e = r:FindFirstChild("RoomExit", true) or r:FindFirstChild("RoomEntrance", true)
                        if e and e:IsA("BasePart") then rooms[#rooms + 1] = { n = n, pos = e.Position } end
                    end
                end
                table.sort(rooms, function(x, y) return x.n < y.n end)
                local params = rayParams()
                for i = 1, #rooms - 1 do
                    local a, b = rooms[i].pos, rooms[i + 1].pos
                    local dv = b - a
                    local flat = Vector3.new(dv.X, 0, dv.Z)
                    local horiz = flat.Magnitude
                    if horiz >= 6 then
                        local dir = flat.Unit
                        local steps = math.clamp(math.ceil(horiz / 14), 1, 18)
                        for s = 1, steps do
                            local pos = a:Lerp(b, s / (steps + 1))
                            local hit = workspace:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -40, 0), params)
                            if not hit or hit.Position.Y < pos.Y - 6 then
                                local at = Vector3.new(pos.X, pos.Y - 0.6, pos.Z)
                                linkParts[#linkParts + 1] = newBridgePart(CFrame.lookAt(at, at + dir), Vector3.new(10, 1.2, 14))
                            end
                        end
                    end
                end
                if #linkParts > 0 then
                    notify("Bridge linked - " .. #linkParts .. " segments", "bridgelink")
                end
            end
        end
        linkBusy = false
    end)
end

local function buildBridge(room)
    if not S.Bridge or S.BridgeMode == "Follow" then return end
    if S.BridgeMode == "Link" then
        local n = tonumber(room.Name)
        if n and n >= K.BRIDGE_MIN - 1 and n <= K.BRIDGE_MAX + 1 then linkRooms() end
        return
    end
    if bridgeBusy[room] then return end
    local n = tonumber(room.Name)
    if not n or n < K.BRIDGE_MIN or n > K.BRIDGE_MAX then return end
    bridgeBusy[room] = true
    task.spawn(function()
        local last = 0
        for _, delay in ipairs({ 1.5, 3.5, 7 }) do
            task.wait(delay)
            if not S.Bridge or S.BridgeMode ~= "Scan" or not room.Parent then break end
            local ok, count = pcall(fillRoom, room)
            if not ok then
                warn("[open2] bridge: " .. tostring(count))
                notify("Bridge error in room " .. n, "bridgeerr" .. n)
                count = 0
            end
            if count > 0 and count ~= last then
                last = count
                notify("Bridge filled - room " .. n .. " (" .. count .. ")", "bridge" .. n)
            end
        end
        if last == 0 and S.Bridge and S.BridgeMode == "Scan" and room.Parent then
            notify("Bridge: no gaps found in room " .. n, "bridge" .. n)
        end
        bridgeBusy[room] = nil
    end)
end

local function setBridge(on)
    for room in pairs(bridgeParts) do removeBridge(room) end
    clearLink()
    local cr = workspace:FindFirstChild("CurrentRooms")
    if not on or not cr then return end
    for _, r in ipairs(cr:GetChildren()) do buildBridge(r) end
end

local setTimer, resetTimer
do
    local timerFont
    pcall(function()
        timerFont = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
    end)
    local frame = Instance.new("TextButton")
    frame.Name = "Timer"
    frame.AnchorPoint = Vector2.new(0.5, 0)
    frame.Position = UDim2.new(0.5, 0, 0, 14)
    frame.Size = UDim2.fromOffset(140, 36)
    frame.BackgroundColor3 = BLACK
    frame.BackgroundTransparency = 0.05
    frame.AutoButtonColor = false
    frame.Text = ""
    frame.Visible = false
    frame.Parent = gui
    local fc1 = Instance.new("UICorner")
    fc1.CornerRadius = UDim.new(0, 10)
    fc1.Parent = frame
    local fs = Instance.new("UIStroke")
    fs.Color = Color3.fromRGB(45, 45, 45)
    fs.Thickness = 1
    fs.Parent = frame
    local lb = Instance.new("TextLabel")
    lb.BackgroundTransparency = 1
    lb.Size = UDim2.fromScale(1, 1)
    lb.Font = Enum.Font.Nunito
    if timerFont then lb.FontFace = timerFont end
    lb.TextSize = 20
    lb.TextColor3 = WHITE
    lb.Text = "0:00:00"
    lb.Parent = frame

    local startT = os.clock()
    local lastSec = -1

    setTimer = function(on)
        frame.Visible = on and true or false
        if on then
            startT = os.clock()
            lastSec = -1
        end
    end

    resetTimer = function()
        startT = os.clock()
        lastSec = -1
        lb.Text = "0:00:00"
    end

    connect(RunService.Heartbeat, function()
        if not frame.Visible then return end
        local e = math.floor(os.clock() - startT)
        if e ~= lastSec then
            lastSec = e
            lb.Text = string.format("%d:%02d:%02d", math.floor(e / 3600), math.floor(e % 3600 / 60), e % 60)
        end
    end)

    local dragging, dStart, dOrigin = false, nil, nil
    frame.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dStart = i.Position
            dOrigin = frame.Position
        end
    end)
    connect(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            frame.Position = UDim2.new(dOrigin.X.Scale, dOrigin.X.Offset + d.X, dOrigin.Y.Scale, dOrigin.Y.Offset + d.Y)
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

do
    local SoundService = game:GetService("SoundService")

    function X.playAlertSound()
        if not S.SoundAlert then return end
        pcall(function()
            local snd = Instance.new("Sound")
            snd.SoundId = "rbxassetid://130762736"
            snd.Volume = 0.3
            snd.Parent = SoundService
            snd:Play()
            snd.Ended:Connect(function() snd:Destroy() end)
            task.delay(3, function()
                if snd.Parent then snd:Destroy() end
            end)
        end)
    end

    local label = Instance.new("TextLabel")
    label.Name = "RoomCounter"
    label.Position = UDim2.new(0, 14, 0, 14)
    label.Size = UDim2.fromOffset(130, 30)
    label.BackgroundColor3 = BLACK
    label.BackgroundTransparency = 0.08
    label.TextColor3 = WHITE
    label.Font = Enum.Font.Nunito
    label.TextSize = 14
    label.Text = "Room: -"
    label.Visible = S.RoomCounter
    label.Parent = gui
    local lc = Instance.new("UICorner")
    lc.CornerRadius = UDim.new(0, 12)
    lc.Parent = label
    local ls = Instance.new("UIStroke")
    ls.Color = Color3.fromRGB(45, 45, 45)
    ls.Thickness = 1
    ls.Parent = label

    local shown = false
    function X.setRoomCounter(on)
        label.Visible = on and true or false
    end

    function X.tickRoom()
        if not label.Visible then return end
        local r = readCurrentRoom()
        if r ~= shown then
            shown = r
            label.Text = "Room: " .. tostring(r or "-")
        end
    end

    function X.skipRooms(delta)
        local cur = readCurrentRoom()
        if not cur then
            notify("Cannot read the current room", "skip")
            return
        end
        X.teleportToRoom(math.clamp(cur + delta, 1, 999))
    end

    function X.handleKeybind(keyCode)
        local name = keyCode.Name
        local map = {
            { S.KeyNoclip, "Noclip", setNoclip },
            { S.KeySpeed, "SpeedOn", setSpeed },
            { S.KeyFreecam, "Freecam", setFreecam },
            { S.KeyGamma, "Gamma", setGamma },
        }
        for _, entry in ipairs(map) do
            local key, feat, cb = entry[1], entry[2], entry[3]
            if key ~= "" and name == key then
                S[feat] = not S[feat]
                local v = S[feat]
                pcall(cb, v)
                reconcile()
                if X.repaint then X.repaint() end
                notify(feat .. ": " .. (v and "ON" or "OFF"), "kb_" .. feat)
                scheduleSave()
                return true
            end
        end
        return false
    end
end

local objCache = {}
local function objectKind(n)
    local c = objCache[n]
    if c ~= nil then
        if c == false then return nil end
        return c[1], c[2]
    end
    local w = " " .. (string.lower(humanize(n)):gsub("[_%s]+", " ")) .. " "
    local kind, label
    if w:find(" gloombat egg", 1, true) then
        kind, label = "hazard", "Gloombat Egg"
    else
        for word, lb in pairs(D.OBJ_WORDS) do
            if w:find(" " .. word .. " ", 1, true) then
                kind, label = "object", lb
                break
            end
        end
    end
    objCache[n] = kind and { kind, label } or false
    return kind, label
end

local function handle(inst)
    if inst:IsA("Highlight") and inst.Parent ~= hlHolder then
        X.foreign = X.foreign or setmetatable({}, { __mode = "k" })
        X.foreign[inst] = true
    end
    if S.Flash then flashObject(inst) end
    if inst:IsA("Model") then
        local n = inst.Name
        local mon = classify(n)
        if mon then
            addEntry(inst, "mon", mon)
            return
        end
        local an = D.ANCHORS[n]
        if an then
            if isFloor2() and inCurrentRooms(inst) then addEntry(inst, "anchor", an) end
            return
        end
        local it = D.ITEMS[norm(n)]
        if it then
            if isFloor2() and inCurrentRooms(inst) and not blacklisted(n) then
                addEntry(inst, "item", it)
            end
            return
        end
        if D.HIDE_NAMES[n] then
            if (S.HideESP or S.HideHL) and inCurrentRooms(inst) then
                addEntry(inst, "hide", humanize(n))
            end
            return
        end
        if (S.ObjESP or S.ObjHL) and inCurrentRooms(inst) then
            local k, l = objectKind(n)
            if k and countParts(inst, 250) <= 250 then addEntry(inst, k, l) end
        end
    elseif inst:IsA("ProximityPrompt") then
        setPrompt(inst)
        reachPrompt(inst)
        if inCurrentRooms(inst) then W.promptReg[inst] = "" end
    elseif inst:IsA("Light") or inst:IsA("Fire") then
        if lightsOff() then killLight(inst) end
    end
end

local function scanRoom(room)
    task.spawn(function()
        local n = 0
        for _, d in ipairs(room:GetDescendants()) do
            handle(d)
            n = n + 1
            if n % chunkSize() == 0 then task.wait() end
        end
    end)
end

local function updateRoomWindow()
    local nowRoom = readCurrentRoom()
    if nowRoom == curRoom then return end
    curRoom = nowRoom
    if not S.NearRooms or not curRoom then return end
    for m in pairs(tracked) do
        if not inWindow(m) then removeEntry(m) end
    end
    for room in pairs(doors) do
        if not inWindow(room) then removeDoor(room) end
    end
    local cr = workspace:FindFirstChild("CurrentRooms")
    if cr then
        for _, room in ipairs(cr:GetChildren()) do
            if inWindow(room) then
                trackDoor(room)
                scanRoom(room)
            end
        end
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

local function applyNearRooms(on)
    curRoom = readCurrentRoom()
    if on then
        for m in pairs(tracked) do
            if not inWindow(m) then removeEntry(m) end
        end
        for room in pairs(doors) do
            if not inWindow(room) then removeDoor(room) end
        end
    else
        task.spawn(fullSweep)
        local cr = workspace:FindFirstChild("CurrentRooms")
        if cr then
            for _, room in ipairs(cr:GetChildren()) do trackDoor(room) end
        end
    end
end

local function startLoops()
    curRoom = readCurrentRoom()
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

    local a1, a2, a3, a4, a5, a6 = 0, 0, 0, 0, 0, 0
    local wasF2 = false
    local tracersShown = false
    local probeT, probeN = 0, 0

    connect(RunService.Heartbeat, function(dt)
        a1, a2, a3, a4, a5, a6 = a1 + dt, a2 + dt, a3 + dt, a4 + dt, a5 + dt, a6 + dt
        local cam = workspace.CurrentCamera

        if probeFps == nil then
            probeT = probeT + dt
            probeN = probeN + 1
            if probeT >= 4 then
                probeFps = math.floor(probeN / probeT + 0.5)
                if probeFps < (MOBILE and 30 or 25) then
                    notify("Low FPS (" .. probeFps .. "). Try Frame in the Flash tab", "lowfps")
                end
            end
        end

        if a1 >= ((S.Flash or MOBILE) and 0.25 or 0.1) then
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
                if e.kind == "mon" then
                    updateHead(m, e)
                elseif e.kind == "container" and e.prompt and (not e.prompt.Parent or not e.prompt.Enabled) then
                    removeEntry(m)
                end
            end
            local used = 0
            for h in pairs(X.foreign or {}) do
                if h.Parent and h.Enabled then used = used + 1 end
            end
            X.gameHL = used
            X.validate()
            reconcile()
            X.tickRoom()
            if S.NearRooms then updateRoomWindow() end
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
                    for h in pairs(W.flashHL) do
                        if h.Parent and h.Enabled then h.Enabled = false end
                    end
                end
            end
        end

        if a5 >= 0.1 then
            a5 = 0
            if S.AutoCollect then autoStep() end
        end

        if a6 >= 0.7 then
            a6 = 0
            promptScan()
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

        if S.Tracers and allowed("Tracers") then
            local cam = workspace.CurrentCamera
            if cam then
                tracersShown = true
                local vp = cam.ViewportSize
                local ox, oy = vp.X / 2, vp.Y
                for _, e in pairs(tracked) do
                    if e.kind == "mon" and e.part and e.bb and e.bb.Enabled and cfgGet("mon", e.name, "t") then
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
                        f.BackgroundColor3 = colorOf("mon")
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
            task.wait((S.Flash or MOBILE) and 60 or 30)
            if not running then break end
            safe("sweep", fullSweep)
        end
    end)

    task.spawn(function() safe("scan", fullSweep) end)
end

local function buildUI()
    local MIN_W, MIN_H = 600, 360

    local function tween(o, t, props)
        local tw = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
        tw:Play()
        return tw
    end

    local FONT_BOLD, FONT_MED, FONT_LIGHT
    pcall(function()
        FONT_BOLD = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
        FONT_MED = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Medium)
        FONT_LIGHT = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Light)
    end)

    local function weight(lb, w)
        local f = (w == "med" and FONT_MED) or (w == "light" and FONT_LIGHT) or nil
        if f then lb.FontFace = f end
    end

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
        s.Color = col or C.LINE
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

    local function viewport()
        local cam = workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(1280, 720)
    end

    local function fitSize()
        local vp = viewport()
        local w = math.clamp(S.WinW, MIN_W, math.max(MIN_W, vp.X - 16))
        local h = math.clamp(S.WinH, MIN_H, math.max(MIN_H, vp.Y - 16))
        return w, h
    end

    local painterList = {}
    local heavyRows = {}

    local function heavy(row)
        heavyRows[#heavyRows + 1] = row
        row.Visible = not MOBILE
        return row
    end

    local function applyDevice()
        for _, r in ipairs(heavyRows) do r.Visible = not MOBILE end
    end

    local win = Instance.new("CanvasGroup")
    win.Name = "Window"
    local w0, h0 = fitSize()
    local vp0 = viewport()
    win.Size = UDim2.fromOffset(w0, h0)
    win.Position = UDim2.fromOffset(math.floor((vp0.X - w0) / 2), math.floor((vp0.Y - h0) / 2))
    win.BackgroundColor3 = C.BG
    win.BackgroundTransparency = 0.03
    win.BorderSizePixel = 0
    win.Active = true
    win.Visible = false
    win.Parent = gui
    local modalBtn = Instance.new("TextButton")
    modalBtn.Size = UDim2.fromOffset(1, 1)
    modalBtn.BackgroundTransparency = 1
    modalBtn.Text = ""
    modalBtn.Modal = true
    modalBtn.Parent = win
    corner(win, 18)
    outline(win, Color3.fromRGB(44, 44, 44))
    local restPos = win.Position

    local overlay = Instance.new("Frame")
    overlay.Name = "Overlay"
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundColor3 = BLACK
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel = 0
    overlay.Visible = false
    overlay.ZIndex = 0
    overlay.Parent = gui

    local dragBtn = Instance.new("TextButton")
    dragBtn.Size = UDim2.new(1, 0, 0, 36)
    dragBtn.BackgroundTransparency = 1
    dragBtn.Text = ""
    dragBtn.AutoButtonColor = false
    dragBtn.Parent = win

    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 12)
    pill.Size = UDim2.fromOffset(84, 5)
    pill.BackgroundColor3 = WHITE
    pill.BorderSizePixel = 0
    pill.Parent = dragBtn
    corner(pill, 3)

    local function circleBtn(txt, xOff)
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0)
        b.Position = UDim2.new(1, xOff, 0, 7)
        b.Size = UDim2.fromOffset(22, 22)
        b.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.Font = Enum.Font.Nunito
        b.Text = txt
        b.TextSize = 16
        b.TextColor3 = WHITE
        b.Parent = win
        corner(b, 11)
        b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundColor3 = Color3.fromRGB(48, 48, 48) }) end)
        b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundColor3 = Color3.fromRGB(22, 22, 22) }) end)
        return b
    end

    local minBtn = circleBtn("-", -44)
    local closeBtn = circleBtn("×", -16)

    local body = Instance.new("Frame")
    body.Position = UDim2.fromOffset(0, 40)
    body.Size = UDim2.new(1, 0, 1, -40)
    body.BackgroundTransparency = 1
    body.Parent = win

    local side = Instance.new("Frame")
    side.Position = UDim2.fromOffset(14, 0)
    side.Size = UDim2.new(0, 160, 1, -14)
    side.BackgroundColor3 = C.SIDE
    side.BorderSizePixel = 0
    side.Parent = body
    corner(side, 14)
    outline(side)

    local tabList = Instance.new("ScrollingFrame")
    tabList.Position = UDim2.fromOffset(8, 8)
    tabList.Size = UDim2.new(1, -16, 1, -34)
    tabList.BackgroundTransparency = 1
    tabList.BorderSizePixel = 0
    tabList.ScrollBarThickness = 0
    tabList.CanvasSize = UDim2.new()
    tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabList.Parent = side
    local sideLayout = Instance.new("UIListLayout", tabList)
    sideLayout.Padding = UDim.new(0, 4)
    sideLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local ver = textLabel(side, "open2  " .. K.VERSION, 11, Color3.fromRGB(95, 95, 95))
    ver.AnchorPoint = Vector2.new(0, 1)
    ver.Position = UDim2.new(0, 16, 1, -8)
    ver.Size = UDim2.new(1, -32, 0, 14)

    local contentHolder = Instance.new("Frame")
    contentHolder.Position = UDim2.fromOffset(186, 0)
    contentHolder.Size = UDim2.new(1, -200, 1, -14)
    contentHolder.BackgroundTransparency = 1
    contentHolder.ClipsDescendants = true
    contentHolder.Parent = body

    local pages, tabButtons, tabBars, tabCount = {}, {}, {}, 0
    local pageOrder = {}

    local function selectTab(name)
        for n, p in pairs(pages) do
            local on = (n == name)
            if on and not p.Visible and S.Anim then
                p.Position = UDim2.fromOffset(0, 48)
                TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new() }):Play()
            end
            p.Visible = on
        end
        for n, b in pairs(tabButtons) do
            local on = (n == name)
            if S.Anim then
                tween(b, 0.15, { BackgroundTransparency = on and 0 or 1 })
            else
                b.BackgroundTransparency = on and 0 or 1
            end
            b.TextColor3 = on and WHITE or GREY
            tabBars[n].Visible = on
        end
    end

    local function newTab(name)
        tabCount = tabCount + 1
        local b = Instance.new("TextButton")
        b.LayoutOrder = tabCount
        b.Size = UDim2.new(1, 0, 0, 38)
        b.BackgroundColor3 = C.SEL
        b.BackgroundTransparency = 1
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.Font = Enum.Font.Nunito
        b.Text = name
        b.TextSize = 15
        b.TextColor3 = GREY
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = tabList
        corner(b, 11)
        local pad = Instance.new("UIPadding", b)
        pad.PaddingLeft = UDim.new(0, 20)

        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0, 0.5)
        bar.Position = UDim2.new(0, -12, 0.5, 0)
        bar.Size = UDim2.fromOffset(3, 18)
        bar.BackgroundColor3 = WHITE
        bar.BorderSizePixel = 0
        bar.Visible = false
        bar.Parent = b
        corner(bar, 2)

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = Color3.fromRGB(110, 110, 110)
        page.CanvasSize = UDim2.new()
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = contentHolder
        local lay = Instance.new("UIListLayout", page)
        lay.Padding = UDim.new(0, 8)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        local pp = Instance.new("UIPadding", page)
        pp.PaddingRight = UDim.new(0, 10)
        pp.PaddingBottom = UDim.new(0, 12)

        b.MouseEnter:Connect(function()
            if not tabBars[name].Visible then tween(b, 0.12, { BackgroundTransparency = 0.6 }) end
        end)
        b.MouseLeave:Connect(function()
            if not tabBars[name].Visible then tween(b, 0.12, { BackgroundTransparency = 1 }) end
        end)

        pages[name] = page
        tabButtons[name] = b
        tabBars[name] = bar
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
        r.BackgroundColor3 = C.ROW
        r.BorderSizePixel = 0
        r.LayoutOrder = nextOrder(page)
        r.Parent = page
        corner(r, 13)
        outline(r)
        r.MouseEnter:Connect(function()
            if S.Anim then tween(r, 0.12, { BackgroundColor3 = C.HOVER }) else r.BackgroundColor3 = C.HOVER end
        end)
        r.MouseLeave:Connect(function()
            if S.Anim then tween(r, 0.12, { BackgroundColor3 = C.ROW }) else r.BackgroundColor3 = C.ROW end
        end)
        return r
    end

    local function rowTexts(r, title, sub)
        local t = textLabel(r, title, 15, WHITE)
        t.Position = UDim2.fromOffset(18, sub and 8 or 0)
        t.Size = UDim2.new(1, -100, 0, sub and 20 or 44)
        weight(t, "med")
        if sub then
            local s = textLabel(r, sub, 11, GREY)
            s.Position = UDim2.fromOffset(18, 29)
            s.Size = UDim2.new(1, -100, 0, 14)
            weight(s, "light")
        end
    end

    local function addSection(page, title)
        local l = textLabel(page, string.upper(title), 12, Color3.fromRGB(125, 125, 125))
        l.Size = UDim2.new(1, 0, 0, 24)
        l.LayoutOrder = nextOrder(page)
        local pad = Instance.new("UIPadding", l)
        pad.PaddingLeft = UDim.new(0, 6)
        bold(l)
    end

    local function makeSwitch(parent, w, h, getFn, setFn, afterFn)
        local track = Instance.new("Frame")
        track.Size = UDim2.fromOffset(w, h)
        track.BorderSizePixel = 0
        track.Parent = parent
        corner(track, math.floor(h / 2))
        local ks = h - 6
        local knob = Instance.new("Frame")
        knob.AnchorPoint = Vector2.new(0, 0.5)
        knob.Size = UDim2.fromOffset(ks, ks)
        knob.BorderSizePixel = 0
        knob.Parent = track
        corner(knob, math.floor(ks / 2))

        local function paint(animate)
            local on = getFn()
            local pos = on and UDim2.new(0, w - ks - 3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            local tcol = on and WHITE or C.OFF
            local kcol = on and BLACK or Color3.fromRGB(135, 135, 135)
            if animate and S.Anim then
                tween(knob, 0.14, { Position = pos, BackgroundColor3 = kcol })
                tween(track, 0.14, { BackgroundColor3 = tcol })
            else
                knob.Position = pos
                knob.BackgroundColor3 = kcol
                track.BackgroundColor3 = tcol
            end
        end
        painterList[#painterList + 1] = function() paint(false) end
        paint(false)

        local function flip()
            setFn(not getFn())
            paint(true)
            if afterFn then
                local v = getFn()
                task.spawn(function() safe("toggle", afterFn, v) end)
            end
            reconcile()
            scheduleSave()
        end
        return track, flip
    end

    local function addToggleFn(page, title, sub, getFn, setFn, cb)
        local r = newRow(page, sub and 54 or 46)
        rowTexts(r, title, sub)
        local track, flip = makeSwitch(r, 46, 26, getFn, setFn, cb)
        track.AnchorPoint = Vector2.new(1, 0.5)
        track.Position = UDim2.new(1, -18, 0.5, 0)
        local hit = Instance.new("TextButton")
        hit.Size = UDim2.new(1, 0, 1, 0)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.Parent = r
        hit.MouseButton1Click:Connect(flip)
        return r
    end

    local function addToggle(page, title, sub, key, cb)
        return addToggleFn(page, title, sub, function() return S[key] end, function(v) S[key] = v end, cb)
    end

    local function addSlider(page, title, key, min, max, cb)
        local r = newRow(page, 62)
        local t = textLabel(r, title, 15, WHITE)
        t.Position = UDim2.fromOffset(18, 9)
        t.Size = UDim2.new(1, -110, 0, 20)
        local v = textLabel(r, "", 14, GREY, Enum.TextXAlignment.Right)
        v.AnchorPoint = Vector2.new(1, 0)
        v.Position = UDim2.new(1, -18, 0, 9)
        v.Size = UDim2.fromOffset(70, 20)

        local track = Instance.new("Frame")
        track.Position = UDim2.fromOffset(18, 44)
        track.Size = UDim2.new(1, -36, 0, 6)
        track.BackgroundColor3 = C.OFF
        track.BorderSizePixel = 0
        track.Parent = r
        corner(track, 3)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.BackgroundColor3 = WHITE
        fill.BorderSizePixel = 0
        fill.Parent = track
        corner(fill, 3)

        local knob = Instance.new("Frame")
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Position = UDim2.new(1, 0, 0.5, 0)
        knob.Size = UDim2.fromOffset(16, 16)
        knob.BackgroundColor3 = WHITE
        knob.BorderSizePixel = 0
        knob.Parent = fill
        corner(knob, 8)

        local function paint()
            local a = (S[key] - min) / (max - min)
            fill.Size = UDim2.new(a, 0, 1, 0)
            v.Text = tostring(S[key])
        end
        painterList[#painterList + 1] = paint
        paint()

        local hit = Instance.new("TextButton")
        hit.Position = UDim2.fromOffset(10, 32)
        hit.Size = UDim2.new(1, -20, 0, 28)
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
        return r
    end

    local function newBox(page)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(1, 0, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.BackgroundTransparency = 1
        box.LayoutOrder = nextOrder(page)
        box.Parent = page
        local bl = Instance.new("UIListLayout", box)
        bl.Padding = UDim.new(0, 8)
        bl.SortOrder = Enum.SortOrder.LayoutOrder
        return box
    end

    local function newHead(box, height)
        local head = Instance.new("Frame")
        head.Size = UDim2.new(1, 0, 0, height)
        head.BackgroundColor3 = C.ROW
        head.BorderSizePixel = 0
        head.LayoutOrder = 1
        head.Parent = box
        corner(head, 13)
        outline(head)
        head.MouseEnter:Connect(function() tween(head, 0.12, { BackgroundColor3 = C.HOVER }) end)
        head.MouseLeave:Connect(function() tween(head, 0.12, { BackgroundColor3 = C.ROW }) end)
        return head
    end

    local function newList(page)
        local f = newBox(page)
        pageOrder[f] = 0
        return f
    end

    local function addDropdown(page, title, options, key, cb)
        local box = newBox(page)
        local head = newHead(box, 46)
        rowTexts(head, title, nil)

        local val = Instance.new("TextButton")
        val.AnchorPoint = Vector2.new(1, 0.5)
        val.Position = UDim2.new(1, -12, 0.5, 0)
        val.Size = UDim2.fromOffset(124, 28)
        val.BackgroundColor3 = C.SEL
        val.BorderSizePixel = 0
        val.Font = Enum.Font.Nunito
        val.TextSize = 14
        val.TextColor3 = WHITE
        val.AutoButtonColor = false
        val.Parent = head
        corner(val, 9)

        local list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 0, 0)
        list.AutomaticSize = Enum.AutomaticSize.Y
        list.BackgroundTransparency = 1
        list.Visible = false
        list.LayoutOrder = 2
        list.Parent = box
        local ll = Instance.new("UIListLayout", list)
        ll.Padding = UDim.new(0, 6)
        ll.SortOrder = Enum.SortOrder.LayoutOrder
        local lp = Instance.new("UIPadding", list)
        lp.PaddingLeft = UDim.new(0, 14)

        local function paint()
            val.Text = S[key] .. "   " .. (list.Visible and "^" or "v")
        end
        painterList[#painterList + 1] = paint

        for i, opt in ipairs(options) do
            local ob = Instance.new("TextButton")
            ob.LayoutOrder = i
            ob.Size = UDim2.new(1, 0, 0, 34)
            ob.BackgroundColor3 = C.ROW
            ob.BorderSizePixel = 0
            ob.AutoButtonColor = false
            ob.Font = Enum.Font.Nunito
            ob.Text = opt
            ob.TextSize = 14
            ob.TextColor3 = WHITE
            ob.Parent = list
            corner(ob, 11)
            outline(ob)
            ob.MouseButton1Click:Connect(function()
                S[key] = opt
                list.Visible = false
                paint()
                if cb then task.spawn(function() safe(key, cb, opt) end) end
                scheduleSave()
            end)
        end

        val.MouseButton1Click:Connect(function()
            list.Visible = not list.Visible
            paint()
        end)
        paint()
        return box
    end

    local function addCollapsible(page, title, sub, builder)
        local box = newBox(page)
        local head = newHead(box, sub and 54 or 46)
        rowTexts(head, title, sub)

        local arrow = textLabel(head, "v", 14, GREY, Enum.TextXAlignment.Right)
        arrow.AnchorPoint = Vector2.new(1, 0.5)
        arrow.Position = UDim2.new(1, -20, 0.5, 0)
        arrow.Size = UDim2.fromOffset(20, 20)

        local content = Instance.new("Frame")
        content.Size = UDim2.new(1, 0, 0, 0)
        content.AutomaticSize = Enum.AutomaticSize.Y
        content.BackgroundTransparency = 1
        content.Visible = false
        content.LayoutOrder = 2
        content.Parent = box
        local cl = Instance.new("UIListLayout", content)
        cl.Padding = UDim.new(0, 8)
        cl.SortOrder = Enum.SortOrder.LayoutOrder
        local cp = Instance.new("UIPadding", content)
        cp.PaddingLeft = UDim.new(0, 14)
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
        return box
    end

    local function addAction(page, title, sub, btnText, cb)
        local r = newRow(page, sub and 54 or 46)
        rowTexts(r, title, sub)
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, -16, 0.5, 0)
        b.Size = UDim2.fromOffset(92, 30)
        b.BackgroundColor3 = WHITE
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Font = Enum.Font.Nunito
        b.Text = btnText
        b.TextSize = 14
        b.TextColor3 = BLACK
        b.Parent = r
        corner(b, 10)
        b.MouseEnter:Connect(function() tween(b, 0.1, { BackgroundColor3 = Color3.fromRGB(215, 215, 215) }) end)
        b.MouseLeave:Connect(function() tween(b, 0.1, { BackgroundColor3 = WHITE }) end)
        b.MouseButton1Click:Connect(function() task.spawn(cb, b) end)
        return r, b
    end

    local function addInfo(page, str)
        local r = Instance.new("Frame")
        r.Size = UDim2.new(1, 0, 0, 0)
        r.AutomaticSize = Enum.AutomaticSize.Y
        r.BackgroundColor3 = C.ROW
        r.BorderSizePixel = 0
        r.LayoutOrder = nextOrder(page)
        r.Parent = page
        corner(r, 13)
        outline(r)
        local pad = Instance.new("UIPadding", r)
        pad.PaddingTop = UDim.new(0, 12)
        pad.PaddingBottom = UDim.new(0, 12)
        pad.PaddingLeft = UDim.new(0, 18)
        pad.PaddingRight = UDim.new(0, 18)
        local l = textLabel(r, str, 12, GREY)
        l.Size = UDim2.new(1, 0, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.TextWrapped = true
        l.TextYAlignment = Enum.TextYAlignment.Top
        return l
    end

    local knownLabels = { mon = {}, item = {}, container = {}, hide = {}, object = {} }
    local lists = {}
    local pMon

    local function addDualRow(container, kind, label)
        local r = newRow(container, 46)
        local t = textLabel(r, label, 15, WHITE)
        t.Position = UDim2.fromOffset(18, 0)
        t.Size = UDim2.new(1, -190, 1, 0)

        local function sw(field, caption, switchX, capX)
            local cap = textLabel(r, caption, 11, GREY, Enum.TextXAlignment.Right)
            cap.AnchorPoint = Vector2.new(1, 0.5)
            cap.Position = UDim2.new(1, capX, 0.5, 0)
            cap.Size = UDim2.fromOffset(28, 14)
            local track, flip = makeSwitch(r, 38, 22, function()
                return cfgGet(kind, label, field)
            end, function(v)
                cfgSet(kind, label, field, v)
            end)
            track.AnchorPoint = Vector2.new(1, 0.5)
            track.Position = UDim2.new(1, switchX, 0.5, 0)
            local hit = Instance.new("TextButton")
            hit.Size = UDim2.new(1, 0, 1, 0)
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.Parent = track
            hit.MouseButton1Click:Connect(flip)
        end
        sw("e", "ESP", -100, -144)
        sw("h", "HL", -18, -62)
    end

    local function addMonster(label)
        addCollapsible(pMon, label, nil, function(c)
            local function opt(title, sub, field)
                return addToggleFn(c, title, sub, function()
                    return cfgGet("mon", label, field)
                end, function(v)
                    cfgSet("mon", label, field, v)
                end)
            end
            opt("ESP", "Name label", "e")
            opt("Highlight", "Overlay through walls", "h")
            opt("Spawn Alert", "Notification when it appears", "a")
            heavy(opt("Tracer", "Line from the screen bottom", "t"))
        end)
    end

    local function addLabelRow(kind, label)
        local k = (kind == "hazard") and "object" or kind
        local known = knownLabels[k]
        if not known or known[label] then return end
        known[label] = true
        if k == "mon" then
            addMonster(label)
        elseif lists[k] then
            addDualRow(lists[k], k, label)
        end
    end

    local infoLabel
    local function refreshInfo()
        if not infoLabel then return end
        infoLabel.Text = "Version: " .. K.VERSION
            .. "\nDevice: " .. deviceName .. "  (keyboard: " .. (UserInputService.KeyboardEnabled and "yes" or "no")
            .. ", touch: " .. (UserInputService.TouchEnabled and "yes" or "no") .. ")"
            .. "\nAverage FPS at start: " .. tostring(probeFps or "measuring")
            .. "\nUI parent: " .. parentKind
            .. "\nConfig files: " .. (fsOk and "yes" or "no")
            .. "\nfireproximityprompt: " .. (type(fireproximityprompt) == "function" and "yes" or "no")
    end

    local listening = nil
    local keyButtons = {}

    local function menuKeyCode()
        local ok, kc = pcall(function() return Enum.KeyCode[S.MenuKey] end)
        if ok and kc then return kc end
        return Enum.KeyCode.T
    end

    local minimized = false

    local function applyWinSize()
        local w, h = fitSize()
        win.Size = minimized and UDim2.fromOffset(w, 40) or UDim2.fromOffset(w, h)
    end

    local function testStyles()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local base = cam.CFrame * CFrame.new(0, -1, -14)
        local folder = Instance.new("Folder")
        folder.Name = "open2_test"
        folder.Parent = hlHolder
        local specs = {
            { x = -6, style = "Highlight", col = Color3.fromRGB(110, 255, 140) },
            { x = 0, style = "Chams", col = Color3.fromRGB(255, 90, 90) },
            { x = 6, style = "Outline", col = Color3.fromRGB(100, 160, 255) },
        }
        for _, sp in ipairs(specs) do
            local part = Instance.new("Part")
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.CanTouch = false
            part.Size = Vector3.new(3, 3, 3)
            part.Color = Color3.fromRGB(70, 70, 70)
            part.Material = Enum.Material.SmoothPlastic
            part.CFrame = base * CFrame.new(sp.x, 0, 0)
            part.Parent = folder
            if sp.style == "Highlight" then
                local h = Instance.new("Highlight")
                h.Adornee = part
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.FillColor = sp.col
                h.OutlineColor = sp.col
                h.FillTransparency = 0.3
                h.Parent = folder
            elseif sp.style == "Chams" then
                local a = Instance.new("BoxHandleAdornment")
                a.Adornee = part
                a.Size = part.Size
                a.AlwaysOnTop = true
                a.ZIndex = 5
                a.Transparency = 0.35
                a.Color3 = sp.col
                a.Parent = folder
            else
                local sb = Instance.new("SelectionBox")
                sb.Adornee = part
                sb.Color3 = sp.col
                sb.LineThickness = 0.05
                sb.SurfaceTransparency = 1
                sb.Parent = folder
            end
        end
        notify("Test: green Highlight, red Chams, blue Outline", "test")
        task.delay(8, function() folder:Destroy() end)
    end

    X.repaint = function()
        for _, p in ipairs(painterList) do p() end
    end

    local function refreshAll()
        for _, p in ipairs(painterList) do p() end
        for k, b in pairs(keyButtons) do b.Text = (S[k] ~= "" and S[k]) or "None" end
        X.setRoomCounter(S.RoomCounter)
        applyWinSize()
        applyTextSize()
        setDoorsVisible()
        setGamma(S.Gamma)
        if X.shader then X.shader(S.Shader) end
        refreshFlash()
        setBridge(S.Bridge)
        setSpeed(S.SpeedOn)
        setNoclip(S.Noclip)
        setFreecam(S.Freecam)
        setFov(S.FovOn)
        setTimer(S.Time)
        setStats(S.Stats)
        setReach(S.ReachOn)
        applyNearRooms(S.NearRooms)
        task.spawn(sweepPrompts, not S.Instant)
        recolorAll()
        applyDevice()
        refreshInfo()
    end

    local function rescanIf(on)
        if on then task.spawn(fullSweep) end
    end

    local function flashOpt()
        if S.Flash then task.spawn(refreshFlash) end
    end

    local function onDevice()
        detectDevice()
        applyDevice()
        if MOBILE then
            setFreecam(false)
        end
        setStats(S.Stats)
        reconcile()
        refreshInfo()
    end

    local pVis = newTab("Visuals")
    pMon = newTab("Monsters")
    local pItem = newTab("Items")
    local pObj = newTab("Objects")
    local pFloor = newTab("Floor 2")
    local pPlayer = newTab("Player")
    local pFlash = newTab("Flash")
    local pSet = newTab("Settings")

    safe("tab Visuals", function()
        addSection(pVis, "Rendering")
        addDropdown(pVis, "Highlight Style", { "Auto", "Chams", "Highlight", "Outline" }, "Style", function() reconcile() end)
        addSlider(pVis, "ESP Text Size", "TextSize", 12, 26, applyTextSize)
        addSection(pVis, "Monsters")
        addToggle(pVis, "Monster ESP", "Name label above every monster", "MonESP")
        addToggle(pVis, "Monster Highlight", "Overlay visible through walls", "MonHL")
        heavy(addToggle(pVis, "Tracers", "Lines from the screen bottom to monsters", "Tracers"))
        addToggle(pVis, "Show Distance", "Distance in meters on every label", "Dist")
        addSection(pVis, "Doors")
        addToggle(pVis, "Door ESP", "Door number read from the door sign", "DoorESP")
        addSection(pVis, "Range")
        addToggle(pVis, "Nearby Rooms Only", "Tracks the previous, current and next room", "NearRooms", applyNearRooms)
        addSection(pVis, "Alerts")
        addToggle(pVis, "Spawn Alerts", "Notification feed on the left side", "Notify")
        addToggle(pVis, "Alert Details", "Show direction and distance in alerts", "AlertInfo")
        addToggle(pVis, "Sound Alert", "Plays a sound when a monster appears", "SoundAlert")
        addToggle(pVis, "Room Counter", "Shows the current room number", "RoomCounter", function(v) X.setRoomCounter(v) end)
    end)

    safe("tab Monsters", function()
        addSection(pMon, "Per monster settings")
        addInfo(pMon, "Open a monster to turn its ESP, highlight, alert and tracer on or off. Monsters found in the game that are not listed here are added automatically.")
        for _, l in ipairs(D.MON_LABELS) do addLabelRow("mon", l) end
    end)

    safe("tab Items", function()
        addSection(pItem, "Items")
        addToggle(pItem, "Item ESP", "Name labels on items", "ItemESP")
        addToggle(pItem, "Item Highlight", "Overlay on items, not on containers or coins", "ItemHL")
        addToggle(pItem, "Auto-detect Items", "Finds items from their pickup prompt", "ItemScan", rescanIf)
        addSection(pItem, "Per item settings")
        lists.item = newList(pItem)
        for _, l in ipairs(D.ITEM_LABELS) do addLabelRow("item", l) end
    end)

    safe("tab Objects", function()
        addSection(pObj, "Containers")
        addToggle(pObj, "Container ESP", "Toolboxes, drawers and cabinets", "ContESP", rescanIf)
        addToggle(pObj, "Container Highlight", "Overlay until they are opened", "ContHL", rescanIf)
        lists.container = newList(pObj)
        for _, l in ipairs(D.CONT_LABELS) do addLabelRow("container", l) end
        addSection(pObj, "Hiding spots")
        addToggle(pObj, "Hiding Spot ESP", "Name labels on wardrobes and lockers", "HideESP", rescanIf)
        addToggle(pObj, "Hiding Spot Highlight", "Overlay on hiding spots", "HideHL", rescanIf)
        lists.hide = newList(pObj)
        for _, l in ipairs(D.HIDE_LABELS) do addLabelRow("hide", l) end
        addSection(pObj, "Objectives and hazards")
        addToggle(pObj, "Objective ESP", "Generators, levers, valves, terminals, Gloombat eggs", "ObjESP", rescanIf)
        addToggle(pObj, "Objective Highlight", "Overlay on objectives and hazards", "ObjHL", rescanIf)
        lists.object = newList(pObj)
        addSection(pObj, "Anchors")
        addToggle(pObj, "Anchor Highlight", "Overlay on Anchor machines", "Anchor")
    end)

    safe("tab Floor 2", function()
        addSection(pFloor, "The Mines")
        addToggle(pFloor, "Bridge Fill", "Invisible floor over bridge gaps in rooms 141 to 150", "Bridge", setBridge)
        addDropdown(pFloor, "Bridge Mode", { "Follow", "Scan", "Link" }, "BridgeMode", function() setBridge(S.Bridge) end)
        addToggle(pFloor, "Show Bridge Parts", "Makes the bridge floor visible for checking", "BridgeShow", function() setBridge(S.Bridge) end)
        addToggle(pFloor, "Floor 2 Only", "Gamma and items only run on The Mines", "Floor2Only")
        addSection(pFloor, "Lighting")
        addToggle(pFloor, "Gamma (Full Light)", "No shadows, no dark effects, lights off", "Gamma", setGamma)
        addSection(pFloor, "Rooms")
        addAction(pFloor, "Skip Forward", "Teleports ahead by the skip amount", "+N", function() X.skipRooms(S.SkipAmount) end)
        addAction(pFloor, "Skip Back", "Teleports back by the skip amount", "-N", function() X.skipRooms(-S.SkipAmount) end)
        addAction(pFloor, "Next Room", "Teleports to the next room", "+1", function() X.skipRooms(1) end)
        addSlider(pFloor, "Skip Amount", "SkipAmount", 1, 25)
        addSlider(pFloor, "Go To Room", "GoToRoom", 1, 200)
        addAction(pFloor, "Teleport", "Teleports to the room set above", "Go", function() X.teleportToRoom(S.GoToRoom) end)
    end)

    safe("tab Player", function()
        addSection(pPlayer, "Movement")
        addToggle(pPlayer, "Custom Speed", "Off keeps your original speed", "SpeedOn", setSpeed)
        addSlider(pPlayer, "Speed Value", "SpeedValue", 0, 350)
        addToggle(pPlayer, "Noclip", "Walk through walls", "Noclip", setNoclip)
        addSection(pPlayer, "Camera")
        heavy(addToggle(pPlayer, "Freecam", "WASD move, Q and E down and up, mouse to look, Shift faster", "Freecam", setFreecam))
        heavy(addSlider(pPlayer, "Freecam Speed", "FreecamSpeed", 10, 200))
        addToggle(pPlayer, "Field of View", "Off keeps the game's field of view", "FovOn", setFov)
        addSlider(pPlayer, "FOV Value", "FovValue", 40, 120)
        addSection(pPlayer, "Interaction")
        addToggle(pPlayer, "Instant Interact", "Hold prompts trigger instantly", "Instant", function(on)
            sweepPrompts(not on)
        end)
        addToggle(pPlayer, "Interact Reach", "Longer reach for every prompt", "ReachOn", setReach)
        addSlider(pPlayer, "Reach Multiplier", "ReachMult", 1, 4, function() setReach(S.ReachOn) end)
        addSection(pPlayer, "Auto Item")
        addToggle(pPlayer, "Auto Item", "Opens containers and collects items in range", "AutoCollect", function(on)
            if on and type(fireproximityprompt) ~= "function" then
                notify("No fireproximityprompt, using fallback", "fpp")
            end
        end)
        addToggle(pPlayer, "Collect Items", "Pickups such as flashlights and fuses", "AutoItems")
        addToggle(pPlayer, "Open Containers", "Toolboxes, drawers and cabinets", "AutoConts")
        addToggle(pPlayer, "Collect Gold", "Coins and gold piles", "AutoGold")
        addToggle(pPlayer, "Only When Looking", "Needs the target in front of the camera", "AutoLook")
        addSlider(pPlayer, "Auto Item Range", "AutoRange", 8, 120)
        addSection(pPlayer, "Utilities")
        addToggle(pPlayer, "Time", "Shows a running timer from 0:00:00", "Time", setTimer)
        addAction(pPlayer, "Reset Time", "Back to 0:00:00", "Reset", function() resetTimer() end)
        addToggle(pPlayer, "Stats", "Draggable FPS and ping pill", "Stats", setStats)
        addToggle(pPlayer, "Anti AFK", "Stops the idle kick", "AntiAFK")
    end)

    safe("tab Flash", function()
        addSection(pFlash, "Performance")
        addToggle(pFlash, "Frame", "Reduces frame rate jitter", "Flash", function() refreshFlash() end)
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
        local function keyRow(title, sub, key)
            local row, btn = addAction(pSet, title, sub, (S[key] ~= "" and S[key]) or "None", function(b)
                listening = key
                b.Text = "Press key"
            end)
            keyButtons[key] = btn
            heavy(row)
        end
        addSection(pSet, "Interface")
        keyRow("Menu Key", "Click, then press a new key. Esc cancels", "MenuKey")
        addToggle(pSet, "Animations", "Fade and slide effects", "Anim")
        heavy(addToggle(pSet, "Background Blur", "Blurs the game while the menu is open", "Blur"))
        addAction(pSet, "Window Size", "Drag the corner grip to resize freely", "Reset", function()
            S.WinW = DEFAULTS.WinW
            S.WinH = DEFAULTS.WinH
            applyWinSize()
            scheduleSave()
        end)
        addSection(pSet, "Shortcuts")
        keyRow("Noclip Key", "Optional. Backspace clears it", "KeyNoclip")
        keyRow("Speed Key", "Optional. Backspace clears it", "KeySpeed")
        keyRow("Freecam Key", "Optional. Backspace clears it", "KeyFreecam")
        keyRow("Gamma Key", "Optional. Backspace clears it", "KeyGamma")
        addSection(pSet, "Colors")
        for _, c in ipairs({
            { "Monster Color", "ColMon" }, { "Item Color", "ColItem" }, { "Container Color", "ColCont" },
            { "Hiding Spot Color", "ColHide" }, { "Objective Color", "ColObj" },
        }) do
            addDropdown(pSet, c[1], D.PALETTE_ORDER, c[2], function() recolorAll() end)
        end
        addSection(pSet, "Rendering")
        addAction(pSet, "Test Styles", "Shows three test blocks in front of you", "Test", testStyles)
        addSection(pSet, "Device")
        addDropdown(pSet, "Device Mode", { "Auto", "PC", "Mobile" }, "DeviceMode", onDevice)
        infoLabel = addInfo(pSet, "")
        addSection(pSet, "Config")
        addAction(pSet, "Save Config", fsOk and "Also saved automatically" or "Not supported by this executor", "Save", function()
            notify(saveConfig() and "Config saved" or "Config saving is not supported", "cfg")
        end)
        addAction(pSet, "Load Config", nil, "Load", function()
            if loadConfig() then
                detectDevice()
                refreshAll()
                notify("Config loaded", "cfg")
            else
                notify("No saved config found", "cfg")
            end
        end)
        addAction(pSet, "Reset Config", "Restore default settings", "Reset", function()
            for k, v in pairs(DEFAULTS) do S[k] = deepCopy(v) end
            detectDevice()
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
    end)

    X.extendUI({
        newTab = newTab, addSection = addSection, addInfo = addInfo, addAction = addAction, addToggle = addToggle,
        addSlider = addSlider, addDropdown = addDropdown, tabButtons = tabButtons, pSet = pSet, key = S.MenuKey,
        closeMenu = function() if X.closeMenu then X.closeMenu() end end,
    })
    X.glass(win)
    selectTab("Home")
    applyDevice()
    refreshInfo()

    local function clampWin()
        local vp = viewport()
        local ap, sz = win.AbsolutePosition, win.AbsoluteSize
        local dx, dy = 0, 0
        if ap.Y < 0 then dy = -ap.Y end
        if ap.Y > vp.Y - 40 then dy = (vp.Y - 40) - ap.Y end
        if ap.X + sz.X < 120 then dx = 120 - (ap.X + sz.X) end
        if ap.X > vp.X - 120 then dx = (vp.X - 120) - ap.X end
        if dx ~= 0 or dy ~= 0 then
            win.Position = win.Position + UDim2.fromOffset(dx, dy)
        end
    end

    local dragging, dragStart, dragOrigin = false, nil, nil
    dragBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            dragOrigin = win.Position
        end
    end)

    local grip = Instance.new("TextButton")
    grip.AnchorPoint = Vector2.new(1, 1)
    grip.Position = UDim2.new(1, -8, 1, -8)
    grip.Size = UDim2.fromOffset(24, 24)
    grip.BackgroundTransparency = 1
    grip.Text = ""
    grip.AutoButtonColor = false
    grip.Parent = win
    local dots = { { 18, 18 }, { 18, 11 }, { 11, 18 }, { 18, 4 }, { 11, 11 }, { 4, 18 } }
    for _, d in ipairs(dots) do
        local dot = Instance.new("Frame")
        dot.Position = UDim2.fromOffset(d[1], d[2])
        dot.Size = UDim2.fromOffset(3, 3)
        dot.BackgroundColor3 = Color3.fromRGB(110, 110, 110)
        dot.BorderSizePixel = 0
        dot.Parent = grip
        corner(dot, 2)
    end

    local resizing, rsStart, rsSize = false, nil, nil
    grip.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            rsStart = i.Position
            rsSize = win.AbsoluteSize
        end
    end)

    connect(UserInputService.InputChanged, function(i)
        local moving = i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
        if not moving then return end
        if dragging then
            local d = i.Position - dragStart
            win.Position = UDim2.new(dragOrigin.X.Scale, dragOrigin.X.Offset + d.X, dragOrigin.Y.Scale, dragOrigin.Y.Offset + d.Y)
        elseif resizing then
            local vp = viewport()
            local d = i.Position - rsStart
            local ap = win.AbsolutePosition
            local w = math.clamp(rsSize.X + d.X, MIN_W, math.max(MIN_W, vp.X - ap.X))
            local h = math.clamp(rsSize.Y + d.Y, MIN_H, math.max(MIN_H, vp.Y - ap.Y))
            S.WinW = math.floor(w)
            S.WinH = math.floor(h)
            win.Size = UDim2.fromOffset(S.WinW, S.WinH)
        end
    end)

    connect(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                dragging = false
                clampWin()
                restPos = win.Position
            end
            if resizing then
                resizing = false
                scheduleSave()
            end
        end
    end)

    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        grip.Visible = not minimized
        applyWinSize()
    end)

    local blur
    pcall(function()
        blur = Instance.new("BlurEffect")
        blur.Name = "open2_blur"
        blur.Size = 0
        blur.Parent = workspace.CurrentCamera
    end)

    local isOpen = false
    local menuToken = 0

    local function setMenu(open)
        isOpen = open
        menuToken = menuToken + 1
        local token = menuToken
        local useBlur = blur ~= nil and S.Blur and allowed("Blur")
        if open then
            refreshInfo()
            win.Visible = true
            applyWinSize()
            win.Position = restPos
            clampWin()
            restPos = win.Position
            if S.Anim then
                win.GroupTransparency = 1
                win.Position = restPos + UDim2.fromOffset(0, 22)
                TweenService:Create(win, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                    { GroupTransparency = 0, Position = restPos }):Play()
            else
                win.GroupTransparency = 0
            end
            if useBlur then
                tween(blur, 0.3, { Size = 14 })
                overlay.Visible = true
                tween(overlay, 0.28, { BackgroundTransparency = 0.6 })
            end
        else
            if blur then tween(blur, 0.2, { Size = 0 }) end
            tween(overlay, 0.2, { BackgroundTransparency = 1 })
            task.delay(0.24, function()
                if token == menuToken then overlay.Visible = false end
            end)
            if S.Anim then
                local tw = tween(win, 0.2, { GroupTransparency = 1, Position = restPos + UDim2.fromOffset(0, 14) })
                tw.Completed:Connect(function()
                    if token == menuToken then
                        win.Visible = false
                        win.Position = restPos
                    end
                end)
            else
                win.Visible = false
            end
        end
        setMenuOpen(open)
        if X.onMenu then X.onMenu(open) end
    end
    X.openMenu = function() setMenu(true) end
    X.closeMenu = function() setMenu(false) end

    local function toggleMenu() setMenu(not isOpen) end

    closeBtn.MouseButton1Click:Connect(function() setMenu(false) end)

    connect(UserInputService.InputBegan, function(i)
        if listening then
            if i.UserInputType == Enum.UserInputType.Keyboard then
                local key = listening
                listening = nil
                local kc = i.KeyCode
                if kc == Enum.KeyCode.Escape then
                    local keep = S[key]
                    S[key] = keep
                elseif (kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete) and key ~= "MenuKey" then
                    S[key] = ""
                else
                    S[key] = kc.Name
                end
                scheduleSave()
                local b = keyButtons[key]
                if b then b.Text = (S[key] ~= "" and S[key]) or "None" end
            end
            return
        end
        if UserInputService:GetFocusedTextBox() ~= nil then return end
        if X.handleKeybind(i.KeyCode) then return end
        if i.KeyCode == menuKeyCode() then
            toggleMenu()
        elseif i.KeyCode.Name == S.IslandKey and not isOpen and X.setIsland then
            X.setIsland(not X.islandOpen)
        end
    end)

    if not UserInputService.KeyboardEnabled then
        local mb = Instance.new("TextButton")
        mb.Size = UDim2.fromOffset(70, 32)
        mb.Position = UDim2.new(0, 10, 0.5, -16)
        mb.BackgroundColor3 = BLACK
        mb.BackgroundTransparency = 0.1
        mb.AutoButtonColor = false
        mb.Text = "open2"
        mb.TextColor3 = WHITE
        mb.Font = Enum.Font.Nunito
        mb.TextSize = 14
        mb.Parent = gui
        corner(mb, 16)
        outline(mb, Color3.fromRGB(50, 50, 50))
        mb.MouseButton1Click:Connect(toggleMenu)
    end

    local cam = workspace.CurrentCamera
    if cam then
        connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
            applyWinSize()
            clampWin()
        end)
    end

    labelHook = function(kind, label)
        addLabelRow(kind, label)
    end
    for _, e in pairs(tracked) do addLabelRow(e.kind, e.name) end

    return blur
end

;(function()
    local LogService = game:GetService("LogService")
    local GuiService = game:GetService("GuiService")
    local camera = function() return workspace.CurrentCamera end

    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        if parent then o.Parent = parent end
        return o
    end
    local function round(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
    local function tw(o, t, props, style, dir)
        local x = TweenService:Create(o, TweenInfo.new(S.Anim and t or 0, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
        x:Play()
        return x
    end
    local function shadow(o)
        pcall(function()
            local s = Instance.new("UIShadow")
            pcall(function() s.BlurRadius = UDim.new(0, 24) end)
            pcall(function() s.Transparency = 0.55 end)
            s.Parent = o
        end)
    end
    local function glass(o, r, tr)
        o.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
        o.BackgroundTransparency = tr or 0.22
        o.BorderSizePixel = 0
        round(o, r)
        local st = mk("UIStroke", { Color = WHITE, Thickness = 1.2, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
        mk("UIGradient", { Rotation = 60, Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.35, 0.75),
            NumberSequenceKeypoint.new(0.75, 0.9), NumberSequenceKeypoint.new(1, 0.45),
        }) }, st)
        shadow(o)
        return st
    end
    local function text(parent, str, size, props)
        local l = mk("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = str, TextSize = size, TextColor3 = WHITE }, parent)
        for k, v in pairs(props or {}) do l[k] = v end
        return l
    end
    local function button(parent, str, props)
        local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, Text = str, TextSize = 13,
            TextColor3 = WHITE, BackgroundColor3 = Color3.fromRGB(70, 70, 82), BackgroundTransparency = 0.35 }, parent)
        for k, v in pairs(props or {}) do b[k] = v end
        round(b, 14)
        local sc = mk("UIScale", {}, b)
        b.MouseEnter:Connect(function() tw(sc, 0.18, { Scale = 1.05 }, Enum.EasingStyle.Back) end)
        b.MouseLeave:Connect(function() tw(sc, 0.18, { Scale = 1 }) end)
        b.MouseButton1Down:Connect(function() tw(sc, 0.08, { Scale = 0.92 }) end)
        b.MouseButton1Up:Connect(function() tw(sc, 0.3, { Scale = 1.05 }, Enum.EasingStyle.Back) end)
        return b
    end
    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    local function draggable(handle, target, done)
        local from, origin
        handle.InputBegan:Connect(function(i)
            if isPress(i) then from, origin = i.Position, target.Position end
        end)
        connect(UserInputService.InputChanged, function(i)
            if from and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - from
                target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
            end
        end)
        connect(UserInputService.InputEnded, function(i)
            if from and isPress(i) then
                from = nil
                if done then done(target.Position) end
            end
        end)
    end

    pcall(function()
        connect(LogService.MessageOut, function(msg, kind)
            if (kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning) and msg:find("open2", 1, true) then
                X.log(msg)
            end
        end)
    end)

    local SH_KEYS = { "ShBloom", "ShSoft", "ShReflect", "ShSat", "ShContrast", "ShExposure", "ShRays", "ShHaze" }
    local PRESETS = {
        Soft = { 25, 60, 40, 10, 5, 0, 10, 20 },
        Realistic = { 40, 20, 100, 8, 15, 0, 25, 25 },
        Cinematic = { 55, 35, 80, -10, 30, -5, 35, 40 },
        Vivid = { 60, 30, 60, 45, 20, 5, 30, 10 },
        Glow = { 100, 50, 70, 20, 10, 0, 45, 30 },
    }
    local shSaved, shObjs
    local function shOff()
        if shObjs then
            for _, o in ipairs(shObjs) do pcall(function() o:Destroy() end) end
            shObjs = nil
        end
        if shSaved then
            for k, v in pairs(shSaved) do pcall(function() Lighting[k] = v end) end
            shSaved = nil
        end
    end
    local function shApply()
        if not shSaved then
            shSaved = {}
            for _, k in ipairs({ "GlobalShadows", "ShadowSoftness", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation" }) do
                pcall(function() shSaved[k] = Lighting[k] end)
            end
        end
        if not shObjs then
            shObjs = {
                mk("BloomEffect", { Name = "open2_sh_bloom" }, Lighting),
                mk("ColorCorrectionEffect", { Name = "open2_sh_color" }, Lighting),
                mk("SunRaysEffect", { Name = "open2_sh_rays" }, Lighting),
            }
            if not Lighting:FindFirstChildOfClass("Atmosphere") then
                shObjs[4] = mk("Atmosphere", { Name = "open2_sh_air", Density = 0.25 }, Lighting)
            end
        end
        local b, c, r = shObjs[1], shObjs[2], shObjs[3]
        b.Intensity, b.Size, b.Threshold = S.ShBloom / 70, 24 + S.ShBloom / 4, 1.6 - S.ShBloom / 130
        c.Saturation, c.Contrast = S.ShSat / 100, S.ShContrast / 100
        r.Intensity = S.ShRays / 200
        if shObjs[4] then shObjs[4].Haze = S.ShHaze / 25 end
        pcall(function()
            Lighting.GlobalShadows = true
            Lighting.ShadowSoftness = S.ShSoft / 100
            Lighting.EnvironmentDiffuseScale = S.ShReflect / 100
            Lighting.EnvironmentSpecularScale = S.ShReflect / 100
            Lighting.ExposureCompensation = S.ShExposure / 50
        end)
    end
    X.shader = function(on)
        S.Shader = on and true or false
        if not on then
            shOff()
            return
        end
        if S.Gamma then S.Gamma = false; setGamma(false) end
        if S.Flash then S.Flash = false; refreshFlash() end
        shApply()
    end
    local function preset(name)
        local p = PRESETS[name]
        if not p then return end
        S.ShPreset = name
        for i, k in ipairs(SH_KEYS) do S[k] = p[i] end
        if S.Shader then shApply() end
        if X.repaint then X.repaint() end
    end

    local followPad
    local lastGround
    connect(RunService.Heartbeat, function()
        local room = readCurrentRoom()
        local active = S.Bridge and S.BridgeMode == "Follow" and room and room >= K.BRIDGE_MIN - 1 and room <= K.BRIDGE_MAX + 1
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local hum = getHum()
        if not (active and root and hum) then
            if followPad then followPad:Destroy(); followPad = nil end
            lastGround = nil
            return
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LP.Character, hlHolder, followPad }
        params.RespectCanCollide = true
        local feet = hum.HipHeight + root.Size.Y / 2
        local hit = workspace:Raycast(root.Position, Vector3.new(0, -(feet + 2.5), 0), params)
        if hit then
            lastGround = hit.Position.Y
            if followPad then followPad.CanCollide = false end
        elseif lastGround and root.Position.Y - feet > lastGround - 3 then
            if not followPad or not followPad.Parent then
                followPad = mk("Part", { Name = "open2_follow", Anchored = true, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(10, 1, 10) }, workspace)
            end
            followPad.Transparency = S.BridgeShow and 0.6 or 1
            followPad.CanCollide = true
            followPad.CFrame = CFrame.new(root.Position.X, lastGround - 0.5, root.Position.Z)
        end
    end)

    local function moveTo(cf)
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then notify("No character", "tp"); return false end
        pcall(function() LP:RequestStreamAroundAsync(cf.Position, 3) end)
        pcall(function()
            local hum = getHum()
            if hum and hum.SeatPart then hum.Sit = false end
        end)
        root.Anchored = true
        char:PivotTo(cf)
        root.AssemblyLinearVelocity = Vector3.new()
        root.AssemblyAngularVelocity = Vector3.new()
        task.wait(0.25)
        root.Anchored = false
        return true
    end
    X.teleportToRoom = function(n)
        local cr = workspace:FindFirstChild("CurrentRooms")
        local best, bestN
        for _, r in ipairs(cr and cr:GetChildren() or {}) do
            local v = tonumber(r.Name)
            if v and (not bestN or math.abs(v - n) < math.abs(bestN - n)) then best, bestN = r, v end
        end
        if not best then notify("No rooms are loaded", "tp"); return end
        local cf
        local entry = best:FindFirstChild("RoomEntrance", true) or best:FindFirstChild("RoomExit", true)
        if entry and entry:IsA("BasePart") then
            cf = CFrame.new(entry.Position + entry.CFrame.LookVector * 4 + Vector3.new(0, 3, 0))
        else
            local door = best:FindFirstChild("Door")
            local ok, p = pcall(function() return (door or best):GetPivot() end)
            if not ok then notify("Room has no position", "tp"); return end
            cf = CFrame.new(p.Position + Vector3.new(0, 4, 0))
        end
        if moveTo(cf) then
            notify(bestN == n and ("Teleported to room " .. n) or ("Room " .. n .. " not generated yet, went to " .. bestN), "tp")
        end
    end
    X.teleportDoor = function()
        local cr = workspace:FindFirstChild("CurrentRooms")
        local n = readCurrentRoom()
        local room = cr and n and cr:FindFirstChild(tostring(n))
        local door = room and room:FindFirstChild("Door")
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not (door and root) then notify("No door found in the current room", "tp"); return end
        local part = getAnchor(door)
        if not part then notify("Door is not streamed in yet", "tp"); return end
        local look = part.CFrame.LookVector
        if (root.Position - part.Position):Dot(look) < 0 then look = -look end
        local pos = part.Position + Vector3.new(look.X, 0, look.Z) * 4
        if moveTo(CFrame.lookAt(pos, Vector3.new(part.Position.X, pos.Y, part.Position.Z))) then
            notify("Teleported to the door", "tp")
        end
    end

    local FEATURES = {
        { "MonESP", "Monsters" }, { "ItemESP", "Items" },
        { "DoorESP", "Doors", function() setDoorsVisible() end }, { "Gamma", "Gamma", function(v) setGamma(v) end },
        { "Shader", "Shader", function(v) X.shader(v) end }, { "SpeedOn", "Speed", function(v) setSpeed(v) end },
        { "Noclip", "Noclip", function(v) setNoclip(v) end }, { "Freecam", "Freecam", function(v) setFreecam(v) end },
        { "Bridge", "Bridge", function(v) setBridge(v) end }, { "AutoCollect", "Auto Item" },
        { "Time", "Timer", function(v) setTimer(v) end }, { "Stats", "FPS / ms", function(v) setStats(v) end },
    }

    local island = mk("CanvasGroup", { Name = "Island", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -90),
        Size = UDim2.fromOffset(380, 150), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 20, Active = true }, gui)
    local islandStroke = glass(island, 30, 0.16)
    local islandScale = mk("UIScale", {}, island)
    local islandBlur
    pcall(function() islandBlur = mk("BlurEffect", { Name = "open2_islandBlur", Size = 0 }, camera()) end)

    local pill = mk("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", Visible = false }, island)
    local pillText = text(pill, "open2", 13, { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0) })
    local panel = mk("Frame", { Size = UDim2.new(1, 0, 0, 286), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false }, island)
    local title = text(panel, "", 22, { Position = UDim2.fromOffset(22, 14), Size = UDim2.fromOffset(200, 26), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold })
    local sub = text(panel, "", 12, { Position = UDim2.fromOffset(22, 42), Size = UDim2.new(1, -44, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.35 })
    local grid = mk("Frame", { Position = UDim2.fromOffset(18, 70), Size = UDim2.new(1, -36, 0, 156), BackgroundTransparency = 1 }, panel)
    mk("UIGridLayout", { CellSize = UDim2.new(0.25, -8, 0, 46), CellPadding = UDim2.fromOffset(10, 9), SortOrder = Enum.SortOrder.LayoutOrder }, grid)

    local tiles = {}
    local function paintTiles()
        for _, t in ipairs(tiles) do
            local on = S[t.key]
            tw(t.b, 0.25, { BackgroundColor3 = on and Color3.fromRGB(245, 245, 250) or Color3.fromRGB(70, 70, 82), BackgroundTransparency = on and 0.05 or 0.45 })
            t.b.TextColor3 = on and BLACK or WHITE
        end
    end
    X.setFeature = function(key, value)
        for _, f in ipairs(FEATURES) do
            if f[1] == key then
                if MOBILE and key == "Freecam" then notify("Freecam is PC only", "pc"); return end
                S[key] = value
                if f[3] then safe("feature " .. key, f[3], value) end
                reconcile()
                if X.repaint then X.repaint() end
                paintTiles()
                scheduleSave()
                return
            end
        end
    end
    for i, f in ipairs(FEATURES) do
        local b = button(grid, f[2], { LayoutOrder = i })
        tiles[i] = { b = b, key = f[1] }
        b.MouseButton1Click:Connect(function() X.setFeature(f[1], not S[f[1]]) end)
    end

    local bottom = mk("Frame", { Position = UDim2.fromOffset(18, 236), Size = UDim2.new(1, -36, 0, 36), BackgroundTransparency = 1 }, panel)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center }, bottom)
    local function action(str, fn)
        local b = button(bottom, str, { Size = UDim2.new(0.25, -6, 1, 0) })
        b.MouseButton1Click:Connect(function() task.spawn(safe, str, fn) end)
        return b
    end
    action("Next Door", function() X.teleportDoor() end)
    local presetBtn = action("Look", function()
        local order = { "Soft", "Realistic", "Cinematic", "Vivid", "Glow" }
        local i = table.find and table.find(order, S.ShPreset) or 1
        preset(order[(i or 1) % #order + 1])
        notify("Shader look: " .. S.ShPreset, "look")
    end)

    local function fit()
        local c = camera()
        local vp = c and c.ViewportSize or Vector2.new(1280, 720)
        islandScale.Scale = math.min(1, (vp.X - 16) / 520, (vp.Y - 16) / 310)
    end
    local islandToken = 0
    local function mouseSync()
        updateMouseBinding()
    end
    local modal = mk("TextButton", { Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, Visible = false }, gui)
    X.setIsland = function(open)
        if X.booting then return end
        if open and X.menuShown then return end
        X.islandOpen = open
        islandToken = islandToken + 1
        local token = islandToken
        modal.Visible = open or X.termOpen or false
        mouseSync()
        fit()
        if open then
            pill.Visible = false
            panel.Visible = true
            panel.Position = UDim2.fromOffset(0, -40)
            paintTiles()
            tw(island, 0.55, { Size = UDim2.fromOffset(520, 286), Position = UDim2.new(0.5, 0, 0, 12), BackgroundTransparency = 0.18 }, Enum.EasingStyle.Back)
            tw(panel, 0.5, { Position = UDim2.fromOffset(0, 0) })
            if islandBlur and S.Blur and not MOBILE then tw(islandBlur, 0.4, { Size = 18 }) end
            for i, t in ipairs(tiles) do
                local sc = t.b:FindFirstChildOfClass("UIScale")
                sc.Scale = 0.4
                task.delay(i * 0.025, function()
                    if token == islandToken then tw(sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back) end
                end)
            end
        else
            if islandBlur then tw(islandBlur, 0.3, { Size = 0 }) end
            tw(panel, 0.25, { Position = UDim2.fromOffset(0, -30) })
            tw(island, 0.4, { Size = UDim2.fromOffset(250, 38), Position = UDim2.new(0.5, 0, 0, 8), BackgroundTransparency = 0.08 })
            task.delay(S.Anim and 0.18 or 0, function()
                if token == islandToken then panel.Visible = false; pill.Visible = true end
            end)
        end
    end
    X.onMenu = function(open)
        X.menuShown = open
        if X.booting then return end
        if open then
            if X.islandOpen then X.setIsland(false) end
            tw(island, 0.3, { Position = UDim2.new(0.5, 0, 0, -60) })
        else
            tw(island, 0.45, { Position = UDim2.new(0.5, 0, 0, 8) }, Enum.EasingStyle.Back)
        end
    end
    pill.MouseButton1Click:Connect(function() X.setIsland(true) end)
    action("Menu", function() if X.openMenu then X.openMenu() end end)
    action("Close  " .. (S.IslandKey or "H"), function() X.setIsland(false) end)

    local alertUntil = 0
    X.islandAlert = function(msg)
        if X.booting or X.islandOpen or X.menuShown then return end
        alertUntil = os.clock() + 2.5
        pillText.Text = msg
        tw(island, 0.45, { Size = UDim2.fromOffset(360, 38) }, Enum.EasingStyle.Back)
    end

    local frames, acc, fps, ping = 0, 0, 0, 0
    connect(RunService.RenderStepped, function(dt)
        frames, acc = frames + 1, acc + dt
        if acc < 0.5 then return end
        fps = math.floor(frames / acc + 0.5)
        frames, acc = 0, 0
        pcall(function() ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
        X.fps, X.ping = fps, ping
        if S.Shader and (S.Gamma or S.Flash) then S.Shader = false; shOff() end
        local room = tostring(readCurrentRoom() or "-")
        title.Text = os.date("%H:%M")
        sub.Text = "Room " .. room .. "   •   " .. fps .. " FPS   •   " .. ping .. " ms   •   " .. deviceName
        presetBtn.Text = "Look: " .. S.ShPreset
        if X.islandOpen then paintTiles() end
        if os.clock() > alertUntil and not X.islandOpen and not X.booting then
            pillText.Text = "●  open2   |   Room " .. room .. "   |   " .. os.date("%H:%M")
            if island.Size.X.Offset == 360 then tw(island, 0.4, { Size = UDim2.fromOffset(250, 38) }) end
        end
    end)

    local term = mk("Frame", { Name = "Terminal", Size = UDim2.fromOffset(580, 360), Position = UDim2.new(0.5, -290, 0.5, -180), Visible = false, ZIndex = 30, Active = true }, gui)
    glass(term, 20, 0.08)
    local bar = mk("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, term)
    text(bar, "Terminal", 14, { Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(120, 38), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold })
    draggable(bar, term)
    local scroll = mk("ScrollingFrame", { Position = UDim2.fromOffset(12, 44), Size = UDim2.new(1, -24, 1, -56), BackgroundColor3 = BLACK, BackgroundTransparency = 0.3,
        BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY }, term)
    round(scroll, 12)
    local out = mk("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(8, 6), AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.Code, TextSize = 13, TextColor3 = Color3.fromRGB(190, 255, 200), TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, ClearTextOnFocus = false, TextEditable = false, MultiLine = true, TextWrapped = true, Text = "Press Run to start the check." }, scroll)
    local lines = {}
    local function flush()
        while #lines > 400 do table.remove(lines, 1) end
        out.Text = table.concat(lines, "\n", math.max(1, #lines - 220))
    end
    local function write(s) lines[#lines + 1] = s end

    local function check(emit)
        local pass, warnN, fail = 0, 0, 0
        local function line(level, name, detail)
            if level == "PASS" then pass = pass + 1 elseif level == "WARN" then warnN = warnN + 1 elseif level == "FAIL" then fail = fail + 1 end
            emit(level, "[" .. level .. "] " .. name .. (detail and (" - " .. tostring(detail)) or ""))
        end
        local function test(name, fn, soft)
            local ok, good, detail = pcall(fn)
            if not ok then line(soft and "WARN" or "FAIL", name, good)
            elseif good == false then line(soft and "WARN" or "FAIL", name, detail)
            else line("PASS", name, detail) end
        end
        test("Core functions", function()
            local list = { reconcile = reconcile, addEntry = addEntry, fullSweep = fullSweep, setGamma = setGamma, setSpeed = setSpeed,
                setNoclip = setNoclip, setFreecam = setFreecam, setFov = setFov, setBridge = setBridge, setTimer = setTimer,
                setStats = setStats, setReach = setReach, autoStep = autoStep, promptScan = promptScan, notify = notify }
            local missing = {}
            for k, v in pairs(list) do if type(v) ~= "function" then missing[#missing + 1] = k end end
            return #missing == 0, table.concat(missing, ", ")
        end)
        test("UI objects", function() return gui.Parent ~= nil and holder.Parent ~= nil and hlHolder.Parent ~= nil, parentKind end)
        test("Monster name rules", function()
            local good = classify("RushMoving") == "Rush" and classify("GrumbleRig") == "Grumble" and not classify("SeekDem") and not classify("FigurePipe")
            return good
        end)
        test("Item blacklist", function() return blacklisted("GoldPile") and not blacklisted("Flashlight") end)
        test("Config encode", function() return type(HttpService:JSONDecode(HttpService:JSONEncode(S))) == "table" end)
        for _, c in ipairs({ "Highlight", "BoxHandleAdornment", "BlurEffect", "BloomEffect", "Part" }) do
            test("Create " .. c, function() Instance.new(c):Destroy() return true end)
        end
        test("Native UIShadow", function() Instance.new("UIShadow"):Destroy() return true end, true)
        for name, v in pairs({ fireproximityprompt = fireproximityprompt, writefile = writefile, setclipboard = setclipboard or toclipboard, gethui = gethui }) do
            test("Executor " .. name, function() return type(v) == "function", "not available" end, true)
        end
        test("Device", function() return true, deviceName .. " (mode " .. S.DeviceMode .. ")" end)
        test("Rooms folder", function()
            local cr = workspace:FindFirstChild("CurrentRooms")
            return cr ~= nil, cr and (#cr:GetChildren() .. " rooms, latest " .. tostring(readCurrentRoom())) or "CurrentRooms missing"
        end, true)
        test("Floor", function() return true, isFloor2() and "Mines rules active" or "not the Mines" end)
        test("ESP visuals", function()
            local total, missing, nolabel, kinds = 0, {}, 0, {}
            for _, e in pairs(tracked) do
                total = total + 1
                kinds[e.kind] = (kinds[e.kind] or 0) + 1
                if not e.bb then nolabel = nolabel + 1
                elseif e.want and not (e.hl or e.sb or (e.chams and #e.chams > 0)) then missing[#missing + 1] = e.name end
            end
            local d = {}
            for k, v in pairs(kinds) do d[#d + 1] = k .. "=" .. v end
            d = total .. " tracked " .. table.concat(d, " ") .. ", waiting for parts " .. nolabel
            if #missing > 0 then return false, d .. ", no highlight on: " .. table.concat(missing, ", ", 1, math.min(#missing, 10)) end
            return true, d
        end)
        test("Highlight slots", function()
            local mine, other = 0, 0
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("Highlight") and d.Enabled then
                    if d.Parent == hlHolder then mine = mine + 1 else other = other + 1 end
                end
            end
            return mine + other <= 31, "script " .. mine .. ", game " .. other .. ", engine limit 31"
        end, true)
        test("Door labels", function()
            local n = 0
            for _ in pairs(doors) do n = n + 1 end
            return not S.DoorESP or n > 0, n .. " doors"
        end, true)
        test("Gamma", function()
            if not (S.Gamma and isFloor2()) then return true, "off or not on Mines" end
            return Lighting.GlobalShadows == false and Lighting.Brightness == 2, "brightness " .. Lighting.Brightness
        end)
        test("Shader", function()
            if not S.Shader then return true, "off" end
            return shObjs ~= nil and shObjs[1].Parent == Lighting, S.ShPreset
        end)
        test("Speed", function()
            local h = getHum()
            if not S.SpeedOn then return true, "off" end
            return h ~= nil and h.WalkSpeed == S.SpeedValue, "walkspeed " .. tostring(h and h.WalkSpeed)
        end)
        test("Noclip", function()
            local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            return true, S.Noclip and ("on, root collide " .. tostring(root and root.CanCollide)) or "off"
        end)
        test("Freecam", function() return S.Freecam == fc.active, "setting " .. tostring(S.Freecam) .. ", active " .. tostring(fc.active) end)
        test("Field of view", function() return not S.FovOn or math.abs(camera().FieldOfView - S.FovValue) < 1 end)
        test("Bridge", function() return true, S.Bridge and ("mode " .. S.BridgeMode .. (followPad and ", pad active" or "")) or "off" end)
        test("Auto Item", function() return not S.AutoCollect or type(fireproximityprompt) == "function", S.AutoCollect and "on" or "off" end, true)
        test("Teleport", function()
            local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local cr = workspace:FindFirstChild("CurrentRooms")
            local room = cr and cr:FindFirstChild(tostring(readCurrentRoom()))
            return root ~= nil and room ~= nil and room:FindFirstChild("Door") ~= nil, "needs character, current room and Door"
        end, true)
        test("Island", function() return island.Parent == gui end)
        test("Performance", function() return fps >= 30 or fps == 0, fps .. " FPS, " .. ping .. " ms" end, true)
        test("Runtime errors", function() return #X.errors == 0, #X.errors .. " logged" end)
        for _, e in ipairs(X.errors) do emit("INFO", "    " .. e) end
        return pass, warnN, fail
    end

    local live, running2, runBtn, liveBtn = false, false, nil, nil
    local seen = {}
    local function full()
        if running2 then return end
        running2 = true
        lines, seen = {}, {}
        write("open2 " .. K.VERSION .. " report  " .. os.date("%Y-%m-%d %H:%M:%S"))
        local exec = "unknown"
        pcall(function() exec = table.concat({ identifyexecutor() }, " ") end)
        write("PlaceId " .. tostring(game.PlaceId) .. " | executor " .. exec .. " | Rosemary/Delta compatible checks")
        local p, w, f = check(function(level, s)
            write(s)
            seen[s:match("^%[%u+%] [^%-]+") or s] = level
            flush()
            task.wait(0.03)
        end)
        write("RESULT: " .. p .. " pass, " .. w .. " warn, " .. f .. " fail")
        write("Note: this checks runtime state. Look at the screen to judge visuals.")
        flush()
        running2 = false
    end
    local function setLive(v)
        live = v
        if liveBtn then liveBtn.Text = live and "Live: ON" or "Live: OFF" end
    end
    local function tbtn(str, x, fn)
        local b = button(term, str, { Position = UDim2.new(1, x, 0, 6), Size = UDim2.fromOffset(74, 28), ZIndex = 31 })
        b.MouseButton1Click:Connect(function() task.spawn(safe, "terminal " .. str, fn) end)
        return b
    end
    runBtn = tbtn("Run", -404, function() full(); setLive(true) end)
    liveBtn = tbtn("Live: OFF", -324, function() setLive(not live) end)
    tbtn("Copy", -244, function()
        local all = table.concat(lines, "\n")
        local clip = setclipboard or toclipboard
        if clip then
            clip(all)
            notify("Report copied", "copy")
        else
            out.Text = all
            out:CaptureFocus()
            out.SelectionStart, out.CursorPosition = 1, #all + 1
            notify("Press Ctrl+C to copy", "copy")
        end
    end)
    tbtn("Clear", -164, function() lines = {}; flush() end)
    local function setTerm(open)
        X.termOpen = open
        term.Visible = open
        modal.Visible = open or X.islandOpen or false
        mouseSync()
        if open then
            local c = camera()
            local sc = term:FindFirstChildOfClass("UIScale") or mk("UIScale", {}, term)
            local target = c and math.min(1, (c.ViewportSize.X - 16) / 580) or 1
            sc.Scale = target * 0.8
            tw(sc, 0.4, { Scale = target }, Enum.EasingStyle.Back)
        else
            setLive(false)
        end
    end
    tbtn("Close", -84, function() setTerm(false) end)
    task.spawn(function()
        while running do
            task.wait(5)
            if live and term.Visible and not running2 then
                local changes = 0
                check(function(level, s)
                    local key = s:match("^%[%u+%] [^%-]+")
                    if key then
                        key = key:gsub("^%[%u+%]", "")
                        local full_ = "[" .. level .. "]" .. key
                        if level ~= "PASS" and seen[key] ~= level then
                            write(os.date("%H:%M:%S ") .. s)
                            changes = changes + 1
                        elseif level == "PASS" and seen[key] and seen[key] ~= "PASS" then
                            write(os.date("%H:%M:%S ") .. "recovered " .. full_)
                            changes = changes + 1
                        end
                        seen[key] = level
                    end
                end)
                if changes > 0 then flush() end
            end
        end
    end)

    X.extendUI = function(u)
        local home = u.newTab("Home")
        u.tabButtons.Home.LayoutOrder = -1
        u.addSection(home, "Welcome")
        u.addInfo(home, "Hi " .. LP.DisplayName .. ".  " .. u.key .. " opens this menu, " .. S.IslandKey .. " opens the Dynamic Island and frees the mouse.")
        local status = u.addInfo(home, "")
        u.addSection(home, "Quick actions")
        u.addAction(home, "Dynamic Island", "Close the menu and open it", "Open", function() u.closeMenu(); X.setIsland(true) end)
        u.addAction(home, "Next Door", "Teleport in front of the current door", "Go", function() X.teleportDoor() end)
        u.addAction(home, "Health Check", "Open the terminal", "Open", function() setTerm(true) end)
        u.addSection(home, "New in V4")
        u.addInfo(home, "Dynamic Island, shader looks, terminal self-check, FPS/ms pill you can drag, Follow bridge mode, Auto highlight style.")
        task.spawn(function()
            while running do
                local n = 0
                for _ in pairs(tracked) do n = n + 1 end
                status.Text = "Room " .. tostring(readCurrentRoom() or "-") .. "  |  " .. n .. " objects tracked  |  " .. (X.fps or 0) .. " FPS"
                task.wait(1)
            end
        end)

        local sh = u.newTab("Shader")
        u.tabButtons.Shader.LayoutOrder = 0
        u.addSection(sh, "Realistic lighting")
        u.addToggle(sh, "Shader", "Shadows, reflections, glow. Turns Gamma off", "Shader", X.shader)
        u.addDropdown(sh, "Look", { "Soft", "Realistic", "Cinematic", "Vivid", "Glow" }, "ShPreset", preset)
        for _, d in ipairs({
            { "Glow (Bloom)", "ShBloom", 0, 100 }, { "Shadow Softness", "ShSoft", 0, 100 }, { "Reflection", "ShReflect", 0, 100 },
            { "Saturation", "ShSat", -50, 100 }, { "Contrast", "ShContrast", -20, 60 }, { "Exposure", "ShExposure", -50, 50 },
            { "Sun Rays", "ShRays", 0, 100 }, { "Haze", "ShHaze", 0, 100 },
        }) do
            u.addSlider(sh, d[1], d[2], d[3], d[4], function() if S.Shader then shApply() end end)
        end
        u.addAction(sh, "Future Lighting", "Best shadows, only if the executor allows it", "Try", function()
            local ok = sethiddenproperty and pcall(sethiddenproperty, Lighting, "Technology", Enum.Technology.Future)
            notify(ok and "Future lighting requested" or "Not supported here", "future")
        end)

        u.addSection(u.pSet, "Terminal")
        u.addAction(u.pSet, "Terminal", "Run a full check and copy the report", "Open", function() setTerm(true) end)
    end

    X.glass = function(win)
        win.BackgroundColor3 = C.BG
        win.BackgroundTransparency = 0.2
        local function soften(o)
            if o:IsA("Frame") and (o.BackgroundColor3 == C.ROW or o.BackgroundColor3 == C.SIDE) then
                o.BackgroundTransparency = 0.4
            elseif o:IsA("UIStroke") then
                o.Color, o.Transparency = WHITE, 0.86
            end
        end
        for _, o in ipairs(win:GetDescendants()) do soften(o) end
        connect(win.DescendantAdded, function(o) task.defer(soften, o) end)
        shadow(win)
    end

    X.boot = function(start)
        X.booting = true
        local head = text(island, "Please wait a moment...", 19, { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 24), Font = Enum.Font.GothamBold })
        local step = text(island, "Checking", 12, { Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 0, 18), TextTransparency = 0.35 })
        local track = mk("Frame", { Position = UDim2.new(0, 34, 0, 100), Size = UDim2.new(1, -68, 0, 8), BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0 }, island)
        round(track, 4)
        local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, track)
        round(fill, 4)
        local shine = mk("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 180, 255)),
            ColorSequenceKeypoint.new(0.5, WHITE), ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 140, 255)) }) }, fill)
        shine.Offset = Vector2.new(-1, 0)
        TweenService:Create(shine, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = Vector2.new(1, 0) }):Play()
        islandScale.Scale = 0.6
        tw(islandScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
        if islandBlur then tw(islandBlur, 0.5, { Size = 20 }) end
        task.spawn(function()
            local count = 0
            safe("boot check", function()
                check(function(_, s)
                    count = count + 1
                    step.Text = s:sub(1, 55)
                    tw(fill, 0.15, { Size = UDim2.new(math.min(count / 36, 0.85), 0, 1, 0) })
                    task.wait(0.05)
                end)
            end)
            step.Text = "Loading features"
            safe("start", start)
            if S.Shader then safe("shader", X.shader, true) end
            task.wait(0.8)
            local p, w, f = 0, 0, 0
            safe("boot verify", function() p, w, f = check(function() end) end)
            step.Text = p .. " passed, " .. w .. " warnings, " .. f .. " failed"
            tw(fill, 0.3, { Size = UDim2.new(1, 0, 1, 0) })
            task.wait(0.7)
            for _, o in ipairs({ head, step }) do tw(o, 0.25, { TextTransparency = 1 }) end
            tw(track, 0.25, { BackgroundTransparency = 1 })
            tw(fill, 0.25, { BackgroundTransparency = 1 })
            if islandBlur then tw(islandBlur, 0.6, { Size = 0 }) end
            fit()
            tw(island, 0.8, { Size = UDim2.fromOffset(250, 38), Position = UDim2.new(0.5, 0, 0, 8), BackgroundTransparency = 0.08 }, Enum.EasingStyle.Back, Enum.EasingDirection.InOut)
            task.wait(0.8)
            head:Destroy(); step:Destroy(); track:Destroy()
            X.booting = false
            pill.Visible = true
            if X.menuShown then X.onMenu(true) end
            notify("open2 " .. K.VERSION .. " ready - " .. S.MenuKey .. " menu, " .. S.IslandKey .. " island", "loaded")
        end)
    end

    X.cleanup = function()
        shOff()
        if followPad then followPad:Destroy() end
        if islandBlur then islandBlur:Destroy() end
        X.islandOpen, X.termOpen = false, false
        updateMouseBinding()
    end
end)()

local uiBlur

genv.open2_unload = function()
    pcall(saveConfig)
    running = false
    genv.open2_unload = nil
    S.Gamma = false
    S.Flash = false
    S.Bridge = false
    S.FovOn = false
    S.ReachOn = false
    pcall(setMenuOpen, false)
    pcall(setFreecam, false)
    pcall(setSpeed, false)
    pcall(setNoclip, false)
    pcall(setFov, false)
    pcall(setReach, false)
    pcall(function() if X.cleanup then X.cleanup() end end)
    pcall(restoreGamma)
    pcall(restoreFlash)
    pcall(restoreLights)
    pcall(function() sweepPrompts(true) end)
    pcall(function() RunService:UnbindFromRenderStep("open2_mouse") end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for m in pairs(tracked) do pcall(removeEntry, m) end
    for room in pairs(doors) do pcall(removeDoor, room) end
    for room in pairs(bridgeParts) do pcall(removeBridge, room) end
    pcall(function() if uiBlur then uiBlur:Destroy() end end)
    pcall(function() bridgeFolder:Destroy() end)
    pcall(function() hlHolder:Destroy() end)
    pcall(function() holder:Destroy() end)
    pcall(function() gui:Destroy() end)
end

local okUI, uiRes = pcall(buildUI)
if okUI then
    uiBlur = uiRes
else
    warn("[open2] UI: " .. tostring(uiRes))
    pcall(notify, "Error: UI", "errui")
end

local function boot()
    startLoops()
    if S.Flash then safe("flash", refreshFlash) end
    if S.Time then setTimer(true) end
    setStats(S.Stats)
    print("[open2] " .. K.VERSION .. " loaded - device: " .. deviceName .. " - menu: " .. S.MenuKey)
end
if X.boot then X.boot(boot) else safe("start", boot) end
