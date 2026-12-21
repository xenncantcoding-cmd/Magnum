-- XennSafeMode (merged & fixed)
-- Logo: 78910584605426

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 8)
if not playerGui then return end

local old = playerGui:FindFirstChild("SyntaxisGui")
if old then old:Destroy() end

local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

local gui = Instance.new("ScreenGui")
gui.Name = "SyntaxisGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 16, 0.4, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.Image = "rbxassetid://78910584605426"
floatBtn.ScaleType = Enum.ScaleType.Fit
floatBtn.ZIndex = 10
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 320, 0, 160)
panel.Position = UDim2.new(0.5, -160, 0.5, -80)
panel.BackgroundColor3 = Color3.fromRGB(10, 10, 28)
panel.Visible = false
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(16, 12, 40)
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "XennSafeMode"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 20, 40)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 150)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local promptBtn = Instance.new("TextButton")
promptBtn.Size = UDim2.new(1, -16, 0, 36)
promptBtn.Position = UDim2.new(0, 8, 0, 40)
promptBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
promptBtn.Text = "Instant prompts: Off"
promptBtn.TextColor3 = Color3.new(1, 1, 1)
promptBtn.Parent = panel
Instance.new("UICorner", promptBtn).CornerRadius = UDim.new(0, 6)

local invBtn = Instance.new("TextButton")
invBtn.Size = UDim2.new(1, -16, 0, 36)
invBtn.Position = UDim2.new(0, 8, 0, 84)
invBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
invBtn.Text = "Inventory values: Off"
invBtn.TextColor3 = Color3.new(1, 1, 1)
invBtn.Parent = panel
Instance.new("UICorner", invBtn).CornerRadius = UDim.new(0, 6)

local promptOn = false
local invOn = false
local panelOpen = false
local debugErrors = false -- set to true to warn on refreshInv() errors
local originalHold = setmetatable({}, { __mode = "k" })

-- Drag with click threshold (supports both Mouse and Touch)
local function makeDraggable(handle, target, onClick)
	local dragging, moved, dragStart, startPos, dragType
	track(handle.InputBegan:Connect(function(input)
		if dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragType = input.UserInputType
			dragStart = input.Position
			startPos = target.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		local valid = (dragType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
			or (dragType == Enum.UserInputType.Touch and input.UserInputType == Enum.UserInputType.Touch)
		if valid then
			local delta = input.Position - dragStart
			if delta.Magnitude > 5 then moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == dragType then
			dragging = false
			dragType = nil
			if not moved and onClick then onClick() end
		end
	end))
end

makeDraggable(floatBtn, floatBtn, function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
end)
makeDraggable(header, panel)

closeBtn.MouseButton1Click:Connect(function()
	panelOpen = false
	panel.Visible = false
end)

-- Instant prompts (caches on enable, clears cached entry on restore)
local function applyPrompts()
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				if promptOn then
					if originalHold[v] == nil then
						originalHold[v] = v.HoldDuration
					end
					v.HoldDuration = 0
				elseif originalHold[v] ~= nil then
					v.HoldDuration = originalHold[v]
					originalHold[v] = nil
				end
			end)
		end
	end
end

track(workspace.DescendantAdded:Connect(function(v)
	if not gui.Parent then return end
	if promptOn and v:IsA("ProximityPrompt") then
		pcall(function()
			if originalHold[v] == nil then
				originalHold[v] = v.HoldDuration
			end
			v.HoldDuration = 0
		end)
	end
end))

promptBtn.MouseButton1Click:Connect(function()
	promptOn = not promptOn
	promptBtn.Text = "Instant prompts: " .. (promptOn and "On" or "Off")
	promptBtn.BackgroundColor3 = promptOn and Color3.fromRGB(255, 60, 140) or Color3.fromRGB(30, 30, 50)
	applyPrompts()
end)

-- Inventory values
local function fmt(n)
	if n >= 1e9 then return string.format("%.1fB/s", n / 1e9)
	elseif n >= 1e6 then return string.format("%.1fM/s", n / 1e6)
	elseif n >= 1e3 then return string.format("%.1fK/s", n / 1e3)
	else return math.floor(n) .. "/s" end
end

local function readVal(tool)
	local keys = {"MoneyPerSecond", "MPS", "Income", "Value", "Rate", "CashPerSecond", "Earnings", "PerSecond"}
	for _, k in ipairs(keys) do
		local v = tool:GetAttribute(k)
		if type(v) == "number" and v > 0 then return v end
	end
	for _, c in ipairs(tool:GetChildren()) do
		if (c:IsA("NumberValue") or c:IsA("IntValue")) and c.Value > 0 then
			return c.Value
		end
	end
	return nil
end

local function collectTools()
	local list = {}
	local bp = player:FindFirstChild("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then table.insert(list, t) end
		end
	end
	local char = player.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") then table.insert(list, t) end
		end
	end
	return list
end

local function refreshInv()
	local ok, err = pcall(function()
		for _, o in ipairs(playerGui:GetDescendants()) do
			if o.Name == "SynInv" then o:Destroy() end
		end
		if not invOn then return end

		local labeled = {}
		for _, tool in ipairs(collectTools()) do
			local val = readVal(tool)
			if val then
				for _, img in ipairs(playerGui:GetDescendants()) do
					if not labeled[img] and (img:IsA("ImageLabel") or img:IsA("ImageButton")) and img.Image ~= "" then
						local nameMatch = false
						if tool.Name ~= "" then
							nameMatch = img.Name:lower():find(tool.Name:lower(), 1, true) ~= nil
						end
						if (tool.TextureId ~= "" and img.Image == tool.TextureId) or nameMatch then
							labeled[img] = true
							local lbl = Instance.new("TextLabel")
							lbl.Name = "SynInv"
							lbl.Size = UDim2.new(1, 0, 0, 14)
							lbl.Position = UDim2.new(0, 0, 1, -15)
							lbl.BackgroundTransparency = 1
							lbl.Text = fmt(val)
							lbl.TextColor3 = Color3.fromRGB(255, 90, 160)
							lbl.TextSize = 10
							lbl.Font = Enum.Font.GothamBold
							lbl.TextStrokeTransparency = 0.4
							lbl.ZIndex = img.ZIndex + 1
							lbl.Parent = img
						end
					end
				end
			end
		end
	end)
	if not ok and debugErrors then
		warn("[XennSafeMode] refreshInv error:", err)
	end
end

invBtn.MouseButton1Click:Connect(function()
	invOn = not invOn
	invBtn.Text = "Inventory values: " .. (invOn and "On" or "Off")
	invBtn.BackgroundColor3 = invOn and Color3.fromRGB(255, 60, 140) or Color3.fromRGB(30, 30, 50)
	refreshInv()
end)

gui.Destroying:Connect(function()
	for _, conn in ipairs(connections) do
		conn:Disconnect()
	end
	table.clear(connections)
	table.clear(originalHold)
end)

task.spawn(function()
	while gui.Parent do
		if invOn then refreshInv() end
		task.wait(2)
	end
end)

print("XennSafeMode fixed loaded")
