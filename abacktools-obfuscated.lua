--[[
  Sorority Girls - ESP v28
  - Player labels show their Display Name instead of JOHNNY/VICTIM
  - Killer = RED, Victim = BLUE (color stays same)
  - Auto-Stun ON by default
  - Pepper Bypass ON by default
  - GUI: Right Shift to toggle open/close, starts closed
]]--

for _, v in pairs(game:GetService("CoreGui"):GetChildren()) do
    if v.Name:match("ESP_") or v.Name == "ESP_Main" or v.Name == "ESP_Controller" then v:Destroy() end
end

local espFolder = Instance.new("Folder")
espFolder.Name = "ESP_Main"
espFolder.Parent = game:GetService("CoreGui")

local Settings = {
    CarKey       = { Enabled = true, Color = Color3.fromRGB(255, 215, 0) },
    Perfume      = { Enabled = true, Color = Color3.fromRGB(255, 105, 180) },
    Knife        = { Enabled = true, Color = Color3.fromRGB(255, 255, 255) },
    Phone        = { Enabled = true, Color = Color3.fromRGB(0, 255, 255) },
    Fuse         = { Enabled = true, Color = Color3.fromRGB(255, 165, 0) },
    FuseBox      = { Enabled = true, Color = Color3.fromRGB(255, 140, 0) },
    AtticPole    = { Enabled = true, Color = Color3.fromRGB(139, 69, 19) },
    AtticHatch   = { Enabled = true, Color = Color3.fromRGB(128, 128, 128) },
    Attic        = { Enabled = true, Color = Color3.fromRGB(105, 105, 105) },
    Killer       = { Enabled = true, Color = Color3.fromRGB(255, 0, 0) },
    Victim       = { Enabled = true, Color = Color3.fromRGB(0, 100, 255) },
    Wrench       = { Enabled = true, Color = Color3.fromRGB(180, 180, 180) },
    PepperSpray  = { Enabled = true, Color = Color3.fromRGB(255, 100, 100) },
    Meds         = { Enabled = true, Color = Color3.fromRGB(0, 255, 127) },
    AutoStun     = { Enabled = true, Cooldown = 0.1 },
    WrenchRadius = 8,
    PepperBypass = { Enabled = true },
}

local activeHighlights = {}
local lastStunTime = 0
local guiVisible = false

local function getVisiblePart(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then
        if instance.Transparency < 1 then return instance end
        return nil
    end
    if instance:IsA("Model") then
        for _, part in ipairs(instance:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 1 then return part end
        end
        return nil
    end
    return nil
end

local function createHighlight(instance, color, name, isPlayer)
    if not instance or not instance.Parent then return end
    if instance:FindFirstChild("ESP_Highlight") then return end
    local vp = getVisiblePart(instance)
    if not vp then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 1
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = instance
    highlight.Parent = instance
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Label"
    billboard.Size = isPlayer and UDim2.new(0, 100, 0, 18) or UDim2.new(0, 140, 0, 24)
    billboard.StudsOffset = Vector3.new(0, isPlayer and 3.5 or 4.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = vp
    billboard.Parent = instance
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.3
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextSize = isPlayer and 11 or 16
    label.Font = Enum.Font.GothamMedium
    label.Parent = billboard
    table.insert(activeHighlights, {instance = instance, highlight = highlight, label = billboard})
end

local function createHighlightNoVisibility(instance, color, name, isPlayer)
    if not instance or not instance.Parent then return end
    if instance:FindFirstChild("ESP_Highlight") then return end
    local vp = instance:IsA("BasePart") and instance or (instance:IsA("Model") and (instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)))
    if not vp then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 1
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = instance
    highlight.Parent = instance
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Label"
    billboard.Size = isPlayer and UDim2.new(0, 100, 0, 18) or UDim2.new(0, 140, 0, 24)
    billboard.StudsOffset = Vector3.new(0, isPlayer and 3.5 or 4.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = vp
    billboard.Parent = instance
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.3
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextSize = isPlayer and 11 or 16
    label.Font = Enum.Font.GothamMedium
    label.Parent = billboard
    table.insert(activeHighlights, {instance = instance, highlight = highlight, label = billboard})
end

local function removeESP(instance)
    if not instance then return end
    local h = instance:FindFirstChild("ESP_Highlight")
    if h then h:Destroy() end
    local l = instance:FindFirstChild("ESP_Label")
    if l then l:Destroy() end
end

local function itemHasVisiblePart(item)
    return getVisiblePart(item) ~= nil
end

local function isInPlayerInventory(item)
    if not item then return true end
    local lp = game.Players.LocalPlayer
    if not lp then return false end
    local p = item.Parent
    local char = lp.Character
    local backpack = lp:FindFirstChild("Backpack")
    if p == char or p == backpack then return true end
    local cur = item
    while cur do
        if cur == char then return true end
        cur = cur.Parent
    end
    return false
end

local function isInWorkspace(item)
    if not item or not item.Parent then return false end
    local cur = item
    while cur do
        if cur == game:GetService("Workspace") then return true end
        cur = cur.Parent
    end
    return false
end

local function shouldHighlightItem(item)
    if not item or not item.Parent then return false end
    if isInPlayerInventory(item) then return false end
    if not isInWorkspace(item) then return false end
    return itemHasVisiblePart(item)
end

local function getPlayerRole(player)
    local team = player.Team
    if team and team.Name == "Killer" then return "Killer" end
    return "Victim"
end

local function getKillerCharacter()
    for _, player in pairs(game.Players:GetPlayers()) do
        local role = getPlayerRole(player)
        if role == "Killer" then return workspace:FindFirstChild(player.Name) end
    end
    return nil
end

local function isBehindKiller(killerChar, myChar)
    if not killerChar or not myChar then return false end
    local kh = killerChar:FindFirstChild("HumanoidRootPart")
    local mh = myChar:FindFirstChild("HumanoidRootPart")
    if not kh or not mh then return false end
    local toKiller = (kh.Position - mh.Position).Unit
    return toKiller:Dot(kh.CFrame.LookVector) < -0.25
end

local function isInWrenchRange(killerChar, myChar, radius)
    if not killerChar or not myChar then return false end
    local kh = killerChar:FindFirstChild("HumanoidRootPart")
    local mh = myChar:FindFirstChild("HumanoidRootPart")
    if not kh or not mh then return false end
    return (kh.Position - mh.Position).Magnitude <= radius
end

local function hasToolInInventory(toolName)
    local lp = game.Players.LocalPlayer
    if not lp then return false end
    local char = workspace:FindFirstChild(lp.Name)
    local backpack = lp:FindFirstChild("Backpack")
    if char then
        local items = char:FindFirstChild("Items")
        if items then
            local val = items:FindFirstChild(toolName)
            if val and val:IsA("IntValue") and val.Value > 0 then return true end
        end
    end
    if backpack then
        local items = backpack:FindFirstChild("Items")
        if items then
            local val = items:FindFirstChild(toolName)
            if val and val:IsA("IntValue") and val.Value > 0 then return true end
        end
    end
    return false
end

local function pressF()
    local vim = game:GetService("VirtualInputManager")
    vim:SendKeyEvent(true, Enum.KeyCode.F, false, game)
    task.wait(0.03)
    vim:SendKeyEvent(false, Enum.KeyCode.F, false, game)
end

local function bypassPepperSpray()
    local lp = game.Players.LocalPlayer
    if not lp then return end
    local playerGui = lp:FindFirstChild("PlayerGui")
    if not playerGui then return end
    for _, gui in ipairs(playerGui:GetChildren()) do
        local name = gui.Name:lower()
        if name:match("pepper") or name:match("spray") or name:match("pepperspray") then gui:Destroy() end
        if gui:IsA("ScreenGui") or gui:IsA("GuiObject") then
            for _, desc in ipairs(gui:GetDescendants()) do
                local dname = desc.Name:lower()
                if dname:match("pepper") or dname:match("spray") or dname:match("pepperspray") then
                    if desc:IsA("ScreenGui") or desc:IsA("Frame") or desc:IsA("ImageLabel") then desc:Destroy() end
                end
            end
        end
    end
    local camera = workspace.CurrentCamera
    if camera then
        for _, effect in ipairs(camera:GetChildren()) do
            if effect:IsA("BlurEffect") or effect:IsA("ColorCorrectionEffect") then
                local ename = effect.Name:lower()
                if ename:match("pepper") or ename:match("spray") then effect:Destroy() end
            end
        end
    end
end

local function updateESP()
    for i = #activeHighlights, 1, -1 do
        local d = activeHighlights[i]
        if not d.instance or not d.instance.Parent or not shouldHighlightItem(d.instance) then
            removeESP(d.instance)
            table.remove(activeHighlights, i)
        end
    end

    for _, set in pairs(workspace.Randomization.Items:GetChildren()) do
        for _, item in pairs(set:GetChildren()) do
            if shouldHighlightItem(item) then
                local name = item.Name
                local config, displayName = nil, name
                if name == "Carkey" then config, displayName = Settings.CarKey, "Car Key"
                elseif name == "Perfume" then config, displayName = Settings.Perfume, "Perfume"
                elseif name == "Knife" then config, displayName = Settings.Knife, "Knife"
                elseif name == "Phone" then config, displayName = Settings.Phone, "Phone"
                elseif name == "FuseSpot" then config, displayName = Settings.Fuse, "Fuse"
                elseif name == "AtticPole" then config, displayName = Settings.AtticPole, "Attic Pole"
                elseif name == "Wrench" then config, displayName = Settings.Wrench, "Wrench"
                elseif name == "PepperSpray" then config, displayName = Settings.PepperSpray, "Pepper Spray"
                elseif name:match("MedBottleCase") then config, displayName = Settings.Meds, "Meds"
                end
                if config and config.Enabled then createHighlight(item, config.Color, displayName, false) else removeESP(item) end
            else
                removeESP(item)
            end
        end
    end

    for _, item in pairs(workspace.Items:GetChildren()) do
        if item.Name == "FuseSpot" then
            if Settings.FuseBox.Enabled then createHighlightNoVisibility(item, Settings.FuseBox.Color, "Fuse Box", false) else removeESP(item) end
        elseif shouldHighlightItem(item) then
            local name = item.Name
            local config, displayName = nil, name
            if name == "Perfume" then config, displayName = Settings.Perfume, "Perfume"
            elseif name == "Knife" then config, displayName = Settings.Knife, "Knife"
            elseif name == "AtticPole" then config, displayName = Settings.AtticPole, "Attic Pole"
            elseif name == "Carkey" then config, displayName = Settings.CarKey, "Car Key"
            elseif name == "Phone" then config, displayName = Settings.Phone, "Phone"
            elseif name == "Wrench" then config, displayName = Settings.Wrench, "Wrench"
            elseif name == "PepperSpray" then config, displayName = Settings.PepperSpray, "Pepper Spray"
            elseif name:match("MedBottleCase") then config, displayName = Settings.Meds, "Meds"
            end
            if config and config.Enabled then createHighlight(item, config.Color, displayName, false) else removeESP(item) end
        else
            removeESP(item)
        end
    end

    for _, phone in pairs(workspace.Phones:GetChildren()) do
        if phone.Name == "Phone" then
            if Settings.Phone.Enabled and shouldHighlightItem(phone) then createHighlight(phone, Settings.Phone.Color, "Phone", false) else removeESP(phone) end
        end
    end

    local attic = workspace.GameContext.Attics:FindFirstChild("Attic")
    if attic and shouldHighlightItem(attic) then
        if Settings.Attic.Enabled then createHighlight(attic, Settings.Attic.Color, "Attic", false) else removeESP(attic) end
    else
        if attic then removeESP(attic) end
    end

    for _, ventType in pairs({"Land", "Climb"}) do
        local vents = workspace.GameContext.Vents[ventType]
        if vents then
            for _, vent in pairs(vents:GetChildren()) do
                local hatch = vent:FindFirstChild("Hatch")
                if hatch and shouldHighlightItem(hatch) then
                    if Settings.AtticHatch.Enabled then createHighlight(hatch, Settings.AtticHatch.Color, "Attic Hatch", false) else removeESP(hatch) end
                else
                    if hatch then removeESP(hatch) end
                end
            end
        end
    end

    -- REAL PLAYERS ONLY - show Display Name instead of JOHNNY/VICTIM
    for _, player in pairs(game.Players:GetPlayers()) do
        if player == game.Players.LocalPlayer then continue end
        local char = workspace:FindFirstChild(player.Name)
        if char and char:FindFirstChild("Humanoid") and char:FindFirstChild("HumanoidRootPart") then
            local role = getPlayerRole(player)
            local config = role == "Killer" and Settings.Killer or Settings.Victim
            local displayName = player.DisplayName  -- Shows their Roblox display name
            if config.Enabled then createHighlight(char, config.Color, displayName, true) else removeESP(char) end
        else
            local charModel = workspace:FindFirstChild(player.Name)
            if charModel then removeESP(charModel) end
        end
    end
end

updateESP()

task.spawn(function()
    while task.wait(0.1) do
        if not Settings.AutoStun.Enabled then continue end
        if tick() - lastStunTime < Settings.AutoStun.Cooldown then continue end
        local myChar = workspace:FindFirstChild(game.Players.LocalPlayer.Name)
        local killerChar = getKillerCharacter()
        if not myChar or not killerChar then continue end
        local hasKnife = hasToolInInventory("Knife")
        local hasWrench = hasToolInInventory("Wrench")
        if hasKnife and isBehindKiller(killerChar, myChar) then
            pressF()
            lastStunTime = tick()
        elseif hasWrench and isInWrenchRange(killerChar, myChar, Settings.WrenchRadius) then
            pressF()
            lastStunTime = tick()
        end
    end
end)

task.spawn(function()
    while task.wait(0.2) do
        if not Settings.PepperBypass.Enabled then continue end
        bypassPepperSpray()
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if not espFolder.Parent then break end
        updateESP()
    end
end)

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ESP_Controller"
screenGui.ResetOnSpawn = false
screenGui.Parent = game:GetService("CoreGui")
screenGui.Enabled = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 210, 0, 440)
frame.Position = UDim2.new(0, 10, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 10); corner.Parent = frame
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(60, 60, 80); stroke.Thickness = 1; stroke.Parent = frame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
title.Text = "Sorority Girls"
title.TextColor3 = Color3.fromRGB(255, 105, 180)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.Parent = frame
local titleCorner = Instance.new("UICorner"); titleCorner.CornerRadius = UDim.new(0, 10); titleCorner.Parent = title
local scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.Size = UDim2.new(1, -10, 1, -45)
scrollingFrame.Position = UDim2.new(0, 5, 0, 40)
scrollingFrame.BackgroundTransparency = 1
scrollingFrame.ScrollBarThickness = 3
scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 510)
scrollingFrame.Parent = frame
local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 5); layout.Parent = scrollingFrame

local function createToggle(name, setting, color)
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(1, 0, 0, 30)
    toggleFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    toggleFrame.Parent = scrollingFrame
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 6); tc.Parent = toggleFrame
    local colorBar = Instance.new("Frame")
    colorBar.Size = UDim2.new(0, 4, 1, 0)
    colorBar.BackgroundColor3 = color
    colorBar.BorderSizePixel = 0
    colorBar.Parent = toggleFrame
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = colorBar
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -55, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 45, 0, 22)
    button.Position = UDim2.new(1, -50, 0.5, -11)
    button.BackgroundColor3 = setting.Enabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(180, 50, 50)
    button.Text = setting.Enabled and "ON" or "OFF"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.Parent = toggleFrame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 4); bc.Parent = button
    button.MouseButton1Click:Connect(function()
        setting.Enabled = not setting.Enabled
        button.BackgroundColor3 = setting.Enabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(180, 50, 50)
        button.Text = setting.Enabled and "ON" or "OFF"
        updateESP()
    end)
end

local stunToggleFrame = Instance.new("Frame")
stunToggleFrame.Size = UDim2.new(1, 0, 0, 30)
stunToggleFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
stunToggleFrame.Parent = scrollingFrame
local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 6); tc.Parent = stunToggleFrame
local colorBar = Instance.new("Frame")
colorBar.Size = UDim2.new(0, 4, 1, 0)
colorBar.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
colorBar.BorderSizePixel = 0
colorBar.Parent = stunToggleFrame
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = colorBar
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -55, 1, 0)
label.Position = UDim2.new(0, 10, 0, 0)
label.BackgroundTransparency = 1
label.Text = "Auto-Stun (F)"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextSize = 12
label.Font = Enum.Font.GothamMedium
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = stunToggleFrame
local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 45, 0, 22)
button.Position = UDim2.new(1, -50, 0.5, -11)
button.BackgroundColor3 = Settings.AutoStun.Enabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(180, 50, 50)
button.Text = Settings.AutoStun.Enabled and "ON" or "OFF"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 11
button.Font = Enum.Font.GothamBold
button.Parent = stunToggleFrame
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 4); bc.Parent = button
button.MouseButton1Click:Connect(function()
    Settings.AutoStun.Enabled = not Settings.AutoStun.Enabled
    button.BackgroundColor3 = Settings.AutoStun.Enabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(180, 50, 50)
    button.Text = Settings.AutoStun.Enabled and "ON" or "OFF"
end)

createToggle("Car Key", Settings.CarKey, Settings.CarKey.Color)
createToggle("Perfume", Settings.Perfume, Settings.Perfume.Color)
createToggle("Knife", Settings.Knife, Settings.Knife.Color)
createToggle("Phone", Settings.Phone, Settings.Phone.Color)
createToggle("Fuse", Settings.Fuse, Settings.Fuse.Color)
createToggle("Fuse Box", Settings.FuseBox, Settings.FuseBox.Color)
createToggle("Attic Pole", Settings.AtticPole, Settings.AtticPole.Color)
createToggle("Attic Hatch", Settings.AtticHatch, Settings.AtticHatch.Color)
createToggle("Attic (Big)", Settings.Attic, Settings.Attic.Color)
createToggle("Johnny (Killer)", Settings.Killer, Settings.Killer.Color)
createToggle("Victim", Settings.Victim, Settings.Victim.Color)
createToggle("Wrench", Settings.Wrench, Settings.Wrench.Color)
createToggle("Pepper Spray", Settings.PepperSpray, Settings.PepperSpray.Color)
createToggle("Meds", Settings.Meds, Settings.Meds.Color)
createToggle("Pepper Bypass", Settings.PepperBypass, Color3.fromRGB(0, 255, 255))

local UIS = game:GetService("UserInputService")
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        guiVisible = not guiVisible
        screenGui.Enabled = guiVisible
    end
end)

print("✅ Sorority Girls ESP v28 loaded: Shows Display Names instead of JOHNNY/VICTIM")
