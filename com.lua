Lua



--[[
    EMOTE-CANCEL SPEED GLITCH  (клиентский скрипт)
    Цепочка: эмоция -> ~50% анимации -> экипировка предмета -> снятие -> слайд + буст

    Куда вставлять: экзекьютор (клиентская сторона).
    В Studio работает, но там physics/ownership не как в живой игре -  тестируй на сервере.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- ================== НАСТРОЙКИ ==================
local CONFIG = {
    -- по каким словам в имени анимации узнаём "ту самую" эмоцию
    EmoteKeywords   = { "Moonwalk", "Dance", "Emote", "Wave" },

    CancelRatio     = 0.50,  -- на какой доле анимации дёргать предмет (0.5 = половина)
    UnequipDelay    = 0.05,  -- пауза между экипировкой и снятием (сек)

    BoostSpeed      = true,  -- кратко поднять WalkSpeed (если сервер доверяет клиенту)
    BoostMultiplier = 1.6,
    BoostTime       = 0.45,

    SpamAfterEmote  = false, -- повторить цепочку 2-3 раза подряд
    RepeatCount     = 3,
    RepeatDelay     = 0.08,

    ToggleKey       = Enum.KeyCode.F, -- включить/выключить
}
-- ===============================================

local enabled   = true
local baseSpeed = nil

local function getHumanoid()
    local char = player.Character or player.CharacterAdded:Wait()
    return char:FindFirstChildOfClass("Humanoid")
end

local function pickTool()
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then return nil end
    -- приоритет предмету с "GG" в имени, иначе любой Tool
    for _, t in ipairs(backpack:GetChildren()) do
        if t:IsA("Tool") and string.find(string.lower(t.Name), "gg", 1, true) then
            return t
        end
    end
    return backpack:FindFirstChildOfClass("Tool")
end

local function boost(hum)
    if not CONFIG.BoostSpeed then return end
    baseSpeed = baseSpeed or hum.WalkSpeed
    hum.WalkSpeed = baseSpeed * CONFIG.BoostMultiplier
    task.delay(CONFIG.BoostTime, function()
        if hum and hum.Parent then
            hum.WalkSpeed = baseSpeed
        end
    end)
end

local function doGlitch()
    local hum = getHumanoid()
    if not hum then return end

    local tool = pickTool()
    if not tool then return end

    hum:EquipTool(tool)          -- отменяет эмоцию + перекидывает ownership
    task.wait(CONFIG.UnequipDelay)
    hum:UnequipTools()           -- возвращаем в бэкпак
    boost(hum)
end

local function fireGlitch()
    doGlitch()
    if CONFIG.SpamAfterEmote then
        for _ = 2, CONFIG.RepeatCount do
            task.wait(CONFIG.RepeatDelay)
            doGlitch()
        end
    end
end

local function watchAnimations(hum)
    local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
    if not animator then return end

    animator.AnimationPlayed:Connect(function(track)
        if not enabled then return end

        local name = ""
        if track.Animation then name = track.Animation.Name end
        local low = string.lower(name)

        local isEmote = false
        for _, kw in ipairs(CONFIG.EmoteKeywords) do
            if string.find(low, string.lower(kw), 1, true) then
                isEmote = true
                break
            end
        end
        if not isEmote then return end

        -- ждём нужную долю анимации и рвём её предметом
        task.delay(track.Length * CONFIG.CancelRatio, fireGlitch)
    end)
end

-- хук на персонажа (включая респавн)
local function onCharacter(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if hum then
        baseSpeed = hum.WalkSpeed
        watchAnimations(hum)
    end
end

if player.Character then onCharacter(player.Character) end
player.CharacterAdded:Connect(onCharacter)

-- ручной запуск / вкл-выкл
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == CONFIG.ToggleKey then
        enabled = not enabled
    end
end)

-- если эмоцию по имени не поймало (кастомные анимации) -  дергай вручную:
-- fireGlitch()
return "loaded"
