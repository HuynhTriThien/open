-- DOORS Floor 2 ESP / Gamma / Repair Terminal
-- PC: T opens/closes menu. Mobile: tap the floating Toggle pill.
-- Limits: 60 entities + 40 items, current room + next room only.
-- White highlights. Gamma and Repair are OFF by default.

if _G.DOORS_F2_SHUTDOWN then pcall(_G.DOORS_F2_SHUTDOWN) end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local CFG = {
    MAX_E = 60, MAX_I = 40, SCAN = 1.5, UPDATE = 0.4,
    BRIGHTNESS = 1.7, CLOCK = 14, FOG_END = 3000, FOG_START = 500,
    ITEM_TAG = "Item",
}
local ENT = {
    rushmoving=true, ambushmoving=true, figurerig=true, figureragdoll=true,
    figure=true, grumblerig=true, seekmoving=true, giggles=true,
    gloombatswarm=true, eyes=true, dread=true, halt=true, dupe=true,
}
local EXCLUDED = {
    seekdam=true, damseek=true, screech=true, timothy=true,
    spider=true, hide=true, louie=true,
}
-- Exact runtime-name aliases; unknown objects carrying the Item tag are also logged.
local ITEMS = {
    bulklight=true, straplight=true, glowstick=true, laserpointer=true,
    pointer=true, shears=true, alarmclock=true, clock=true, batterypack=true,
    battery=true, bandagepack=true, bandage=true, starlightjug=true,
    starlight=true, jug=true, fuse=true, lighter=true, flashlight=true,
    candle=true, moonlightcandle=true, lockpick=true, crucifix=true,
    skeletonkey=true, skeleton=true, multitool=true, vitamin=true,
    vitamins=true, gold=true, shakelight=true, smoothie=true, donut=true,
    gweensoda=true, soda=true, key=true, keycard=true, barrel=true,
}

local S = {entity=true, item=true, gamma=false, repair=false, menu=false, alive=true}
local tracked, conns, logs = {}, {}, {}
local nE, nI, roomA, roomB = 0, 0, nil, nil
local terminalOutput, guiRoot, overlayRoot
local terminalFrame
local MAX_LOG = 350

local function log(msg)
    local line = os.date("[%H:%M:%S] ") .. tostring(msg)
    table.insert(logs, line)
    if #logs > MAX_LOG then table.remove(logs, 1) end
    if terminalOutput and terminalOutput.Parent then
        terminalOutput.Text = table.concat(logs, "\n")
    end
end
local function conn(c) table.insert(conns, c); return c end
local function norm(s) return string.lower(tostring(s)):gsub("[^%w]", "") end
local function match(s, dict)
    local v = norm(s)
    if dict[v] then return true end
    for key in pairs(dict) do
        if #v > #key and v:sub(1,#key) == key and v:sub(#key+1):match("^%d+$") then
            return true
        end
    end
    return false
end
local function isEntity(name)
    local v = norm(name)
    return not EXCLUDED[v] and match(v, ENT)
end
local function tagged(x)
    local ok, value = pcall(function() return CS:HasTag(x, CFG.ITEM_TAG) end)
    return ok and value
end
local function isItemName(name) return match(name, ITEMS) end
local function alive(x) return x and x.Parent and x:IsDescendantOf(workspace) end

local function roomList()
    local folder = workspace:FindFirstChild("CurrentRooms")
    local list = {}
    if not folder then return list end
    for _, room in ipairs(folder:GetChildren()) do
        local id = tonumber(room.Name)
        if id and room:IsA("Model") then table.insert(list,{id=id,model=room}) end
    end
    table.sort(list,function(a,b) return a.id < b.id end)
    return list
end
local function playerPos()
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    return root and root.Position
end
local function updateRooms()
    local list, pos = roomList(), playerPos()
    if #list == 0 or not pos then return false end
    local best, bestD = 1, math.huge
    for i, item in ipairs(list) do
        local ok, cf = pcall(function() local box = item.model:GetBoundingBox(); return box end)
        if ok and cf then
            local d = (cf.Position-pos).Magnitude
            if d < bestD then best,bestD=i,d end
        end
    end
    local a = list[best]
    local b = list[best+1]
    local changed = (roomA ~= (a and a.id)) or (roomB ~= (b and b.id))
    roomA, roomB = a and a.id, b and b.id
    S.rooms = {}
    if a then table.insert(S.rooms,a.model) end
    if b then table.insert(S.rooms,b.model) end
    if changed then log("ROOM SCOPE -> "..tostring(roomA).." / "..tostring(roomB)) end
    return changed
end
local function inScope(x)
    for _, room in ipairs(S.rooms or {}) do
        if room and x and x:IsDescendantOf(room) then return true end
    end
    return false
end
local function anchor(x)
    if x:IsA("BasePart") then return x end
    if x:IsA("Tool") then
        local h=x:FindFirstChild("Handle")
        return h and h:IsA("BasePart") and h or nil
    end
    if x:IsA("Model") then
        local p=x:FindFirstChild("HumanoidRootPart") or x:FindFirstChild("Head") or x.PrimaryPart
        if p and p:IsA("BasePart") then return p end
        for _,d in ipairs(x:GetDescendants()) do if d:IsA("BasePart") then return d end end
    end
end
local function adornee(x)
    if x:IsA("Model") or x:IsA("BasePart") then return x end
    return anchor(x)
end
local function remove(x)
    local e=tracked[x]
    if not e then return end
    pcall(function() e.hl:Destroy() end)
    if e.bb then pcall(function() e.bb:Destroy() end) end
    tracked[x]=nil
    if e.kind=="item" then nI=math.max(0,nI-1) else nE=math.max(0,nE-1) end
end
local function clearTracked()
    local all={}
    for x in pairs(tracked) do table.insert(all,x) end
    for _,x in ipairs(all) do remove(x) end
end
local function track(x,kind)
    if not S.alive or not alive(x) or tracked[x] or not inScope(x) then return end
    if kind=="item" then
        if not S.item or nI>=CFG.MAX_I then return end
    else
        if not S.entity or nE>=CFG.MAX_E then return end
    end
    local ad=adornee(x)
    if not ad then return end
    local hl=Instance.new("Highlight")
    hl.Name=kind=="item" and "F2_Item_HL" or "F2_Entity_HL"
    hl.Adornee=ad
    hl.FillColor=Color3.new(1,1,1)
    hl.OutlineColor=Color3.new(1,1,1)
    hl.FillTransparency=0.68
    hl.OutlineTransparency=0
    hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent=overlayRoot
    local a=anchor(x)
    local bb
    if a then
        bb=Instance.new("BillboardGui")
        bb.Name="F2_ESP_Label"; bb.Size=UDim2.fromOffset(170,24)
        bb.StudsOffset=Vector3.new(0,3,0); bb.AlwaysOnTop=true
        bb.Adornee=a; bb.Parent=overlayRoot
        local label=Instance.new("TextLabel")
        label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
        label.Font=Enum.Font.Code; label.Text=x.Name
        label.TextColor3=Color3.new(1,1,1); label.TextStrokeTransparency=0.15
        label.TextScaled=true; label.Parent=bb
    end
    tracked[x]={kind=kind,hl=hl,bb=bb,anchor=a,name=x.Name}
    if kind=="item" then nI=nI+1 else nE=nE+1 end
    log(string.upper(kind).." + "..x.Name.." | "..x:GetFullName())
end
local function itemRoot(x)
    if x:IsA("Model") or x:IsA("Tool") then return x end
    if x:IsA("BasePart") then
        local p=x.Parent
        if p and (p:IsA("Model") or p:IsA("Tool")) and (isItemName(p.Name) or tagged(p)) then return p end
        return x
    end
end
local function consider(x)
    if not alive(x) or not inScope(x) then return end
    if x:IsA("Model") and isEntity(x.Name) then track(x,"entity"); return end
    if x:IsA("Model") or x:IsA("Tool") or x:IsA("BasePart") then
        local tag, named=tagged(x), isItemName(x.Name)
        if tag or named then
            local root=itemRoot(x)
            if root then
                if tag and not named then log("TAGGED ITEM - verify runtime name: "..root:GetFullName()) end
                track(root,"item")
            end
        end
    end
end
local function scan()
    local models,tags=0,0
    for _,room in ipairs(S.rooms or {}) do
        if room and room.Parent then
            consider(room)
            for _,x in ipairs(room:GetDescendants()) do
                if x:IsA("Model") then models=models+1 end
                if tagged(x) then tags=tags+1 end
                consider(x)
            end
        end
    end
    if S.repair then
        log("SCAN | rooms "..tostring(roomA).."/"..tostring(roomB)
            .." | models="..models.." tagged="..tags
            .." | entity="..nE.."/"..CFG.MAX_E.." item="..nI.."/"..CFG.MAX_I)
    end
end

-- Gamma: snapshot original values and restore them when disabled.
local saved, lights, effects, gammaConns = nil, {}, {}, {}
local function disableLight(x)
    if lights[x]==nil then lights[x]=x.Enabled; pcall(function() x.Enabled=false end) end
end
local function disableEffect(x)
    if effects[x] then return end
    if x:IsA("Atmosphere") then
        effects[x]={density=x.Density}; pcall(function() x.Density=0.08 end)
    else
        effects[x]={enabled=x.Enabled}; pcall(function() x.Enabled=false end)
    end
end
local function gammaOn()
    if not saved then
        saved={Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,
            FogEnd=Lighting.FogEnd,FogStart=Lighting.FogStart,GlobalShadows=Lighting.GlobalShadows}
    end
    Lighting.Brightness=CFG.BRIGHTNESS; Lighting.ClockTime=CFG.CLOCK
    Lighting.FogEnd=CFG.FOG_END; Lighting.FogStart=CFG.FOG_START
    Lighting.GlobalShadows=false
    for _,x in ipairs(workspace:GetDescendants()) do
        if x:IsA("PointLight") or x:IsA("SpotLight") or x:IsA("SurfaceLight") or x:IsA("Fire") then disableLight(x) end
    end
    for _,x in ipairs(Lighting:GetDescendants()) do
        if x:IsA("Atmosphere") or x:IsA("BloomEffect") or x:IsA("SunRaysEffect")
            or x:IsA("BlurEffect") or x:IsA("ColorCorrectionEffect") then disableEffect(x) end
    end
    if not gammaConns.w then gammaConns.w=workspace.DescendantAdded:Connect(function(x)
        if S.gamma and (x:IsA("PointLight") or x:IsA("SpotLight") or x:IsA("SurfaceLight") or x:IsA("Fire")) then disableLight(x) end
    end) end
    if not gammaConns.l then gammaConns.l=Lighting.DescendantAdded:Connect(function(x)
        if S.gamma and (x:IsA("Atmosphere") or x:IsA("BloomEffect") or x:IsA("SunRaysEffect")
            or x:IsA("BlurEffect") or x:IsA("ColorCorrectionEffect")) then disableEffect(x) end
    end) end
    log("GAMMA ON | brightness="..CFG.BRIGHTNESS)
end
local function gammaOff()
    if saved then for k,v in pairs(saved) do pcall(function() Lighting[k]=v end) end end
    for x,v in pairs(lights) do if x and x.Parent then pcall(function() x.Enabled=v end) end end
    for x,v in pairs(effects) do if x and x.Parent then pcall(function()
        if v.density~=nil then x.Density=v.density end
        if v.enabled~=nil then x.Enabled=v.enabled end
    end) end end
    saved=nil; lights={}; effects={}
    for k,c in pairs(gammaConns) do pcall(function() c:Disconnect() end); gammaConns[k]=nil end
    log("GAMMA OFF | lighting restored")
end

-- UI uses black backgrounds and white text.
local gui=Instance.new("ScreenGui")
gui.Name="DOORS_F2_ESP"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local ok=pcall(function() gui.Parent=game:GetService("CoreGui") end)
if not ok or not gui.Parent then gui.Parent=LP:WaitForChild("PlayerGui") end
guiRoot=gui
overlayRoot=Instance.new("Folder")
overlayRoot.Name="F2_ESP_Overlay"
local overlayOk=pcall(function() overlayRoot.Parent=game:GetService("CoreGui") end)
if not overlayOk or not overlayRoot.Parent then overlayRoot.Parent=LP:WaitForChild("PlayerGui") end
local function corner(x)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=x
    local s=Instance.new("UIStroke"); s.Color=Color3.new(1,1,1); s.Transparency=0.35; s.Parent=x
end
local function button(parent,text,pos,size)
    local b=Instance.new("TextButton"); b.Position=pos; b.Size=size
    b.BackgroundColor3=Color3.fromRGB(15,15,15); b.BorderSizePixel=0
    b.Text=text; b.TextColor3=Color3.new(1,1,1); b.TextSize=14
    b.Font=Enum.Font.Code; b.Parent=parent; corner(b); return b
end
local menu=Instance.new("Frame")
menu.Size=UDim2.fromOffset(260,246); menu.Position=UDim2.new(.5,-130,.5,-123)
menu.BackgroundColor3=Color3.new(0,0,0); menu.BorderSizePixel=0; menu.Visible=false
menu.Parent=gui; corner(menu)
local heading=Instance.new("TextLabel")
heading.BackgroundTransparency=1; heading.Position=UDim2.fromOffset(8,5)
heading.Size=UDim2.new(1,-16,0,25); heading.Font=Enum.Font.Code
heading.Text="FLOOR 2 | CONTROL"; heading.TextColor3=Color3.new(1,1,1)
heading.TextSize=16; heading.Parent=menu
local status=Instance.new("TextLabel")
status.BackgroundTransparency=1; status.Position=UDim2.fromOffset(8,31)
status.Size=UDim2.new(1,-16,0,25); status.Font=Enum.Font.Code
status.TextColor3=Color3.new(1,1,1); status.TextSize=10; status.Parent=menu
local be=button(menu,"",UDim2.fromOffset(8,60),UDim2.new(1,-16,0,30))
local bi=button(menu,"",UDim2.fromOffset(8,96),UDim2.new(1,-16,0,30))
local bg=button(menu,"",UDim2.fromOffset(8,132),UDim2.new(1,-16,0,30))
local br=button(menu,"",UDim2.fromOffset(8,168),UDim2.new(1,-16,0,30))
local bc=button(menu,"CLOSE",UDim2.fromOffset(8,208),UDim2.new(1,-16,0,28))
local pill=button(gui,"Toggle",UDim2.new(.5,-48,.5,-15),UDim2.fromOffset(96,30))
pill.Name="MobileToggle"; pill.Visible=UIS.TouchEnabled

terminalFrame=Instance.new("Frame")
terminalFrame.Size=UDim2.new(.88,0,.58,0); terminalFrame.Position=UDim2.new(.06,0,.2,0)
terminalFrame.BackgroundColor3=Color3.new(0,0,0); terminalFrame.BorderSizePixel=0
terminalFrame.Visible=false; terminalFrame.Parent=gui; corner(terminalFrame)
local tt=Instance.new("TextLabel")
tt.BackgroundTransparency=1; tt.Position=UDim2.fromOffset(8,4)
tt.Size=UDim2.new(1,-16,0,25); tt.Font=Enum.Font.Code
tt.Text="REPAIR / SCAN TERMINAL"; tt.TextColor3=Color3.new(1,1,1)
tt.TextSize=14; tt.Parent=terminalFrame
terminalOutput=Instance.new("TextBox")
terminalOutput.Position=UDim2.fromOffset(8,32); terminalOutput.Size=UDim2.new(1,-16,1,-76)
terminalOutput.BackgroundColor3=Color3.fromRGB(8,8,8); terminalOutput.BorderSizePixel=0
terminalOutput.ClearTextOnFocus=false; terminalOutput.MultiLine=true
terminalOutput.TextXAlignment=Enum.TextXAlignment.Left; terminalOutput.TextYAlignment=Enum.TextYAlignment.Top
terminalOutput.Font=Enum.Font.Code; terminalOutput.TextSize=11
terminalOutput.TextColor3=Color3.new(1,1,1); terminalOutput.TextEditable=false
terminalOutput.Text=table.concat(logs,"\n"); terminalOutput.Parent=terminalFrame
local copy=button(terminalFrame,"COPY LOG",UDim2.new(0,8,1,-36),UDim2.new(.48,-4,0,28))
local closeTerminal=button(terminalFrame,"CLOSE",UDim2.new(.52,0,1,-36),UDim2.new(.48,-8,0,28))

local function refresh()
    be.Text="ENTITY ESP  ["..(S.entity and "ON" or "OFF").."]"
    bi.Text="ITEM ESP    ["..(S.item and "ON" or "OFF").."]"
    bg.Text="GAMMA       ["..(S.gamma and "ON" or "OFF").."]"
    br.Text="REPAIR      ["..(S.repair and "ON" or "OFF").."]"
    status.Text="Rooms "..tostring(roomA).."/"..tostring(roomB)
        .." | E "..nE.."/"..CFG.MAX_E.." I "..nI.."/"..CFG.MAX_I
end
local function menuVisible(v) S.menu=v; menu.Visible=v end
local function setKind(kind,on)
    S[kind]=on
    local removeList={}
    for x,e in pairs(tracked) do if e.kind==kind and not on then table.insert(removeList,x) end end
    for _,x in ipairs(removeList) do remove(x) end
    if on then scan() end
    log(string.upper(kind).." ESP "..(on and "ON" or "OFF")); refresh()
end
be.MouseButton1Click:Connect(function() setKind("entity",not S.entity) end)
bi.MouseButton1Click:Connect(function() setKind("item",not S.item) end)
bg.MouseButton1Click:Connect(function()
    S.gamma=not S.gamma
    if S.gamma then gammaOn() else gammaOff() end
    refresh()
end)
local function repairClose()
    S.repair=false; terminalFrame.Visible=false; log("REPAIR OFF | terminal closed"); refresh()
end
br.MouseButton1Click:Connect(function()
    if S.repair then repairClose() else
        S.repair=true; terminalFrame.Visible=true
        log("REPAIR ON | scoped diagnostics started")
        log("Caps: entity "..CFG.MAX_E..", item "..CFG.MAX_I)
        log("Item recognition: exact aliases + CollectionService tag '"..CFG.ITEM_TAG.."'")
        scan(); refresh()
    end
end)
bc.MouseButton1Click:Connect(function() menuVisible(false) end)
pill.MouseButton1Click:Connect(function() menuVisible(not S.menu) end)
closeTerminal.MouseButton1Click:Connect(repairClose)
copy.MouseButton1Click:Connect(function()
    local fn=setclipboard or toclipboard
    if type(fn)=="function" then
        local success=pcall(fn,table.concat(logs,"\n"))
        log(success and "COPY call completed" or "COPY failed in executor")
    else
        log("COPY unavailable: executor has no setclipboard/toclipboard")
    end
end)
conn(UIS.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.T then menuVisible(not S.menu) end
end))

-- Only inspect the current room and the next room; no whole-map polling.
updateRooms()
scan()
refresh()
log("READY | T / Toggle | Gamma OFF | Repair OFF")
conn(workspace.DescendantAdded:Connect(function(x)
    task.defer(function()
        if S.alive and inScope(x) and (x:IsA("Model") or x:IsA("Tool") or x:IsA("BasePart")) then consider(x) end
    end)
end))
conn(workspace.DescendantRemoving:Connect(function(x) if tracked[x] then remove(x) end end))

task.spawn(function()
    local scanTimer,updateTimer=0,0
    while S.alive do
        local dt=RunService.Heartbeat:Wait()
        scanTimer=scanTimer+dt; updateTimer=updateTimer+dt
        if scanTimer>=CFG.SCAN then
            scanTimer=0
            if updateRooms() then clearTracked() end
            scan()
        end
        if updateTimer>=CFG.UPDATE then
            updateTimer=0
            local pos=playerPos()
            local removals={}
            for x,e in pairs(tracked) do
                if not alive(x) or not inScope(x) then
                    table.insert(removals,x)
                else
                    local a=anchor(x)
                    if a~=e.anchor then
                        e.anchor=a
                        if e.bb and a then e.bb.Adornee=a end
                    end
                    if e.name~=x.Name then
                        e.name=x.Name
                        if e.bb then local label=e.bb:FindFirstChildOfClass("TextLabel"); if label then label.Text=x.Name end end
                        log("RENAMED | "..x:GetFullName())
                    end
                    local visible=not pos or not a or (pos-a.Position).Magnitude<=CFG.LABEL_DISTANCE
                    e.hl.Enabled=visible
                    if e.bb then e.bb.Enabled=visible end
                end
            end
            for _,x in ipairs(removals) do remove(x) end
            refresh()
            if S.repair and terminalFrame.Visible then terminalOutput.Text=table.concat(logs,"\n") end
        end
    end
end)

_G.DOORS_F2_SHUTDOWN=function()
    if not S.alive then return end
    S.alive=false
    for _,c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns={}
    clearTracked()
    if S.gamma then S.gamma=false; gammaOff() end
    pcall(function() overlayRoot:Destroy() end)
    pcall(function() gui:Destroy() end)
end
