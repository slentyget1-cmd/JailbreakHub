local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

local settings = {
    Aimbot = false,
    Autofire = false,
    ESP = true,
    Flight = false,
    InfiniteJump = true,
    NoRecoil = true,
    FlySpeed = 150,
}

-- AIMBOT
local function isEnemy(target)
    if not player.Team or not target.Team then return true end
    return player.Team.Name ~= target.Team.Name
end

local function getClosestEnemy()
    local closest = nil
    local closestDist = 200
    for _, other in pairs(Players:GetPlayers()) do
        if other == player then continue end
        if not other.Character then continue end
        local head = other.Character:FindFirstChild("Head")
        if not head then continue end
        if isEnemy(other) then
            local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
            if onScreen then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = head
                end
            end
        end
    end
    return closest
end

-- ESP
local function updateESP()
    for _, other in pairs(Players:GetPlayers()) do
        if other == player then continue end
        if not other.Character then continue end
        local head = other.Character:FindFirstChild("Head")
        if not head then continue end
        if settings.ESP then
            local billboard = head:FindFirstChild("ESP_Label")
            if not billboard then
                billboard = Instance.new("BillboardGui")
                billboard.Name = "ESP_Label"
                billboard.AlwaysOnTop = true
                billboard.Size = UDim2.new(0, 200, 0, 50)
                billboard.ExtentsOffset = Vector3.new(0, 3, 0)
                billboard.Parent = head
                local label = Instance.new("TextLabel")
                label.Name = "Text"
                label.BackgroundTransparency = 1
                label.Size = UDim2.new(1, 0, 1, 0)
                label.Font = Enum.Font.GothamBold
                label.TextSize = 14
                label.TextStrokeTransparency = 0
                label.Parent = billboard
            end
            local label = billboard:FindFirstChild("Text")
            if label then
                local dist = math.floor((head.Position - camera.CFrame.Position).Magnitude)
                label.Text = other.Name .. " [" .. dist .. "m]"
                label.TextColor3 = other.TeamColor.Color
            end
        else
            local billboard = head:FindFirstChild("ESP_Label")
            if billboard then billboard:Destroy() end
        end
    end
end

-- FLIGHT
local function updateFlight()
    if not settings.Flight then return end
    if not player.Character then return end
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    local bv = rootPart:FindFirstChild("FlyBV")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "FlyBV"
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Parent = rootPart
    end
    local bg = rootPart:FindFirstChild("FlyBG")
    if not bg then
        bg = Instance.new("BodyGyro")
        bg.Name = "FlyBG"
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.Parent = rootPart
    end
    bg.cframe = camera.CFrame
    humanoid.PlatformStand = true
    local direction = Vector3.new(0, 0, 0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        direction = direction + camera.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        direction = direction - camera.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        direction = direction - camera.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        direction = direction + camera.CFrame.RightVector
    end
    bv.Velocity = direction * settings.FlySpeed
end

local function disableFlight()
    if not player.Character then return end
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        local bv = rootPart:FindFirstChild("FlyBV")
        if bv then bv:Destroy() end
        local bg = rootPart:FindFirstChild("FlyBG")
        if bg then bg:Destroy() end
    end
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if humanoid then humanoid.PlatformStand = false end
end

-- INFINITE JUMP
local function enableInfiniteJump()
    if not settings.InfiniteJump then return end
    if not player.Character then return end
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end

    player.Character:SetAttribute("InfiniteJump", true)

    UserInputService.JumpRequest:Connect(function()
        if settings.InfiniteJump and player.Character then
            local hum = player.Character:FindFirstChild("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)
end

-- NORECOIL
local function applyNoRecoil()
    if not settings.NoRecoil then return end
    if not player.Character then return end
    local tool = player.Character:FindFirstChildWhichIsA("Tool")
    if not tool then return end
    local handle = tool:FindFirstChild("Handle")
    if not handle then return end
    camera.CFrame = camera.CFrame * CFrame.Angles(math.rad(-0.5), 0, 0)
end

-- AUTOFIRE
local autofireConnection = nil
local function toggleAutofire(state)
    settings.Autofire = state
    if state then
        if autofireConnection then return end
        autofireConnection = RunService.RenderStepped:Connect(function()
            if not settings.Autofire then return end
            if not player.Character then return end
            local tool = player.Character:FindFirstChildWhichIsA("Tool")
            if not tool then return end
            local handle = tool:FindFirstChild("Handle")
            if not handle then return end

            local target = getClosestEnemy()
            if target then
                camera.CFrame = CFrame.new(camera.CFrame.Position, target.Position)
            end
        end)
    else
        if autofireConnection then
            autofireConnection:Disconnect()
            autofireConnection = nil
        end
    end
end

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    pcall(updateESP)

    if settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestEnemy()
        if target then
            camera.CFrame = CFrame.new(camera.CFrame.Position, target.Position)
        end
    end

    if settings.Flight then
        pcall(updateFlight)
    end

    applyNoRecoil()
end)

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HitechyHub"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 400)
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.Text = "Hitechy Hub"
title.TextColor3 = Color3.fromRGB(200, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Parent = mainFrame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -60)
scroll.Position = UDim2.new(0, 10, 0, 55)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = scroll

local function createToggle(name, initialState, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 45)
    btn.BackgroundColor3 = initialState and Color3.fromRGB(0, 180, 200) or Color3.fromRGB(35, 35, 50)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.Parent = scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local state = initialState
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 180, 200) or Color3.fromRGB(35, 35, 50)
        callback(state)
    end)
    return btn
end

createToggle("Aimbot [K]", settings.Aimbot, function(state)
    settings.Aimbot = state
end)

createToggle("Autofire", settings.Autofire, function(state)
    toggleAutofire(state)
end)

createToggle("ESP", settings.ESP, function(state)
    settings.ESP = state
end)

createToggle("Flight [F]", settings.Flight, function(state)
    settings.Flight = state
    if not state then disableFlight() end
end)

createToggle("Infinite Jump", settings.InfiniteJump, function(state)
    settings.InfiniteJump = state
end)

createToggle("NoRecoil", settings.NoRecoil, function(state)
    settings.NoRecoil = state
end)

-- Индикатор загрузки
local indicator = Instance.new("TextLabel")
indicator.Size = UDim2.new(0, 220, 0, 30)
indicator.Position = UDim2.new(1, -230, 0, 10)
indicator.BackgroundColor3 = Color3.fromRGB(0, 180, 200)
indicator.Text = "Hitechy Hub Loaded!"
indicator.TextColor3 = Color3.fromRGB(255, 255, 255)
indicator.Font = Enum.Font.GothamBold
indicator.TextSize = 14
indicator.BackgroundTransparency = 0.2
indicator.Parent = screenGui
Instance.new("UICorner", indicator).CornerRadius = UDim.new(0, 8)

task.wait(3)
indicator:Destroy()

-- Infinite Jump запуск
enableInfiniteJump()

-- Keybinds
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.K then
        settings.Aimbot = not settings.Aimbot
    end
    if input.KeyCode == Enum.KeyCode.F then
        settings.Flight = not settings.Flight
        if not settings.Flight then disableFlight() end
    end
    if input.KeyCode == Enum.KeyCode.RightControl then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

print("[Hitechy Hub] Loaded!")
