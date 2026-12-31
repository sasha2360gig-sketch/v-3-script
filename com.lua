local player = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")

local character
local root
local enabled = false
local axisModel
local renderConnection

-- GUI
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

local function updateCharacter(char)
	character = char
	root = char:WaitForChild("HumanoidRootPart")
	local humanoid = char:WaitForChild("Humanoid")
	
	humanoid.Died:Connect(function()
		enabled = false
		button.Text = "COM OFF"
		clearAxis()
	end)
end

player.CharacterAdded:Connect(updateCharacter)
if player.Character then
	updateCharacter(player.Character)
end

local function createAxis()
	clearAxis()
	
	axisModel = Instance.new("Model")
	axisModel.Name = "CenterOfMassAxis"
	axisModel.Parent = workspace

	local function makePart(size, color)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = axisModel
		return p
	end

	local x = makePart(Vector3.new(3, 0.3, 0.3), Color3.fromRGB(255, 0, 0))
	local y = makePart(Vector3.new(0.3, 3, 0.3), Color3.fromRGB(0, 255, 0))
	local z = makePart(Vector3.new(0.3, 0.3, 3), Color3.fromRGB(0, 0, 255))

	renderConnection = RunService.RenderStepped:Connect(function()
		if enabled and root and root.Parent then
			local pos = root.AssemblyCenterOfMass
			local cf = CFrame.new(pos) * root.CFrame.Rotation
			x.CFrame = cf
			y.CFrame = cf
			z.CFrame = cf
		end
	end)
end

button.MouseButton1Click:Connect(function()
	enabled = not enabled
	if enabled then
		button.Text = "COM ON"
		createAxis()
	else
		button.Text = "COM OFF"
		clearAxis()
	end
end)
