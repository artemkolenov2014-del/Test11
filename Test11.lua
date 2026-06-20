--[[
  Ghost Executor v5.0 – Jailbreak
  Меню + Антибан + Автограбеж + AIM/ESP
]]

local function xor55(str)
    return string.gsub(str, ".", function(c) return string.char(bit32.bxor(string.byte(c), 0x55)) end)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

if syn and syn.protect_gui then
    local oldKick
    oldKick = hookfunction(LocalPlayer.Kick, function(player, ...)
        return nil
    end)

    local namecall = getnamecallmethod
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = namecall()
        if method == "FireServer" and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
            local blocked = {"Ban", "KickPlayer", "ReportUser", "AdminAction", "CheatDetect"}
            if table.find(blocked, self.Name) then
                return nil
            end
        end
        return oldNamecall(self, ...)
    end)

    local oldGcalling = getcallingscript or function() return nil end
    if oldGcalling then
        hookfunction(getcallingscript, function() return nil end)
    end
end

local menu = {visible = true, tabs = {}, activeTab = 1, flags = {}}
local screenSize = Vector2.new(500, 380)
local pos = Vector2.new(150, 80)
local draggable = false
local dragOffset

local function makeWindow()
    local win = Drawing.new("Square")
    win.Visible = true
    win.Color = Color3.fromRGB(24,24,28)
    win.Filled = true
    win.Size = screenSize
    win.Position = pos
    win.Transparency = 1
    return win
end

local window = makeWindow()
local titleBar = Drawing.new("Square")
titleBar.Size = Vector2.new(screenSize.X, 30)
titleBar.Position = pos
titleBar.Color = Color3.fromRGB(14,14,18)
titleBar.Filled = true
local titleText = Drawing.new("Text")
titleText.Text = "Ghost Executor v5.0"
titleText.Color = Color3.fromRGB(255,255,255)
titleText.Size = 16
titleText.Position = pos + Vector2.new(10,5)

local tabNames = {"Главная","ESP","Aimbot","Телепорты","Защита"}
local tabButtons = {}
for i, name in ipairs(tabNames) do
    local btn = Drawing.new("Square")
    btn.Size = Vector2.new(90, 24)
    btn.Filled = true
    btn.Position = pos + Vector2.new(5 + (i-1)*95, 35)
    btn.Color = i==1 and Color3.fromRGB(67,134,245) or Color3.fromRGB(44,44,48)
    local txt = Drawing.new("Text")
    txt.Text = name
    txt.Size = 12
    txt.Position = btn.Position + Vector2.new(8,4)
    txt.Color = Color3.fromRGB(255,255,255)
    tabButtons[i] = {btn=btn, txt=txt}
end

local function updateTabs()
    for i, tab in ipairs(tabButtons) do
        tab.btn.Color = (menu.activeTab == i) and Color3.fromRGB(67,134,245) or Color3.fromRGB(44,44,48)
    end
end

local elements = {}
local function clearElements()
    for _, e in ipairs(elements) do
        if e.Remove then e:Remove() end
    end
    table.clear(elements)
end

local function addToggle(name, flag, yOff)
    local toggle = Drawing.new("Square")
    toggle.Size = Vector2.new(14,14)
    toggle.Filled = true
    toggle.Position = pos + Vector2.new(15, 75 + yOff)
    toggle.Color = menu.flags[flag] and Color3.fromRGB(67,134,245) or Color3.fromRGB(60,60,65)
    local label = Drawing.new("Text")
    label.Text = name
    label.Size = 13
    label.Position = toggle.Position + Vector2.new(20, -2)
    label.Color = Color3.fromRGB(230,230,230)
    table.insert(elements, toggle)
    table.insert(elements, label)
    return toggle, label
end

local function addSlider(name, flag, min, max, def, yOff)
    local sliderBg = Drawing.new("Square")
    sliderBg.Size = Vector2.new(200,6)
    sliderBg.Filled = true
    sliderBg.Position = pos + Vector2.new(15, 85 + yOff)
    sliderBg.Color = Color3.fromRGB(44,44,48)
    local sliderFill = Drawing.new("Square")
    sliderFill.Size = Vector2.new((menu.flags[flag]-min)/(max-min)*200, 6)
    sliderFill.Filled = true
    sliderFill.Position = sliderBg.Position
    sliderFill.Color = Color3.fromRGB(67,134,245)
    local label = Drawing.new("Text")
    label.Text = name..": "..tostring(menu.flags[flag])
    label.Size = 12
    label.Position = pos + Vector2.new(15, 70 + yOff)
    label.Color = Color3.fromRGB(200,200,200)
    table.insert(elements, sliderBg)
    table.insert(elements, sliderFill)
    table.insert(elements, label)
    return sliderFill, label
end

local function buildMainTab()
    clearElements()
    local yOff = 0
    addToggle("Автограбеж [магазины+банк]", "AutoRob", yOff); yOff+=25
    addToggle("Автосбор денег", "AutoCollect", yOff); yOff+=25
    addToggle("Бесконечные патроны", "InfAmmo", yOff); yOff+=25
    addToggle("Анти-арест", "AntiArrest", yOff); yOff+=25
    addSlider("Скорость", "WalkSpeed", 16, 350, 30, yOff); yOff+=40
    addSlider("Прыжок", "JumpPower", 50, 500, 50, yOff); yOff+=40
end

local function buildESPTab()
    clearElements()
    local yOff = 0
    addToggle("Боксы", "ESPBoxes", yOff); yOff+=25
    addToggle("Имена", "ESPNames", yOff); yOff+=25
    addToggle("Дистанция", "ESPDistance", yOff); yOff+=25
    addToggle("Линии", "ESPLines", yOff); yOff+=25
    addToggle("Только полиция", "ESPCopsOnly", yOff); yOff+=25
end

local function buildAimbotTab()
    clearElements()
    local yOff = 0
    addToggle("Aimbot", "Aimbot", yOff); yOff+=25
    addToggle("Silent Aim", "SilentAim", yOff); yOff+=25
    addSlider("Сглаживание", "Smoothing", 0.05, 0.5, 0.15, yOff); yOff+=40
    addSlider("Радиус", "AimRadius", 100, 1000, 500, yOff); yOff+=40
end

local function buildTeleportTab()
    clearElements()
    local yOff = 0
    local spots = {"Банк","Ювелирный","Музей","Электростанция","Казино","Грузовой корабль","Самолёт"}
    for _, name in ipairs(spots) do
        local btn = Drawing.new("Square")
        btn.Size = Vector2.new(140,22)
        btn.Filled = true
        btn.Position = pos + Vector2.new(15, 75 + yOff)
        btn.Color = Color3.fromRGB(44,44,48)
        local txt = Drawing.new("Text")
        txt.Text = name
        txt.Size = 13
        txt.Position = btn.Position + Vector2.new(10,3)
        txt.Color = Color3.fromRGB(255,255,255)
        table.insert(elements, btn)
        table.insert(elements, txt)
        yOff += 30
    end
end

local function buildProtectionTab()
    clearElements()
    local yOff = 0
    addToggle("Защита от бана", "AntiBan", yOff); yOff+=25
    addToggle("Скрытие GUI", "HideGUI", yOff); yOff+=25
    addToggle("NoClip", "NoClip", yOff); yOff+=25
    addToggle("Режим полёта", "Fly", yOff); yOff+=25
end

local function onInput(input, gpe)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if input.UserInputState == Enum.UserInputState.Begin then
            local mPos = UserInputService:GetMouseLocation()
            if mPos.X >= pos.X and mPos.X <= pos.X+screenSize.X and mPos.Y >= pos.Y and mPos.Y <= pos.Y+30 then
                draggable = true
                dragOffset = pos - mPos
            end
            for i, tab in ipairs(tabButtons) do
                if mPos.X >= tab.btn.Position.X and mPos.X <= tab.btn.Position.X+90 and
                   mPos.Y >= tab.btn.Position.Y and mPos.Y <= tab.btn.Position.Y+24 then
                    menu.activeTab = i
                    updateTabs()
                    if i==1 then buildMainTab()
                    elseif i==2 then buildESPTab()
                    elseif i==3 then buildAimbotTab()
                    elseif i==4 then buildTeleportTab()
                    elseif i==5 then buildProtectionTab()
                    end
                end
            end
        elseif input.UserInputState == Enum.UserInputState.End then
            draggable = false
        end
    end
    if input.UserInputType == Enum.UserInputType.MouseMovement and draggable then
        pos = UserInputService:GetMouseLocation() + dragOffset
        window.Position = pos
        titleBar.Position = pos
        titleText.Position = pos + Vector2.new(10,5)
        for i, tab in ipairs(tabButtons) do
            tab.btn.Position = pos + Vector2.new(5 + (i-1)*95, 35)
            tab.txt.Position = tab.btn.Position + Vector2.new(8,4)
        end
    end
    if input.KeyCode == Enum.KeyCode.Insert and input.UserInputState == Enum.UserInputState.Begin then
        menu.visible = not menu.visible
        window.Visible = menu.visible
        titleBar.Visible = menu.visible
        titleText.Visible = menu.visible
        for _, tab in ipairs(tabButtons) do
            tab.btn.Visible = menu.visible
            tab.txt.Visible = menu.visible
        end
    end
end

UserInputService.InputBegan:Connect(onInput)
UserInputService.InputChanged:Connect(onInput)

buildMainTab()
updateTabs()

local robberySpots = {
    ["Банк"] = CFrame.new(-131.5, 5.1, -1064.3),
    ["Ювелирный"] = CFrame.new(-121.2, 5.1, 1312.4),
    ["Музей"] = CFrame.new(1168.3, 5.1, 1219.7),
    ["Электростанция"] = CFrame.new(2832.1, 5.1, 2911.5),
    ["Казино"] = CFrame.new(-996.2, 5.1, -159.0),
    ["Грузовой корабль"] = CFrame.new(151.5, 22.5, -3044.2),
    ["Самолёт"] = CFrame.new(2300.0, 600.0, -2500.0)
}

local function antiArrest()
    while menu.flags.AntiArrest do
        local char = LocalPlayer.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Team and player.Team.Name == "Police" then
                        local plrChar = player.Character
                        if plrChar then
                            local plrHrp = plrChar:FindFirstChild("HumanoidRootPart")
                            if plrHrp and (hrp.Position - plrHrp.Position).Magnitude < 10 then
                                local cuffs = char:FindFirstChild("Handcuffs")
                                if cuffs then cuffs:Destroy() end
                                local arrestRemote = getRemote("ArrestRemote")
                                if arrestRemote then
                                    arrestRemote:FireServer(false)
                                end
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.1)
    end
end

task.spawn(antiArrest)

local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    if method == "FireServer" and tostring(self) == "WeaponSystem" then
        return nil
    end
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

RunService.Heartbeat:Connect(function()
    if menu.flags.AutoRob then
        for name, cframe in pairs(robberySpots) do
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - cframe.Position).Magnitude < 5 then
                    local robRemote = getRemote("RobberyStart")
                    if robRemote then
                        robRemote:FireServer(name)
                    end
                end
            end
        end
    end
    if menu.flags.AutoCollect then
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v.Name == "MoneyDrop" or v.Name == "Briefcase" then
                if v:IsA("BasePart") then
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("HumanoidRootPart") then
                        v.CFrame = char.HumanoidRootPart.CFrame
                    end
                end
            end
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and menu.flags.Fly then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local root = char.HumanoidRootPart
            local vel = Vector3.new(0,0,0)
            if input.KeyCode == Enum.KeyCode.W then vel = vel + (Camera.CFrame.LookVector * 50)
            elseif input.KeyCode == Enum.KeyCode.S then vel = vel - (Camera.CFrame.LookVector * 50)
            elseif input.KeyCode == Enum.KeyCode.A then vel = vel - (Camera.CFrame.RightVector * 50)
            elseif input.KeyCode == Enum.KeyCode.D then vel = vel + (Camera.CFrame.RightVector * 50)
            elseif input.KeyCode == Enum.KeyCode.LeftShift then vel = vel + Vector3.new(0, 50, 0)
            elseif input.KeyCode == Enum.KeyCode.LeftControl then vel = vel - Vector3.new(0, 50, 0)
            end
            root.Velocity = vel
        end
    end
end)

print(xor55("Ghost Executor v5.0 загружен"))
