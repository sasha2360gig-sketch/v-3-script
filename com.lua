local player = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local character
local root
local enabled = false
local axisModel
-- GUI
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Size = UDim2.new(0,120,0,40)
button.Position = UDim2.new(0,10,0,10)
button.Text = "COM OFF"
button.BackgroundColor3 = Color3.fromRGB(40,40,40)
button.TextColor3 = Color3.new(1,1,1)
button.Parent = gui
local function updateCharacter(char)
character = char
root = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")
humanoid.Died:Connect(function()
enabled = false
button.Text = "COM OFF"
if axisModel then
axisModel:Destroy()
axisModel = nil
end
end)
end
player.CharacterAdded:Connect(updateCharacter)
if player.Character then
updateCharacter(player.Character)
end
local function createAxis()
axisModel = Instance.new("Model")
axisModel.Parent = workspace
local function makePart(size, color)
local p = Instance.new("Part")
p.Size = size
p.Color = color
p.Material = Enum.Material.Neon
p.Anchored = true
p.CanCollide = false
p.Parent = axisModel
return p
end
local x = makePart(Vector3.new(3,0.3,0.3),Color3.fromRGB(255,0,0))
local y = makePart(Vector3.new(0.3,3,0.3),Color3.fromRGB(0,255,0))
local z = makePart(Vector3.new(0.3,0.3,3),Color3.fromRGB(0,0,255))
RunService.RenderStepped:Connect(function()
if enabled and root then
local pos = root.AssemblyCenterOfMass
local rot = root.CFrame - root.Position
local cf = CFrame.new(pos) * rot
x.CFrame = cf
y.CFrame = cf
z.CFrame = cf
end
end)
end
button.MouseButton1Click:Connect(function()
enabled = not enabled
if enabled then
button.Text = "ON"
if not axisModel then
createAxis()
end
else
button.Text = "COM OFF"
if axisModel then
axisModel:Destroy()
axisModel = nil
end
end
end)gui.ResetOnSpawn
