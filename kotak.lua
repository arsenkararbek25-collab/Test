-- ESP | Xeno + Delta | no Drawing lib needed
if getgenv().__ESP_CLEANUP then pcall(getgenv().__ESP_CLEANUP) end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local LP         = Players.LocalPlayer

local CFG = {
    Enabled   = true,
    TeamCheck = true,
    BoxColor  = Color3.fromRGB(255, 40, 40),
    BoxAlpha  = 0.6,   -- 0 = solid, 1 = invisible
    MaxDist   = 2000,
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

local function sameTeam(p)
    if not p.Team or not LP.Team then return p.TeamColor == LP.TeamColor end
    return p.Team == LP.Team
end

local function weaponName(char)
    local t = char:FindFirstChildOfClass("Tool")
    if t then return t.Name end
    -- FILL: если оружие в игре лежит не Tool'ом, а в значении/папке — dump: print(char:GetChildren())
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
            -- рамка по габаритам модели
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

-- ===== menu (touch + mouse) =====
local sg = Instance.new("ScreenGui")
sg.Name = "ESPMenu"; sg.ResetOnSpawn = false; sg.Parent = guiParent()

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(150, 84)
frame.Position = UDim2.new(0, 12, 0.5, -42)
frame.BackgroundColor3 = Color3.fromRGB(110, 10, 20)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local function toggle(text, y, key)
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
    b.MouseButton1Click:Connect(function() CFG[key] = not CFG[key]; r() end)
    r()
end
toggle("ESP", 6, "Enabled")
toggle("Team Check", 46, "TeamCheck")

-- drag
local dragging, ds, sp
frame.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, ds, sp = true, i.Position, frame.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
table.insert(conns, UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - ds
        frame.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
    end
end))
-- RightShift прячет меню (пк)
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then frame.Visible = not frame.Visible end
end))

getgenv().__ESP_CLEANUP = function()
    for _, c in ipairs(conns) do c:Disconnect() end
    root:Destroy(); sg:Destroy()
end