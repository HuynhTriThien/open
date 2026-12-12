--[[
    open2 v2  |  ESP + Highlight + Gamma  |  DOORS private (Floor 2 / Mines)
    Phím R: mở / đóng menu  (mobile tự có nút R nhỏ)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/open2.lua"))()
]]

------------------------------------------------------------------
-- 0. Chống chạy trùng
------------------------------------------------------------------
local genv = (getgenv and getgenv()) or _G
if genv.open2_unload then pcall(genv.open2_unload) end

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer

------------------------------------------------------------------
-- 1. DỮ LIỆU TÊN MODEL  (sửa cho khớp map của bạn, xem bằng Dex)
------------------------------------------------------------------
-- (a) Khớp tuyệt đối (key viết thường)
local EXACT = {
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

-- (b) Từ CamelCase đầu tên (RushMoving -> "rush", GiggleCeiling -> "giggle"...)
--     để bắt các biến thể / clone mà chưa liệt kê ở (a)
local BASE = {
    rush = "Rush", ambush = "Ambush", seek = "Seek", rust = "Rust",
    figure = "Figure", grumble = "Grumble", giggle = "Giggle",
    giggles = "Giggle", gloombat = "Gloombat", eyes = "Eyes",
    dread = "Dread", halt = "Halt", dupe = "Dupe", snare = "Snare",
    jeff = "Jeff", a60 = "A-60", a120 = "A-120",
}

-- Loại hẳn (tên viết thường, khớp tuyệt đối): boss Seek phòng 200 + đồ giống tên quái
local EXCLUDE = {
    seekdem = true, seekdam = true, damseek = true,
    figurepipe = true, pipefigure = true, figuepipe = true,
    screech = true, timothy = true, spider = true, hide = true, louie = true,
}

-- Phần đuôi tên có chữ này => là đồ trang trí, không phải quái
local DECOR = {
    "pipe","vent","duct","door","prop","decor","statue","painting","poster",
    "sign","machine","generator","wire","cable","button","lever","switch",
    "panel","monitor","screen","window","frame","column","pillar","ladder",
    "rail","fence","gate","crate","barrel","shelf","cabinet","table","chair",
    "lamp","plant","tree","rock",
}

-- Vật phẩm floor 2 (khớp tuyệt đối, chỉ trong workspace.CurrentRooms)
local ITEMS = {
    Lockpicks = "Lockpicks", Flashlight = "Flashlight", Lighter = "Lighter",
    Vitamins = "Vitamins", Bandage = "Bandage", BandagePack = "Bandage Pack",
    Battery = "Battery", BatteryPack = "Battery Pack", Candle = "Candle",
    Crucifix = "Crucifix", SkeletonKey = "Skeleton Key", Smoothie = "Smoothie",
    Shakelight = "Shakelight", Straplight = "Straplight", Bulklight = "Bulklight",
    Compass = "Compass", Flashbang = "Flashbang", Lantern = "Lantern",
    GoldPile = "Gold", Gold = "Gold", LiveHintBook = "Hint Book",
    HolyHandGrenade = "Holy Grenade", Fuse = "Fuse", FuseObtain = "Fuse",
    WaterPump = "Water Pump", Anchor = "Anchor",
}

------------------------------------------------------------------
-- 2. Cài đặt
------------------------------------------------------------------
local S = {
    MonESP = true,  MonHL = true,
    ItemESP = true, ItemHL = true,
    DoorESP = true,
    Gamma = false,
    Dist = true,
    Notify = true,
    Instant = false,
    Floor2Only = true,   -- gamma / vật phẩm chỉ chạy ở Floor 2 (Mines)
}

local MAX_HL     = 30     -- Roblox chỉ vẽ tối đa 31 Highlight cùng lúc
local DOOR_OFFSET = 0     -- số cửa = số phòng + DOOR_OFFSET
local MON_COLOR  = Color3.fromRGB(255, 255, 255)
local ITEM_COLOR = Color3.fromRGB(255, 232, 140)

------------------------------------------------------------------
-- 3. Tiện ích
------------------------------------------------------------------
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

-- Chọn part neo cho tên ESP: PrimaryPart > Head > part gần tâm nhất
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

------------------------------------------------------------------
-- 4. Nhận diện quái (O(1), có cache)
------------------------------------------------------------------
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

------------------------------------------------------------------
-- 5. Thông báo + GUI gốc
------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "open2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
gui.Parent = guiParent()

local function notify(text)
    if not S.Notify then return end
    local l = Instance.new("TextLabel")
    l.AnchorPoint = Vector2.new(0.5, 0)
    l.Position = UDim2.new(0.5, 0, 0, 18)
    l.Size = UDim2.fromOffset(250, 30)
    l.BackgroundColor3 = Color3.new(0, 0, 0)
    l.BackgroundTransparency = 0.15
    l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = Enum.Font.Nunito
    l.TextSize = 15
    l.Text = text
    l.Parent = gui
    Instance.new("UICorner", l).CornerRadius = UDim.new(0, 10)
    task.delay(2.2, function()
        local t = TweenService:Create(l, TweenInfo.new(0.4), { BackgroundTransparency = 1, TextTransparency = 1 })
        t:Play()
        t.Completed:Wait()
        l:Destroy()
    end)
end
------------------------------------------------------------------
-- 6. Theo dõi quái / vật phẩm
------------------------------------------------------------------
local tracked = {}    -- [model] = entry
local reconcile       -- khai báo trước

local function makeBillboard(adornee, text, color, size)
    local bb = Instance.new("BillboardGui")
    bb.Adornee = adornee
    bb.AlwaysOnTop = true
    bb.Size = UDim2.fromOffset(230, 34)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.MaxDistance = math.huge          -- thấy ở MỌI khoảng cách
    bb.ResetOnSpawn = false
    bb.Enabled = false
    bb.Parent = holder
    local lb = Instance.new("TextLabel")
    lb.BackgroundTransparency = 1
    lb.Size = UDim2.fromScale(1, 1)
    lb.Font = Enum.Font.Nunito
    lb.TextSize = size
    lb.TextColor3 = color
    lb.TextStrokeTransparency = 0.35
    lb.Text = text
    lb.Parent = bb
    return bb, lb
end

local function removeEntry(m)
    local e = tracked[m]
    if not e then return end
    tracked[m] = nil
    if e.conn then e.conn:Disconnect() end
    if e.hl then e.hl:Destroy() end
    if e.bb then e.bb:Destroy() end
    if e.box then e.box:Destroy() end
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

local function addEntry(m, kind, display)
    if tracked[m] or hasEntityAncestor(m) then return end
    if Players:GetPlayerFromCharacter(m) then return end
    local e = { kind = kind, name = display, prio = (kind == "mon") and 0 or 1, dist = 0 }
    tracked[m] = e

    local function build(anchor)
        if not tracked[m] then return end
        local color = (kind == "mon") and MON_COLOR or ITEM_COLOR
        e.part = anchor

        local hl = Instance.new("Highlight")
        hl.Adornee = m
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop   -- thấy xuyên tường, mọi góc
        hl.FillColor = color
        hl.OutlineColor = color
        hl.FillTransparency = (kind == "mon") and 0.3 or 0.5
        hl.OutlineTransparency = 0
        hl.Enabled = false
        hl.Parent = holder
        e.hl = hl

        e.bb, e.label = makeBillboard(anchor, display, color, (kind == "mon") and 17 or 14)

        e.conn = m.AncestryChanged:Connect(function()
            if not m:IsDescendantOf(workspace) then removeEntry(m) end
        end)

        reconcile()
        if kind == "mon" then notify("⚠ " .. display) end
    end

    -- Có part ngay thì build ngay (nhanh); chưa có thì chờ part đầu tiên xuất hiện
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

-- Chọn Highlight nào được bật (tối đa MAX_HL): quái trước, rồi gần trước
reconcile = function()
    local list = {}
    for _, e in pairs(tracked) do
        e.hlOn = false
        if e.hl then
            local want = (e.kind == "mon" and S.MonHL) or (e.kind == "item" and S.ItemHL)
            if want then list[#list + 1] = e end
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
            if e.box then e.box.Visible = e.hlOn end
            e.bb.Enabled = (e.kind == "mon" and S.MonESP) or (e.kind == "item" and S.ItemESP)
        end
    end
end

-- Quái có part trong suốt hết (vd Grumble) => Highlight không vẽ => dùng hộp phủ thay thế
local function allInvisible(m)
    for _, p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency < 0.95 then return false end
    end
    return true
end

local function updateBox(m, e)
    if e.kind ~= "mon" or not e.part then return end
    if allInvisible(m) then
        local ok, cf, size = pcall(function()
            local c, s = m:GetBoundingBox()
            return c, s
        end)
        if not ok then return end
        if not e.box then
            local b = Instance.new("BoxHandleAdornment")
            b.AlwaysOnTop = true
            b.ZIndex = 1
            b.Color3 = MON_COLOR
            b.Transparency = 0.6
            b.Visible = e.hlOn == true
            b.Parent = holder
            e.box = b
        end
        e.box.Adornee = e.part
        e.box.Size = size
        e.box.CFrame = e.part.CFrame:ToObjectSpace(cf)
    elseif e.box then
        e.box:Destroy()
        e.box = nil
    end
end

------------------------------------------------------------------
-- 7. ESP cửa (theo phòng, bằng sự kiện)
------------------------------------------------------------------
local doors = {}   -- [room] = {bb=, door=}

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
        local bb = makeBillboard(anchor, "Door " .. (n + DOOR_OFFSET), Color3.new(1, 1, 1), 15)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Enabled = S.DoorESP
        doors[room] = { bb = bb }
    end)
end

local function setDoorsVisible()
    for _, d in pairs(doors) do d.bb.Enabled = S.DoorESP end
end
------------------------------------------------------------------
-- 8. Gamma (Floor 2) + Instant interact
------------------------------------------------------------------
local origL
local savedLights  = setmetatable({}, { __mode = "k" })
local savedFx      = setmetatable({}, { __mode = "k" })
local savedPrompts = setmetatable({}, { __mode = "k" })

local function isLight(v)
    return v:IsA("Light") or v:IsA("Fire")
end

local function killLight(v)
    if savedLights[v] == nil and isLight(v) then
        savedLights[v] = v.Enabled
        pcall(function() v.Enabled = false end)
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
    for v, en in pairs(savedLights) do
        if v.Parent then pcall(function() v.Enabled = en end) end
        savedLights[v] = nil
    end
end

local function sweepLights()
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if not S.Gamma then return end
        killLight(d)
        n = n + 1
        if n % 600 == 0 then task.wait() end
    end
end

local function setPrompt(p)
    if S.Instant and p:IsA("ProximityPrompt") then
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

------------------------------------------------------------------
-- 9. Xử lý instance (bằng sự kiện = tức thì) + quét an toàn
------------------------------------------------------------------
local function handle(inst)
    if inst:IsA("Model") then
        local n = inst.Name
        local mon = classify(n)
        if mon then addEntry(inst, "mon", mon) return end
        local it = ITEMS[n]
        if it and isFloor2() and inCurrentRooms(inst) then addEntry(inst, "item", it) end
    elseif S.Gamma and (inst:IsA("Light") or inst:IsA("Fire")) then
        if isFloor2() then killLight(inst) end
    elseif inst:IsA("ProximityPrompt") then
        setPrompt(inst)
    end
end

-- Quái xuất hiện: xử lý NGAY trong cùng frame (không trì hoãn)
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

------------------------------------------------------------------
-- 10. Vòng lặp nhẹ
------------------------------------------------------------------
local a1, a2, a3 = 0, 0, 0
connect(RunService.Heartbeat, function(dt)
    a1, a2, a3 = a1 + dt, a2 + dt, a3 + dt
    local cam = workspace.CurrentCamera

    -- 0.1s: khoảng cách + neo lại nếu part bị xoá
    if a1 >= 0.1 then
        a1 = 0
        local pos = cam and cam.CFrame.Position
        for m, e in pairs(tracked) do
            if e.part then
                if not e.part:IsDescendantOf(workspace) then
                    local na = getAnchor(m)
                    if na then
                        e.part = na
                        e.bb.Adornee = na
                    end
                end
                if pos then
                    e.dist = (e.part.Position - pos).Magnitude
                    if e.label then
                        e.label.Text = S.Dist and (e.name .. "  [" .. math.floor(e.dist) .. "m]") or e.name
                    end
                end
            end
        end
    end

    -- 0.5s: chọn highlight (khi vượt giới hạn) + hộp phủ cho model trong suốt
    if a2 >= 0.5 then
        a2 = 0
        for m, e in pairs(tracked) do updateBox(m, e) end
        reconcile()
    end

    -- 0.3s: giữ gamma (game hay reset Lighting)
    if a3 >= 0.3 then
        a3 = 0
        if S.Gamma and isFloor2() then applyGamma() end
    end
end)

-- Quét an toàn mỗi 10s (phòng khi sót), chia nhỏ để không giật
task.spawn(function()
    while genv.open2_unload do
        task.wait(10)
        if not genv.open2_unload then break end
        fullSweep()
    end
end)
------------------------------------------------------------------
-- 11. Menu (đen / trắng, bo góc) — phím R
------------------------------------------------------------------
local BLACK, DARK, WHITE, GREY =
    Color3.new(0, 0, 0), Color3.fromRGB(24, 24, 24), Color3.new(1, 1, 1), Color3.fromRGB(140, 140, 140)

local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(270, 100)
menu.Position = UDim2.new(0, 30, 0.5, -200)
menu.BackgroundColor3 = BLACK
menu.BackgroundTransparency = 0.05
menu.BorderSizePixel = 0
menu.Visible = false
menu.Active = true
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 14)
local st = Instance.new("UIStroke", menu)
st.Color = Color3.fromRGB(70, 70, 70)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Nunito
title.Text = "open2"
title.TextColor3 = WHITE
title.TextSize = 20
title.Parent = menu

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, 0, 0, 14)
sub.Position = UDim2.fromOffset(0, 30)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Nunito
sub.Text = "R: ẩn / hiện  •  kéo tiêu đề để di chuyển"
sub.TextColor3 = GREY
sub.TextSize = 11
sub.Parent = menu

local list = Instance.new("Frame")
list.Position = UDim2.fromOffset(10, 52)
list.Size = UDim2.new(1, -20, 1, -60)
list.BackgroundTransparency = 1
list.Parent = menu
local lay = Instance.new("UIListLayout", list)
lay.Padding = UDim.new(0, 6)
lay.SortOrder = Enum.SortOrder.LayoutOrder

local rows = 0
local function resize() menu.Size = UDim2.fromOffset(270, 60 + rows * 36 + 6) end

local function addToggle(text, key, onChange)
    rows = rows + 1
    local b = Instance.new("TextButton")
    b.LayoutOrder = rows
    b.Size = UDim2.new(1, 0, 0, 30)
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
    end)
    resize()
end

local function addButton(text, fn)
    rows = rows + 1
    local b = Instance.new("TextButton")
    b.LayoutOrder = rows
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = WHITE
    b.Font = Enum.Font.Nunito
    b.Text = text
    b.TextColor3 = BLACK
    b.TextSize = 15
    b.Parent = list
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    b.MouseButton1Click:Connect(function() task.spawn(fn) end)
    resize()
end

addToggle("ESP tên quái",           "MonESP")
addToggle("Highlight quái (trắng)", "MonHL")
addToggle("ESP vật phẩm",           "ItemESP")
addToggle("Highlight vật phẩm",     "ItemHL")
addToggle("ESP cửa",                "DoorESP", setDoorsVisible)
addToggle("Gamma (Floor 2)",        "Gamma", function(on)
    if on then
        if isFloor2() then applyGamma(); sweepLights() end
    else
        restoreGamma()
    end
end)
addToggle("Hiện khoảng cách",       "Dist")
addToggle("Báo khi quái xuất hiện", "Notify")
addToggle("Tương tác tức thì",      "Instant", function(on) sweepPrompts(not on) end)
addToggle("Chỉ chạy ở Floor 2",     "Floor2Only")
addButton("Quét lại", function() fullSweep(); notify("Đã quét lại") end)

-- kéo menu (chuột + cảm ứng)
do
    local dragging, startPos, startIn
    connect(title.InputBegan, function(i)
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

------------------------------------------------------------------
-- 12. Gỡ script
------------------------------------------------------------------
genv.open2_unload = function()
    genv.open2_unload = nil
    S.Gamma = false
    pcall(restoreGamma)
    pcall(function() sweepPrompts(true) end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for m in pairs(tracked) do pcall(removeEntry, m) end
    for room in pairs(doors) do pcall(removeDoor, room) end
    pcall(function() holder:Destroy() end)
    pcall(function() gui:Destroy() end)
end

addButton("Gỡ script", function() genv.open2_unload() end)
notify("open2 v2 đã load • nhấn R để mở menu")
