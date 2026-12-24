--[[
    DONT SPLASH - Safe Legit Helper Script
    For Delta Executor (Android)
    Visuals + mild helpers only. No physics exploits.
    Place ID check optional but recommended.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Cleanup previous
if getgenv().DontSplashSafeCleanup then
    pcall(getgenv().DontSplashSafeCleanup) -- removes old highlights, connections, lighting
end
if getgenv().DontSplashSafe then
    pcall(function()
        getgenv().DontSplashSafe:Destroy()
    end)
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "DontSplashSafe"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui
getgenv().DontSplashSafe = Gui

-- Settings
local Settings = {
    MonsterESP = false,
    PlayerESP = false,
    ItemESP = false,
    PlatformESP = false,
    ValveESP = false,
    CodeHelper = false,
    MemoryHelper = false,
    ProximityAlert = false,
    Fullbright = false,
    AntiAFK = false,
    AutoCollect = false,
    PathHelper = false,
}

-- State (FIX: these tables were never declared, so ESP / Code / Memory crashed)
local ESPObjects = {}
local CodeDigits = {}
local MemoryTiles = {} -- [part] = highlight, kept apart so the ESP refresh doesn't wipe it
local Connections = {}
local AlertFrame = nil

-- Utility
local Notifs = {}
local function Notify(text, slot)
    slot = slot or 1
    if Notifs[slot] then Notifs[slot]:Destroy() end -- FIX: no more stacked labels
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 280, 0, 40)
    notif.Position = UDim2.new(0.5, -140, 0, 80 + (slot - 1) * 44)
    notif.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.Text = text
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 16
    notif.Parent = Gui
    Notifs[slot] = notif
    task.delay(3, function()
        notif:Destroy()
    end)
end

local function CreateHighlight(obj, color, name)
    local hl = Instance.new("Highlight")
    hl.Name = name or "ESP"
    hl.Adornee = obj
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.6
    hl.OutlineTransparency = 0
    hl.Parent = obj
    return hl
end

local function ClearESP()
    for _, hl in pairs(ESPObjects) do
        pcall(function() hl:Destroy() end)
    end
    table.clear(ESPObjects)
end

-- Monster detection (common names from public scripts)
local function IsMonster(model)
    -- FIX: players are never monsters ("Smith" or "Kitty" contain "it")
    if Players:GetPlayerFromCharacter(model) then return false end
    local name = model.Name:lower()
    -- FIX: find("it") also matched "Exit", "Kit", etc.
    if name:find("listener") or name:find("creature") or name:find("monster") or name == "it" or name:find("entity") then
        return true
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function IsCharacterPart(part)
    local model = part:FindFirstAncestorOfClass("Model")
    return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function UpdateESP()
    ClearESP()
    if not (Settings.MonsterESP or Settings.PlayerESP or Settings.ItemESP or Settings.PlatformESP or Settings.ValveESP) then
        return
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if Settings.MonsterESP and obj:IsA("Model") and IsMonster(obj) then
                local hl = CreateHighlight(obj, Color3.fromRGB(255, 50, 50), "MonsterESP")
                table.insert(ESPObjects, hl)
            elseif Settings.PlayerESP and obj:IsA("Model") and Players:GetPlayerFromCharacter(obj) and obj ~= LocalPlayer.Character then
                local hl = CreateHighlight(obj, Color3.fromRGB(50, 150, 255), "PlayerESP")
                table.insert(ESPObjects, hl)
            elseif Settings.ItemESP and (obj.Name:lower():find("pebble") or obj.Name:lower():find("bottle") or obj.Name:lower():find("flare") or obj.Name:lower():find("toy")) then
                if obj:IsA("BasePart") or obj:IsA("Model") then
                    local target = obj:IsA("Model") and obj or obj
                    local hl = CreateHighlight(target, Color3.fromRGB(255, 220, 50), "ItemESP")
                    table.insert(ESPObjects, hl)
                end
            elseif Settings.PlatformESP and obj:IsA("BasePart") and (obj.Name:lower():find("platform") or obj.Name:lower():find("tile") or obj.Name:lower():find("pad")) then
                local hl = CreateHighlight(obj, Color3.fromRGB(50, 255, 100), "PlatformESP")
                table.insert(ESPObjects, hl)
            elseif Settings.ValveESP and (obj.Name:lower():find("valve") or obj.Name:lower():find("wheel") or obj.Name:lower():find("exit") or obj.Name:lower():find("door")) then
                if obj:IsA("BasePart") or obj:IsA("Model") then
                    local target = obj:IsA("Model") and obj or obj
                    local hl = CreateHighlight(target, Color3.fromRGB(255, 150, 0), "ValveESP")
                    table.insert(ESPObjects, hl)
                end
            end
        end)
    end
end

-- Room 9 Code Helper
local LastCode = nil
local function ScanCodes()
    if not Settings.CodeHelper then LastCode = nil return end
    table.clear(CodeDigits)
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            -- FIX: SurfaceGui has no .Text; its TextLabels are already in this loop
            if obj:IsA("TextLabel") and obj.Text:match("^%d$") then
                table.insert(CodeDigits, obj.Text)
            end
        end)
    end
    if #CodeDigits >= 4 then
        local code = table.concat(CodeDigits, " ")
        if code ~= LastCode then -- FIX: don't repeat the same message every 1.5s
            LastCode = code
            Notify("Code digits found: " .. code)
        end
    end
end

-- Memory Bridge Helper (tracks bright/neon tiles)
local function TrackMemory()
    if not Settings.MemoryHelper then
        for _, hl in pairs(MemoryTiles) do
            pcall(function() hl:Destroy() end)
        end
        table.clear(MemoryTiles)
        return
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if obj:IsA("BasePart") and not IsCharacterPart(obj) and (obj.Material == Enum.Material.Neon or obj.Color.G > 0.8 or obj.Color.B > 0.8) then
                if not MemoryTiles[obj] then
                    MemoryTiles[obj] = CreateHighlight(obj, Color3.fromRGB(0, 255, 255), "MemoryTile")
                end
            end
        end)
    end
end

-- Proximity Alert
local function CheckProximity()
    if not Settings.ProximityAlert then return end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local pos = char.HumanoidRootPart.Position

    local nearest = math.huge -- FIX: one alert for the closest monster, not one per monster
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if obj:IsA("Model") and IsMonster(obj) then
                local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                if root then
                    nearest = math.min(nearest, (root.Position - pos).Magnitude)
                end
            end
        end)
    end

    if nearest < 40 then
        if not AlertFrame then
            AlertFrame = Instance.new("Frame")
            AlertFrame.Size = UDim2.new(1, 0, 1, 0)
            AlertFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            AlertFrame.BackgroundTransparency = 0.7
            AlertFrame.Parent = Gui
            task.delay(0.5, function()
                if AlertFrame then AlertFrame:Destroy() AlertFrame = nil end
            end)
        end
        Notify("Monster close! " .. math.floor(nearest) .. " studs", 2)
    end
end

-- Fullbright
local SavedLighting = nil
local function ApplyFullbright()
    if Settings.Fullbright then
        if not SavedLighting then -- FIX: remember the game's own lighting
            SavedLighting = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows,
                Ambient = Lighting.Ambient,
            }
        end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(180, 180, 180) -- needed for dark indoor rooms
    elseif SavedLighting then
        for property, value in pairs(SavedLighting) do
            Lighting[property] = value
        end
        SavedLighting = nil
    end
end

-- Anti-AFK
local AfkConnection = nil
local function AntiAFK()
    if AfkConnection then -- FIX: OFF now really turns it off, and ON doesn't stack
        AfkConnection:Disconnect()
        AfkConnection = nil
    end
    if Settings.AntiAFK then
        local vu = game:GetService("VirtualUser")
        AfkConnection = LocalPlayer.Idled:Connect(function()
            vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            task.wait(1)
            vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        end)
    end
end

-- Path Helper: recommend next jumpable platform toward goal
local PathHighlight = nil
local function RecommendJump()
    if not Settings.PathHelper then
        if PathHighlight then PathHighlight:Destroy() PathHighlight = nil end
        return
    end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local pos = hrp.Position

    -- Find goal (exit / door / valve)
    local goalPos = nil
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            local n = obj.Name:lower()
            if (n:find("exit") or n:find("door") or n:find("finish") or n:find("goal") or n:find("valve")) and (obj:IsA("BasePart") or (obj:IsA("Model") and obj.PrimaryPart)) then
                local p = obj:IsA("BasePart") and obj or obj.PrimaryPart
                if p and (not goalPos or (p.Position - pos).Magnitude < (goalPos - pos).Magnitude) then
                    goalPos = p.Position
                end
            end
        end)
    end
    if not goalPos then
        goalPos = pos + (hrp.CFrame.LookVector * 50)
    end

    local best = nil
    local bestScore = math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            -- FIX: skip water/triggers, invisible parts and other players' body parts
            if obj:IsA("BasePart") and obj.CanCollide and obj.Transparency < 1 and not IsCharacterPart(obj)
                and (obj.Name:lower():find("platform") or obj.Name:lower():find("tile") or obj.Name:lower():find("pad") or obj.Size.Y < 3) then
                local dist = (obj.Position - pos).Magnitude
                if dist > 6 and dist < 22 then
                    local yDiff = math.abs(obj.Position.Y - pos.Y)
                    if yDiff < 7 then
                        local toGoal = (goalPos - obj.Position).Magnitude
                        local score = dist + toGoal * 0.6
                        if score < bestScore then
                            bestScore = score
                            best = obj
                        end
                    end
                end
            end
        end)
    end

    if PathHighlight then PathHighlight:Destroy() end
    if best then
        PathHighlight = CreateHighlight(best, Color3.fromRGB(0, 255, 255), "PathHelper")
        PathHighlight.FillTransparency = 0.3
        PathHighlight.OutlineTransparency = 0
    end
end

-- Slow Auto Collect
local function AutoCollect()
    if not Settings.AutoCollect then return end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart

    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if obj.Name:lower():find("pebble") and obj:IsA("BasePart") then
                local dist = (obj.Position - hrp.Position).Magnitude
                if dist < 8 then
                    firetouchinterest(hrp, obj, 0)
                    task.wait(0.1)
                    firetouchinterest(hrp, obj, 1)
                end
            end
        end)
    end
end

-- Custom drag (Input events for mobile reliability)
local function MakeDraggable(guiObject, moveTarget)
    moveTarget = moveTarget or guiObject
    local dragging = false
    local dragInput
    local dragStart
    local startPos
    local moved = false

    local function update(input)
        local delta = input.Position - dragStart
        if delta.Magnitude > 8 then moved = true end
        moveTarget.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = moveTarget.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end))

    return function() return moved end
end

-- GUI (Clean version with draggable logo)
local Logo = Instance.new("TextButton")
Logo.Name = "Logo"
Logo.Size = UDim2.new(0, 50, 0, 50)
Logo.Position = UDim2.new(0, 20, 0.5, -25)
Logo.BackgroundColor3 = Color3.fromRGB(0, 180, 255) -- Cool cyan
Logo.Text = "X"
Logo.TextColor3 = Color3.fromRGB(255, 255, 255)
Logo.Font = Enum.Font.GothamBold
Logo.TextSize = 24
Logo.Active = true
Logo.Parent = Gui

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1, 0)
LogoCorner.Parent = Logo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Color = Color3.fromRGB(255, 255, 255)
LogoStroke.Thickness = 2
LogoStroke.Parent = Logo

local Main = Instance.new("Frame")
Main.Name = "MainPanel"
Main.Size = UDim2.new(0, 200, 0, 260)
Main.Position = UDim2.new(0, 80, 0.5, -130)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
Main.BackgroundTransparency = 0.15 -- FIX: was fully see-through
Main.BorderSizePixel = 0
Main.Active = true
Main.Visible = true
Main.Parent = Gui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 180, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

-- Panel background image
local BgImage = Instance.new("ImageLabel")
BgImage.Name = "Background"
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.Position = UDim2.new(0, 0, 0, 0)
BgImage.BackgroundTransparency = 1
BgImage.Image = "" -- Put your decal/asset ID here (e.g. "rbxassetid://123456789")
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ImageTransparency = 0.25
BgImage.ZIndex = 1
BgImage.Parent = Main

local BgCorner = Instance.new("UICorner")
BgCorner.CornerRadius = UDim.new(0, 10)
BgCorner.Parent = BgImage

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 34)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
Title.BackgroundTransparency = 0.4
Title.Text = "DONT SPLASH"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.ZIndex = 2
Title.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0, 3)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.ZIndex = 3 -- FIX: was drawn under the title bar
CloseBtn.Parent = Main

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -8, 1, -42)
Scroll.Position = UDim2.new(0, 4, 0, 38)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 4)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Parent = Scroll

local function AddToggle(name, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = Scroll

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.Text = name .. ": " .. (Settings[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(30, 90, 50) or Color3.fromRGB(35, 35, 55)
        if key == "Fullbright" then ApplyFullbright() end
        if key == "AntiAFK" then AntiAFK() end
        UpdateESP()
    end)
end

AddToggle("Monster ESP", "MonsterESP")
AddToggle("Player ESP", "PlayerESP")
AddToggle("Item ESP", "ItemESP")
AddToggle("Platform ESP", "PlatformESP")
AddToggle("Valve/Exit ESP", "ValveESP")
AddToggle("Room 9 Code", "CodeHelper")
AddToggle("Memory Bridge", "MemoryHelper")
AddToggle("Proximity Alert", "ProximityAlert")
AddToggle("Fullbright", "Fullbright")
AddToggle("Anti-AFK", "AntiAFK")
AddToggle("Auto Collect", "AutoCollect")
AddToggle("Path Helper", "PathHelper")

local LogoWasDragged = MakeDraggable(Logo)
MakeDraggable(Title, Main) -- drag title moves the panel; title stays fixed inside

Logo.MouseButton1Click:Connect(function()
    if not LogoWasDragged() then -- FIX: dragging the logo no longer opens/closes the menu
        Main.Visible = not Main.Visible
    end
end)

-- Called when you execute the script again
getgenv().DontSplashSafeCleanup = function()
    for key in pairs(Settings) do Settings[key] = false end
    ClearESP()
    TrackMemory()
    RecommendJump()
    ApplyFullbright()
    AntiAFK()
    for _, connection in ipairs(Connections) do connection:Disconnect() end
    Gui:Destroy()
end

-- Loops
task.spawn(function()
    local features = { UpdateESP, ScanCodes, TrackMemory, CheckProximity, AutoCollect, RecommendJump }
    while Gui.Parent do
        for _, feature in ipairs(features) do
            local ok, err = pcall(feature)
            if not ok then warn("[DontSplash] " .. tostring(err)) end -- don't hide errors
        end
        task.wait(1.5)
    end
end)

Notify("DONT SPLASH Safe loaded. Mobile ready.")
print("DONT SPLASH Safe Script loaded for Delta.")
