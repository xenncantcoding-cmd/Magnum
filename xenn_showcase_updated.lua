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

-- Player and Setting tabs
playerBtn = makeChipButton(utilBar, "Player", 0, 90)
settingBtn = makeChipButton(utilBar, "Setting", 100, 90)

-- Hidden container for player features (shown when Player selected)
local playerFeatures = Instance.new("Frame")
playerFeatures.Name = "PlayerFeatures"
playerFeatures.Size = UDim2.new(1, 0, 0, 70)
playerFeatures.Position = UDim2.new(0, 0, 0, 36)
playerFeatures.BackgroundTransparency = 1
playerFeatures.Visible = false
playerFeatures.Parent = utilBar

local settingFeatures = Instance.new("Frame")
settingFeatures.Name = "SettingFeatures"
settingFeatures.Size = UDim2.new(1, 0, 0, 34)
settingFeatures.Position = UDim2.new(0, 0, 0, 36)
settingFeatures.BackgroundTransparency = 1
settingFeatures.Visible = false
settingFeatures.Parent = utilBar

local autoRefreshBtn = makeChipButton(settingFeatures, "Auto Refresh: ON", 0, 140)
autoRefreshBtn.MouseButton1Click:Connect(function()
	-- placeholder for future refresh control
	autoRefreshBtn.Text = autoRefreshBtn.Text:find("ON") and "Auto Refresh: OFF" or "Auto Refresh: ON"
end)

statsBtn = makeChipButton(playerFeatures, "FPS / Ping: OFF", 0, 110)
promptBtn = makeChipButton(playerFeatures, "Instant Prompts: OFF", 118, 130)
showcaseBtn = makeChipButton(playerFeatures, "Showcase: ON", 256, 100)
antiKnockBtn = makeChipButton(playerFeatures, "Anti Knock: OFF", 0, 120)
antiKnockBtn.Position = UDim2.new(0, 0, 0, 36)  -- second row

-- Player / Setting tab logic
local activeTab = "none"
local function setTab(tab)
	activeTab = tab
	local showPlayer = (tab == "Player")
	playerFeatures.Visible = showPlayer
	settingFeatures.Visible = (tab == "Setting")
	utilBar.Size = UDim2.new(1, 0, 0, (showPlayer or tab == "Setting") and 110 or 34)
	playerBtn.BackgroundColor3 = (tab == "Player") and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(28, 30, 38)
	settingBtn.BackgroundColor3 = (tab == "Setting") and Color3.fromRGB(45, 48, 60) or Color3.fromRGB(28, 30, 38)
	if tab == "Setting" then
		-- Settings panel placeholder - recommended: auto refresh rate, scan depth
	end
end

playerBtn.MouseButton1Click:Connect(function()
	setTab(activeTab == "Player" and "none" or "Player")
end)
settingBtn.MouseButton1Click:Connect(function()
	setTab(activeTab == "Setting" and "none" or "Setting")
end)

-- Showcase container (Venyx-like dark card)
local showcaseBox = Instance.new("Frame")
showcaseBox.LayoutOrder = 2
showcaseBox.Size = UDim2.new(1, 0, 0, 348)
showcaseBox.BackgroundColor3 = Color3.fromRGB(24, 25, 30)
showcaseBox.Parent = content
Instance.new("UICorner", showcaseBox).CornerRadius = UDim.new(0, 10)
local boxStroke = Instance.new("UIStroke", showcaseBox)
boxStroke.Color = Color3.fromRGB(58, 61, 70)
boxStroke.Thickness = 1

-- Controls row (Sort eggs, Mutation mult, Preview toggle)
local sortModes = { "Value", "Weight", "Size", "Timer" }
local sortIdx = 1
local multModes = { { label = "None", mult = 1 }, { label = "x1.5", mult = 1.5 }, { label = "x2", mult = 2 }, { label = "x3", mult = 3 }, { label = "x5", mult = 5 } }
local multIdx = 1
local previewEnabled = true
local activeFilter = "ALL"

local controlsRow = Instance.new("Frame")
controlsRow.Size = UDim2.new(1, -16, 0, 56)
controlsRow.Position = UDim2.new(0, 8, 0, 8)
controlsRow.BackgroundTransparency = 1
controlsRow.Parent = showcaseBox

local sortLbl = Instance.new("TextLabel")
sortLbl.Size = UDim2.new(0.45, 0, 0, 26)
sortLbl.Position = UDim2.new(0, 0, 0, 0)
sortLbl.BackgroundTransparency = 1
sortLbl.Text = "Sort eggs"
sortLbl.TextColor3 = Color3.fromRGB(220, 224, 232)
sortLbl.TextSize = 12
sortLbl.Font = Enum.Font.GothamMedium
sortLbl.TextXAlignment = Enum.TextXAlignment.Left
sortLbl.Parent = controlsRow

sortBtn = makeChipButton(controlsRow, "Value v", 0, 110)
sortBtn.Position = UDim2.new(1, -110, 0, 0)
sortBtn.Size = UDim2.new(0, 110, 0, 24)

local multLbl = Instance.new("TextLabel")
multLbl.Size = UDim2.new(0.6, 0, 0, 26)
multLbl.Position = UDim2.new(0, 0, 0, 30)
multLbl.BackgroundTransparency = 1
multLbl.Text = "Calculate mutations"
multLbl.TextColor3 = Color3.fromRGB(220, 224, 232)
multLbl.TextSize = 12
multLbl.Font = Enum.Font.GothamMedium
multLbl.TextXAlignment = Enum.TextXAlignment.Left
multLbl.Parent = controlsRow

multBtn = makeChipButton(controlsRow, "None v", 0, 110)
multBtn.Position = UDim2.new(1, -110, 0, 30)
multBtn.Size = UDim2.new(0, 110, 0, 24)

-- Filter bar + total $/s pill
local filterBar = Instance.new("Frame")
filterBar.Size = UDim2.new(1, -16, 0, 30)
filterBar.Position = UDim2.new(0, 8, 0, 70)
filterBar.BackgroundTransparency = 1
filterBar.Parent = showcaseBox

local filterButtons = {}
local filterDefs = {
	{ key = "ALL", label = "ALL", x = 0, w = 68 },
	{ key = "READY", label = "READY", x = 74, w = 76 },
	{ key = "GROWING", label = "GROWING", x = 156, w = 90 },
	{ key = "IN_BAG", label = "IN BAG", x = 252, w = 82 },
}

local totalBadge = Instance.new("TextLabel")
totalBadge.Size = UDim2.new(0, 118, 0, 28)
totalBadge.Position = UDim2.new(1, -118, 0, 1)
totalBadge.BackgroundColor3 = Color3.fromRGB(26, 62, 42)
totalBadge.TextColor3 = Color3.fromRGB(92, 245, 145)
totalBadge.TextSize = 12
totalBadge.Font = Enum.Font.GothamBold
totalBadge.Text = "$0/s"
totalBadge.Parent = filterBar
Instance.new("UICorner", totalBadge).CornerRadius = UDim.new(0, 14)
local badgeStroke = Instance.new("UIStroke", totalBadge)
badgeStroke.Color = Color3.fromRGB(58, 175, 102)
badgeStroke.Thickness = 1

previewToggle = makeChipButton(filterBar, "Preview: ON", 0, 84)
previewToggle.Position = UDim2.new(1, -208, 0, 1)
previewToggle.Size = UDim2.new(0, 84, 0, 28)

-- Cards scroll area
local cardsScroll = Instance.new("ScrollingFrame")
cardsScroll.Size = UDim2.new(1, -16, 1, -112)
cardsScroll.Position = UDim2.new(0, 8, 0, 106)
cardsScroll.BackgroundTransparency = 1
cardsScroll.BorderSizePixel = 0
cardsScroll.ScrollBarThickness = 4
cardsScroll.ScrollingDirection = Enum.ScrollingDirection.XY
cardsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
cardsScroll.Parent = showcaseBox

local cardsLayout = Instance.new("UIListLayout")
cardsLayout.FillDirection = Enum.FillDirection.Horizontal
cardsLayout.Padding = UDim.new(0, 8)
cardsLayout.SortOrder = Enum.SortOrder.LayoutOrder
cardsLayout.Parent = cardsScroll

cardsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	cardsScroll.CanvasSize = UDim2.new(0, cardsLayout.AbsoluteContentSize.X + 12, 0, 0)
end)

-- Formatting helpers
local function formatMoneyRate(n)
	if not n or n <= 0 then return "$0/s" end
	if n >= 1e15 then return string.format("$%.2fQa/s", n / 1e15)
	elseif n >= 1e12 then return string.format("$%.2fT/s", n / 1e12)
	elseif n >= 1e9 then return string.format("$%.2fB/s", n / 1e9)
	elseif n >= 1e6 then return string.format("$%.2fM/s", n / 1e6)
	elseif n >= 1e3 then return string.format("$%.2fK/s", n / 1e3)
	else return string.format("$%d/s", math.floor(n)) end
end

local function parseNumber(v)
	if type(v) == "number" then return v end
	if type(v) == "string" then
		local clean = v:gsub("[%$,/s]", "")
		local num, suffix = clean:match("^([%d%.]+)([KkMmBbTtQq]?)$")
		num = tonumber(num)
		if not num then return nil end
		local mults = { K = 1e3, M = 1e6, B = 1e9, T = 1e12, Qa = 1e15 }
		return num * (mults[suffix] or 1)
	end
	return nil
end

local function rarityColor(rarity)
	local r = tostring(rarity or ""):upper()
	if r:find("DIVINE") then return Color3.fromRGB(245, 195, 75)
	elseif r:find("SECRET") then return Color3.fromRGB(95, 190, 255)
	elseif r:find("ETERNAL") then return Color3.fromRGB(190, 120, 255)
	else return Color3.fromRGB(140, 150, 175) end
end

-- Data collector (native read, no cloning)
local function extractPetEntry(inst, sourceState)
	local nameLower = inst.Name:lower()
	local isCandidate = nameLower:find("egg") or nameLower:find("pet") or nameLower:find("grow") or inst:GetAttribute("MoneyPerSecond") ~= nil or inst:GetAttribute("Income") ~= nil or inst:GetAttribute("HatchTime") ~= nil or inst:FindFirstChildOfClass("BillboardGui")
	if not isCandidate then return nil end

	local mps = nil
	for _, k in ipairs({ "MoneyPerSecond", "MPS", "Income", "CashPerSecond", "Earnings", "PerSecond", "Rate" }) do
		local n = parseNumber(inst:GetAttribute(k))
		if n and n > 0 then mps = n break end
	end

	local weight = inst:GetAttribute("Weight") or inst:GetAttribute("Mass") or inst:GetAttribute("Kg")
	local size = inst:GetAttribute("Size") or inst:GetAttribute("Scale")
	local rarity = inst:GetAttribute("Rarity") or inst:GetAttribute("Tier") or "COMMON"
	local timer = inst:GetAttribute("Timer") or inst:GetAttribute("HatchTime") or ""
	local image = ""

	for _, c in ipairs(inst:GetChildren()) do
		if not mps and (c:IsA("NumberValue") or c:IsA("IntValue")) and c.Value > 0 then
			local nLower = c.Name:lower()
			if nLower:find("rate") or nLower:find("income") or nLower:find("mps") or nLower:find("money") or nLower:find("persec") then
				mps = c.Value
			end
		end
		if not weight and (c.Name == "Weight" or c.Name == "Mass") and (c:IsA("NumberValue") or c:IsA("IntValue") or c:IsA("StringValue")) then
			weight = c.Value
		end
		if not size and (c.Name == "Size" or c.Name == "Scale") and (c:IsA("NumberValue") or c:IsA("IntValue") or c:IsA("StringValue")) then
			size = c.Value
		end
		if image == "" then
			if c:IsA("ImageLabel") or c:IsA("ImageButton") then
				if c.Image ~= "" then image = c.Image end
			elseif c:IsA("Decal") or c:IsA("Texture") then
				if c.Texture ~= "" then image = c.Texture end
			end
		end
	end

	if image == "" and inst:IsA("Tool") and inst.TextureId ~= "" then
		image = inst.TextureId
	end

	local mutations = {}
	for attrName, attrVal in pairs(inst:GetAttributes()) do
		if type(attrVal) == "boolean" and attrVal then
			table.insert(mutations, tostring(attrName):upper())
		end
	end

	if not mps and not weight and not size and image == "" and not inst:IsA("Tool") then
		return nil
	end

	local state = sourceState
	if type(timer) == "string" and timer ~= "" then
		state = "GROWING"
	end

	return {
		name = inst.Name,
		image = image,
		rarity = tostring(rarity),
		weight = weight and tostring(weight) or "N/A",
		size = size and tostring(size) or "N/A",
		weightNum = parseNumber(weight) or 0,
		sizeNum = parseNumber(size) or 0,
		baseRate = mps or 0,
		timer = tostring(timer),
		state = state,
		mutations = mutations,
	}
end

local function scanEggs()
	local items = {}

	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		for _, t in ipairs(backpack:GetChildren()) do
			local e = extractPetEntry(t, "IN_BAG")
			if e then table.insert(items, e) end
		end
	end
	if player.Character then
		for _, t in ipairs(player.Character:GetChildren()) do
			if t:IsA("Tool") then
				local e = extractPetEntry(t, "IN_BAG")
				if e then table.insert(items, e) end
			end
		end
	end

	local count = 0
	local sources = {workspace}
	local rs = game:GetService("ReplicatedStorage")
	if rs then table.insert(sources, rs) end
	for _, src in ipairs(sources) do
		for _, obj in ipairs(src:GetDescendants()) do
			count = count + 1
			if count > 8000 then break end
			local e = extractPetEntry(obj, "GROWING")
			if e then
				if e.timer == "" and e.baseRate > 0 then
					e.state = "READY"
				end
				table.insert(items, e)
			end
		end
		if count > 8000 then break end
	end

	return items
end


local function clearCards()
	for _, c in ipairs(cardsScroll:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
end

local function renderCards()
	clearCards()
	local mult = multModes[multIdx].mult
	local sortMode = sortModes[sortIdx]

	local raw = scanEggs()
	local filtered = {}
	local readyCount, growingCount, bagCount = 0, 0, 0
	local totalRate = 0

	for _, it in ipairs(raw) do
		if it.state == "READY" then readyCount = readyCount + 1
		elseif it.state == "GROWING" then growingCount = growingCount + 1
		elseif it.state == "IN_BAG" then bagCount = bagCount + 1 end

		if activeFilter == "ALL" or it.state == activeFilter then
			table.insert(filtered, it)
			totalRate = totalRate + (it.baseRate * mult)
		end
	end

	table.sort(filtered, function(a, b)
		if sortMode == "Weight" then return a.weightNum > b.weightNum
		elseif sortMode == "Size" then return a.sizeNum > b.sizeNum
		elseif sortMode == "Timer" then return a.timer > b.timer
		else return (a.baseRate * mult) > (b.baseRate * mult) end
	end)

	filterButtons.ALL.Text = "ALL " .. #raw
	filterButtons.READY.Text = "READY " .. readyCount
	filterButtons.GROWING.Text = "GROWING " .. growingCount
	filterButtons.IN_BAG.Text = "IN BAG " .. bagCount
	totalBadge.Text = formatMoneyRate(totalRate)

	if #filtered == 0 then
		local empty = Instance.new("Frame")
		empty.Size = UDim2.new(0, 260, 0, 180)
		empty.BackgroundColor3 = Color3.fromRGB(30, 32, 39)
		empty.Parent = cardsScroll
		Instance.new("UICorner", empty).CornerRadius = UDim.new(0, 10)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -20, 1, -20)
		lbl.Position = UDim2.new(0, 10, 0, 10)
		lbl.BackgroundTransparency = 1
		lbl.TextWrapped = true
		lbl.Text = "No replicated egg/pet data found for [" .. activeFilter .. "].\n\nCards are ready with Size, Weight, Image & $/s slots."
		lbl.TextColor3 = Color3.fromRGB(175, 180, 195)
		lbl.TextSize = 12
		lbl.Font = Enum.Font.Gotham
		lbl.Parent = empty
		return
	end

	for idx, item in ipairs(filtered) do
		if idx > 20 then break end
		local isFeatured = previewEnabled and idx == 1
		local w = isFeatured and 220 or 158
		local h = 216

		local card = Instance.new("Frame")
		card.LayoutOrder = idx
		card.Size = UDim2.new(0, w, 0, h)
		card.BackgroundColor3 = Color3.fromRGB(31, 33, 40)
		card.Parent = cardsScroll
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

		local st = Instance.new("UIStroke", card)
		st.Color = isFeatured and Color3.fromRGB(232, 188, 72) or rarityColor(item.rarity)
		st.Thickness = isFeatured and 2 or 1.2

		local rankLbl = Instance.new("TextLabel")
		rankLbl.Size = UDim2.new(0, 42, 0, 20)
		rankLbl.Position = UDim2.new(0, 6, 0, 6)
		rankLbl.BackgroundColor3 = Color3.fromRGB(18, 19, 24)
		rankLbl.BackgroundTransparency = 0.25
		rankLbl.Text = "#" .. idx
		rankLbl.TextColor3 = Color3.fromRGB(240, 210, 110)
		rankLbl.TextSize = 12
		rankLbl.Font = Enum.Font.GothamBold
		rankLbl.Parent = card
		Instance.new("UICorner", rankLbl).CornerRadius = UDim.new(0, 5)

		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(0, isFeatured and 112 or 84, 0, isFeatured and 94 or 74)
		img.Position = UDim2.new(0, 8, 0, 32)
		img.BackgroundColor3 = Color3.fromRGB(22, 23, 29)
		img.Image = item.image
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = card
		Instance.new("UICorner", img).CornerRadius = UDim.new(0, 8)

		-- Mutation tags (top-right)
		local mutText = #item.mutations > 0 and table.concat(item.mutations, "\n") or item.state
		local mutLbl = Instance.new("TextLabel")
		mutLbl.Size = UDim2.new(1, -(isFeatured and 126 or 98), 0, 88)
		mutLbl.Position = UDim2.new(0, isFeatured and 122 or 94, 0, 8)
		mutLbl.BackgroundTransparency = 1
		mutLbl.Text = mutText
		mutLbl.TextColor3 = Color3.fromRGB(130, 215, 255)
		mutLbl.TextSize = 9
		mutLbl.Font = Enum.Font.GothamBold
		mutLbl.TextXAlignment = Enum.TextXAlignment.Right
		mutLbl.TextYAlignment = Enum.TextYAlignment.Top
		mutLbl.TextWrapped = true
		mutLbl.Parent = card

		if item.timer ~= "" then
			local timerLbl = Instance.new("TextLabel")
			timerLbl.Size = UDim2.new(0.65, 0, 0, 16)
			timerLbl.Position = UDim2.new(0, 8, 0, 128)
			timerLbl.BackgroundTransparency = 1
			timerLbl.Text = item.timer
			timerLbl.TextColor3 = Color3.fromRGB(255, 225, 130)
			timerLbl.TextSize = 11
			timerLbl.Font = Enum.Font.GothamBold
			timerLbl.TextXAlignment = Enum.TextXAlignment.Left
			timerLbl.Parent = card
		end

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -16, 0, 20)
		nameLbl.Position = UDim2.new(0, 8, 0, 146)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = item.name
		nameLbl.TextColor3 = Color3.fromRGB(255, 232, 120)
		nameLbl.TextSize = 13
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.Parent = card

		local metaLbl = Instance.new("TextLabel")
		metaLbl.Size = UDim2.new(1, -16, 0, 16)
		metaLbl.Position = UDim2.new(0, 8, 0, 166)
		metaLbl.BackgroundTransparency = 1
		metaLbl.Text = string.format("W:%s  S:%s  -  %s", item.weight, item.size, item.rarity)
		metaLbl.TextColor3 = rarityColor(item.rarity)
		metaLbl.TextSize = 10
		metaLbl.Font = Enum.Font.GothamBold
		metaLbl.TextTruncate = Enum.TextTruncate.AtEnd
		metaLbl.Parent = card

		local rateLbl = Instance.new("TextLabel")
		rateLbl.Size = UDim2.new(1, -16, 0, 22)
		rateLbl.Position = UDim2.new(0, 8, 0, 186)
		rateLbl.BackgroundTransparency = 1
		rateLbl.Text = formatMoneyRate(item.baseRate * mult)
		rateLbl.TextColor3 = Color3.fromRGB(92, 245, 145)
		rateLbl.TextSize = 14
		rateLbl.Font = Enum.Font.GothamBold
		rateLbl.Parent = card
	end
end

local function refreshFilterStyles()
	for _, def in ipairs(filterDefs) do
		local btn = filterButtons[def.key]
		local active = (activeFilter == def.key)
		btn.BackgroundColor3 = active and Color3.fromRGB(245, 247, 252) or Color3.fromRGB(32, 34, 41)
		btn.TextColor3 = active and Color3.fromRGB(20, 22, 28) or Color3.fromRGB(210, 214, 224)
	end
end

for _, def in ipairs(filterDefs) do
	local btn = makeChipButton(filterBar, def.label, def.x, def.w)
	btn.Position = UDim2.new(0, def.x, 0, 1)
	btn.Size = UDim2.new(0, def.w, 0, 28)
	filterButtons[def.key] = btn
	btn.MouseButton1Click:Connect(function()
		activeFilter = def.key
		refreshFilterStyles()
		renderCards()
	end)
end
refreshFilterStyles()

sortBtn.MouseButton1Click:Connect(function()
	sortIdx = (sortIdx % #sortModes) + 1
	sortBtn.Text = sortModes[sortIdx] .. " v"
	renderCards()
end)

multBtn.MouseButton1Click:Connect(function()
	multIdx = (multIdx % #multModes) + 1
	multBtn.Text = multModes[multIdx].label .. " v"
	renderCards()
end)

previewToggle.MouseButton1Click:Connect(function()
	previewEnabled = not previewEnabled
	previewToggle.Text = previewEnabled and "Preview: ON" or "Preview: OFF"
	renderCards()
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

-- FPS / Ping overlay
local statsEnabled = false
local statsLabel, fpsConn
local function setStats(on)
	if fpsConn then fpsConn:Disconnect() fpsConn = nil end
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
	fpsConn = RunService.RenderStepped:Connect(function()
		frames = frames + 1
		local now = tick()
		if now - last >= 0.5 then
			local fps = math.floor(frames / (now - last) + 0.5)
			local ok, pingSec = pcall(function() return player:GetNetworkPing() end)
			local ping = ok and math.floor(pingSec * 1000 + 0.5) or 0
			statsLabel.Text = "FPS: " .. fps .. "\nPing: " .. ping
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

-- Showcase toggle & auto-refresh
local showcaseEnabled = true
showcaseBtn.MouseButton1Click:Connect(function()
	showcaseEnabled = not showcaseEnabled
	showcaseBtn.Text = showcaseEnabled and "Showcase: ON" or "Showcase: OFF"
	showcaseBox.Visible = showcaseEnabled
	if showcaseEnabled then renderCards() end
end)

-- Anti Knockback (monster only) - dampen sudden external spikes only
local antiKnockEnabled = false
local antiKnockConn = nil
local function setAntiKnock(on)
	antiKnockEnabled = on
	antiKnockBtn.Text = on and "Anti Knock: ON" or "Anti Knock: OFF"
	if antiKnockConn then antiKnockConn:Disconnect() antiKnockConn = nil end
	if not on then return end
	local function dampen(char)
		local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 3)
		if not hrp then return end
		local lastVel = hrp.AssemblyLinearVelocity
		antiKnockConn = game:GetService("RunService").Heartbeat:Connect(function()
			if not antiKnockEnabled or not hrp.Parent then
				if antiKnockConn then antiKnockConn:Disconnect() end
				return
			end
			local vel = hrp.AssemblyLinearVelocity
			local delta = vel - lastVel
			local horizDelta = Vector3.new(delta.X, 0, delta.Z)
			-- only dampen sudden large horizontal external spikes, ignore pure jump (Y)
			if horizDelta.Magnitude > 35 and vel.Magnitude > lastVel.Magnitude + 15 then
				hrp.AssemblyLinearVelocity = Vector3.new(lastVel.X, vel.Y, lastVel.Z)
			end
			lastVel = hrp.AssemblyLinearVelocity
		end)
	end
	if player.Character then dampen(player.Character) end
	player.CharacterAdded:Connect(dampen)
end

antiKnockBtn.MouseButton1Click:Connect(function()
	setAntiKnock(not antiKnockEnabled)
end)

pcall(renderCards)
task.spawn(function()
	while gui.Parent do
		task.wait(2.5)
		if panel.Visible and showcaseEnabled then
			renderCards()
		end
	end
end)

print("XennSafeMode Venyx-style Egg Showcase loaded")
