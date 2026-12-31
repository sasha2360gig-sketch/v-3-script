local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- Переменные COM Visualizer
local character
local root
local comEnabled = false
local axisModel
local renderConnection

-- Переменные Ghost Glitch
local currentOffset = CFrame.new(0, 0, 0)
local activeGhost, activeWeld = nil, nil
local cachedRoot, cachedTorso = nil, nil

-- Создание GUI для COM
local gui = Instance.new("ScreenGui")
gui.Name = "COMVisualizer"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 120, 0, 40)
button.Position = UDim2.new(0, 10, 0, 10)
button.Text = "COM OFF"
button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
button.TextColor3 = Color3.new(1, 1, 1)
button.Parent = gui

-- Функции COM Visualizer
local function clearAxis()
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if axisModel then
		axisModel:Destroy()
		axisModel = nil
	end
end

local function createAxis()
	clearAxis()

	axisModel = Instance.new("Model")
	axisModel.Name = "COM_Axis"
	axisModel.Parent = workspace

	local function makePart(size, color)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = axisModel
		return p
	end

	local x = makePart(Vector3.new(3, 0.3, 0.3), Color3.fromRGB(255, 0, 0))
	local y = makePart(Vector3.new(0.3, 3, 0.3), Color3.fromRGB(0, 255, 0))
	local z = makePart(Vector3.new(0.3, 0.3, 3), Color3.fromRGB(0, 0, 255))

	renderConnection = RunService.RenderStepped:Connect(function()
		if comEnabled and root and root.Parent then
			local pos = root.AssemblyCenterOfMass
			local cf = CFrame.new(pos) * root.CFrame.Rotation
			x.CFrame = cf
			y.CFrame = cf
			z.CFrame = cf
		end
	end)
end

-- Функции Ghost Glitch
local function calculateHeight()
	local char = player.Character
	if not char then return 5 end
	local r = char:FindFirstChild("HumanoidRootPart")
	local foot = char:FindFirstChild("LeftFoot") or char:FindFirstChild("LeftLeg")

	if r and foot then
		return math.abs(r.Position.Y - foot.Position.Y)
	end
	return 5
end

local function deployGhostGlitch()
	local char = player.Character
	if not char then return end

	cachedRoot = char:FindFirstChild("HumanoidRootPart")
	cachedTorso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")

	if not cachedTorso or not cachedRoot then return end

	local rawCF = cachedRoot.CFrame:ToObjectSpace(cachedTorso.CFrame)
	local height = calculateHeight()
	local multiplier = 30

	if height < 4 or height > 6 then
		multiplier = 24 * (height / 3)
	end

	local newPos = rawCF.Position * multiplier
	currentOffset = CFrame.new(newPos) * rawCF.Rotation

	local oldGhost = char:FindFirstChild("Skibidi_Ghost_Active")
	if oldGhost then oldGhost:Destroy() end

	local newGhost = Instance.new("Part")
	newGhost.Name = "Skibidi_Ghost_Active"
	newGhost.Size = Vector3.new(1, 1, 1)
	newGhost.CFrame = cachedTorso.CFrame
	newGhost.Transparency = 1
	newGhost.CanCollide = false
	newGhost.CanQuery = false
	newGhost.CanTouch = false
	newGhost.Parent = char

	activeWeld = Instance.new("Weld")
	activeWeld.Part0 = cachedTorso
	activeWeld.Part1 = newGhost
	activeWeld.C0 = currentOffset
	activeWeld.Parent = newGhost

	activeGhost = newGhost
end

-- Единая инициализация персонажа
local function setupCharacter(char)
	if not char then return end

	character = char
	root = char:WaitForChild("HumanoidRootPart")
	local humanoid = char:WaitForChild("Humanoid")

	humanoid.Died:Connect(function()
		-- Сброс COM
		comEnabled = false
		button.Text = "COM OFF"
		clearAxis()

		-- Сброс Ghost
		activeGhost = nil
		activeWeld = nil
		cachedRoot = nil
		cachedTorso = nil
	end)

	task.defer(deployGhostGlitch)

	char.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			deployGhostGlitch()
		end
	end)

	char.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			deployGhostGlitch()
		end
	end)
end

player.CharacterAdded:Connect(setupCharacter)
if player.Character then
	setupCharacter(player.Character)
end

-- Управление кнопкой COM
button.MouseButton1Click:Connect(function()
	comEnabled = not comEnabled
	if comEnabled then
		button.Text = "COM ON"
		createAxis()
	else
		button.Text = "COM OFF"
		clearAxis()
	end
end)

-- Поддержание Ghost Glitch
RunService.Heartbeat:Connect(function()
	if activeWeld then
		activeWeld.C0 = currentOffset
	else
		if player.Character and (not activeGhost or activeGhost.Parent ~= player.Character) then
			deployGhostGlitch()
		end
	end
end)
