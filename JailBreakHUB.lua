-- ==========================================
--        JAILBREAK HUB
--   Aimbot | ESP | Fly | NoRecoil | NoSpread
-- ==========================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

-- ========== НАСТРОЙКИ ==========
local settings = {
    AimbotEnabled = false,
    ESPEnabled = true,
    FlyEnabled = false,
    FlySpeed = 150,
    NoRecoil = true,
    RecoilStrength = 0.4,
    NoSpread = true,
    GUIVisible = true,
}

-- ==========================================
--              AIMBOT
-- ==========================================

local function isEnemy(target)
    local myTeam = player.Team
    local theirTeam = target.Team
    if not myTeam or not theirTeam then return true end
    return myTeam.Name ~= theirTeam.Name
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

-- ==========================================
--                ESP
-- ==========================================

local function updateESP()
    for _, other in pairs(Players:GetPlayers()) do
        if other == player then continue end
        if not other.Character then continue end

        local head = other.Character:FindFirstChild("Head")
        if not head then continue end

        if settings.ESPEnabled then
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
            if billboard then
                billboard:Destroy()
            end
        end
    end
end

-- ==========================================
--                FLY
-- ==========================================

local function updateFly()
    if not settings.FlyEnabled then return end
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

local function disableFly()
    if not player.Character then return end

    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        local bv = rootPart:FindFirstChild("FlyBV")
        if bv then bv:Destroy() end
        local bg = rootPart:FindFirstChild("FlyBG")
        if bg then bg:Destroy() end
    end

    local humanoid = player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
    end
end

-- ==========================================
--            NO SPREAD
-- ==========================================

local function applyNoSpread(tool)
    if not settings.NoSpread then return end

    for _, child in pairs(tool:GetDescendants()) do
        if child:IsA("NumberValue") then
            if child.Name:lower():find("spread") then
                child.Value = 0
            end
        end
    end
end

player.CharacterAdded:Connect(function(character)
    character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.wait(0.2)
            applyNoSpread(child)
        end
    end)
end)

if player.Character then
    for _, tool in pairs(player.Character:GetChildren()) do
        if tool:IsA("Tool") then
            applyNoSpread(tool)
        end
    end
end

-- ==========================================
--            MAIN LOOP
-- ==========================================

RunService.RenderStepped:Connect(function()
    pcall(updateESP)

    if settings.AimbotEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestEnemy()
        if target then
            camera.CFrame = CFrame.new(camera.CFrame.Position, target.Position)
        end
    end

    if settings.FlyEnabled then
        pcall(updateFly)
    end

 -- NoRecoil для Jailbreak
if settings.NoRecoil then
    local character = player.Character
    if character then
        local tool = character:FindFirstChildWhichIsA("Tool")
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle then
                -- Убираем отдачу через отключение анимации отдачи
                for _, child in pairs(tool:GetDescendants()) do
                    if child:IsA("Animation") then
                        if child.Name:lower():find("recoil") or child.Name:lower():find("kick") then
                            child.Enabled = false
                        end
                    end
                end

                -- Компенсируем отдачу камеры
                local humanoid = character:FindFirstChild("Humanoid")
                if humanoid then
                    local recoilOffset = 0.3
                    camera.CFrame = camera.CFrame * CFrame.Angles(math.rad(recoilOffset * -1), 0, 0)
                end
            end
        end
    end
end

-- ==========================================
--               GUI
-- ==========================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "JailbreakHub"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 380)
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.Text = "Jailbreak Hub"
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
    btn.BackgroundColor3 = initialState
        and Color3.fromRGB(0, 180, 200)
        or Color3.fromRGB(35, 35, 50)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.Parent = scroll

    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local state = initialState

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state
            and Color3.fromRGB(0, 180, 200)
            or Color3.fromRGB(35, 35, 50)
        callback(state)
    end)

    return btn
end

createToggle("Aimbot [K]", settings.AimbotEnabled, function(state)
    settings.AimbotEnabled = state
end)

createToggle("ESP", settings.ESPEnabled, function(state)
    settings.ESPEnabled = state
end)

createToggle("Fly [F]", settings.FlyEnabled, function(state)
    settings.FlyEnabled = state
    if not state then
        disableFly()
    end
end)

createToggle("NoRecoil", settings.NoRecoil, function(state)
    settings.NoRecoil = state
end)

createToggle("NoSpread", settings.NoSpread, function(state)
    settings.NoSpread = state
end)

-- ========== ИНДИКАТОР ЗАГРУЗКИ ==========
local indicator = Instance.new("TextLabel")
indicator.Size = UDim2.new(0, 220, 0, 30)
indicator.Position = UDim2.new(1, -230, 0, 10)
indicator.BackgroundColor3 = Color3.fromRGB(0, 180, 200)
indicator.Text = "Jailbreak Hub Loaded!"
indicator.TextColor3 = Color3.fromRGB(255, 255, 255)
indicator.Font = Enum.Font.GothamBold
indicator.TextSize = 14
indicator.BackgroundTransparency = 0.2
indicator.Parent = screenGui
Instance.new("UICorner", indicator).CornerRadius = UDim.new(0, 8)

task.wait(3)
indicator.Text = ""
task.wait(1)
indicator:Destroy()

-- ==========================================
--            KEYBINDS
-- ==========================================

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.K then
        settings.AimbotEnabled = not settings.AimbotEnabled
    end

    if input.KeyCode == Enum.KeyCode.F then
        settings.FlyEnabled = not settings.FlyEnabled
        if not settings.FlyEnabled then
            disableFly()
        end
    end

    if input.KeyCode == Enum.KeyCode.RightControl then
        settings.GUIVisible = not settings.GUIVisible
        mainFrame.Visible = settings.GUIVisible
    end
end)

print("[Jailbreak Hub] Loaded!")
