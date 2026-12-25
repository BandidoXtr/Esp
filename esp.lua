--=============================================================
--  RAINBOW CHAMS + NAME ESP  |  Delta Executor
--  RightShift = ON/OFF
--=============================================================
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    FillTransparency    = 0.45,
    OutlineTransparency = 0,
    RainbowSpeed        = 0.6,
    ShowNames           = true,
    TeamCheck           = false,
    ToggleKey           = Enum.KeyCode.RightShift,
}

local running = true
local hue = 0
local esp = {}   -- [player] = {hl, bb, label}

local function hueToColor(h)
    return Color3.fromHSV(h % 1, 1, 1)
end

local function removeESP(plr)
    local d = esp[plr]
    if not d then return end
    esp[plr] = nil
    if d.hl then d.hl:Destroy() end
    if d.bb then d.bb:Destroy() end
end

local function addESP(plr)
    if plr == LocalPlayer then return end
    if CONFIG.TeamCheck and plr.Team == LocalPlayer.Team then return end
    if esp[plr] then return end

    local char = plr.Character
    if not char then return end

    local hl = Instance.new("Highlight")
    hl.Name = "RainbowChams"
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillTransparency = CONFIG.FillTransparency
    hl.OutlineTransparency = CONFIG.OutlineTransparency
    hl.Adornee = char
    hl.Parent = char

    local data = { hl = hl }

    if CONFIG.ShowNames then
        local head = char:FindFirstChild("Head") or char.PrimaryPart
        local bb = Instance.new("BillboardGui")
        bb.Name = "RainbowName"
        bb.Size = UDim2.fromScale(6, 1.2)
        bb.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 300
        bb.Adornee = head
        bb.Parent = char

        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Size = UDim2.fromScale(1, 1)
        label.Font = Enum.Font.GothamBold
        label.TextScaled = true
        label.TextStrokeTransparency = 0.25
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.Text = plr.Name
        label.Parent = bb

        data.bb = bb
        data.label = label
    end

    esp[plr] = data
end

local conns = {}
local function track(c) table.insert(conns, c) return c end

local function bindPlayer(plr)
    if plr == LocalPlayer then return end
    track(plr.CharacterAdded:Connect(function()
        task.wait(0.35)
        if running then addESP(plr) end
    end))
    track(plr.CharacterRemoving:Connect(function() removeESP(plr) end))
    if plr.Character then addESP(plr) end
end

for _, plr in ipairs(Players:GetPlayers()) do bindPlayer(plr) end

track(Players.PlayerAdded:Connect(bindPlayer))
track(Players.PlayerRemoving:Connect(removeESP))

local idx = 0
track(RunService.RenderStepped:Connect(function(dt)
    if not running then return end
    hue = (hue + dt * CONFIG.RainbowSpeed * 0.35) % 1
    idx = 0
    for _, data in pairs(esp) do
        idx += 1
        local off = (idx * 0.13) % 1
        local c = hueToColor(hue + off)
        if data.hl then
            data.hl.FillColor = c
            data.hl.OutlineColor = hueToColor(hue + off + 0.5)
        end
        if data.label then
            data.label.TextColor3 = c
        end
    end
end))

track(UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == CONFIG.ToggleKey then
        running = not running
        for plr in pairs(esp) do removeESP(plr) end
        if running then
            for _, plr in ipairs(Players:GetPlayers()) do addESP(plr) end
        end
    end
end))

-- descarga limpia
_G.destroyRainbowESP = function()
    running = false
    for plr in pairs(esp) do removeESP(plr) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
end