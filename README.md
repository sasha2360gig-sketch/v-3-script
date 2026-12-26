# v-3-script
--[[ v3 | Эмоция -> Спид-глитч | Delta + Real ]]
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local exec = "Unknown"
if identifyexecutor then
    local ok, name = pcall(identifyexecutor)
    if ok then exec = name end
end
print("[v3] Executor:", exec)

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

local glitchActive = false
local baseSpeed = 16
local glitchSpeed = 180

-- Определение активации эмоции.
-- В разных играх эмоции запускаются через RemoteEvent/Animator.
-- Универсальный перехват: следим за проигрыванием анимации с именем Moonwalk.
local function isMoonwalk(animName)
    local n = string.lower(tostring(animName))
    return n:find("moonwalk") or n:find("moon") or n:find("emote")
end

-- Перехват анимаций через Animator
local animator = Humanoid:FindFirstChildOfClass("Animator")
if animator then
    animator.AnimationPlayed:Connect(function(track)
        local name = track.Animation and track.Animation.Name or ""
        if isMoonwalk(name) and not glitchActive then
            glitchActive = true
            Humanoid.WalkSpeed = glitchSpeed
            -- Форсируем клиентскую позицию (спид-глитч)
            task.spawn(function()
                while glitchActive and track.IsPlaying do
                    RunService.Heartbeat:Wait()
                    if HRP and HRP.Parent then
                        HRP.AssemblyLinearVelocity = Vector3.new(
                            HRP.AssemblyLinearVelocity.X * 1.5,
                            HRP.AssemblyLinearVelocity.Y,
                            HRP.AssemblyLinearVelocity.Z * 1.5
                        )
                    end
                end
                glitchActive = false
                Humanoid.WalkSpeed = baseSpeed
            end)
        end
    end)
end

-- Резервный триггер: клавиша E запускает глитч вручную
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.E and not glitchActive then
        glitchActive = true
        Humanoid.WalkSpeed = glitchSpeed
        task.delay(2, function()
            glitchActive = false
            Humanoid.WalkSpeed = baseSpeed
        end)
    end
end)
