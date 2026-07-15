-- MaroBlack ULTIMATE TSUM v6.0
-- РАБОЧАЯ ВЕРСИЯ | КНОПКА HOME | РУССКИЙ | АНИМАЦИИ

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local mouse = player:GetMouse()
local players = game:GetService("Players")
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspace = game:GetService("Workspace")

-- ПЕРЕМЕННЫЕ
local menuOpen = false
local flying = false
local flyBodyVelocity = nil
local noclipEnabled = false
local godmodeEnabled = false
local espEnabled = false
local autoFarmEnabled = false
local autoBuyEnabled = false
local autoQuestEnabled = false
local infiniteJump = false
local infiniteYield = false
local antiAFK = false
local aimbotEnabled = false
local ghostMode = false
local phase = false
local vanish = false
local magnet = false
local chaos = false
local killCount = 0
local flySpeed = 100
local espColor = Color3.new(1, 0, 0)
local aimbotFOV = 90
local magnetDistance = 20
local settings = {
    speed = 200,
    jump = 200,
    flyspeed = 100
}

-- АНИМАЦИЯ КНОПКИ
local function animateButton(button)
    local tween1 = tweenService:Create(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 260, 0, 38)})
    local tween2 = tweenService:Create(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 250, 0, 35)})
    tween1:Play()
    tween1.Completed:Connect(function() tween2:Play() end)
end

local function animateToggle(button, state)
    local color = state and Color3.new(0, 0.7, 0) or Color3.new(0.25, 0.25, 0.25)
    local tween = tweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = color})
    tween:Play()
    if state then
        button.Text = "✅ " .. button.Text:gsub("✅ ", ""):gsub("❌ ", "")
    else
        button.Text = "❌ " .. button.Text:gsub("✅ ", ""):gsub("❌ ", "")
    end
end

-- СОЗДАНИЕ ГУИ
local screen = Instance.new("ScreenGui")
screen.Parent = player.PlayerGui
screen.Name = "MaroBlackMenu"
screen.Enabled = false

local mainPanel = Instance.new("Frame")
mainPanel.Parent = screen
mainPanel.BackgroundColor3 = Color3.new(0.05, 0.05, 0.1)
mainPanel.BackgroundTransparency = 0.1
mainPanel.Size = UDim2.new(0, 400, 0, 520)
mainPanel.Position = UDim2.new(0.5, -200, 0.5, -260)
mainPanel.Active = true
mainPanel.Draggable = true
mainPanel.ClipsDescendants = true

-- ЗАГОЛОВОК
local titleFrame = Instance.new("Frame")
titleFrame.Parent = mainPanel
titleFrame.BackgroundColor3 = Color3.new(0.1, 0.2, 0.4)
titleFrame.Size = UDim2.new(1, 0, 0, 45)
titleFrame.Position = UDim2.new(0, 0, 0, 0)

local titleLabel = Instance.new("TextLabel")
titleLabel.Parent = titleFrame
titleLabel.Text = "MaroBlack ULTIMATE v6.0"
titleLabel.TextColor3 = Color3.new(0, 1, 0.5)
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextSize = 20
titleLabel.Font = Enum.Font.Bold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

local closeButton = Instance.new("TextButton")
closeButton.Parent = titleFrame
closeButton.Text = "✕"
closeButton.Size = UDim2.new(0, 35, 0, 35)
closeButton.Position = UDim2.new(1, -42, 0, 5)
closeButton.BackgroundColor3 = Color3.new(0.5, 0, 0)
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Font = Enum.Font.Bold
closeButton.TextSize = 18
closeButton.MouseButton1Click:Connect(function()
    menuOpen = false
    screen.Enabled = false
end)

-- ВКЛАДКИ
local tabFrame = Instance.new("Frame")
tabFrame.Parent = mainPanel
tabFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.15)
tabFrame.Size = UDim2.new(1, 0, 0, 35)
tabFrame.Position = UDim2.new(0, 0, 0, 45)

local tabs = {"ГЛАВНАЯ", "ЧИТЫ", "НАСТРОЙКИ", "ИНФО"}
local tabButtons = {}
local currentTab = "ГЛАВНАЯ"

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Parent = mainPanel
contentFrame.BackgroundTransparency = 1
contentFrame.Size = UDim2.new(1, -10, 1, -90)
contentFrame.Position = UDim2.new(0, 5, 0, 85)
contentFrame.ScrollBarThickness = 5
contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)

for i, tabName in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Parent = tabFrame
    btn.Text = tabName
    btn.Size = UDim2.new(0.25, -2, 1, -2)
    btn.Position = UDim2.new((i-1) * 0.25, 1, 0, 1)
    btn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Bold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    table.insert(tabButtons, btn)
    btn.MouseButton1Click:Connect(function()
        currentTab = tabName
        for _, b in ipairs(tabButtons) do
            b.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
        end
        btn.BackgroundColor3 = Color3.new(0.3, 0.5, 0.8)
        animateButton(btn)
        updateContent(tabName)
    end)
end

-- ФУНКЦИИ СОЗДАНИЯ КНОПОК
local function makeToggleButton(parent, text, y, getState, setState, desc)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    local state = getState()
    btn.Text = (state and "✅ " or "❌ ") .. text
    btn.Size = UDim2.new(0, 250, 0, 35)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.BackgroundColor3 = state and Color3.new(0, 0.7, 0) or Color3.new(0.25, 0.25, 0.25)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    
    local descLabel = Instance.new("TextLabel")
    descLabel.Parent = parent
    descLabel.Text = desc or ""
    descLabel.Size = UDim2.new(0, 250, 0, 14)
    descLabel.Position = UDim2.new(0, 10, 0, y + 35)
    descLabel.BackgroundTransparency = 1
    descLabel.TextColor3 = Color3.new(0.5, 0.5, 0.5)
    descLabel.TextSize = 10
    descLabel.Font = Enum.Font.SourceSans
    
    btn.MouseButton1Click:Connect(function()
        local newState = not getState()
        setState(newState)
        animateToggle(btn, newState)
        btn.Text = (newState and "✅ " or "❌ ") .. text
    end)
    return btn
end

local function makeActionButton(parent, text, y, callback, desc)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.Text = text
    btn.Size = UDim2.new(0, 250, 0, 35)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.BackgroundColor3 = Color3.new(0.2, 0.3, 0.5)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    
    local descLabel = Instance.new("TextLabel")
    descLabel.Parent = parent
    descLabel.Text = desc or ""
    descLabel.Size = UDim2.new(0, 250, 0, 14)
    descLabel.Position = UDim2.new(0, 10, 0, y + 35)
    descLabel.BackgroundTransparency = 1
    descLabel.TextColor3 = Color3.new(0.5, 0.5, 0.5)
    descLabel.TextSize = 10
    descLabel.Font = Enum.Font.SourceSans
    
    btn.MouseButton1Click:Connect(function()
        animateButton(btn)
        callback()
    end)
    return btn
end

local function makeSlider(parent, text, y, min, max, getValue, setValue, desc)
    local frame = Instance.new("Frame")
    frame.Parent = parent
    frame.BackgroundTransparency = 1
    frame.Size = UDim2.new(0, 250, 0, 45)
    frame.Position = UDim2.new(0, 10, 0, y)
    
    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.Text = text .. ": " .. tostring(math.floor(getValue()))
    label.Size = UDim2.new(1, 0, 0, 18)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 13
    label.Font = Enum.Font.SourceSans
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local slider = Instance.new("Frame")
    slider.Parent = frame
    slider.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    slider.Size = UDim2.new(1, 0, 0, 5)
    slider.Position = UDim2.new(0, 0, 0, 22)
    
    local fill = Instance.new("Frame")
    fill.Parent = slider
    fill.BackgroundColor3 = Color3.new(0, 0.8, 0.5)
    local val = (getValue() - min) / (max - min)
    fill.Size = UDim2.new(math.clamp(val, 0, 1), 0, 1, 0)
    fill.Position = UDim2.new(0, 0, 0, 0)
    
    local handle = Instance.new("Frame")
    handle.Parent = slider
    handle.BackgroundColor3 = Color3.new(0, 1, 0.5)
    handle.Size = UDim2.new(0, 12, 0, 12)
    handle.Position = UDim2.new(math.clamp(val, 0, 1), -6, 0, -3.5)
    handle.BorderSizePixel = 0
    
    local dragging = false
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    userInput.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = math.clamp(input.Position.X - slider.AbsolutePosition.X, 0, slider.AbsoluteSize.X)
            local value = min + (max - min) * (pos / slider.AbsoluteSize.X)
            setValue(value)
            local newVal = (value - min) / (max - min)
            fill.Size = UDim2.new(math.clamp(newVal, 0, 1), 0, 1, 0)
            handle.Position = UDim2.new(math.clamp(newVal, 0, 1), -6, 0, -3.5)
            label.Text = text .. ": " .. tostring(math.floor(value))
        end
    end)
    
    local descLabel = Instance.new("TextLabel")
    descLabel.Parent = frame
    descLabel.Text = desc or ""
    descLabel.Size = UDim2.new(1, 0, 0, 14)
    descLabel.Position = UDim2.new(0, 0, 0, 32)
    descLabel.BackgroundTransparency = 1
    descLabel.TextColor3 = Color3.new(0.5, 0.5, 0.5)
    descLabel.TextSize = 10
    descLabel.Font = Enum.Font.SourceSans
end

-- ОБНОВЛЕНИЕ КОНТЕНТА
function updateContent(tab)
    for _, v in pairs(contentFrame:GetChildren()) do
        v:Destroy()
    end
    local y = 10
    
    if tab == "ГЛАВНАЯ" then
        makeActionButton(contentFrame, "🔓 АКТИВИРОВАТЬ ВСЁ", y, function()
            if not flying then toggleFly() end
            if not noclipEnabled then toggleNoclip() end
            if not godmodeEnabled then toggleGodmode() end
            if not espEnabled then toggleESP() end
            if not autoFarmEnabled then toggleAutoFarm() end
            if not autoBuyEnabled then toggleAutoBuy() end
            if not autoQuestEnabled then toggleAutoQuest() end
            if not infiniteJump then toggleInfiniteJump() end
            if not infiniteYield then toggleInfiniteYield() end
            if not antiAFK then toggleAntiAFK() end
            if not aimbotEnabled then toggleAimbot() end
            print("✅ ВСЕ ФУНКЦИИ АКТИВИРОВАНЫ")
        end, "Включить все функции сразу")
        y = y + 50
        
        makeActionButton(contentFrame, "⚡ ТЕЛЕКИЛЛ ВСЕХ", y, function()
            telekill()
        end, "Убить всех игроков мгновенно")
        y = y + 50
        
        makeActionButton(contentFrame, "💀 УБИТЬ ВСЕХ", y, function()
            killAll()
        end, "Уничтожить всех игроков")
        y = y + 50
        
        makeActionButton(contentFrame, "🔄 ТЕЛЕПОРТ ВСЕХ", y, function()
            teleportAll()
        end, "Телепортировать всех к себе")
        
    elseif tab == "ЧИТЫ" then
        makeToggleButton(contentFrame, "🛫 ПОЛЁТ", y, function() return flying end, function(v) toggleFly() end, "Летать (WASD + Пробел + Shift)")
        y = y + 50
        makeToggleButton(contentFrame, "🏃 СКОРОСТЬ", y, function() return humanoid.WalkSpeed == settings.speed end, function(v) 
            if v then 
                humanoid.WalkSpeed = settings.speed
                humanoid.JumpPower = settings.jump
            else 
                humanoid.WalkSpeed = 16
                humanoid.JumpPower = 50
            end
        end, "Увеличенная скорость и прыжок")
        y = y + 50
        makeToggleButton(contentFrame, "🔄 БЕСК. ПРЫЖОК", y, function() return infiniteJump end, function(v) toggleInfiniteJump() end, "Бесконечные прыжки в воздухе")
        y = y + 50
        makeToggleButton(contentFrame, "🧱 НОКЛИП", y, function() return noclipEnabled end, function(v) toggleNoclip() end, "Проходить сквозь стены")
        y = y + 50
        makeToggleButton(contentFrame, "✨ БЕССМЕРТИЕ", y, function() return godmodeEnabled end, function(v) toggleGodmode() end, "Не получать урон")
        y = y + 50
        makeToggleButton(contentFrame, "👁️ ESP", y, function() return espEnabled end, function(v) toggleESP() end, "Видеть игроков через стены")
        y = y + 50
        makeToggleButton(contentFrame, "🎯 АИМБОТ", y, function() return aimbotEnabled end, function(v) toggleAimbot() end, "Авто-прицеливание")
        y = y + 50
        makeToggleButton(contentFrame, "💰 АВТО-ФАРМ", y, function() return autoFarmEnabled end, function(v) toggleAutoFarm() end, "Собирать монеты/предметы")
        y = y + 50
        makeToggleButton(contentFrame, "🛒 АВТО-ПОКУПКА", y, function() return autoBuyEnabled end, function(v) toggleAutoBuy() end, "Покупать в магазине")
        y = y + 50
        makeToggleButton(contentFrame, "📜 АВТО-КВЕСТЫ", y, function() return autoQuestEnabled end, function(v) toggleAutoQuest() end, "Выполнять квесты")
        y = y + 50
        makeToggleButton(contentFrame, "💎 БЕСК. РЕСУРСЫ", y, function() return infiniteYield end, function(v) toggleInfiniteYield() end, "Максимальные ресурсы")
        y = y + 50
        makeToggleButton(contentFrame, "⏰ АНТИ-АФК", y, function() return antiAFK end, function(v) toggleAntiAFK() end, "Не вылетать за бездействие")
        y = y + 50
        makeToggleButton(contentFrame, "👻 ПРИЗРАК", y, function() return ghostMode end, function(v) toggleGhostMode() end, "Стать невидимым")
        y = y + 50
        makeToggleButton(contentFrame, "🌀 ФАЗА", y, function() return phase end, function(v) togglePhase() end, "Проходить сквозь всё")
        y = y + 50
        makeToggleButton(contentFrame, "🌀 ХАОС", y, function() return chaos end, function(v) toggleChaos() end, "Телепортировать всех рандомно")
        
    elseif tab == "НАСТРОЙКИ" then
        makeSlider(contentFrame, "Скорость бега", y, 16, 500, function() return settings.speed end, function(v) 
            settings.speed = v
            if humanoid.WalkSpeed ~= 16 then humanoid.WalkSpeed = v end
        end, "Настройка скорости")
        y = y + 55
        
        makeSlider(contentFrame, "Сила прыжка", y, 50, 500, function() return settings.jump end, function(v) 
            settings.jump = v
            if humanoid.JumpPower ~= 50 then humanoid.JumpPower = v end
        end, "Настройка прыжка")
        y = y + 55
        
        makeSlider(contentFrame, "Скорость полёта", y, 20, 300, function() return flySpeed end, function(v) 
            flySpeed = v
        end, "Настройка полёта")
        y = y + 55
        
        makeSlider(contentFrame, "FOV Аимбота", y, 30, 180, function() return aimbotFOV end, function(v) 
            aimbotFOV = v
        end, "Угол обзора аимбота")
        
    elseif tab == "ИНФО" then
        local infoLabel = Instance.new("TextLabel")
        infoLabel.Parent = contentFrame
        infoLabel.Text = "MaroBlack ULTIMATE v6.0\n\nРазработчик: @cwzxcc (tg)\n\nФункций: 20+\n\nTelegram: @cwzxcc\n\nНажми HOME для открытия меню\n\nУбито игроков: " .. killCount
        infoLabel.Size = UDim2.new(0, 350, 0, 300)
        infoLabel.Position = UDim2.new(0, 10, 0, 10)
        infoLabel.BackgroundTransparency = 1
        infoLabel.TextColor3 = Color3.new(1, 1, 1)
        infoLabel.TextSize = 16
        infoLabel.Font = Enum.Font.SourceSans
        infoLabel.TextXAlignment = Enum.TextXAlignment.Left
        infoLabel.TextYAlignment = Enum.TextYAlignment.Top
        infoLabel.TextWrapped = true
    end
    
    contentFrame.CanvasSize = UDim2.new(0, 0, 0, y + 100)
end

-- ФУНКЦИИ ЧИТОВ
function toggleFly()
    flying = not flying
    if flying then
        flyBodyVelocity = Instance.new("BodyVelocity")
        flyBodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 1e6
        flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
        flyBodyVelocity.Parent = root
        runService.Heartbeat:Connect(function()
            if flying and root and flyBodyVelocity then
                local moveDirection = Vector3.new(0, 0, 0)
                if userInput:IsKeyDown(Enum.KeyCode.W) then moveDirection = moveDirection + root.CFrame.LookVector * flySpeed end
                if userInput:IsKeyDown(Enum.KeyCode.S) then moveDirection = moveDirection - root.CFrame.LookVector * flySpeed end
                if userInput:IsKeyDown(Enum.KeyCode.A) then moveDirection = moveDirection - root.CFrame.RightVector * flySpeed end
                if userInput:IsKeyDown(Enum.KeyCode.D) then moveDirection = moveDirection + root.CFrame.RightVector * flySpeed end
                if userInput:IsKeyDown(Enum.KeyCode.Space) then moveDirection = moveDirection + Vector3.new(0, 1, 0) * flySpeed end
                if userInput:IsKeyDown(Enum.KeyCode.LeftShift) then moveDirection = moveDirection - Vector3.new(0, 1, 0) * flySpeed end
                flyBodyVelocity.Velocity = moveDirection
            end
        end)
    else
        if flyBodyVelocity then flyBodyVelocity:Destroy() end
        flyBodyVelocity = nil
    end
end

function toggleInfiniteJump()
    infiniteJump = not infiniteJump
    if infiniteJump then
        humanoid.JumpPower = 999999
    else
        humanoid.JumpPower = 50
    end
end

function toggleNoclip()
    noclipEnabled = not noclipEnabled
    if noclipEnabled then
        runService.Heartbeat:Connect(function()
            if noclipEnabled and root then
                root.CanCollide = false
            end
        end)
    else
        root.CanCollide = true
    end
end

function toggleGodmode()
    godmodeEnabled = not godmodeEnabled
    if godmodeEnabled then
        humanoid.Health = humanoid.MaxHealth
        humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if godmodeEnabled then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
    end
end

function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then
        for _, v in pairs(players:GetPlayers()) do
            if v ~= player and v.Character then
                local highlight = Instance.new("Highlight")
                highlight.Adornee = v.Character
                highlight.FillColor = espColor
                highlight.FillTransparency = 0.3
                highlight.OutlineColor = Color3.new(1, 1, 1)
                highlight.Parent = v.Character
            end
        end
    else
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Highlight") then
                v:Destroy()
            end
        end
    end
end

function toggleAimbot()
    aimbotEnabled = not aimbotEnabled
    runService.Heartbeat:Connect(function()
        if aimbotEnabled then
            local target = nil
            local closest = math.huge
            for _, v in pairs(players:GetPlayers()) do
                if v ~= player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (v.Character.HumanoidRootPart.Position - root.Position).Magnitude
                    if dist < closest and dist < aimbotFOV then
                        closest = dist
                        target = v
                    end
                end
            end
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                root.CFrame = CFrame.lookAt(root.Position, target.Character.HumanoidRootPart.Position)
            end
        end
    end)
end

function telekill()
    for _, v in pairs(players:GetPlayers()) do
        if v ~= player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            root.CFrame = v.Character.HumanoidRootPart.CFrame
            wait(0.1)
            for _, part in pairs(v.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part:BreakJoints()
                end
            end
            killCount = killCount + 1
        end
    end
end

function killAll()
    for _, v in pairs(players:GetPlayers()) do
        if v ~= player and v.Character then
            for _, part in pairs(v.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part:BreakJoints()
                end
            end
            killCount = killCount + 1
        end
    end
end

function teleportAll()
    for _, v in pairs(players:GetPlayers()) do
        if v ~= player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            v.Character.HumanoidRootPart.CFrame = root.CFrame
        end
    end
end

function toggleAutoFarm()
    autoFarmEnabled = not autoFarmEnabled
    while autoFarmEnabled do
        wait(0.1)
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and (v.Name:find("Coin") or v.Name:find("Cash") or v.Name:find("Money") or v.Name:find("Drop") or v.Name:find("Gem")) then
                root.CFrame = v.CFrame
            end
        end
    end
end

function toggleAutoBuy()
    autoBuyEnabled = not autoBuyEnabled
    while autoBuyEnabled do
        wait(0.5)
        for _, v in pairs(replicatedStorage:GetDescendants()) do
            if v:IsA("RemoteEvent") and (v.Name:find("Buy") or v.Name:find("Purchase")) then
                v:FireServer()
            end
        end
    end
end

function toggleAutoQuest()
    autoQuestEnabled = not autoQuestEnabled
    while autoQuestEnabled do
        wait(1)
        for _, v in pairs(replicatedStorage:GetDescendants()) do
            if v:IsA("RemoteEvent") and (v.Name:find("Quest") or v.Name:find("Complete") or v.Name:find("Task")) then
                v:FireServer()
            end
        end
    end
end

function toggleInfiniteYield()
    infiniteYield = not infiniteYield
    while infiniteYield do
        wait(0.5)
        for _, v in pairs(player:GetChildren()) do
            if v:IsA("NumberValue") or v:IsA("IntValue") then
                v.Value = 999999999
            end
        end
        for _, v in pairs(player.Character:GetChildren()) do
            if v:IsA("NumberValue") or v:IsA("IntValue") then
                v.Value = 999999999
            end
        end
    end
end

function toggleAntiAFK()
    antiAFK = not antiAFK
    while antiAFK do
        wait(25)
        if root then
            root.CFrame = root.CFrame + Vector3.new(0, 0, 2)
            wait(0.1)
            root.CFrame = root.CFrame - Vector3.new(0, 0, 2)
        end
    end
end

function toggleGhostMode()
    ghostMode = not ghostMode
    if ghostMode then
        character.Transparency = 1
        for _, v in pairs(character:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Transparency = 1
            end
        end
    else
        character.Transparency = 0
        for _, v in pairs(character:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Transparency = 0
            end
        end
    end
end

function togglePhase()
    phase = not phase
    if phase then
        root.CanCollide = false
    else
        root.CanCollide = true
    end
end

function toggleChaos()
    chaos = not chaos
    while chaos do
        wait(0.2)
        for _, v in pairs(players:GetPlayers()) do
            if v ~= player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                v.Character.HumanoidRootPart.CFrame = CFrame.new(
                    math.random(-1000, 1000),
                    math.random(0, 500),
                    math.random(-1000, 1000)
                )
            end
        end
    end
end

-- ОТКРЫТИЕ ПО HOME
userInput.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Home then
        menuOpen = not menuOpen
        screen.Enabled = menuOpen
        if menuOpen then
            updateContent(currentTab)
        end
    end
end)

-- ЗАПУСК
updateContent("ГЛАВНАЯ")
print("MaroBlack ULTIMATE v6.0 ЗАГРУЖЕН | Нажми HOME")
print("by: @cwzxcc (tg)")
