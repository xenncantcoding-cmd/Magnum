-- Syntaxis / XennSafeMode style (Delta)
-- Logo asset: 78910584605426
-- Colors matched to your X logo (navy + magenta/red)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui", 5)
if not playerGui then return end

local old = playerGui:FindFirstChild("SyntaxisGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SyntaxisGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Floating round X button
local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 20, 0.4, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.BackgroundTransparency = 0.1
floatBtn.Image = "rbxassetid://78910584605426"
floatBtn.ScaleType = Enum.ScaleType.Fit
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(255, 50, 150)
floatStroke.Thickness = 1.5
floatStroke.Parent = floatBtn

-- Main panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 420, 0, 280)
panel.Position = UDim2.new(0.5, -210, 0.5, -140)
panel.BackgroundColor3 = Color3.fromRGB(10, 10, 28)
panel.BackgroundTransparency = 0.05
panel.Visible = false
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(180, 40, 120)
panelStroke.Thickness = 1.2
panelStroke.Transparency = 0.4
panelStroke.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(16, 12, 40)
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local headerLogo = Instance.new("ImageLabel")
headerLogo.Size = UDim2.new(0, 28, 0, 28)
headerLogo.Position = UDim2.new(0, 12, 0, 10)
headerLogo.BackgroundTransparency = 1
headerLogo.Image = "rbxassetid://78910584605426"
headerLogo.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 200, 0, 20)
title.Position = UDim2.new(0, 48, 0, 6)
title.BackgroundTransparency = 1
title.Text = "XennSafeMode"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 200, 0, 14)
subtitle.Position = UDim2.new(0, 48, 0, 26)
subtitle.BackgroundTransparency = 1
subtitle.Text = "made by X Team"
subtitle.TextColor3 = Color3.fromRGB(180, 180, 200)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 20, 40)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 150)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Content area
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -16, 1, -60)
content.Position = UDim2.new(0, 8, 0, 52)
content.BackgroundTransparency = 1
content.Parent = panel

-- Inventory values toggle
local invFrame = Instance.new("Frame")
invFrame.Size = UDim2.new(1, 0, 0, 52)
invFrame.BackgroundColor3 = Color3.fromRGB(18, 16, 40)
invFrame.Parent = content
Instance.new("UICorner", invFrame).CornerRadius = UDim.new(0, 8)

local invTitle = Instance.new("TextLabel")
invTitle.Size = UDim2.new(0.7, 0, 0, 20)
invTitle.Position = UDim2.new(0, 12, 0, 6)
invTitle.BackgroundTransparency = 1
invTitle.Text = "Inventory values"
invTitle.TextColor3 = Color3.new(1,1,1)
invTitle.TextSize = 14
invTitle.Font = Enum.Font.GothamBold
invTitle.TextXAlignment = Enum.TextXAlignment.Left
invTitle.Parent = invFrame

local invDesc = Instance.new("TextLabel")
invDesc.Size = UDim2.new(0.7, 0, 0, 16)
invDesc.Position = UDim2.new(0, 12, 0, 26)
invDesc.BackgroundTransparency = 1
invDesc.Text = "Show pet and egg values"
invDesc.TextColor3 = Color3.fromRGB(160, 160, 180)
invDesc.TextSize = 11
invDesc.Font = Enum.Font.Gotham
invDesc.TextXAlignment = Enum.TextXAlignment.Left
invDesc.Parent = invFrame

local invToggle = Instance.new("TextButton")
invToggle.Size = UDim2.new(0, 44, 0, 24)
invToggle.Position = UDim2.new(1, -56, 0, 14)
invToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
invToggle.Text = ""
invToggle.Parent = invFrame
Instance.new("UICorner", invToggle).CornerRadius = UDim.new(1, 0)

local invKnob = Instance.new("Frame")
invKnob.Size = UDim2.new(0, 18, 0, 18)
invKnob.Position = UDim2.new(0, 3, 0, 3)
invKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
invKnob.Parent = invToggle
Instance.new("UICorner", invKnob).CornerRadius = UDim.new(1, 0)

-- Instant prompts toggle
local promptFrame = Instance.new("Frame")
promptFrame.Size = UDim2.new(1, 0, 0, 52)
promptFrame.Position = UDim2.new(0, 0, 0, 60)
promptFrame.BackgroundColor3 = Color3.fromRGB(18, 16, 40)
promptFrame.Parent = content
Instance.new("UICorner", promptFrame).CornerRadius = UDim.new(0, 8)

local promptTitle = Instance.new("TextLabel")
promptTitle.Size = UDim2.new(0.7, 0, 0, 20)
promptTitle.Position = UDim2.new(0, 12, 0, 6)
promptTitle.BackgroundTransparency = 1
promptTitle.Text = "Instant prompts"
promptTitle.TextColor3 = Color3.new(1,1,1)
promptTitle.TextSize = 14
promptTitle.Font = Enum.Font.GothamBold
promptTitle.TextXAlignment = Enum.TextXAlignment.Left
promptTitle.Parent = promptFrame

local promptDesc = Instance.new("TextLabel")
promptDesc.Size = UDim2.new(0.7, 0, 0, 16)
promptDesc.Position = UDim2.new(0, 12, 0, 26)
promptDesc.BackgroundTransparency = 1
promptDesc.Text = "Zero hold duration"
promptDesc.TextColor3 = Color3.fromRGB(160, 160, 180)
promptDesc.TextSize = 11
promptDesc.Font = Enum.Font.Gotham
promptDesc.TextXAlignment = Enum.TextXAlignment.Left
promptDesc.Parent = promptFrame

local promptToggle = Instance.new("TextButton")
promptToggle.Size = UDim2.new(0, 44, 0, 24)
promptToggle.Position = UDim2.new(1, -56, 0, 14)
promptToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
promptToggle.Text = ""
promptToggle.Parent = promptFrame
Instance.new("UICorner", promptToggle).CornerRadius = UDim.new(1, 0)

local promptKnob = Instance.new("Frame")
promptKnob.Size = UDim2.new(0, 18, 0, 18)
promptKnob.Position = UDim2.new(0, 3, 0, 3)
promptKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
promptKnob.Parent = promptToggle
Instance.new("UICorner", promptKnob).CornerRadius = UDim.new(1, 0)

-- State
local panelOpen = false
local invEnabled = false
local promptEnabled = false

local function setToggle(toggle, knob, state)
	if state then
		toggle.BackgroundColor3 = Color3.fromRGB(255, 60, 140)
		knob.Position = UDim2.new(0, 23, 0, 3)
		knob.BackgroundColor3 = Color3.new(1,1,1)
	else
		toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
		knob.Position = UDim2.new(0, 3, 0, 3)
		knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
	end
end

-- Drag for float button and panel
local function makeDraggable(obj)
	local dragging, dragStart, startPos
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = obj.Position
		end
	end)
	obj.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

makeDraggable(floatBtn)
makeDraggable(panel)

floatBtn.MouseButton1Click:Connect(function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
end)

closeBtn.MouseButton1Click:Connect(function()
	panelOpen = false
	panel.Visible = false
end)

-- Instant Prompt logic
local function applyPrompts()
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				v.HoldDuration = promptEnabled and 0 or 0.5
			end)
		end
	end
end

workspace.DescendantAdded:Connect(function(v)
	if promptEnabled and v:IsA("ProximityPrompt") then
		pcall(function() v.HoldDuration = 0 end)
	end
end)

promptToggle.MouseButton1Click:Connect(function()
	promptEnabled = not promptEnabled
	setToggle(promptToggle, promptKnob, promptEnabled)
	applyPrompts()
end)

-- Inventory values logic
local function formatNumber(n)
	if n >= 1e12 then return string.format("%.1fT/s", n/1e12)
	elseif n >= 1e9 then return string.format("%.1fB/s", n/1e9)
	elseif n >= 1e6 then return string.format("%.1fM/s", n/1e6)
	elseif n >= 1e3 then return string.format("%.1fK/s", n/1e3)
	else return math.floor(n).."/s" end
end

local function getValue(tool)
	local names = {"MoneyPerSecond","MPS","Income","CashPerSecond","Earnings","PerSecond","Value","Rate"}
	for _, n in ipairs(names) do
		local v = tool:GetAttribute(n)
		if type(v) == "number" and v > 0 then return v end
	end
	for _, c in ipairs(tool:GetChildren()) do
		if (c:IsA("NumberValue") or c:IsA("IntValue")) and c.Value > 0 then
			return c.Value
		end
	end
	return nil
end

local function clearLabels()
	for _, o in pairs(playerGui:GetDescendants()) do
		if o.Name == "SyntaxisInv" then o:Destroy() end
	end
end

local function updateInv()
	clearLabels()
	if not invEnabled then return end
	local backpack = player:FindFirstChild("Backpack")
	if not backpack then return end
	for _, tool in pairs(backpack:GetChildren()) do
		if tool:IsA("Tool") then
			local val = getValue(tool)
			if val then
				for _, img in pairs(playerGui:GetDescendants()) do
					if (img:IsA("ImageLabel") or img:IsA("ImageButton")) and img.Image \~= "" then
						if img.Image == tool.TextureId or img.Name:lower():find(tool.Name:lower()) then
							local label = Instance.new("TextLabel")
							label.Name = "SyntaxisInv"
							label.Size = UDim2.new(1, 0, 0, 14)
							label.Position = UDim2.new(0, 0, 1, -16)
							label.BackgroundTransparency = 1
							label.Text = formatNumber(val)
							label.TextColor3 = Color3.fromRGB(255, 80, 160)
							label.TextSize = 10
							label.Font = Enum.Font.GothamBold
							label.TextStrokeTransparency = 0.5
							label.ZIndex = 5
							label.Parent = img
						end
					end
				end
			end
		end
	end
end

invToggle.MouseButton1Click:Connect(function()
	invEnabled = not invEnabled
	setToggle(invToggle, invKnob, invEnabled)
	updateInv()
end)

task.spawn(function()
	while true do
		if invEnabled then updateInv() end
		task.wait(2)
	end
end)

print("XennSafeMode style loaded")
