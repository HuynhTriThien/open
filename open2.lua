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
    VERSION = "v2", BRIDGE_MIN = 141, BRIDGE_MAX = 150, MAX_ENTRY_NAME = 40,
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
    Rev = 5,
    ShaderQuality = "High",
    ShFloor = 75,
    ShBounce = 65,
    ShVignette = 55,
    ShDof = 30,
    ShAmbient = 6,
    ShPov = 35,
    Motion = "High",
    MotionLast = "High",
    MotionIntensity = 55,
    MotionFov = 45,
    MotionSens = 50,
    MotionDecay = 50,
    MotionVig = 50,
    Jump = false,
    Radar = false,
    RadarRange = 120,
    BridgeAnywhere = false,
    IslandKey = "H",
    Shader = false,
    ShPreset = "Cinematic",
    ShBloom = 55,
    ShSoft = 20,
    ShReflect = 80,
    ShSat = -4,
    ShContrast = 24,
    ShExposure = 12,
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
    Gamma = false,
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
        if data.Rev ~= 5 then
            S.Style, S.Gamma, S.Stats, S.BridgeMode = "Auto", false, true, "Follow"
            for _, k in ipairs({ "ShPreset", "ShBloom", "ShSoft", "ShReflect", "ShSat", "ShContrast", "ShExposure", "ShaderQuality", "Motion" }) do
                S[k] = DEFAULTS[k]
            end
            S.Rev = 5
        end
        local levels = { Off = true, Low = true, Medium = true, High = true, Ultra = true, Custom = true }
        if not levels[S.Motion] then S.Motion = "High" end
        if not levels[S.MotionLast] or S.MotionLast == "Off" then S.MotionLast = "High" end
        local quality = { Low = true, Medium = true, High = true, Ultra = true }
        if not quality[S.ShaderQuality] then S.ShaderQuality = "High" end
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

local function detectDevice()
    local touch = UserInputService.TouchEnabled
    local kb = UserInputService.KeyboardEnabled
    local mouse = UserInputService.MouseEnabled
    local found, why
    if S.DeviceMode == "Mobile" then
        found, why = true, "forced by setting"
    elseif S.DeviceMode == "PC" then
        found, why = false, "forced by setting"
    end
    if found == nil then
        pcall(function()
            local p = UserInputService:GetPlatform()
            if p == Enum.Platform.Android or p == Enum.Platform.IOS then found, why = true, "platform " .. p.Name
            elseif p == Enum.Platform.Windows or p == Enum.Platform.OSX or p == Enum.Platform.UWP then found, why = false, "platform " .. p.Name end
        end)
    end
    if found == nil then
        if kb and mouse then
            found, why = false, "keyboard and mouse present"
        elseif touch then
            found, why = true, "touch without keyboard and mouse"
        else
            found, why = false, "no touch screen"
        end
    end
    MOBILE = found
    deviceName = MOBILE and "Mobile" or "PC"
    X.deviceWhy = why
end
detectDevice()

local function allowed()
    return true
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
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protect_gui then protect_gui(gui) end end)
gui.Parent = guiParent()

do
    local U = {}
    X.U = U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    U.ink = Color3.fromRGB(14, 14, 18)
    U.pairs = setmetatable({}, { __mode = "k" })

    function U.new(class, props, parent)
        local o = Instance.new(class)
        if props then
            for k, v in pairs(props) do o[k] = v end
        end
        if parent then o.Parent = parent end
        return o
    end
    function U.round(o, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0)
        c.Parent = o
        return c
    end
    function U.frame(parent, props)
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.BackgroundColor3 = white
        if props then
            for k, v in pairs(props) do f[k] = v end
        end
        f.Parent = parent
        return f
    end
    function U.button(parent, props)
        local b = Instance.new("TextButton")
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.BackgroundColor3 = white
        b.Text = ""
        if props then
            for k, v in pairs(props) do b[k] = v end
        end
        b.Parent = parent
        return b
    end
    function U.text(parent, str, size, color, props)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamMedium
        l.Text = str
        l.TextSize = size
        l.TextColor3 = color
        l.TextXAlignment = Enum.TextXAlignment.Left
        if props then
            for k, v in pairs(props) do l[k] = v end
        end
        l.Parent = parent
        return l
    end
    function U.tween(o, t, props, style, dir)
        local x = TweenService:Create(o, TweenInfo.new(S.Anim and t or 0, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
        x:Play()
        return x
    end
    function U.shadow(o, radius, tr, y)
        pcall(function()
            local s = Instance.new("UIShadow")
            s.BlurRadius = UDim.new(0, radius or 24)
            s.Color = black
            s.Transparency = tr or 0.65
            s.Offset = UDim2.fromOffset(0, y or 6)
            s.Parent = o
        end)
    end
    function U.backdrop(o)
        if U.noBackdrop then return end
        local ok = pcall(function()
            local b = Instance.new("UIBlur")
            b.Parent = o
        end)
        if not ok then U.noBackdrop = true end
    end
    function U.gloss(o)
        U.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, Color3.fromRGB(226, 229, 238)) }, o)
    end
    function U.track(label, surface)
        U.pairs[label] = surface
    end
    function U.viewport()
        local cam = workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(1280, 720)
    end

    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    local function isMove(i)
        return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
    end
    U.isPress = isPress

    local active
    function U.pointer(obj, h)
        obj.InputBegan:Connect(function(i)
            if not isPress(i) then return end
            local p = { input = i, start = i.Position, last = i.Position, t = os.clock(), vy = 0, moved = false, held = false, h = h }
            active = p
            if h.begin then h.begin(i.Position, p) end
            if h.hold then
                task.delay(0.45, function()
                    if active == p and not p.moved and running then
                        p.held = true
                        h.hold(p)
                    end
                end)
            end
        end)
    end
    connect(UserInputService.InputChanged, function(i)
        local p = active
        if not p or not isMove(i) then return end
        if p.input.UserInputType == Enum.UserInputType.Touch then
            if i ~= p.input then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local d = i.Position - p.start
        if d.Magnitude > 10 then p.moved = true end
        local now = os.clock()
        local step = now - p.t
        if step > 0.004 then
            p.vy = (i.Position.Y - p.last.Y) / step
            p.last, p.t = i.Position, now
        end
        if p.h.move then p.h.move(i.Position, d, p) end
    end)
    connect(UserInputService.InputEnded, function(i)
        local p = active
        if not p or not isPress(i) then return end
        if p.input.UserInputType == Enum.UserInputType.Touch then
            if i ~= p.input then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end
        active = nil
        if os.clock() - p.t > 0.12 then p.vy = 0 end
        if p.h.finish then p.h.finish(i.Position, i.Position - p.start, p) end
        if p.h.tap and not p.moved and not p.held then p.h.tap(p) end
    end)

    function U.press(obj, o)
        local sc = U.new("UIScale", {}, obj)
        U.pointer(obj, {
            begin = function(pos, p)
                U.tween(sc, 0.12, { Scale = 0.92 })
                if o.begin then o.begin(pos, p) end
            end,
            tap = o.tap,
            hold = o.hold and function(p)
                U.tween(sc, 0.3, { Scale = 1.08 }, Enum.EasingStyle.Back)
                o.hold(p)
            end,
            move = o.move,
            finish = function(pos, d, p)
                U.tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
                if o.finish then o.finish(pos, d, p) end
            end,
        })
        obj.MouseEnter:Connect(function() U.tween(sc, 0.2, { Scale = 1.035 }, Enum.EasingStyle.Back) end)
        obj.MouseLeave:Connect(function() U.tween(sc, 0.2, { Scale = 1 }) end)
        return sc
    end

    function U.spring(s, dt)
        dt = math.min(dt, 0.1)
        local n = math.max(1, math.ceil(dt * 120))
        local h = dt / n
        for _ = 1, n do
            s.v = s.v + ((s.t - s.x) * s.k - s.v * s.d) * h
            s.x = s.x + s.v * h
        end
        if math.abs(s.t - s.x) < 0.0008 and math.abs(s.v) < 0.01 then
            s.x, s.v = s.t, 0
        end
    end

    local overlay = Instance.new("ScreenGui")
    overlay.Name = "open2_overlay"
    overlay.ResetOnSpawn = false
    overlay.IgnoreGuiInset = true
    overlay.DisplayOrder = -5
    overlay.Parent = guiParent()
    X.overlayGui = overlay

    function U.vignette()
        local parts = {}
        local specs = {
            { UDim2.new(1, 0, 0.34, 0), UDim2.new(0, 0, 0, 0), 90, false, "v" },
            { UDim2.new(1, 0, 0.34, 0), UDim2.new(0, 0, 0.66, 0), 90, true, "v" },
            { UDim2.new(0.3, 0, 1, 0), UDim2.new(0, 0, 0, 0), 0, false, "l" },
            { UDim2.new(0.3, 0, 1, 0), UDim2.new(0.7, 0, 0, 0), 0, true, "r" },
        }
        for i, sp in ipairs(specs) do
            local f = U.frame(overlay, { Size = sp[1], Position = sp[2], BackgroundColor3 = black, BackgroundTransparency = 1, Visible = false })
            local a, b = sp[4] and 1 or 0, sp[4] and 0 or 1
            U.new("UIGradient", { Rotation = sp[3], Transparency = NumberSequence.new(a, b) }, f)
            parts[i] = { f = f, kind = sp[5] }
        end
        return function(edge, left, right)
            for _, p in ipairs(parts) do
                local v = edge
                if p.kind == "l" then v = left or edge elseif p.kind == "r" then v = right or edge end
                p.f.Visible = v > 0.01
                p.f.BackgroundTransparency = 1 - math.clamp(v, 0, 1)
            end
        end
    end

    local want, cur = {}, {}
    local fx
    function X.blur(key, size, instant)
        want[key] = size
        if instant then cur[key] = size end
    end
    function X.blurStep(dt)
        local top = 0
        local a = 1 - math.exp(-dt * 14)
        for k, v in pairs(want) do
            local c = cur[k] or 0
            c = c + (v - c) * a
            cur[k] = c
            if c > top then top = c end
        end
        local cam = workspace.CurrentCamera
        if not cam then return end
        if not fx or fx.Parent ~= cam then
            if fx then fx:Destroy() end
            fx = U.new("BlurEffect", { Name = "open2_blur", Size = 0 }, cam)
            X.blurFx = fx
        end
        fx.Size = top
        fx.Enabled = top > 0.3
    end
end

local feed = Instance.new("Frame")
feed.Name = "Feed"
feed.AnchorPoint = Vector2.new(0, 1)
feed.Position = UDim2.new(0, 16, 1, -96)
feed.Size = UDim2.fromOffset(310, 320)
feed.BackgroundTransparency = 1
feed.ZIndex = 40
feed.Parent = gui

local feedLayout = Instance.new("UIListLayout", feed)
feedLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
feedLayout.SortOrder = Enum.SortOrder.LayoutOrder
feedLayout.Padding = UDim.new(0, 8)

local liveNotes = {}
local noteOrder = 0

local function dismissNote(n)
    if n.dead then return end
    n.dead = true
    liveNotes[n.key] = nil
    X.U.tween(n.card, 0.38, { Position = UDim2.new(-1.25, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    task.delay(0.42, function() n.frame:Destroy() end)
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
    local count, oldest = 0, nil
    for _, v in pairs(liveNotes) do
        count = count + 1
        if not oldest or v.order < oldest.order then oldest = v end
    end
    if count >= 4 and oldest then dismissNote(oldest) end
    noteOrder = noteOrder + 1
    local U = X.U
    local f = U.frame(feed, { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, LayoutOrder = noteOrder })
    local card = U.button(f, { Size = UDim2.fromScale(1, 1), Position = UDim2.new(-1.25, 0, 0, 0), BackgroundTransparency = 0.14 })
    U.round(card, 22)
    U.gloss(card)
    U.shadow(card, 22, 0.7, 6)
    U.backdrop(card)
    local icon = U.frame(card, { Position = UDim2.fromOffset(11, 11), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Color3.new(0, 0, 0) })
    U.round(icon, 10)
    U.text(icon, "o2", 14, Color3.new(1, 1, 1), { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
    local head = U.text(card, "OPEN2  ·  now", 10, Color3.fromRGB(80, 80, 90), { Position = UDim2.fromOffset(57, 11), Size = UDim2.new(1, -68, 0, 12), Font = Enum.Font.GothamBold })
    local lb = U.text(card, msg, 13, U.ink, { Position = UDim2.fromOffset(57, 26), Size = UDim2.new(1, -68, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd })
    U.track(lb, card)
    U.track(head, card)
    local note = { key = key, frame = f, card = card, label = lb, count = 1, order = noteOrder, expire = os.clock() + 3.5 }
    liveNotes[key] = note
    U.pointer(card, {
        move = function(_, d) card.Position = UDim2.new(0, math.min(d.X, 12), 0, 0) end,
        finish = function(_, d)
            if d.X < -60 then dismissNote(note) else U.tween(card, 0.3, { Position = UDim2.new() }, Enum.EasingStyle.Back) end
        end,
    })
    U.tween(card, 0.6, { Position = UDim2.new() }, Enum.EasingStyle.Back)
    if X.islandAlert and msg:find("spawned", 1, true) then X.islandAlert(msg) end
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
    if not list[1] and e.part and e.part:IsA("BasePart") then
        local a = Instance.new("BoxHandleAdornment")
        a.Adornee = e.part
        local s = e.part.Size
        a.Size = Vector3.new(math.max(s.X, 1.5), math.max(s.Y, 1.5), math.max(s.Z, 1.5))
        styleAdornment(a, color, fill)
        list[1] = a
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
    local style = (over and "Chams") or (e.slot and "Dual") or effStyle()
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
    if style == "Dual" then
        if not e.chams then buildChams(e) end
        for _, a in ipairs(e.chams or {}) do a.Visible = true end
        if not e.hl then
            buildHighlight(e)
            e.hl.FillTransparency = 1
        end
        e.hl.Enabled = true
    elseif style == "Highlight" then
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
    if S.Flash and S.Shader and X.shader then X.shader(false) end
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
        if origFov == nil then origFov = X.baseFov and X.baseFov() or cam.FieldOfView end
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
    local U = X.U
    local pill = U.button(gui, { Name = "Stats", Size = UDim2.fromOffset(156, 34), BackgroundTransparency = 0.18, Visible = false, ZIndex = 35 })
    pill.Position = S.StatX < 0 and UDim2.new(1, -172, 0, S.StatY) or UDim2.fromOffset(S.StatX, S.StatY)
    U.round(pill)
    U.gloss(pill)
    U.shadow(pill, 18, 0.72, 4)
    U.backdrop(pill)
    local lb = U.text(pill, "- FPS    - ms", 13, U.ink, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
    U.track(lb, pill)
    X.statsPill = pill
    local origin
    local function place(x, y)
        local vp = U.viewport()
        pill.Position = UDim2.fromOffset(math.clamp(x, 0, math.max(0, vp.X - 156)), math.clamp(y, -58, math.max(0, vp.Y - 34)))
    end
    U.pointer(pill, {
        begin = function() origin = pill.AbsolutePosition - gui.AbsolutePosition end,
        move = function(_, d) place(origin.X + d.X, origin.Y + d.Y) end,
        finish = function()
            local at = pill.AbsolutePosition - gui.AbsolutePosition
            S.StatX, S.StatY = math.floor(math.max(0, at.X)), math.floor(math.max(0, at.Y))
            scheduleSave()
        end,
    })
    function X.statsText()
        if pill.Visible then lb.Text = (X.fps or 0) .. " FPS    " .. (X.ping or 0) .. " ms" end
    end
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
    frame.Position = UDim2.new(0.5, 0, 0, 56)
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
    X.U.shadow(frame, 16, 0.6, 4)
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
    X.U.shadow(label, 16, 0.6, 4)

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
                    notify("Low FPS (" .. probeFps .. "). Try Frame Boost", "lowfps")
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

;(function()
    local U = X.U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local SH_KEYS = { "ShBloom", "ShSoft", "ShReflect", "ShSat", "ShContrast", "ShExposure", "ShFloor", "ShBounce", "ShVignette", "ShDof", "ShAmbient", "ShPov" }
    local PRESETS = {
        Soft = { 25, 60, 40, 6, 6, 6, 35, 40, 20, 10, 34, 20 },
        Realistic = { 40, 25, 70, 4, 14, 8, 55, 50, 35, 20, 18, 30 },
        Cinematic = { 55, 20, 80, -4, 24, 12, 75, 65, 55, 30, 6, 35 },
        Ultra = { 70, 14, 100, 2, 28, 14, 95, 80, 62, 40, 4, 35 },
        Vivid = { 60, 30, 60, 35, 18, 12, 60, 55, 30, 15, 22, 25 },
        Glow = { 100, 50, 70, 18, 10, 8, 60, 75, 25, 20, 20, 30 },
    }
    local PRESET_ORDER = { "Soft", "Realistic", "Cinematic", "Ultra", "Vivid", "Glow" }
    local QUALITY = {
        Low = { lights = 12, bounce = 4, streaks = 3 },
        Medium = { lights = 24, bounce = 8, streaks = 5 },
        High = { lights = 48, bounce = 14, streaks = 8 },
        Ultra = { lights = 90, bounce = 24, streaks = 14 },
    }
    local GLOSS = {}
    for _, n in ipairs({ "Wood", "WoodPlanks", "Marble", "Granite", "Slate", "Brick", "Cobblestone", "Concrete", "Metal",
        "DiamondPlate", "Glass", "CeramicTiles", "Foil", "SmoothPlastic", "Basalt", "Rock", "Limestone", "Pavement", "CorrodedMetal" }) do
        pcall(function() GLOSS[Enum.Material[n]] = n end)
    end
    local MIRROR = { Marble = true, Metal = true, Glass = true, CeramicTiles = true, Foil = true, DiamondPlate = true, Granite = true }
    local SOFT_WORDS = { "carpet", "rug", "wallpaper", "curtain", "cloth", "fabric", "paper", "bed", "pillow" }
    local LKEYS = { "GlobalShadows", "ShadowSoftness", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "Ambient", "OutdoorAmbient" }

    local on = false
    local saved, written = nil, {}
    local objs, foreignFx, airSaved
    local parts, lights = {}, {}
    local bounce = {}
    local streaks = {}
    local sources, live = {}, {}
    local roomConns = {}
    local token, lastRoom, lastQuality = 0, nil, nil
    local acc, pickAcc = 0, 0
    local folder, povPart, povLight
    local vignette = U.vignette()

    local function quality()
        return QUALITY[S.ShaderQuality] or QUALITY.High
    end

    local function setL(k, v)
        pcall(function()
            if written[k] ~= nil and Lighting[k] ~= written[k] then saved[k] = Lighting[k] end
            Lighting[k] = v
            written[k] = Lighting[k]
        end)
    end

    local function count(t)
        local n = 0
        for _ in pairs(t) do n = n + 1 end
        return n
    end

    local function softName(inst)
        local l = string.lower(inst.Name)
        for _, w in ipairs(SOFT_WORDS) do
            if l:find(w, 1, true) then return true end
        end
        return false
    end

    local function isFloorPart(p)
        local s = p.Size
        if string.find(string.lower(p.Name), "floor", 1, true) then return true end
        return s.Y <= 2.5 and s.X * s.Z >= 20 and p.CFrame.UpVector.Y > 0.9
    end

    local function reflectFor(rec)
        local mirror = MIRROR[rec.mat]
        if rec.floor then
            return math.max(rec.refl, S.ShFloor / 100 * (mirror and 0.34 or 0.2))
        end
        return math.max(rec.refl, S.ShReflect / 100 * (mirror and 0.16 or 0.05))
    end

    local function addPart(p, room)
        if parts[p] or p.Transparency >= 0.9 then return end
        local mat = GLOSS[p.Material]
        if not mat or softName(p) then return end
        local rec = { mat = mat, material = p.Material, refl = p.Reflectance, floor = isFloorPart(p), room = room }
        parts[p] = rec
        p.Reflectance = reflectFor(rec)
    end

    local function restorePart(p, rec)
        pcall(function()
            p.Material = rec.material
            p.Reflectance = rec.refl
        end)
        parts[p] = nil
    end

    local function floorUnder(pos, depth, extra)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { folder, hlHolder, LP.Character or folder, extra or folder }
        return workspace:Raycast(pos, Vector3.new(0, -depth, 0), params)
    end

    local function lightAnchor(l)
        local par = l.Parent
        if not par then return nil end
        if par:IsA("Attachment") then return par.WorldPosition end
        if par:IsA("BasePart") then return par.Position end
        return nil
    end

    local function applyLight(l, rec)
        l.Shadows = true
        l.Brightness = rec.bright * 1.35
        l.Range = math.min(math.max(rec.range * 1.25, rec.range), 60)
    end

    local function bounceColor(c)
        return c:Lerp(Color3.fromRGB(255, 190, 130), 0.55)
    end

    local function dropBounce(l)
        local b = bounce[l]
        if b then
            b.part:Destroy()
            bounce[l] = nil
        end
    end

    local function addBounce(l, rec)
        if bounce[l] then return end
        local pos = lightAnchor(l)
        if not pos then return end
        local hit = floorUnder(pos + Vector3.new(0, -0.6, 0), 30, l.Parent)
        local at = hit and (hit.Position + Vector3.new(0, 0.8, 0)) or (pos + Vector3.new(0, -6, 0))
        local part = U.new("Part", { Name = "open2_sh_bounce", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false, Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(at) })
        local pl = U.new("PointLight", { Color = bounceColor(l.Color), Range = math.clamp(rec.range * 0.8, 9, 18), Shadows = false,
            Brightness = S.ShBounce / 100 * 0.9 }, part)
        part.Parent = folder
        bounce[l] = { part = part, light = pl, floorY = hit and hit.Position.Y or nil, floor = hit and hit.Instance or nil, pos = pos, color = l.Color, room = rec.room }
    end

    local function restoreLight(l, rec)
        pcall(function()
            l.Shadows = rec.shadows
            l.Brightness = rec.bright
            l.Range = rec.range
        end)
        lights[l] = nil
        dropBounce(l)
    end

    local function rooms()
        local out = {}
        local cr = workspace:FindFirstChild("CurrentRooms")
        if not cr then return out end
        local cur = readCurrentRoom()
        for _, r in ipairs(cr:GetChildren()) do
            local n = tonumber(r.Name)
            if n and (not cur or math.abs(n - cur) <= 1) then out[#out + 1] = r end
        end
        return out
    end

    local function refreshSources()
        sources = {}
        for _, b in pairs(bounce) do
            if b.floorY then sources[#sources + 1] = b end
        end
    end

    local function rescan()
        token = token + 1
        local mine = token
        task.spawn(function()
            safe("shader scan", function()
                local list = rooms()
                local keep = {}
                for _, r in ipairs(list) do keep[r] = true end
                for p, rec in pairs(parts) do
                    if not keep[rec.room] or not p.Parent then restorePart(p, rec) end
                end
                for l, rec in pairs(lights) do
                    if not keep[rec.room] or not l.Parent then restoreLight(l, rec) end
                end
                local found = {}
                local n = 0
                for _, room in ipairs(list) do
                    for _, d in ipairs(room:GetDescendants()) do
                        if mine ~= token or not on then return end
                        if d:IsA("BasePart") then
                            addPart(d, room)
                        elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
                            local at = lightAnchor(d)
                            if at and d.Enabled then found[#found + 1] = { d, room, at } end
                        end
                        n = n + 1
                        if n % (MOBILE and 120 or 250) == 0 then task.wait() end
                    end
                end
                if mine ~= token or not on then return end
                local cam = workspace.CurrentCamera
                local eye = cam and cam.CFrame.Position or Vector3.new(0, 0, 0)
                table.sort(found, function(a, b) return (a[3] - eye).Magnitude < (b[3] - eye).Magnitude end)
                local q = quality()
                local nl, nb = count(lights), count(bounce)
                for _, item in ipairs(found) do
                    local l, room = item[1], item[2]
                    local rec = lights[l]
                    if not rec and nl < q.lights then
                        rec = { shadows = l.Shadows, bright = l.Brightness, range = l.Range, room = room }
                        lights[l] = rec
                        applyLight(l, rec)
                        nl = nl + 1
                    end
                    if rec and not bounce[l] and nb < q.bounce then
                        addBounce(l, rec)
                        if bounce[l] then nb = nb + 1 end
                    end
                end
                refreshSources()
            end)
        end)
    end

    local function watchRooms()
        for _, c in ipairs(roomConns) do c:Disconnect() end
        roomConns = {}
        local cr = workspace:FindFirstChild("CurrentRooms")
        if not cr then return end
        local queued = false
        roomConns[1] = cr.DescendantAdded:Connect(function(d)
            if queued or not (d:IsA("BasePart") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight")) then return end
            queued = true
            task.delay(1.2, function()
                queued = false
                if on then rescan() end
            end)
        end)
    end

    local function values()
        if not on then return end
        local b, c, d = objs.bloom, objs.color, objs.dof
        b.Intensity, b.Size, b.Threshold = S.ShBloom / 70, 24 + S.ShBloom / 4, 1.65 - S.ShBloom / 130
        c.Saturation, c.Contrast = S.ShSat / 100, S.ShContrast / 100
        c.TintColor = Color3.fromRGB(255, 249, 240)
        d.FarIntensity, d.NearIntensity, d.FocusDistance, d.InFocusRadius = S.ShDof / 100 * 0.55, 0, 24, 34
        d.Enabled = S.ShDof > 0
        setL("GlobalShadows", true)
        setL("ShadowSoftness", S.ShSoft / 100)
        setL("EnvironmentDiffuseScale", S.ShReflect / 100 * 0.35)
        setL("EnvironmentSpecularScale", S.ShReflect / 100)
        setL("ExposureCompensation", S.ShExposure / 50)
        local a = math.floor(S.ShAmbient)
        setL("Ambient", Color3.fromRGB(a, a, a + 2))
        setL("OutdoorAmbient", Color3.fromRGB(a, a, a + 2))
        vignette(S.ShVignette / 100 * 0.85)
        for p, rec in pairs(parts) do
            if p.Parent then p.Reflectance = reflectFor(rec) end
        end
        for _, e in pairs(bounce) do e.light.Brightness = S.ShBounce / 100 * 0.9 end
        if povLight then povLight.Brightness = S.ShPov / 100 * 1.6 end
    end

    local function hideStreaks(from)
        for i = from, #streaks do
            streaks[i].a.Transparency = 1
            streaks[i].b.Transparency = 1
        end
    end

    local function streakPart(w)
        local p = U.new("Part", { Name = "open2_sh_streak", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false, Material = Enum.Material.Neon, Transparency = 1, Size = Vector3.new(w, 0.05, 4) })
        U.new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
        p.Parent = folder
        return p
    end

    local function mirrorPoint(src, eye)
        local fy = src.floorY
        local my = 2 * fy - src.pos.Y
        local dy = my - eye.Y
        if dy >= -0.01 then return nil end
        local t = (fy - eye.Y) / dy
        if t <= 0.02 or t >= 1 then return nil end
        return Vector3.new(eye.X + (src.pos.X - eye.X) * t, fy, eye.Z + (src.pos.Z - eye.Z) * t)
    end

    local function pickStreaks(eye)
        local cand = {}
        for _, src in ipairs(sources) do
            local p = mirrorPoint(src, eye)
            if p then
                local d = (p - eye).Magnitude
                if d < 90 then
                    local under = floorUnder(p + Vector3.new(0, 0.6, 0), 1.3)
                    if under and math.abs(under.Position.Y - src.floorY) < 0.5 and under.Instance.Transparency < 0.9 then
                        local params = RaycastParams.new()
                        params.FilterType = Enum.RaycastFilterType.Exclude
                        params.FilterDescendantsInstances = { folder, hlHolder, LP.Character or folder }
                        local start = p + Vector3.new(0, 0.3, 0)
                        local block = workspace:Raycast(start, src.pos - start, params)
                        if not block or (block.Position - src.pos).Magnitude < 2.5 then
                            cand[#cand + 1] = { src = src, d = d }
                        end
                    end
                end
            end
        end
        table.sort(cand, function(a, b) return a.d < b.d end)
        live = {}
        for i = 1, math.min(#cand, quality().streaks) do live[i] = cand[i].src end
    end

    local function drawStreaks(eye)
        local used = 0
        local strength = S.ShFloor / 100
        for _, src in ipairs(live) do
            local p = mirrorPoint(src, eye)
            local flat = p and Vector3.new(p.X - eye.X, 0, p.Z - eye.Z)
            if p and flat.Magnitude > 0.2 and strength > 0.02 then
                used = used + 1
                local s = streaks[used]
                if not s then
                    s = { a = streakPart(0.5), b = streakPart(1.8) }
                    streaks[used] = s
                end
                local d = (p - eye).Magnitude
                local graze = math.max(0.14, (eye.Y - src.floorY) / math.max(d, 0.1))
                local len = math.clamp(1.3 / graze, 1.5, 10)
                local at = p + Vector3.new(0, 0.04, 0)
                local cf = CFrame.lookAt(at, at + flat.Unit)
                local fade = math.clamp(1 - d / 90, 0, 1) * strength
                local col = src.color:Lerp(white, 0.35)
                s.a.CFrame, s.b.CFrame = cf, cf
                s.a.Size = Vector3.new(0.35, 0.04, len)
                s.b.Size = Vector3.new(1.7, 0.03, len * 1.5)
                s.a.Color, s.b.Color = col, col
                s.a.Transparency = 1 - 0.3 * fade
                s.b.Transparency = 1 - 0.09 * fade
            end
        end
        hideStreaks(used + 1)
    end

    local function start()
        saved = {}
        written = {}
        for _, k in ipairs(LKEYS) do
            pcall(function() saved[k] = Lighting[k] end)
        end
        if folder then folder:Destroy() end
        folder = U.new("Folder", { Name = "open2_fx" }, workspace)
        objs = {
            bloom = U.new("BloomEffect", { Name = "open2_sh_bloom" }, Lighting),
            color = U.new("ColorCorrectionEffect", { Name = "open2_sh_color" }, Lighting),
            dof = U.new("DepthOfFieldEffect", { Name = "open2_sh_dof" }, Lighting),
        }
        foreignFx = {}
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("SunRaysEffect") then
                foreignFx[v] = v.Enabled
                v.Enabled = false
            end
        end
        local air = Lighting:FindFirstChildOfClass("Atmosphere")
        if air then
            airSaved = { inst = air, d = air.Density, h = air.Haze }
            air.Density = math.min(air.Density, 0.22)
            air.Haze = 0
        else
            objs.air = U.new("Atmosphere", { Name = "open2_sh_air", Density = 0.18, Haze = 0 }, Lighting)
        end
        povPart = U.new("Part", { Name = "open2_sh_pov", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false, Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
        povLight = U.new("PointLight", { Color = Color3.fromRGB(255, 232, 205), Range = 24, Shadows = false }, povPart)
        povPart.Parent = folder
        lastRoom = readCurrentRoom()
        lastQuality = S.ShaderQuality
        watchRooms()
        values()
        rescan()
    end

    local function stop()
        token = token + 1
        for _, c in ipairs(roomConns) do c:Disconnect() end
        roomConns = {}
        for p, rec in pairs(parts) do restorePart(p, rec) end
        for l, rec in pairs(lights) do restoreLight(l, rec) end
        for l in pairs(bounce) do dropBounce(l) end
        sources, live, streaks = {}, {}, {}
        if folder then
            folder:Destroy()
            folder = nil
        end
        povPart, povLight = nil, nil
        if objs then
            for _, o in pairs(objs) do o:Destroy() end
            objs = nil
        end
        for v, en in pairs(foreignFx or {}) do pcall(function() v.Enabled = en end) end
        foreignFx = nil
        if airSaved then
            pcall(function() airSaved.inst.Density, airSaved.inst.Haze = airSaved.d, airSaved.h end)
            airSaved = nil
        end
        if saved then
            for k, v in pairs(saved) do pcall(function() Lighting[k] = v end) end
            saved, written = nil, {}
        end
        vignette(0)
    end

    X.shader = function(v)
        S.Shader = v and true or false
        if not S.Shader then
            if on then
                on = false
                stop()
            end
            return
        end
        if S.Gamma then
            S.Gamma = false
            setGamma(false)
        end
        if S.Flash then
            S.Flash = false
            refreshFlash()
        end
        if not on then
            on = true
            start()
        else
            values()
        end
    end

    X.shaderUpdate = function()
        if on then
            values()
            if lastQuality ~= S.ShaderQuality then
                lastQuality = S.ShaderQuality
                for l, rec in pairs(lights) do restoreLight(l, rec) end
                rescan()
            end
        end
    end

    X.shaderPreset = function(name)
        local p = PRESETS[name]
        if not p then return end
        S.ShPreset = name
        for i, k in ipairs(SH_KEYS) do S[k] = p[i] end
        if name == "Ultra" then S.ShaderQuality = "Ultra" elseif S.ShaderQuality == "Ultra" then S.ShaderQuality = "High" end
        X.shaderUpdate()
        if X.repaint then X.repaint() end
        scheduleSave()
    end
    X.presetOrder = PRESET_ORDER

    X.shaderStep = function(dt)
        if not on then return end
        if S.Gamma or S.Flash then
            S.Shader = false
            on = false
            stop()
            if X.repaint then X.repaint() end
            return
        end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local eye = cam.CFrame.Position
        if povPart then povPart.CFrame = CFrame.new(eye + cam.CFrame.LookVector * 1.5) end
        acc, pickAcc = acc + dt, pickAcc + dt
        if pickAcc >= 0.15 then
            pickAcc = 0
            pickStreaks(eye)
        end
        drawStreaks(eye)
        if acc >= 0.6 then
            acc = 0
            local r = readCurrentRoom()
            values()
            if r ~= lastRoom then
                lastRoom = r
                watchRooms()
                rescan()
            end
        end
    end

    X.shaderStats = function()
        return { on = on, parts = count(parts), lights = count(lights), bounce = count(bounce), streaks = #live,
            objects = objs ~= nil and objs.bloom.Parent == Lighting, folder = folder ~= nil, restored = not on and next(parts) == nil and next(lights) == nil }
    end
end)()

;(function()
    local U = X.U
    local LEVELS = {
        Low = { blur = 7, fov = 2, vig = 0.05, roll = 0 },
        Medium = { blur = 13, fov = 5, vig = 0.25, roll = 0 },
        High = { blur = 22, fov = 9, vig = 0.45, roll = 0 },
        Ultra = { blur = 34, fov = 15, vig = 0.66, roll = 1.4 },
    }
    X.motionOrder = { "Off", "Low", "Medium", "High", "Ultra", "Custom" }
    local vignette = U.vignette()
    local prevLook, prevRight
    local k, side, w = 0, 0, 0
    local base, written
    local bound = false

    local function params()
        if S.Motion == "Custom" then
            return {
                blur = S.MotionIntensity * 0.4, fov = S.MotionFov * 0.2, vig = S.MotionVig / 100 * 0.8,
                roll = S.MotionIntensity > 75 and 1 or 0,
            }, math.max(S.MotionSens, 5) / 50, 3 + S.MotionDecay * 0.14
        end
        return LEVELS[S.Motion], 1, 10
    end

    local function restoreFov()
        local cam = workspace.CurrentCamera
        if cam and written and base and math.abs(cam.FieldOfView - written) < 0.01 then
            cam.FieldOfView = base
        end
        written = nil
    end

    X.baseFov = function()
        local cam = workspace.CurrentCamera
        if not cam then return 70 end
        if written and math.abs(cam.FieldOfView - written) < 0.01 then return base end
        return cam.FieldOfView
    end

    local function step(dt)
        local cam = workspace.CurrentCamera
        local p, sens, decay = params()
        if not cam or not p then return end
        dt = math.clamp(dt, 1 / 1000, 0.1)
        local look = cam.CFrame.LookVector
        w = 0
        if prevLook then
            local ang = math.deg(math.acos(math.clamp(prevLook:Dot(look), -1, 1)))
            if ang < 70 then w = ang / dt end
            local turn = look:Dot(prevRight)
            local dir = (turn > 0.0004 and 1) or (turn < -0.0004 and -1) or 0
            side = side + (dir - side) * (1 - math.exp(-dt * 12))
        end
        prevLook, prevRight = look, cam.CFrame.RightVector
        local blocked = cam.CameraType == Enum.CameraType.Scriptable or X.menuShown or X.termOpen or X.booting
        local target = 0
        if not blocked then
            target = math.clamp((w - 55 / sens) / (380 / sens), 0, 1)
        end
        local rate = target > k and 18 or decay
        k = k + (target - k) * (1 - math.exp(-rate * dt))
        if k < 0.003 then k = 0 end
        X.blur("motion", k * p.blur, true)
        local fov = cam.FieldOfView
        if not written or math.abs(fov - written) > 0.01 then base = fov end
        if k > 0 and not blocked then
            cam.FieldOfView = math.min(120, base + k * p.fov)
            written = cam.FieldOfView
        elseif written then
            cam.FieldOfView = base
            written = nil
        end
        local v = k * p.vig
        vignette(v * 0.55, v * (1 + math.max(0, -side) * 0.5), v * (1 + math.max(0, side) * 0.5))
        if p.roll > 0 and k > 0 and not blocked then
            cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, math.rad(-p.roll * k * side))
        end
    end

    local function bind(v)
        if v and not bound then
            bound = true
            prevLook, prevRight = nil, nil
            RunService:BindToRenderStep("open2_motion", Enum.RenderPriority.Last.Value + 1, step)
        elseif not v and bound then
            bound = false
            pcall(function() RunService:UnbindFromRenderStep("open2_motion") end)
            restoreFov()
            k, side, w = 0, 0, 0
            X.blur("motion", 0, true)
            vignette(0)
        end
    end

    X.setMotion = function(level)
        S.Motion = level
        if level ~= "Off" then S.MotionLast = level end
        bind(level ~= "Off")
    end
    X.motionStop = function() bind(false) end
    X.motionStats = function()
        return { level = S.Motion, bound = bound, speed = math.floor(w), k = k, fovModified = written ~= nil }
    end
end)()

;(function()
    local U = X.U
    local jumpSaved = {}
    local buttonSaved

    local function touchJump()
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        local tg = pg and pg:FindFirstChild("TouchGui")
        local cf = tg and tg:FindFirstChild("TouchControlFrame")
        return cf and cf:FindFirstChild("JumpButton")
    end

    local function jumpStep()
        local char, hum = LP.Character, getHum()
        if not (char and hum) then return end
        for old in pairs(jumpSaved) do
            if not old.Parent then jumpSaved[old] = nil end
        end
        local rec = jumpSaved[hum]
        if not rec then
            rec = { jp = hum.JumpPower, jh = hum.JumpHeight, attr = char:GetAttribute("CanJump"), char = char }
            pcall(function() rec.state = hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) end)
            jumpSaved[hum] = rec
        end
        char:SetAttribute("CanJump", true)
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end)
        if hum.UseJumpPower then
            if hum.JumpPower < 30 then hum.JumpPower = 40 end
        elseif hum.JumpHeight < 4 then
            hum.JumpHeight = 5
        end
        local b = touchJump()
        if b and not b.Visible then
            if buttonSaved == nil then buttonSaved = b end
            b.Visible = true
        end
    end

    X.setJump = function(v)
        if v then
            jumpStep()
            return
        end
        for hum, rec in pairs(jumpSaved) do
            pcall(function()
                hum.JumpPower, hum.JumpHeight = rec.jp, rec.jh
                if rec.state ~= nil then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, rec.state) end
                rec.char:SetAttribute("CanJump", rec.attr)
            end)
            jumpSaved[hum] = nil
        end
        if buttonSaved then
            pcall(function() buttonSaved.Visible = false end)
            buttonSaved = nil
        end
    end

    local pad, ground
    local function dropPad()
        if pad then
            pad:Destroy()
            pad = nil
        end
        ground = nil
    end

    local function bridgeActive()
        if not (S.Bridge and S.BridgeMode == "Follow") then return false end
        if S.BridgeAnywhere then return true end
        local room = readCurrentRoom()
        return room ~= nil and room >= K.BRIDGE_MIN - 1 and room <= K.BRIDGE_MAX + 1
    end

    local function bridgeStep()
        if not bridgeActive() then dropPad() return end
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local hum = getHum()
        if not (root and hum) then dropPad() return end
        local state = hum:GetState()
        if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming or state == Enum.HumanoidStateType.Seated or S.Noclip then
            dropPad()
            return
        end
        local feet = hum.HipHeight + root.Size.Y / 2
        local footY = root.Position.Y - feet
        local hit = workspace:Raycast(root.Position, Vector3.new(0, -(feet + 6), 0), rayParams())
        if hit then
            local y = hit.Position.Y
            if (not ground or y >= ground - 5) and footY >= y - 1 then ground = y end
        end
        if not ground then return end
        if footY < ground - 4 or footY > ground + 40 then dropPad() return end
        if not pad or not pad.Parent then
            pad = U.new("Part", { Name = "open2_follow", Anchored = true, CanQuery = false, CanTouch = false, CastShadow = false,
                Material = Enum.Material.SmoothPlastic, Size = Vector3.new(12, 1, 12) }, bridgeFolder)
        end
        local vel = root.AssemblyLinearVelocity
        pad.Transparency = S.BridgeShow and 0.6 or 1
        pad.CanCollide = true
        pad.CFrame = CFrame.new(root.Position.X + vel.X * 0.1, ground - 0.56, root.Position.Z + vel.Z * 0.1)
    end

    connect(RunService.Stepped, function()
        bridgeStep()
    end)
    X.bridgeStats = function()
        return { pad = pad ~= nil, ground = ground, active = bridgeActive() }
    end
    X.dropPad = dropPad

    local backCF

    local function moveTo(cf)
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then notify("No character", "tp") return false end
        backCF = root.CFrame
        dropPad()
        pcall(function() LP:RequestStreamAroundAsync(cf.Position, 3) end)
        pcall(function()
            local hum = getHum()
            if hum and hum.SeatPart then hum.Sit = false end
        end)
        root.Anchored = true
        char:PivotTo(cf)
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        task.wait(0.25)
        root.Anchored = false
        return true
    end

    local function standHeight()
        local hum, root = getHum(), LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hum and root then return hum.HipHeight + root.Size.Y / 2 + 0.15 end
        return 3
    end

    local function entranceOf(room)
        local e = room:FindFirstChild("RoomEntrance", true)
        if e and e:IsA("BasePart") then return e end
        return nil
    end

    local function doorPanel(door)
        if door:IsA("BasePart") then return door end
        local p = door:FindFirstChild("Door")
        if p and p:IsA("BasePart") then return p end
        local best, vol = nil, 0
        for _, d in ipairs(door:GetDescendants()) do
            if d:IsA("BasePart") then
                local v = d.Size.X * d.Size.Y * d.Size.Z
                if v > vol then best, vol = d, v end
            end
        end
        return best
    end

    X.teleportDoor = function()
        local cr = workspace:FindFirstChild("CurrentRooms")
        local n = readCurrentRoom()
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not (cr and n and root) then notify("No room data or character", "tp") return false end
        local room, door
        for _, i in ipairs({ n, n - 1, n + 1 }) do
            room = cr:FindFirstChild(tostring(i))
            door = room and room:FindFirstChild("Door")
            if door then break end
        end
        if not door then notify("No door found near room " .. n, "tp") return false end
        local ok, pivot = pcall(function() return door:GetPivot() end)
        if ok then pcall(function() LP:RequestStreamAroundAsync(pivot.Position, 3) end) end
        local panel = doorPanel(door)
        if not panel then notify("Door is not streamed in yet", "tp") return false end
        local size, cf = panel.Size, panel.CFrame
        local normal = size.X < size.Z and cf.RightVector or cf.LookVector
        normal = Vector3.new(normal.X, 0, normal.Z)
        if normal.Magnitude < 0.1 then normal = Vector3.new(0, 0, 1) end
        normal = normal.Unit
        local entrance = entranceOf(room)
        local ref = entrance and entrance.Position or root.Position
        local first = (ref - panel.Position):Dot(normal) >= 0 and 1 or -1
        local params = rayParams()
        for _, sign in ipairs({ first, -first }) do
            for _, dist in ipairs({ 4, 6, 2.5 }) do
                local probe = panel.Position + normal * (sign * dist)
                local hit = workspace:Raycast(probe, Vector3.new(0, -20, 0), params)
                if hit then
                    local stand = hit.Position + Vector3.new(0, standHeight(), 0)
                    local face = Vector3.new(panel.Position.X, stand.Y, panel.Position.Z)
                    if moveTo(CFrame.lookAt(stand, face)) then notify("Teleported to the door", "tp") return true end
                    return false
                end
            end
        end
        notify("No floor found beside the door", "tp")
        return false
    end

    X.teleportBack = function()
        if not backCF then notify("Nothing to go back to", "tp") return end
        moveTo(backCF)
    end

    X.teleportToRoom = function(n)
        local cr = workspace:FindFirstChild("CurrentRooms")
        local best, bestN
        for _, r in ipairs(cr and cr:GetChildren() or {}) do
            local v = tonumber(r.Name)
            if v and (not bestN or math.abs(v - n) < math.abs(bestN - n)) then best, bestN = r, v end
        end
        if not best then notify("No rooms are loaded", "tp") return end
        local entry = entranceOf(best)
        local at
        if entry then
            at = entry.Position + entry.CFrame.LookVector * 4
        else
            local door = best:FindFirstChild("Door")
            local ok, p = pcall(function() return (door or best):GetPivot() end)
            if not ok then notify("Room has no position", "tp") return end
            at = p.Position
        end
        local hit = workspace:Raycast(at + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), rayParams())
        local stand = hit and (hit.Position + Vector3.new(0, standHeight(), 0)) or (at + Vector3.new(0, 3, 0))
        if moveTo(CFrame.new(stand)) then
            notify(bestN == n and ("Teleported to room " .. n) or ("Room " .. n .. " not loaded, went to " .. bestN), "tp")
        end
    end

    local radar = U.button(gui, { Name = "Radar", Size = UDim2.fromOffset(132, 132), Position = UDim2.new(1, -148, 0, 58),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.25, Visible = false, ZIndex = 4 })
    U.round(radar)
    U.shadow(radar, 20, 0.6, 4)
    local me = U.frame(radar, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8), ZIndex = 5 })
    U.round(me)
    local sweep = U.frame(radar, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 0.8, ZIndex = 4 })
    U.round(sweep)
    local dots = {}
    local origin
    U.pointer(radar, {
        begin = function() origin = radar.AbsolutePosition - gui.AbsolutePosition end,
        move = function(_, d)
            local vp = U.viewport()
            radar.Position = UDim2.fromOffset(math.clamp(origin.X + d.X, 0, vp.X - 132), math.clamp(origin.Y + d.Y, 0, vp.Y - 132))
        end,
    })
    X.setRadar = function(v) radar.Visible = v and true or false end

    local radarAcc, jumpAcc, sweepT = 0, 0, 0
    X.extrasStep = function(dt)
        jumpAcc = jumpAcc + dt
        if jumpAcc >= 0.25 then
            jumpAcc = 0
            if S.Jump then jumpStep() end
        end
        if not radar.Visible then return end
        sweepT = (sweepT + dt * 0.7) % 1
        sweep.Size = UDim2.fromOffset(10 + sweepT * 118, 10 + sweepT * 118)
        sweep.BackgroundTransparency = 0.78 + sweepT * 0.22
        radarAcc = radarAcc + dt
        if radarAcc < 0.1 then return end
        radarAcc = 0
        local cam = workspace.CurrentCamera
        if not cam then return end
        local used = 0
        local look = cam.CFrame.LookVector
        local yaw = math.atan2(-look.X, -look.Z)
        local c, s = math.cos(yaw), math.sin(yaw)
        for _, e in pairs(tracked) do
            if e.kind == "mon" and e.part and e.part.Parent and used < 20 then
                local v = e.part.Position - cam.CFrame.Position
                local x, z = v.X * c - v.Z * s, v.X * s + v.Z * c
                local mag = math.sqrt(x * x + z * z)
                local scale = math.min(mag, S.RadarRange) / S.RadarRange * 58 / math.max(mag, 0.001)
                used = used + 1
                local dot = dots[used]
                if not dot then
                    dot = U.frame(radar, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(9, 9), ZIndex = 6, BackgroundColor3 = Color3.fromRGB(255, 70, 70) })
                    U.round(dot)
                    dots[used] = dot
                end
                dot.Position = UDim2.new(0.5, x * scale, 0.5, z * scale)
                dot.Visible = true
            end
        end
        for i = used + 1, #dots do dots[i].Visible = false end
    end

    X.extrasStop = function()
        X.setJump(false)
        dropPad()
        radar.Visible = false
    end
end)()

;(function()
    local list, map = {}, {}
    X.features, X.featureMap = list, map
    local function add(id, name, icon, cat, adv, extra)
        local f = extra or {}
        f.id, f.name, f.icon, f.cat, f.adv = id, name, icon, cat, adv
        if not f.act and not f.get then f.key = f.key or id end
        list[#list + 1] = f
        map[id] = f
    end
    local function rescan(v)
        if v then task.spawn(safe, "rescan", fullSweep) end
    end

    add("MonESP", "Monsters", "👁", "Visuals", "Monsters")
    add("MonHL", "Monster Glow", "✨", "Visuals", "Monsters")
    add("ItemESP", "Items", "🎒", "Visuals", "Items")
    add("ItemHL", "Item Glow", "💎", "Visuals", "Items")
    add("DoorESP", "Doors", "🚪", "Visuals", "Colors", { apply = function() setDoorsVisible() end })
    add("ContESP", "Containers", "🧰", "Visuals", "Objects", { apply = rescan })
    add("HideESP", "Hiding Spots", "🫥", "Visuals", "Objects", { apply = rescan })
    add("ObjESP", "Objectives", "🎯", "Visuals", "Objects", { apply = rescan })
    add("Anchor", "Anchors", "⚓", "Visuals", "Objects")
    add("Tracers", "Tracers", "📍", "Visuals", "Monsters")
    add("Dist", "Distance", "📏", "Visuals", "Interface")
    add("NearRooms", "Near Rooms", "🏠", "Visuals", "Interface", { apply = function(v) applyNearRooms(v) end })

    add("Shader", "Shader", "🌆", "Graphics", "Shader", { apply = function(v) X.shader(v) end })
    add("Motion", "Motion Blur", "💫", "Graphics", "Motion", {
        get = function() return S.Motion ~= "Off" end,
        set = function(v) X.setMotion(v and S.MotionLast or "Off") end,
    })
    add("Gamma", "Gamma", "☀", "Graphics", "World", { apply = function(v) setGamma(v) end })
    add("Flash", "Frame Boost", "⚡", "Graphics", "Frame", { apply = function() refreshFlash() end })

    add("Bridge", "Bridge Fill", "🌉", "World", "World", { apply = function(v) setBridge(v) if not v then X.dropPad() end end })
    add("TeleDoor", "Teleport Door", "🌀", "World", "World", { act = function() X.teleportDoor() end })
    add("TeleBack", "Go Back", "↩", "World", "World", { act = function() X.teleportBack() end })
    add("NextRoom", "Next Room", "⏭", "World", "World", { act = function() X.skipRooms(1) end })
    add("PrevRoom", "Previous Room", "⏮", "World", "World", { act = function() X.skipRooms(-1) end })

    add("Jump", "Jump Button", "🦘", "Player", "Movement", { apply = function(v) X.setJump(v) end })
    add("SpeedOn", "Speed", "🏃", "Player", "Movement", { apply = function(v) setSpeed(v) end })
    add("Noclip", "Noclip", "👻", "Player", "Movement", { apply = function(v) setNoclip(v) end })
    add("Freecam", "Freecam", "🎥", "Player", "Movement", { keyboard = true, apply = function(v) setFreecam(v) end })
    add("FovOn", "Field of View", "🔭", "Player", "Movement", { apply = function(v) setFov(v) end })
    add("AutoCollect", "Auto Item", "🤲", "Player", "Automation", { apply = function(v)
        if v and type(fireproximityprompt) ~= "function" then notify("No fireproximityprompt, using fallback", "fpp") end
    end })
    add("Instant", "Instant Use", "👆", "Player", "Automation", { apply = function(v) task.spawn(sweepPrompts, not v) end })
    add("ReachOn", "Long Reach", "🖐", "Player", "Automation", { apply = function(v) setReach(v) end })

    add("Radar", "Radar", "📡", "Home", "Interface", { apply = function(v) X.setRadar(v) end })
    add("Time", "Timer", "⏱", "Home", "Interface", { apply = function(v) setTimer(v) end })
    add("Stats", "FPS / ms", "📶", "Home", "Interface", { apply = function(v) setStats(v) end })
    add("RoomCounter", "Room Counter", "🔢", "Home", "Interface", { apply = function(v) X.setRoomCounter(v) end })

    add("Terminal", "Terminal", "⌨", "Settings", "Config", { act = function() X.setTerm(true) end })
    add("Rescan", "Rescan Map", "🔄", "Settings", "Config", { act = function()
        task.spawn(function()
            safe("rescan", fullSweep)
            notify("Rescan complete", "rescan")
        end)
    end })
    add("SaveCfg", "Save Config", "💾", "Settings", "Config", { act = function()
        notify(saveConfig() and "Config saved" or "Config saving is not supported", "cfg")
    end })
    add("Unload", "Unload", "⛔", "Settings", "Config", { act = function() genv.open2_unload() end })

    function X.get(f)
        if f.get then return f.get() end
        return S[f.key] and true or false
    end

    local painters = {}
    function X.onPaint(fn) painters[#painters + 1] = fn end
    X.repaint = function()
        for _, p in ipairs(painters) do p() end
        if X.repaintAdv then X.repaintAdv() end
    end

    function X.setFeature(id, v)
        local f = map[id]
        if not f or f.act then return end
        if f.keyboard and v and not UserInputService.KeyboardEnabled then
            notify(f.name .. " needs a keyboard", "kb")
            return
        end
        if f.set then
            safe("feature " .. id, f.set, v)
        else
            S[f.key] = v
            if f.apply then safe("feature " .. id, f.apply, v) end
        end
        reconcile()
        X.repaint()
        scheduleSave()
        if X.toast then X.toast(f.name .. (v and "  On" or "  Off")) end
    end

    function X.activate(id)
        local f = map[id]
        if not f then return end
        if f.act then
            task.spawn(safe, f.name, f.act)
            if X.toast then X.toast(f.name) end
        else
            X.setFeature(id, not X.get(f))
        end
    end

    function X.activeNames()
        local out = {}
        for _, id in ipairs({ "AutoCollect", "Noclip", "Freecam", "SpeedOn", "Bridge", "Jump", "Shader" }) do
            if X.get(map[id]) then out[#out + 1] = map[id].name end
        end
        if X.scanning then out[#out + 1] = "Scanning" end
        return out
    end
end)()

;(function()
    local U = X.U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local red = Color3.fromRGB(222, 42, 34)
    local ORDER = { "MonESP", "ItemESP", "Shader", "Motion", "AutoCollect", "Jump", "TeleDoor", "Bridge",
        "Noclip", "SpeedOn", "Gamma", "DoorESP", "MonHL", "Radar", "Freecam", "Flash" }
    local PAGES = math.ceil(#ORDER / 4)

    local island = U.frame(gui, { Name = "Island", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
        Size = UDim2.fromOffset(152, 36), BackgroundColor3 = black, ZIndex = 20, Active = true })
    local corner = U.round(island, 19)
    U.shadow(island, 32, 0.55, 8)
    local scale = U.new("UIScale", {}, island)

    local compact = U.button(island, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
    local ripple = U.frame(compact, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 19, 0.5, 0), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = red, BackgroundTransparency = 1 })
    U.round(ripple)
    local dot = U.frame(compact, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 19, 0.5, 0), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = red, Visible = false, ZIndex = 2 })
    U.round(dot)
    local label = U.text(compact, "open2", 13, white, { Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -68, 1, 0), TextXAlignment = Enum.TextXAlignment.Center,
        Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
    U.track(label, island)
    local bars = {}
    for i = 1, 4 do
        bars[i] = U.frame(compact, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -34 + i * 5, 0.5, 0), Size = UDim2.fromOffset(3, 4),
            BackgroundColor3 = Color3.fromRGB(48, 209, 88), Visible = false })
        U.round(bars[i])
    end

    local bubble = U.button(gui, { Name = "IslandBubble", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 58, 0, 8),
        Size = UDim2.fromOffset(36, 36), BackgroundColor3 = black, Visible = false, ZIndex = 19 })
    U.round(bubble)
    U.shadow(bubble, 20, 0.6, 6)
    local halo = U.frame(bubble, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = red, BackgroundTransparency = 0.7 })
    U.round(halo)
    local core = U.frame(bubble, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = red, ZIndex = 2 })
    U.round(core)
    local countLabel = U.text(core, "1", 11, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 3 })
    U.track(countLabel, core)

    local panel = U.frame(island, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
    local title = U.text(panel, "Controls", 17, white, { Position = UDim2.fromOffset(22, 14), Size = UDim2.fromOffset(120, 22), Font = Enum.Font.GothamBold })
    U.track(title, island)
    local status = U.text(panel, "", 11, Color3.fromRGB(170, 170, 180), { Position = UDim2.new(0, 140, 0, 15), Size = UDim2.new(1, -162, 0, 20), TextXAlignment = Enum.TextXAlignment.Right })
    U.track(status, island)
    local view = U.frame(panel, { Position = UDim2.fromOffset(14, 46), Size = UDim2.new(1, -28, 0, 110), BackgroundTransparency = 1, ClipsDescendants = true })
    local strip = U.frame(view, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
    local pageDots = {}
    local dotRow = U.frame(panel, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 165), Size = UDim2.fromOffset(PAGES * 16, 6), BackgroundTransparency = 1 })
    for i = 1, PAGES do
        pageDots[i] = U.frame(dotRow, { Position = UDim2.fromOffset((i - 1) * 16 + 4, 0), Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 0.7 })
        U.round(pageDots[i])
    end

    local page, pageWidth, swiping = 0, 424, false
    local ps = { x = 0, v = 0, t = 0, k = 260, d = 28 }
    local tiles = {}

    local function setPage(n)
        page = math.clamp(n, 0, PAGES - 1)
        ps.t = -page * pageWidth
        for i, d in ipairs(pageDots) do
            U.tween(d, 0.25, { BackgroundTransparency = (i - 1 == page) and 0 or 0.7 })
        end
    end

    for index, id in ipairs(ORDER) do
        local f = X.featureMap[id]
        local b = U.button(strip, { BackgroundColor3 = Color3.fromRGB(28, 28, 32) })
        U.round(b, 24)
        local ico = U.frame(b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Color3.fromRGB(58, 58, 64) })
        U.round(ico)
        U.text(ico, f.icon, 20, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
        local name = U.text(b, f.name, 12, white, { Position = UDim2.fromOffset(4, 60), Size = UDim2.new(1, -8, 0, 28), TextXAlignment = Enum.TextXAlignment.Center,
            TextWrapped = true, Font = Enum.Font.GothamBold })
        local state = U.text(b, "", 10, Color3.fromRGB(160, 160, 170), { Position = UDim2.fromOffset(4, 90), Size = UDim2.new(1, -8, 0, 12), TextXAlignment = Enum.TextXAlignment.Center })
        U.track(name, b)
        U.track(state, b)
        local base = 0
        local sc = U.press(b, {
            begin = function() base = ps.x end,
            move = function(_, d)
                if math.abs(d.X) > 10 then
                    swiping = true
                    ps.x, ps.v = base + d.X, 0
                    strip.Position = UDim2.fromOffset(ps.x, 0)
                end
            end,
            finish = function(_, d)
                swiping = false
                if d.X < -40 then setPage(page + 1) elseif d.X > 40 then setPage(page - 1) end
            end,
            tap = function() X.activate(id) end,
            hold = function() X.openAdv(f.adv) end,
        })
        local function paint()
            local on = not f.act and X.get(f)
            U.tween(b, 0.28, { BackgroundColor3 = on and Color3.fromRGB(246, 246, 250) or Color3.fromRGB(28, 28, 32) })
            U.tween(ico, 0.28, { BackgroundColor3 = on and Color3.fromRGB(10, 132, 255) or Color3.fromRGB(58, 58, 64) })
            name.TextColor3 = on and black or white
            state.TextColor3 = on and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(160, 160, 170)
            state.Text = f.act and "Run" or (on and "On" or "Off")
        end
        X.onPaint(paint)
        tiles[index] = { b = b, sc = sc }
    end

    local function width()
        return math.min(452, U.viewport().X - 16)
    end

    local function layout()
        pageWidth = width() - 28
        local tw = math.floor((pageWidth - 24) / 4)
        for i, t in ipairs(tiles) do
            local pg, col = math.floor((i - 1) / 4), (i - 1) % 4
            t.b.Position = UDim2.fromOffset(pg * pageWidth + col * (tw + 8), 0)
            t.b.Size = UDim2.fromOffset(tw, 108)
        end
        setPage(page)
        ps.x = ps.t
        strip.Position = UDim2.fromOffset(ps.x, 0)
    end

    local token = 0
    local alertText, alertUntil = nil, 0

    X.setIsland = function(open)
        if X.booting then return end
        if open and X.menuShown then return end
        X.islandOpen = open
        token = token + 1
        local mine = token
        X.mouseSync()
        if open then
            compact.Visible = false
            bubble.Visible = false
            layout()
            X.repaint()
            local w = width()
            U.tween(island, 0.18, { Size = UDim2.fromOffset(w + 22, 150), Position = UDim2.new(0.5, 0, 0, 14) }, Enum.EasingStyle.Quad)
            U.tween(corner, 0.3, { CornerRadius = UDim.new(0, 40) })
            task.delay(S.Anim and 0.17 or 0, function()
                if mine ~= token then return end
                U.tween(island, 0.5, { Size = UDim2.fromOffset(w, 182) }, Enum.EasingStyle.Back)
                panel.Visible = true
                panel.Position = UDim2.fromOffset(0, -18)
                U.tween(panel, 0.45, { Position = UDim2.new() })
                for i, t in ipairs(tiles) do
                    t.sc.Scale = 0.55
                    task.delay(((i - 1) % 4) * 0.04, function() U.tween(t.sc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back) end)
                end
            end)
            if S.Blur then X.blur("island", 11) end
        else
            X.blur("island", 0)
            panel.Visible = false
            compact.Visible = true
            U.tween(island, 0.48, { Size = UDim2.fromOffset(152, 36), Position = UDim2.new(0.5, 0, 0, 8) }, Enum.EasingStyle.Back)
            U.tween(corner, 0.4, { CornerRadius = UDim.new(0, 19) })
        end
    end

    local function announce(msg, time)
        if X.booting or X.islandOpen or X.menuShown then return end
        alertText, alertUntil = msg, os.clock() + time
        U.tween(island, 0.5, { Size = UDim2.fromOffset(math.min(330, U.viewport().X - 90), 36) }, Enum.EasingStyle.Back)
    end
    X.islandAlert = function(msg) announce(msg, 2.6) end
    X.toast = function(msg) announce(msg, 1.3) end

    X.onMenu = function(open)
        if X.booting then return end
        if open then
            if X.islandOpen then X.setIsland(false) end
            bubble.Visible = false
            U.tween(island, 0.32, { Position = UDim2.new(0.5, 0, 0, -90) })
        else
            U.tween(island, 0.5, { Position = UDim2.new(0.5, 0, 0, 8) }, Enum.EasingStyle.Back)
        end
    end

    U.pointer(compact, { tap = function() X.setIsland(true) end, hold = function() X.openAdv("Interface") end })
    U.pointer(bubble, { tap = function() X.setIsland(true) end })

    connect(UserInputService.InputChanged, function(i)
        if not X.islandOpen or i.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        local p, a, s = i.Position, island.AbsolutePosition, island.AbsoluteSize
        if p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y then
            setPage(page + (i.Position.Z > 0 and -1 or 1))
        end
    end)

    local t, statusAcc, bubbleX = 0, 1, 40
    local active = {}
    X.islandStep = function(dt)
        t = t + dt
        statusAcc = statusAcc + dt
        if statusAcc >= 0.4 then
            statusAcc = 0
            active = X.activeNames()
            if X.islandOpen then
                status.Text = "Room " .. tostring(readCurrentRoom() or "-") .. "  ·  " .. (X.fps or 0) .. " FPS  ·  " .. #active .. " active"
            end
        end
        if not swiping and X.islandOpen then
            U.spring(ps, dt)
            strip.Position = UDim2.fromOffset(ps.x, 0)
        end
        local rec = #active > 0
        local alerting = os.clock() < alertUntil
        if alertText and not alerting then
            alertText = nil
            if not X.islandOpen then U.tween(island, 0.45, { Size = UDim2.fromOffset(152, 36) }, Enum.EasingStyle.Back) end
        end
        local phase = (t * 0.8) % 1
        if compact.Visible then
            dot.Visible = rec
            ripple.Size = UDim2.fromOffset(10 + phase * 16, 10 + phase * 16)
            ripple.BackgroundTransparency = rec and (0.45 + phase * 0.55) or 1
            dot.BackgroundTransparency = 0.12 + 0.12 * math.sin(t * 5)
            label.Text = alertText or (rec and active[math.floor(t / 2) % #active + 1]) or "open2"
            local eq = rec or alerting
            for i, b in ipairs(bars) do
                b.Visible = eq
                if eq then b.Size = UDim2.fromOffset(3, 4 + 11 * math.abs(math.sin(t * 6 + i * 1.4))) end
            end
        end
        local show = rec and not X.islandOpen and not X.menuShown and not X.booting
        local half = island.AbsoluteSize.X / 2
        local target = show and (half + 24) or (half - 20)
        bubbleX = bubbleX + (target - bubbleX) * (1 - math.exp(-dt * 11))
        if show then bubble.Visible = true elseif bubbleX < half - 12 or X.islandOpen or X.menuShown then bubble.Visible = false end
        if bubble.Visible then
            bubble.Position = UDim2.new(0.5, bubbleX, 0, 8)
            countLabel.Text = tostring(#active)
            halo.Size = UDim2.fromOffset(18 + phase * 16, 18 + phase * 16)
            halo.BackgroundTransparency = 0.55 + phase * 0.45
        end
    end

    X.island = { frame = island, scale = scale, corner = corner, compact = compact, order = ORDER, pages = PAGES }
end)()

;(function()
    local U = X.U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local ink = U.ink
    local blue = Color3.fromRGB(10, 132, 255)
    local TABS = { { "Home", "🏠" }, { "Visuals", "👁" }, { "Graphics", "🌆" }, { "World", "🌉" }, { "Player", "🏃" }, { "Settings", "⚙" }, { "Advanced", "🎛" } }

    local root = U.frame(gui, { Name = "Menu", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 5 })
    local frost = U.frame(root, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 40), Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(240, 242, 248), BackgroundTransparency = 1, Active = true })
    U.round(frost, 36)
    U.backdrop(frost)
    local body = U.frame(root, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 1), BackgroundTransparency = 1, ZIndex = 2 })

    local header = U.button(body, { Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, -70, 0, 62), BackgroundTransparency = 1 })
    local title = U.text(header, "Home", 30, ink, { Position = UDim2.fromOffset(26, 6), Size = UDim2.new(1, -26, 0, 34), Font = Enum.Font.GothamBold })
    local subtitle = U.text(header, "open2 " .. K.VERSION, 12, Color3.fromRGB(60, 60, 70), { Position = UDim2.fromOffset(27, 42), Size = UDim2.new(1, -27, 0, 16) })
    U.track(title, frost)
    U.track(subtitle, frost)
    local close = U.button(body, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 68), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 0.25 })
    U.round(close)
    U.text(close, "✕", 15, ink, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })

    local holder2 = U.frame(body, { Position = UDim2.fromOffset(16, 126), Size = UDim2.new(1, -32, 1, -250), BackgroundTransparency = 1, ClipsDescendants = true })

    local dock = U.frame(body, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(700, 72), BackgroundColor3 = black })
    U.round(dock, 32)
    U.shadow(dock, 34, 0.55, 10)
    local rail = U.new("ScrollingFrame", { Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 1, -16), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.fromOffset(#TABS * 96, 0) }, dock)
    local indicator = U.frame(rail, { Position = UDim2.fromOffset(2, 0), Size = UDim2.fromOffset(92, 56), ZIndex = 1 })
    U.round(indicator, 24)

    local grabHit = U.button(gui, { Name = "Grabber", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(250, 26),
        BackgroundTransparency = 1, ZIndex = 8 })
    local grab = U.frame(grabHit, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(134, 5) })
    U.round(grab)
    U.shadow(grab, 8, 0.6, 1)

    local pages, chips, current = {}, {}, "Home"
    local heroLabel
    local isOpen, dragging, hiding = false, false, false
    local m = { x = 0, v = 0, t = 0, k = 240, d = 27 }
    local lastDrawn = -1

    local function height()
        local h = gui.AbsoluteSize.Y
        return h > 100 and h or U.viewport().Y
    end

    local function layoutDock()
        local vw = U.viewport().X
        dock.Size = UDim2.fromOffset(math.min(#TABS * 96 + 20, vw - 18), 72)
    end

    local function contentWidth()
        return U.viewport().X - 32
    end

    local function sizeGrid(page)
        local w = math.min(contentWidth() - 8, 980)
        local cols = math.clamp(math.floor(w / 156), 2, 6)
        page.layout.CellSize = UDim2.fromOffset(math.floor((w - (cols - 1) * 10) / cols), 104)
        page.grid.Size = UDim2.new(0, w, 0, 0)
    end

    local function tile(page, f)
        local b = U.button(page.grid, { BackgroundTransparency = 0.5, LayoutOrder = #page.tiles + 1 })
        U.round(b, 24)
        local ico = U.frame(b, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.fromRGB(205, 208, 216) })
        U.round(ico)
        U.text(ico, f.icon, 19, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
        local state = U.text(b, "", 11, Color3.fromRGB(70, 70, 80), { Position = UDim2.new(1, -62, 0, 14), Size = UDim2.fromOffset(50, 16), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold })
        local name = U.text(b, f.name, 13, ink, { Position = UDim2.fromOffset(13, 60), Size = UDim2.new(1, -20, 0, 34), TextWrapped = true, Font = Enum.Font.GothamBold,
            TextYAlignment = Enum.TextYAlignment.Top })
        U.track(name, b)
        U.track(state, b)
        local sc = U.press(b, { tap = function() X.activate(f.id) end, hold = function() X.openAdv(f.adv) end })
        X.onPaint(function()
            local on = not f.act and X.get(f)
            U.tween(b, 0.25, { BackgroundTransparency = on and 0 or 0.48 })
            U.tween(ico, 0.25, { BackgroundColor3 = on and blue or Color3.fromRGB(120, 124, 136) })
            state.Text = f.act and "›" or (on and "On" or "Off")
            state.TextColor3 = on and Color3.fromRGB(0, 82, 180) or Color3.fromRGB(70, 70, 80)
        end)
        page.tiles[#page.tiles + 1] = sc
    end

    local function newPage(name)
        local scroll = U.new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = Color3.fromRGB(90, 90, 100), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false }, holder2)
        U.new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, scroll)
        local page = { scroll = scroll, tiles = {} }
        if name == "Home" then
            local hero = U.frame(scroll, { Size = UDim2.new(1, -12, 0, 88), BackgroundTransparency = 0.1, LayoutOrder = 1 })
            U.round(hero, 26)
            U.gloss(hero)
            U.text(hero, "Hi " .. LP.DisplayName, 18, ink, { Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -40, 0, 24), Font = Enum.Font.GothamBold })
            heroLabel = U.text(hero, "", 12, Color3.fromRGB(50, 50, 62), { Position = UDim2.fromOffset(20, 44), Size = UDim2.new(1, -40, 0, 34), TextWrapped = true })
            U.track(heroLabel, hero)
        end
        page.grid = U.frame(scroll, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 })
        page.layout = U.new("UIGridLayout", { CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page.grid)
        for _, f in ipairs(X.features) do
            if f.cat == name then tile(page, f) end
        end
        if name == "Home" then
            for _, id in ipairs({ "TeleDoor", "Shader", "Motion", "Jump", "AutoCollect", "Terminal" }) do tile(page, X.featureMap[id]) end
        end
        local hint = U.text(scroll, "Tap to turn on or off  ·  Hold for advanced settings", 11, Color3.fromRGB(55, 55, 66),
            { Size = UDim2.new(1, 0, 0, 24), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 3 })
        U.track(hint, frost)
        pages[name] = page
    end

    local function stagger(page)
        for i, sc in ipairs(page.tiles) do
            sc.Scale = 0.6
            task.delay(math.min(i, 14) * 0.028, function() U.tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back) end)
        end
    end

    local function tabIndex(name)
        for i, t in ipairs(TABS) do
            if t[1] == name then return i end
        end
        return 1
    end

    local function select(name)
        if name == "Advanced" then
            X.openAdv("Monsters")
            return
        end
        local from = tabIndex(current)
        current = name
        local i = tabIndex(name)
        title.Text = name
        for n, p in pairs(pages) do p.scroll.Visible = n == name end
        local page = pages[name]
        sizeGrid(page)
        if i ~= from then
            page.scroll.Position = UDim2.fromScale(i > from and 0.35 or -0.35, 0)
            U.tween(page.scroll, 0.5, { Position = UDim2.new() }, Enum.EasingStyle.Back)
        end
        U.tween(indicator, 0.45, { Position = UDim2.fromOffset((i - 1) * 96 + 2, 0) }, Enum.EasingStyle.Back)
        for n, c in pairs(chips) do
            local on = n == name
            c.icon.TextColor3 = on and black or white
            c.name.TextColor3 = on and black or white
        end
        stagger(page)
    end

    for i, t in ipairs(TABS) do
        local b = U.button(rail, { Position = UDim2.fromOffset((i - 1) * 96 + 2, 0), Size = UDim2.fromOffset(92, 56), BackgroundTransparency = 1, ZIndex = 2 })
        local icon = U.text(b, t[2], 19, white, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 24), TextXAlignment = Enum.TextXAlignment.Center })
        local name = U.text(b, t[1], 11, white, { Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
        chips[t[1]] = { icon = icon, name = name }
        U.press(b, { tap = function() select(t[1]) end })
    end
    for _, t in ipairs(TABS) do
        if t[1] ~= "Advanced" then newPage(t[1]) end
    end

    local function draw()
        local p = math.clamp(m.x, 0, 1)
        root.Visible = p > 0.002
        local vh = height()
        frost.Size = UDim2.new(1, 0, p, p > 0 and 40 or 0)
        frost.BackgroundTransparency = 1 - 0.74 * math.min(1, p * 1.6)
        body.Position = UDim2.new(0, 0, 1 - m.x, 0)
        grabHit.Position = UDim2.new(0.5, 0, 0, (vh - 10) - 94 * p)
        grab.BackgroundColor3 = white:Lerp(Color3.fromRGB(70, 70, 82), p)
        grab.Size = UDim2.fromOffset(134 - 70 * p * (1 - p), 5)
        X.blur("menu", S.Blur and 26 * p or 0, true)
    end

    local function hideIsland(v)
        if hiding == v then return end
        hiding = v
        if X.onMenu then X.onMenu(v) end
    end

    local function setMenu(open)
        local was = isOpen
        isOpen = open
        m.t = open and 1 or 0
        X.menuShown = open
        setMenuOpen(open)
        X.mouseSync()
        hideIsland(open)
        if open and not was then
            layoutDock()
            sizeGrid(pages[current])
            X.repaint()
            stagger(pages[current])
        elseif not open and X.closeAdv then
            X.closeAdv()
        end
    end
    X.openMenu = function() setMenu(true) end
    X.closeMenu = function() setMenu(false) end
    X.toggleMenu = function() setMenu(not isOpen) end
    X.menuIsOpen = function() return isOpen end

    local startX = 0
    local function dragMove(_, d)
        dragging = true
        m.x = math.clamp(startX - d.Y / (height() * 0.6), 0, 1.04)
        m.v = 0
        if m.x > 0.06 then hideIsland(true) end
        draw()
    end
    local function dragEnd(_, _, p)
        dragging = false
        if not p.moved then return end
        local target
        if p.vy < -350 then
            target = true
        elseif p.vy > 350 then
            target = false
        else
            target = m.x > (startX < 0.5 and 0.3 or 0.72)
        end
        setMenu(target)
    end
    U.pointer(grabHit, {
        begin = function()
            startX = m.x
            sizeGrid(pages[current])
            layoutDock()
        end,
        move = dragMove,
        finish = dragEnd,
        tap = function() setMenu(not isOpen) end,
    })
    U.pointer(header, {
        begin = function() startX = m.x end,
        move = dragMove,
        finish = dragEnd,
    })
    U.press(close, { tap = function() setMenu(false) end })

    connect(UserInputService.InputChanged, function(i)
        if not isOpen or i.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        local p, a, s = i.Position, dock.AbsolutePosition, dock.AbsoluteSize
        if p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y then
            local most = math.max(0, #TABS * 96 - s.X + 20)
            rail.CanvasPosition = Vector2.new(math.clamp(rail.CanvasPosition.X - i.Position.Z * 96, 0, most), 0)
        end
    end)

    local started = os.clock()
    local heroAcc = 1
    X.menuStep = function(dt)
        if not dragging then U.spring(m, dt) end
        if isOpen then X.blur("menu", S.Blur and 26 * math.clamp(m.x, 0, 1) or 0, true) end
        if m.x ~= lastDrawn or (not isOpen and m.x == 0 and grabHit.Position.Y.Offset ~= height() - 10) then
            lastDrawn = m.x
            draw()
        end
        grabHit.Visible = not X.booting
        heroAcc = heroAcc + dt
        if isOpen and heroLabel and heroAcc >= 0.5 then
            heroAcc = 0
            local n = 0
            for _ in pairs(tracked) do n = n + 1 end
            local up = math.floor(os.clock() - started)
            heroLabel.Text = "Room " .. tostring(readCurrentRoom() or "-") .. "  ·  " .. n .. " tracked  ·  " .. (X.fps or 0) .. " FPS  ·  "
                .. (X.ping or 0) .. " ms\nSession " .. string.format("%d:%02d", math.floor(up / 60), up % 60) .. "  ·  " .. deviceName
        end
    end

    local cam = workspace.CurrentCamera
    if cam then
        connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
            layoutDock()
            if pages[current] then sizeGrid(pages[current]) end
            lastDrawn = -1
        end)
    end
    layoutDock()
    chips.Home.icon.TextColor3, chips.Home.name.TextColor3 = black, black
    pages.Home.scroll.Visible = true
    sizeGrid(pages.Home)
    X.menu = { root = root, dock = dock, frost = frost, grab = grabHit, pages = pages, value = function() return m.x end }
end)()

;(function()
    local U = X.U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local grey = Color3.fromRGB(165, 165, 176)
    local dark = Color3.fromRGB(22, 22, 26)
    local lit = Color3.fromRGB(236, 236, 242)
    local blue = Color3.fromRGB(10, 132, 255)
    local TABS = { "Monsters", "Items", "Objects", "Shader", "Motion", "Movement", "Automation", "World", "Frame", "Interface", "Colors", "Config" }
    local build = {}
    local paints = {}
    local current = "Monsters"
    local order = 0
    local content
    local labels = { mon = {}, item = {}, container = {}, hide = {}, object = {} }
    for _, l in ipairs(D.MON_LABELS) do labels.mon[l] = true end
    for _, l in ipairs(D.ITEM_LABELS) do labels.item[l] = true end
    for _, l in ipairs(D.CONT_LABELS) do labels.container[l] = true end
    for _, l in ipairs(D.HIDE_LABELS) do labels.hide[l] = true end
    X.learn = function(kind, label)
        local k = kind == "hazard" and "object" or kind
        if labels[k] then labels[k][label] = true end
    end

    local panel = U.frame(gui, { Name = "Advanced", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(660, 430),
        BackgroundColor3 = black, Visible = false, ZIndex = 25, Active = true })
    U.round(panel, 32)
    U.shadow(panel, 40, 0.45, 14)
    local scale = U.new("UIScale", {}, panel)
    local head = U.button(panel, { Size = UDim2.new(1, -56, 0, 48), BackgroundTransparency = 1 })
    local title = U.text(head, "Advanced", 19, white, { Position = UDim2.fromOffset(22, 6), Size = UDim2.new(1, -22, 1, -6), Font = Enum.Font.GothamBold })
    U.track(title, panel)
    local close = U.button(panel, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.fromRGB(44, 44, 50) })
    U.round(close)
    U.text(close, "✕", 13, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
    local rail = U.new("ScrollingFrame", { Position = UDim2.fromOffset(14, 52), Size = UDim2.new(1, -28, 0, 34), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.fromOffset(#TABS * 100, 0) }, panel)
    content = U.new("ScrollingFrame", { Position = UDim2.fromOffset(12, 96), Size = UDim2.new(1, -24, 1, -110), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, panel)
    U.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)

    local function nextOrder()
        order = order + 1
        return order
    end
    local function row(h)
        local r = U.frame(content, { Size = UDim2.new(1, -8, 0, h), BackgroundColor3 = dark, LayoutOrder = nextOrder() })
        U.round(r, 16)
        return r
    end
    local function repaint()
        for _, p in ipairs(paints) do p() end
    end
    X.repaintAdv = function()
        if panel.Visible then repaint() end
    end
    local function changed()
        reconcile()
        scheduleSave()
        X.repaint()
    end

    local function section(str)
        local l = U.text(content, string.upper(str), 11, grey, { Size = UDim2.new(1, -8, 0, 22), LayoutOrder = nextOrder(), Font = Enum.Font.GothamBold })
        U.track(l, panel)
    end
    local function info(str)
        local r = row(0)
        r.AutomaticSize = Enum.AutomaticSize.Y
        local l = U.text(r, str, 12, grey, { Size = UDim2.new(1, -28, 0, 0), Position = UDim2.fromOffset(14, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true })
        U.new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, r)
        U.track(l, r)
        return l
    end
    local function toggle(name, sub, get, set)
        local b = U.button(content, { Size = UDim2.new(1, -8, 0, sub and 50 or 40), BackgroundColor3 = dark, LayoutOrder = nextOrder() })
        U.round(b, 16)
        local t = U.text(b, name, 14, white, { Position = UDim2.fromOffset(16, sub and 8 or 0), Size = UDim2.new(1, -70, 0, sub and 18 or 40), Font = Enum.Font.GothamBold })
        local s = sub and U.text(b, sub, 11, grey, { Position = UDim2.fromOffset(16, 28), Size = UDim2.new(1, -32, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd })
        local mark = U.text(b, "", 12, grey, { Position = UDim2.new(1, -54, 0, sub and 8 or 0), Size = UDim2.fromOffset(40, sub and 18 or 40), TextXAlignment = Enum.TextXAlignment.Right })
        U.track(t, b)
        U.track(mark, b)
        local function paint()
            local on = get()
            b.BackgroundColor3 = on and lit or dark
            t.TextColor3 = on and black or white
            if s then s.TextColor3 = on and Color3.fromRGB(70, 70, 80) or grey end
            mark.Text = on and "On" or "Off"
            mark.TextColor3 = on and Color3.fromRGB(0, 82, 180) or grey
        end
        paints[#paints + 1] = paint
        U.press(b, { tap = function()
            safe(name, set, not get())
            changed()
        end })
    end
    local function feature(id, sub)
        local f = X.featureMap[id]
        toggle(f.name, sub, function() return X.get(f) end, function(v) X.setFeature(id, v) end)
    end
    local function plain(name, sub, key, cb)
        toggle(name, sub, function() return S[key] and true or false end, function(v)
            S[key] = v
            if cb then cb(v) end
        end)
    end
    local function slider(name, key, min, max, cb)
        local r = row(56)
        local t = U.text(r, name, 13, white, { Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -90, 0, 18), Font = Enum.Font.GothamBold })
        local v = U.text(r, "", 13, grey, { Position = UDim2.new(1, -76, 0, 8), Size = UDim2.fromOffset(60, 18), TextXAlignment = Enum.TextXAlignment.Right })
        U.track(t, r)
        U.track(v, r)
        local track = U.frame(r, { Position = UDim2.new(0, 16, 0, 37), Size = UDim2.new(1, -32, 0, 6), BackgroundColor3 = Color3.fromRGB(56, 56, 62) })
        U.round(track)
        local fill = U.frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = blue })
        U.round(fill)
        local knob = U.frame(fill, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(18, 18) })
        U.round(knob)
        U.shadow(knob, 8, 0.5, 2)
        local function paint()
            local a = math.clamp((S[key] - min) / (max - min), 0, 1)
            fill.Size = UDim2.fromScale(a, 1)
            v.Text = tostring(S[key])
        end
        paints[#paints + 1] = paint
        local hit = U.button(r, { Position = UDim2.fromOffset(6, 26), Size = UDim2.new(1, -12, 0, 30), BackgroundTransparency = 1 })
        local function set(x)
            local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            local val = math.floor(min + a * (max - min) + 0.5)
            if val ~= S[key] then
                S[key] = val
                paint()
                if cb then safe(name, cb, val) end
            end
        end
        U.pointer(hit, {
            begin = function(pos)
                content.ScrollingEnabled = false
                set(pos.X)
            end,
            move = function(pos) set(pos.X) end,
            finish = function()
                content.ScrollingEnabled = true
                scheduleSave()
                repaint()
            end,
        })
    end
    local function chipButton(parent, str, get, tap)
        local b = U.button(parent, { BackgroundColor3 = Color3.fromRGB(44, 44, 50) })
        U.round(b, 13)
        local t = U.text(b, str, 12, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
        U.track(t, b)
        paints[#paints + 1] = function()
            local on = get()
            b.BackgroundColor3 = on and lit or Color3.fromRGB(44, 44, 50)
            t.TextColor3 = on and black or white
        end
        U.press(b, { tap = function()
            safe(str, tap)
            changed()
        end })
        return b
    end
    local function segment(name, options, get, set)
        local cols = math.min(4, #options)
        local lines = math.ceil(#options / cols)
        local r = row(34 + lines * 34)
        local t = U.text(r, name, 13, white, { Position = UDim2.fromOffset(16, 7), Size = UDim2.new(1, -32, 0, 18), Font = Enum.Font.GothamBold })
        U.track(t, r)
        for i, opt in ipairs(options) do
            local c, l = (i - 1) % cols, math.floor((i - 1) / cols)
            local b = chipButton(r, opt, function() return get() == opt end, function() set(opt) end)
            b.Position = UDim2.new(c / cols, 12 - c * 8 / cols, 0, 30 + l * 34)
            b.Size = UDim2.new(1 / cols, -12, 0, 29)
        end
    end
    local function chips(label, list)
        local r = row(42)
        local t = U.text(r, label, 13, white, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -24 - #list * 56, 1, 0), Font = Enum.Font.GothamBold,
            TextTruncate = Enum.TextTruncate.AtEnd })
        U.track(t, r)
        for i, c in ipairs(list) do
            local b = chipButton(r, c[1], c[2], function() c[3](not c[2]()) end)
            b.Position = UDim2.new(1, -(#list - i + 1) * 56 - 4, 0, 7)
            b.Size = UDim2.fromOffset(52, 28)
        end
    end
    local function action(name, sub, fn)
        local b = U.button(content, { Size = UDim2.new(1, -8, 0, sub and 50 or 40), BackgroundColor3 = dark, LayoutOrder = nextOrder() })
        U.round(b, 16)
        local t = U.text(b, name, 14, white, { Position = UDim2.fromOffset(16, sub and 8 or 0), Size = UDim2.new(1, -50, 0, sub and 18 or 40), Font = Enum.Font.GothamBold })
        if sub then U.text(b, sub, 11, grey, { Position = UDim2.fromOffset(16, 28), Size = UDim2.new(1, -50, 0, 14) }) end
        U.text(b, "›", 20, grey, { Position = UDim2.new(1, -34, 0, 0), Size = UDim2.new(0, 20, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
        U.track(t, b)
        U.press(b, { tap = function() task.spawn(safe, name, fn) end })
    end
    local function keyRow(name, key)
        action(name, "Current: " .. (S[key] ~= "" and S[key] or "None") .. "  ·  tap, then press a key", function()
            X.listening = key
            notify("Press a key for " .. name .. " (Esc cancels, Backspace clears)", "listen")
        end)
    end

    local function sorted(set)
        local out = {}
        for k in pairs(set) do out[#out + 1] = k end
        table.sort(out)
        return out
    end
    local function per(kind, label, list)
        local out = {}
        for _, c in ipairs(list) do
            out[#out + 1] = { c[1], function() return cfgGet(kind, label, c[2]) end, function(v) cfgSet(kind, label, c[2], v) end }
        end
        chips(label, out)
    end

    build.Monsters = function()
        section("All monsters")
        feature("MonESP", "Name label above every monster")
        feature("MonHL", "Two layers: box fill plus engine outline")
        feature("Tracers", "Line from the bottom of the screen")
        plain("Spawn alerts", "Notification when a monster appears", "Notify")
        plain("Alert details", "Direction and distance", "AlertInfo")
        plain("Alert sound", nil, "SoundAlert")
        section("Each monster")
        for _, l in ipairs(sorted(labels.mon)) do
            per("mon", l, { { "ESP", "e" }, { "Glow", "h" }, { "Alert", "a" }, { "Line", "t" } })
        end
    end
    build.Items = function()
        section("Items")
        feature("ItemESP", "Name labels on items")
        feature("ItemHL", "Highlight on items")
        plain("Auto-detect items", "From the pickup prompt", "ItemScan", function(v) if v then task.spawn(fullSweep) end end)
        section("Each item")
        for _, l in ipairs(sorted(labels.item)) do per("item", l, { { "ESP", "e" }, { "Glow", "h" } }) end
    end
    build.Objects = function()
        section("Containers")
        feature("ContESP")
        plain("Container glow", nil, "ContHL")
        for _, l in ipairs(sorted(labels.container)) do per("container", l, { { "ESP", "e" }, { "Glow", "h" } }) end
        section("Hiding spots")
        feature("HideESP")
        plain("Hiding spot glow", nil, "HideHL")
        for _, l in ipairs(sorted(labels.hide)) do per("hide", l, { { "ESP", "e" }, { "Glow", "h" } }) end
        section("Objectives")
        feature("ObjESP")
        plain("Objective glow", nil, "ObjHL")
        feature("Anchor")
        for _, l in ipairs(sorted(labels.object)) do per("object", l, { { "ESP", "e" }, { "Glow", "h" } }) end
    end
    build.Shader = function()
        feature("Shader", "Shadows, gloss, specular streaks, bounce light")
        segment("Look", X.presetOrder, function() return S.ShPreset end, function(v) X.shaderPreset(v) end)
        segment("Shader quality", { "Low", "Medium", "High", "Ultra" }, function() return S.ShaderQuality end, function(v)
            S.ShaderQuality = v
            X.shaderUpdate()
        end)
        section("Custom")
        for _, d in ipairs({
            { "Floor Gloss", "ShFloor", 0, 100 }, { "Bounce Light", "ShBounce", 0, 100 }, { "Reflection", "ShReflect", 0, 100 },
            { "Shadow Softness", "ShSoft", 0, 100 }, { "Bloom / Glow", "ShBloom", 0, 100 }, { "Saturation", "ShSat", -50, 100 },
            { "Contrast", "ShContrast", -20, 60 }, { "Exposure", "ShExposure", -50, 50 }, { "Vignette", "ShVignette", 0, 100 },
            { "Depth of Field", "ShDof", 0, 100 }, { "Ambient (dark corners at 0)", "ShAmbient", 0, 60 }, { "View Light", "ShPov", 0, 100 },
        }) do
            slider(d[1], d[2], d[3], d[4], function() X.shaderUpdate() end)
        end
        action("Request Future lighting", "Needs sethiddenproperty", function()
            local ok = sethiddenproperty and pcall(sethiddenproperty, Lighting, "Technology", Enum.Technology.Future)
            notify(ok and "Future lighting requested" or "Not supported here", "future")
        end)
        info("Roblox has no runtime roughness or metalness value and no mirror reflections. Gloss uses Reflectance, and the light streaks on floors are simulated from the real light positions and your camera.")
    end
    build.Motion = function()
        segment("Motion blur", X.motionOrder, function() return S.Motion end, function(v) X.setMotion(v) end)
        section("Custom")
        for _, d in ipairs({ { "Intensity", "MotionIntensity" }, { "Stretch FOV", "MotionFov" }, { "Sensitivity", "MotionSens" },
            { "Decay (higher fades faster)", "MotionDecay" }, { "Vignette", "MotionVig" } }) do
            slider(d[1], d[2], 0, 100, function()
                if S.Motion ~= "Custom" then X.setMotion("Custom") end
            end)
        end
        info("Slow turns stay sharp. Fast turns blur, widen the view and darken the trailing side. It pauses in menus, Freecam and cutscene cameras, and gives the game its own field of view back when off.")
    end
    build.Movement = function()
        feature("Jump", "Re-enables jumping and the mobile jump button")
        feature("SpeedOn", "Off keeps your original speed")
        slider("Speed value", "SpeedValue", 0, 350)
        feature("Noclip")
        feature("FovOn", "Off keeps the game's field of view")
        slider("FOV value", "FovValue", 40, 120)
        feature("Freecam", "WASD, Q and E, Shift faster")
        slider("Freecam speed", "FreecamSpeed", 10, 200)
    end
    build.Automation = function()
        feature("AutoCollect", "Opens containers and picks up items in range")
        plain("Collect items", nil, "AutoItems")
        plain("Open containers", nil, "AutoConts")
        plain("Collect gold", nil, "AutoGold")
        plain("Only when looking", nil, "AutoLook")
        slider("Auto Item range", "AutoRange", 8, 120)
        feature("Instant", "Hold prompts fire instantly")
        feature("ReachOn", "Longer prompt distance")
        slider("Reach multiplier", "ReachMult", 1, 4, function() if S.ReachOn then setReach(true) end end)
    end
    build.World = function()
        feature("Bridge", "Fills gaps in rooms 141 to 150")
        segment("Bridge mode", { "Follow", "Scan", "Link" }, function() return S.BridgeMode end, function(v)
            S.BridgeMode = v
            X.dropPad()
            setBridge(S.Bridge)
        end)
        plain("Show bridge parts", "Makes the floor visible for checking", "BridgeShow", function() setBridge(S.Bridge) end)
        plain("Bridge in any room", "For testing outside 141 to 150", "BridgeAnywhere")
        plain("Floor 2 only", "Gamma and items only on The Mines", "Floor2Only")
        feature("Gamma", "Full light, turns Shader off")
        section("Teleport")
        action("Teleport to door", nil, function() X.teleportDoor() end)
        action("Go back", "Return to where you teleported from", function() X.teleportBack() end)
        slider("Skip amount", "SkipAmount", 1, 25)
        action("Skip forward", nil, function() X.skipRooms(S.SkipAmount) end)
        action("Skip back", nil, function() X.skipRooms(-S.SkipAmount) end)
        slider("Go to room", "GoToRoom", 1, 200)
        action("Teleport to room", nil, function() X.teleportToRoom(S.GoToRoom) end)
    end
    build.Frame = function()
        feature("Flash", "Turns off heavy effects for stable FPS")
        for _, d in ipairs({ { "Lights", "FlLights" }, { "Shadows", "FlShadows" }, { "Post effects", "FlEffects" }, { "Reflections", "FlReflect" },
            { "Sky and fog", "FlSky" }, { "Particles", "FlParticles" }, { "Game highlights", "FlGameHL" }, { "Other players' animations", "FlAnim" },
            { "Lowest quality level", "FlQuality" }, { "Decals and textures", "FlDecals" } }) do
            plain(d[1], nil, d[2], function() if S.Flash then task.spawn(refreshFlash) end end)
        end
    end
    build.Interface = function()
        plain("Animations", "Slides, springs and morphs", "Anim")
        plain("Background blur", "Menu and island blur", "Blur")
        plain("Notifications", nil, "Notify")
        plain("Anti AFK", nil, "AntiAFK")
        plain("Show distance", nil, "Dist")
        feature("NearRooms", "Previous, current and next room only")
        feature("Radar")
        slider("Radar range", "RadarRange", 40, 300)
        slider("ESP text size", "TextSize", 12, 26, applyTextSize)
        segment("Device mode", { "Auto", "PC", "Mobile" }, function() return S.DeviceMode end, function(v)
            S.DeviceMode = v
            detectDevice()
            setStats(S.Stats)
        end)
        info("Detected " .. deviceName .. " (" .. tostring(X.deviceWhy) .. "). No feature is locked by device.")
        section("Keys")
        keyRow("Menu key", "MenuKey")
        keyRow("Island key", "IslandKey")
        keyRow("Noclip key", "KeyNoclip")
        keyRow("Speed key", "KeySpeed")
        keyRow("Freecam key", "KeyFreecam")
        keyRow("Gamma key", "KeyGamma")
    end
    build.Colors = function()
        segment("Highlight style", { "Auto", "Chams", "Highlight", "Outline" }, function() return S.Style end, function(v)
            S.Style = v
            recolorAll()
        end)
        for _, c in ipairs({ { "Monsters", "ColMon" }, { "Items", "ColItem" }, { "Containers", "ColCont" }, { "Hiding spots", "ColHide" }, { "Objectives", "ColObj" } }) do
            segment(c[1], D.PALETTE_ORDER, function() return S[c[2]] end, function(v)
                S[c[2]] = v
                recolorAll()
            end)
        end
        feature("DoorESP", "Door number labels")
    end
    build.Config = function()
        action("Terminal", "Full check, live scan and copy log", function() X.setTerm(true) end)
        action("Save config", fsOk and "Also saves automatically" or "This executor cannot write files", function() X.activate("SaveCfg") end)
        action("Load config", nil, function()
            if loadConfig() then
                detectDevice()
                X.applyAll()
                notify("Config loaded", "cfg")
            else
                notify("No saved config found", "cfg")
            end
        end)
        action("Reset config", "Back to defaults", function()
            for k, v in pairs(DEFAULTS) do S[k] = deepCopy(v) end
            detectDevice()
            X.applyAll()
            scheduleSave()
            notify("Settings reset", "cfg")
        end)
        action("Rescan map", nil, function() X.activate("Rescan") end)
        action("Unload", "Removes the script and restores the game", function() genv.open2_unload() end)
        info("open2 " .. K.VERSION .. "  ·  " .. deviceName)
    end

    local tabButtons = {}
    local function show(name)
        if not build[name] then name = "Monsters" end
        current = name
        paints = {}
        order = 0
        for _, c in ipairs(content:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end
        safe("advanced " .. name, build[name])
        repaint()
        title.Text = name
        content.CanvasPosition = Vector2.new(0, 0)
        content.Position = UDim2.fromOffset(46, 96)
        U.tween(content, 0.4, { Position = UDim2.fromOffset(12, 96) }, Enum.EasingStyle.Back)
        for n, t in pairs(tabButtons) do
            local on = n == name
            t.b.BackgroundColor3 = on and lit or dark
            t.l.TextColor3 = on and black or white
        end
    end
    for i, name in ipairs(TABS) do
        local b = U.button(rail, { Position = UDim2.fromOffset((i - 1) * 100, 1), Size = UDim2.fromOffset(95, 31), BackgroundColor3 = dark })
        U.round(b, 15)
        local l = U.text(b, name, 12, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
        U.track(l, b)
        tabButtons[name] = { b = b, l = l }
        U.press(b, { tap = function() show(name) end })
    end

    local function fit()
        local vp = U.viewport()
        panel.Size = UDim2.fromOffset(math.clamp(vp.X - 20, 320, 680), math.clamp(vp.Y - 30, 260, 460))
    end

    X.openAdv = function(tab)
        if X.booting then return end
        if not X.menuIsOpen() then X.openMenu() end
        fit()
        panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.Visible = true
        scale.Scale = 0.82
        U.tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
        show(tab or current)
    end
    X.closeAdv = function()
        panel.Visible = false
        X.listening = nil
    end
    X.refreshAdv = function()
        if panel.Visible then show(current) end
    end

    local origin
    U.pointer(head, {
        begin = function() origin = panel.Position end,
        move = function(_, d) panel.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y) end,
    })
    U.press(close, { tap = X.closeAdv })
    X.adv = { panel = panel, tabs = TABS, show = show }
end)()

;(function()
    local U = X.U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local baseConns, baseMemory = 0, nil
    X.frameTimes, X.frameIndex = {}, 0

    local function memory()
        local ok, v = pcall(function() return StatsService:GetTotalMemoryUsageMb() end)
        if ok and type(v) == "number" then return math.floor(v) end
        return nil
    end
    local function root()
        return LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    end
    local function size(t)
        local n = 0
        for _ in pairs(t) do n = n + 1 end
        return n
    end

    local tests = {}
    local function add(group, name, fn, opts)
        opts = opts or {}
        tests[#tests + 1] = { group = group, name = name, fn = fn, soft = opts.soft, heavy = opts.heavy }
    end

    add("Core", "Functions", function()
        local list = { reconcile = reconcile, addEntry = addEntry, fullSweep = fullSweep, setGamma = setGamma, setSpeed = setSpeed,
            setNoclip = setNoclip, setFreecam = setFreecam, setFov = setFov, setBridge = setBridge, setTimer = setTimer,
            setStats = setStats, setReach = setReach, autoStep = autoStep, promptScan = promptScan, notify = notify }
        local missing = {}
        for k, v in pairs(list) do if type(v) ~= "function" then missing[#missing + 1] = k end end
        return #missing == 0, table.concat(missing, ", ")
    end)
    add("Core", "Modules", function()
        local missing = {}
        for _, k in ipairs({ "shader", "shaderStep", "setMotion", "setJump", "setRadar", "extrasStep", "setIsland", "islandStep", "openMenu",
            "closeMenu", "menuStep", "openAdv", "setTerm", "teleportDoor", "blurStep", "applyAll" }) do
            if type(X[k]) ~= "function" then missing[#missing + 1] = k end
        end
        return #missing == 0, #missing == 0 and "all present" or table.concat(missing, ", ")
    end)
    add("Core", "GUI tree", function()
        return gui.Parent ~= nil and holder.Parent ~= nil and hlHolder.Parent ~= nil and X.overlayGui.Parent ~= nil, parentKind
    end)
    add("Core", "Config schema", function()
        local bad = {}
        for k, v in pairs(DEFAULTS) do
            if type(S[k]) ~= type(v) then bad[#bad + 1] = k end
        end
        return #bad == 0, #bad == 0 and ("rev " .. S.Rev) or table.concat(bad, ", ")
    end)
    add("Core", "Config round trip", function()
        return type(HttpService:JSONDecode(HttpService:JSONEncode(S))) == "table"
    end)
    add("Core", "Config files", function() return fsOk, fsOk and K.CONFIG_FILE or "executor cannot write files" end, { soft = true })
    add("Core", "Keybinds", function()
        for _, k in ipairs({ "MenuKey", "IslandKey" }) do
            if not Enum.KeyCode[S[k]] then return false, k end
        end
        return S.MenuKey ~= S.IslandKey, "menu " .. S.MenuKey .. ", island " .. S.IslandKey
    end)
    add("Rules", "Monster names", function()
        return classify("RushMoving") == "Rush" and classify("GrumbleRig") == "Grumble" and not classify("SeekDem") and not classify("FigurePipe")
    end)
    add("Rules", "Item blacklist", function() return blacklisted("GoldPile") and not blacklisted("Flashlight") end)
    for _, c in ipairs({ "Highlight", "BoxHandleAdornment", "SphereHandleAdornment", "BillboardGui", "BlurEffect", "BloomEffect",
        "ColorCorrectionEffect", "DepthOfFieldEffect", "Atmosphere", "PointLight", "SpecialMesh", "UIGradient" }) do
        add("Engine", "Create " .. c, function() Instance.new(c):Destroy() return true end)
    end
    for _, c in ipairs({ "UIShadow", "UIBlur" }) do
        add("Engine", "Optional " .. c, function() Instance.new(c):Destroy() return true, "class exists" end, { soft = true })
    end
    for _, n in ipairs({ "fireproximityprompt", "setclipboard", "gethui", "identifyexecutor", "sethiddenproperty" }) do
        add("Executor", n, function()
            local env = { fireproximityprompt = fireproximityprompt, setclipboard = setclipboard or toclipboard, gethui = gethui,
                identifyexecutor = identifyexecutor, sethiddenproperty = sethiddenproperty }
            return type(env[n]) == "function", "not available"
        end, { soft = true })
    end
    add("Device", "Detection", function()
        return true, deviceName .. " (" .. tostring(X.deviceWhy) .. "), mode " .. S.DeviceMode .. ", keyboard " .. tostring(UserInputService.KeyboardEnabled)
            .. ", mouse " .. tostring(UserInputService.MouseEnabled) .. ", touch " .. tostring(UserInputService.TouchEnabled)
    end)
    add("Device", "Viewport", function()
        local v = U.viewport()
        return v.X >= 320, math.floor(v.X) .. "x" .. math.floor(v.Y)
    end)
    add("Game", "Character", function() return root() ~= nil and getHum() ~= nil, "root and humanoid" end, { soft = true })
    add("Game", "Jump values", function()
        local h, c = getHum(), LP.Character
        if not h then return false, "no humanoid" end
        return true, "UseJumpPower " .. tostring(h.UseJumpPower) .. ", power " .. tostring(h.JumpPower) .. ", height " .. tostring(h.JumpHeight)
            .. ", CanJump " .. tostring(c:GetAttribute("CanJump"))
    end, { soft = true })
    add("Game", "Rooms", function()
        local cr = workspace:FindFirstChild("CurrentRooms")
        if not cr then return false, "CurrentRooms missing" end
        local names = {}
        for _, r in ipairs(cr:GetChildren()) do names[#names + 1] = r.Name end
        return true, "latest " .. tostring(readCurrentRoom()) .. ", loaded " .. table.concat(names, " ")
    end, { soft = true })
    add("Game", "Current door", function()
        local cr = workspace:FindFirstChild("CurrentRooms")
        local room = cr and cr:FindFirstChild(tostring(readCurrentRoom()))
        local door = room and room:FindFirstChild("Door")
        if not door then return false, "no Door in current room" end
        local p = door:FindFirstChild("Door")
        return true, "panel " .. (p and p.ClassName or "largest part") .. ", entrance " .. tostring(room:FindFirstChild("RoomEntrance", true) ~= nil)
    end, { soft = true })
    add("Game", "Floor", function() return true, isFloor2() and "Mines rules active" or "not the Mines" end)

    local verify = {
        Shader = function()
            local st = X.shaderStats()
            if S.Shader then
                return st.on and st.objects, "parts " .. st.parts .. ", lights " .. st.lights .. ", bounce " .. st.bounce .. ", streaks " .. st.streaks
            end
            return st.restored and not st.folder, "off, originals restored " .. tostring(st.restored)
        end,
        Motion = function()
            local st = X.motionStats()
            if S.Motion == "Off" then return not st.bound and not st.fovModified, "off, FOV untouched " .. tostring(not st.fovModified) end
            return st.bound, st.level .. ", turn " .. st.speed .. " deg/s, strength " .. math.floor(st.k * 100) .. "%"
        end,
        Gamma = function()
            if not (S.Gamma and isFloor2()) then return true, "off or not on Mines" end
            return Lighting.GlobalShadows == false, "brightness " .. Lighting.Brightness
        end,
        SpeedOn = function()
            if not S.SpeedOn then return true, "off" end
            local h = getHum()
            return h ~= nil and h.WalkSpeed == S.SpeedValue, "walkspeed " .. tostring(h and h.WalkSpeed)
        end,
        Noclip = function() return true, S.Noclip and "on" or "off" end,
        Freecam = function() return S.Freecam == fc.active, "setting " .. tostring(S.Freecam) .. ", active " .. tostring(fc.active) end,
        FovOn = function()
            if not S.FovOn then return true, "off" end
            return math.abs(X.baseFov() - S.FovValue) < 1, "base " .. math.floor(X.baseFov())
        end,
        Bridge = function()
            if not S.Bridge then return true, "off" end
            local st = X.bridgeStats()
            return true, S.BridgeMode .. ", active here " .. tostring(st.active) .. ", pad " .. tostring(st.pad) .. ", ground " .. tostring(st.ground and math.floor(st.ground))
        end,
        Jump = function()
            if not S.Jump then return true, "off" end
            local h = getHum()
            return h ~= nil and (h.JumpPower >= 30 or h.JumpHeight >= 4), "power " .. tostring(h and h.JumpPower) .. ", height " .. tostring(h and h.JumpHeight)
        end,
        AutoCollect = function()
            return not S.AutoCollect or type(fireproximityprompt) == "function", (S.AutoCollect and "on" or "off") .. ", prompts " .. size(W.promptReg)
        end,
        DoorESP = function()
            local n = size(doors)
            return not S.DoorESP or n > 0, n .. " door labels"
        end,
        Radar = function() return true, S.Radar and "on" or "off" end,
    }
    local function wireFeatures()
        for _, f in ipairs(X.features) do
            add("Feature", f.name, function()
                if f.act then return type(f.act) == "function", "action ready" end
                if f.key and type(S[f.key]) ~= "boolean" then return false, "setting " .. f.key .. " is not a boolean" end
                if verify[f.id] then return verify[f.id]() end
                return true, X.get(f) and "on" or "off"
            end, { soft = f.id == "AutoCollect" or f.id == "DoorESP" })
        end
    end

    add("ESP", "Visuals attached", function()
        local total, missing, nolabel, kinds = 0, {}, 0, {}
        for _, e in pairs(tracked) do
            total = total + 1
            kinds[e.kind] = (kinds[e.kind] or 0) + 1
            if not e.bb then nolabel = nolabel + 1
            elseif e.want and not e.over and not (e.hl or e.sb or (e.chams and #e.chams > 0)) then missing[#missing + 1] = e.name end
        end
        local d = {}
        for k, v in pairs(kinds) do d[#d + 1] = k .. "=" .. v end
        table.sort(d)
        local text = total .. " tracked " .. table.concat(d, " ") .. ", waiting " .. nolabel
        if #missing > 0 then return false, text .. ", no visual on: " .. table.concat(missing, ", ", 1, math.min(#missing, 10)) end
        return true, text
    end)
    add("ESP", "Monster highlight layers", function()
        local n, box, hl = 0, 0, 0
        for _, e in pairs(tracked) do
            if e.kind == "mon" and e.want then
                n = n + 1
                if e.chams then box = box + 1 end
                if e.hl then hl = hl + 1 end
            end
        end
        return n == 0 or box + hl > 0, n .. " monsters, box layer " .. box .. ", engine highlight " .. hl
    end)
    add("ESP", "Stale entries", function()
        local n = 0
        for m in pairs(tracked) do if not m:IsDescendantOf(workspace) then n = n + 1 end end
        return n == 0, n .. " stale"
    end, { soft = true })
    add("ESP", "Label leak", function()
        local labels = 0
        for _, c in ipairs(holder:GetChildren()) do if c:IsA("BillboardGui") then labels = labels + 1 end end
        local expect = size(tracked) + size(doors)
        return labels <= expect + 2, labels .. " labels for " .. expect .. " targets"
    end, { soft = true })
    add("ESP", "Highlight engine slots", function()
        local mine, other = 0, 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Highlight") and d.Enabled then
                if d.Parent == hlHolder then mine = mine + 1 else other = other + 1 end
            end
        end
        return mine + other <= 31, "script " .. mine .. ", game " .. other .. ", limit 31"
    end, { soft = true, heavy = true })
    add("Probe", "Unlisted rigs (send these to Claude)", function()
        local cr = workspace:FindFirstChild("CurrentRooms")
        local found, seen = {}, {}
        local function look(d)
            if (d:IsA("Humanoid") or d:IsA("AnimationController")) and d.Parent and d.Parent:IsA("Model") then
                local m = d.Parent
                if not seen[m.Name] and not classify(m.Name) and not D.EXCLUDE[string.lower(m.Name)] and not Players:GetPlayerFromCharacter(m) then
                    seen[m.Name] = true
                    found[#found + 1] = m.Name
                end
            end
        end
        if cr then for _, d in ipairs(cr:GetDescendants()) do look(d) end end
        for _, m in ipairs(workspace:GetChildren()) do
            if m:IsA("Model") then
                local h = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")
                if h then look(h) end
            end
        end
        return #found == 0, #found == 0 and "none" or table.concat(found, ", ", 1, math.min(#found, 25))
    end, { soft = true, heavy = true })
    add("Probe", "Prompt actions", function()
        local acts = {}
        for p in pairs(W.promptReg) do
            local a = string.lower(p.ActionText)
            acts[a] = (acts[a] or 0) + 1
        end
        local d = {}
        for a, n in pairs(acts) do d[#d + 1] = (a == "" and "(empty)" or a) .. "=" .. n end
        table.sort(d)
        return true, size(W.promptReg) .. " prompts " .. table.concat(d, " ", 1, math.min(#d, 20))
    end)

    add("Safety", "Single blur effect", function()
        local cam = workspace.CurrentCamera
        local n = 0
        for _, c in ipairs(cam and cam:GetChildren() or {}) do if c.Name == "open2_blur" then n = n + 1 end end
        return n <= 1, n .. " on camera, size " .. tostring(X.blurFx and math.floor(X.blurFx.Size))
    end)
    add("Safety", "Lighting leftovers", function()
        local n = 0
        for _, c in ipairs(Lighting:GetChildren()) do
            if string.sub(c.Name, 1, 9) == "open2_sh_" then n = n + 1 end
        end
        return S.Shader and n >= 3 or (not S.Shader and n == 0), n .. " shader objects, shader " .. tostring(S.Shader)
    end)
    add("Safety", "Connections", function()
        return #conns <= baseConns + 60, #conns .. " (start " .. baseConns .. ")"
    end, { soft = true })
    add("UI", "Island", function()
        return X.island ~= nil and X.island.frame.Parent == gui, "open " .. tostring(X.islandOpen or false) .. ", pages " .. X.island.pages .. " x 4"
    end)
    add("UI", "Menu", function()
        return X.menu ~= nil and X.menu.root.Parent == gui, "open " .. tostring(X.menuIsOpen()) .. ", value " .. string.format("%.2f", X.menu.value())
    end)
    local function shown(o)
        while o and o ~= gui do
            if o:IsA("GuiObject") and not o.Visible then return false end
            o = o.Parent
        end
        return true
    end
    add("UI", "Text contrast", function()
        local function lum(c) return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B end
        local checked, bad = 0, {}
        for label, surface in pairs(U.pairs) do
            if not label.Parent then
                U.pairs[label] = nil
            elseif surface.Parent and surface.BackgroundTransparency < 0.3 and shown(label) then
                checked = checked + 1
                local a, b = lum(label.TextColor3), lum(surface.BackgroundColor3)
                local ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
                if ratio < 2.5 then bad[#bad + 1] = label.Text end
            end
        end
        return #bad == 0, checked .. " labels checked" .. (#bad > 0 and (", low: " .. table.concat(bad, ", ", 1, math.min(#bad, 6))) or "")
    end, { soft = true })
    add("Perf", "Frame rate", function()
        local list = {}
        for _, v in ipairs(X.frameTimes) do list[#list + 1] = v end
        if #list < 30 then return true, "collecting" end
        table.sort(list)
        local sum, spikes = 0, 0
        for _, v in ipairs(list) do
            sum = sum + v
            if v > 0.1 then spikes = spikes + 1 end
        end
        local avg = #list / sum
        local low = 1 / list[math.max(1, math.floor(#list * 0.99))]
        return avg >= 30, "avg " .. math.floor(avg) .. ", 1% low " .. math.floor(low) .. ", spikes " .. spikes
    end, { soft = true })
    add("Perf", "Ping", function() return (X.ping or 0) < 250, (X.ping or 0) .. " ms" end, { soft = true })
    add("Perf", "Memory", function()
        local m = memory()
        if not m then return true, "not readable" end
        baseMemory = baseMemory or m
        return m - baseMemory < 600, m .. " MB, change " .. (m - baseMemory)
    end, { soft = true })
    add("Errors", "Runtime", function() return #X.errors == 0, #X.errors .. " logged" end)

    local function run(t)
        local ok, good, detail = pcall(t.fn)
        local level = "PASS"
        if not ok then
            level, detail = t.soft and "WARN" or "FAIL", good
        elseif not good then
            level = t.soft and "WARN" or "FAIL"
        end
        return level, "[" .. level .. "] " .. t.group .. " / " .. t.name .. (detail and detail ~= "" and (" - " .. tostring(detail)) or "")
    end

    X.bootCheck = function(progress)
        baseConns = #conns
        baseMemory = memory()
        if #tests > 0 and not X.wired then
            X.wired = true
            wireFeatures()
        end
        local pass, warnN, fail = 0, 0, 0
        for i, t in ipairs(tests) do
            if not t.heavy then
                local level = run(t)
                if level == "PASS" then pass = pass + 1 elseif level == "WARN" then warnN = warnN + 1 else fail = fail + 1 end
                if progress then progress(i / #tests, t.group .. " / " .. t.name) end
            end
        end
        return pass, warnN, fail
    end

    local term = U.frame(gui, { Name = "Terminal", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(640, 400),
        BackgroundColor3 = Color3.fromRGB(8, 8, 10), Visible = false, ZIndex = 30, Active = true })
    U.round(term, 24)
    U.shadow(term, 40, 0.45, 14)
    local scale = U.new("UIScale", {}, term)
    local bar = U.button(term, { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 })
    local title = U.text(bar, "Terminal", 15, white, { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -60, 1, 0), Font = Enum.Font.GothamBold })
    U.track(title, term)
    local row = U.frame(term, { Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -24, 0, 30), BackgroundTransparency = 1 })
    local scroll = U.new("ScrollingFrame", { Position = UDim2.fromOffset(12, 80), Size = UDim2.new(1, -24, 1, -92), BackgroundColor3 = black, BorderSizePixel = 0,
        ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, term)
    U.round(scroll, 14)
    local out = U.new("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -18, 0, 0), Position = UDim2.fromOffset(9, 7), AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.Code, TextSize = 12, TextColor3 = Color3.fromRGB(190, 255, 200), TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, ClearTextOnFocus = false, TextEditable = false, MultiLine = true, TextWrapped = true,
        Text = "Press Run to check every feature and keep scanning." }, scroll)

    local lines, status = {}, {}
    local session = 0
    local function write(s)
        lines[#lines + 1] = s
        if #lines > 2500 then table.remove(lines, 6) end
    end
    local function flush()
        out.Text = table.concat(lines, "\n", math.max(1, #lines - 160))
        task.defer(function() scroll.CanvasPosition = Vector2.new(0, 100000) end)
    end

    local function header()
        local exec = "unknown"
        pcall(function() exec = table.concat({ identifyexecutor() }, " ") end)
        local v = U.viewport()
        write("open2 " .. K.VERSION .. " report  " .. os.date("%Y-%m-%d %H:%M:%S"))
        write("PlaceId " .. tostring(game.PlaceId) .. " | executor " .. exec .. " | " .. deviceName .. " " .. math.floor(v.X) .. "x" .. math.floor(v.Y))
        write("Settings: shader " .. tostring(S.Shader) .. " " .. S.ShPreset .. "/" .. S.ShaderQuality .. ", motion " .. S.Motion
            .. ", gamma " .. tostring(S.Gamma) .. ", bridge " .. tostring(S.Bridge) .. " " .. S.BridgeMode .. ", style " .. S.Style)
    end

    local function stop(note)
        session = session + 1
        if X.scanning then
            X.scanning = false
            if note then
                write(os.date("%H:%M:%S ") .. "scan stopped")
                flush()
            end
        end
    end

    local function start()
        stop()
        local mine = session
        X.scanning = true
        lines, status = {}, {}
        task.spawn(function()
            safe("terminal scan", function()
                header()
                local pass, warnN, fail = 0, 0, 0
                for i, t in ipairs(tests) do
                    if mine ~= session then return end
                    local level, text = run(t)
                    status[i] = level
                    write(text)
                    if level == "PASS" then pass = pass + 1 elseif level == "WARN" then warnN = warnN + 1 else fail = fail + 1 end
                    if i % 3 == 0 then
                        flush()
                        task.wait(0.03)
                    end
                end
                write("RESULT: " .. pass .. " pass, " .. warnN .. " warn, " .. fail .. " fail, " .. #tests .. " checks")
                for _, e in ipairs(X.errors) do write("    error: " .. e) end
                write("Live scan running. Only changes and new errors are logged. Visual quality still needs your eyes.")
                flush()
                local cursor, cycle, seenErrors, beat = 0, 0, {}, os.clock()
                for _, e in ipairs(X.errors) do seenErrors[e] = true end
                while running and mine == session and term.Visible do
                    task.wait(0.9)
                    if mine ~= session then return end
                    cycle = cycle + 1
                    local changes = 0
                    for _ = 1, 3 do
                        cursor = cursor % #tests + 1
                        local t = tests[cursor]
                        if not t.heavy or cycle % 4 == 0 then
                            local level, text = run(t)
                            if status[cursor] ~= level then
                                status[cursor] = level
                                write(os.date("%H:%M:%S ") .. "change " .. text)
                                changes = changes + 1
                            end
                        end
                    end
                    for _, e in ipairs(X.errors) do
                        if not seenErrors[e] then
                            seenErrors[e] = true
                            write(os.date("%H:%M:%S ") .. "new error: " .. e)
                            changes = changes + 1
                        end
                    end
                    if os.clock() - beat >= 20 then
                        beat = os.clock()
                        local w, f = 0, 0
                        for _, l in pairs(status) do
                            if l == "WARN" then w = w + 1 elseif l == "FAIL" then f = f + 1 end
                        end
                        write(os.date("%H:%M:%S ") .. "beat room " .. tostring(readCurrentRoom() or "-") .. ", fps " .. (X.fps or 0) .. ", ping " .. (X.ping or 0)
                            .. ", tracked " .. size(tracked) .. ", warn " .. w .. ", fail " .. f)
                        changes = changes + 1
                    end
                    if changes > 0 then flush() end
                end
            end)
            if mine == session then X.scanning = false end
        end)
    end

    local index = 0
    local function button(str, fn, color)
        local b = U.button(row, { Position = UDim2.new(index * 0.2, 2, 0, 0), Size = UDim2.new(0.2, -4, 1, 0), BackgroundColor3 = color or Color3.fromRGB(40, 40, 46) })
        index = index + 1
        U.round(b, 14)
        local t = U.text(b, str, 12, white, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
        U.track(t, b)
        U.press(b, { tap = function() safe("terminal " .. str, fn) end })
    end
    button("▶ Run", start, Color3.fromRGB(0, 100, 200))
    button("■ Stop", function() stop(true) end)
    button("Copy", function()
        local all = table.concat(lines, "\n")
        local clip = setclipboard or toclipboard
        if clip then
            clip(all)
            notify("Report copied (" .. #lines .. " lines)", "copy")
        else
            out.Text = string.sub(all, -180000)
            out:CaptureFocus()
            out.SelectionStart, out.CursorPosition = 1, #out.Text + 1
            notify("Press Ctrl+C to copy", "copy")
        end
    end)
    button("Clear", function()
        lines = {}
        flush()
    end)
    button("Close", function() X.setTerm(false) end)

    X.setTerm = function(open)
        X.termOpen = open
        term.Visible = open
        if open then
            local v = U.viewport()
            term.Size = UDim2.fromOffset(math.clamp(v.X - 20, 320, 660), math.clamp(v.Y - 40, 240, 420))
            scale.Scale = 0.8
            U.tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
        else
            stop()
        end
        X.mouseSync()
    end

    local origin
    U.pointer(bar, {
        begin = function() origin = term.Position end,
        move = function(_, d) term.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y) end,
    })
    X.terminal = { frame = term, start = start, stop = stop, lines = function() return lines end, count = function() return #tests end }
end)()

;(function()
    local U = X.U
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local LogService = game:GetService("LogService")

    local modal = U.new("TextButton", { Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, Visible = false }, gui)
    X.mouseSync = function()
        modal.Visible = (menuOpen or X.islandOpen or X.termOpen) and true or false
        updateMouseBinding()
    end

    pcall(function()
        connect(LogService.MessageOut, function(msg, kind)
            if (kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning) and msg:find("open2", 1, true) then
                X.log(msg)
            end
        end)
    end)

    labelHook = function(kind, label) X.learn(kind, label) end

    X.applyAll = function()
        applyTextSize()
        setDoorsVisible()
        setGamma(S.Gamma)
        X.shader(S.Shader)
        X.shaderUpdate()
        refreshFlash()
        setBridge(S.Bridge)
        setSpeed(S.SpeedOn)
        setNoclip(S.Noclip)
        setFreecam(S.Freecam)
        setFov(S.FovOn)
        setTimer(S.Time)
        setStats(S.Stats)
        setReach(S.ReachOn)
        X.setRoomCounter(S.RoomCounter)
        X.setRadar(S.Radar)
        X.setJump(S.Jump)
        X.setMotion(S.Motion)
        applyNearRooms(S.NearRooms)
        task.spawn(sweepPrompts, not S.Instant)
        recolorAll()
        X.repaint()
        if X.refreshAdv then X.refreshAdv() end
    end

    local frames, acc = 0, 0
    local steps = { "blurStep", "islandStep", "menuStep", "shaderStep", "extrasStep" }
    connect(RunService.RenderStepped, function(dt)
        X.frameIndex = X.frameIndex % 600 + 1
        X.frameTimes[X.frameIndex] = dt
        frames, acc = frames + 1, acc + dt
        if acc >= 0.5 then
            X.fps = math.floor(frames / acc + 0.5)
            frames, acc = 0, 0
            pcall(function() X.ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
            X.statsText()
        end
        for _, name in ipairs(steps) do
            local ok, err = pcall(X[name], dt)
            if not ok then X.log(name .. ": " .. tostring(err)) end
        end
    end)

    connect(UserInputService.InputBegan, function(i, processed)
        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local kc = i.KeyCode
        if X.listening then
            local key = X.listening
            X.listening = nil
            if kc ~= Enum.KeyCode.Escape then
                if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
                    if key ~= "MenuKey" and key ~= "IslandKey" then S[key] = "" end
                elseif not ((key == "MenuKey" and kc.Name == S.IslandKey) or (key == "IslandKey" and kc.Name == S.MenuKey)) then
                    S[key] = kc.Name
                end
                scheduleSave()
            end
            if X.refreshAdv then X.refreshAdv() end
            return
        end
        if UserInputService:GetFocusedTextBox() ~= nil or X.booting then return end
        if X.handleKeybind(kc) then return end
        if kc.Name == S.MenuKey then
            X.toggleMenu()
        elseif kc.Name == S.IslandKey then
            if X.menuIsOpen() then X.closeMenu() end
            X.setIsland(not X.islandOpen)
        end
    end)

    local function start()
        startLoops()
        if S.Flash then safe("flash", refreshFlash) end
        if S.Time then safe("timer", setTimer, true) end
        safe("stats", setStats, S.Stats)
        if S.Shader then safe("shader", X.shader, true) end
        if S.Motion ~= "Off" then safe("motion", X.setMotion, S.Motion) end
        if S.Jump then safe("jump", X.setJump, true) end
        if S.Radar then safe("radar", X.setRadar, true) end
        print("[open2] " .. K.VERSION .. " loaded - device: " .. deviceName .. " - menu: " .. S.MenuKey)
    end

    genv.open2_unload = function()
        pcall(saveConfig)
        running = false
        genv.open2_unload = nil
        pcall(X.setTerm, false)
        pcall(X.motionStop)
        pcall(X.shader, false)
        pcall(X.extrasStop)
        S.Gamma, S.Flash, S.Bridge, S.FovOn, S.ReachOn = false, false, false, false, false
        X.islandOpen, X.termOpen = false, false
        pcall(setMenuOpen, false)
        pcall(setFreecam, false)
        pcall(setSpeed, false)
        pcall(setNoclip, false)
        pcall(setFov, false)
        pcall(setReach, false)
        pcall(restoreGamma)
        pcall(restoreFlash)
        pcall(restoreLights)
        pcall(sweepPrompts, true)
        pcall(function() RunService:UnbindFromRenderStep("open2_mouse") end)
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for m in pairs(tracked) do pcall(removeEntry, m) end
        for room in pairs(doors) do pcall(removeDoor, room) end
        for room in pairs(bridgeParts) do pcall(removeBridge, room) end
        pcall(clearLink)
        pcall(function() if X.blurFx then X.blurFx:Destroy() end end)
        pcall(function() X.overlayGui:Destroy() end)
        pcall(function() bridgeFolder:Destroy() end)
        pcall(function() hlHolder:Destroy() end)
        pcall(function() holder:Destroy() end)
        pcall(function() gui:Destroy() end)
    end

    local function boot()
        X.booting = true
        local island, corner, compact = X.island.frame, X.island.corner, X.island.compact
        local width = math.min(430, U.viewport().X - 24)
        compact.Visible = false
        island.AnchorPoint = Vector2.new(0.5, 0)
        island.Position = UDim2.new(0.5, 0, 0.5, -110)
        island.Size = UDim2.fromOffset(width, 210)
        island.BackgroundColor3 = Color3.fromRGB(244, 245, 250)
        island.BackgroundTransparency = 0.1
        corner.CornerRadius = UDim.new(0, 40)
        U.backdrop(island)

        local card = U.frame(island, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
        local ring = U.frame(card, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.fromOffset(48, 48), BackgroundTransparency = 1 })
        local spokes = {}
        for i = 1, 12 do
            local a = (i - 1) / 12 * math.pi * 2
            spokes[i] = U.frame(ring, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * 17, 0.5, -math.cos(a) * 17),
                Size = UDim2.fromOffset(4, 11), Rotation = (i - 1) * 30, BackgroundColor3 = black })
            U.round(spokes[i])
        end
        local head = U.text(card, "Please wait a moment", 20, U.ink, { Position = UDim2.fromOffset(0, 84), Size = UDim2.new(1, 0, 0, 26),
            TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
        local step = U.text(card, "Starting checks", 12, Color3.fromRGB(80, 80, 92), { Position = UDim2.fromOffset(16, 116), Size = UDim2.new(1, -32, 0, 18),
            TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd })
        U.track(head, island)
        U.track(step, island)
        local track = U.frame(card, { Position = UDim2.new(0, 40, 0, 150), Size = UDim2.new(1, -80, 0, 8), BackgroundColor3 = black, BackgroundTransparency = 0.9 })
        U.round(track)
        local fill = U.frame(track, { Size = UDim2.fromScale(0, 1) })
        U.round(fill)
        local shine = U.new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 132, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 210, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 82, 222)) }) }, fill)
        local percent = U.text(card, "0%", 11, Color3.fromRGB(80, 80, 92), { Position = UDim2.fromOffset(0, 170), Size = UDim2.new(1, 0, 0, 16),
            TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })

        local spin = 0
        local spinner = RunService.RenderStepped:Connect(function(dt)
            spin = (spin + dt * 14) % 12
            for i, s in ipairs(spokes) do
                s.BackgroundTransparency = 0.15 + ((spin - i) % 12) / 12 * 0.8
            end
            shine.Offset = Vector2.new(math.sin(os.clock() * 3) * 0.5, 0)
        end)
        X.island.scale.Scale = 0.6
        U.tween(X.island.scale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
        if S.Blur then X.blur("boot", 28) end

        task.spawn(function()
            local function progress(a, text)
                step.Text = text
                percent.Text = math.floor(a * 100) .. "%"
                U.tween(fill, 0.14, { Size = UDim2.fromScale(a, 1) })
                task.wait(0.025)
            end
            safe("boot check", X.bootCheck, function(a, text) progress(a * 0.7, "Checking " .. text) end)
            progress(0.75, "Loading features")
            safe("start", start)
            progress(0.88, "Scanning the map")
            task.wait(0.6)
            local p, w, f = 0, 0, 0
            safe("boot verify", function() p, w, f = X.bootCheck() end)
            progress(1, p .. " passed, " .. w .. " warnings, " .. f .. " failed")
            head.Text = f == 0 and "Ready" or "Ready with issues"
            task.wait(0.75)
            spinner:Disconnect()
            for _, o in ipairs({ head, step, percent }) do U.tween(o, 0.22, { TextTransparency = 1 }) end
            for _, o in ipairs(spokes) do U.tween(o, 0.2, { BackgroundTransparency = 1 }) end
            U.tween(track, 0.22, { BackgroundTransparency = 1 })
            U.tween(fill, 0.22, { BackgroundTransparency = 1 })
            task.wait(0.2)
            X.blur("boot", 0)
            pcall(function()
                local b = island:FindFirstChildOfClass("UIBlur")
                if b then b:Destroy() end
            end)
            U.tween(island, 0.45, { BackgroundColor3 = black, BackgroundTransparency = 0 })
            U.tween(island, 0.85, { Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(152, 36) }, Enum.EasingStyle.Back, Enum.EasingDirection.InOut)
            U.tween(corner, 0.85, { CornerRadius = UDim.new(0, 19) })
            task.wait(0.86)
            card:Destroy()
            compact.Visible = true
            X.booting = false
            X.repaint()
            notify("open2 " .. K.VERSION .. " ready  ·  " .. S.IslandKey .. " island  ·  " .. S.MenuKey .. " menu", "loaded")
            if f > 0 then notify("Open Terminal and press Run to see failures", "bootfail") end
        end)
    end

    local ok, err = pcall(boot)
    if not ok then
        warn("[open2] boot: " .. tostring(err))
        X.booting = false
        safe("start", start)
    end
end)()
