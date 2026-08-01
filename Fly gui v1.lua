-- Advanced Fly Script v3.0
-- Creator: ScriptHub
-- Features: Speed control, Compact GUI, Smooth movement

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Services
local VirtualUser = game:GetService("VirtualUser")

-- Variables
local flying = false
local flySpeed = 50
local flySpeedMin = 5
local flySpeedMax = 200
local bodyVelocity = nil
local bodyGyro = nil
local flyConnection = nil
local currentSpeed = 50

-- GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer.PlayerGui
ScreenGui.Name = "FlyGUI"
ScreenGui.ResetOnSpawn = false

-- Main Frame (Compact)
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 140, 0, 180)
MainFrame.Position = UDim2.new(0, 20, 0.5, -90)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
MainFrame.BackgroundTransparency = 0.15
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true

-- Drop Shadow
local Shadow = Instance.new("ImageLabel")
Shadow.Parent = MainFrame
Shadow.Size = UDim2.new(1, 20, 1, 20)
Shadow.Position = UDim2.new(0, -10, 0, -10)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://1316046680"
Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
Shadow.ImageTransparency = 0.5
Shadow.ZIndex = 0

-- Corner Rounding
local Corner = Instance.new("UICorner")
Corner.Parent = MainFrame
Corner.CornerRadius = UDim.new(0, 10)

-- Title Bar (Drag handle)
local TitleBar = Instance.new("Frame")
TitleBar.Parent = MainFrame
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
TitleBar.BackgroundTransparency = 0.8
TitleBar.BorderSizePixel = 0

local TitleCorner = Instance.new("UICorner")
TitleCorner.Parent = TitleBar
TitleCorner.CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Parent = TitleBar
Title.Size = UDim2.new(1, -30, 1, 0)
Title.Position = UDim2.new(0, 5, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "✈️ FLY"
Title.TextColor3 = Color3.fromRGB(100, 200, 255)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = TitleBar
CloseBtn.Size = UDim2.new(0, 20, 0, 20)
CloseBtn.Position = UDim2.new(1, -25, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0

local CloseCorner = Instance.new("UICorner")
CloseCorner.Parent = CloseBtn
CloseCorner.CornerRadius = UDim.new(0, 4)

-- Speed Display
local SpeedFrame = Instance.new("Frame")
SpeedFrame.Parent = MainFrame
SpeedFrame.Size = UDim2.new(0.9, 0, 0, 35)
SpeedFrame.Position = UDim2.new(0.05, 0, 0, 35)
SpeedFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
SpeedFrame.BackgroundTransparency = 0.5

local SpeedCorner = Instance.new("UICorner")
SpeedCorner.Parent = SpeedFrame
SpeedCorner.CornerRadius = UDim.new(0, 6)

local SpeedText = Instance.new("TextLabel")
SpeedText.Parent = SpeedFrame
SpeedText.Size = UDim2.new(1, -10, 1, -5)
SpeedText.Position = UDim2.new(0, 5, 0, 2.5)
SpeedText.BackgroundTransparency = 1
SpeedText.Text = "Speed: 50"
SpeedText.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedText.TextSize = 14
SpeedText.Font = Enum.Font.GothamBold

-- Speed Control Buttons
local SpeedDownBtn = Instance.new("TextButton")
SpeedDownBtn.Parent = MainFrame
SpeedDownBtn.Size = UDim2.new(0.4, -5, 0, 30)
SpeedDownBtn.Position = UDim2.new(0.05, 0, 0, 75)
SpeedDownBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
SpeedDownBtn.Text = "−1"
SpeedDownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedDownBtn.TextSize = 18
SpeedDownBtn.Font = Enum.Font.GothamBold
SpeedDownBtn.BorderSizePixel = 0

local DownCorner = Instance.new("UICorner")
DownCorner.Parent = SpeedDownBtn
DownCorner.CornerRadius = UDim.new(0, 6)

local SpeedUpBtn = Instance.new("TextButton")
SpeedUpBtn.Parent = MainFrame
SpeedUpBtn.Size = UDim2.new(0.4, -5, 0, 30)
SpeedUpBtn.Position = UDim2.new(0.55, 0, 0, 75)
SpeedUpBtn.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
SpeedUpBtn.Text = "+1"
SpeedUpBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
SpeedUpBtn.TextSize = 18
SpeedUpBtn.Font = Enum.Font.GothamBold
SpeedUpBtn.BorderSizePixel = 0

local UpCorner = Instance.new("UICorner")
UpCorner.Parent = SpeedUpBtn
UpCorner.CornerRadius = UDim.new(0, 6)

-- Fast Control Buttons
local FastDownBtn = Instance.new("TextButton")
FastDownBtn.Parent = MainFrame
FastDownBtn.Size = UDim2.new(0.4, -5, 0, 25)
FastDownBtn.Position = UDim2.new(0.05, 0, 0, 110)
FastDownBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
FastDownBtn.Text = "−10"
FastDownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FastDownBtn.TextSize = 14
FastDownBtn.Font = Enum.Font.GothamBold
FastDownBtn.BorderSizePixel = 0

local FastDownCorner = Instance.new("UICorner")
FastDownCorner.Parent = FastDownBtn
FastDownCorner.CornerRadius = UDim.new(0, 6)

local FastUpBtn = Instance.new("TextButton")
FastUpBtn.Parent = MainFrame
FastUpBtn.Size = UDim2.new(0.4, -5, 0, 25)
FastUpBtn.Position = UDim2.new(0.55, 0, 0, 110)
FastUpBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
FastUpBtn.Text = "+10"
FastUpBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
FastUpBtn.TextSize = 14
FastUpBtn.Font = Enum.Font.GothamBold
FastUpBtn.BorderSizePixel = 0

local FastUpCorner = Instance.new("UICorner")
FastUpCorner.Parent = FastUpBtn
FastUpCorner.CornerRadius = UDim.new(0, 6)

-- Toggle Fly Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Parent = MainFrame
ToggleBtn.Size = UDim2.new(0.9, 0, 0, 30)
ToggleBtn.Position = UDim2.new(0.05, 0, 0, 142)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
ToggleBtn.Text = "🚀 START FLY"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 14
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSizePixel = 0

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.Parent = ToggleBtn
ToggleCorner.CornerRadius = UDim.new(0, 6)

-- Status Indicator
local StatusDot = Instance.new("Frame")
StatusDot.Parent = MainFrame
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0.85, 0, 0.03, 0)
StatusDot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
StatusDot.BorderSizePixel = 0

local DotCorner = Instance.new("UICorner")
DotCorner.Parent = StatusDot
DotCorner.CornerRadius = UDim.new(1, 0)

-- Fly Functions
local function startFly()
    if flying then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    -- Disable gravity and platform stand
    humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
    humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    humanoid:SetStateEnabled(Enum.HumanoidStateType.Phased, false)
    humanoid.PlatformStand = true
    
    -- Create BodyVelocity for movement
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
    bodyVelocity.Parent = rootPart
    
    -- Create BodyGyro for rotation control
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
    bodyGyro.CFrame = rootPart.CFrame
    bodyGyro.Parent = rootPart
    
    flying = true
    StatusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    ToggleBtn.Text = "🛑 STOP FLY"
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    
    -- Fly loop
    flyConnection = RunService.Heartbeat:Connect(function()
        if not flying or not LocalPlayer.Character then
            stopFly()
            return
        end
        
        local character = LocalPlayer.Character
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChild("Humanoid")
        
        if not rootPart or not humanoid then return end
        
        -- Get mouse direction
        local direction = Vector3.new(0, 0, 0)
        local mousePos = Mouse.Hit.Position
        
        if mousePos then
            local lookVector = (mousePos - Camera.CFrame.Position).Unit
            direction = lookVector
        else
            direction = Camera.CFrame.LookVector
        end
        
        -- Get movement input
        local forward = Camera.CFrame.LookVector * Vector3.new(1, 0, 1)
        local right = Camera.CFrame.RightVector * Vector3.new(1, 0, 1)
        
        local moveDirection = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + forward
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - forward
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - right
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + right
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end
        
        -- Normalize and apply speed
        if moveDirection.Magnitude > 0 then
            moveDirection = moveDirection.Unit * flySpeed
        end
        
        -- Apply velocity
        bodyVelocity.Velocity = moveDirection
        
        -- Rotate character to face movement direction
        if moveDirection.Magnitude > 0.1 then
            local lookAt = rootPart.Position + moveDirection.Unit * 10
            local newCFrame = CFrame.lookAt(rootPart.Position, lookAt)
            bodyGyro.CFrame = newCFrame
        else
            -- Look at mouse when stationary
            local lookAt = Mouse.Hit.Position
            local newCFrame = CFrame.lookAt(rootPart.Position, lookAt)
            bodyGyro.CFrame = newCFrame
        end
    end)
end

local function stopFly()
    flying = false
    
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        
        if humanoid then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
            humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Phased, true)
            humanoid.PlatformStand = false
        end
        
        if bodyVelocity then
            bodyVelocity:Destroy()
            bodyVelocity = nil
        end
        
        if bodyGyro then
            bodyGyro:Destroy()
            bodyGyro = nil
        end
    end
    
    StatusDot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    ToggleBtn.Text = "🚀 START FLY"
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
end

-- Toggle Fly
local function toggleFly()
    if flying then
        stopFly()
    else
        startFly()
    end
end

-- Speed Controls
SpeedUpBtn.MouseButton1Click:Connect(function()
    flySpeed = math.min(flySpeed + 1, flySpeedMax)
    SpeedText.Text = "Speed: " .. flySpeed
    currentSpeed = flySpeed
end)

SpeedDownBtn.MouseButton1Click:Connect(function()
    flySpeed = math.max(flySpeed - 1, flySpeedMin)
    SpeedText.Text = "Speed: " .. flySpeed
    currentSpeed = flySpeed
end)

FastUpBtn.MouseButton1Click:Connect(function()
    flySpeed = math.min(flySpeed + 10, flySpeedMax)
    SpeedText.Text = "Speed: " .. flySpeed
    currentSpeed = flySpeed
end)

FastDownBtn.MouseButton1Click:Connect(function()
    flySpeed = math.max(flySpeed - 10, flySpeedMin)
    SpeedText.Text = "Speed: " .. flySpeed
    currentSpeed = flySpeed
end)

-- Toggle Button
ToggleBtn.MouseButton1Click:Connect(function()
    toggleFly()
end)

-- Close Button
CloseBtn.MouseButton1Click:Connect(function()
    if flying then stopFly() end
    MainFrame.Visible = not MainFrame.Visible
end)

-- Make draggable
local dragging = false
local dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Keybinds
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- F key to toggle fly
    if input.KeyCode == Enum.KeyCode.F then
        toggleFly()
    end
    
    -- Scroll wheel for speed control
    if input.KeyCode == Enum.KeyCode.Equals and (input.UserInputType == Enum.UserInputType.Keyboard) then
        flySpeed = math.min(flySpeed + 5, flySpeedMax)
        SpeedText.Text = "Speed: " .. flySpeed
        currentSpeed = flySpeed
    end
    
    if input.KeyCode == Enum.KeyCode.Minus and (input.UserInputType == Enum.UserInputType.Keyboard) then
        flySpeed = math.max(flySpeed - 5, flySpeedMin)
        SpeedText.Text = "Speed: " .. flySpeed
        currentSpeed = flySpeed
    end
end)

-- Mouse scroll wheel for speed
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.UserInputType == Enum.UserInputType.MouseWheel then
        if input.Position.Z > 0 then
            flySpeed = math.min(flySpeed + 5, flySpeedMax)
        else
            flySpeed = math.max(flySpeed - 5, flySpeedMin)
        end
        SpeedText.Text = "Speed: " .. flySpeed
        currentSpeed = flySpeed
    end
end)

-- Clean up on character reset
LocalPlayer.CharacterAdded:Connect(function()
    if flying then
        stopFly()
    end
end)

-- Anti-AFK
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureUserInput()
end)

-- Initial setup
print("✈️ Advanced Fly Script Loaded!")
print("📌 Press 'F' to toggle fly")
print("📌 Mouse wheel to change speed")
print("📌 +/- keys for speed control")
print("📌 WASD + Space + Shift to move")

-- Animation for Status Dot
while true do
    wait(0.5)
    if flying then
        StatusDot.BackgroundColor3 = StatusDot.BackgroundColor3 == Color3.fromRGB(0, 255, 0) and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(0, 255, 0)
    else
        StatusDot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    end
end
