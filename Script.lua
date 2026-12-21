-- Syntaxis / XennSafeMode (Delta)
-- Logo: 78910584605426
-- Float button starts above Shop

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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

-- Floating logo ABOVE Shop (upper left)
local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 18, 0, 70)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.BackgroundTransparency = 0.1
floatBtn.Image = "rbxassetid://78910584605426"
floatBtn.ScaleType = Enum.ScaleType.Fit
floatBtn.ZIndex = 20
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

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -16, 1, -60)
content.Position = UDim2.new(0, 8, 0, 52)
content.BackgroundTransparency = 1
content.Parent = panel

-- FPS / ping display
local statsFrame = Instance.new("Frame")
statsFrame.Size = UDim2.new(1, 0, 0, 52)
statsFrame.BackgroundColor3 = Color3.fromRGB(18, 16, 40)
statsFrame.Parent = content
Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 8)

local statsTitle = Instance.new("TextLabel")
statsTitle.Size = UDim2.new(0.7, 0, 0, 20)
statsTitle.Position = UDim2.new(0, 12, 0, 6)
statsTitle.BackgroundTransparency = 1
statsTitle.Text = "Show FPS and ping"
statsTitle.TextColor3 = Color3.new(1,1,1)
statsTitle.TextSize = 14
statsTitle.Font = Enum.Font.GothamBold
statsTitle.TextXAlignment = Enum.TextXAlignment.Left
statsTitle.Parent = statsFrame

local statsDesc = Instance.new("TextLabel")
statsDesc.Size = UDim2.new(0.7, 0, 0, 16)
statsDesc.Position = UDim2.new(0, 12, 0, 26)
statsDesc.BackgroundTransparency = 1
statsDesc.Text = "Overlay in top-right"
statsDesc.TextColor3 = Color3.fromRGB(160, 160, 180)
statsDesc.TextSize = 11
statsDesc.Font = Enum.Font.Gotham
statsDesc.TextXAlignment = Enum.TextXAlignment.Left
statsDesc.Parent = statsFrame

local statsToggle = Instance.new("TextButton")
statsToggle.Size = UDim2.new(0, 44, 0, 24)
statsToggle.Position = UDim2.new(1, -56, 0, 14)
statsToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
statsToggle.Text = ""
statsToggle.Parent = statsFrame
Instance.new("UICorner", statsToggle).CornerRadius = UDim.new(1, 0)

local statsKnob = Instance.new("Frame")
statsKnob.Size = UDim2.new(0, 18, 0, 18)
statsKnob.Position = UDim2.new(0, 3, 0, 3)
statsKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
statsKnob.Parent = statsToggle
Instance.new("UICorner", statsKnob).CornerRadius = UDim.new(1, 0)

-- Instant prompts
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

local panelOpen = false
local statsEnabled = false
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

local function makeDraggable(obj, dragHandle, onTap)
	local handle = dragHandle or obj
	local activeInput = nil
	local dragStart = nil
	local startPos = nil
	local moved = false

	handle.InputBegan:Connect(function(input)
		if activeInput then return end
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			activeInput = input
			dragStart = input.Position
			startPos = obj.Position
			moved = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == activeInput and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeInput then
			local wasTap = not moved
			activeInput = nil
			dragStart = nil
			startPos = nil
			moved = false
			if wasTap and onTap then
				onTap()
			end
		end
	end)
end

makeDraggable(floatBtn, floatBtn, function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
end)
makeDraggable(panel, header)

closeBtn.MouseButton1Click:Connect(function()
	panelOpen = false
	panel.Visible = false
end)

-- FPS / ms overlay
local statsLabel
local fpsConn

local function setStats(on)
	if fpsConn then fpsConn:Disconnect() fpsConn = nil end
	if statsLabel then statsLabel:Destroy() statsLabel = nil end
	if not on then return end

	statsLabel = Instance.new("TextLabel")
	statsLabel.Name = "FPSMS"
	statsLabel.Size = UDim2.new(0, 120, 0, 36)
	statsLabel.Position = UDim2.new(1, -130, 0, 8)
	statsLabel.BackgroundTransparency = 0.4
	statsLabel.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
	statsLabel.TextColor3 = Color3.fromRGB(180, 255, 180)
	statsLabel.TextSize = 14
	statsLabel.Font = Enum.Font.GothamBold
	statsLabel.Text = "FPS: --\nms: --"
	statsLabel.TextXAlignment = Enum.TextXAlignment.Center
	statsLabel.Parent = gui
	Instance.new("UICorner", statsLabel).CornerRadius = UDim.new(0, 6)

	local last = tick()
	local frames = 0
	fpsConn = RunService.RenderStepped:Connect(function(dt)
		frames = frames + 1
		local now = tick()
		if now - last >= 0.5 then
			local fps = math.floor(frames / (now - last) + 0.5)
			local ms = math.floor(dt * 1000 + 0.5)
			statsLabel.Text = "FPS: " .. fps .. "\nms: " .. ms
			frames = 0
			last = now
		end
	end)
end

statsToggle.MouseButton1Click:Connect(function()
	statsEnabled = not statsEnabled
	setToggle(statsToggle, statsKnob, statsEnabled)
	setStats(statsEnabled)
end)

-- Instant prompts
local function applyPrompts()
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				if v:GetAttribute("OrigHold") == nil then
					v:SetAttribute("OrigHold", v.HoldDuration)
				end
				v.HoldDuration = promptEnabled and 0 or v:GetAttribute("OrigHold")
			end)
		end
	end
end

workspace.DescendantAdded:Connect(function(v)
	if promptEnabled and v:IsA("ProximityPrompt") then
		pcall(function()
			if v:GetAttribute("OrigHold") == nil then
				v:SetAttribute("OrigHold", v.HoldDuration)
			end
			v.HoldDuration = 0
		end)
	end
end)

promptToggle.MouseButton1Click:Connect(function()
	promptEnabled = not promptEnabled
	setToggle(promptToggle, promptKnob, promptEnabled)
	applyPrompts()
end)

print("XennSafeMode loaded - button above Shop")
