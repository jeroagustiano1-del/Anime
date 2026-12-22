-- ANIME HUB AUTO DETECT
-- LocalScript
-- StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- TAG YANG DIDETEKSI
local Categories = {
    ["AREA"] = {"AnimeArea", "Area"},
    ["FEATHER"] = {"Feather"},
    ["PET"] = {"Pet"},
    ["WINGS"] = {"Wing", "Wings"},
    ["TELEPORT"] = {"TeleportPoint", "Teleport"}
}

local currentCategory = "AREA"
local detected = {}

-- HAPUS GUI LAMA
local old = playerGui:FindFirstChild("AnimeHub")
if old then old:Destroy() end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AnimeHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(350, 390)
main.Position = UDim2.new(0.5, -175, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(8, 5, 15)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(120, 65, 180)
stroke.Thickness = 1.5
stroke.Parent = main

-- HEADER
local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -60, 0, 48)
header.Position = UDim2.fromOffset(18, 5)
header.BackgroundTransparency = 1
header.Text = "ANIME HUB"
header.TextColor3 = Color3.new(1, 1, 1)
header.Font = Enum.Font.GothamBold
header.TextSize = 23
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(38, 38)
close.Position = UDim2.new(1, -48, 0, 10)
close.Text = "×"
close.TextSize = 28
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = Color3.fromRGB(130, 50, 90)
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 10)

-- OPEN BUTTON
local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(110, 38)
open.Position = UDim2.new(0, 12, 0.5, 0)
open.Text = "ANIME HUB"
open.TextColor3 = Color3.new(1, 1, 1)
open.TextSize = 15
open.Font = Enum.Font.GothamBold
open.BackgroundColor3 = Color3.fromRGB(75, 35, 115)
open.Visible = false
open.Parent = gui
Instance.new("UICorner", open).CornerRadius = UDim.new(0, 10)

close.Activated:Connect(function()
    main.Visible = false
    open.Visible = true
end)

open.Activated:Connect(function()
    main.Visible = true
    open.Visible = false
end)

-- STATUS
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -30, 0, 25)
status.Position = UDim2.fromOffset(15, 53)
status.BackgroundTransparency = 1
status.Text = "AUTO DETECT READY"
status.TextColor3 = Color3.fromRGB(180, 150, 210)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = main

-- CATEGORY BUTTONS
local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -24, 0, 38)
tabs.Position = UDim2.fromOffset(12, 85)
tabs.BackgroundTransparency = 1
tabs.Parent = main

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabs

-- SCAN BUTTON
local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1, -24, 0, 34)
scan.Position = UDim2.fromOffset(12, 130)
scan.Text = "⟳  SCAN ULANG"
scan.TextColor3 = Color3.new(1, 1, 1)
scan.TextSize = 14
scan.Font = Enum.Font.GothamBold
scan.BackgroundColor3 = Color3.fromRGB(85, 45, 130)
scan.Parent = main
Instance.new("UICorner", scan).CornerRadius = UDim.new(0, 8)

-- LIST
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -24, 1, -185)
list.Position = UDim2.fromOffset(12, 174)
list.BackgroundColor3 = Color3.fromRGB(18, 14, 27)
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new()
list.Parent = main
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 9)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 7)
padding.PaddingLeft = UDim.new(0, 7)
padding.PaddingRight = UDim.new(0, 7)
padding.Parent = list

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 15)
end)

-- CARI POSISI OBJEK
local function getPosition(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        return obj:GetPivot().Position
    end
    return nil
end

-- DETEKSI OBJEK
local function detectObjects()
    detected = {}

    for category, tags in pairs(Categories) do
        detected[category] = {}

        for _, tag in ipairs(tags) do
            for _, obj in ipairs(CollectionService:GetTagged(tag)) do
                if obj:IsDescendantOf(workspace) then
                    table.insert(detected[category], obj)
                end
            end
        end
    end

    local total = 0
    for _, objects in pairs(detected) do
        total += #objects
    end

    status.Text = "DETECTED: " .. total .. " OBJECT"
end

-- TAMPILKAN DAFTAR
local function showCategory(category)
    currentCategory = category

    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local objects = detected[category] or {}

    if #objects == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, -8, 0, 45)
        empty.BackgroundTransparency = 1
        empty.Text = "Belum ada " .. category .. " terdeteksi"
        empty.TextColor3 = Color3.fromRGB(180, 170, 190)
        empty.TextSize = 13
        empty.Font = Enum.Font.Gotham
        empty.Parent = list
        return
    end

    for index, obj in ipairs(objects) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, -8, 0, 42)
        item.BackgroundColor3 = Color3.fromRGB(55, 35, 80)
        item.TextColor3 = Color3.new(1, 1, 1)
        item.TextSize = 13
        item.Font = Enum.Font.GothamBold
        item.Text = "  " .. obj.Name
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.Parent = list
        Instance.new("UICorner", item).CornerRadius = UDim.new(0, 7)

        item.Activated:Connect(function()
            local position = getPosition(obj)
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if position and root then
                root.CFrame = CFrame.new(position + Vector3.new(0, 5, 0))
                status.Text = "MENUJU: " .. obj.Name
            else
                status.Text = "OBJEK TIDAK BISA DITUJU"
            end
        end)
    end
end

-- BUAT TAB
for category in pairs(Categories) do
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, 62, 1, 0)
    tab.Text = category
    tab.TextSize = 9
    tab.Font = Enum.Font.GothamBold
    tab.TextColor3 = Color3.new(1, 1, 1)
    tab.BackgroundColor3 = Color3.fromRGB(65, 40, 90)
    tab.Parent = tabs
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 7)

    tab.Activated:Connect(function()
        showCategory(category)
    end)
end

scan.Activated:Connect(function()
    status.Text = "SEDANG MEMINDAI..."
    detectObjects()
    showCategory(currentCategory)
end)

-- DRAG GUI
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- MULAI
detectObjects()
showCategory("AREA")
