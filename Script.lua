-- Syntaxis (Delta) - Instant Prompt + Egg MPS
-- Logo asset: 78910584605426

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

-- Logo
local logo = Instance.new("ImageButton")
logo.Size = UDim2.new(0, 48, 0, 48)
logo.Position = UDim2.new(1, -70, 0.35, 0)
logo.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
logo.BackgroundTransparency = 0.2
logo.Image = "rbxassetid://78910584605426"
logo.ScaleType = Enum.ScaleType.Fit
logo.Active = true
logo.AutoButtonColor = false
logo.Parent = gui

local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(1, 0)
logoCorner.Parent = logo

-- Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 170, 0, 90)
panel.Position = UDim2.new(1, -250, 0.35, 0)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
panel.BackgroundTransparency = 0.1
panel.Visible = false
panel.Active = true
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 8)
panelCorner.Parent = panel

-- Instant Prompt button
local promptBtn = Instance.new("TextButton")
promptBtn.Size = UDim2.new(1, -12, 0, 28)
promptBtn.Position = UDim2.new(0, 6, 0, 8)
promptBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
promptBtn.Text = "Instant Prompt: Off"
promptBtn.TextColor3 = Color3.new(1, 1, 1)
promptBtn.TextSize = 12
promptBtn.Font = Enum.Font.Gotham
promptBtn.Parent = panel

local promptCorner = Instance.new("UICorner")
promptCorner.CornerRadius = UDim.new(0, 6)
promptCorner.Parent = promptBtn

-- Egg MPS button
local mpsBtn = Instance.new("TextButton")
mpsBtn.Size = UDim2.new(1, -12, 0, 28)
mpsBtn.Position = UDim2.new(0, 6, 0, 44)
mpsBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
mpsBtn.Text = "Egg MPS: Off"
mpsBtn.TextColor3 = Color3.new(1, 1, 1)
mpsBtn.TextSize = 12
mpsBtn.Font = Enum.Font.Gotham
mpsBtn.Parent = panel

local mpsCorner = Instance.new("UICorner")
mpsCorner.CornerRadius = UDim.new(0, 6)
mpsCorner.Parent = mpsBtn

local instantEnabled = false
local mpsEnabled = false
local open = false

-- Drag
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

-- Instant Prompt
local function applyPrompts()
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				v.HoldDuration = instantEnabled and 0 or 0.5
			end)
		end
	end
end

workspace.DescendantAdded:Connect(function(v)
	if instantEnabled and v:IsA("ProximityPrompt") then
		pcall(function()
			v.HoldDuration = 0
		end)
	end
end)

promptBtn.MouseButton1Click:Connect(function()
	instantEnabled = not instantEnabled
	promptBtn.Text = "Instant Prompt: " .. (instantEnabled and "On" or "Off")
	promptBtn.BackgroundColor3 = instantEnabled and Color3.fromRGB(40, 100, 40) or Color3.fromRGB(50, 50, 50)
	applyPrompts()
end)

-- Egg MPS overlay
local function formatNumber(n)
	if not n then return "" end
	if n >= 1e12 then return string.format("%.1fT/s", n / 1e12)
	elseif n >= 1e9 then return string.format("%.1fB/s", n / 1e9)
	elseif n >= 1e6 then return string.format("%.1fM/s", n / 1e6)
	elseif n >= 1e3 then return string.format("%.1fK/s", n / 1e3)
	else return tostring(math.floor(n)) .. "/s" end
end

local function getMPS(tool)
	if not tool then return nil end
	local attrs = {"MoneyPerSecond", "MPS", "Income", "CashPerSecond", "Earnings", "PerSecond", "Value"}
	for _, name in ipairs(attrs) do
		local val = tool:GetAttribute(name)
		if type(val) == "number" then return val end
	end
	for _, child in ipairs(tool:GetChildren()) do
		if child:IsA("NumberValue") or child:IsA("IntValue") then
			local n = child.Name:lower()
			if n:find("mps") or n:find("income") or n:find("money") or n:find("cash") or n:find("value") or n:find("earn") then
				return child.Value
			end
		end
	end
	return nil
end

local function updateHotbarMPS()
	if not mpsEnabled then
		-- clean old labels
		for _, label in pairs(playerGui:GetDescendants()) do
			if label.Name == "SyntaxisMPS" then
				label:Destroy()
			end
		end
		return
	end

	local backpack = player:FindFirstChild("Backpack")
	if not backpack then return end

	for _, tool in pairs(backpack:GetChildren()) do
		if tool:IsA("Tool") then
			local mps = getMPS(tool)
			if mps then
				-- try to find matching hotbar slot (common structure)
				for _, guiObj in pairs(playerGui:GetDescendants()) do
					if guiObj:IsA("ImageLabel") or guiObj:IsA("ImageButton") then
						if guiObj.Image == tool.TextureId or (guiObj:FindFirstChild("ToolName") and guiObj.ToolName.Value == tool.Name) then
							local existing = guiObj:FindFirstChild("SyntaxisMPS")
							if not existing then
								existing = Instance.new("TextLabel")
								existing.Name = "SyntaxisMPS"
								existing.Size = UDim2.new(1, 0, 0, 14)
								existing.Position = UDim2.new(0, 0, 1, -16)
								existing.BackgroundTransparency = 1
								existing.TextColor3 = Color3.fromRGB(100, 255, 100)
								existing.TextSize = 10
								existing.Font = Enum.Font.GothamBold
								existing.TextStrokeTransparency = 0.5
								existing.Parent = guiObj
							end
							existing.Text = formatNumber(mps)
						end
					end
				end
			end
		end
	end
end

mpsBtn.MouseButton1Click:Connect(function()
	mpsEnabled = not mpsEnabled
	mpsBtn.Text = "Egg MPS: " .. (mpsEnabled and "On" or "Off")
	mpsBtn.BackgroundColor3 = mpsEnabled and Color3.fromRGB(40, 100, 40) or Color3.fromRGB(50, 50, 50)
	updateHotbarMPS()
end)

-- Light update loop only when enabled
task.spawn(function()
	while true do
		if mpsEnabled then
			updateHotbarMPS()
		end
		task.wait(1.5)
	end
end)

print("Syntaxis loaded - Instant Prompt + Egg MPS")
