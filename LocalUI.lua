-- PoliceUI
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 100)
frame.Position = UDim2.new(0, 10, 0.5, -50)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
frame.Parent = screenGui

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, 0, 0.5, 0)
btn.Position = UDim2.new(0, 0, 0, 0)
btn.Text = "Арестовать ближайшего"
btn.Parent = frame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0.4, 0)
statusLabel.Position = UDim2.new(0, 0, 0.5, 0)
statusLabel.Text = "Сканирование..."
statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
statusLabel.BackgroundTransparency = 1
statusLabel.Parent = frame

local arrestEvent = ReplicatedStorage:FindFirstChild("ArrestEvent")

btn.MouseButton1Click:Connect(function()
    local nearest = nil
    local minDist = math.huge
    local char = player.Character
    if not char or not char.PrimaryPart then return end
    for _, other in pairs(Players:GetPlayers()) do
        if other ~= player then
            local oChar = other.Character
            if oChar and oChar.PrimaryPart then
                local dist = (char.PrimaryPart.Position - oChar.PrimaryPart.Position).Magnitude
                if dist < minDist then
                    minDist = dist
                    nearest = other
                end
            end
        end
    end
    if nearest then
        arrestEvent:FireServer(nearest.Name)
        statusLabel.Text = "Арест " .. nearest.Name
    else
        statusLabel.Text = "Нет цели рядом"
    end
end)

local function updateStatus()
    local count = 0
    for _, plr in pairs(Players:GetPlayers()) do
        if plr:GetAttribute("Wanted") then count = count + 1 end
    end
    statusLabel.Text = "Разыскивается: " .. count .. " игроков"
end

Players.PlayerAdded:Connect(updateStatus)
Players.PlayerRemoving:Connect(updateStatus)
game:GetService("RunService").Heartbeat:Connect(updateStatus)
