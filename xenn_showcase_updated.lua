-- Egg Showcase / XennSafeMode (Delta) - Venyx-style Egg Showcase (Native, No Clone)
-- Logo: 78910584605426

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui", 5)
if not playerGui then return end

local old = playerGui:FindFirstChild("Egg ShowcaseGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "Egg ShowcaseGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Floating logo ABOVE Shop (upper left)
floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 18, 0, 70)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.BackgroundTransparency = 0.1
floatBtn.Image = "rbxassetid://78910584605426"
floatBtn.ScaleType = Enum.ScaleType.Fit
floatBtn.ZIndex = 100
floatBtn.Active = true
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(255, 50, 150)
floatStroke.Thickness = 1.5
floatStroke.Parent = floatBtn

-- Main panel
panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 380, 0, 320)
panel.Position = UDim2.new(0.5, -190, 0.5, -160)
panel.BackgroundColor3 = Color3.fromRGB(18, 19, 23)
panel.BackgroundTransparency = 0.03
panel.Visible = false
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(60, 63, 72)
panelStroke.Thickness = 1.2
panelStroke.Parent = panel

-- Header
header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local headerLogo = Instance.new("ImageLabel")
headerLogo.Size = UDim2.new(0, 28, 0, 28)
headerLogo.Position = UDim2.new(0, 12, 0, 10)
headerLogo.BackgroundTransparency = 1
headerLogo.Image = "rbxassetid://78910584605426"
headerLogo.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 260, 0, 20)
title.Position = UDim2.new(0, 48, 0, 6)
title.BackgroundTransparency = 1
title.Text = "XennSafeMode"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 260, 0, 14)
subtitle.Position = UDim2.new(0, 48, 0, 26)
subtitle.BackgroundTransparency = 1
subtitle.Text = "made by X Team Developers"
subtitle.TextColor3 = Color3.fromRGB(165, 170, 182)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -38, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 28, 36)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 120, 160)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Content area
local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -16, 1, -60)
content.Position = UDim2.new(0, 8, 0, 54)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollingDirection = Enum.ScrollingDirection.Y
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.Parent = panel

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 8)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = content

contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	content.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 16)
end)

-- Utility toggles
local utilBar = Instance.new("Frame")
utilBar.LayoutOrder = 1
utilBar.Size = UDim2.new(1, 0, 0, 34)
utilBar.BackgroundTransparency = 1
utilBar.Parent = content

local function makeChipButton(parent, text, xPos, w)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, w, 0, 28)
	btn.Position = UDim2.new(0, xPos, 0, 3)
	btn.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
	btn.TextColor3 = Color3.fromRGB(220, 224, 235)
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamMedium
	btn.Text = text
	btn.AutoButtonColor = false
	btn.Parent = parent
	local corner = Instance.new("UICorner", btn)
	corner.CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", btn)
	st.Color = Color3.fromRGB(55, 58, 68)
	st.Thickness = 1
	-- subtle hover
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = Color3.fromRGB(38, 40, 50)
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
	end)
	return btn
end

-- Player, ESP and System tabs
playerBtn = makeChipButton(utilBar, "Player", 0, 70)
espBtn = makeChipButton(utilBar, "ESP", 78, 60)
systemBtn = makeChipButton(utilBar, "System", 146, 80)

-- Hidden container for player features (shown when Player selected)
local playerFeatures = Instance.new("Frame")
playerFeatures.Name = "PlayerFeatures"
playerFeatures.Size = UDim2.new(1, 0, 0, 160)
playerFeatures.Position = UDim2.new(0, 0, 0, 36)
playerFeatures.BackgroundTransparency = 1
playerFeatures.Visible = false
playerFeatures.Parent = utilBar

local espFeatures = Instance.new("Frame")
espFeatures.Name = "ESPFeatures"
espFeatures.Size = UDim2.new(1, 0, 0, 220)
espFeatures.Position = UDim2.new(0, 0, 0, 36)
espFeatures.BackgroundTransparency = 1
espFeatures.Visible = false
espFeatures.Parent = utilBar

local systemFeatures = Instance.new("Frame")
systemFeatures.Name = "SystemFeatures"
systemFeatures.Size = UDim2.new(1, 0, 0, 150)
systemFeatures.Position = UDim2.new(0, 0, 0, 36)
systemFeatures.BackgroundTransparency = 1
systemFeatures.Visible = false
systemFeatures.Parent = utilBar

-- ESP section (Field Eggs | Others)
espFeatures.Size = UDim2.new(1, 0, 0, 280)

local fieldTitle = Instance.new("TextLabel")
fieldTitle.Size = UDim2.new(0.48, 0, 0, 16)
fieldTitle.BackgroundTransparency = 1
fieldTitle.Text = "FIELD EGGS"
fieldTitle.TextColor3 = Color3.fromRGB(220, 224, 235)
fieldTitle.TextSize = 11
fieldTitle.Font = Enum.Font.GothamBold
fieldTitle.TextXAlignment = Enum.TextXAlignment.Left
fieldTitle.Parent = espFeatures

local otherTitle = Instance.new("TextLabel")
otherTitle.Size = UDim2.new(0.48, 0, 0, 16)
otherTitle.Position = UDim2.new(0.52, 0, 0, 0)
otherTitle.BackgroundTransparency = 1
otherTitle.Text = "OTHERS"
otherTitle.TextColor3 = Color3.fromRGB(220, 224, 235)
otherTitle.TextSize = 11
otherTitle.Font = Enum.Font.GothamBold
otherTitle.TextXAlignment = Enum.TextXAlignment.Left
otherTitle.Parent = espFeatures

local eggEspBtn = makeChipButton(espFeatures, "Egg ESP: OFF", 0, 140)
eggEspBtn.Position = UDim2.new(0, 0, 0, 22)
eggEspBtn.Size = UDim2.new(0.46, 0, 0, 26)

local showOptions = { "Icon", "Name", "Rarity", "Value", "Mutation", "Size", "Weight", "Area" }
local showIdx = 2
local showBtn = makeChipButton(espFeatures, "Show: Name", 0, 140)
showBtn.Position = UDim2.new(0, 0, 0, 54)
showBtn.Size = UDim2.new(0.46, 0, 0, 26)

local rarityOptions = { "Divine", "Eternal", "Secret", "Cosmic", "Mythic", "Legendary", "Epic", "Rare", "Uncommon", "Common", "All" }
local rarityIdx = 11
local rarityBtn = makeChipButton(espFeatures, "Rarity: All", 0, 140)
rarityBtn.Position = UDim2.new(0, 0, 0, 86)
rarityBtn.Size = UDim2.new(0.46, 0, 0, 26)

local mutOptions = { "None", "Silver", "Rainbow", "Golden", "All" }
local mutIdx = 5
local mutBtn = makeChipButton(espFeatures, "Mutation: All", 0, 140)
mutBtn.Position = UDim2.new(0, 0, 0, 118)
mutBtn.Size = UDim2.new(0.46, 0, 0, 26)

local fixedSizeBtn = makeChipButton(espFeatures, "Fixed Size: OFF", 0, 140)
fixedSizeBtn.Position = UDim2.new(0, 0, 0, 150)
fixedSizeBtn.Size = UDim2.new(0.46, 0, 0, 26)

local penEggBtn = makeChipButton(espFeatures, "Pen Egg: OFF", 0, 140)
penEggBtn.Position = UDim2.new(0.52, 0, 0, 22)
penEggBtn.Size = UDim2.new(0.46, 0, 0, 26)

local otherPensBtn = makeChipButton(espFeatures, "Other Pens: OFF", 0, 140)
otherPensBtn.Position = UDim2.new(0.52, 0, 0, 54)
otherPensBtn.Size = UDim2.new(0.46, 0, 0, 26)

local guardEspBtn = makeChipButton(espFeatures, "Guard ESP: OFF", 0, 140)
guardEspBtn.Position = UDim2.new(0.52, 0, 0, 86)
guardEspBtn.Size = UDim2.new(0.46, 0, 0, 26)

local hideSleepBtn = makeChipButton(espFeatures, "Hide Sleeping: OFF", 0, 140)
hideSleepBtn.Position = UDim2.new(0.52, 0, 0, 118)
hideSleepBtn.Size = UDim2.new(0.46, 0, 0, 26)

local playerEspBtn = makeChipButton(espFeatures, "Player ESP: OFF", 0, 140)
playerEspBtn.Position = UDim2.new(0.52, 0, 0, 150)
playerEspBtn.Size = UDim2.new(0.46, 0, 0, 26)

local invValBtn = makeChipButton(espFeatures, "Inv Values: OFF", 0, 140)
invValBtn.Position = UDim2.new(0.52, 0, 0, 182)
invValBtn.Size = UDim2.new(0.46, 0, 0, 26)

statsBtn = makeChipButton(playerFeatures, "FPS / Ping: OFF", 0, 110)
promptBtn = makeChipButton(playerFeatures, "Instant Prompts: OFF", 118, 130)
antiKnockBtn = makeChipButton(playerFeatures, "Anti Knock: OFF", 0, 120)
antiKnockBtn.Position = UDim2.new(0, 0, 0, 36)

-- Player / ESP / System tab logic
local activeTab = "none"
local function setTab(tab)
	activeTab = tab
	local showPlayer = (tab == "Player")
	local showEsp = (tab == "ESP")
	local showSystem = (tab == "System")
	playerFeatures.Visible = showPlayer
	espFeatures.Visible = showEsp
	systemFeatures.Visible = showSystem
	utilBar.Size = UDim2.new(1, 0, 0, (showPlayer or showEsp or showSystem) and 320 or 34)
	playerBtn.BackgroundColor3 = showPlayer and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(28, 30, 38)
	espBtn.BackgroundColor3 = showEsp and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(28, 30, 38)
	systemBtn.BackgroundColor3 = showSystem and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(28, 30, 38)
end

playerBtn.MouseButton1Click:Connect(function()
	setTab(activeTab == "Player" and "none" or "Player")
end)
espBtn.MouseButton1Click:Connect(function()
	setTab(activeTab == "ESP" and "none" or "ESP")
end)
systemBtn.MouseButton1Click:Connect(function()
	setTab(activeTab == "System" and "none" or "System")
end)

-- Server section
local serverTitle = Instance.new("TextLabel")
serverTitle.Size = UDim2.new(1, 0, 0, 16)
serverTitle.Position = UDim2.new(0, 0, 0, 0)
serverTitle.BackgroundTransparency = 1
serverTitle.Text = "Server"
serverTitle.TextColor3 = Color3.fromRGB(220, 224, 235)
serverTitle.TextSize = 12
serverTitle.Font = Enum.Font.GothamBold
serverTitle.TextXAlignment = Enum.TextXAlignment.Left
serverTitle.Parent = systemFeatures

local serverInfo = Instance.new("TextLabel")
serverInfo.Size = UDim2.new(1, 0, 0, 28)
serverInfo.Position = UDim2.new(0, 0, 0, 18)
serverInfo.BackgroundTransparency = 1
serverInfo.Text = "Players: --\nID: --"
serverInfo.TextColor3 = Color3.fromRGB(165, 170, 182)
serverInfo.TextSize = 11
serverInfo.Font = Enum.Font.Gotham
serverInfo.TextXAlignment = Enum.TextXAlignment.Left
serverInfo.Parent = systemFeatures

local hopCategories = { "Least", "Most", "Random" }
local hopIdx = 1
local hopCatBtn = makeChipButton(systemFeatures, "Category: Least", 0, 140)
hopCatBtn.Position = UDim2.new(0, 0, 0, 52)
hopCatBtn.Size = UDim2.new(0, 140, 0, 28)

local hopBtn = makeChipButton(systemFeatures, "Hop Server", 148, 110)
hopBtn.Position = UDim2.new(0, 148, 0, 52)
hopBtn.Size = UDim2.new(0, 110, 0, 28)

local rejoinBtn = makeChipButton(systemFeatures, "Rejoin", 0, 90)
rejoinBtn.Position = UDim2.new(0, 0, 0, 88)
rejoinBtn.Size = UDim2.new(0, 90, 0, 28)

-- Server info + hop logic
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local function updateServerInfo()
	local count = #Players:GetPlayers()
	local job = game.JobId
	if job == "" then job = "Local" end
	local shortId = string.sub(job, 1, 12)
	if #job > 12 then shortId = shortId .. "..." end
	serverInfo.Text = "Players: " .. tostring(count) .. "\nID: " .. shortId
end

updateServerInfo()
Players.PlayerAdded:Connect(updateServerInfo)
Players.PlayerRemoving:Connect(updateServerInfo)

hopCatBtn.MouseButton1Click:Connect(function()
	hopIdx = (hopIdx % #hopCategories) + 1
	hopCatBtn.Text = "Category: " .. hopCategories[hopIdx]
end)

local function hopServer()
	local placeId = game.PlaceId
	local cat = hopCategories[hopIdx]
	local sort = (cat == "Most") and "Desc" or "Asc"
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", placeId, sort)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or not body then return end
	local data = HttpService:JSONDecode(body)
	if not data or not data.data then return end
	local candidates = {}
	for _, s in ipairs(data.data) do
		if s.id ~= game.JobId and s.playing and s.playing < (s.maxPlayers or 50) then
			table.insert(candidates, s)
		end
	end
	if #candidates == 0 then return end
	local target
	if cat == "Random" then
		target = candidates[math.random(1, #candidates)]
	else
		target = candidates[1]
	end
	if target and target.id then
		TeleportService:TeleportToPlaceInstance(placeId, target.id, player)
	end
end

hopBtn.MouseButton1Click:Connect(function()
	hopServer()
end)

rejoinBtn.MouseButton1Click:Connect(function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)

-- Dragging
local function makeDraggable(obj, dragHandle, onTap)
	local handle = dragHandle or obj
	local activeInput, dragStart, startPos, moved = nil, nil, nil, false

	handle.InputBegan:Connect(function(input)
		if activeInput then return end
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			activeInput, dragStart, startPos, moved = input, input.Position, obj.Position, false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == activeInput and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then moved = true end
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeInput then
			local wasTap = not moved
			activeInput, dragStart, startPos, moved = nil, nil, nil, false
			if wasTap and onTap then onTap() end
		end
	end)
end

local panelOpen = false
floatBtn.MouseButton1Click:Connect(function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
end)
makeDraggable(floatBtn, floatBtn)
makeDraggable(panel, header)

closeBtn.MouseButton1Click:Connect(function()
	panelOpen = false
	panel.Visible = false
end)

-- FPS / Ping overlay (low frequency, no per-frame cost)
local statsEnabled = false
local statsLabel, statsThread
local function setStats(on)
	statsEnabled = on
	if statsThread then
		task.cancel(statsThread)
		statsThread = nil
	end
	if statsLabel then statsLabel:Destroy() statsLabel = nil end
	if not on then return end
	statsLabel = Instance.new("TextLabel")
	statsLabel.Size = UDim2.new(0, 120, 0, 36)
	statsLabel.Position = UDim2.new(1, -130, 0, 8)
	statsLabel.BackgroundTransparency = 0.4
	statsLabel.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
	statsLabel.TextColor3 = Color3.fromRGB(180, 255, 180)
	statsLabel.TextSize = 14
	statsLabel.Font = Enum.Font.GothamBold
	statsLabel.Text = "FPS: --\nPing: --"
	statsLabel.Parent = gui
	Instance.new("UICorner", statsLabel).CornerRadius = UDim.new(0, 6)

	statsThread = task.spawn(function()
		local last = tick()
		local frames = 0
		local counter
		counter = RunService.Heartbeat:Connect(function()
			frames = frames + 1
		end)
		while statsEnabled and statsLabel and statsLabel.Parent do
			task.wait(0.5)
			local now = tick()
			local fps = math.floor(frames / (now - last) + 0.5)
			local ok, pingSec = pcall(function() return player:GetNetworkPing() end)
			local ping = ok and math.floor(pingSec * 1000 + 0.5) or 0
			statsLabel.Text = "FPS: " .. fps .. "\nPing: " .. ping
			frames, last = 0, now
		end
		if counter then counter:Disconnect() end
	end)
end

statsBtn.MouseButton1Click:Connect(function()
	statsEnabled = not statsEnabled
	statsBtn.Text = statsEnabled and "FPS / Ping: ON" or "FPS / Ping: OFF"
	setStats(statsEnabled)
end)

-- Instant prompts
local promptEnabled = false
local function applyPrompts()
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then
			pcall(function()
				if v:GetAttribute("OrigHold") == nil then v:SetAttribute("OrigHold", v.HoldDuration) end
				v.HoldDuration = promptEnabled and 0 or v:GetAttribute("OrigHold")
			end)
		end
	end
end

workspace.DescendantAdded:Connect(function(v)
	if promptEnabled and v:IsA("ProximityPrompt") then
		pcall(function()
			if v:GetAttribute("OrigHold") == nil then v:SetAttribute("OrigHold", v.HoldDuration) end
			v.HoldDuration = 0
		end)
	end
end)

promptBtn.MouseButton1Click:Connect(function()
	promptEnabled = not promptEnabled
	promptBtn.Text = promptEnabled and "Instant Prompts: ON" or "Instant Prompts: OFF"
	applyPrompts()
end)

-- Anti Knockback (monster only) - single connection, early exit
local antiKnockEnabled = false
local antiKnockConn = nil
local charConn = nil

local function dampen(char)
	local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 3)
	if not hrp then return end
	if antiKnockConn then antiKnockConn:Disconnect() antiKnockConn = nil end
	local lastVel = hrp.AssemblyLinearVelocity
	antiKnockConn = RunService.Heartbeat:Connect(function()
		if not antiKnockEnabled or not hrp.Parent then
			if antiKnockConn then antiKnockConn:Disconnect() antiKnockConn = nil end
			return
		end
		local vel = hrp.AssemblyLinearVelocity
		local dx = vel.X - lastVel.X
		local dz = vel.Z - lastVel.Z
		local horizMag = math.sqrt(dx * dx + dz * dz)
		if horizMag > 35 and vel.Magnitude > lastVel.Magnitude + 15 then
			hrp.AssemblyLinearVelocity = Vector3.new(lastVel.X, vel.Y, lastVel.Z)
		end
		lastVel = hrp.AssemblyLinearVelocity
	end)
end

local function setAntiKnock(on)
	antiKnockEnabled = on
	antiKnockBtn.Text = on and "Anti Knock: ON" or "Anti Knock: OFF"
	if not on then
		if antiKnockConn then antiKnockConn:Disconnect() antiKnockConn = nil end
		return
	end
	if player.Character then dampen(player.Character) end
	if not charConn then
		charConn = player.CharacterAdded:Connect(dampen)
	end
end

antiKnockBtn.MouseButton1Click:Connect(function()
	setAntiKnock(not antiKnockEnabled)
end)

-- ESP logic (lightweight, filtered)
local eggEspOn, guardEspOn, playerEspOn = false, false, false
local espFolder = Instance.new("Folder")
espFolder.Name = "XennESP"
espFolder.Parent = gui

local function clearEsp()
	for _, c in ipairs(espFolder:GetChildren()) do c:Destroy() end
end

local function matchesFilter(inst)
	local name = inst.Name:lower()
	local rarity = tostring(inst:GetAttribute("Rarity") or inst:GetAttribute("Tier") or ""):upper()
	local mut = ""
	for attr, val in pairs(inst:GetAttributes()) do
		if type(val) == "boolean" and val then mut = tostring(attr):upper() break end
	end
	local selRarity = rarityOptions[rarityIdx]
	local selMut = mutOptions[mutIdx]
	if selRarity ~= "All" and not rarity:find(selRarity:upper()) then return false end
	if selMut ~= "All" and selMut ~= "None" and not mut:find(selMut:upper()) then return false end
	return true
end

local function buildEspText(inst)
	local show = showOptions[showIdx]
	if show == "Name" then return inst.Name
	elseif show == "Rarity" then return tostring(inst:GetAttribute("Rarity") or "N/A")
	elseif show == "Value" then return tostring(inst:GetAttribute("MoneyPerSecond") or inst:GetAttribute("Income") or "0")
	elseif show == "Mutation" then
		for attr, val in pairs(inst:GetAttributes()) do
			if type(val) == "boolean" and val then return tostring(attr) end
		end
		return "None"
	elseif show == "Size" then return tostring(inst:GetAttribute("Size") or "N/A")
	elseif show == "Weight" then return tostring(inst:GetAttribute("Weight") or "N/A")
	elseif show == "Area" then return inst.Parent and inst.Parent.Name or "N/A"
	else return inst.Name end
end

local function addBillboard(target, text, color)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 100, 0, 30)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = target
	bb.Parent = espFolder
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = color
	lbl.TextSize = 12
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb
end

local function refreshEsp()
	clearEsp()
	if not (eggEspOn or guardEspOn or playerEspOn) then return end
	local count = 0
	for _, obj in ipairs(workspace:GetDescendants()) do
		count = count + 1
		if count > 4000 then break end
		if eggEspOn and (obj.Name:lower():find("egg") or obj:GetAttribute("MoneyPerSecond")) and matchesFilter(obj) then
			local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
			if part then addBillboard(part, buildEspText(obj), Color3.fromRGB(92, 245, 145)) end
		end
		if guardEspOn and (obj.Name:lower():find("guard") or obj.Name:lower():find("guardian")) then
			local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
			if part then addBillboard(part, "Guard", Color3.fromRGB(255, 120, 120)) end
		end
	end
	if playerEspOn then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				if hrp then addBillboard(hrp, plr.Name, Color3.fromRGB(120, 180, 255)) end
			end
		end
	end
end

eggEspBtn.MouseButton1Click:Connect(function()
	eggEspOn = not eggEspOn
	eggEspBtn.Text = eggEspOn and "Egg ESP: ON" or "Egg ESP: OFF"
	refreshEsp()
end)

guardEspBtn.MouseButton1Click:Connect(function()
	guardEspOn = not guardEspOn
	guardEspBtn.Text = guardEspOn and "Guard ESP: ON" or "Guard ESP: OFF"
	refreshEsp()
end)

playerEspBtn.MouseButton1Click:Connect(function()
	playerEspOn = not playerEspOn
	playerEspBtn.Text = playerEspOn and "Player ESP: ON" or "Player ESP: OFF"
	refreshEsp()
end)

showBtn.MouseButton1Click:Connect(function()
	showIdx = (showIdx % #showOptions) + 1
	showBtn.Text = "Show: " .. showOptions[showIdx]
	refreshEsp()
end)

rarityBtn.MouseButton1Click:Connect(function()
	rarityIdx = (rarityIdx % #rarityOptions) + 1
	rarityBtn.Text = "Rarity: " .. rarityOptions[rarityIdx]
	refreshEsp()
end)

mutBtn.MouseButton1Click:Connect(function()
	mutIdx = (mutIdx % #mutOptions) + 1
	mutBtn.Text = "Mutation: " .. mutOptions[mutIdx]
	refreshEsp()
end)

local fixedSizeOn, penEggOn, otherPensOn, hideSleepOn, invValOn = false, false, false, false, false

fixedSizeBtn.MouseButton1Click:Connect(function()
	fixedSizeOn = not fixedSizeOn
	fixedSizeBtn.Text = fixedSizeOn and "Fixed Size: ON" or "Fixed Size: OFF"
end)

penEggBtn.MouseButton1Click:Connect(function()
	penEggOn = not penEggOn
	penEggBtn.Text = penEggOn and "Pen Egg: ON" or "Pen Egg: OFF"
	refreshEsp()
end)

otherPensBtn.MouseButton1Click:Connect(function()
	otherPensOn = not otherPensOn
	otherPensBtn.Text = otherPensOn and "Other Pens: ON" or "Other Pens: OFF"
	refreshEsp()
end)

hideSleepBtn.MouseButton1Click:Connect(function()
	hideSleepOn = not hideSleepOn
	hideSleepBtn.Text = hideSleepOn and "Hide Sleeping: ON" or "Hide Sleeping: OFF"
	refreshEsp()
end)

invValBtn.MouseButton1Click:Connect(function()
	invValOn = not invValOn
	invValBtn.Text = invValOn and "Inv Values: ON" or "Inv Values: OFF"
	refreshEsp()
end)

print("XennSafeMode loaded")
