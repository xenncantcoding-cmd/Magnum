-- Syntaxis / XennSafeMode (Delta) - Venyx-style Egg Showcase (Native, No Clone)
-- Logo: 78910584605426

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
floatBtn.MouseButton1Click:Connect(function()
	if panel then
		panel.Visible = not panel.Visible
	end
end)
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(255, 50, 150)
floatStroke.Thickness = 1.5
floatStroke.Parent = floatBtn

-- Main panel
panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 560, 0, 440)
panel.Position = UDim2.new(0.5, -280, 0.5, -220)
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
title.Text = "XennSafeMode  /  Egg Showcase"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 260, 0, 14)
subtitle.Position = UDim2.new(0, 48, 0, 26)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Venyx-style cards • Size, Weight, Image & $/s"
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
	btn.Size = UDim2.new(0, w, 0, 30)
	btn.Position = UDim2.new(0, xPos, 0, 2)
	btn.BackgroundColor3 = Color3.fromRGB(32, 34, 41)
	btn.TextColor3 = Color3.fromRGB(235, 238, 245)
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.Text = text
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", btn)
	st.Color = Color3.fromRGB(65, 68, 78)
	st.Thickness = 1
	return btn
end

local statsBtn = makeChipButton(utilBar, "FPS / Ping: OFF", 0, 122)
local promptBtn = makeChipButton(utilBar, "Instant Prompts: OFF", 130, 144)
local showcaseBtn = makeChipButton(utilBar, "Showcase: ON", 282, 122)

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

local sortBtn = makeChipButton(controlsRow, "Value ▾", 0, 110)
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

local multBtn = makeChipButton(controlsRow, "None ▾", 0, 110)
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

local previewToggle = makeChipButton(filterBar, "Preview: ON", 0, 84)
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
	local isCandidate = nameLower:find("egg") or nameLower:find("pet") or inst:GetAttribute("MoneyPerSecond") ~= nil or inst:GetAttribute("Income") ~= nil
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
	for _, obj in ipairs(workspace:GetDescendants()) do
		count = count + 1
		if count > 4500 then break end
		local e = extractPetEntry(obj, "GROWING")
		if e then
			if e.timer == "" and e.baseRate > 0 then
				e.state = "READY"
			end
			table.insert(items, e)
		end
	end

	return items
end
-- Part 1 ends here

-- end of part1
