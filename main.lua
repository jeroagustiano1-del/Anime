
--==================================================
-- ANIME HUB LOADER
-- Game: Steal an Anime Pack
-- GameId: 10701622575
-- Version: 1.0
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local GAME_ID = "10701622575"
local HUB_NAME = "AnimeHub"

-- GAME DETECTION
if tostring(game.GameId) ~= GAME_ID then
    warn("[AnimeHub] Game tidak cocok!")
    return
end

-- REMOVE OLD GUI
local old = PlayerGui:FindFirstChild(HUB_NAME)
if old then
    old:Destroy()
end

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = HUB_NAME
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

-- MAIN FRAME
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(300, 230)
Main.Position = UDim2.new(0.5, -150, 0.5, -115)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 23)
Main.BorderSizePixel = 0
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 14)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(120, 70, 255)
Stroke.Thickness = 1.5
Stroke.Parent = Main

-- GRADIENT
local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 15, 75)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 20))
})
Gradient.Rotation = 35
Gradient.Parent = Main

-- TITLE
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -55, 0, 45)
Title.Position = UDim2.fromOffset(15, 5)
Title.BackgroundTransparency = 1
Title.Text = "ANIME HUB"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 21
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

-- CLOSE BUTTON
local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(32, 32)
Close.Position = UDim2.new(1, -40, 0, 8)
Close.Text = "×"
Close.TextSize = 24
Close.TextColor3 = Color3.new(1, 1, 1)
Close.BackgroundColor3 = Color3.fromRGB(180, 45, 65)
Close.Parent = Main

Instance.new("UICorner", Close).CornerRadius =
    UDim.new(0, 8)

-- STATUS
local Status = Instance.new("TextLabel")
Status.Position = UDim2.fromOffset(15, 60)
Status.Size = UDim2.new(1, -30, 0, 45)
Status.BackgroundTransparency = 1
Status.Text = "Game detected successfully"
Status.TextColor3 = Color3.fromRGB(100, 255, 160)
Status.TextSize = 13
Status.Font = Enum.Font.Gotham
Status.TextWrapped = true
Status.Parent = Main

-- GAME INFO
local Info = Instance.new("TextLabel")
Info.Position = UDim2.fromOffset(15, 110)
Info.Size = UDim2.new(1, -30, 0, 35)
Info.BackgroundTransparency = 1
Info.Text = "Steal an Anime Pack"
Info.TextColor3 = Color3.fromRGB(210, 210, 220)
Info.TextSize = 14
Info.Font = Enum.Font.GothamBold
Info.Parent = Main

-- RELOAD BUTTON
local Reload = Instance.new("TextButton")
Reload.Position = UDim2.fromOffset(15, 160)
Reload.Size = UDim2.new(1, -30, 0, 38)
Reload.BackgroundColor3 = Color3.fromRGB(105, 65, 220)
Reload.Text = "REFRESH HUB"
Reload.TextColor3 = Color3.new(1, 1, 1)
Reload.TextSize = 14
Reload.Font = Enum.Font.GothamBold
Reload.Parent = Main

Instance.new("UICorner", Reload).CornerRadius =
    UDim.new(0, 8)

-- OPEN/CLOSE BUTTON
local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.fromOffset(55, 42)
Toggle.Position = UDim2.new(0, 15, 0.5, 0)
Toggle.BackgroundColor3 = Color3.fromRGB(90, 55, 190)
Toggle.Text = "AH"
Toggle.TextColor3 = Color3.new(1, 1, 1)
Toggle.TextSize = 17
Toggle.Font = Enum.Font.GothamBold
Toggle.Visible = false
Toggle.Parent = Gui

Instance.new("UICorner", Toggle).CornerRadius =
    UDim.new(0, 10)

-- DRAG SYSTEM
local dragging = false
local dragStart
local startPos

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- BUTTON FUNCTIONS
Close.MouseButton1Click:Connect(function()
    Main.Visible = false
    Toggle.Visible = true
end)

Toggle.MouseButton1Click:Connect(function()
    Main.Visible = true
    Toggle.Visible = false
end)

Reload.MouseButton1Click:Connect(function()
    Status.Text = "AnimeHub is running!"
    Status.TextColor3 = Color3.fromRGB(100, 255, 160)
end)

-- INTRO
Main.Position = UDim2.new(0.5, -150, 0.5, -130)

TweenService:Create(
    Main,
    TweenInfo.new(0.45, Enum.EasingStyle.Quint),
    {Position = UDim2.new(0.5, -150, 0.5, -115)}
):Play()

print("[AnimeHub] Loaded successfully!")
