-- PHASE Object
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local enabled = false
local cache = {}  -- {part = {CanCollide, Transparency, exitTime}}

local RESTORE_DELAY = 0.35
local SAFE_DISTANCE = 5

-- GUI (mesma)
local gui = Instance.new("ScreenGui")
gui.Name = "PhaseTool"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 100)
frame.Position = UDim2.new(0, 500, 0, 250)
frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(0, 255, 120)
stroke.Thickness = 2

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 170, 0, 50)
btn.Position = UDim2.new(0.5, -85, 0.5, -25)
btn.Text = "No Collision: OFF"
btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
btn.TextColor3 = Color3.new(1,1,1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 18
btn.Parent = frame
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

-- Save / Restore
local function saveState(part)
    if cache[part] then return end
    cache[part] = {
        CanCollide = part.CanCollide,
        Transparency = part.Transparency,
        exitTime = 0
    }
end

local function restore(part)
    local data = cache[part]
    if not data then return end
    part.CanCollide = data.CanCollide
    part.Transparency = data.Transparency
    cache[part] = nil
end

-- LOOP PRINCIPAL
RunService.Heartbeat:Connect(function()
    if not enabled then return end

    local char = player.Character
    if not char then return end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local parts = workspace:GetPartBoundsInRadius(hrp.Position, 12)

    local currentlyTouching = {}

    for _, part in ipairs(parts) do
        if not part:IsA("BasePart") then continue end
        if part:IsDescendantOf(char) then continue end

        -- PROTEÇÃO NO CHÃO: Ignora tudo que estiver abaixo dos pés
        if part.Position.Y + (part.Size.Y / 2) < hrp.Position.Y - 2.5 then
            continue  -- Ignora chão e coisas debaixo
        end

        local distance = (part.Position - hrp.Position).Magnitude
        local partRadius = part.Size.Magnitude / 2

        if distance < partRadius + 5 then
            currentlyTouching[part] = true

            saveState(part)
            part.CanCollide = false
            part.Transparency = 0.45

            if cache[part] then
                cache[part].exitTime = 0
            end
        end
    end

    -- Restore inteligente
    for part, data in pairs(cache) do
        if not currentlyTouching[part] then
            if data.exitTime == 0 then
                data.exitTime = tick()
            end

            if tick() - data.exitTime >= RESTORE_DELAY then
                restore(part)
            end
        end
    end
end)

-- BOTÃO
btn.MouseButton1Click:Connect(function()
    enabled = not enabled

    if enabled then
        btn.Text = "No Collision: ON"
        btn.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
    else
        btn.Text = "No Collision: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)

        for part in pairs(cache) do
            restore(part)
        end
    end
end)

print("Phase Tool V4 carregado! (Proteção no chão ativada)")
