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

-- ===== Look: midnight navy and silver =====
local C = {
	bg = Color3.fromRGB(12, 12, 40),
	surface = Color3.fromRGB(21, 21, 54),
	raised = Color3.fromRGB(37, 37, 78),
	line = Color3.fromRGB(60, 62, 102),
	accent = Color3.fromRGB(196, 202, 220), -- silver
	accent2 = Color3.fromRGB(255, 255, 255),
	text = Color3.fromRGB(240, 242, 250),
	sub = Color3.fromRGB(152, 157, 188),
	white = Color3.fromRGB(255, 255, 255),
}
local function hexColor(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end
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

local function glow(obj, radius) -- silver edge plus a soft halo
	stroke(obj, C.accent, 1.5, 0.35)
	for i = 1, 3 do
		local halo = box(obj, 0, 0, 0, 0, nil, radius + i * 2)
		halo.Position = UDim2.new(0, -i * 2, 0, -i * 2)
		halo.Size = UDim2.new(1, i * 4, 1, i * 4)
		stroke(halo, C.accent, 2, 0.68 + i * 0.08)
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

-- The X mark: two tapered white blades drawn with frames, so it can never load blank
local function drawLogo(parent)
	for _, angle in ipairs({ 45, -45 }) do
		for step = 0, 8 do -- the longer the layer the thinner, so each arm tapers to its tip
			local f = line(parent, 0, 0, 0, 0, C.white, angle)
			f.Position = UDim2.new(0.5, 0, 0.5, 0)
			f.Size = UDim2.new(0.70 - step * 0.068, 0, 0.035 + step * 0.0105, 0)
		end
	end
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
-- A picture for the logo. Empty = the drawn X. For your asset use "rbxassetid://78910584605426";
-- if that shows blank, use "rbxthumb://type=Asset&id=78910584605426&w=420&h=420"
local LOGO_IMAGE = ""

local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 18, 0, 70)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 40)
floatBtn.BackgroundTransparency = 0.1
floatBtn.Image = LOGO_IMAGE
floatBtn.ScaleType = Enum.ScaleType.Fit
floatBtn.ZIndex = 20
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)
if LOGO_IMAGE == "" then drawLogo(floatBtn) end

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
local logo = box(header, 10, 8, 32, 32, C.bg, "full")
stroke(logo, C.accent, 1.5, 0.35)
if LOGO_IMAGE == "" then
	drawLogo(logo)
else
	make("ImageLabel", { BackgroundTransparency = 1, Image = LOGO_IMAGE, ScaleType = Enum.ScaleType.Fit, Size = UDim2.new(1, 0, 1, 0) }, logo)
end
label(header, "XennSafeMode v4", 17, C.text, BOLD, UDim2.new(0, 52, 0, 7), UDim2.new(0, 220, 0, 20))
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
make("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, divider)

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
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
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

-- ===== Reading the game's data =====
local RARITIES = { "Divine", "Eternal", "Secret", "Cosmic", "Mythic", "Legendary", "Epic", "Rare", "Uncommon", "Common" }
local SHOW = { "Icon", "Name", "Rarity", "Value", "Mutation", "Size", "Weight", "Area" }
local RARITY_HEX = {
	Divine = "#ffd93b", Eternal = "#ff8cf5", Secret = "#f2f2f2", Cosmic = "#a44dff", Mythic = "#ff3b4e",
	Legendary = "#ffa31a", Epic = "#d24dff", Rare = "#2e90ff", Uncommon = "#3fe060", Common = "#bdbdbd",
	Brainrot = "#ff9a3c", Monster = "#9dff7a",
}
-- name, income multiplier, tag colour. Multipliers add: 1 + sum(m - 1). Copper has no published number.
local MUTATION_INFO = {
	{ "Silver", 1.2, "#d6dce6" }, { "Golden", 2.5, "#ffcf3f" }, { "Rainbow", 3.5, "#ff80c8" },
	{ "Candycane", 3, "#ffd0d6" }, { "Wanted", 2.9, "#ffe9a8" }, { "Aurora", 3.2, "#c8ffe6" },
	{ "Frostbite", 3, "#dcf2ff" }, { "Arctic", 2.8, "#bfe4ff" }, { "Maple", 2.9, "#ff8f4d" },
	{ "Spirit Bloom", 2.5, "#8ff0e4" }, { "Copper", false, "#e0975c" }, { "Blacklisted", 2.5, "#e4e4ea" },
	{ "Thunderous", 2.75, "#fff26b" }, { "Dark Matter", 2.5, "#a877ff" }, { "Abducted", 2.5, "#a6ff7d" },
	{ "Spectral", 2.75, "#cdbbff" }, { "Nitro", 2.75, "#ff9a3c" }, { "Enchanted", 2.75, "#7fd4ff" },
	{ "Scrambled", 2.75, "#ffd27f" }, { "Fractured", 2.75, "#ff7fa8" },
	{ "Bloom", 1.25, "#ffb8dc" }, { "Musical", 2.5, "#ff9de2" }, { "Parasite", 3, "#b9e85a" },
}
local MUTATIONS, MUTATION_HEX = { "None" }, {}
for _, m in ipairs(MUTATION_INFO) do
	MUTATIONS[#MUTATIONS + 1] = m[1]
	MUTATION_HEX[m[1]:lower()] = m[3]
end

local Data = {}
do
	-- Main biomes in progression order, then the limited-time and event ones
	local BIOMES = {
		"Forest", "Lake", "Desert", "Jungle", "Snow", "Volcano", "Abyss Ocean", "Prehistoric", "Stormlands", "Cosmic",
		"Cherry Blossom", "Titan Temple", "Angels & Demons", "Enchanted Forest", "Alien Planet",
		"Tundra", "Nutcracker Kingdom", "Candycane Forest", "Christmas Village", "Krampus Castle",
	}
	-- "Biome|Pet,base $/s,base kg,rarity;..." from community wiki lists, December 2026.
	-- Tables found in the game override these numbers.
	local PETS = [[
Forest|Chicken,1,8,O;Dog,2,25,O;Bird,8,5,U;Burrowing Owl,35,8,R;Raccoon,45,19,R;Fox,180,28,P;Bear,240,220,P;Brr Brr Patapim,1.8K,800,L
Lake|Frog,3,3,O;Duckling,4,3,O;Catfish,12,35,U;Turtle,60,100,R;Trulimero Trulicina,260,140,P;Swan,320,22,P;Axolotl,2.8K,28,L;Leviathan,220K,5000,C
Desert|Jerboa,6,2,O;Fennec,18,8,U;Camel,75,700,R;Tob Tobi Tob Tob,325,700,P;Snake,3.6K,45,L;Sand Spider,16K,120,M;Scorpion,18.5K,75,M;Royal Sphinx,280K,4000,C
Jungle|Chimpanzee,90,65,R;Toucan,110,5,R;Crocodile,420,400,P;Gorilla,4.8K,190,L;Orangutini Ananassini,5.5K,140,L;Spider,22K,120,M;Tiger,28K,260,M;King Snake,3.5M,10000,S
Snow|Penguin,140,16,R;Walrus,600,200,P;Polar Bear,7K,650,L;Sabertooth Tiger,35K,350,M;Mammoth,42K,2000,M;King Mammoth,400K,25000,C;Yeti,5M,1500,S;Ice Dragon,65M,8500,E
Volcano|Lava Gecko,180,14,R;Lava Frog,850,4,P;Flaming Bull,9.5K,450,L;Lava Iguana,11K,400,L;Chillin Chilli,55K,30,M;Cerberus,8M,9000,S;Phoenix,85M,2500,E;Lava Dragon,100M,14000,E
Abyss Ocean|Parrotfish,220,5,R;Swordfish,1.1K,250,P;Shark,15K,450,L;Orca,80K,1800,M;Whale Shark,700K,2000,C;Beluga Whale,850K,5000,C;Kraken,15M,18000,S;El Maja,130M,90000,E
Prehistoric|Dodo,280,20,R;Pterodactyl,22K,180,L;Ankylosaurus,120K,2500,M;Triceratops,1.2M,3500,C;Bronto,1.5M,35000,C;T-Rex,25M,7500,S;Tralaledon,32M,1000,S;Mosasaurus,180M,30000,E
Stormlands|Thunderwool,1.3K,,P;Spark Pug,26K,,L;Volt Giraffe,150K,,M;Stormbreaker Rhino,1.7M,,C;Thundercrab,1.9M,,C;Stormclaw Wolf,36M,,S;Thundercoil,42M,,S;Tempest Bull,215M,,E
Cosmic|Centapede,1.5K,6,P;Cosmic Gecko,30K,18,L;Cosmic Gorilla,180K,450,M;La Vacca Saturno Saturnita,2.2M,740,C;Cosmic Skeleton Boss,45M,1000,S;Cosmic Dragon,60M,15000,S;Eternal Lunar Dragon,250M,60000,E;Unicorn,1B,1200,D
Cherry Blossom|Crane,4K,22,P;Salamander,74K,30,L;Red Panda,450K,25,M;Snowy Owl,7.5M,20,C;Koi,12M,120,C;Stag,145M,180,S;Oni Tiger,600M,300,E;Kitsune,1.8B,260,D
Titan Temple|Spideron,95K,600,L;Crustacia,130K,1000,L;Bladehide,750K,1700,M;Mantaris,11M,1500,C;Rhinotaur,17.5M,35000,C;Mutant Shark,215M,,S;Gorilla King,880M,100000,E;Nightflame,3B,160000,D
Angels & Demons|Light Dove,225K,45000,L;Flame Sprite,225K,45000,L;Winged Lamb,1.25M,72000,M;Toro,1.25M,72000,M;Ring Guard,15M,,S;Sacred Moth,16M,9000,C;Imp,16M,9000,C;Holy Peacock,25M,9000,C;Demon Hound,25M,9000,C;Pure Jellyfish,225M,10000,S;Gargoyle,225M,10000,S;Centaur,350M,12000,S;RazorFang,350M,12000,S;Ringlord,825M,,S;Pegasus,1.3B,65000,E;Skeleton Horse,1.3B,65000,E;Equinox,1.8B,65000,E;ArchAngel,5B,120000,D;World Burner,5B,120000,D;Aetheron,6.9B,12000,D
Enchanted Forest|Prism Gecko,350K,,L;Petal Beetle,1.2M,,M;Enchanted Bluejay,2.5M,,M;Astral Jackalope,30M,,C;Spirit Panda,90M,,C;Jitterbug,155M,,S;Starry Fox,750M,,S;Celestial Sunlion,2B,,E;Royal Skywhale,8B,,D;Spirit World Guardian,15B,,D
Alien Planet|Bloomfin,550K,,L;Vexlet,2M,,M;Bloomspire,4M,,M;Glacigon,50M,,C;Jellynova,100M,,C;Redmaw,140M,,C;Flarefish,300M,,C;Aurora Stag,1.2B,,S;Tideler,2.8B,,S;Viridian Prowler,3B,,E;Abyssjaw,5B,,E;Obsidian Rex,12.5B,,D;Prismare,20B,8500,D;Xenorath,25B,,D
Tundra|Flurry Hare,700K,,L;Frostwing Owl,2.5M,,M;Tundra Ox,5M,,M;Glacier Walrus,60M,,C;Glacier Elk,175M,,C;Glacierhorn Rhino,2B,,S;Frostbite,5B,,;The Abominable,20B,,D;Prismatic Behemoth,40B,,D
Nutcracker Kingdom|Flurry Gnome,1.4K,,P;Captain Wags,30K,,L;Prince Squeak,175K,,M;Frostwick Lantern,2.25M,,C;Nutcracker Conductor,55M,,S;General Nutcracker,300M,,E
Candycane Forest|Gingerbread Bella,80K,,L;Sir Peppermint,500K,,M;Hollyhare,9M,,C;Chimney Spirit,14M,,C;Canefang,175M,,S;Frosthorn Beast,800M,,E
Christmas Village|Jinglebug,250K,,L;Bowbox,1.4M,,M;Chef Crumble,30M,,C;Borealis Jellyfish,900M,,S;Pinecrest Turtle,4B,35000,E;Fractal Frost,16B,,D
Krampus Castle|Krampus Imp,6M,,M;Bloodmoon Howler,75M,,C;Chain Maw,225M,,C;Frost Wendigo,3B,,S;Midnight Mauler,8B,,E;Krampus Skywhale,40B,60000,D
|Nebuloth Kraken,8.5B,,;Jokur,65K,,;Darkhowl,300K,,;Crusabull,10M,,;Mystaroo,750M,,;Leopardess,5B,,;The Golden Tyrant,25B,,;Cornuclaw,800M,,S;Mapleleaf Moose,1.5B,,E;King Gobble,13.5B,,D
|Stormstring,22.5K,,L;Nimbus,35K,,L;Sparkfield,160K,,M;Cloudcurler,6M,,C;Stormflutter,700M,,S;Stormlord Titan,5B,,E;Frost Finch,5M,,;Glacier Claw,60M,,;Arctic Ram,175M,,;Glacierfin,2B,,;Rimeback,5B,,
|Shardsnout,60M,,;Glacialguana,175M,,;Iceroot Boar,2B,,;Bergserker,5B,,;Nightclaw,25B,,;Polar Waddle,90M,,;Quartzback,250M,,;Spectral Prowler,3B,,;Boreal Coil,7.5B,,E;King Prismtusk,30B,,D
|Arctic Dragon,5.5B,,;Frostbite Wyvern,8B,,;Ancient Aurora Dragon,35B,,;Nightglide,75K,,;Biohazard Toad,400K,,;Mindtail Fox,12.5M,,;Photon Gecko,900M,,;Strange Racoon,7.5B,,;Doom Tiger,45B,,
|Mecha Scrambler,7.5B,30000,D;Bone Emperor,7.5B,,D;Skeletal Sabertooth,9B,60000,D;Voidseer Pumpkin,14B,,D;Cursed Monarch,12.5B,,D;Zombified Bone Emperor,14B,,;Sapphire Leviathan,15B,,;Titan Zero,20B,,;Peppermint Dragon,20B,,
|Tree Spirit,4B,,E;Frosted Sovereign,27B,,D;Archdemon Dragon,1.25B,120000,;Ember Dragon,600M,14000,;Void Dragon,120M,12000,;Drilla,100M,5000,;Scorched Dragon,35M,120000,;Shadow Dragon,25M,10000,;Baby Aurora Dragon,5M,8000,
|Mecha Dreadscale,4B,35,X;Dreadscale,2B,35,X;Mecha Krakenoid,1B,35,X;Mecha Crocodon,680M,35,X;Krakenoid,500M,35,X;Mecha Crawler,320M,35,X;Mecha Froggo,155M,35,X;Mecha Scorpio,45M,35,X;Crocodon,30M,35,X;Crawler,1.5M,35,X;Froggo,50K,35,X;Scorpio,10K,35,X
|Strawberry Elephant,110M,35000,B;Bomboclat Crocolat,20M,7000,B;Mangolini Parrochini,800K,1500,B;Belula Beluga,40K,800,B;Bananita Dolphinita,400,300,B;Tung Tung Sahur,100,35,B
|Headless Horseman,8.5B,,D;Pumpkin King,8.5B,,D;Luminous Cthulhu,6.5B,13000,D;Sabertooth,5B,60000,D;Octophant,4B,30000,D;Shattered Colossus,3.5B,16000,D;Cthulhu,3B,13000,D
|Skeletal Gigantus,4B,35000,E;Gorillastein,3.5B,,E;Pumpkin Brute,3.5B,,E;Engine Snail,3B,,E;Luminous Terra Snapper,2.5B,60000,E;Pink Dragon Experiment 010,2.5B,,E;Skeletal Dunkleosteus,2.5B,20000,E;Soul Phantom,2.5B,,E;Dreadstinger,2B,4000,E;Luminous Electric Eel,1.75B,45,E;Shelltide Voyager,1.6B,,E;Ghost Fish,1.5B,,E;Nuclear Mantis,1.5B,2000,E;Phantom Dragon,1.5B,,E;Gigantus,1B,,E;Rhinobear,1B,20000,E;Void Serpent,900M,14000,E;Shattered Drake,800M,30000,E;Terra Snapper,750M,60000,E;World Eater,500M,25000,E;Ghost Reaper,300M,,E
|Werewolf,1.3B,,S;Skeletal Giant Sloth,900M,12000,S;Eyeball Crab,825M,1200,S;Skeletal Terrorbird,750M,6000,S;Luminous Abyss Shark,600M,60000,S;Mecha Chompa,600M,1234,S;Skeletal Glyptodon,550M,3000,S;Luminous Spirit Manta,500M,450,S;Nuceodile,500M,6000,S;BloodBloom,450M,,S;Grave Cerberus,450M,,S;Luminous Spike,350M,250,S;Pumpkin Golem,350M,,S;Sharkodile,350M,30000,S;Dunkleosteus,300M,20000,S;Vespera,300M,,S;Experiment 001,285M,,S;Race Cheetah,250M,,S;Electric Eel,200M,45,S;Shardwing,145M,9500,S;Graveyard Brute,75M,,S;Mawbreaker,60M,13000,S;Wendigo,15M,12000,S;Midnight Mimic,2.35M,,S;Ostrich,2.15M,,S;Abyss Overlord,1.25M,13000,S
|Three Headed Chicken,165M,24,C;Hexed Pumpkin,150M,,C;Haunted Scorpio,30M,,C;Toucax,30M,12,C;Spiderpig,25M,180,C;Patchwork Imp,20M,,C;Phantom Banshee,20M,,C;Race Bird,16M,,C;Stacked Turtle,12M,300,C;Shattered Ram,8M,13000,C;Tombstone Bear,6M,,C;Giant Sloth,4M,12000,C;Scarecrow,3M,,C;Spirit Knight,3M,,C;Abyss Shark,2.5M,60000,C;Dreadclaw,2.2M,9000,C;Radcoon,2.2M,25,C;Uncoiled Armadillo,625K,1234,C;Ventinal,585K,10000,C;Nibbles 013,185K,,C
|Citadel Snail 007,12.5M,,M;Crowshade,4.5M,,M;Toadstool,1.6M,,M;Frogfly,1.25M,25,M;Bell Scream,1M,,M;Race Lizard,800K,,M;Shardling,450K,13000,M;Wheel Hamster,450K,4,M;Candlefang,225K,,M;Riftwing,220K,13000,M;Toxic Rat,180K,8,M;Night Fang,160K,,M;Terrorbird,110K,6000,M;Hollow Bat,80K,,M;Spirit Manta,75K,450,M;Voidmaw,50K,13000,M
|Executive Raccoon,3.5M,,L;Mimic Chest,600K,,L;Hooded Gerbil,300K,,L;Coffin Crawler,175K,,L;Race Seahorse,140K,,L;Eye Bat 021,115K,,L;Jesterpop,40K,,L;Pumpkin Fiend,35K,,L;Void Angler,30K,13000,L;Glyptodon,22.5K,3000,L;Candy Corn,17.5K,,L;Spike,15K,250,L;Rift Eye,11K,13000,L;Bubblelord,5K,,P;Whiskers,2K,,P
]]

	local UNITS = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No" }
	local function plain(s) return (tostring(s):gsub("<.->", "")) end
	local function trim(s) return (s:match("^%s*(.-)%s*$")) end
	local function key(s) return (tostring(s):lower():gsub("[^%a%d]", "")) end

	-- word order does not matter: "Arctic + Frostbite Prismare (9,480Kg)" == "arctic frostbite prismare"
	local normCache, normCount = {}, 0
	local function norm(s)
		local hit = normCache[s]
		if hit then return hit end
		local text = plain(s):lower():gsub("%b()", " "):gsub("%b[]", " "):gsub("[%d%.,]+%s*[kmbt]?kg", " ")
		local words = {}
		for word in text:gmatch("[%a']+") do words[#words + 1] = word end
		table.sort(words)
		hit = table.concat(words, " ")
		if normCount > 4000 then normCache, normCount = {}, 0 end
		normCache[s], normCount = hit, normCount + 1
		return hit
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

	local function weightOf(v) -- 983, "983Kg", "265Kkg", "1.03Mkg", "Name (9,480Kg)"
		if type(v) == "number" then return v end
		if type(v) ~= "string" then return nil end
		local digits, unit = plain(v):lower():gsub(",", ""):match("([%d%.]+)%s*([kmbt]?)kg")
		local number = tonumber(digits)
		if not number then return nil end
		return number * (unit == "k" and 1e3 or unit == "m" and 1e6 or unit == "b" and 1e9 or unit == "t" and 1e12 or 1)
	end

	local function short(n)
		local i = 0
		while n >= 1000 and i < #UNITS do n, i = n / 1000, i + 1 end
		local text = n >= 100 and string.format("%.0f", n) or (string.format("%.1f", n):gsub("%.0$", ""))
		return text .. (UNITS[i] or "")
	end

	local function money(n) -- "$3.42T/s"
		local i = 0
		while n >= 999.995 and i < #UNITS do n, i = n / 1000, i + 1 end
		return "$" .. string.format("%.2f", n) .. (UNITS[i] or "") .. "/s"
	end

	local function kilos(n) -- "983kg", "265Kkg", "1.03Mkg"
		local units, i = { "", "K", "M", "B" }, 1
		while n >= 999.5 and i < 4 do n, i = n / 1000, i + 1 end
		local text = string.format(n >= 100 and "%.0f" or n >= 10 and "%.1f" or "%.2f", n)
		if text:find(".", 1, true) then text = (text:gsub("0+$", ""):gsub("%.$", "")) end
		return text .. units[i] .. "kg"
	end

	local function clock(s) -- "6h 31m", or "38m 17s" under an hour
		if s <= 0 then return "READY" end
		s = math.floor(s)
		if s >= 3600 then return string.format("%dh %dm", math.floor(s / 3600), math.floor(s % 3600 / 60)) end
		return string.format("%dm %ds", math.floor(s / 60), s % 60)
	end

	local function seconds(text) -- reads the game's own countdown text
		local low = trim(plain(text):lower())
		if low == "ready" or low == "ready!" or low == "hatch!" or low:find("ready to hatch", 1, true) then return 0 end
		if low:find("[%$/]") then return nil end
		local h, m, s = low:match("(%d+):(%d%d):(%d%d)")
		if h then return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s) end
		m, s = low:match("^(%d+):(%d%d)$")
		if m then return tonumber(m) * 60 + tonumber(s) end
		local total
		for n, unit in low:gmatch("(%d+)%s*([dhms])%f[%A]") do
			total = (total or 0) + tonumber(n) * (unit == "d" and 86400 or unit == "h" and 3600 or unit == "m" and 60 or 1)
		end
		return total
	end

	local function asRarity(v)
		if type(v) ~= "string" then return nil end
		local low = plain(v):lower()
		for _, r in ipairs(RARITIES) do
			if low == r:lower() then return r end
		end
	end

	local function asset(v) -- anything that can be used as an image id
		if type(v) == "number" then return v > 10000 and "rbxassetid://" .. string.format("%.0f", v) or nil end
		if type(v) ~= "string" then return nil end
		if v:find("^rbx") or v:find("^http") then return v end
		return v:find("^%d%d%d%d%d+$") and "rbxassetid://" .. v or nil
	end

	local function looksUid(s) -- internal ids must never be shown as a pet name
		return type(s) == "string" and #s >= 8 and s:find("^[%w%-_:{}]+$") ~= nil and s:find("%d") ~= nil
			and (s:find("Slot_%d") ~= nil or s:find("%x%x%x%x%x%x%x%x") ~= nil)
	end

	local biomeKeys = {}
	for _, name in ipairs(BIOMES) do biomeKeys[key(name)] = name end
	for alias, name in pairs({
		alien = "Alien Planet", aliens = "Alien Planet", abyss = "Abyss Ocean", ocean = "Abyss Ocean",
		angelsanddemons = "Angels & Demons", angelsvsdemons = "Angels & Demons", candycane = "Candycane Forest",
		nutcracker = "Nutcracker Kingdom", krampus = "Krampus Castle",
	}) do biomeKeys[alias] = name end

	local species, petIcons, aliases = {}, {}, {}
	local RARITY_CODE = {
		D = "Divine", E = "Eternal", S = "Secret", C = "Cosmic", M = "Mythic", L = "Legendary",
		P = "Epic", R = "Rare", U = "Uncommon", O = "Common", B = "Brainrot", X = "Monster",
	}
	for row in PETS:gmatch("[^\r\n]+") do
		local biome, list = row:match("^([^|]*)|(.*)$")
		for entry in (list or ""):gmatch("[^;]+") do
			local name, income, weight, code = entry:match("^([^,]+),([^,]*),([^,]*),(.*)$")
			if name then
				species[key(name)] = {
					name = name, biome = biome ~= "" and biome or nil, income = toNumber(income),
					weight = tonumber(weight), rarity = RARITY_CODE[code],
				}
			end
		end
	end

	-- ----- mutations and names -----
	local MUTATION_BY_KEY, MULTIPLIER = { artic = "Arctic", alien = "Abducted" }, {}
	for _, m in ipairs(MUTATION_INFO) do
		MUTATION_BY_KEY[key(m[1])] = m[1]
		MULTIPLIER[m[1]] = m[2] or nil
	end

	local function addMutation(list, value)
		if type(value) ~= "string" then return end
		for part in plain(value):gmatch("[^,+|/;]+") do
			part = trim(part)
			local k = key(part)
			if k ~= "" and k ~= "none" and k ~= "normal" and #part < 30 then
				local name = MUTATION_BY_KEY[k] or part
				if not list[name] then
					list[name] = true
					list[#list + 1] = name
				end
			end
		end
	end

	local function addMutations(list, v) -- "Arctic + Wanted", { "Arctic" }, { Arctic = true } or { { Name = "Arctic" } }
		if type(v) == "string" then
			addMutation(list, v)
		elseif type(v) == "table" then
			local named = {} -- entries without an order are sorted, so the tags do not jump around
			for k, item in pairs(v) do
				if type(item) == "table" then item = rawget(item, "Name") or rawget(item, "name") or rawget(item, "Id") end
				if type(item) ~= "string" then item = item and type(k) == "string" and MUTATION_BY_KEY[key(k)] end
				if type(item) == "string" then
					named[#named + 1] = { order = type(k) == "number" and string.format("%04d", k) or item, name = item }
				end
			end
			table.sort(named, function(a, b) return tostring(a.order) < tostring(b.order) end)
			for _, m in ipairs(named) do addMutation(list, m.name) end
		end
	end

	local function lookup(name)
		for _, k in ipairs({ key(name), key((name:gsub("%s*[Ee]gg$", ""))) }) do
			local pet = species[k] or aliases[k] and species[key(aliases[k])]
			if pet then return pet end
		end
	end

	local function parseName(text) -- "Arctic + Wanted Prismare (265,000Kg)" -> pet, mutations
		text = trim((plain(text):gsub("%b()", " "):gsub("%b[]", " ")))
		local mutations, parts = {}, {}
		for part in text:gmatch("[^+]+") do parts[#parts + 1] = trim(part) end
		local last = table.remove(parts) or ""
		for _, part in ipairs(parts) do addMutation(mutations, part) end
		local pet = lookup(last)
		while not pet do -- peel mutation words off the front, one or two words at a time
			local word, rest = last:match("^(%S+)%s+(.+)$")
			if word and MUTATION_BY_KEY[key(word)] then
				addMutation(mutations, word)
				last = rest
			else
				local a, b, tail = last:match("^(%S+)%s+(%S+)%s+(.+)$")
				if not (a and MUTATION_BY_KEY[key(a .. b)]) then break end
				addMutation(mutations, a .. " " .. b)
				last = tail
			end
			pet = lookup(last)
		end
		return pet, mutations
	end

	local nameCache, nameCount = {}, 0
	local function speciesFrom(v) -- "EggModels/Prismare" or "Spirit Bloom Krampus Skywhale"
		if type(v) ~= "string" or v == "" or #v > 90 or looksUid(v) then return nil end
		local hit = nameCache[v]
		if hit == nil then
			local pet, mutations = parseName(v:match("([^/\\]+)$") or v)
			hit = pet and { pet, mutations } or false
			if nameCount > 3000 then nameCache, nameCount = {}, 0 end
			nameCache[v], nameCount = hit, nameCount + 1
		end
		if hit then return hit[1], hit[2] end
	end

	-- ----- data stored on the instances themselves -----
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
			c = { t = tick(), list = list, xenn = true }
			nodeCache[model] = c
		end
		return c.list
	end

	local function absorb(found, name, value)
		if value == nil or value == "" then return end
		local k = tostring(name):lower():gsub("[%s_]", "")
		if found[k] == nil then found[k] = value end
	end

	local function absorbText(found, name, text)
		text = plain(text)
		local low = text:lower()
		if low:find("/s%f[%A]") then
			absorb(found, "persecond", text)
		elseif low:find("%d%s*[kmbt]?kg") then
			absorb(found, "weight", text)
		elseif low:find("^x%d") then
			absorb(found, "sizemultiplier", text)
		elseif low == "ready" or low:find("^%d+%s*[dhms]%f[%A]") or low:find("%d:%d%d") then
			absorb(found, "timertext", text)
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

	-- ----- data the game keeps in its own memory (needs getgc) -----
	local linked, slots, asked = {}, {}, {}
	local lastScan, scanning = -100, false
	local ID_FIELDS = {
		"Id", "ID", "id", "Uid", "UID", "uid", "UUID", "Uuid", "uuid", "GUID", "Guid", "guid",
		"Key", "key", "EggId", "eggId", "ItemId", "itemId", "Name", "Model", "model", "Instance", "instance", "Tool",
	}

	local function keysFor(obj) -- everything the game might file this egg under
		local keys, name = { obj }, obj.Name
		if looksUid(name) then keys[#keys + 1] = name end
		local slot = name:match("([^_]+:Slot_%d+)$")
		if slot and slot ~= name then keys[#keys + 1] = slot end
		local guid = name:match("^%d+_([%x%-]+)$")
		if guid then keys[#keys + 1] = guid end
		for _, v in pairs(obj:GetAttributes()) do
			if looksUid(v) then keys[#keys + 1] = v end
		end
		return keys
	end

	-- a row with any of these is one particular pet or egg somebody owns, not a species' base stats
	local OWNED = { mutations = true, mutation = true, uid = true, uuid = true, guid = true, owner = true, ownerid = true, placedat = true, sizemultiplier = true }

	local function learnEntry(name, entry) -- one row of a pet table found in the game
		local rarity, income, weight, icon, shown, home, grow
		for field, v in pairs(entry) do
			if type(field) == "string" then
				local f = key(field)
				if OWNED[f] then return end
				if f == "rarity" then
					rarity = asRarity(v)
				elseif (f == "area" or f == "biome" or f == "zone") and type(v) == "string" then
					home = biomeKeys[key(v)]
				elseif type(v) == "number" and (f == "hatchtime" or f == "hatchduration" or f == "growtime" or f == "growthtime" or f == "growseconds" or f == "growthseconds") then
					grow = v
				elseif f == "displayname" and type(v) == "string" then
					shown = v
				elseif f == "name" and type(name) ~= "string" then
					name = v
				elseif type(v) == "number" and (f:find("persec") or f == "income" or f == "baseincome" or f == "earnings" or f == "cps") then
					income = v
				elseif type(v) == "number" and (f == "baseweight" or f == "baseweightkg" or f == "referenceweight" or f == "modelweight") then
					weight = v
				elseif f:find("icon") or f:find("image") or f == "thumbnail" or f == "textureid" then
					icon = icon or asset(v)
				end
			end
		end
		if shown and type(name) == "string" and key(name) ~= key(shown) then aliases[key(name)] = shown end
		name = shown or name
		if type(name) ~= "string" or looksUid(name) or name:find("+", 1, true) or not (rarity or income) then return end
		local k = key(name)
		local pet = species[k]
		if not pet then
			if not income then return end -- gear and eggs have rarities too
			pet = { name = name }
			species[k] = pet
		end
		pet.rarity = rarity or pet.rarity
		if income and (not pet.income or (income > pet.income / 3 and income < pet.income * 3)) then pet.income = income end
		pet.weight = weight or pet.weight
		pet.biome = pet.biome or home
		pet.grow = grow or pet.grow
		if icon then petIcons[k] = icon end
	end

	local function learnTable(t)
		local n = 0
		for name, entry in pairs(t) do
			n = n + 1
			if n > 600 then return end
			if type(entry) == "table" then learnEntry(name, entry) end
		end
	end

	local function scanMemory()
		if not getgc then return end
		for id in pairs(asked) do
			if typeof(id) == "Instance" and not id.Parent then asked[id] = nil end
		end
		local wanted = {}
		for id, n in pairs(asked) do
			wanted[id] = true
			asked[id] = n + 1
		end
		local found, newSlots = {}, {}
		local function link(id, record)
			if rawget(record, "xenn") then return end -- one of our own tables
			local list = found[id]
			if not list then
				list = { xenn = true }
				found[id] = list
			end
			for _, other in ipairs(list) do
				if other == record then return end
			end
			if #list < 6 then list[#list + 1] = record end
		end
		for i, t in ipairs(getgc(true)) do
			if i % 5000 == 0 then task.wait() end
			if type(t) == "table" and t ~= species then
				local k, v = next(t)
				if type(k) == "userdata" or looksUid(k) then
					for id in pairs(wanted) do
						local record = rawget(t, id)
						if type(record) == "table" then link(id, record) end
					end
				elseif type(v) == "table" and (rawget(v, "Rarity") or rawget(v, "rarity")) then
					learnTable(t)
				end
				for _, field in ipairs(ID_FIELDS) do
					local id = rawget(t, field)
					if id ~= nil and wanted[id] then link(id, t) end
				end
				-- the game's bag and hotbar keep a { Tool, Frame } table per slot
				local frame = rawget(t, "Frame")
				if frame and (rawget(t, "Tool") or rawget(t, "Index")) and typeof(frame) == "Instance" and frame:IsA("GuiObject") then
					newSlots[#newSlots + 1] = t
				end
			end
		end
		linked, slots, nameCache, nameCount = found, newSlots, {}, 0
	end

	local function request(keys)
		for _, id in ipairs(keys) do
			if asked[id] == nil then asked[id] = 0 end
		end
	end

	local function poll() -- scans in the background when something new shows up, else now and then
		if not getgc or scanning then return end
		local fresh = false
		for _, n in pairs(asked) do
			if n == 0 then fresh = true break end
		end
		if tick() - lastScan < (fresh and 12 or 60) then return end
		scanning, lastScan = true, tick()
		task.spawn(function()
			local ok, err = pcall(scanMemory)
			if not ok then warn("Scan: " .. tostring(err)) end
			scanning = false
		end)
	end

	local function recordsFor(keys)
		local list, seen = {}, {}
		for _, id in ipairs(keys) do
			for _, t in ipairs(linked[id] or {}) do
				if not seen[t] then
					seen[t] = true
					list[#list + 1] = t
				end
			end
		end
		return list
	end

	local function merge(record, found, mutations, strings, depth)
		local n = 0
		for k, v in pairs(record) do
			n = n + 1
			if n > 80 then return end
			if type(k) == "string" then
				local low, kind = k:lower(), typeof(v)
				if low:find("mutation", 1, true) or low == "traits" or low == "modifiers" then
					addMutations(mutations, v)
				elseif kind == "table" then
					if depth < 2 then merge(v, found, mutations, strings, depth + 1) end
				elseif kind == "string" or kind == "number" or kind == "boolean" then
					absorb(found, k, v)
					if kind == "string" then strings[#strings + 1] = v end
				end
			end
		end
	end

	-- ----- putting one egg together -----
	local function bakedName(obj)
		local id = obj:GetAttribute("UG_REPLAY_BAKED_ID")
		if type(id) == "string" and id:sub(1, 10) == "EggModels/" then return id:sub(11) end
	end

	local function pretty(name)
		return (name:gsub("(%l)(%u)", "%1 %2"):gsub("%s+Egg$", ""))
	end

	local function remaining(found) -- seconds until hatch, from whatever time fields the game stores
		local now = workspace:GetServerTimeNow()
		local function stamp(v)
			v = tonumber(v)
			if v and v > 1e12 then v = v / 1000 end
			return v and v > 1e9 and v or nil
		end
		local left
		for _, k in ipairs({ "hatchat", "hatchesat", "readyat", "finishat", "finishtime", "finishesat", "endtime", "endsat", "hatchend", "hatchendtime", "completeat", "hatchtime" }) do
			local v = stamp(found[k])
			if v then left = v - now break end
		end
		if not left then
			local start, length
			for _, k in ipairs({ "placedat", "placedtime", "placetime", "startedat", "starttime", "hatchstart", "hatchstarttime" }) do
				start = start or stamp(found[k])
			end
			for _, k in ipairs({ "hatchduration", "hatchtime", "growtime", "incubationtime", "duration" }) do
				local v = tonumber(found[k])
				if not length and v and v > 0 and v < 1e7 then length = v end
			end
			length = length or tonumber(found.petgrow)
			if start and length then
				local speed = tonumber(found.growthspeedmultiplier) or 1
				length = length - (tonumber(found.nightgrowthcreditseconds) or 0)
				left = start + length / (speed > 0 and speed or 1) - now
			end
		end
		left = left or tonumber(found.timeleft) or tonumber(found.remainingtime) or tonumber(found.timeremaining) or tonumber(found.secondsleft)
		if left and left < 30 * 86400 then return math.max(left, 0) end
	end

	-- the game's own formula: base x (1 + mutation bonuses) x size^1.85, flatter above size 5
	local function sizeBoost(size)
		if size <= 5 then return size ^ 1.85 end
		return size ^ 1.2 * 125 ^ (13 / 60)
	end
	local function mutationBoost(list)
		local total = 1
		for _, name in ipairs(list) do
			local m = MULTIPLIER[name]
			if m then total = total + m - 1 end
		end
		return total
	end

	local function first(convert, ...)
		for i = 1, select("#", ...) do
			local v = convert((select(i, ...)))
			if v then return v end
		end
	end

	local NAME_FIELDS = {
		"assetcategory", "petname", "pet", "species", "animal", "animalname", "creature", "assetname", "asset", "petid",
		"hatch", "hatchresult", "result", "reward", "content", "contents", "inside", "category",
	}

	local function describe(obj) -- one egg: a model in the world, or a tool in your bag
		local found = readInfo(obj)
		local keys = keysFor(obj)
		for _, field in ipairs({ "uid", "uuid", "guid", "id", "eggid", "itemid" }) do
			if looksUid(found[field]) then keys[#keys + 1] = found[field] end
		end
		request(keys)

		local mutations, strings = {}, {}
		local records = recordsFor(keys)
		for _, record in ipairs(records) do merge(record, found, mutations, strings, 0) end
		addMutations(mutations, found.mutations)
		addMutations(mutations, found.mutation)
		for k, name in pairs(MUTATION_BY_KEY) do
			if found[k] == true then addMutation(mutations, name) end
		end
		if obj:IsA("Tool") then
			local _, fromTitle = parseName(obj.Name)
			addMutations(mutations, fromTitle)
		end

		local baked = bakedName(obj)
		if not baked then -- placed eggs are named by id, the model id sits on a child
			for _, d in ipairs(dataNodes(obj)) do
				local id = d:GetAttribute("UG_REPLAY_BAKED_ID")
				if type(id) == "string" then baked = id:match("[^/]+$") break end
			end
		end

		local candidates = {}
		local function consider(v)
			if type(v) == "string" then candidates[#candidates + 1] = v end
		end
		local category = type(found.assetcategory) == "string" and found.assetcategory or nil
		if category then category = aliases[key(category)] or category end
		consider(category)
		for _, field in ipairs(NAME_FIELDS) do consider(found[field]) end
		consider(baked)
		consider(obj.Name)
		for _, field in ipairs({ "name", "displayname", "eggname", "egg", "eggtype" }) do consider(found[field]) end
		for _, v in ipairs(strings) do consider(v) end
		local pet
		for _, v in ipairs(candidates) do
			local hit, extra = speciesFrom(v)
			if hit then
				pet = hit
				addMutations(mutations, extra)
				break
			end
		end

		local shown = baked or obj.Name
		if looksUid(shown) then shown = nil end
		local name = (pet and pet.name) or category
		if not name and baked and not looksUid(baked) then
			local guess = aliases[key(baked)] or pretty(baked)
			if not biomeKeys[key(guess)] then name = guess end
		end

		-- size on screen is the cube root of (weight / base weight)
		local weight = first(weightOf, found.petweight, found.weight, found.weightkg, found.kg) or weightOf(obj.Name)
		local exact = first(toNumber, found.sizemultiplier, found.petsize, found.sizescale)
		local loose = first(toNumber, found.size, found.scale)
		local base = pet and pet.weight
		local derived = weight and base and (weight / base) ^ (1 / 3)
		local function near(v) return v and math.abs(v - derived) < derived * 0.15 end
		local size = toNumber(found.assetscale)
		if size then
			exact = size
		elseif derived then
			size = near(exact) and exact or near(loose) and loose or derived
		else
			size = exact or loose
		end
		if not weight and size and base then weight = base * size ^ 3 end
		if pet and not base and weight and exact and exact > 0 then pet.weight = weight / exact ^ 3 end

		local value = first(toNumber, found.persecond, found.incomepersecond, found.moneypersecond, found.cashpersecond, found.earningspersecond)
		if not value and pet and pet.income and size then
			value = pet.income * mutationBoost(mutations) * sizeBoost(size)
		end

		-- The pet itself says which biome it is from. "Forest" alone in the game's labels is not proof.
		local function trusted(v)
			local biome = type(v) == "string" and biomeKeys[key(v)]
			return biome ~= "Forest" and biome or nil
		end
		local prefix = obj.Name:match("^(.-):Slot")
		local area = (pet and pet.biome)
			or (baked and biomeKeys[key((baked:gsub("%s*[Ee]gg$", "")))])
			or trusted(prefix and (prefix:gsub("^%d+_", "")))
			or trusted(obj.Parent and obj.Parent.Name)
			or trusted(found.areaid) or trusted(found.area) or trusted(found.biome) or trusted(found.zone)

		found.petgrow = pet and pet.grow
		return {
			name = name,
			eggLabel = shown and pretty(shown) .. " Egg",
			rarity = (pet and pet.rarity) or asRarity(found.rarity) or asRarity(found.odds),
			value = value,
			weight = weight,
			size = size,
			mutations = mutations,
			mutationKnown = #mutations > 0 or #records > 0 or found.mutations ~= nil or found.mutation ~= nil,
			area = area,
			time = found.timertext and seconds(found.timertext) or remaining(found),
			icon = (name and petIcons[key(name)]) or asset(found.peticon) or asset(found.icon) or asset(found.image),
			source = obj, baked = baked, category = category, -- for a 3D picture when there is no icon
		}
	end

	-- ----- learning names and icons from what the game already shows -----
	local living = {} -- [pet key] = a pet seen walking around

	local function learnPets() -- pets walking around show their real name and rarity
		local folder = workspace:FindFirstChild("ClientRenderedAssets")
		if not folder then return end
		for _, model in ipairs(folder:GetChildren()) do
			local id = model:GetAttribute("UG_REPLAY_BAKED_ID")
			local data = type(id) == "string" and model:FindFirstChild("Data")
			if data then
				local odds, display = data:FindFirstChild("Odds"), data:FindFirstChild("DisplayName")
				local short_ = id:match("([^/]+)$") or id
				local rarity = odds and asRarity(odds.Text)
				local text = display and plain(display.Text)
				if text and text ~= "" and not text:find("+", 1, true) then aliases[key(short_)] = text end
				local pet = lookup(text or short_) or lookup(short_)
				if pet and rarity then pet.rarity = rarity end
				living[key(short_)] = model
				if text then living[key(text)] = model end
			end
		end
	end

	local function isEggTool(tool)
		local kind = tool:GetAttribute("ItemType")
		return tool.Name:lower():find("%f[%a]egg%f[%A]") ~= nil or (type(kind) == "string" and kind:lower():find("egg") ~= nil)
	end

	-- A pet you own carries the game's own numbers: exact base weight and base $/s
	local function learnOwned(tool)
		local found = readInfo(tool)
		local shown = type(found.displayname) == "string" and found.displayname or nil
		if shown and type(found.category) == "string" then aliases[key(found.category)] = shown end
		local pet, mutations = parseName(tool.Name)
		if shown then
			pet = species[key(shown)]
			if not pet then
				pet = { name = shown }
				species[key(shown)] = pet
				nameCache, nameCount = {}, 0
			end
		end
		if not pet then return end
		pet.rarity = asRarity(found.rarity) or pet.rarity
		local image = asset(tool.TextureId)
		if image then petIcons[key(pet.name)] = petIcons[key(pet.name)] or image end
		local scale = toNumber(found.scale)
		if not (shown and scale and scale > 0) then return end
		local weight = weightOf(found.weight)
		if weight then pet.weight = weight / scale ^ 3 end
		local value = toNumber(found.persecond)
		addMutations(mutations, found.mutations)
		for _, m in ipairs(mutations) do
			if not MULTIPLIER[m] then return end
		end
		if value then pet.income = value / (mutationBoost(mutations) * sizeBoost(scale)) end
	end

	local function learnTools()
		for _, holder in pairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			for _, tool in ipairs(holder:GetChildren()) do
				if tool:IsA("Tool") and not isEggTool(tool) then learnOwned(tool) end
			end
		end
	end

	local lastIcons = -100
	local function learnIcons() -- menu cards (Index, bag) that name a pet next to its picture
		if tick() - lastIcons < 20 then return end
		lastIcons = tick()
		local owner, score = {}, {}
		for _, d in ipairs(playerGui:GetDescendants()) do
			if d:IsA("TextLabel") and not d:IsDescendantOf(gui) and d.Parent and not d.Text:lower():find("egg") then
				local pet = speciesFrom(d.Text)
				if pet and not petIcons[key(pet.name)] then
					for _, pic in ipairs(d.Parent:GetDescendants()) do
						if pic:IsA("ImageLabel") and pic.Image ~= "" then
							local k = key(pet.name)
							if owner[pic.Image] == nil then owner[pic.Image] = k
							elseif owner[pic.Image] ~= k then owner[pic.Image] = false end
							score[pic.Image] = pic.Name:lower():find("icon") and 2 or 1
						end
					end
				end
			end
		end
		local best = {}
		for image, k in pairs(owner) do
			if k and (not best[k] or score[image] > score[best[k]]) then best[k] = image end
		end
		for k, image in pairs(best) do petIcons[k] = petIcons[k] or image end
	end

	-- ----- 3D models, for a picture when the game gives no icon id -----
	local templates, scores, templatesAt = {}, {}, -100

	local function indexModels()
		if tick() - templatesAt < 60 then return end
		templatesAt, templates, scores = tick(), {}, {}
		for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
			if d:IsA("Model") and d:FindFirstChildWhichIsA("BasePart", true) then
				local path = d.Parent:GetFullName():lower()
				-- a pet folder beats an unlabelled one; an egg folder shows the egg, so it comes last
				local score = path:find("egg") and 1 or path:find("pet") and 4 or 2
				local k = key(d.Name)
				if score > (scores[k] or 0) then templates[k], scores[k] = d, score end
			end
		end
	end

	local function modelFor(...) -- the best model filed under any of these names
		indexModels()
		local best, bestScore = nil, 0
		for i = 1, select("#", ...) do
			local name = select(i, ...)
			if type(name) == "string" then
				local k = key(name)
				if living[k] and living[k].Parent and bestScore < 3 then best, bestScore = living[k], 3 end
				if templates[k] and scores[k] > bestScore then best, bestScore = templates[k], scores[k] end
			end
		end
		return best
	end

	Data.modelFor = modelFor
	Data.plain, Data.key, Data.norm, Data.toNumber, Data.weightOf, Data.short = plain, key, norm, toNumber, weightOf, short
	Data.money, Data.kilos, Data.clock, Data.seconds = money, kilos, clock, seconds
	Data.readInfo, Data.eggInfo, Data.bakedName, Data.pretty, Data.parseName = readInfo, describe, bakedName, pretty, parseName
	Data.learnPets, Data.learnTools, Data.learnIcons = learnPets, learnTools, learnIcons
	Data.keysFor, Data.request, Data.poll, Data.scan, Data.recordsFor = keysFor, request, poll, scanMemory, recordsFor
	Data.slots = function() return slots end
	Data.isEggTool = isEggTool
	Data.own = function(t) return t == asked or t == linked or t == species or rawget(t, "xenn") ~= nil end
	Data.iconFor = function(k) return petIcons[k] end
	Data.biomeOf = function(s) return biomeKeys[key(s)] end
	Data.stats = function()
		local pets, pictures = 0, 0
		for _ in pairs(species) do pets = pets + 1 end
		for _ in pairs(petIcons) do pictures = pictures + 1 end
		return "pets known=" .. pets .. " icons=" .. pictures .. " slot tables=" .. #slots
	end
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
-- The mutation filter gained new entries: switch them on once for people with saved settings
if not saved.allMutations then
	for _, name in ipairs(MUTATIONS) do
		if name ~= "None" and name ~= "Silver" and name ~= "Rainbow" and name ~= "Golden" then sel.mutations[name] = true end
	end
	save("mutations", sel.mutations)
	save("allMutations", true)
end
-- Same for "Icon" under Show: settings saved without it would hide every ESP picture
if not saved.iconOn then
	sel.show.Icon = true
	save("show", sel.show)
	save("iconOn", true)
end
local MIN_STEPS = { 0, 1, 10, 100, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12, 1e13 }
local espSettings = { minStep = saved.minStep or 1, size = saved.espSize or 100, fixed = saved.fixedSize ~= false }

local Esp = {}
do
	local folder = Instance.new("Folder")
	folder.Name = "XennESP"
	folder.Parent = gui
	local marks = {} -- [part] = { gui, icon, tags, title, row }
	local FILTERABLE = allOf(RARITIES)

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

	-- Biome areas found in the map by their names; used when the pet does not settle the biome
	local zones, zonesAt = {}, -100
	local function findZones()
		if tick() - zonesAt < 60 then return end
		zonesAt, zones = tick(), {}
		local groups = {}
		local function look(obj, depth)
			for _, child in ipairs(obj:GetChildren()) do
				local biome = Data.biomeOf(child.Name)
				if biome then
					groups[obj] = groups[obj] or {}
					table.insert(groups[obj], { inst = child, biome = biome })
				elseif depth < 3 and (child:IsA("Folder") or child:IsA("Model")) then
					look(child, depth + 1)
				end
			end
		end
		look(workspace, 1)
		local best, bestCount = nil, 2 -- a real biome folder holds at least 3 different biomes
		for _, group in pairs(groups) do
			local seen, count = {}, 0
			for _, z in ipairs(group) do
				if not seen[z.biome] then seen[z.biome], count = true, count + 1 end
			end
			if count > bestCount then best, bestCount = group, count end
		end
		for _, z in ipairs(best or {}) do
			local x1, x2, z1, z2
			local function add(part)
				if not part:IsA("BasePart") then return end
				local p, s = part.Position, part.Size
				x1, x2 = math.min(x1 or p.X, p.X - s.X / 2), math.max(x2 or p.X, p.X + s.X / 2)
				z1, z2 = math.min(z1 or p.Z, p.Z - s.Z / 2), math.max(z2 or p.Z, p.Z + s.Z / 2)
			end
			add(z.inst)
			for _, d in ipairs(z.inst:GetDescendants()) do add(d) end
			if x1 then zones[#zones + 1] = { biome = z.biome, x1 = x1, x2 = x2, z1 = z1, z2 = z2 } end
		end
	end

	local function zoneAt(pos)
		local best, bestSize
		for _, z in ipairs(zones) do
			if pos.X >= z.x1 and pos.X <= z.x2 and pos.Z >= z.z1 and pos.Z <= z.z2 then
				local size = (z.x2 - z.x1) * (z.z2 - z.z1)
				if not best or size < bestSize then best, bestSize = z.biome, size end
			end
		end
		return best
	end

	local function placeEggs(list) -- biome for field eggs whose pet did not settle it
		findZones()
		local settled = {}
		for _, e in ipairs(list) do
			e.info.area = e.info.area or zoneAt(e.part.Position)
			if e.info.area then settled[#settled + 1] = e end
		end
		for _, e in ipairs(list) do
			if not e.info.area then -- borrow from the closest egg that is certain
				local nearest = 150
				for _, other in ipairs(settled) do
					local distance = (other.part.Position - e.part.Position).Magnitude
					if distance < nearest then nearest, e.info.area = distance, other.info.area end
				end
			end
		end
	end

	-- Filters only hide an egg when the needed fact is known
	local function passes(info)
		if info.rarity and FILTERABLE[info.rarity] and not sel.rarities[info.rarity] then return false end
		if info.mutationKnown then
			local allowed = #info.mutations == 0 and sel.mutations.None == true
			for _, m in ipairs(info.mutations) do
				if sel.mutations[m] or not MUTATION_HEX[m:lower()] then allowed = true end
			end
			if not allowed then return false end
		end
		local minimum = MIN_STEPS[espSettings.minStep] or 0
		return not (minimum > 0 and info.value and info.value < minimum)
	end

	-- Mutations on top, pet name in the middle, stats underneath
	local function eggSpec(info, kind, owner)
		local show, tags, length = sel.show, {}, 0
		if show.Mutation then
			for _, m in ipairs(info.mutations) do
				tags[#tags + 1] = font(MUTATION_HEX[m:lower()] or "#ffffff", escape(m:upper()))
				length = length + #m + 1
			end
		end
		local color = info.rarity and RARITY_HEX[info.rarity] or "#ffffff"
		local title
		if show.Name then
			title = info.name or (info.eggLabel and "Unknown pet (" .. info.eggLabel .. ")") or "Unknown pet"
		end
		local row = {}
		if show.Rarity and info.rarity then row[#row + 1] = font(color, info.rarity) end
		if show.Value and info.value then row[#row + 1] = font("#7dff86", Data.money(info.value)) end
		if show.Size and info.size then row[#row + 1] = string.format("x%.2f", info.size) end
		if show.Weight and info.weight then row[#row + 1] = Data.kilos(info.weight) end
		if kind == "field" then
			if show.Area and info.area then row[#row + 1] = escape(info.area) end
		else
			if info.time then row[#row + 1] = info.time <= 0 and font("#7dff86", "READY") or Data.clock(info.time) end
			if owner then row[#row + 1] = escape(owner) end
		end
		return {
			tags = table.concat(tags, "  "), tagLines = math.ceil(length / 50), title = title,
			color = hexColor(color), row = table.concat(row, "  "), icon = info.icon,
			-- no icon id: use the pet's model, or the egg itself as the last resort
			look = show.Icon and not info.icon and (Data.modelFor(info.name, info.baked, info.category) or info.source) or nil,
		}
	end

	-- A still 3D copy of a model, framed by its own camera
	local function portrait(view, source)
		for _, old in ipairs(view:GetChildren()) do
			if not old:IsA("UIConstraint") then old:Destroy() end
		end
		local ok, copy = pcall(function()
			local was = source.Archivable
			source.Archivable = true
			local clone = source:Clone()
			source.Archivable = was
			return clone
		end)
		if not ok or not copy then return false end

		local low, high -- the box around the visible parts (invisible hitboxes would shrink the pet)
		local all = copy:GetDescendants()
		all[#all + 1] = copy
		for _, d in ipairs(all) do
			if d:IsA("LuaSourceContainer") or d:IsA("LayerCollector") or d:IsA("Sound") then
				d:Destroy()
			elseif d:IsA("BasePart") and d.Transparency < 0.95 then
				local cf, half = d.CFrame, d.Size / 2
				local x, y, z = cf.RightVector, cf.UpVector, cf.LookVector
				local reach = Vector3.new(
					math.abs(x.X) * half.X + math.abs(y.X) * half.Y + math.abs(z.X) * half.Z,
					math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z,
					math.abs(x.Z) * half.X + math.abs(y.Z) * half.Y + math.abs(z.Z) * half.Z)
				local a, b = cf.Position - reach, cf.Position + reach
				low, high = low and low:Min(a) or a, high and high:Max(b) or b
			end
		end
		if not low then copy:Destroy() return false end

		local centre, radius = (low + high) / 2, (high - low).Magnitude / 2
		local root = copy:IsA("Model") and copy.PrimaryPart
		local front = root and root.CFrame.LookVector or Vector3.new(0, 0, -1)
		local right = root and root.CFrame.RightVector or Vector3.new(1, 0, 0)
		local direction = (front + right * 0.6 + Vector3.new(0, 0.35, 0)).Unit
		local camera = make("Camera", { FieldOfView = 30 }, view)
		camera.CFrame = CFrame.lookAt(centre + direction * (radius / math.tan(math.rad(15))), centre)
		view.CurrentCamera = camera
		copy.Parent = view
		return true
	end

	local function draw(part, spec)
		local mark = marks[part]
		if not mark then
			local bb = make("BillboardGui", { AlwaysOnTop = true, StudsOffset = Vector3.new(0, 4, 0), Adornee = part }, folder)
			local function textLabel(rich)
				return make("TextLabel", {
					BackgroundTransparency = 1, RichText = rich, Font = BOLD, TextColor3 = C.white,
					TextStrokeTransparency = 0.25, TextWrapped = true,
				}, bb)
			end
			-- the picture slot holds either the game's icon or a 3D view of the pet
			local pic = make("Frame", { BackgroundTransparency = 1, Visible = false }, bb)
			local view = make("ViewportFrame", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0), Ambient = Color3.fromRGB(200, 200, 200), LightColor = C.white,
			}, pic)
			make("UIAspectRatioConstraint", { AspectRatio = 1 }, view)
			mark = {
				gui = bb, pic = pic, view = view,
				icon = make("ImageLabel", {
					BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Size = UDim2.new(1, 0, 1, 0),
				}, pic),
				tags = textLabel(true), title = textLabel(false), row = textLabel(true),
			}
			marks[part] = mark
		end
		local scale = espSettings.size / 100
		local showIcon = sel.show.Icon == true
		local image = showIcon and spec.icon or nil
		local look = showIcon and not image and spec.look or nil
		if look and (mark.look ~= look or not mark.framed) then
			mark.look, mark.framed = look, portrait(mark.view, look)
		end
		local hasIcon = image ~= nil or (look ~= nil and mark.framed)
		mark.icon.Visible, mark.view.Visible = image ~= nil, image == nil
		-- { object, height, text size }
		local stack = {
			{ mark.pic, hasIcon and 34 or 0 },
			{ mark.tags, spec.tags ~= "" and spec.tagLines * 11 or 0, 9 },
			{ mark.title, spec.title and (spec.small and 14 or 21) or 0, spec.small and 12 or 18 },
			{ mark.row, spec.row ~= "" and 14 or 0, 11 },
		}
		local total = 0
		for _, s in ipairs(stack) do total = total + s[2] end
		total = math.max(total, 1)
		local fixed = espSettings.fixed
		if fixed then
			mark.gui.Size = UDim2.new(0, math.floor(420 * scale), 0, math.floor(total * scale))
		else
			mark.gui.Size = UDim2.new(26 * scale, 0, total / 16 * scale, 0)
		end
		if image then mark.icon.Image = image end
		mark.tags.Text, mark.title.Text, mark.row.Text = spec.tags, spec.title or "", spec.row
		mark.title.TextColor3 = spec.color or C.white
		local y = 0
		for _, s in ipairs(stack) do
			local item, height, textSize = s[1], s[2], s[3]
			item.Visible = height > 0
			item.Position, item.Size = UDim2.new(0, 0, y / total, 0), UDim2.new(1, 0, height / total, 0)
			if textSize then
				item.TextScaled = not fixed
				if fixed then item.TextSize = math.floor(textSize * scale + 0.5) end
			end
			y = y + height
		end
	end

	-- The game's own hatch countdown, if it draws one over the egg
	local function gameTimers()
		local list = {}
		for _, d in ipairs(playerGui:GetDescendants()) do
			if d:IsA("BillboardGui") and d.Adornee and not d:IsDescendantOf(gui) then list[#list + 1] = d end
		end
		return list
	end
	local function timerFor(model, billboards)
		for _, bb in ipairs(billboards) do
			local at = bb.Adornee
			if at and (at == model or at:IsDescendantOf(model)) then
				for _, d in ipairs(bb:GetDescendants()) do
					local left = d:IsA("TextLabel") and Data.seconds(d.Text)
					if left then return left end
				end
			end
		end
	end

	function Esp.refresh()
		local wanted = {}
		if flags.eggs or flags.pen or flags.otherPens then
			Data.learnPets()
			Data.learnTools()
			Data.learnIcons()
		end
		if flags.eggs then
			local list = {}
			for _, egg in ipairs(Esp.fieldEggs()) do
				local part = partOf(egg)
				if part then list[#list + 1] = { part = part, info = Data.eggInfo(egg) } end
			end
			placeEggs(list)
			for _, e in ipairs(list) do
				if passes(e.info) then wanted[e.part] = eggSpec(e.info, "field") end
			end
		end
		if flags.pen or flags.otherPens then
			local billboards = gameTimers()
			for _, e in ipairs(Esp.placedEggs()) do
				local mine = e.owner == player.UserId
				local part = ((mine and flags.pen) or (not mine and flags.otherPens)) and partOf(e.model)
				if part then
					local info = Data.eggInfo(e.model)
					info.time = timerFor(e.model, billboards) or info.time
					local owner = not mine and Players:GetPlayerByUserId(e.owner)
					wanted[part] = eggSpec(info, "pen", owner and owner.Name or nil)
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
					wanted[root] = { tags = "", tagLines = 0, title = plr.Name, small = true, row = row }
				end
			end
		end
		if flags.eggs or flags.pen or flags.otherPens then Data.poll() end
		for part, mark in pairs(marks) do
			if not wanted[part] then
				mark.gui:Destroy()
				marks[part] = nil
			end
		end
		for part, spec in pairs(wanted) do draw(part, spec) end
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

-- ===== Inventory values: on the game's bag and hotbar =====
local Bag = {}
do
	local labels = {} -- [slot] = our value label
	local toolCache = setmetatable({}, { __mode = "k" })
	local cardImages = setmetatable({}, { __mode = "k" }) -- [tool] = pictures seen on its slot

	local function toolData(tool)
		local c = toolCache[tool]
		if not c or tick() - c.t > (c.egg and 3 or 15) then
			c = {
				t = tick(), xenn = true, tool = tool, egg = Data.isEggTool(tool),
				key = Data.norm(tool.Name), image = tool.TextureId or "",
			}
			if c.egg then -- an egg shows what the pet inside will earn
				local info = Data.eggInfo(tool)
				c.value, c.weight, c.kind = info.value, info.weight, c.key
			else
				local found = Data.readInfo(tool)
				local pet = Data.parseName(tool.Name)
				c.value = Data.toNumber(found.persecond or found.incomepersecond or found.moneypersecond or found.income)
				c.weight = Data.weightOf(found.weight or found.kg) or Data.weightOf(tool.Name)
				if not c.value and pet then c.value = Data.eggInfo(tool).value end
				c.kind = pet and Data.key(pet.name) or c.key
			end
			toolCache[tool] = c
		end
		return c
	end

	local function slotOf(obj)
		local node = obj
		if obj:IsA("TextLabel") or obj:IsA("ImageLabel") or obj:IsA("ViewportFrame") then node = obj.Parent end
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

	local function choose(list, weight, used) -- same-named items: match by weight
		local best, bestDiff
		for _, data in ipairs(list) do
			if not used[data] then
				local diff = (weight and data.weight) and math.abs(data.weight - weight) or math.huge
				if not best or diff < bestDiff then best, bestDiff = data, diff end
			end
		end
		return best or list[1]
	end

	function Bag.refresh()
		if not flags.bag then
			for _, lbl in pairs(labels) do lbl:Destroy() end
			labels = {}
			return
		end
		local items, byName, byTool = {}, {}, {}
		local holders = { player:FindFirstChildOfClass("Backpack") or false, player.Character or false }
		for i = 1, 2 do
			if holders[i] then
				for _, tool in ipairs(holders[i]:GetChildren()) do
					local data = tool:IsA("Tool") and toolData(tool)
					if data and (data.value or data.egg) and data.key ~= "" then
						items[#items + 1] = data
						byTool[tool] = data
						byName[data.key] = byName[data.key] or {}
						table.insert(byName[data.key], data)
						Data.request({ tool }) -- makes the memory scan look for the game's slot list
					end
				end
			end
		end

		local objects, shown = {}, {}
		visible(playerGui, objects)
		for _, obj in ipairs(objects) do shown[obj] = true end

		local wanted, used, taken, screens = {}, {}, {}, {}
		local function free(slot) return slot and not wanted[slot] and not taken[slot] end
		local function assign(slot, data)
			wanted[slot], used[data] = data, true
			local screen = slot:FindFirstAncestorOfClass("ScreenGui")
			if screen then screens[screen] = true end
		end

		-- 1) the game's own slot list says exactly which tool each bag or hotbar slot holds
		for _, entry in ipairs(Data.slots()) do
			local tool, frame = rawget(entry, "Tool"), rawget(entry, "Frame")
			if tool and shown[frame] then
				if byTool[tool] then assign(frame, byTool[tool]) else taken[frame] = true end
			end
		end
		-- 2) slots that point at their tool
		for _, obj in ipairs(objects) do
			if obj:IsA("ObjectValue") and obj.Value and byTool[obj.Value] then
				local slot = obj.Parent
				if slot:IsA("GuiObject") and free(slot) then assign(slot, byTool[obj.Value]) end
			end
		end
		-- 3) cards that show the item's name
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
				if free(slot) then assign(slot, choose(list, slotWeight(slot), used)) end
			end
		end

		-- remember each slot's pictures: the hotbar shows the same picture without a name
		for slot, data in pairs(wanted) do
			local seen = cardImages[data.tool] or {}
			cardImages[data.tool] = seen
			local function remember(pic)
				if (pic:IsA("ImageLabel") or pic:IsA("ImageButton")) and pic.Image ~= "" then seen[pic.Image] = true end
			end
			remember(slot)
			for _, pic in ipairs(slot:GetDescendants()) do remember(pic) end
		end
		-- whose picture is it? ones shared by different items (frames, glows) are ignored
		local owner = {}
		for _, data in ipairs(items) do
			local function own(image)
				if not image or image == "" then return end
				if owner[image] == nil then
					owner[image] = data.kind
				elseif owner[image] ~= data.kind then
					owner[image] = false
				end
			end
			for image in pairs(cardImages[data.tool] or {}) do own(image) end
			own(data.image)
			own(Data.iconFor(data.kind))
		end

		-- 4) picture-only slots (the hotbar)
		local function inBag(slot)
			local node = slot
			while node and node ~= playerGui do
				if screens[node] then return true end
				local name = node.Name:lower()
				if name:find("hotbar") or name:find("backpack") or name:find("inventory") then return true end
				node = node.Parent
			end
			return next(screens) == nil
		end
		for _, obj in ipairs(objects) do
			if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and owner[obj.Image] then
				local slot = slotOf(obj)
				if free(slot) and inBag(slot) then
					local pick
					for _, data in ipairs(items) do
						local seen = cardImages[data.tool]
						if not used[data] and (data.image == obj.Image or (seen and seen[obj.Image])) then
							pick = data
							break
						end
					end
					for _, data in ipairs(items) do
						if not pick and not used[data] and data.kind == owner[obj.Image] then pick = data end
					end
					if pick then assign(slot, pick) end
				end
			end
		end

		for slot, lbl in pairs(labels) do
			if not (wanted[slot] and wanted[slot].value) or lbl.Parent ~= slot then
				lbl:Destroy()
				labels[slot] = nil
			end
		end
		for slot, data in pairs(wanted) do
			if data.value then
				local lbl = labels[slot]
				if not lbl then
					lbl = make("TextLabel", {
						Name = "XennValue", BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 1),
						Size = UDim2.new(1, 0, 0.24, 0), TextScaled = true, Font = BOLD,
						TextColor3 = Color3.fromRGB(140, 255, 140), TextStrokeTransparency = 0, ZIndex = 100,
					}, slot)
					labels[slot] = lbl
				end
				lbl.Text = Data.money(data.value)
			end
		end
		Data.poll()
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
	statsLabel.BackgroundColor3 = C.bg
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

-- Anti Knockback: cancels sudden sideways speed spikes, and keeps your body jointed and upright when hit
local setAntiKnock
do
	local State = Enum.HumanoidStateType
	local DOWN = { [State.FallingDown] = true, [State.Ragdoll] = true, [State.Physics] = true }
	local enabled, run, charConn = false, 0, nil
	local conns, undo = {}, nil

	local function release()
		run = run + 1
		for _, conn in ipairs(conns) do conn:Disconnect() end
		conns = {}
		if undo then pcall(undo) undo = nil end
	end

	local function protect(char)
		release()
		if not enabled then return end
		local mine = run
		local hum = char:WaitForChild("Humanoid", 10)
		local hrp = char:WaitForChild("HumanoidRootPart", 10)
		if mine ~= run or not (hum and hrp) then return end

		-- the humanoid may not drop into a knocked-down state
		local before = {}
		for state in pairs(DOWN) do
			before[state] = hum:GetStateEnabled(state)
			hum:SetStateEnabled(state, false)
		end
		undo = function()
			for state, was in pairs(before) do hum:SetStateEnabled(state, was) end
		end

		-- Ragdolls switch off (or delete) body joints: Motor6D, or AnimationConstraint on newer avatars
		local joints = {} -- [joint] = how to rebuild it

		local function partsOf(joint)
			if joint:IsA("Motor6D") then return joint.Part0, joint.Part1 end
			local a, b = joint.Attachment0, joint.Attachment1
			return a and a.Parent, b and b.Parent
		end

		local function remember(joint)
			if joints[joint] or not (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then return end
			local a, b = partsOf(joint)
			-- only joints between two body parts; tools and accessories are left alone
			if not (a and b and a.Parent == char and b.Parent == char) then return end
			for other, info in pairs(joints) do
				if info.ours and info.a == a and info.b == b then -- the game restored its own joint
					joints[other] = nil
					other:Destroy()
				end
			end
			joints[joint] = { spare = joint:Clone(), parent = joint.Parent, a = a, b = b }
		end

		local recoverUntil = 0
		local function hold() -- runs right before every physics step
			if hum.Health <= 0 or not char.Parent then return end -- dying is left alone
			local hit, gone = false, {}
			for joint, info in pairs(joints) do
				if not joint.Parent then
					gone[#gone + 1] = joint
				else
					if not joint.Enabled then joint.Enabled, hit = true, true end
					if joint:IsA("AnimationConstraint") and not joint.IsKinematic then
						joint.IsKinematic, hit = true, true
					end
				end
			end
			for _, joint in ipairs(gone) do
				local info = joints[joint]
				joints[joint] = nil
				local replaced = false
				for _, other in pairs(joints) do
					if other.a == info.a and other.b == info.b then replaced = true end
				end
				if not replaced and info.spare and info.a.Parent == char and info.b.Parent == char then
					local copy = info.spare:Clone()
					joints[copy] = { spare = info.spare, parent = info.parent, a = info.a, b = info.b, ours = true }
					copy.Parent = info.parent
					hit = true
				end
			end

			if hum.PlatformStand then hum.PlatformStand, hit = false, true end
			local state = hum:GetState()
			if DOWN[state] or state == State.PlatformStanding then
				hum:ChangeState(State.GettingUp)
				hit = true
			end

			if hit then recoverUntil = tick() + 1 end
			if tick() < recoverUntil then -- stand the body back up if the hit tipped it over
				local tilt = hrp.CFrame.UpVector.Y
				if tilt < 0.9 then
					local _, yaw = hrp.CFrame:ToOrientation()
					local lift = Vector3.new(0, tilt < 0.5 and 2 or 0, 0)
					hrp.CFrame = CFrame.new(hrp.Position + lift) * CFrame.Angles(0, yaw, 0)
				end
				local spin = hrp.AssemblyAngularVelocity
				hrp.AssemblyAngularVelocity = Vector3.new(0, spin.Y, 0)
			end
		end

		local lastVel = hrp.AssemblyLinearVelocity
		local function dampen()
			local vel = hrp.AssemblyLinearVelocity
			local dx, dz = vel.X - lastVel.X, vel.Z - lastVel.Z
			if math.sqrt(dx * dx + dz * dz) > 35 and vel.Magnitude > lastVel.Magnitude + 15 then
				hrp.AssemblyLinearVelocity = Vector3.new(lastVel.X, vel.Y, lastVel.Z)
			end
			lastVel = hrp.AssemblyLinearVelocity
		end

		for _, joint in ipairs(char:GetDescendants()) do remember(joint) end
		conns = {
			char.DescendantAdded:Connect(remember),
			RunService.Stepped:Connect(hold),
			RunService.Heartbeat:Connect(dampen),
		}
		hold()
	end

	setAntiKnock = function(on)
		enabled = on
		if not on then release() return end
		if not charConn then charConn = track(player.CharacterAdded:Connect(protect)) end
		if player.Character then task.spawn(protect, player.Character) end
	end
end

-- ===== Reload after teleport =====
local Auto = {}
do
	local queueTeleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
	local queued = false
	function Auto.problem()
		if not queueTeleport then return "Your executor can't reload after teleport" end
		if not (isfile and isfile(SCRIPT_FILE)) then return "Save this file as " .. SCRIPT_FILE .. " in Delta/Workspace" end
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
		local function dump(value, label, depth) -- every field, one per line
			if #out > 900 then return end
			local pad = string.rep(" ", depth)
			if type(value) ~= "table" then
				out[#out + 1] = pad .. label .. " = " .. clean(value, 90)
				return
			end
			out[#out + 1] = pad .. label .. " {"
			local count = 0
			for k, v in pairs(value) do
				count = count + 1
				if count > 40 then out[#out + 1] = pad .. " ..more" break end
				if depth < 3 then dump(v, clean(k, 40), depth + 1) end
			end
		end
		local function memory(model)
			if not model then return end
			for index, entry in ipairs(Data.recordsFor(Data.keysFor(model))) do
				dump(entry, "memory " .. index, 0)
				if index >= 3 then break end
			end
		end
		-- search the game's memory for an egg's id and its pet's stats, wherever they are filed
		local function probe(model)
			if not (model and getgc) then return end
			local id = model.Name:match("^%d+_([%x%-]+)$") or model.Name
			local baked = model:GetAttribute("UG_REPLAY_BAKED_ID")
			local pet = type(baked) == "string" and baked:match("[^/]+$")
			out[#out + 1] = "== PROBE " .. clean(id, 80) .. " / " .. clean(pet)
			local ids, rows = 0, 0
			for i, t in ipairs(getgc(true)) do
				if i % 5000 == 0 then task.wait() end
				if type(t) == "table" and not Data.own(t) then
					local n = 0
					for k, v in next, t do
						n = n + 1
						if (k == id or v == id) and ids < 4 then
							ids = ids + 1
							dump(k == id and v or t, k == id and "filed under id" or "holds id", 0)
							break
						end
						if n >= 30 then break end
					end
					local row = pet and rawget(t, pet)
					if type(row) == "table" and rows < 3 then
						rows = rows + 1
						dump(row, "pet row " .. pet, 0)
					end
				end
				if ids >= 4 and rows >= 3 then break end
			end
			out[#out + 1] = "id hits=" .. ids .. " pet rows=" .. rows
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
		local backpack = player:FindFirstChildOfClass("Backpack")
		local eggTool, petTool
		for _, tool in ipairs(backpack and backpack:GetChildren() or {}) do
			if tool:IsA("Tool") then
				if Data.isEggTool(tool) then
					eggTool = eggTool or tool
				elseif next(tool:GetAttributes()) then
					petTool = petTool or tool
				end
			end
		end
		local samples = { fields[1], mine, other, eggTool }
		for _, m in pairs(samples) do Data.request(Data.keysFor(m)) end
		pcall(Data.scan)
		out[1] = "hub v4 | field eggs=" .. #fields .. " pen eggs mine=" .. mineCount .. " others=" .. otherCount
			.. " players=" .. #Players:GetPlayers() .. " getgc=" .. tostring(getgc ~= nil) .. " " .. Data.stats()
		for _, m in pairs(samples) do -- what the ESP reads for each sample egg
			local info = Data.eggInfo(m)
			local model = Data.modelFor(info.name, info.baked, info.category)
			out[#out + 1] = "read " .. clean(m.Name, 60) .. " -> name=" .. clean(info.name) .. " area=" .. clean(info.area)
				.. " size=" .. clean(info.size) .. " kg=" .. clean(info.weight) .. " value=" .. clean(info.value) .. " time=" .. clean(info.time)
				.. " icon=" .. clean(info.icon) .. " model=" .. clean(model and model:GetFullName(), 90)
		end

		probe(mine or other)
		tree("MY PEN EGG", mine, 12)
		memory(mine)
		tree("FIELD EGG", fields[1], 12)
		memory(fields[1])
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
		tree("EGG TOOL", eggTool, 8)
		memory(eggTool)
		tree("PET TOOL", petTool, 8)
		local kinds = {}
		for _, tool in ipairs(backpack and backpack:GetChildren() or {}) do
			local kind = tool:IsA("Tool") and tostring(tool:GetAttribute("ItemType"))
			if kind and not kinds[kind] then
				kinds[kind] = true
				tree("TOOL OF TYPE " .. kind, tool, 6)
			end
		end
		for _, d in ipairs(all) do
			if d:IsA("TextLabel") and not d:IsDescendantOf(gui) and d.Text:lower():find("%d%s*[kmbt]?kg") then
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
			local n = d:IsA("ModuleScript") and not d:GetFullName():find("Cmdr") and d.Name:lower()
			if n and (n:find("egg") or n:find("pet") or n:find("asset") or n:find("rarity") or n:find("mutation") or n:find("data")) then
				out[#out + 1] = clean(d:GetFullName(), 90)
				modules = modules + 1
				if modules >= 60 then break end
			end
		end
		local report = table.concat(out, "\n")
		if #report > 60000 then report = report:sub(1, 60000) .. "\n(cut at 60000)" end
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
	stroke(c, tab == "Settings" and C.accent or C.line, 1, tab == "Settings" and 0.4 or 0)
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
	addItem(label(nil, text, 11, C.accent, BOLD, UDim2.new(), UDim2.new(1, 0, 0, 15)), tab, text, true)
end

local function chevron(parent, down) -- drawn, no unicode
	local holder = box(parent, 0, 0, 12, 12)
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Position = UDim2.new(1, -8, 0.5, 0)
	if down then
		line(holder, 3, 6, 7, 2, C.sub, 45)
		line(holder, 8, 6, 7, 2, C.sub, -45)
	else
		line(holder, 6, 3, 8, 2, C.accent, 45)
		line(holder, 6, 9, 8, 2, C.accent, -45)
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
		rail.BackgroundColor3 = on and C.accent or C.raised
		knob.BackgroundColor3 = on and C.bg or C.sub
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
	stroke(value, C.accent, 1, 0.65)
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
	local number = label(c, "", 12, C.accent, BOLD, UDim2.new(1, -83, 0, 8), UDim2.new(0, 70, 0, 18))
	number.TextXAlignment = Enum.TextXAlignment.Right
	local rail = make("Frame", {
		Position = UDim2.new(0, 13, 0, 36), Size = UDim2.new(1, -26, 0, 5), BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, c)
	round(rail, "full")
	local fill = make("Frame", { BackgroundColor3 = C.accent, BorderSizePixel = 0 }, rail)
	round(fill, "full")
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 13, 0, 13), BackgroundColor3 = C.white, BorderSizePixel = 0,
	}, rail)
	round(knob, "full")
	stroke(knob, C.bg, 1.5)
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
			b.BackgroundColor3 = name == value and C.accent or C.raised
			b.TextColor3 = name == value and C.bg or C.sub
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
	stroke(pop, C.accent, 1, 0.3)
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
			pill.button.BackgroundColor3 = on and Color3.fromRGB(62, 62, 116) or C.raised
			pill.border.Color = on and C.accent or C.line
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

local function pickerCard(tab, title, options, selected, key, color)
	local c = card(tab, title, nil, 40)
	local holder = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -11, 0.5, 0), Size = UDim2.new(0, 150, 0, 25),
		BackgroundColor3 = C.raised, BorderSizePixel = 0,
	}, c)
	round(holder, 6)
	stroke(holder, C.accent, 1, 0.65)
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
toggleCard("Player", "Anti knockback", "Stops pushes and ragdoll", "antiKnock", false, setAntiKnock)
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
	playersLabel.Text = "Players: " .. count .. "/" .. Players.MaxPlayers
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
	local marker = box(b, 4, 8, 3, 14, C.accent, 2)
	local iconHolder = box(b, 14, 7, 16, 16)
	icons[icon](iconHolder, C.sub)
	local text = label(b, name, 13, C.sub, BOLD, UDim2.new(0, 38, 0, 0), UDim2.new(1, -40, 1, 0))
	tabs[name] = function(selected)
		b.BackgroundTransparency = selected and 0 or 1
		marker.Visible = selected
		text.TextColor3 = selected and C.text or C.sub
		recolor(iconHolder, selected and C.accent or C.sub, selected and C.raised or C.surface)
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
