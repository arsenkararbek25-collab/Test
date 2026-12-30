-- ESP + Saturation + Keystrokes | Xeno + Delta | no Drawing lib needed
if getgenv().__ESP_CLEANUP then pcall(getgenv().__ESP_CLEANUP) end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Lighting   = game:GetService("Lighting")
local LP         = Players.LocalPlayer

local CFG = {
    Enabled   = true,
    TeamCheck = true,
    BoxColor  = Color3.fromRGB(255, 40, 40),
    BoxAlpha  = 0.6,   -- 0 = solid, 1 = invisible
    MaxDist   = 2000,

    SatOn     = true,
    Sat       = 0.6,   -- -1 = ч/б, 0 = норм, 3 = кислота
    KeysOn    = true,
}

local function guiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local root = Instance.new("Folder")
root.Name = "ESP_" .. tostring(math.random(1e5, 1e6))
root.Parent = guiParent()

local entries, conns = {}, {}

-- ===== ESP =====
local function sameTeam(p)
    if not p.Team or not LP.Team then return p.TeamColor == LP.TeamColor end
    return p.Team == LP.Team
end

local function weaponName(char)
    local t = char:FindFirstChildOfClass("Tool")
    if t then return t.Name end
    -- FILL: если оружие лежит не Tool'ом — dump: print(char:GetChildren())
    return ""
end

local function make(p)
    if p == LP or entries[p] then return end

    local box = Instance.new("BoxHandleAdornment")
    box.AlwaysOnTop = true
    box.ZIndex      = 1
    box.Color3      = CFG.BoxColor
    box.Transparency= CFG.BoxAlpha
    box.Visible     = false
    box.Parent      = root

    local bb = Instance.new("BillboardGui")
    bb.AlwaysOnTop  = true
    bb.Size         = UDim2.fromOffset(160, 40)
    bb.StudsOffset  = Vector3.new(0, 3.6, 0)
    bb.Enabled      = false
    bb.Parent       = root

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size           = UDim2.fromScale(1, 1)
    lbl.Font           = Enum.Font.GothamBold
    lbl.TextSize       = 12
    lbl.TextColor3     = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0.3
    lbl.RichText       = true
    lbl.Parent         = bb

    entries[p] = {box = box, bb = bb, lbl = lbl, hrp = nil}
end

local function remove(p)
    local e = entries[p]
    if not e then return end
    e.box:Destroy(); e.bb:Destroy()
    entries[p] = nil
end

for _, p in ipairs(Players:GetPlayers()) do make(p) end
table.insert(conns, Players.PlayerAdded:Connect(make))
table.insert(conns, Players.PlayerRemoving:Connect(remove))

table.insert(conns, RunService.RenderStepped:Connect(function()
    local myChar = LP.Character
    local myHrp  = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for p, e in pairs(entries) do
        local char = p.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")

        local show = CFG.Enabled and hrp and hum and hum.Health > 0
        if show and CFG.TeamCheck and sameTeam(p) then show = false end
        if show and myHrp and (hrp.Position - myHrp.Position).Magnitude > CFG.MaxDist then show = false end

        if not show then
            e.box.Visible = false
            e.bb.Enabled  = false
        else
            if e.hrp ~= hrp then
                e.hrp = hrp
                e.box.Adornee = hrp
                e.bb.Adornee  = hrp
            end
            local size = char:GetExtentsSize()
            e.box.Size   = Vector3.new(size.X, size.Y, math.max(size.Z, 1.5))
            e.box.Color3 = CFG.BoxColor
            e.box.Transparency = CFG.BoxAlpha
            e.box.Visible = true

            local pct = math.clamp(math.floor(hum.Health / math.max(hum.MaxHealth, 1) * 100 + 0.5), 0, 100)
            local w = weaponName(char)
            e.lbl.Text = ("%s\n%d%%%s"):format(p.Name, pct, w ~= "" and ("  ["..w.."]") or "")
            e.bb.Enabled = true
        end
    end
end))

-- ===== saturation =====
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "SatFX"
cc.Saturation = CFG.Sat
cc.Enabled = CFG.SatOn
cc.Parent = Lighting

local function applySat()
    cc.Enabled    = CFG.SatOn
    cc.Saturation = CFG.Sat
end

-- ===== menu =====
local sg = Instance.new("ScreenGui")
sg.Name = "ESPMenu"; sg.ResetOnSpawn = false; sg.Parent = guiParent()

local function isPointer(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function draggable(f)
    local dragging, ds, sp
    f.InputBegan:Connect(function(i)
        if isPointer(i) then
            dragging, ds, sp = true, i.Position, f.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - ds
            f.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end))
end

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(160, 174)
frame.Position = UDim2.new(0, 12, 0.5, -87)
frame.BackgroundColor3 = Color3.fromRGB(110, 10, 20)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
draggable(frame)

local keysFrame -- объявлен заранее, тумблер ниже его трогает

local function toggle(text, y, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 30)
    b.Position = UDim2.fromOffset(6, y)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BorderSizePixel = 0
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local function r()
        b.Text = text .. ": " .. (CFG[key] and "ON" or "OFF")
        b.BackgroundColor3 = CFG[key] and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 20, 25)
    end
    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]; r()
        if cb then cb() end
    end)
    r()
end

toggle("ESP",        6,   "Enabled")
toggle("Team Check", 42,  "TeamCheck")
toggle("Saturation", 78,  "SatOn", applySat)

-- слайдер насыщенности: -1 .. 3
local SMIN, SMAX = -1, 3
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, -12, 0, 16)
bar.Position = UDim2.fromOffset(6, 114)
bar.BackgroundColor3 = Color3.fromRGB(60, 20, 25)
bar.BorderSizePixel = 0
bar.Active = true
bar.Parent = frame
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)

local fill = Instance.new("Frame")
fill.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
fill.BorderSizePixel = 0
fill.Parent = bar
Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

local val = Instance.new("TextLabel")
val.BackgroundTransparency = 1
val.Size = UDim2.fromScale(1, 1)
val.Font = Enum.Font.GothamBold
val.TextSize = 11
val.TextColor3 = Color3.new(1, 1, 1)
val.Parent = bar

local function renderSlider()
    local rel = (CFG.Sat - SMIN) / (SMAX - SMIN)
    fill.Size = UDim2.fromScale(rel, 1)
    val.Text = ("%.2f"):format(CFG.Sat)
end
renderSlider()

local function setFromX(x)
    local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
    CFG.Sat = SMIN + rel * (SMAX - SMIN)
    renderSlider(); applySat()
end

local sliding = false
bar.InputBegan:Connect(function(i)
    if isPointer(i) then
        sliding = true; setFromX(i.Position.X)
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then sliding = false end end)
    end
end)
table.insert(conns, UIS.InputChanged:Connect(function(i)
    if sliding and isMove(i) then setFromX(i.Position.X) end
end))

toggle("Keys", 138, "KeysOn", function() if keysFrame then keysFrame.Visible = CFG.KeysOn end end)

-- RightShift прячет меню (пк)
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then frame.Visible = not frame.Visible end
end))

-- ===== keystrokes =====
keysFrame = Instance.new("Frame")
keysFrame.Size = UDim2.fromOffset(200, 136)
keysFrame.Position = UDim2.new(0, 12, 1, -160)
keysFrame.BackgroundTransparency = 1
keysFrame.Active = true
keysFrame.Visible = CFG.KeysOn
keysFrame.Parent = sg
draggable(keysFrame)

-- {label, keycodes, x, y, w}
local layout = {
    {"TAB",   {Enum.KeyCode.Tab},                                0,   0,   44},
    {"Q",     {Enum.KeyCode.Q},                                  48,  0,   34},
    {"W",     {Enum.KeyCode.W},                                  86,  0,   34},
    {"E",     {Enum.KeyCode.E},                                  124, 0,   34},
    {"R",     {Enum.KeyCode.R},                                  162, 0,   34},

    {"SHIFT", {Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift}, 0,   34,  44},
    {"A",     {Enum.KeyCode.A},                                  48,  34,  34},
    {"S",     {Enum.KeyCode.S},                                  86,  34,  34},
    {"D",     {Enum.KeyCode.D},                                  124, 34,  34},
    {"F",     {Enum.KeyCode.F},                                  162, 34,  34},

    {"CTRL",  {Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl}, 0, 68, 44},
    {"Z",     {Enum.KeyCode.Z},                                  48,  68,  34},
    {"X",     {Enum.KeyCode.X},                                  86,  68,  34},
    {"C",     {Enum.KeyCode.C},                                  124, 68,  34},

    {"",      {Enum.KeyCode.Space},                              48,  102, 110},
}

local keyObjs = {}
for _, k in ipairs(layout) do
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(k[5], 30)
    f.Position = UDim2.fromOffset(k[3], k[4])
    f.BackgroundColor3 = Color3.new(1, 1, 1)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Parent = keysFrame
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
    local st = Instance.new("UIStroke")
    st.Color = Color3.new(1, 1, 1); st.Thickness = 1.5
    st.Parent = f
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.fromScale(1, 1)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.Text = k[1]
    t.TextColor3 = Color3.new(1, 1, 1)
    t.Parent = f
    keyObjs[#keyObjs + 1] = {f = f, t = t, codes = k[2], on = false}
end

table.insert(conns, RunService.RenderStepped:Connect(function()
    if not CFG.KeysOn then return end
    for _, k in ipairs(keyObjs) do
        local down = false
        for _, c in ipairs(k.codes) do
            if UIS:IsKeyDown(c) then down = true break end
        end
        if down ~= k.on then
            k.on = down
            k.f.BackgroundTransparency = down and 0.25 or 1
            k.t.TextColor3 = down and Color3.fromRGB(20, 20, 20) or Color3.new(1, 1, 1)
        end
    end
end))

getgenv().__ESP_CLEANUP = function()
    for _, c in ipairs(conns) do c:Disconnect() end
    root:Destroy(); sg:Destroy(); cc:Destroy()
end