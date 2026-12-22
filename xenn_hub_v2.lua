-- XennSafeMode (Delta) - made by X Team

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui", 5)
if not playerGui then return end

local old = playerGui:FindFirstChild("Egg ShowcaseGui")
if old then
	-- Ask the previous run to stop its features before removing it
	local stop = old:FindFirstChild("Cleanup")
	if stop then pcall(function() stop:Invoke() end) end
	old:Destroy()
end

-- Connections that live outside the GUI; disconnected when the script is run again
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

-- ===== Look (colours sampled from the reference screenshots) =====
local C = {
	bg = Color3.fromRGB(10, 13, 22),
	surface = Color3.fromRGB(18, 24, 38),
	raised = Color3.fromRGB(29, 34, 53),
	line = Color3.fromRGB(33, 42, 68),
	blue = Color3.fromRGB(65, 122, 243),
	purple = Color3.fromRGB(124, 58, 237),
	text = Color3.fromRGB(236, 241, 255),
	sub = Color3.fromRGB(139, 149, 174),
	white = Color3.fromRGB(255, 255, 255),
}
local BOLD, MEDIUM, REGULAR = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham
local WIDTH, HEIGHT = 500, 300

local function make(class, props, parent)
	local inst = Instance.new(class)
	for key, value in pairs(props) do inst[key] = value end
	inst.Parent = parent
	return inst
end

local function round(obj, radius)
	make("UICorner", { CornerRadius = radius == "full" and UDim.new(1, 0) or UDim.new(0, radius) }, obj)
end

local function stroke(obj, color, thickness, transparency)
	return make("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color, Thickness = thickness, Transparency = transparency or 0,
	}, obj)
end

local function box(parent, x, y, w, h, color, radius) -- no colour = invisible holder
	local f = make("Frame", {
		Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
		BorderSizePixel = 0, BackgroundTransparency = color and 0 or 1,
	}, parent)
	if color then f.BackgroundColor3 = color end
	if radius then round(f, radius) end
	return f
end

local function label(parent, text, size, color, font, position, dimensions)
	return make("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color, Font = font,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = position, Size = dimensions,
	}, parent)
end

local function glow(obj, radius) -- blue edge plus a soft halo
	stroke(obj, C.blue, 1.5, 0.35)
	for i = 1, 3 do
		local halo = box(obj, 0, 0, 0, 0, nil, radius + i * 2)
		halo.Position = UDim2.new(0, -i * 2, 0, -i * 2)
		halo.Size = UDim2.new(1, i * 4, 1, i * 4)
		stroke(halo, C.blue, 2, 0.68 + i * 0.08)
	end
end

-- Icons are drawn with frames: no unicode symbols and no image ids that can fail to load
local function line(parent, cx, cy, w, h, color, angle)
	local f = box(parent, cx, cy, w, h, color, "full")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = angle or 0
	return f
end

local function ring(parent, cx, cy, d, color)
	local f = box(parent, cx, cy, d, d, nil, "full")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	stroke(f, color, 1.5)
	return f
end

local icons = {
	search = function(p, c)
		ring(p, 6, 6, 9, c)
		line(p, 12, 12, 6, 2, c, 45)
	end,
	wrench = function(p, c)
		ring(p, 11, 5, 7, c)
		line(p, 14, 2, 6, 4, C.raised, -45).Name = "Hole"
		line(p, 5, 11, 11, 3, c, -45)
	end,
	gear = function(p, c)
		ring(p, 8, 8, 9, c)
		ring(p, 8, 8, 2, c)
		for i = 0, 7 do
			local a = math.rad(i * 45)
			line(p, math.floor(8.5 + 6 * math.cos(a)), math.floor(8.5 + 6 * math.sin(a)), 3, 3, c, i * 45)
		end
	end,
	eye = function(p, c)
		stroke(box(p, 1, 3, 14, 10, nil, "full"), c, 1.5)
		line(p, 8, 8, 4, 4, c)
	end,
	server = function(p, c)
		for _, y in ipairs({ 1, 10 }) do
			stroke(box(p, 1, y, 14, 5, nil, 2), c, 1.5)
			line(p, 5, y + 3, 2, 2, c)
		end
	end,
}

local function recolor(holder, color, background)
	for _, part in ipairs(holder:GetDescendants()) do
		if part:IsA("UIStroke") then
			part.Color = color
		elseif part:IsA("Frame") and part.BackgroundTransparency == 0 then
			part.BackgroundColor3 = part.Name == "Hole" and background or color
		end
	end
end

-- ===== Window =====
local floatBtn = make("TextButton", {
	Position = UDim2.new(0, 18, 0, 70), Size = UDim2.new(0, 42, 0, 42), ZIndex = 100,
	BackgroundColor3 = C.bg, BorderSizePixel = 0, AutoButtonColor = false, Active = true,
	Text = "X", TextColor3 = Color3.fromRGB(180, 202, 255), TextSize = 18, Font = BOLD,
}, gui)
round(floatBtn, 10)
glow(floatBtn, 10)

local panel = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -HEIGHT / 2),
	Size = UDim2.new(0, WIDTH, 0, HEIGHT), BackgroundColor3 = C.bg, BorderSizePixel = 0,
	Active = true, Visible = false,
}, gui)
round(panel, 10)
glow(panel, 10)
local uiScale = make("UIScale", { Scale = 1 }, panel)

local header = box(panel, 0, 0, WIDTH, 48, C.surface, 10)
box(header, 0, 36, WIDTH, 12, C.surface) -- squares off the bottom corners
local logo = box(header, 10, 8, 32, 32, Color3.fromRGB(25, 36, 54), 8)
stroke(logo, C.blue, 2, 0.1)
local logoHalo = box(logo, -3, -3, 0, 0, nil, 11)
logoHalo.Size = UDim2.new(1, 6, 1, 6)
stroke(logoHalo, C.blue, 3, 0.75)
label(logo, "X", 16, Color3.fromRGB(190, 210, 255), BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0)).TextXAlignment = Enum.TextXAlignment.Center
label(header, "XennSafeMode", 17, C.text, BOLD, UDim2.new(0, 52, 0, 7), UDim2.new(0, 220, 0, 20))
label(header, "made by X Team", 11, C.sub, REGULAR, UDim2.new(0, 52, 0, 27), UDim2.new(0, 220, 0, 14))

local function headerButton(offset)
	local b = make("TextButton", {
		Text = "", Position = UDim2.new(1, offset, 0, 10), Size = UDim2.new(0, 28, 0, 28),
		BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, header)
	round(b, 7)
	return b
end
local minBtn, closeBtn = headerButton(-74), headerButton(-38)
line(minBtn, 14, 14, 11, 2, C.text)
line(closeBtn, 14, 14, 14, 2, C.text, 45)
line(closeBtn, 14, 14, 14, 2, C.text, -45)

local divider = box(panel, 0, 48, WIDTH, 2, C.white)
make("UIGradient", { Color = ColorSequence.new(C.blue, C.purple) }, divider)

local sidebar = box(panel, 10, 58, 134, HEIGHT - 68, C.surface, 8)
local searchHolder = box(sidebar, 6, 6, 122, 28, C.raised, 7)
icons.search(box(searchHolder, 8, 7, 16, 16), C.sub)
local searchBox = make("TextBox", {
	Position = UDim2.new(0, 30, 0, 0), Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1,
	Text = "", PlaceholderText = "Search...", PlaceholderColor3 = C.sub, TextColor3 = C.text,
	TextSize = 12, Font = MEDIUM, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
}, searchHolder)

local content = make("ScrollingFrame", {
	Position = UDim2.new(0, 152, 0, 56), Size = UDim2.new(1, -160, 1, -64),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.blue,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, panel)
make("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, content)
make("UIPadding", {
	PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
	PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 5),
}, content)

local invPanel = make("TextLabel", { -- "Inventory values" list
	Visible = false, Position = UDim2.new(0, 18, 0, 126), Size = UDim2.new(0, 180, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.bg, BackgroundTransparency = 0.1,
	BorderSizePixel = 0, Active = true, Text = "", TextColor3 = C.text, TextSize = 12, Font = MEDIUM,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
}, gui)
round(invPanel, 8)
stroke(invPanel, C.blue, 1, 0.4)
make("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, invPanel)

-- ===== Dragging =====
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
		-- Touch reuses one input object; mouse movement arrives as a different one
		local isDrag
		if activeInput.UserInputType == Enum.UserInputType.Touch then
			isDrag = input == activeInput
		else
			isDrag = input.UserInputType == Enum.UserInputType.MouseMovement
		end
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

local collapsed = false
minBtn.MouseButton1Click:Connect(function()
	collapsed = not collapsed
	sidebar.Visible, content.Visible, divider.Visible = not collapsed, not collapsed, not collapsed
	panel.Size = UDim2.new(0, WIDTH, 0, collapsed and 48 or HEIGHT)
end)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)
makeDraggable(floatBtn, floatBtn, function() panel.Visible = not panel.Visible end)
makeDraggable(panel, header)
makeDraggable(invPanel, invPanel)

-- ===== Features =====
local showOptions = { "Name", "Rarity", "Income", "Mutation", "Size", "Weight", "Area" }
local showIdx = 1
local rarityOptions = { "Divine", "Eternal", "Secret", "Cosmic", "Mythic", "Legendary", "Epic", "Rare", "Uncommon", "Common", "All" }
local rarityIdx = 11
local mutOptions = { "None", "Silver", "Rainbow", "Golden", "All" }
local mutIdx = 5
local hopCategories = { "Least", "Most", "Random" }
local hopIdx = 1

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
	statsConn = RunService.Heartbeat:Connect(function()
		frames = frames + 1
	end)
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

-- Anti Knockback: cancels any sudden sideways speed spike (monsters, but also launch pads and dashes)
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
	if not on then
		if antiKnockConn then antiKnockConn:Disconnect() antiKnockConn = nil end
		return
	end
	if player.Character then dampen(player.Character) end
	if not charConn then
		charConn = track(player.CharacterAdded:Connect(dampen))
	end
end

-- ESP logic
local eggEspOn, guardEspOn, playerEspOn = false, false, false
local myPenOn, otherPenOn, invOn = false, false, false
local fixedSizeOn = true
local espFolder = Instance.new("Folder")
espFolder.Name = "XennESP"
espFolder.Parent = gui

local espMarks = {} -- [part] = { gui = BillboardGui, label = TextLabel }
local scanId = 0

-- Names are compared without spaces/underscores: "Income Per Second" == "IncomePerSecond"
local STAT_KEYS = {
	Rarity = { "rarity", "tier" },
	Income = { "persecond", "incomepersecond", "moneypersecond", "income" },
	Mutation = { "mutation", "mutations" },
	Size = { "size" },
	Weight = { "weight" },
	Area = { "area", "zone" },
}

local function plain(s) -- strips RichText tags
	return (tostring(s):gsub("<.->", ""))
end

local function normKey(s)
	return (s:lower():gsub("[%s_]", ""))
end

-- Field eggs in this game carry UG_REPLAY_BAKED_ID = "EggModels/<name>"
local function isFieldEgg(obj)
	local id = obj:GetAttribute("UG_REPLAY_BAKED_ID")
	return type(id) == "string" and string.sub(id, 1, 10) == "EggModels/"
end

local function eggName(obj)
	local id = obj:GetAttribute("UG_REPLAY_BAKED_ID")
	return type(id) == "string" and string.match(id, "([^/]+)$") or obj.Name
end

-- Looks in attributes, value objects and named TextLabels on the egg and inside it
local function getStat(obj, keys)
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
			if not incomeText and (t:find("/s%f[%A]") or t:find("income", 1, true)) then incomeText = value end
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
	if keys == STAT_KEYS.Income then return incomeText end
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
		-- whole words only, so "Common" no longer matches "Uncommon"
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

local function buildEspText(obj)
	local show = showOptions[showIdx]
	if show == "Name" then return eggName(obj) end
	if show == "Mutation" then
		local m = getMutations(obj)
		return #m > 0 and table.concat(m, ", ") or "None"
	end
	local value = getStat(obj, STAT_KEYS[show])
	if show == "Area" and value == nil then -- "..._Forest:Slot_004"
		value = string.match(obj.Name, "([^_]+):Slot")
	end
	if show == "Area" and value == nil then
		local p = obj.Parent
		while p and p ~= workspace and p.Name:lower():find("egg", 1, true) do p = p.Parent end
		if p and p ~= workspace then value = p.Name end
	end
	if value == nil then return "N/A" end
	if show == "Income" and type(value) == "number" then return tostring(value) .. "/s" end
	return plain(value)
end

local function hasIncome(obj)
	return obj:GetAttribute("IncomePerSecond") ~= nil or obj:GetAttribute("MoneyPerSecond") ~= nil
		or obj:FindFirstChild("Income Per Second") ~= nil or obj:FindFirstChild("IncomePerSecond") ~= nil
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

-- Models that only group other eggs (like "Eggs") get no label of their own
local function isEgg(obj)
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
	if isFieldEgg(obj) then return true end
	if hasIncome(obj) then return countModels(obj, eggLike) < 2 end
	return eggLike(obj) and countModels(obj, eggLike) == 0
end

local function isGuard(obj)
	return obj:IsA("Model") and guardLike(obj) and countModels(obj, guardLike) == 0
end

local function partOf(obj)
	if obj:IsA("BasePart") then return obj end
	return (obj:IsA("Model") and obj.PrimaryPart) or obj:FindFirstChildWhichIsA("BasePart", true)
end

local function insideAny(obj, set)
	local p = obj.Parent
	while p do
		if set[p] then return true end
		p = p.Parent
	end
	return false
end

-- This game draws pets as ClientRenderedAssets/<UserId>_<id>/Data/PerSecond ("$348B/s")
local function penAssets()
	local list = {}
	local folder = workspace:FindFirstChild("ClientRenderedAssets")
	if folder then
		for _, asset in ipairs(folder:GetChildren()) do
			local owner = string.match(asset.Name, "^(%d+)_")
			if owner then
				table.insert(list, { asset = asset, mine = owner == string.format("%d", player.UserId) })
			end
		end
	end
	return list
end

local function assetValue(asset)
	local shown = asset:FindFirstChild("PerSecond", true)
	local value = shown and shown:IsA("TextLabel") and shown.Text or getStat(asset, STAT_KEYS.Income)
	return value and plain(value) or nil
end

local function assetName(asset)
	for _, d in ipairs(asset:GetDescendants()) do
		if d:IsA("TextLabel") and string.find(string.lower(d.Name), "name", 1, true) and d.Text ~= "" then
			return plain(d.Text)
		end
	end
	return "Pet"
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
	-- Fixed Size ON: same size at any distance. OFF: shrinks with distance.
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

	if eggEspOn or guardEspOn then
		local eggs = {}
		for i, obj in ipairs(workspace:GetDescendants()) do
			if i % 3000 == 0 then -- spread big maps over several frames
				task.wait()
				if myScan ~= scanId then return end
			end
			if eggEspOn and isEgg(obj) and not insideAny(obj, eggs) then
				eggs[obj] = true
				local part = partOf(obj)
				if part and matchesFilter(obj) then
					wanted[part] = { buildEspText(obj), Color3.fromRGB(92, 245, 145) }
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

	if myPenOn or otherPenOn then
		for _, entry in ipairs(penAssets()) do
			if (entry.mine and myPenOn) or (not entry.mine and otherPenOn) then
				local part = partOf(entry.asset)
				if part then
					local color = entry.mine and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(255, 150, 80)
					wanted[part] = { assetValue(entry.asset) or "No value", color }
				end
			end
		end
	end

	-- update labels in place (no flicker)
	for part, mark in pairs(espMarks) do
		if not wanted[part] then
			mark.gui:Destroy()
			espMarks[part] = nil
		end
	end
	for part, info in pairs(wanted) do showMark(part, info[1], info[2]) end
end

local UNITS = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
local function toNumber(text) -- "$348B/s" -> 348000000000
	local digits, unit = string.match((string.gsub(text, ",", "")), "([%d%.]+)%s*(%a*)")
	local number = tonumber(digits)
	if not number or unit == "" then return number end
	for i, name in ipairs(UNITS) do
		if string.lower(name) == string.lower(unit) then return number * 1000 ^ i end
	end
	return nil
end

local function short(number)
	local i = 0
	while number >= 1000 and i < #UNITS do number, i = number / 1000, i + 1 end
	return (string.gsub(string.format("%.1f", number), "%.0$", "")) .. (UNITS[i] or "")
end

local function refreshInventory()
	invPanel.Visible = invOn
	if not invOn then return end
	local rows = {}
	local function add(name, value)
		if value then table.insert(rows, { name = name, value = value, number = toNumber(value) }) end
	end
	for _, entry in ipairs(penAssets()) do
		if entry.mine then add(assetName(entry.asset), assetValue(entry.asset)) end
	end
	local holders = { player:FindFirstChild("Backpack"), player.Character }
	for i = 1, 2 do
		if holders[i] then
			for _, tool in ipairs(holders[i]:GetChildren()) do
				if tool:IsA("Tool") then
					local value = getStat(tool, STAT_KEYS.Income)
					add(tool.Name, value and plain(value))
				end
			end
		end
	end
	table.sort(rows, function(a, b) return (a.number or 0) > (b.number or 0) end)
	local out, total, complete = { "Your values (" .. #rows .. ")" }, 0, true
	for i, row in ipairs(rows) do
		if row.number then total = total + row.number else complete = false end
		if i <= 8 then table.insert(out, row.value .. "   " .. row.name) end
	end
	if #rows == 0 then table.insert(out, "No $/s values found yet") end
	if #rows > 8 then table.insert(out, "+" .. (#rows - 8) .. " more") end
	if #rows > 0 and complete then table.insert(out, "Total: $" .. short(total) .. "/s") end
	invPanel.Text = table.concat(out, "\n")
end

local function anyOn()
	return eggEspOn or guardEspOn or playerEspOn or myPenOn or otherPenOn or invOn
end

local function refreshAll()
	refreshEsp()
	refreshInventory()
end

-- Refresh while something is on, so newly spawned/updated objects appear
local espRefreshRunning = false
local function ensureEspRefresh()
	if espRefreshRunning then return end
	espRefreshRunning = true
	task.spawn(function()
		while anyOn() do
			task.wait(2)
			if not gui.Parent then break end
			local ok, err = pcall(refreshAll)
			if not ok then warn("ESP refresh failed: " .. tostring(err)) end
		end
		espRefreshRunning = false
	end)
end

local function refreshAndSchedule()
	refreshAll()
	if anyOn() then ensureEspRefresh() end
end

local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local serverInfo, hopStatus
local function setStatus(msg)
	if hopStatus then hopStatus.Text = msg end
end

local function updateServerInfo(leaving)
	local count = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= leaving then count = count + 1 end
	end
	local job = game.JobId
	if job == "" then job = "Local" end
	local shortId = string.sub(job, 1, 12)
	if #job > 12 then shortId = shortId .. "..." end
	serverInfo.Text = "Players: " .. tostring(count) .. "  |  ID: " .. shortId
end

local function hopServer()
	local placeId = game.PlaceId
	local cat = hopCategories[hopIdx]
	local sort = (cat == "Most") and "Desc" or "Asc"
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", placeId, sort)
	setStatus("Looking for a server...")
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or not body then setStatus("Server list request failed") return end
	local decodeOk, data = pcall(function()
		return HttpService:JSONDecode(body)
	end)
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

-- Collects where this game keeps its data, so features can be matched to it
local function describe(obj)
	local info = {}
	for k, v in pairs(obj:GetAttributes()) do table.insert(info, k .. "=" .. tostring(v)) end
	if obj:IsA("ValueBase") then table.insert(info, "Value=" .. tostring(obj.Value)) end
	if obj:IsA("TextLabel") then table.insert(info, "Text=" .. plain(obj.Text)) end
	return obj.ClassName .. " " .. obj:GetFullName() .. " {" .. table.concat(info, ", ") .. "}"
end

local function dumpInside(lines, root, limit)
	if not root then return end
	table.insert(lines, describe(root))
	local count = 0
	for _, d in ipairs(root:GetDescendants()) do
		if count >= limit then break end
		if d:IsA("TextLabel") or d:IsA("ValueBase") or next(d:GetAttributes()) then
			table.insert(lines, describe(d))
			count = count + 1
		end
	end
end

local function gameReport()
	local mine, others, myAsset, egg, guards = 0, 0, nil, nil, {}
	for _, entry in ipairs(penAssets()) do
		if entry.mine then
			mine = mine + 1
			myAsset = myAsset or entry.asset
		else
			others = others + 1
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if not egg and isFieldEgg(obj) then egg = obj end
		if #guards < 5 and guardLike(obj) then table.insert(guards, describe(obj)) end
	end
	local lines = { "Pets drawn: mine=" .. mine .. " others=" .. others, "-- my pet" }
	dumpInside(lines, myAsset, 20)
	table.insert(lines, "-- field egg")
	dumpInside(lines, egg, 20)
	table.insert(lines, "-- guards")
	for _, text in ipairs(guards) do table.insert(lines, text) end
	table.insert(lines, "-- backpack")
	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		for i, tool in ipairs(backpack:GetChildren()) do
			if i > 5 then break end
			dumpInside(lines, tool, 8)
		end
	end
	return table.concat(lines, "\n")
end

-- Turns everything off ("Destroy hub", or running the script again)
local function shutdown()
	eggEspOn, guardEspOn, playerEspOn, myPenOn, otherPenOn, invOn = false, false, false, false, false, false
	scanId = scanId + 1
	setStats(false)
	setAntiKnock(false)
	if promptEnabled then
		promptEnabled = false
		applyPrompts()
	end
	for _, conn in ipairs(connections) do conn:Disconnect() end
end
make("BindableFunction", { Name = "Cleanup", OnInvoke = shutdown }, gui)

-- ===== Cards =====
local items, order = {}, 0

local function addItem(obj, tab, text, isHeader)
	order = order + 1
	obj.LayoutOrder = order
	obj.Parent = content
	table.insert(items, { obj = obj, tab = tab, text = string.lower(text), header = isHeader })
end

local function card(tab, title, desc, height, titleY)
	height = height or 50
	local c = make("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = C.surface, BorderSizePixel = 0,
	})
	round(c, 8)
	stroke(c, tab == "Settings" and C.blue or C.line, 1, tab == "Settings" and 0.4 or 0)
	local y = titleY or (desc and 8) or math.floor(height / 2) - 9
	label(c, title, 13, C.text, BOLD, UDim2.new(0, 13, 0, y), UDim2.new(1, desc and -70 or -120, 0, 18))
	local descLabel
	if desc then
		descLabel = label(c, desc, 11, C.sub, REGULAR, UDim2.new(0, 13, 0, 27), UDim2.new(1, -62, 0, 15))
	end
	addItem(c, tab, title .. " " .. (desc or ""))
	return c, descLabel
end

local function chip(parent, text) -- value button on the right of a card
	local value = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -11, 0.5, 0), Size = UDim2.new(0, 92, 0, 24),
		BackgroundColor3 = C.raised, BorderSizePixel = 0, Text = text, TextColor3 = C.text, TextSize = 11, Font = BOLD,
	}, parent)
	round(value, 6)
	stroke(value, C.blue, 1, 0.65)
	return value
end

local function toggleCard(tab, title, desc, on, onChange)
	local c = card(tab, title, desc)
	local rail = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -13, 0.5, 0),
		Size = UDim2.new(0, 36, 0, 20), BorderSizePixel = 0,
	}, c)
	round(rail, "full")
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 14, 0, 14), BorderSizePixel = 0,
	}, rail)
	round(knob, "full")
	local function paint()
		rail.BackgroundColor3 = on and C.blue or C.raised
		knob.BackgroundColor3 = on and C.white or C.sub
		knob.Position = UDim2.new(0, on and 19 or 3, 0.5, 0)
	end
	paint()
	c.MouseButton1Click:Connect(function()
		on = not on
		paint()
		onChange(on)
	end)
end

local function cycleCard(tab, title, options, index, onChange)
	local c = card(tab, title, nil, 40)
	local value = chip(c, options[index])
	c.MouseButton1Click:Connect(function()
		index = index % #options + 1
		value.Text = options[index]
		onChange(index)
	end)
end

local function actionCard(tab, title, desc, onClick)
	local c, descLabel = card(tab, title, desc)
	local arrow = box(c, 0, 0, 12, 12)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -13, 0.5, 0)
	line(arrow, 6, 3, 8, 2, C.blue, 45)
	line(arrow, 6, 9, 8, 2, C.blue, -45)
	c.MouseButton1Click:Connect(onClick)
	return descLabel
end

local function sliderCard(tab, title, min, max, value, onRelease)
	local c = card(tab, title, nil, 52, 8)
	local number = label(c, "", 12, C.blue, BOLD, UDim2.new(1, -63, 0, 8), UDim2.new(0, 50, 0, 18))
	number.TextXAlignment = Enum.TextXAlignment.Right
	local rail = make("Frame", {
		Position = UDim2.new(0, 13, 0, 36), Size = UDim2.new(1, -26, 0, 5),
		BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, c)
	round(rail, "full")
	local fill = make("Frame", { BackgroundColor3 = C.blue, BorderSizePixel = 0 }, rail)
	round(fill, "full")
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 13, 0, 13),
		BackgroundColor3 = C.white, BorderSizePixel = 0,
	}, rail)
	round(knob, "full")
	local function show(v)
		value = v
		local ratio = (v - min) / (max - min)
		number.Text = tostring(v)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
	end
	show(value)

	local finger
	local function follow(x)
		local ratio = math.max(0, math.min(1, (x - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X)))
		show(math.floor(min + (max - min) * ratio + 0.5))
	end
	c.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if not finger and (kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1) then
			finger = input
			content.ScrollingEnabled = false
			follow(input.Position.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if finger and (input == finger or input.UserInputType == Enum.UserInputType.MouseMovement) then
			follow(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if finger and (input == finger or input.UserInputType == Enum.UserInputType.MouseButton1) then
			finger = nil
			content.ScrollingEnabled = true
			onRelease(value) -- applied on release so the slider doesn't move under your finger
		end
	end))
end

-- Player
toggleCard("Player", "Inventory values", "Show pet and egg values", false, function(on) invOn = on refreshAndSchedule() end)
toggleCard("Player", "Instant prompts", "Zero hold duration", false, function(on) promptEnabled = on applyPrompts() end)
toggleCard("Player", "Anti knockback", "Cancels sudden pushes", false, setAntiKnock)
toggleCard("Player", "FPS and ping", "Counter at the top right", false, setStats)

-- ESP
toggleCard("ESP", "Egg ESP", "See eggs through walls", false, function(on) eggEspOn = on refreshAndSchedule() end)
cycleCard("ESP", "Egg label shows", showOptions, showIdx, function(i) showIdx = i refreshAndSchedule() end)
cycleCard("ESP", "Rarity filter", rarityOptions, rarityIdx, function(i) rarityIdx = i refreshAndSchedule() end)
cycleCard("ESP", "Mutation filter", mutOptions, mutIdx, function(i) mutIdx = i refreshAndSchedule() end)
toggleCard("ESP", "Fixed size labels", "Same size at any distance", true, function(on) fixedSizeOn = on refreshAndSchedule() end)
toggleCard("ESP", "Guard ESP", "Marks guards", false, function(on) guardEspOn = on refreshAndSchedule() end)
toggleCard("ESP", "Player ESP", "Names above players", false, function(on) playerEspOn = on refreshAndSchedule() end)
toggleCard("ESP", "My pet values", "$/s above your pets", false, function(on) myPenOn = on refreshAndSchedule() end)
toggleCard("ESP", "Other pet values", "$/s above other players' pets", false, function(on) otherPenOn = on refreshAndSchedule() end)

-- Server
local _, infoLabel = card("Server", "This server", " ")
serverInfo = infoLabel
cycleCard("Server", "Hop category", hopCategories, hopIdx, function(i) hopIdx = i end)

local hopping = false
hopStatus = actionCard("Server", "Hop server", "Move to another server", function()
	if hopping then return end
	hopping = true
	local ok, err = pcall(hopServer)
	if not ok then setStatus("Hop failed: " .. tostring(err)) end
	hopping = false
end)

local rejoinStatus
rejoinStatus = actionCard("Server", "Rejoin", "Reconnect to this server", function()
	rejoinStatus.Text = "Rejoining..."
	local ok, err = pcall(function()
		if game.JobId == "" or #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, player)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
		end
	end)
	if not ok then rejoinStatus.Text = "Rejoin failed: " .. tostring(err) end
end)

local copyStatus
copyStatus = actionCard("Server", "Copy game info", "Helps finish the value features", function()
	local report = gameReport()
	print(report)
	if setclipboard then
		setclipboard(report)
		copyStatus.Text = "Copied. Paste it in the chat"
	else
		copyStatus.Text = "Printed. Type /console to see it"
	end
end)

updateServerInfo()
track(Players.PlayerAdded:Connect(function() updateServerInfo() end))
track(Players.PlayerRemoving:Connect(updateServerInfo))
track(TeleportService.TeleportInitFailed:Connect(function(plr, _, message)
	if plr == player then setStatus("Teleport failed: " .. tostring(message)) end
end))

-- Settings
addItem(label(nil, "HUB", 11, C.blue, BOLD, UDim2.new(), UDim2.new(1, 0, 0, 15)), "Settings", "hub", true)
sliderCard("Settings", "Menu size", 70, 135, 100, function(v) uiScale.Scale = v / 100 end)

local toggleKey, waitingForKey = Enum.KeyCode.RightShift, false
local keyCard = card("Settings", "Toggle key", nil, 40)
local keyChip = chip(keyCard, "RightShift")
keyCard.MouseButton1Click:Connect(function()
	waitingForKey = true
	keyChip.Text = "Press a key"
end)
track(UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if waitingForKey then
		waitingForKey, toggleKey = false, input.KeyCode
		keyChip.Text = input.KeyCode.Name
	elseif input.KeyCode == toggleKey and not UserInputService:GetFocusedTextBox() then
		panel.Visible = not panel.Visible
	end
end))

actionCard("Settings", "Destroy hub", "Closes the hub and turns off every function", function()
	shutdown()
	gui:Destroy()
end)

-- ===== Tabs and search =====
local tabs, activeTab = {}, "Player"

local function refreshView()
	local query = string.lower(searchBox.Text)
	for _, item in ipairs(items) do
		if query == "" then
			item.obj.Visible = item.tab == activeTab
		else
			item.obj.Visible = not item.header and string.find(item.text, query, 1, true) ~= nil
		end
	end
	content.CanvasPosition = Vector2.new(0, 0)
end

local function selectTab(name)
	activeTab = name
	for tabName, paint in pairs(tabs) do paint(tabName == name) end
	searchBox.Text = ""
	refreshView()
end

local function tabButton(name, y, icon)
	local b = make("TextButton", {
		Text = "", AutoButtonColor = false, Position = UDim2.new(0, 6, 0, y), Size = UDim2.new(1, -12, 0, 30),
		BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, sidebar)
	round(b, 7)
	local marker = box(b, 4, 8, 3, 14, C.blue, 2)
	local iconHolder = box(b, 14, 7, 16, 16)
	icons[icon](iconHolder, C.sub)
	local text = label(b, name, 13, C.sub, BOLD, UDim2.new(0, 38, 0, 0), UDim2.new(1, -40, 1, 0))
	tabs[name] = function(selected)
		b.BackgroundTransparency = selected and 0 or 1
		marker.Visible = selected
		text.TextColor3 = selected and C.text or C.sub
		recolor(iconHolder, selected and C.blue or C.sub, selected and C.raised or C.surface)
	end
	b.MouseButton1Click:Connect(function() selectTab(name) end)
end

tabButton("Player", 42, "wrench")
tabButton("ESP", 76, "eye")
tabButton("Server", 110, "server")
tabButton("Settings", 144, "gear")
searchBox:GetPropertyChangedSignal("Text"):Connect(refreshView)
selectTab("Player")

print("XennSafeMode loaded")
