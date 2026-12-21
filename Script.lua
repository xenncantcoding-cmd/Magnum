-- Syntaxis Instant Prompt (Delta) - Smaller Image Logo
-- Upload the PNG to Roblox as a Decal, then replace the asset ID below

local Players = game:GetService("Players")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 5)
if not playerGui then return end

local oldGui = playerGui:FindFirstChild("SyntaxisGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SyntaxisGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- Smaller round logo (ImageButton)
local logo = Instance.new("ImageButton")
logo.Size = UDim2.new(0, 48, 0, 48)
logo.Position = UDim2.new(1, -70, 0.35, 0)
logo.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
logo.BackgroundTransparency = 0.2
logo.Image = "rbxassetid://132710116155094" -- REPLACE with your uploaded Decal asset ID
logo.ScaleType = Enum.ScaleType.Fit
logo.Active = true
logo.AutoButtonColor = false
logo.Parent = gui

local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(1, 0)
logoCorner.Parent = logo

-- Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 160, 0, 55)
panel.Position = UDim2.new(1, -240, 0.35, 0)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
panel.BackgroundTransparency = 0.1
panel.Visible = false
panel.Active = true
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 8)
panelCorner.Parent = panel

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -12, 0, 32)
btn.Position = UDim2.new(0, 6, 0, 12)
btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
btn.Text = "Instant Prompt: Off"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.TextSize = 13
btn.Font = Enum.Font.Gotham
btn.Parent = panel

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = btn

local enabled = false
local open = false

local function drag(obj)
	local down = false
	local start
	local origin
	obj.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			down = true
			start = i.Position
			origin = obj.Position
		end
	end)
	obj.InputChanged:Connect(function(i)
		if down and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - start
			obj.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
	obj.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			down = false
		end
	end)
end

drag(logo)
drag(panel)

logo.MouseButton1Click:Connect(function()
	open = not open
	panel.Visible = open
end)

local function apply()
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				v.HoldDuration = enabled and 0 or 0.5
			end)
		end
	end
end

workspace.DescendantAdded:Connect(function(v)
	if enabled and v:IsA("ProximityPrompt") then
		pcall(function()
			v.HoldDuration = 0
		end)
	end
end)

btn.MouseButton1Click:Connect(function()
	enabled = not enabled
	btn.Text = "Instant Prompt: " .. (enabled and "On" or "Off")
	btn.BackgroundColor3 = enabled and Color3.fromRGB(40, 100, 40) or Color3.fromRGB(50, 50, 50)
	apply()
end)

print("Syntaxis Instant Prompt loaded")
