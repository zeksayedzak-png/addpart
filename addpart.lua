--[[
    MOBILE PLATFORM CREATOR - V3
    ✅ تحكم كامل في الحجم (1-100)
    ✅ إنشاء منصة زرقاء تحت اللاعب مباشرة
    ✅ دعم كامل للمس وتحريك الواجهة
]]--

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobilePlatformGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- المتغيرات الأساسية
local currentSize = 10
local platformColor = Color3.fromRGB(0, 120, 255)

-- ==================== بناء الواجهة ====================
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 200, 0, 180)
mainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true -- لضمان العمل على بعض المنفذات
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Text = "🛠️ منشئ المنصات"
title.Size = UDim2.new(1, 0, 0, 35)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = mainFrame

-- ==================== نظام السحب (Smooth Drag) ====================
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ==================== زر الإنشاء (Select/Spawn) ====================
local spawnBtn = Instance.new("TextButton")
spawnBtn.Text = "إرساء منصة تحتي (Select)"
spawnBtn.Size = UDim2.new(0.9, 0, 0, 45)
spawnBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
spawnBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
spawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnBtn.Font = Enum.Font.GothamBold
spawnBtn.TextSize = 14
spawnBtn.Parent = mainFrame
Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0, 8)

-- ==================== نظام السلايدر (الحجم) ====================
local sliderLabel = Instance.new("TextLabel")
sliderLabel.Text = "الحجم (العرض): 10"
sliderLabel.Size = UDim2.new(1, 0, 0, 20)
sliderLabel.Position = UDim2.new(0, 0, 0.55, 0)
sliderLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Font = Enum.Font.Gotham
sliderLabel.TextSize = 12
sliderLabel.Parent = mainFrame

local sliderBack = Instance.new("Frame")
sliderBack.Size = UDim2.new(0.8, 0, 0, 6)
sliderBack.Position = UDim2.new(0.1, 0, 0.75, 0)
sliderBack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
sliderBack.Parent = mainFrame
Instance.new("UICorner", sliderBack)

local sliderBtn = Instance.new("TextButton")
sliderBtn.Size = UDim2.new(0, 16, 0, 16)
sliderBtn.Position = UDim2.new(0.1, -8, 0.5, -8) -- القيمة الابتدائية 10% تقريباً
sliderBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderBtn.Text = ""
sliderBtn.Parent = sliderBack
Instance.new("UICorner", sliderBtn).CornerRadius = UDim.new(1, 0)

-- منطق السلايدر
local moveSlider = false
sliderBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        moveSlider = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        moveSlider = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if moveSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local relativeX = math.clamp((input.Position.X - sliderBack.AbsolutePosition.X) / sliderBack.AbsoluteSize.X, 0, 1)
        sliderBtn.Position = UDim2.new(relativeX, -8, 0.5, -8)
        currentSize = math.floor(relativeX * 99) + 1
        sliderLabel.Text = "الحجم (العرض): " .. currentSize
    end
end)

-- ==================== وظيفة الإنشاء ====================
spawnBtn.MouseButton1Click:Connect(function()
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local part = Instance.new("Part")
        part.Name = "BluePlatform"
        part.Size = Vector3.new(currentSize, 1, currentSize) -- يغير العرض والطول حسب السلايدر
        part.Position = char.HumanoidRootPart.Position - Vector3.new(0, 3.5, 0) -- تحت اللاعب بالضبط
        part.Anchored = true
        part.Color = platformColor
        part.Material = Enum.Material.Neon
        part.Transparency = 0.3
        part.Parent = workspace
    end
end)

print("✅ Platform Creator Loaded!")
