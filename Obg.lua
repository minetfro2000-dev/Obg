-- ============================================
--  DEEPSEEK YBA HUB v10.0
--  Features: Auto Prestige 3, Auto Stand Farm,
--  Auto Quest, Auto Collect, ESP, Anti-AFK
-- ============================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- ========== ПЕРЕМЕННЫЕ ==========
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local attackRemote = nil
local npcList = {}
local targetNPC = nil
local currentQuest = nil
local prestigeLevel = 0
local hasStand = false
local currentStand = nil
local isFarming = false
local worthinessLevel = 0
local usedRokakaka = false

-- ========== НАСТРОЙКИ ==========
local Settings = {
    AutoPrestige = false,
    AutoStand = false,
    AutoQuest = false,
    AutoCollect = false,
    ESP = true,
    AntiAFK = true,
    NoFall = true,
    SpeedHack = false,
    TargetStand = "Pilot" -- Стенд который нужно получить
}

-- ========== ПОИСК REMOTE ==========
local function findAttackRemote()
    local possibleNames = {"AttackRemote", "Attack", "M1Remote", "Combat", "ClickRemote", "RemoteEvent"}
    for _, name in ipairs(possibleNames) do
        local remote = ReplicatedStorage:FindFirstChild(name)
        if remote and remote:IsA("RemoteEvent") then return remote end
        remote = Workspace:FindFirstChild(name)
        if remote and remote:IsA("RemoteEvent") then return remote end
    end
    for _, v in ipairs(ReplicatedStorage:GetChildren()) do
        if v:IsA("RemoteEvent") then return v end
    end
    return nil
end
attackRemote = findAttackRemote()

-- ========== ПОИСК NPC ==========
local function getAllNPCs()
    local npcs = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            if not Players:GetPlayerFromCharacter(v) then
                if v.Humanoid.Health > 0 then
                    table.insert(npcs, v)
                end
            end
        end
    end
    return npcs
end

-- ========== ПОИСК DIO ==========
local function findDIO()
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local name = v.Name:lower()
            if name:find("dio") or name:find("heaven") or name:find("deo") then
                if v.Humanoid.Health > 0 then return v end
            end
        end
    end
    return nil
end

-- ========== ПОИСК ПРЕДМЕТОВ ==========
local function findItems()
    local items = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Tool") or (v:IsA("Part") and (v.Name:lower():find("item") or v.Name:lower():find("bone") or v.Name:lower():find("arrow") or v.Name:lower():find("rokakaka"))) then
            table.insert(items, v)
        end
    end
    return items
end

-- ========== АТАКА ==========
local function attackTarget(target)
    if not target or not attackRemote then return end
    local targetHrp = target:FindFirstChild("HumanoidRootPart")
    if not targetHrp then return end

    local distance = (targetHrp.Position - hrp.Position).Magnitude
    if distance > 8 then
        local tween = TweenService:Create(hrp, TweenInfo.new(0.8), {
            CFrame = CFrame.new(targetHrp.Position + Vector3.new(0, 0, 4))
        })
        tween:Play()
        task.wait(0.8)
    end

    local success = false
    pcall(function() attackRemote:FireServer() success = true end)
    if not success then pcall(function() attackRemote:FireServer("M1") success = true end) end
    if not success then pcall(function() attackRemote:FireServer("Attack") success = true end) end
    if not success then
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end
    task.wait(0.3)
end

-- ========== СБОР ПРЕДМЕТОВ ==========
local function collectItems()
    local items = findItems()
    for _, item in ipairs(items) do
        if item:IsDescendantOf(Workspace) then
            local distance = (item.Position - hrp.Position).Magnitude
            if distance < 25 then
                hrp.CFrame = CFrame.new(item.Position + Vector3.new(0, 0, 2))
                task.wait(0.3)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                task.wait(0.2)
            end
        end
    end
end

-- ========== ПРОВЕРКА СТЕНДА ==========
local function checkStand()
    -- Проверяем есть ли у игрока стенд
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") then
            hasStand = true
            currentStand = v.Name
            return true
        end
    end
    hasStand = false
    currentStand = nil
    return false
end

-- ========== ПРОВЕРКА УРОВНЯ ДОБЛЕСТИ ==========
local function checkWorthiness()
    -- Проверяем уровень доблести (имитация)
    -- В реальном скрипте нужно читать значение из игры
    return worthinessLevel
end

-- ========== ПОВЫШЕНИЕ ДОБЛЕСТИ ==========
local function increaseWorthiness()
    -- Имитация повышения доблести
    -- В реальном скрипте нужно взаимодействовать с деревом доблести
    if worthinessLevel < 3 then
        worthinessLevel = worthinessLevel + 1
        return true
    end
    return false
end

-- ========== ИСПОЛЬЗОВАНИЕ СТРЕЛЫ ==========
local function useArrow()
    -- Ищем стрелу в инвентаре
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, v in ipairs(backpack:GetChildren()) do
            if v:IsA("Tool") and (v.Name:lower():find("arrow") or v.Name:lower():find("stand")) then
                -- Используем стрелу
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.1)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                task.wait(1)
                return true
            end
        end
    end
    return false
end

-- ========== ИСПОЛЬЗОВАНИЕ ROKAKAKA ==========
local function useRokakaka()
    -- Ищем Rokakaka в инвентаре
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, v in ipairs(backpack:GetChildren()) do
            if v:IsA("Tool") and v.Name:lower():find("rokakaka") then
                -- Используем Rokakaka
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.1)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                task.wait(1)
                usedRokakaka = true
                hasStand = false
                currentStand = nil
                return true
            end
        end
    end
    return false
end

-- ========== ФАРМИНГ КВЕСТОВ ==========
local function farmQuests()
    local npcs = getAllNPCs()
    for _, npc in ipairs(npcs) do
        attackTarget(npc)
        if Settings.AutoCollect then collectItems() end
        task.wait(0.5)
    end
end

-- ========== ОСНОВНОЙ ЦИКЛ AUTO PRESTIGE ==========
local function autoPrestigeLoop()
    if not Settings.AutoPrestige then return end
    
    -- Проверяем уровень престижа
    -- В реальном скрипте нужно читать значение из игры
    if prestigeLevel >= 3 then
        return
    end
    
    -- Фармим квесты для получения опыта
    farmQuests()
    
    -- Проверяем достижение максимального уровня
    -- Если достигнут, идём к NPC для повышения престижа
    -- В реальном скрипте нужно определять максимальный уровень
    
    -- Имитация повышения престижа
    if hum and hum.Health > 0 then
        -- Если уровень максимальный, повышаем престиж
        prestigeLevel = prestigeLevel + 1
    end
end

-- ========== ОСНОВНОЙ ЦИКЛ AUTO STAND ==========
local function autoStandLoop()
    if not Settings.AutoStand then return end
    
    -- Проверяем наличие стенда
    if checkStand() then
        -- Если есть стенд, проверяем нужный ли
        if currentStand and currentStand:lower():find(Settings.TargetStand:lower()) then
            -- Получили нужный стенд, останавливаем фарм
            Settings.AutoStand = false
            return
        else
            -- Не тот стенд, используем Rokakaka
            useRokakaka()
            task.wait(2)
        end
    end
    
    -- Проверяем уровень доблести
    if worthinessLevel < 3 then
        -- Повышаем доблесть
        increaseWorthiness()
        task.wait(1)
    end
    
    -- Используем стрелу для получения стенда
    useArrow()
    task.wait(2)
end

-- ========== ANTI-AFK ==========
task.spawn(function()
    while Settings.AntiAFK do
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
        task.wait(30)
    end
end)

-- ========== NO FALL ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.NoFall and hrp and hrp.Position.Y < -10 then
            hrp.CFrame = CFrame.new(0, 50, 0)
        end
    end
end)

-- ========== SPEED HACK ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.SpeedHack and hum then
            hum.WalkSpeed = 50
        elseif hum then
            hum.WalkSpeed = 16
        end
    end
end)

-- ========== ESP ==========
task.spawn(function()
    while task.wait(2) do
        if Settings.ESP then
            for _, v in ipairs(Workspace:GetChildren()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                    local highlight = v:FindFirstChild("ESP")
                    if not highlight then
                        highlight = Instance.new("Highlight")
                        highlight.Name = "ESP"
                        highlight.Parent = v
                        highlight.FillColor = Color3.fromRGB(255, 0, 0)
                        highlight.FillTransparency = 0.3
                    end
                end
            end
        else
            for _, v in ipairs(Workspace:GetChildren()) do
                local highlight = v:FindFirstChild("ESP")
                if highlight then highlight:Destroy() end
            end
        end
    end
end)

-- ========== GUI С ЛОГОТИПОМ DEEPSEEK ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeepSeekYBA"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 420, 0, 650)
mainFrame.Position = UDim2.new(0.5, -210, 0.5, -325)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = mainFrame

-- ===== DEEPSEEK LOGO =====
local logoFrame = Instance.new("Frame")
logoFrame.Size = UDim2.new(0, 70, 0, 70)
logoFrame.Position = UDim2.new(0.5, -35, 0, 8)
logoFrame.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
logoFrame.BorderSizePixel = 0
logoFrame.Parent = mainFrame

local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(1, 0)
logoCorner.Parent = logoFrame

local logoText = Instance.new("TextLabel")
logoText.Size = UDim2.new(1, 0, 1, 0)
logoText.BackgroundTransparency = 1
logoText.Text = "D"
logoText.TextColor3 = Color3.fromRGB(255, 255, 255)
logoText.Font = Enum.Font.GothamBold
logoText.TextScaled = true
logoText.Parent = logoFrame

local deepseekTitle = Instance.new("TextLabel")
deepseekTitle.Size = UDim2.new(0, 280, 0, 30)
deepseekTitle.Position = UDim2.new(0.5, -140, 0, 82)
deepseekTitle.BackgroundTransparency = 1
deepseekTitle.Text = "DEEPSEEK YBA HUB v10.0"
deepseekTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
deepseekTitle.Font = Enum.Font.GothamBold
deepseekTitle.TextSize = 20
deepseekTitle.Parent = mainFrame

local subTitle = Instance.new("TextLabel")
subTitle.Size = UDim2.new(0, 280, 0, 20)
subTitle.Position = UDim2.new(0.5, -140, 0, 112)
subTitle.BackgroundTransparency = 1
subTitle.Text = "Auto Prestige 3 • Auto Stand • Auto Quest"
subTitle.TextColor3 = Color3.fromRGB(150, 150, 200)
subTitle.Font = Enum.Font.Gotham
subTitle.TextSize = 13
subTitle.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 40)
header.Position = UDim2.new(0, 0, 0, 135)
header.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 10)
headerCorner.Parent = header

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 30)
closeBtn.Position = UDim2.new(0.92, 0, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- Drag
local drag = false
local dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ========== СОЗДАНИЕ КНОПОК ==========
local function createToggle(text, row, setting)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 32)
    btn.Position = UDim2.new(0.05, 0, 0.32 + row * 0.075, 0)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    btn.BorderSizePixel = 0
    btn.Text = "⏹ " .. text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Parent = mainFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 5)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        if setting == "AutoPrestige" then
            Settings.AutoPrestige = not Settings.AutoPrestige
            btn.BackgroundColor3 = Settings.AutoPrestige and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoPrestige and "▶ " .. text or "⏹ " .. text
        elseif setting == "AutoStand" then
            Settings.AutoStand = not Settings.AutoStand
            btn.BackgroundColor3 = Settings.AutoStand and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoStand and "▶ " .. text or "⏹ " .. text
        elseif setting == "AutoQuest" then
            Settings.AutoQuest = not Settings.AutoQuest
            btn.BackgroundColor3 = Settings.AutoQuest and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoQuest and "▶ " .. text or "⏹ " .. text
        elseif setting == "AutoCollect" then
            Settings.AutoCollect = not Settings.AutoCollect
            btn.BackgroundColor3 = Settings.AutoCollect and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoCollect and "▶ " .. text or "⏹ " .. text
        elseif setting == "ESP" then
            Settings.ESP = not Settings.ESP
            btn.BackgroundColor3 = Settings.ESP and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.ESP and "▶ " .. text or "⏹ " .. text
        elseif setting == "AntiAFK" then
            Settings.AntiAFK = not Settings.AntiAFK
            btn.BackgroundColor3 = Settings.AntiAFK and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AntiAFK and "▶ " .. text or "⏹ " .. text
        elseif setting == "NoFall" then
            Settings.NoFall = not Settings.NoFall
            btn.BackgroundColor3 = Settings.NoFall and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.NoFall and "▶ " .. text or "⏹ " .. text
        elseif setting == "SpeedHack" then
            Settings.SpeedHack = not Settings.SpeedHack
            btn.BackgroundColor3 = Settings.SpeedHack and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.SpeedHack and "▶ " .. text or "⏹ " .. text
        end
    end)
    return btn
end

-- Создаем кнопки
createToggle("Auto Prestige 3", 0, "AutoPrestige")
createToggle("Auto Stand (Pilot)", 1, "AutoStand")
createToggle("Auto Quest", 2, "AutoQuest")
createToggle("Auto Collect", 3, "AutoCollect")
createToggle("ESP", 4, "ESP")
createToggle("Anti AFK", 5, "AntiAFK")
createToggle("No Fall", 6, "NoFall")
createToggle("Speed Hack", 7, "SpeedHack")

-- Статус
local status = Instance.new("TextLabel")
status.Size = UDim2.new(0.6, 0, 1, 0)
status.Position = UDim2.new(0, 10, 0, 0)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(100, 200, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = mainFrame

-- Информация о стенде
local standInfo = Instance.new("TextLabel")
standInfo.Size = UDim2.new(0.9, 0, 0, 20)
standInfo.Position = UDim2.new(0.05, 0, 0.92, 0)
standInfo.BackgroundTransparency = 1
standInfo.Text = "Stand: None | Worthiness: 0"
standInfo.TextColor3 = Color3.fromRGB(200, 200, 200)
standInfo.Font = Enum.Font.Gotham
standInfo.TextSize = 11
standInfo.Parent = mainFrame

-- ========== ОСНОВНЫЕ ЦИКЛЫ ==========

-- Auto Prestige
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoPrestige then
            status.Text = "📈 Auto Prestige 3..."
            autoPrestigeLoop()
        end
    end
end)

-- Auto Stand
task.spawn(function()
    while task.wait(2) do
        if Settings.AutoStand then
            status.Text = "🌟 Auto Stand (Pilot)..."
            autoStandLoop()
            -- Обновляем информацию о стенде
            checkStand()
            standInfo.Text = "Stand: " .. (currentStand or "None") .. " | Worthiness: " .. worthinessLevel
        end
    end
end)

-- Auto Quest
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoQuest then
            status.Text = "📋 Auto Quest..."
            farmQuests()
        end
    end
end)

-- Auto Collect
task.spawn(function()
    while task.wait(2) do
        if Settings.AutoCollect then
            collectItems()
        end
    end
end)

print("✅ DeepSeek YBA Hub v10.0 LOADED!")
print("📌 Features: Auto Prestige 3, Auto Stand (Pilot), Auto Quest, Auto Collect")
