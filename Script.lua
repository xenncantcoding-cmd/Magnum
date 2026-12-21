local Players = game:GetService("Players")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 5)
if not playerGui then return end

local old = playerGui:FindFirstChild("SyntaxisGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SyntaxisGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 16, 0.4, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.Image = "rbxassetid://78910584605426"
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 300, 0, 140)
panel.Position = UDim2.new(0.5, -150, 0.5, -70)
panel.BackgroundColor3 = Color3.fromRGB(10, 10, 28)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)

local promptBtn = Instance.new("TextButton")
promptBtn.Size = UDim2.new(1, -20, 0, 36)
promptBtn.Position = UDim2.new(0, 10, 0, 20)
promptBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
promptBtn.Text = "Instant Prompt: Off"
promptBtn.TextColor3 = Color3.new(1, 1, 1)
promptBtn.Parent = panel
Instance.new("UICorner", promptBtn).CornerRadius = UDim.new(0, 6)

local invBtn = Instance.new("TextButton")
invBtn.Size = UDim2.new(1, -20, 0, 36)
invBtn.Position = UDim2.new(0, 10, 0, 70)
invBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
invBtn.Text = "Inventory values: Off"
invBtn.TextColor3 = Color3.new(1, 1, 1)
invBtn.Parent = panel
Instance.new("UICorner", invBtn).CornerRadius = UDim.new(0, 6)

local promptOn = false
local invOn = false
local open = false

floatBtn.MouseButton1Click:Connect(function()
	open = not open
	panel.Visible = open
end)

local function applyPrompts()
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				v.HoldDuration = promptOn and 0 or 0.5
			end)
		end
	end
end

promptBtn.MouseButton1Click:Connect(function()
	promptOn = not promptOn
	promptBtn.Text = "Instant Prompt: " .. (promptOn and "On" or "Off")
	promptBtn.BackgroundColor3 = promptOn and Color3.fromRGB(255, 60, 140) or Color3.fromRGB(30, 30, 50)
	applyPrompts()
end)

invBtn.MouseButton1Click:Connect(function()
	invOn = not invOn
	invBtn.Text = "Inventory values: " .. (invOn and "On" or "Off")
	invBtn.BackgroundColor3 = invOn and Color3.fromRGB(255, 60, 140) or Color3.fromRGB(30, 30, 50)
end)

print("Syntaxis loaded clean")
