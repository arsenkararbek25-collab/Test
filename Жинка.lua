-- ESP + Saturation + Keystrokes | Xeno + Delta | no Drawing lib
local genv = (getgenv and getgenv()) or _G
if genv.__ESP_CLEANUP then pcall(genv.__ESP_CLEANUP) end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Lighting   = game:GetService("Lighting")
local LP         = Players.LocalPlayer

local CFG = {
    Enabled   = true,
    TeamCheck = true,
    BoxColor  = Color3.fromRGB(255, 40, 40),
    BoxAlpha  = 0.6,
    MaxDist   = 2000,
    SatOn     = true,
    Sat       = 0.6,
    KeysOn    = true,
}

local conns, cleanups = {}, {}
local function bind(c) conns[#conns + 1] = c; return c end
local function section(name, fn)
    local ok, err = pcall(fn)
    if not ok then warn("[ESP] " .. name .. " failed: " .. tostring(err)) end
end

-- ===== parent =====
local function newGui(name)
    local sg = Instance.new("ScreenGui")
    sg.Name = name
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    local ok = pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if not ok or not sg.Parent then
        sg.Parent = LP:WaitForChild("PlayerGui")
    end
    cleanups[#cleanups + 1] = function() sg:Destroy() end
    return sg
end

local espGui  = newGui("E" .. math.random(1e5, 1e6))
local menuGui = newGui("M" .. math.random(1e5, 1e6))
print("[ESP] parent:", espGui.Parent and espGui.Parent.Name)

local function isPointer(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

-- ===== ESP =====
section("esp", function()
    local entries = {}

    local function sameTeam(p)
        if not p.Team or not LP.Team then return p.TeamColor == LP.TeamColor end
        return p.Team == LP.Team
    end

    local function weaponName(char)
        local t = char:FindFirstChildOfClass("Tool")
        if t then return t.Name end
        -- FILL: оружие не Tool -> print(char:GetChildren()) на враге
        return ""
    end

    local function make(p)
        if p == LP or entries[p] then return end
        local box = Instance.new("BoxHandleAdornment")
        box.AlwaysOnTop = true
        box.ZIndex = 1
        box.Color3 = CFG.BoxColor
        box.Transparency = CFG.BoxAlpha
        box.Visible = false
        box.Parent = espGui

        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.fromOffset(160, 40)
        bb.StudsOffset = Vector3.new(0, 3.6, 0)
        bb.Enabled = false
        bb.Parent = espGui

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.TextStrokeTransparency = 0.3
        lbl.Parent = bb

        entries[p] = {box = box, bb = bb, lbl = lbl, hrp = nil}
    end

    local function remove(p)
        local e = entries[p]
        if not e then return end
        e.box:Destroy(); e.bb:Destroy()
        entries[p] = nil
    end

    for _, p in ipairs(Players:GetPlayers()) do make(p) end
    bind(Players.PlayerAdded:Connect(make))
    bind(Players.PlayerRemoving:Connect(remove))

    bind(RunService.RenderStepped:Connect(function()
        local myChar = LP.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        for p, e in pairs(entries) do
            local char = p.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local show = CFG.Enabled and hrp and hum and hum.Health > 0
            if show and CFG.TeamCheck and sameTeam(p) then show = false end
            if show and myHrp and (hrp.Position - myHrp.Position).Magnitude > CFG.MaxDist then show = false end

            if not show then
                e.box.Visible = false
                e.bb.Enabled = false
            else
                if e.hrp ~= hrp then
                    e.hrp = hrp
                    e.box.Adornee = hrp
                    e.bb.Adornee = hrp
                end
                local size = char:GetExtentsSize()
                e.box.Size = Vector3.new(size.X, size.Y, math.max(size.Z, 1.5))
                e.box.Color3 = CFG.BoxColor
                e.box.Transparency = CFG.BoxAlpha
                e.box.Visible = true

                local pct = math.clamp(math.floor(hum.Health / math.max(hum.MaxHealth, 1) * 100 + 0.5), 0, 100)
                local w = weaponName(char)
                e.lbl.Text = ("%s\n%d%%%s"):format(p.Name, pct, w ~= "" and ("  [" .. w .. "]") or "")
                e.bb.Enabled = true
            end
        end
    end))

    cleanups[#cleanups + 1] = function() entries = {} end
end)

-- ===== saturation =====
local applySat = function() end
section("saturation", function()
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "SatFX"
    cc.Saturation = CFG.Sat
    cc.Enabled = CFG.SatOn
    cc.Parent = Lighting
    cleanups[#cleanups + 1] = function() cc:Destroy() end
    applySat = function()
        cc.Enabled = CFG.SatOn
        cc.Saturation = CFG.Sat
    end
end)

-- ===== menu =====
local keysFrame
local function draggable(f)
    local dragging, ds, sp
    f.InputBegan:Connect(function(i)
        if isPointer(i) then
            dragging, ds, sp = true, i.Position, f.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    bind(UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - ds
            f.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end))
end

section("menu", function()
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(160, 174)
    frame.Position = UDim2.new(0, 12, 0.5, -87)
    frame.BackgroundColor3 = Color3.fromRGB(110, 10, 20)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = menuGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    draggable(frame)

    local function toggle(text, y, key, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -12, 0, 30)
        b.Position = UDim2.fromOffset(6, y)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.TextColor3 = Color3.new(1, 1, 1)
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local function r()
            b.Text = text .. ": " .. (CFG[key] and "ON" or "OFF")
            b.BackgroundColor3 = CFG[key] and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 20, 25)
        end
        b.Activated:Connect(function()
            CFG[key] = not CFG[key]; r()
            if cb then cb() end
        end)
        r()
    end

    toggle("ESP",        6,  "Enabled")
    toggle("Team Check", 42, "TeamCheck")
    toggle("Saturation", 78, "SatOn", function() applySat() end)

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
        fill.Size = UDim2.fromScale((CFG.Sat - SMIN) / (SMAX - SMIN), 1)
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
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then sliding = false end
            end)
        end
    end)
    bind(UIS.InputChanged:Connect(function(i)
        if sliding and isMove(i) then setFromX(i.Position.X) end
    end))

    toggle("Keys", 138, "KeysOn", function()
        if keysFrame then keysFrame.Visible = CFG.KeysOn end
    end)

    bind(UIS.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.RightShift then frame.Visible = not frame.Visible end
    end))
end)

-- ===== keystrokes (параллелограммы как в CS 1.6) =====
section("keys", function()
    local S, H, T = 8, 30, 1.5            -- скос px, высота, толщина линии
    local ANG = math.deg(math.atan(S / H))
    local LEN = math.sqrt(S * S + H * H)
    local STRIP = 2                        -- шаг полосок заливки

    keysFrame = Instance.new("Frame")
    keysFrame.Size = UDim2.fromOffset(214, 138)
    keysFrame.Position = UDim2.new(0, 12, 1, -160)
    keysFrame.BackgroundTransparency = 1
    keysFrame.Active = true
    keysFrame.Visible = CFG.KeysOn
    keysFrame.Parent = menuGui
    draggable(keysFrame)

    local italic
    pcall(function()
        italic = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
    end)

    local function line(parent, cx, cy, w, h, rot)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromOffset(cx, cy)
        f.Size = UDim2.fromOffset(w, h)
        f.Rotation = rot or 0
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        f.BorderSizePixel = 0
        f.Parent = parent
        return f
    end

    local K = Enum.KeyCode
    -- {label, codes, x, y, w}
    local layout = {
        {"TAB",   {K.Tab},                         0,   0,   42},
        {"Q",     {K.Q},                           46,  0,   32},
        {"W",     {K.W},                           82,  0,   32},
        {"E",     {K.E},                           118, 0,   32},
        {"R",     {K.R},                           154, 0,   32},
        {"SHIFT", {K.LeftShift, K.RightShift},     0,   34,  42},
        {"A",     {K.A},                           46,  34,  32},
        {"S",     {K.S},                           82,  34,  32},
        {"D",     {K.D},                           118, 34,  32},
        {"F",     {K.F},                           154, 34,  32},
        {"CTRL",  {K.LeftControl, K.RightControl}, 0,   68,  42},
        {"Z",     {K.Z},                           46,  68,  32},
        {"X",     {K.X},                           82,  68,  32},
        {"C",     {K.C},                           118, 68,  32},
        {"",      {K.Space},                       46,  102, 104},
    }

    local objs = {}
    for _, k in ipairs(layout) do
        local w = k[5]
        local c = Instance.new("Frame")
        c.Position = UDim2.fromOffset(k[3], k[4])
        c.Size = UDim2.fromOffset(w + S, H)
        c.BackgroundTransparency = 1
        c.Parent = keysFrame

        -- заливка (стек полосок со сдвигом = скос)
        local fillF = Instance.new("Frame")
        fillF.Size = UDim2.fromScale(1, 1)
        fillF.BackgroundTransparency = 1
        fillF.Visible = false
        fillF.Parent = c
        for i = 0, math.floor(H / STRIP) - 1 do
            local ty = i * STRIP
            local shift = S * (1 - (ty + STRIP / 2) / H)
            local s = Instance.new("Frame")
            s.Position = UDim2.fromOffset(shift, ty)
            s.Size = UDim2.fromOffset(w, STRIP)
            s.BackgroundColor3 = Color3.new(1, 1, 1)
            s.BackgroundTransparency = 0.3
            s.BorderSizePixel = 0
            s.Parent = fillF
        end

        -- контур
        line(c, S + w / 2, T / 2,     w, T)              -- верх
        line(c, w / 2,     H - T / 2, w, T)              -- низ
        line(c, S / 2,     H / 2,     T, LEN, ANG)       -- лево
        line(c, w + S / 2, H / 2,     T, LEN, ANG)       -- право

        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Position = UDim2.fromOffset(S / 2, 0)
        t.Size = UDim2.fromOffset(w, H)
        t.Text = k[1]
        t.TextSize = 12
        t.TextColor3 = Color3.new(1, 1, 1)
        t.Font = Enum.Font.GothamBold
        if italic then pcall(function() t.FontFace = italic end) end
        t.Parent = c

        objs[#objs + 1] = {fill = fillF, t = t, codes = k[2], on = false}
    end

    bind(RunService.RenderStepped:Connect(function()
        if not CFG.KeysOn then return end
        for _, k in ipairs(objs) do
            local down = false
            for _, code in ipairs(k.codes) do
                if UIS:IsKeyDown(code) then down = true break end
            end
            if down ~= k.on then
                k.on = down
                k.fill.Visible = down
                k.t.TextColor3 = down and Color3.fromRGB(15, 15, 15) or Color3.new(1, 1, 1)
            end
        end
    end))
end)

genv.__ESP_CLEANUP = function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, f in ipairs(cleanups) do pcall(f) end
end
print("[ESP] loaded")
