-- AnimationHandler
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local animRemote = ReplicatedStorage:WaitForChild("PlayAnimation")
local player = game:GetService("Players").LocalPlayer

animRemote.OnClientEvent:Connect(function(animName)
    if animName == "Handcuff" then
        local char = player.Character
        if char and char:FindFirstChild("Humanoid") then
            local hum = char.Humanoid
            local animator = hum:FindFirstChild("Animator")
            if animator then
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://1234567890" -- ЗАМЕНИ НА СВОЙ ID
                local track = animator:LoadAnimation(anim)
                track:Play()
            end
        end
    end
end)
