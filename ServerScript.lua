-- PoliceArrestSystem
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local arrestEvent = Instance.new("RemoteEvent")
arrestEvent.Name = "ArrestEvent"
arrestEvent.Parent = ReplicatedStorage

local wantedList = {} -- table {Player = true}

-- Проверка наличия принтера
local function hasPrinter(player)
    local char = player.Character
    if not char then return false end
    for _, item in pairs(char:GetChildren()) do
        if item:IsA("Tool") and item.Name:lower():find("printer") then
            return true
        end
    end
    local backpack = player.Backpack
    for _, item in pairs(backpack:GetChildren()) do
        if item:IsA("Tool") and item.Name:lower():find("printer") then
            return true
        end
    end
    return false
end

-- Проверка на преступника
local function isCriminal(player)
    return player:GetAttribute("Wanted") == true or player:GetAttribute("Criminal") == true
end

-- Функция ареста
local function arrestPlayer(police, target)
    if not police or not target then return end
    if police == target then return end
    if not isCriminal(target) and not hasPrinter(target) then
        police:SendNotification("Цель не преступник и не имеет принтера!")
        return
    end
    
    -- Анимация наручников
    local animRemote = ReplicatedStorage:FindFirstChild("PlayAnimation")
    if animRemote then
        animRemote:FireClient(target, "Handcuff")
    end
    
    -- Телепорт в тюрьму (измени координаты)
    local jailPos = Vector3.new(0, 10, 0) -- ЗАМЕНИ НА СВОИ
    if target.Character and target.Character.PrimaryPart then
        target.Character:SetPrimaryPartCFrame(CFrame.new(jailPos))
    end
    
    -- Удаление принтера
    local char = target.Character
    if char then
        for _, item in pairs(char:GetChildren()) do
            if item:IsA("Tool") and item.Name:lower():find("printer") then
                item:Destroy()
            end
        end
    end
    local backpack = target.Backpack
    for _, item in pairs(backpack:GetChildren()) do
        if item:IsA("Tool") and item.Name:lower():find("printer") then
            item:Destroy()
        end
    end
    
    -- Снятие статуса и выдача награды
    target:SetAttribute("Wanted", false)
    target:SetAttribute("Criminal", false)
    local bounty = target:GetAttribute("Bounty") or 0
    if bounty > 0 then
        police:SetAttribute("Cash", (police:GetAttribute("Cash") or 0) + bounty)
        target:SetAttribute("Bounty", 0)
    end
    
    wantedList[target] = nil
    police:SendNotification("Арестован " .. target.Name .. " успешно!")
end

-- Обработчик удалённого события
arrestEvent.OnServerEvent:Connect(function(player, targetName)
    local target = Players:FindFirstChild(targetName)
    if not target then return end
    local char = player.Character
    local targetChar = target.Character
    if char and targetChar and char.PrimaryPart and targetChar.PrimaryPart then
        local dist = (char.PrimaryPart.Position - targetChar.PrimaryPart.Position).Magnitude
        if dist > 20 then
            player:SendNotification("Слишком далеко от цели!")
            return
        end
    end
    arrestPlayer(player, target)
end)

-- Авто-скан принтеров каждые 5 секунд
while RunService:IsRunning() do
    task.wait(5)
    for _, player in pairs(Players:GetPlayers()) do
        if hasPrinter(player) and not isCriminal(player) then
            player:SetAttribute("Wanted", true)
            wantedList[player] = true
        end
    end
end
