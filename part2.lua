-- Part 2 continues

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
		lbl.Text = "No replicated egg/pet data found for [" .. activeFilter .. "].

Cards are ready with Size, Weight, Image & $/s slots."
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
		local mutText = #item.mutations > 0 and table.concat(item.mutations, "
") or item.state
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
		metaLbl.Text = string.format("W:%s  S:%s  •  %s", item.weight, item.size, item.rarity)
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
	sortBtn.Text = sortModes[sortIdx] .. " ▾"
	renderCards()
end)

multBtn.MouseButton1Click:Connect(function()
	multIdx = (multIdx % #multModes) + 1
	multBtn.Text = multModes[multIdx].label .. " ▾"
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
	statsLabel.Text = "FPS: --
Ping: --"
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
			statsLabel.Text = "FPS: " .. fps .. "
Ping: " .. ping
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

end)
if not ok then
	warn("XennSafeMode error: " .. tostring(err))
end
