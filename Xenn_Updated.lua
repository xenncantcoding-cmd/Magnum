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
if old then
	local stop = old:FindFirstChild("Cleanup")
	if stop then pcall(function() stop:Invoke() end) end
	old:Destroy()
end

local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

local gui = Instance.new("ScreenGui")
gui.Name = "Egg ShowcaseGui"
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
floatBtn.ZIndex = 100
floatBtn.Active = true
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(255, 50, 150)
floatStroke.Thickness = 1.5
floatStroke.Parent = floatBtn

-- Main panel
local panel = Instance.new("Frame")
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
local header = Instance.new("Frame")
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

local closeBtn = Instance.new("TextButton")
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
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Color = Color3.fromRGB(55, 58, 68)
	st.Thickness = 1
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = Color3.fromRGB(38, 40, 50)
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundColor3 = btn:GetAttribute("Selected") and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(28, 30, 38)
	end)
	return btn
end

local playerBtn = makeChipButton(utilBar, "Player", 0, 70)
local espBtn = makeChipButton(utilBar, "ESP", 78, 60)
local systemBtn = makeChipButton(utilBar, "System", 146, 80)

local playerFeatures = Instance.new("Frame")
playerFeatures.Name = "PlayerFeatures"
playerFeatures.Size = UDim2.new(1, 0, 0, 160)
playerFeatures.Position = UDim2.new(0, 0, 0, 36)
playerFeatures.BackgroundTransparency = 1
playerFeatures.Visible = false
playerFeatures.Parent = utilBar

local espFeatures = Instance.new("Frame")
espFeatures.Name = "ESPFeatures"
espFeatures.Size = UDim2.new(1, 0, 0, 280)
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

-- ESP section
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

local showOptions = { "Name", "Rarity", "Income", "Mutation", "Size", "Weight", "Area" }
local showIdx = 1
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

local fixedSizeBtn = makeChipButton(espFeatures, "Fixed Size: ON", 0, 140)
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

local statsBtn = makeChipButton(playerFeatures, "FPS / Ping: OFF", 0, 110)
local promptBtn = makeChipButton(playerFeatures, "Instant Prompts: OFF", 118, 130)
local antiKnockBtn = makeChipButton(playerFeatures, "Anti Knock: OFF", 0, 120)
antiKnockBtn.Position = UDim2.new(0, 0, 0, 36)

local activeTab = "none"
local function setTab(tab)
	activeTab = tab
	playerBtn:SetAttribute("Selected", tab == "Player")
	espBtn:SetAttribute("Selected", tab == "ESP")
	systemBtn:SetAttribute("Selected", tab == "System")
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

playerBtn.MouseButton1Click:Connect(function() setTab(activeTab == "Player" and "none" or "Player") end)
espBtn.MouseButton1Click:Connect(function() setTab(activeTab == "ESP" and "none" or "ESP") end)
systemBtn.MouseButton1Click:Connect(function() setTab(activeTab == "System" and "none" or "System") end)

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

local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 28)
statusLabel.TextWrapped = true
statusLabel.Position = UDim2.new(0, 0, 0, 122)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(255, 200, 120)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = systemFeatures

local function setStatus(msg) statusLabel.Text = msg end

local function updateServerInfo(leaving)
	local count = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= leaving then count = count + 1 end
	end
	local job = game.JobId
	if job == "" then job = "Local" end
	local shortId = string.sub(job, 1, 12)
	if #job > 12 then shortId = shortId .. "..." end
	serverInfo.Text = "Players: " .. tostring(count) .. "\nID: " .. shortId
end

updateServerInfo()
track(Players.PlayerAdded:Connect(function() updateServerInfo() end))
track(Players.PlayerRemoving:Connect(function() updateServerInfo() end))
track(TeleportService.TeleportInitFailed:Connect(function(plr, _, message)
	if plr == player then setStatus("Teleport failed: " .. tostring(message)) end
end))

hopCatBtn.MouseButton1Click:Connect(function()
	hopIdx = (hopIdx % #hopCategories) + 1
	hopCatBtn.Text = "Category: " .. hopCategories[hopIdx]
end)

local function hopServer()
	local placeId = game.PlaceId
	local cat = hopCategories[hopIdx]
	local sort = (cat == "Most") and "Desc" or "Asc"
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", placeId, sort)
	setStatus("Looking for a server...")
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if not ok or not body then setStatus("Server list request failed") return end
	local decodeOk, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not decodeOk or type(data) ~= "table" or type(data.data) ~= "table" then
		setStatus("Server list unavailable, try again later")
		return
	end
	local candidates = {}
	for _, s in ipairs(data.data) do
		if s.id ~= game.JobId and s.playing and s.playing < (s.maxPlayers or 50) then
			table.insert(candidates, s)
		end
	end
	if #candidates == 0 then setStatus("No other server found") return end
	local target = candidates[1]
	if cat == "Random" then target = candidates[math.random(1, #candidates)] end
	setStatus("Joining...")
	TeleportService:TeleportToPlaceInstance(placeId, target.id, player)
end

local hopping = false
hopBtn.MouseButton1Click:Connect(function()
	if hopping then return end
	hopping = true
	local ok, err = pcall(hopServer)
	if not ok then setStatus("Hop failed: " .. tostring(err)) end
	hopping = false
end)

rejoinBtn.MouseButton1Click:Connect(function()
	setStatus("Rejoining...")
	local ok, err = pcall(function()
		if game.JobId == "" or #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, player)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
		end
	end)
	if not ok then setStatus("Rejoin failed: " .. tostring(err)) end
end)

local scanBtn = makeChipButton(systemFeatures, "Copy Egg Info", 98, 130)
scanBtn.Position = UDim2.new(0, 98, 0, 88)
scanBtn.MouseButton1Click:Connect(function()
	local lines, seen = {}, {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		local name = obj.Name:lower()
		local text = obj:IsA("TextLabel") and obj.Text or ""
		local hit = name:find("income", 1, true) or text:find("/s", 1, true) or text:lower():find("income", 1, true)
			or (obj:IsA("Model") and name:find("egg", 1, true))
		local info = {}
		for k, v in pairs(obj:GetAttributes()) do
			table.insert(info, k .. "=" .. tostring(v))
			if k:lower():find("income", 1, true) then hit = true end
		end
		local key = obj.ClassName .. obj.Name
		if hit and (seen[key] or 0) < 2 then
			seen[key] = (seen[key] or 0) + 1
			if obj:IsA("ValueBase") then table.insert(info, "Value=" .. tostring(obj.Value)) end
			if text ~= "" then table.insert(info, "Text=" .. text) end
			table.insert(lines, obj.ClassName .. " " .. obj:GetFullName() .. " {" .. table.concat(info, ", ") .. "}")
			if #lines >= 20 then break end
		end
	end
	local report = table.concat(lines, "\n")
	print(report)
	if #lines == 0 then
		setStatus("No egg data found")
	elseif setclipboard then
		setclipboard(report)
		setStatus("Copied " .. #lines .. " items")
	else
		setStatus("Printed " .. #lines .. " items (type /console)")
	end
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

	track(UserInputService.InputChanged:Connect(function(input)
		if not activeInput then return end
		local isDrag = (activeInput.UserInputType == Enum.UserInputType.Touch)
			and (input == activeInput)
			or (input.UserInputType == Enum.UserInputType.MouseMovement)
		if not isDrag then return end
		local delta = input.Position - dragStart
		if delta.Magnitude > 6 then moved = true end
		if moved then
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if not activeInput then return end
		local mouseUp = activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
		if input == activeInput or mouseUp then
			local wasTap = not moved
			activeInput, dragStart, startPos, moved = nil, nil, nil, false
			if wasTap and onTap then onTap() end
		end
	end))
end

local panelOpen = false
makeDraggable(floatBtn, floatBtn, function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
end)
makeDraggable(panel, header)

closeBtn.MouseButton1Click:Connect(function()
	panelOpen = false
	panel.Visible = false
end)

-- FPS / Ping overlay
local statsEnabled = false
local statsLabel, statsThread, statsConn
local function setStats(on)
	statsEnabled = on
	if statsConn then statsConn:Disconnect() statsConn = nil end
	if statsThread then pcall(task.cancel, statsThread) statsThread = nil end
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

	local last, frames = tick(), 0
	statsConn = RunService.Heartbeat:Connect(function() frames = frames + 1 end)
	statsThread = task.spawn(function()
		while statsEnabled and statsLabel and statsLabel.Parent do
			task.wait(0.5)
			if not statsLabel then break end
			local now = tick()
			local fps = math.floor(frames / (now - last) + 0.5)
			local ok, pingSec = pcall(function() return player:GetNetworkPing() end)
			local ping = ok and math.floor(pingSec * 1000 + 0.5) or 0
			statsLabel.Text = "FPS: " .. fps .. "\nPing: " .. ping .. " ms"
			frames, last = 0, now
		end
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

track(workspace.DescendantAdded:Connect(function(v)
	if promptEnabled and v:IsA("ProximityPrompt") then
		pcall(function()
			if v:GetAttribute("OrigHold") == nil then v:SetAttribute("OrigHold", v.HoldDuration) end
			v.HoldDuration = 0
		end)
	end
end))

promptBtn.MouseButton1Click:Connect(function()
	promptEnabled = not promptEnabled
	promptBtn.Text = promptEnabled and "Instant Prompts: ON" or "Instant Prompts: OFF"
	applyPrompts()
end)

-- Anti Knockback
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
		if math.sqrt(dx * dx + dz * dz) > 35 and vel.Magnitude > lastVel.Magnitude + 15 then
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
	if not charConn then charConn = track(player.CharacterAdded:Connect(dampen)) end
end

antiKnockBtn.MouseButton1Click:Connect(function() setAntiKnock(not antiKnockEnabled) end)

-- ESP logic
local eggEspOn, guardEspOn, playerEspOn = false, false, false
local fixedSizeOn = true
local espFolder = Instance.new("Folder")
espFolder.Name = "XennESP"
espFolder.Parent = gui

local espMarks = {}
local scanId = 0

local STAT_KEYS = {
	Rarity = { "rarity", "tier" },
	Income = { "incomepersecond", "moneypersecond", "persecond", "income" },
	Mutation = { "mutation", "mutations" },
	Size = { "size" },
	Weight = { "weight" },
	Area = { "area", "zone" },
}

local function plain(s)
	return (tostring(s):gsub("<.->", ""))
end

local function normKey(s)
	return (s:lower():gsub("[%s_]", ""))
end

local function getBakedEggName(obj)
	local baked = obj:GetAttribute("UG_REPLAY_BAKED_ID")
	if type(baked) == "string" and baked ~= "" then
		return baked:match("([^/]+)$") or baked
	end
	return nil
end

local function getAreaFromSlotName(obj)
	-- Matches e.g. FirstAreaEgg_7156858586_5993020_Forest:Slot_001
	local area = obj.Name:match("_([%a%d]+):Slot_")
	if area then return area end
	local p = obj.Parent
	while p and p ~= workspace and p.Name:lower():find("egg", 1, true) do p = p.Parent end
	if p and p ~= workspace then return p.Name end
	return nil
end

local function partOf(obj)
	if obj:IsA("BasePart") then return obj end
	return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
end

-- Caches ClientRenderedAssets PerSecond labels for fallback income lookups
local function collectIncomeLabels()
	local labels = {}
	local rendered = workspace:FindFirstChild("ClientRenderedAssets")
	if not rendered then return labels end
	for _, container in ipairs(rendered:GetChildren()) do
		local data = container:FindFirstChild("Data")
		local lbl = data and data:FindFirstChild("PerSecond")
		if lbl and lbl:IsA("TextLabel") and lbl.Text ~= "" then
			local pos = nil
			local adornee = container:FindFirstChildWhichIsA("BasePart", true)
			if adornee then pos = adornee.Position end
			table.insert(labels, { name = container.Name, text = lbl.Text, pos = pos })
		end
	end
	return labels
end

local function findFallbackIncome(obj, incomeLabels)
	if #incomeLabels == 0 then return nil end
	local userPrefix = tostring(player.UserId) .. "_"
	if obj.Name:find(userPrefix, 1, true) then
		for _, item in ipairs(incomeLabels) do
			if item.name:find(userPrefix, 1, true) then
				return item.text
			end
		end
	end
	local part = partOf(obj)
	if part then
		local best, bestDist = nil, 35
		for _, item in ipairs(incomeLabels) do
			if item.pos then
				local dist = (item.pos - part.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					best = item.text
				end
			end
		end
		if best then return best end
	end
	return nil
end

local function getStat(obj, keys, incomeLabels)
	local found, incomeText = {}, nil
	local function collect(inst)
		for name, value in pairs(inst:GetAttributes()) do
			local k = normKey(name)
			if found[k] == nil then found[k] = value end
		end
		local value = nil
		if inst:IsA("ValueBase") then
			value = inst.Value
		elseif inst:IsA("TextLabel") then
			value = inst.Text
			local t = plain(value):lower()
			if not incomeText and (t:find("/s", 1, true) or t:find("income", 1, true)) then incomeText = value end
		end
		if value ~= nil then
			local k = normKey(inst.Name)
			if found[k] == nil then found[k] = value end
		end
	end
	collect(obj)
	for _, d in ipairs(obj:GetDescendants()) do collect(d) end
	for _, key in ipairs(keys) do
		if found[key] ~= nil then return found[key] end
	end
	if keys == STAT_KEYS.Income then
		return incomeText or findFallbackIncome(obj, incomeLabels)
	end
	return nil
end

local function getMutations(obj)
	local list = {}
	local stat = getStat(obj, STAT_KEYS.Mutation)
	if type(stat) == "string" then
		local text = plain(stat)
		local upper = text:upper()
		if upper ~= "" and upper ~= "NONE" and upper ~= "NORMAL" then table.insert(list, text) end
	end
	for attr, val in pairs(obj:GetAttributes()) do
		local upper = attr:upper()
		if val == true and (upper:find("SILVER") or upper:find("RAINBOW") or upper:find("GOLD")) then
			table.insert(list, attr)
		end
	end
	return list
end

local function matchesFilter(obj)
	local selRarity = rarityOptions[rarityIdx]
	if selRarity ~= "All" then
		local found = false
		for word in plain(getStat(obj, STAT_KEYS.Rarity) or ""):upper():gmatch("%a+") do
			if word == selRarity:upper() then found = true end
		end
		if not found then return false end
	end
	local selMut = mutOptions[mutIdx]
	if selMut == "All" then return true end
	local mutations = getMutations(obj)
	if selMut == "None" then return #mutations == 0 end
	local key = (selMut == "Golden") and "GOLD" or selMut:upper()
	for _, m in ipairs(mutations) do
		if m:upper():find(key, 1, true) then return true end
	end
	return false
end

local function buildEspText(obj, incomeLabels)
	local show = showOptions[showIdx]
	if show == "Name" then
		return getBakedEggName(obj) or obj.Name
	end
	if show == "Mutation" then
		local m = getMutations(obj)
		return #m > 0 and table.concat(m, ", ") or "None"
	end
	local value = getStat(obj, STAT_KEYS[show], incomeLabels)
	if show == "Area" and value == nil then
		value = getAreaFromSlotName(obj)
	end
	if value == nil then return "N/A" end
	if show == "Income" and type(value) == "number" then return tostring(value) .. "/s" end
	return plain(value)
end

local function hasIncome(obj)
	return obj:GetAttribute("IncomePerSecond") ~= nil
		or obj:GetAttribute("MoneyPerSecond") ~= nil
		or obj:GetAttribute("UG_REPLAY_BAKED_ID") ~= nil
		or obj:FindFirstChild("Income Per Second") ~= nil
		or obj:FindFirstChild("IncomePerSecond") ~= nil
end

local function eggLike(obj)
	return obj.Name:lower():find("egg", 1, true) ~= nil or hasIncome(obj)
end

local function guardLike(obj)
	local n = obj.Name:lower()
	return n:find("guard", 1, true) ~= nil and not n:find("rail", 1, true)
end

local function countModels(obj, test)
	local n = 0
	for _, c in ipairs(obj:GetChildren()) do
		if c:IsA("Model") and test(c) then n = n + 1 end
	end
	return n
end

local function isEgg(obj)
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
	if obj.Name == "CrystalEggHolder" then return false end
	if hasIncome(obj) then return countModels(obj, eggLike) < 2 end
	return eggLike(obj) and countModels(obj, eggLike) == 0
end

local function isGuard(obj)
	return obj:IsA("Model") and guardLike(obj) and countModels(obj, guardLike) == 0
end

local function insideAny(obj, set)
	local p = obj.Parent
	while p do
		if set[p] then return true end
		p = p.Parent
	end
	return false
end

local function showMark(part, text, color)
	local mark = espMarks[part]
	if not mark then
		local bb = Instance.new("BillboardGui")
		bb.StudsOffset = Vector3.new(0, 3, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = part
		bb.Parent = espFolder
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextStrokeTransparency = 0.5
		lbl.Parent = bb
		mark = { gui = bb, label = lbl }
		espMarks[part] = mark
	end
	mark.gui.Size = fixedSizeOn and UDim2.new(0, 140, 0, 30) or UDim2.new(8, 0, 2, 0)
	mark.label.TextScaled = not fixedSizeOn
	if fixedSizeOn then mark.label.TextSize = 12 end
	mark.label.Text = text
	mark.label.TextColor3 = color
end

local function refreshEsp()
	scanId = scanId + 1
	local myScan = scanId
	local wanted = {}
	local incomeLabels = eggEspOn and collectIncomeLabels() or {}

	if eggEspOn or guardEspOn then
		local eggs = {}
		for i, obj in ipairs(workspace:GetDescendants()) do
			if i % 3000 == 0 then
				task.wait()
				if myScan ~= scanId then return end
			end
			if eggEspOn and isEgg(obj) and not insideAny(obj, eggs) then
				eggs[obj] = true
				local part = partOf(obj)
				if part and matchesFilter(obj) then
					wanted[part] = { buildEspText(obj, incomeLabels), Color3.fromRGB(92, 245, 145) }
				end
			elseif guardEspOn and isGuard(obj) then
				local part = partOf(obj)
				if part and not wanted[part] then
					wanted[part] = { "Guard", Color3.fromRGB(255, 120, 120) }
				end
			end
		end
	end

	if playerEspOn then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				if hrp then wanted[hrp] = { plr.Name, Color3.fromRGB(120, 180, 255) } end
			end
		end
	end

	for part, mark in pairs(espMarks) do
		if not wanted[part] then
			mark.gui:Destroy()
			espMarks[part] = nil
		end
	end
	for part, info in pairs(wanted) do showMark(part, info[1], info[2]) end
end

local espRefreshRunning = false
local function ensureEspRefresh()
	if espRefreshRunning then return end
	espRefreshRunning = true
	task.spawn(function()
		while eggEspOn or guardEspOn or playerEspOn do
			task.wait(2)
			if not gui.Parent then break end
			local ok, err = pcall(refreshEsp)
			if not ok then warn("ESP refresh failed: " .. tostring(err)) end
		end
		espRefreshRunning = false
	end)
end

local function refreshAndSchedule()
	refreshEsp()
	if eggEspOn or guardEspOn or playerEspOn then ensureEspRefresh() end
end

eggEspBtn.MouseButton1Click:Connect(function()
	eggEspOn = not eggEspOn
	eggEspBtn.Text = eggEspOn and "Egg ESP: ON" or "Egg ESP: OFF"
	refreshAndSchedule()
end)

guardEspBtn.MouseButton1Click:Connect(function()
	guardEspOn = not guardEspOn
	guardEspBtn.Text = guardEspOn and "Guard ESP: ON" or "Guard ESP: OFF"
	refreshAndSchedule()
end)

playerEspBtn.MouseButton1Click:Connect(function()
	playerEspOn = not playerEspOn
	playerEspBtn.Text = playerEspOn and "Player ESP: ON" or "Player ESP: OFF"
	refreshAndSchedule()
end)

showBtn.MouseButton1Click:Connect(function()
	showIdx = (showIdx % #showOptions) + 1
	showBtn.Text = "Show: " .. showOptions[showIdx]
	refreshAndSchedule()
end)

rarityBtn.MouseButton1Click:Connect(function()
	rarityIdx = (rarityIdx % #rarityOptions) + 1
	rarityBtn.Text = "Rarity: " .. rarityOptions[rarityIdx]
	refreshAndSchedule()
end)

mutBtn.MouseButton1Click:Connect(function()
	mutIdx = (mutIdx % #mutOptions) + 1
	mutBtn.Text = "Mutation: " .. mutOptions[mutIdx]
	refreshAndSchedule()
end)

fixedSizeBtn.MouseButton1Click:Connect(function()
	fixedSizeOn = not fixedSizeOn
	fixedSizeBtn.Text = fixedSizeOn and "Fixed Size: ON" or "Fixed Size: OFF"
	refreshAndSchedule()
end)

for btn, label in pairs({ [penEggBtn] = "Pen Egg", [otherPensBtn] = "Other Pens", [hideSleepBtn] = "Hide Sleeping", [invValBtn] = "Inv Values" }) do
	btn.Text = label .. ": not ready"
	btn.TextColor3 = Color3.fromRGB(110, 114, 125)
end

local stopper = Instance.new("BindableFunction")
stopper.Name = "Cleanup"
stopper.OnInvoke = function()
	eggEspOn, guardEspOn, playerEspOn = false, false, false
	scanId = scanId + 1
	setStats(false)
	setAntiKnock(false)
	if promptEnabled then
		promptEnabled = false
		applyPrompts()
	end
	for _, conn in ipairs(connections) do conn:Disconnect() end
end
stopper.Parent = gui

print("XennSafeMode loaded")
