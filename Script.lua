-- XennSafeMode DEBUG build
-- Watch Delta console for [DEBUG] lines

local Players = game:GetService("Players")
print("[DEBUG] Script start")

local player = Players.LocalPlayer
if not player then
	warn("[DEBUG] LocalPlayer nil")
	return
end
print("[DEBUG] LocalPlayer OK")

local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 10)
if not playerGui then
	warn("[DEBUG] PlayerGui failed")
	return
end
print("[DEBUG] PlayerGui OK")

pcall(function()
	local old = playerGui:FindFirstChild("SyntaxisGui")
	if old then
		old:Destroy()
		print("[DEBUG] Old GUI destroyed")
	end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "SyntaxisGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui
print("[DEBUG] ScreenGui created")

local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 16, 0.42, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.Image = "rbxassetid://78910584605426"
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)
print("[DEBUG] Float button created")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 340, 0, 200)
panel.Position = UDim2.new(0.5, -170, 0.5, -100)
panel.BackgroundColor3 = Color3.fromRGB(10, 10, 28)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
print("[DEBUG] Panel created")

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.new(0, 10, 0, 6)
title.BackgroundTransparency = 1
title.Text = "XennSafeMode DEBUG"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.Parent = panel

local invRow = Instance.new("TextButton")
invRow.Size = UDim2.new(1, -16, 0, 36)
invRow.Position = UDim2.new(0, 8, 0, 40)
invRow.BackgroundColor3 = Color3.fromRGB(20, 18, 45)
invRow.Text = "Inventory values: Off"
invRow.TextColor3 = Color3.new(1,1,1)
invRow.Parent = panel
Instance.new("UICorner", invRow).CornerRadius = UDim.new(0, 6)

local promptRow = Instance.new("TextButton")
promptRow.Size = UDim2.new(1, -16, 0, 36)
promptRow.Position = UDim2.new(0, 8, 0, 84)
promptRow.BackgroundColor3 = Color3.fromRGB(20, 18, 45)
promptRow.Text = "Instant prompts: Off"
promptRow.TextColor3 = Color3.new(1,1,1)
promptRow.Parent = panel
Instance.new("UICorner", promptRow).CornerRadius = UDim.new(0, 6)

local invOn = false
local promptOn = false
local panelOpen = false

local function drag(obj)
	local on, start, origin
	obj.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			on = true
			start = i.Position
			origin = obj.Position
		end
	end)
	obj.InputChanged:Connect(function(i)
		if on and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - start
			obj.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
	obj.InputEnded:Connect(function() on = false end)
end
drag(floatBtn)
drag(panel)

floatBtn.MouseButton1Click:Connect(function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
	print("[DEBUG] Panel toggled:", panelOpen)
end)

local function setPrompts()
	local count = 0
	local ok, err = pcall(function()
		for _, v in pairs(workspace:GetDescendants()) do
			if v:IsA("ProximityPrompt") then
				v.HoldDuration = promptOn and 0 or 0.5
				count += 1
			end
		end
	end)
	if ok then
		print("[DEBUG] Prompts updated:", count)
	else
		warn("[DEBUG] setPrompts error:", err)
	end
end

promptRow.MouseButton1Click:Connect(function()
	promptOn = not promptOn
	promptRow.Text = "Instant prompts: " .. (promptOn and "On" or "Off")
	promptRow.BackgroundColor3 = promptOn and Color3.fromRGB(255, 60, 140) or Color3.fromRGB(20, 18, 45)
	print("[DEBUG] Instant prompts:", promptOn)
	setPrompts()
end)

local function refreshInv()
	print("[DEBUG] refreshInv called, invOn =", invOn)
	local ok, err = pcall(function()
		local cleared = 0
		for _, o in pairs(playerGui:GetDescendants()) do
			if o.Name == "SynInv" then
				o:Destroy()
				cleared += 1
			end
		end
		print("[DEBUG] Cleared labels:", cleared)

		if not invOn then return end

		local bp = player:FindFirstChild("Backpack")
		if not bp then
			print("[DEBUG] No Backpack")
			return
		end

		local tools = 0
		local matched = 0
		for _, tool in pairs(bp:GetChildren()) do
			if tool:IsA("Tool") then
				tools += 1
				local val
				-- try attributes
				for _, k in ipairs({"MoneyPerSecond","MPS","Income","Value","Rate"}) do
					local v = tool:GetAttribute(k)
					if type(v) == "number" and v > 0 then
						val = v
						break
					end
				end
				-- try children
				if not val then
					for _, c in ipairs(tool:GetChildren()) do
						if (c:IsA("NumberValue") or c:IsA("IntValue")) and c.Value > 0 then
							val = c.Value
							break
						end
					end
				end

				if val then
					print("[DEBUG] Tool", tool.Name, "value", val)
					for _, img in pairs(playerGui:GetDescendants()) do
						if (img:IsA("ImageLabel") or img:IsA("ImageButton")) and img.Image \~= "" then
							if img.Image == tool.TextureId or img.Name:lower():find(tool.Name:lower()) then
								local lbl = Instance.new("TextLabel")
								lbl.Name = "SynInv"
								lbl.Size = UDim2.new(1,0,0,14)
								lbl.Position = UDim2.new(0,0,1,-15)
								lbl.BackgroundTransparency = 1
								lbl.Text = tostring(math.floor(val)) .. "/s"
								lbl.TextColor3 = Color3.fromRGB(255, 90, 160)
								lbl.TextSize = 10
								lbl.Font = Enum.Font.GothamBold
								lbl.Parent = img
								matched += 1
							end
						end
					end
				end
			end
		end
		print("[DEBUG] Tools scanned:", tools, "labels placed:", matched)
	end)
	if not ok then
		warn("[DEBUG] refreshInv crashed:", err)
	end
end

invRow.MouseButton1Click:Connect(function()
	invOn = not invOn
	invRow.Text = "Inventory values: " .. (invOn and "On" or "Off")
	invRow.BackgroundColor3 = invOn and Color3.fromRGB(255, 60, 140) or Color3.fromRGB(20, 18, 45)
	print("[DEBUG] Inventory values:", invOn)
	refreshInv()
end)

print("[DEBUG] Script fully loaded")
