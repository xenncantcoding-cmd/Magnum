-- XennSafeMode (Delta) - made by X Team
-- For "Auto Load Script": save this file as xenn_hub.lua in Delta's Workspace folder.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui", 15)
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
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.Parent = playerGui

-- Settings are saved so they come back after a rejoin or server hop
local SETTINGS_FILE, SCRIPT_FILE = "xenn_settings.json", "xenn_hub.lua"
local saved = {}
pcall(function()
	if isfile and isfile(SETTINGS_FILE) then saved = HttpService:JSONDecode(readfile(SETTINGS_FILE)) end
end)
if type(saved) ~= "table" then saved = {} end
local function save(key, value)
	saved[key] = value
	pcall(function() writefile(SETTINGS_FILE, HttpService:JSONEncode(saved)) end)
end

local flags = {} -- which features are switched on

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

function icons.monitor(p, c)
	stroke(box(p, 1, 2, 14, 10, nil, 2), c, 1.5)
	line(p, 8, 15, 9, 2, c)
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
-- the box covers the whole field, so one tap anywhere on it starts typing
local searchBox = make("TextBox", {
	Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
	Text = "", PlaceholderText = "Search...", PlaceholderColor3 = C.sub, TextColor3 = C.text,
	TextSize = 12, Font = MEDIUM, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
}, searchHolder)
make("UIPadding", { PaddingLeft = UDim.new(0, 30), PaddingRight = UDim.new(0, 4) }, searchBox)
searchBox.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then searchBox:CaptureFocus() end
end)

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

local invPanel = make("TextLabel", { -- "Your values" summary
	Visible = false, Position = UDim2.new(0, 18, 0, 126), Size = UDim2.new(0, 230, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.bg, BackgroundTransparency = 0.1,
	BorderSizePixel = 0, Active = true, Text = "", TextColor3 = C.text, TextSize = 12, Font = MEDIUM,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
}, gui)
round(invPanel, 8)
stroke(invPanel, C.blue, 1, 0.4)
make("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, invPanel)
makeDraggable(invPanel, invPanel)

-- ===== Reading the game's data =====
local RARITIES = { "Divine", "Eternal", "Secret", "Cosmic", "Mythic", "Legendary", "Epic", "Rare", "Uncommon", "Common" }
local MUTATIONS = { "None", "Silver", "Rainbow", "Golden" }
local SHOW = { "Icon", "Name", "Rarity", "Value", "Mutation", "Size", "Weight", "Area" }
local RARITY_HEX = {
	Divine = "#ffd93b", Eternal = "#ff8cf5", Secret = "#f2f2f2", Cosmic = "#a44dff", Mythic = "#ff3b4e",
	Legendary = "#ffa31a", Epic = "#d24dff", Rare = "#2e90ff", Uncommon = "#3fe060", Common = "#bdbdbd",
}
local MUTATION_HEX = { golden = "#ffcf3f", silver = "#d6dce6", rainbow = "#ff80c8" }

local Data = {}
do
	local UNITS = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No" }
	local function plain(s) return (tostring(s):gsub("<.->", "")) end

	-- word order does not matter: "Arctic + Frostbite Prismare (9,480Kg)" == "arctic frostbite prismare"
	local normCache, normCount = {}, 0
	local function norm(s)
		local key = normCache[s]
		if key then return key end
		local text = plain(s):lower():gsub("%b()", " "):gsub("%b[]", " "):gsub("[%d%.,]+%s*k?kg", " ")
		local words = {}
		for word in text:gmatch("[%a']+") do words[#words + 1] = word end
		table.sort(words)
		key = table.concat(words, " ")
		if normCount > 4000 then normCache, normCount = {}, 0 end
		normCache[s], normCount = key, normCount + 1
		return key
	end

	local function toNumber(v) -- 5, "$121/s", "$1.5M/s", "x5.98"
		if type(v) == "number" then return v end
		if type(v) ~= "string" then return nil end
		local digits, unit = plain(v):gsub(",", ""):match("([%d%.]+)%s*(%a*)")
		local number = tonumber(digits)
		if not number or unit == "" then return number end
		for i, name in ipairs(UNITS) do
			if name:lower() == unit:lower() then return number * 1000 ^ i end
		end
		return nil
	end

	local function weightOf(v) -- 983, "983Kg", "5.34Kkg", "Name (9,480Kg)"
		if type(v) == "number" then return v end
		if type(v) ~= "string" then return nil end
		local digits, k = plain(v):lower():gsub(",", ""):match("([%d%.]+)%s*(k?)kg")
		local number = tonumber(digits)
		if number and k == "k" then number = number * 1000 end
		return number
	end

	local function short(n)
		local i = 0
		while n >= 1000 and i < #UNITS do n, i = n / 1000, i + 1 end
		local text = string.format(n >= 100 and "%.0f" or n >= 10 and "%.1f" or "%.2f", n)
		if text:find("%.") then text = text:gsub("0+$", ""):gsub("%.$", "") end
		return text .. (UNITS[i] or "")
	end

	local function asRarity(v)
		if type(v) ~= "string" then return nil end
		local low = plain(v):lower()
		for _, r in ipairs(RARITIES) do
			if low == r:lower() then return r end
		end
	end

	-- Rarities read from your screenshots; live pet labels in the server override these
	local speciesRarity, speciesIcon, aliases = {}, {}, {}
	for rarity, names in pairs({
		Common = "Dog|Chicken|Frog|Jerboa",
		Uncommon = "Bird|Catfish|Fennec",
		Rare = "Turtle|Toucan|Chimpanzee|Penguin|Lava Gecko|Parrotfish|Dodo",
		Epic = "Trulimero Trulicina|Swordfish|Centapede|Crane",
		Legendary = "Polar Bear|Flaming Bull|Shark|Pterodactyl|Spark Pug|Cosmic Gecko|Salamander|Crustacia|Spideron|Light Dove|Prism Gecko|Bloomfin|Flurry Hare",
		Mythic = "Sabertooth Tiger|Red Panda|Winged Lamb|Petal Beetle|Bloomspire|Vexlet|Tundra Ox|Cosmic Gorilla",
		Cosmic = "Bronto|Stormbreaker Rhino|Rhinotaur|Mantaris|Astral Jackalope|Glacier Elk",
		Secret = "Cerberus",
		Eternal = "Boreal Coil|Pegasus|Phoenix|Pinecrest Turtle",
		Divine = "King Prismtusk",
	}) do
		for name in names:gmatch("[^|]+") do speciesRarity[norm(name)] = rarity end
	end

	local nodeCache = setmetatable({}, { __mode = "k" })
	local function dataNodes(model) -- only the parts of a model that can carry data
		local c = nodeCache[model]
		if not c or tick() - c.t > 10 then
			local list = {}
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("TextLabel") or d:IsA("ValueBase") or next(d:GetAttributes()) ~= nil then
					list[#list + 1] = d
				end
			end
			c = { t = tick(), list = list }
			nodeCache[model] = c
		end
		return c.list
	end

	local function absorb(found, name, value)
		if value == nil or value == "" then return end
		local key = tostring(name):lower():gsub("[%s_]", "")
		if found[key] == nil then found[key] = value end
	end

	local function absorbText(found, name, text)
		text = plain(text)
		local low = text:lower()
		if low:find("/s%f[%A]") then
			absorb(found, "persecond", text)
		elseif low:find("%d%s*k?kg") then
			absorb(found, "weight", text)
		elseif low:find("^x%d") then
			absorb(found, "sizemultiplier", text)
		elseif low == "ready" or low:find("^%d+[dhms]%f[%A]") then
			absorb(found, "time", text)
		end
		if asRarity(text) then absorb(found, "rarity", text) end
		absorb(found, name, text)
	end

	local function readInfo(model)
		local found = {}
		for k, v in pairs(model:GetAttributes()) do absorb(found, k, v) end
		for _, d in ipairs(dataNodes(model)) do
			for k, v in pairs(d:GetAttributes()) do absorb(found, k, v) end
			if d:IsA("ValueBase") then
				absorb(found, d.Name, d.Value)
			elseif d:IsA("TextLabel") then
				absorbText(found, d.Name, d.Text)
			end
		end
		return found
	end

	-- The game may keep egg details only in a client table. With getgc, find tables keyed by slot/egg id.
	local registries, known, attempts = {}, {}, {}
	local function keysFor(model)
		local name = model.Name
		local keys = { name }
		local slot = name:match("([^_]+:Slot_%d+)$")
		if slot then keys[#keys + 1] = slot end
		local guid = name:match("^%d+_(%x+)$")
		if guid then keys[#keys + 1] = guid end
		return keys
	end

	local function searchMemory(kind, models, force)
		local state = attempts[kind] or { count = 0, last = -100 }
		attempts[kind] = state
		if not getgc or #models == 0 then return end
		if not force and (state.done or state.count >= 3 or tick() - state.last < 15) then return end
		state.count, state.last = state.count + 1, tick()
		local keys = {}
		for i = 1, math.min(3, #models) do
			for _, k in ipairs(keysFor(models[i])) do keys[#keys + 1] = k end
		end
		pcall(function()
			for _, t in ipairs(getgc(true)) do
				if type(t) == "table" and #registries < 8 then
					for _, k in ipairs(keys) do
						if type(rawget(t, k)) == "table" then
							state.done = true
							if not known[t] then
								known[t] = true
								table.insert(registries, t)
							end
							break
						end
					end
				end
			end
		end)
	end

	local function memoryEntry(model, found)
		local any = false
		for _, registry in ipairs(registries) do
			for _, k in ipairs(keysFor(model)) do
				local entry = rawget(registry, k)
				if type(entry) == "table" then
					any = true
					for ek, ev in next, entry do
						if type(ek) == "string" then
							if type(ev) ~= "table" then
								absorb(found, ek, ev)
							elseif ek:lower():find("mutation") then
								local list = {}
								for mk, mv in next, ev do
									if type(mv) == "string" then list[#list + 1] = mv
									elseif mv == true then list[#list + 1] = tostring(mk) end
								end
								absorb(found, "mutations", table.concat(list, ", "))
							else
								for sk, sv in next, ev do
									if type(sk) == "string" and type(sv) ~= "table" then absorb(found, sk, sv) end
								end
							end
						end
					end
				end
			end
		end
		return any
	end

	local function bakedName(obj)
		local id = obj:GetAttribute("UG_REPLAY_BAKED_ID")
		if type(id) == "string" and id:sub(1, 10) == "EggModels/" then return id:sub(11) end
	end

	local function pretty(name)
		return (name:gsub("(%l)(%u)", "%1 %2"):gsub("%s+Egg$", ""))
	end

	local function eggInfo(model)
		local found = readInfo(model)
		local inMemory = memoryEntry(model, found)
		local baked = bakedName(model) or model.Name
		local name = aliases[norm(baked)] or pretty(baked)
		local mutations = {}
		local listed = found.mutations or found.mutation
		if type(listed) == "string" then
			for part in plain(listed):gmatch("[^,+|]+") do
				part = part:match("^%s*(.-)%s*$")
				local low = part:lower()
				if part ~= "" and low ~= "none" and low ~= "normal" then mutations[#mutations + 1] = part end
			end
		end
		for _, kind in ipairs({ "golden", "silver", "rainbow" }) do
			if found[kind] == true then mutations[#mutations + 1] = kind end
		end
		return {
			name = name,
			rarity = asRarity(found.rarity) or asRarity(found.odds) or speciesRarity[norm(name)] or speciesRarity[norm(baked)],
			value = toNumber(found.persecond or found.incomepersecond or found.moneypersecond or found.cashpersecond or found.income or found.earnings),
			weight = weightOf(found.weight or found.kg),
			size = toNumber(found.sizemultiplier or found.scale or found.sizescale or found.size),
			mutations = mutations,
			mutationKnown = inMemory or #mutations > 0 or listed ~= nil,
			area = type(found.area) == "string" and found.area or model.Name:match("([^_]+):Slot"),
			time = type(found.time) == "string" and found.time or nil,
			icon = type(found.icon) == "string" and found.icon or type(found.image) == "string" and found.image or speciesIcon[norm(name)],
		}
	end

	local function learnPets() -- pets show their real name and rarity; remember them per animal
		local folder = workspace:FindFirstChild("ClientRenderedAssets")
		if not folder then return end
		for _, pet in ipairs(folder:GetChildren()) do
			local id = pet:GetAttribute("UG_REPLAY_BAKED_ID")
			local data = type(id) == "string" and pet:FindFirstChild("Data")
			if data then
				local odds, display = data:FindFirstChild("Odds"), data:FindFirstChild("DisplayName")
				local model = id:match("([^/]+)$")
				local rarity = odds and odds:IsA("TextLabel") and asRarity(odds.Text)
				local text = display and display:IsA("TextLabel") and plain(display.Text)
				if text and text ~= "" and not text:find("+", 1, true) then aliases[norm(model)] = text end
				if rarity then
					speciesRarity[norm(model)] = rarity
					if text and text ~= "" then speciesRarity[norm(text)] = rarity end
				end
			end
		end
	end

	Data.plain, Data.norm, Data.toNumber, Data.weightOf, Data.short = plain, norm, toNumber, weightOf, short
	Data.readInfo, Data.eggInfo, Data.bakedName, Data.pretty = readInfo, eggInfo, bakedName, pretty
	Data.learnPets, Data.searchMemory, Data.keysFor = learnPets, searchMemory, keysFor
	Data.registries, Data.speciesIcon = registries, speciesIcon
end

-- ===== ESP =====
local function allOf(list)
	local set = {}
	for _, name in ipairs(list) do set[name] = true end
	return set
end
local sel = {
	show = type(saved.show) == "table" and saved.show or allOf(SHOW),
	rarities = type(saved.rarities) == "table" and saved.rarities or allOf(RARITIES),
	mutations = type(saved.mutations) == "table" and saved.mutations or allOf(MUTATIONS),
}
local MIN_STEPS = { 0, 1, 10, 100, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12, 1e13 }
local espSettings = { minStep = saved.minStep or 1, size = saved.espSize or 100, fixed = saved.fixedSize ~= false }

local Esp = {}
do
	local folder = Instance.new("Folder")
	folder.Name = "XennESP"
	folder.Parent = gui
	local marks = {} -- [part] = { gui, text, icon }

	local function partOf(obj)
		if obj:IsA("BasePart") then return obj end
		return (obj:IsA("Model") and obj.PrimaryPart) or obj:FindFirstChildWhichIsA("BasePart", true)
	end

	function Esp.fieldEggs() -- Workspace.AreaEggSlotsClient
		local list = {}
		local root = workspace:FindFirstChild("AreaEggSlotsClient")
		if root then
			for _, child in ipairs(root:GetChildren()) do
				if Data.bakedName(child) then
					list[#list + 1] = child
				else
					for _, inner in ipairs(child:GetChildren()) do
						if Data.bakedName(inner) then list[#list + 1] = inner end
					end
				end
			end
		end
		return list
	end

	function Esp.placedEggs() -- Workspace.PlacedEggRenders.<UserId>_<id>
		local list = {}
		local root = workspace:FindFirstChild("PlacedEggRenders")
		if root then
			for _, child in ipairs(root:GetChildren()) do
				local owner = child.Name:match("^(%d+)_")
				if owner then list[#list + 1] = { model = child, owner = tonumber(owner) } end
			end
		end
		return list
	end

	local function font(hex, text) return '<font color="' .. hex .. '">' .. text .. "</font>" end
	local function escape(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

	-- Filters only hide an egg when the needed fact is known
	local function passes(info)
		if info.rarity and not sel.rarities[info.rarity] then return false end
		if info.mutationKnown then
			local special, allowed = false, false
			for _, m in ipairs(info.mutations) do
				for _, kind in ipairs({ "Silver", "Rainbow", "Golden" }) do
					if m:lower():find(kind:lower(), 1, true) then
						special = true
						allowed = allowed or sel.mutations[kind] == true
					end
				end
			end
			if special and not allowed then return false end
			if not special and not sel.mutations.None then return false end
		end
		local minimum = MIN_STEPS[espSettings.minStep] or 0
		return not (minimum > 0 and info.value and info.value < minimum)
	end

	local function eggText(info, kind, owner)
		local show, lines = sel.show, {}
		if show.Mutation and #info.mutations > 0 then
			local parts = {}
			for _, m in ipairs(info.mutations) do
				parts[#parts + 1] = font(MUTATION_HEX[m:lower()] or "#ffffff", escape(m:upper()))
			end
			lines[#lines + 1] = table.concat(parts, "  ")
		end
		local color = info.rarity and RARITY_HEX[info.rarity] or "#ffffff"
		if show.Name then
			local name = font(color, escape(info.name))
			if espSettings.fixed then
				name = '<font size="' .. math.floor(15 * espSettings.size / 100) .. '">' .. name .. "</font>"
			end
			lines[#lines + 1] = name
		end
		local row = {}
		if show.Rarity and info.rarity then row[#row + 1] = font(color, info.rarity) end
		if show.Value and info.value then row[#row + 1] = font("#7dff86", "$" .. Data.short(info.value) .. "/s") end
		if show.Size and info.size then row[#row + 1] = "x" .. string.format("%.2f", info.size) end
		if show.Weight and info.weight then
			row[#row + 1] = info.weight >= 1000 and string.format("%.2fKkg", info.weight / 1000) or string.format("%.0fkg", info.weight)
		end
		if kind == "field" then
			if show.Area and info.area then row[#row + 1] = escape(info.area) end
		else
			if info.time then row[#row + 1] = info.time:lower() == "ready" and font("#7dff86", "READY") or escape(info.time) end
			if owner then row[#row + 1] = escape(owner) end
		end
		if #row > 0 then lines[#lines + 1] = table.concat(row, "  ") end
		return table.concat(lines, "\n"), #lines
	end

	local function draw(part, text, lines, icon)
		local mark = marks[part]
		if not mark then
			local bb = make("BillboardGui", { AlwaysOnTop = true, StudsOffset = Vector3.new(0, 3, 0), Adornee = part }, folder)
			mark = {
				gui = bb,
				icon = make("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false }, bb),
				text = make("TextLabel", {
					BackgroundTransparency = 1, RichText = true, Font = BOLD, TextColor3 = C.white, TextStrokeTransparency = 0.3,
				}, bb),
			}
			marks[part] = mark
		end
		local scale = espSettings.size / 100
		local hasIcon = icon ~= nil and sel.show.Icon == true
		mark.icon.Visible = hasIcon
		if hasIcon then mark.icon.Image = icon end
		if espSettings.fixed then
			local pic = hasIcon and math.floor(30 * scale) or 0
			mark.gui.Size = UDim2.new(0, math.floor(260 * scale), 0, math.floor((lines * 15 + 4) * scale) + pic)
			mark.icon.Position, mark.icon.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, pic)
			mark.text.Position, mark.text.Size = UDim2.new(0, 0, 0, pic), UDim2.new(1, 0, 1, -pic)
			mark.text.TextScaled = false
			mark.text.TextSize = math.floor(12 * scale + 0.5)
		else
			local share = hasIcon and 0.35 or 0
			mark.gui.Size = UDim2.new(14 * scale, 0, (lines * 0.9 + (hasIcon and 1.6 or 0)) * scale, 0)
			mark.icon.Position, mark.icon.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, share, 0)
			mark.text.Position, mark.text.Size = UDim2.new(0, 0, share, 0), UDim2.new(1, 0, 1 - share, 0)
			mark.text.TextScaled = true
		end
		mark.text.Text = text
	end

	function Esp.refresh()
		local wanted = {}
		if flags.eggs or flags.pen or flags.otherPens then Data.learnPets() end
		if flags.eggs then
			local eggs = Esp.fieldEggs()
			Data.searchMemory("field", eggs)
			for _, egg in ipairs(eggs) do
				local part = partOf(egg)
				if part then
					local info = Data.eggInfo(egg)
					if passes(info) then
						local text, lines = eggText(info, "field")
						wanted[part] = { text, lines, info.icon }
					end
				end
			end
		end
		if flags.pen or flags.otherPens then
			local placed = Esp.placedEggs()
			local models = {}
			for i, e in ipairs(placed) do models[i] = e.model end
			Data.searchMemory("pen", models)
			for _, e in ipairs(placed) do
				local mine = e.owner == player.UserId
				local part = ((mine and flags.pen) or (not mine and flags.otherPens)) and partOf(e.model)
				if part then
					local info = Data.eggInfo(e.model)
					local owner = not mine and Players:GetPlayerByUserId(e.owner)
					local text, lines = eggText(info, "pen", owner and owner.Name or nil)
					wanted[part] = { text, lines, info.icon }
				end
			end
		end
		if flags.players then
			local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			for _, plr in ipairs(Players:GetPlayers()) do
				local character = plr ~= player and plr.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if root then
					local tool = character:FindFirstChildOfClass("Tool")
					local carried = tool and tool.Name
					for _, child in ipairs(character:GetChildren()) do
						local egg = Data.bakedName(child)
						if egg then carried = Data.pretty(egg) .. " Egg" end
					end
					local row = myRoot and (math.floor((root.Position - myRoot.Position).Magnitude + 0.5) .. " studs") or ""
					if carried then row = row .. "  " .. escape(carried) end
					wanted[root] = { escape(plr.Name) .. "\n" .. row, 2 }
				end
			end
		end
		for part, mark in pairs(marks) do
			if not wanted[part] then
				mark.gui:Destroy()
				marks[part] = nil
			end
		end
		for part, w in pairs(wanted) do draw(part, w[1], w[2], w[3]) end
	end

	local running = false
	local function anyOn() return flags.eggs or flags.pen or flags.otherPens or flags.players end
	function Esp.update()
		local ok, err = pcall(Esp.refresh)
		if not ok then warn("ESP: " .. tostring(err)) end
		if running or not anyOn() then return end
		running = true
		task.spawn(function()
			while gui.Parent and anyOn() do
				task.wait(1)
				local fine, problem = pcall(Esp.refresh)
				if not fine then warn("ESP: " .. tostring(problem)) end
			end
			running = false
		end)
	end
end

-- ===== Inventory values: on the game's bag and hotbar, plus a summary =====
local Bag = {}
do
	local labels = {} -- [slot] = our value label
	local toolCache = setmetatable({}, { __mode = "k" })

	local function toolData(tool)
		local c = toolCache[tool]
		if not c or tick() - c.t > 60 then
			local found = Data.readInfo(tool)
			c = {
				t = tick(), title = tool.Name, key = Data.norm(tool.Name), image = tool.TextureId or "",
				value = Data.toNumber(found.persecond or found.incomepersecond or found.moneypersecond or found.income),
				weight = Data.weightOf(found.weight or found.kg),
			}
			toolCache[tool] = c
		end
		return c
	end

	local function slotOf(obj)
		local node = obj
		if obj:IsA("TextLabel") or obj:IsA("ImageLabel") then node = obj.Parent end
		for _ = 1, 3 do
			if not (node and node:IsA("GuiObject")) then return nil end
			local s = node.AbsoluteSize
			if node:IsA("GuiButton") or (s.X >= 28 and s.Y >= 28 and s.X / s.Y > 0.6 and s.X / s.Y < 1.7) then
				return node
			end
			node = node.Parent
		end
		return nil
	end

	local function visible(root, out)
		for _, child in ipairs(root:GetChildren()) do
			local hidden = (child:IsA("GuiObject") and not child.Visible) or (child:IsA("ScreenGui") and not child.Enabled)
			if child ~= gui and not hidden then
				out[#out + 1] = child
				visible(child, out)
			end
		end
	end

	local function slotWeight(slot)
		for _, d in ipairs(slot:GetDescendants()) do
			if d:IsA("TextLabel") and d.Name ~= "XennValue" then
				local weight = Data.weightOf(d.Text)
				if weight then return weight end
			end
		end
	end

	local function choose(list, weight, used) -- same-named pets: match by weight
		local best, bestDiff
		for _, data in ipairs(list) do
			if not used[data] then
				local diff = (weight and data.weight) and math.abs(data.weight - weight) or math.huge
				if not best or diff < bestDiff then best, bestDiff = data, diff end
			end
		end
		return best or list[1]
	end

	local function compact(title) -- "Arctic + Aurora + Wanted Prismare" -> "Wanted Prismare +2"
		local parts = {}
		for part in title:gmatch("[^+]+") do parts[#parts + 1] = part:match("^%s*(.-)%s*$") end
		local base = parts[#parts] or title
		return #parts > 1 and (base .. "  +" .. (#parts - 1)) or base
	end

	local function summary(items)
		table.sort(items, function(a, b) return a.value > b.value end)
		local out, total = { "Your values (" .. #items .. ")" }, 0
		for i, data in ipairs(items) do
			total = total + data.value
			if i <= 8 then out[#out + 1] = "$" .. Data.short(data.value) .. "/s   " .. compact(data.title) end
		end
		if #items == 0 then out[#out + 1] = "No $/s items found yet" end
		if #items > 8 then out[#out + 1] = "+" .. (#items - 8) .. " more" end
		if #items > 0 then out[#out + 1] = "Total: $" .. Data.short(total) .. "/s" end
		invPanel.Text = table.concat(out, "\n")
		invPanel.Visible = true
	end

	function Bag.refresh()
		if not flags.bag then
			for _, lbl in pairs(labels) do lbl:Destroy() end
			labels = {}
			invPanel.Visible = false
			return
		end
		local items, byName, byImage = {}, {}, {}
		local holders = { player:FindFirstChildOfClass("Backpack") or false, player.Character or false }
		for i = 1, 2 do
			if holders[i] then
				for _, tool in ipairs(holders[i]:GetChildren()) do
					local data = tool:IsA("Tool") and toolData(tool)
					if data and data.value and data.key ~= "" then
						items[#items + 1] = data
						byName[data.key] = byName[data.key] or {}
						table.insert(byName[data.key], data)
						if data.image ~= "" then byImage[data.image] = data end
					end
				end
			end
		end

		local objects = {}
		visible(playerGui, objects)
		local wanted, used, images, imageCount = {}, {}, {}, {}
		for _, obj in ipairs(objects) do
			if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				imageCount[obj.Image] = (imageCount[obj.Image] or 0) + 1
			end
		end
		-- 1) bag slots: matched by the item's name
		for _, obj in ipairs(objects) do
			if obj:IsA("GuiObject") and obj.Name ~= "XennValue" then
				local list
				if obj:IsA("TextLabel") or obj:IsA("TextButton") then list = byName[Data.norm(obj.Text)] end
				list = list or byName[Data.norm(obj.Name)]
				if not list then
					for _, v in pairs(obj:GetAttributes()) do
						if type(v) == "string" and byName[Data.norm(v)] then
							list = byName[Data.norm(v)]
							break
						end
					end
				end
				local slot = list and slotOf(obj)
				if slot and not wanted[slot] then
					local data = choose(list, slotWeight(slot), used)
					wanted[slot], used[data] = data, true
					for _, pic in ipairs(slot:GetDescendants()) do
						if pic:IsA("ImageLabel") and pic.Image ~= "" then
							images[pic.Image] = data
							if not data.title:find("+", 1, true) and (imageCount[pic.Image] or 0) <= 4 then
								Data.speciesIcon[data.key] = pic.Image
							end
						end
					end
				end
			end
		end
		-- 2) hotbar slots often have only a picture, or point at the tool
		for _, obj in ipairs(objects) do
			if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				local data = byImage[obj.Image] or ((imageCount[obj.Image] or 0) <= 4 and images[obj.Image])
				local slot = data and slotOf(obj)
				if slot and not wanted[slot] then wanted[slot] = data end
			elseif obj:IsA("ObjectValue") and obj.Value and obj.Value:IsA("Tool") and obj.Parent:IsA("GuiObject") then
				local data = toolData(obj.Value)
				if data.value and not wanted[obj.Parent] then wanted[obj.Parent] = data end
			end
		end

		for slot, lbl in pairs(labels) do
			if not wanted[slot] or lbl.Parent ~= slot then
				lbl:Destroy()
				labels[slot] = nil
			end
		end
		for slot, data in pairs(wanted) do
			local lbl = labels[slot]
			if not lbl then
				lbl = make("TextLabel", {
					Name = "XennValue", BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 1),
					Size = UDim2.new(1, 0, 0.24, 0), TextScaled = true, Font = BOLD,
					TextColor3 = Color3.fromRGB(140, 255, 140), TextStrokeTransparency = 0, ZIndex = 100,
				}, slot)
				labels[slot] = lbl
			end
			lbl.Text = Data.short(data.value) .. "/s"
		end
		summary(items)
	end

	local running = false
	function Bag.update()
		local ok, err = pcall(Bag.refresh)
		if not ok then warn("Bag: " .. tostring(err)) end
		if running or not flags.bag then return end
		running = true
		task.spawn(function()
			while gui.Parent and flags.bag do
				task.wait(0.8)
				local fine, problem = pcall(Bag.refresh)
				if not fine then warn("Bag: " .. tostring(problem)) end
			end
			running = false
		end)
	end
end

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

-- ===== Reload after teleport =====
local Auto = {}
do
	local queueTeleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
	local queued = false
	function Auto.problem()
		if not queueTeleport then return "Your executor can't reload after teleport" end
		if not (isfile and isfile(SCRIPT_FILE)) then return "Save as " .. SCRIPT_FILE .. " in Delta/Workspace" end
	end
	function Auto.queue()
		if flags.autoLoad and not queued and not Auto.problem() then
			queued = true
			pcall(queueTeleport, 'repeat task.wait() until game:IsLoaded()\nloadstring(readfile("' .. SCRIPT_FILE .. '"))()')
		end
	end
	track(player.OnTeleport:Connect(function(state)
		if state == Enum.TeleportState.Started then Auto.queue() end
	end))
end

-- ===== Server =====
local hopCategories = { "Least", "Most", "Random" }
local hopIdx = hopCategories[saved.hopIdx] and saved.hopIdx or 1
local hopStatus
local function setStatus(msg)
	if hopStatus then hopStatus.Text = msg end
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
	Auto.queue()
	TeleportService:TeleportToPlaceInstance(placeId, target.id, player)
end

-- ===== Copy Egg Info =====
local buildReport
do
	local SKIP = {}
	for name in ([[ParticleEmitter Trail Beam Sound Attachment Bone Weld WeldConstraint Motor6D SurfaceAppearance
		SpecialMesh MeshPart Part UnionOperation WedgePart UIGradient UICorner UIStroke UIPadding UIListLayout
		UIGridLayout UIScale UIAspectRatioConstraint UITextSizeConstraint Highlight Fire Smoke Sparkles Animation Animator]]):gmatch("%a+%w*") do
		SKIP[name] = true
	end

	local function clean(v, max) -- printable ASCII only, so the clipboard never cuts the text
		local s = tostring(v):gsub("[^\32-\126]", " ")
		max = max or 50
		return #s > max and (s:sub(1, max) .. "..") or s
	end

	local function describe(obj)
		local info = {}
		for k, v in pairs(obj:GetAttributes()) do
			if k ~= "OriginalColor" and k ~= "DontModify" and not k:find("^Mount") then
				info[#info + 1] = k .. "=" .. clean(v)
			end
		end
		if obj:IsA("ValueBase") then info[#info + 1] = "Value=" .. clean(obj.Value) end
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then info[#info + 1] = "Text=" .. clean(Data.plain(obj.Text), 80) end
		if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then info[#info + 1] = "Image=" .. clean(obj.Image) end
		if obj:IsA("Tool") then info[#info + 1] = "TextureId=" .. clean(obj.TextureId) end
		if obj:IsA("ProximityPrompt") then info[#info + 1] = "Prompt=" .. clean(obj.ObjectText .. " / " .. obj.ActionText) end
		if obj:IsA("Model") then
			local ok, scale = pcall(function() return obj:GetScale() end)
			if ok then info[#info + 1] = "Scale=" .. clean(scale) end
		end
		return obj.ClassName .. " " .. clean(obj.Name, 70) .. " {" .. table.concat(info, ", ") .. "}"
	end

	buildReport = function()
		local out = {}
		local function tree(title, root, limit)
			out[#out + 1] = "== " .. title
			if not root then
				out[#out + 1] = "(not found)"
				return
			end
			out[#out + 1] = clean(root:GetFullName(), 150)
			local count = 0
			local function walk(obj, depth)
				if count >= limit or depth > 6 then return end
				if not SKIP[obj.ClassName] then
					out[#out + 1] = string.rep(" ", depth) .. describe(obj)
					count = count + 1
				end
				for _, child in ipairs(obj:GetChildren()) do walk(child, depth + 1) end
			end
			walk(root, 0)
		end
		local function memory(model)
			if not model then return end
			for _, registry in ipairs(Data.registries) do
				for _, k in ipairs(Data.keysFor(model)) do
					local entry = rawget(registry, k)
					if type(entry) == "table" then
						local parts = {}
						for ek, ev in next, entry do
							if type(ev) == "table" then
								local sub = {}
								for sk, sv in next, ev do
									sub[#sub + 1] = clean(sk, 20) .. "=" .. clean(sv, 20)
									if #sub >= 8 then break end
								end
								ev = "{" .. table.concat(sub, ";") .. "}"
							end
							parts[#parts + 1] = clean(ek, 30) .. "=" .. clean(ev, 60)
							if #parts >= 25 then break end
						end
						out[#out + 1] = "memory[" .. clean(k, 60) .. "] " .. table.concat(parts, ", ")
					end
				end
			end
		end

		local fields, placed = Esp.fieldEggs(), Esp.placedEggs()
		local mine, other, mineCount, otherCount = nil, nil, 0, 0
		for _, e in ipairs(placed) do
			if e.owner == player.UserId then
				mine, mineCount = mine or e.model, mineCount + 1
			else
				other, otherCount = other or e.model, otherCount + 1
			end
		end
		Data.searchMemory("field", fields, true)
		Data.searchMemory("pen", { mine or other, other or mine }, true)
		out[1] = "field eggs=" .. #fields .. " pen eggs mine=" .. mineCount .. " others=" .. otherCount
			.. " players=" .. #Players:GetPlayers() .. " getgc=" .. tostring(getgc ~= nil) .. " memory tables=" .. #Data.registries

		tree("FIELD EGG", fields[1], 25)
		memory(fields[1])
		tree("MY PEN EGG", mine, 25)
		memory(mine)
		tree("OTHER PEN EGG", other, 20)
		memory(other)
		local all = playerGui:GetDescendants()
		local egg = mine or other
		for _, d in ipairs(all) do
			local target = d:IsA("BillboardGui") and not d:IsDescendantOf(gui) and d.Adornee
			if egg and target and (target == egg or target:IsDescendantOf(egg)) then
				tree("EGG BILLBOARD", d, 10)
				break
			end
		end
		local shown = 0
		local backpack = player:FindFirstChildOfClass("Backpack")
		for _, tool in ipairs(backpack and backpack:GetChildren() or {}) do
			if shown < 2 and tool:IsA("Tool") and next(tool:GetAttributes()) then
				tree("TOOL", tool, 8)
				shown = shown + 1
			end
		end
		for _, d in ipairs(all) do
			if d:IsA("TextLabel") and not d:IsDescendantOf(gui) and d.Text:lower():find("%d%s*k?kg") then
				tree("BAG SLOT", d.Parent and d.Parent.Parent or d.Parent, 15)
				break
			end
		end
		for _, d in ipairs(all) do
			if d:IsA("GuiObject") and not d:IsDescendantOf(gui) and d.Name:lower():find("hotbar") then
				tree("HOTBAR", d, 25)
				break
			end
		end
		out[#out + 1] = "== DATA MODULES"
		local modules = 0
		for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
			local n = d:IsA("ModuleScript") and d.Name:lower()
			if n and (n:find("egg") or n:find("pet") or n:find("asset") or n:find("rarity") or n:find("mutation") or n:find("data")) then
				out[#out + 1] = clean(d:GetFullName(), 90)
				modules = modules + 1
				if modules >= 30 then break end
			end
		end
		local report = table.concat(out, "\n")
		if #report > 14000 then report = report:sub(1, 14000) .. "\n(cut at 14000)" end
		return report
	end
end

-- ===== Graphics =====
local Gfx = { mode = saved.gfxMode == "Strong" and "Strong" or saved.gfxMode == "Max" and "Max" or "Balanced" }
do
	local original = setmetatable({}, { __mode = "k" }) -- values before we changed them
	local generation, quality = 0, nil

	local function set(obj, prop, value)
		pcall(function()
			local record = original[obj] or {}
			if record[prop] == nil then record[prop] = obj[prop] end
			obj[prop] = value
			original[obj] = record
		end)
	end

	local function optimise(obj)
		local mode = Gfx.mode
		if obj:IsA("PostEffect") then
			set(obj, "Enabled", false)
		elseif mode ~= "Balanced" and (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
			or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")) then
			set(obj, "Enabled", false)
		elseif mode ~= "Balanced" and obj:IsA("BasePart") then
			set(obj, "CastShadow", false)
			if mode == "Max" then
				set(obj, "Material", Enum.Material.SmoothPlastic)
				set(obj, "Reflectance", 0)
			end
		elseif mode == "Max" and obj:IsA("Decal") then
			local model = obj:FindFirstAncestorOfClass("Model")
			if not (model and Players:GetPlayerFromCharacter(model)) then set(obj, "Transparency", 1) end
		end
	end

	function Gfx.restore()
		generation = generation + 1
		for obj, record in pairs(original) do
			for prop, value in pairs(record) do pcall(function() obj[prop] = value end) end
		end
		original = setmetatable({}, { __mode = "k" })
		if quality then
			pcall(function() settings().Rendering.QualityLevel = quality end)
			quality = nil
		end
	end

	function Gfx.apply()
		Gfx.restore()
		if not flags.lowGraphics then return end
		local mine = generation
		set(Lighting, "GlobalShadows", false)
		for _, effect in ipairs(Lighting:GetDescendants()) do optimise(effect) end
		if Gfx.mode == "Balanced" then return end
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			set(terrain, "WaterWaveSize", 0)
			set(terrain, "WaterWaveSpeed", 0)
			set(terrain, "WaterReflectance", 0)
		end
		if Gfx.mode == "Max" then
			pcall(function()
				local rendering = settings().Rendering
				local before = rendering.QualityLevel
				rendering.QualityLevel = Enum.QualityLevel.Level01
				quality = before
			end)
		end
		task.spawn(function()
			for i, obj in ipairs(workspace:GetDescendants()) do
				if mine ~= generation then return end
				optimise(obj)
				if i % 1000 == 0 then task.wait() end
			end
		end)
	end

	track(workspace.DescendantAdded:Connect(function(obj)
		if flags.lowGraphics then optimise(obj) end
	end))
end

-- Turns everything off ("Destroy hub", or running the script again)
local function shutdown()
	for key in pairs(flags) do flags[key] = false end
	pcall(Esp.refresh)
	pcall(Bag.refresh)
	Gfx.restore()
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
local startup = {} -- saved switches to turn on once everything exists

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

local function header_(tab, text)
	addItem(label(nil, text, 11, C.blue, BOLD, UDim2.new(), UDim2.new(1, 0, 0, 15)), tab, text, true)
end

local function chevron(parent, down) -- drawn, no unicode
	local holder = box(parent, 0, 0, 12, 12)
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Position = UDim2.new(1, -8, 0.5, 0)
	if down then
		line(holder, 3, 6, 7, 2, C.sub, 45)
		line(holder, 8, 6, 7, 2, C.sub, -45)
	else
		line(holder, 6, 3, 8, 2, C.blue, 45)
		line(holder, 6, 9, 8, 2, C.blue, -45)
	end
	return holder
end

local function toggleCard(tab, title, desc, key, default, onChange)
	local on = saved[key]
	if on == nil then on = default end
	flags[key] = false
	local c, descLabel = card(tab, title, desc)
	local rail = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -13, 0.5, 0),
		Size = UDim2.new(0, 36, 0, 20), BorderSizePixel = 0,
	}, c)
	round(rail, "full")
	local knob = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 14, 0, 14), BorderSizePixel = 0 }, rail)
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
		save(key, on)
		flags[key] = on
		onChange(on, descLabel)
	end)
	if on then
		table.insert(startup, function()
			flags[key] = true
			onChange(true, descLabel)
		end)
	end
end

local function cycleCard(tab, title, options, index, onChange)
	local c = card(tab, title, nil, 40)
	local value = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -11, 0.5, 0), Size = UDim2.new(0, 92, 0, 24),
		BackgroundColor3 = C.raised, BorderSizePixel = 0, Text = options[index], TextColor3 = C.text, TextSize = 11, Font = BOLD,
	}, c)
	round(value, 6)
	stroke(value, C.blue, 1, 0.65)
	c.MouseButton1Click:Connect(function()
		index = index % #options + 1
		value.Text = options[index]
		onChange(index)
	end)
end

local function actionCard(tab, title, desc, onClick)
	local c, descLabel = card(tab, title, desc)
	chevron(c)
	c.MouseButton1Click:Connect(onClick)
	return descLabel
end

local function sliderCard(tab, title, min, max, value, format, onRelease)
	local c = card(tab, title, nil, 52, 8)
	local number = label(c, "", 12, C.blue, BOLD, UDim2.new(1, -83, 0, 8), UDim2.new(0, 70, 0, 18))
	number.TextXAlignment = Enum.TextXAlignment.Right
	local rail = make("Frame", {
		Position = UDim2.new(0, 13, 0, 36), Size = UDim2.new(1, -26, 0, 5), BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, c)
	round(rail, "full")
	local fill = make("Frame", { BackgroundColor3 = C.blue, BorderSizePixel = 0 }, rail)
	round(fill, "full")
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 13, 0, 13), BackgroundColor3 = C.white, BorderSizePixel = 0,
	}, rail)
	round(knob, "full")
	local function show(v)
		value = math.max(min, math.min(max, v))
		local ratio = (value - min) / (max - min)
		number.Text = format(value)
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
			onRelease(value)
		end
	end))
end

local function segmentCard(tab, title, options, value, notes, onPick)
	local c = card(tab, title, nil, 84, 8)
	local note = label(c, notes[value], 11, C.sub, REGULAR, UDim2.new(0, 13, 0, 27), UDim2.new(1, -20, 0, 15))
	local buttons = {}
	local function paint()
		for name, b in pairs(buttons) do
			b.BackgroundColor3 = name == value and C.blue or C.raised
			b.TextColor3 = name == value and C.white or C.sub
		end
		note.Text = notes[value]
	end
	for i, name in ipairs(options) do
		local b = make("TextButton", {
			Position = UDim2.new((i - 1) / #options, 13 - (i - 1) * 4, 0, 48), Size = UDim2.new(1 / #options, -16, 0, 27),
			Text = name, TextSize = 12, Font = BOLD, BorderSizePixel = 0, AutoButtonColor = false,
		}, c)
		round(b, 7)
		b.MouseButton1Click:Connect(function()
			value = name
			paint()
			onPick(name)
		end)
		buttons[name] = b
	end
	paint()
end

-- ===== Multi-select popup =====
local openPicker
do
	local overlay = make("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 20,
	}, panel)
	round(overlay, 10)
	local pop = make("TextButton", {
		Text = "", AutoButtonColor = false, Position = UDim2.new(1, -250, 0, 4), Size = UDim2.new(0, 246, 1, -8),
		BackgroundColor3 = C.surface, BorderSizePixel = 0, Visible = false, ZIndex = 21,
	}, panel)
	round(pop, 10)
	stroke(pop, C.blue, 1, 0.3)
	local title = label(pop, "", 14, C.text, BOLD, UDim2.new(0, 12, 0, 8), UDim2.new(1, -52, 0, 18))
	label(pop, "Pick any", 10, C.sub, REGULAR, UDim2.new(0, 12, 0, 26), UDim2.new(1, -52, 0, 12))
	local cross = make("TextButton", {
		Text = "", Position = UDim2.new(1, -36, 0, 9), Size = UDim2.new(0, 26, 0, 26),
		BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, pop)
	round(cross, 7)
	line(cross, 13, 13, 13, 2, C.text, 45)
	line(cross, 13, 13, 13, 2, C.text, -45)
	local holder = box(pop, 10, 44, 226, 26, C.raised, 7)
	icons.search(box(holder, 7, 5, 16, 16), C.sub)
	local filter = make("TextBox", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Filter",
		PlaceholderColor3 = C.sub, TextColor3 = C.text, TextSize = 12, Font = MEDIUM,
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
	}, holder)
	make("UIPadding", { PaddingLeft = UDim.new(0, 28) }, filter)
	local grid = make("ScrollingFrame", {
		Position = UDim2.new(0, 10, 0, 78), Size = UDim2.new(1, -20, 1, -120), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, pop)
	make("UIGridLayout", {
		CellSize = UDim2.new(0.5, -5, 0, 27), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	make("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 2) }, grid)

	local current, pills = nil, {}
	local function paint()
		for name, pill in pairs(pills) do
			local on = current.selected[name] == true
			pill.button.BackgroundColor3 = on and Color3.fromRGB(56, 64, 90) or C.raised
			pill.border.Color = on and Color3.fromRGB(146, 158, 192) or C.line
			pill.check.Visible = on
		end
	end
	local function changed()
		paint()
		current.onChange()
	end
	local function setAll(values)
		for k in pairs(current.selected) do current.selected[k] = nil end
		for _, v in ipairs(values) do current.selected[v] = true end
		changed()
	end
	local function close()
		overlay.Visible, pop.Visible = false, false
	end
	overlay.MouseButton1Click:Connect(close)
	cross.MouseButton1Click:Connect(close)
	filter:GetPropertyChangedSignal("Text"):Connect(function()
		local query = filter.Text:lower()
		for name, pill in pairs(pills) do pill.button.Visible = name:lower():find(query, 1, true) ~= nil end
	end)

	local function footer(text, index, white, onClick)
		local b = make("TextButton", {
			Text = text, TextSize = 12, Font = BOLD, TextColor3 = white and C.bg or C.text,
			Position = UDim2.new((index - 1) / 3, 10 - (index - 1) * 2, 1, -36), Size = UDim2.new(1 / 3, -11, 0, 28),
			BackgroundColor3 = white and Color3.fromRGB(230, 234, 244) or C.raised, BorderSizePixel = 0,
		}, pop)
		round(b, 7)
		b.MouseButton1Click:Connect(onClick)
	end
	footer("Default", 1, false, function() setAll(current.default) end)
	footer("Clear", 2, false, function() setAll({}) end)
	footer("Select all", 3, true, function() setAll(current.options) end)

	openPicker = function(def)
		current = def
		for _, pill in pairs(pills) do pill.button:Destroy() end
		pills = {}
		title.Text = def.title
		filter.Text = ""
		for i, name in ipairs(def.options) do
			local button = make("TextButton", {
				Text = name, TextSize = 12, Font = BOLD, TextColor3 = def.color and def.color(name) or C.text,
				TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, BorderSizePixel = 0, AutoButtonColor = false,
				TextStrokeTransparency = def.color and 0.4 or 1,
			}, grid)
			round(button, 7)
			make("UIPadding", { PaddingLeft = UDim.new(0, 9) }, button)
			local border = stroke(button, C.line, 1)
			local check = box(button, 0, 0, 12, 10)
			check.AnchorPoint = Vector2.new(1, 0.5)
			check.Position = UDim2.new(1, -7, 0.5, 0)
			line(check, 3, 6, 5, 2, C.text, 45)
			line(check, 8, 4, 9, 2, C.text, -50)
			button.MouseButton1Click:Connect(function()
				current.selected[name] = not current.selected[name] or nil
				changed()
			end)
			pills[name] = { button = button, border = border, check = check }
		end
		paint()
		overlay.Visible, pop.Visible = true, true
	end
end

local function hexColor(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

local function pickerCard(tab, title, options, selected, key, color)
	local c = card(tab, title, nil, 40)
	local holder = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -11, 0.5, 0), Size = UDim2.new(0, 150, 0, 25),
		BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, c)
	round(holder, 6)
	stroke(holder, C.blue, 1, 0.65)
	local first = label(holder, "", 11, C.text, BOLD, UDim2.new(0, 9, 0, 0), UDim2.new(1, -60, 1, 0))
	local badge = make("TextLabel", {
		Position = UDim2.new(1, -48, 0.5, -8), Size = UDim2.new(0, 26, 0, 16), BackgroundColor3 = C.line,
		BorderSizePixel = 0, Text = "", TextColor3 = C.text, TextSize = 10, Font = BOLD,
	}, holder)
	round(badge, 8)
	chevron(holder, true)
	local function summarize()
		local picked = {}
		for _, name in ipairs(options) do
			if selected[name] then picked[#picked + 1] = name end
		end
		first.Text = picked[1] or "Nothing"
		badge.Visible = #picked > 1
		badge.Text = "+" .. (#picked - 1)
	end
	summarize()
	c.MouseButton1Click:Connect(function()
		openPicker({
			title = title, options = options, selected = selected, default = options, color = color,
			onChange = function()
				summarize()
				save(key, selected)
				Esp.update()
			end,
		})
	end)
end

-- ===== Player =====
toggleCard("Player", "Inventory values", "Values on your bag and hotbar", "bag", false, function() Bag.update() end)
toggleCard("Player", "Instant prompts", "Zero hold duration", "prompts", false, function(on)
	promptEnabled = on
	applyPrompts()
end)
toggleCard("Player", "Anti knockback", "Cancels sudden pushes", "antiKnock", false, setAntiKnock)
toggleCard("Player", "FPS and ping", "Counter at the top right", "fps", false, setStats)

-- ===== ESP =====
header_("ESP", "FIELD EGGS")
toggleCard("ESP", "Egg ESP", "See field eggs through walls", "eggs", false, function() Esp.update() end)
pickerCard("ESP", "Show", SHOW, sel.show, "show")
pickerCard("ESP", "Rarities", RARITIES, sel.rarities, "rarities", function(name) return hexColor(RARITY_HEX[name]) end)
pickerCard("ESP", "Mutations", MUTATIONS, sel.mutations, "mutations", function(name)
	return hexColor(MUTATION_HEX[name:lower()] or "#ffffff")
end)
sliderCard("ESP", "Min value /s", 1, #MIN_STEPS, espSettings.minStep, function(v)
	return v == 1 and "Off" or "$" .. Data.short(MIN_STEPS[v])
end, function(v)
	espSettings.minStep = v
	save("minStep", v)
	Esp.update()
end)
toggleCard("ESP", "Fixed size", "Same size at any distance", "fixedSize", true, function(on)
	espSettings.fixed = on
	Esp.update()
end)
header_("ESP", "OTHERS")
toggleCard("ESP", "Pen egg ESP", "Eggs in your pen", "pen", false, function() Esp.update() end)
toggleCard("ESP", "Other pens ESP", "Eggs in other players' pens", "otherPens", false, function() Esp.update() end)
toggleCard("ESP", "Player ESP", "Name, distance and held item", "players", false, function() Esp.update() end)
sliderCard("ESP", "ESP size", 50, 200, espSettings.size, function(v) return v .. "%" end, function(v)
	espSettings.size = v
	save("espSize", v)
	Esp.update()
end)

-- ===== Server =====
local serverCard = card("Server", "This server", nil, 66, 8)
local playersLabel = label(serverCard, "", 11, C.sub, REGULAR, UDim2.new(0, 13, 0, 27), UDim2.new(1, -20, 0, 15))
local idLabel = label(serverCard, "", 10, C.sub, REGULAR, UDim2.new(0, 13, 0, 44), UDim2.new(1, -20, 0, 15))
local function updateServerInfo(leaving)
	local count = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= leaving then count = count + 1 end
	end
	playersLabel.Text = "Players: " .. count
	idLabel.Text = "ID: " .. (game.JobId ~= "" and game.JobId or "Local")
end
serverCard.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(game.JobId)
		playersLabel.Text = "Server ID copied"
	end
end)
cycleCard("Server", "Hop category", hopCategories, hopIdx, function(i)
	hopIdx = i
	save("hopIdx", i)
end)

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
	Auto.queue()
	local ok, err = pcall(function()
		if game.JobId == "" or #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, player)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
		end
	end)
	if not ok then rejoinStatus.Text = "Rejoin failed: " .. tostring(err) end
end)

toggleCard("Server", "Auto Load Script", "Reloads after hop and rejoin", "autoLoad", false, function(on, desc)
	desc.Text = on and (Auto.problem() or "On: reloads after hop and rejoin") or "Reloads after hop and rejoin"
end)

local copyStatus
copyStatus = actionCard("Server", "Copy Egg Info", "Copies and saves the egg data", function()
	copyStatus.Text = "Collecting..."
	local ok, report = pcall(buildReport)
	if not ok then
		copyStatus.Text = "Failed: " .. tostring(report)
		return
	end
	local stored = pcall(function() writefile("xenn_egg_info.txt", report) end)
	local copied = setclipboard and pcall(setclipboard, report)
	print(report)
	if stored then
		copyStatus.Text = "Saved xenn_egg_info.txt" .. (copied and " and copied" or "")
	else
		copyStatus.Text = copied and "Copied. Paste it in the chat" or "Printed. Type /console"
	end
end)

updateServerInfo()
track(Players.PlayerAdded:Connect(function() updateServerInfo() end))
track(Players.PlayerRemoving:Connect(updateServerInfo))
track(TeleportService.TeleportInitFailed:Connect(function(plr, _, message)
	if plr == player then setStatus("Teleport failed: " .. tostring(message)) end
end))

-- ===== Graphics =====
toggleCard("Graphics", "Low graphics", "Uses the mode below", "lowGraphics", false, function() Gfx.apply() end)
segmentCard("Graphics", "Optimizer mode", { "Balanced", "Strong", "Max" }, Gfx.mode, {
	Balanced = "Shadows and screen effects off",
	Strong = "Also particles, trails and water off",
	Max = "Also flat materials and no decals",
}, function(name)
	Gfx.mode = name
	save("gfxMode", name)
	if flags.lowGraphics then Gfx.apply() end
end)

-- ===== Settings =====
header_("Settings", "HUB")
uiScale.Scale = (saved.menuSize or 100) / 100
sliderCard("Settings", "Menu size", 70, 135, saved.menuSize or 100, function(v) return tostring(v) end, function(v)
	uiScale.Scale = v / 100
	save("menuSize", v)
end)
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
tabButton("Graphics", 144, "monitor")
tabButton("Settings", 178, "gear")
searchBox:GetPropertyChangedSignal("Text"):Connect(refreshView)
selectTab("Player")

for _, restore in ipairs(startup) do
	local ok, err = pcall(restore)
	if not ok then warn(tostring(err)) end
end

print("XennSafeMode loaded")
