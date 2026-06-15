-- // Character Shrink to Half Size + Draggable Menu + Close/Open Button

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local SHRINK_SCALE = 0.5
local ENABLED = false
local connection = nil
local originalSizes = {}

-- Сохраняем оригинальные размеры
local function saveOriginalSizes()
    originalSizes = {}
    for _, part in ipairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            originalSizes[part] = part.Size
        end
    end
end

local function antiDeath()
    humanoid.MaxHealth = math.huge
    humanoid.Health = math.huge
    humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
end

local function applyShrink()
    if not character or not root then return end
    for _, part in ipairs(character:GetChildren()) do
        if part:IsA("BasePart") and originalSizes[part] then
            part.Size = ENABLED and (originalSizes[part] * SHRINK_SCALE) or originalSizes[part]
        end
    end
    humanoid.HipHeight = ENABLED and (humanoid.HipHeight * SHRINK_SCALE) or 2.1
end

local function update()
    if ENABLED then applyShrink() end
end

-- ====================== МЕНЮ ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ShrinkMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 190)
MainFrame.Position = UDim2.new(0.5, -140, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

-- Заголовок (для перетаскивания)
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "Уменьшить Персонажа"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Кнопка закрытия (X)
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextScaled = true
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = MainFrame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseButton

-- Кнопка включения/выключения
local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.9, 0, 0, 60)
ToggleButton.Position = UDim2.new(0.05, 0, 0.3, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
ToggleButton.Text = "ВКЛЮЧИТЬ УМЕНЬШЕНИЕ (×0.5)"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextScaled = true
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.Parent = MainFrame

local ButtonCorner = Instance.new("UICorner")
ButtonCorner.CornerRadius = UDim.new(0, 10)
ButtonCorner.Parent = ToggleButton

-- Маленькая кнопка для открытия меню (появляется после закрытия)
local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 50, 0, 50)
OpenButton.Position = UDim2.new(0, 10, 0.5, -25)
OpenButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
OpenButton.Text = "📏"
OpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenButton.TextScaled = true
OpenButton.Visible = false
OpenButton.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 25)
OpenCorner.Parent = OpenButton

-- === Логика ===

-- Перетаскивание за заголовок
local dragging = false
local dragStart, startPos

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

Title.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Закрытие меню
CloseButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    OpenButton.Visible = true
end)

-- Открытие меню
OpenButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    OpenButton.Visible = false
end)

-- Переключение уменьшения
ToggleButton.MouseButton1Click:Connect(function()
    ENABLED = not ENABLED
    if ENABLED then
        ToggleButton.Text = "ВЫКЛЮЧИТЬ УМЕНЬШЕНИЕ"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 255, 60)
        saveOriginalSizes()
        applyShrink()
        if not connection then
            connection = game:GetService("RunService").RenderStepped:Connect(update)
        end
    else
        ToggleButton.Text = "ВКЛЮЧИТЬ УМЕНЬШЕНИЕ (×0.5)"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        if connection then
            connection:Disconnect()
            connection = nil
        end
        applyShrink()
    end
end)

-- Респавн
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid")
    root = newChar:WaitForChild("HumanoidRootPart")
    wait(0.5)
    antiDeath()
    if ENABLED then
        saveOriginalSizes()
        applyShrink()
    end
end)

antiDeath()
print("✅ Скрипт уменьшения с меню загружен!")
print("   Перетаскивай за заголовок • Кнопка ✕ для закрытия • 📏 для открытия")
