-- Delta_Monster2D.lua
-- Полный скрипт для Delta Executor с GUI-меню и 2D-монстром для всех игроков

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- Переменные состояния
local MonsterModel = nil
local IsMonster = false
local OriginalParts = {}

-- Функция создания 2D-монстра (привязывается к игроку)
local function CreateMonster()
    local char = Player.Character
    if not char then return end
    
    -- Удаляем старого монстра
    if MonsterModel then
        MonsterModel:Destroy()
        MonsterModel = nil
    end
    
    local humanoidRoot = char:FindFirstChild("HumanoidRootPart")
    if not humanoidRoot then return end
    
    -- Сохраняем оригинальные части для возврата
    OriginalParts = {}
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") then
            OriginalParts[part] = part.Transparency
            part.Transparency = 1 -- делаем невидимым
        end
    end
    
    -- Создаём модель монстра
    local monster = Instance.new("Model")
    monster.Name = "2D_Monster"
    monster.Parent = Workspace
    
    -- Тело (плоский квадрат)
    local torso = Instance.new("Part")
    torso.Size = Vector3.new(3, 4, 0.2)
    torso.Position = humanoidRoot.Position + Vector3.new(0, 2, 0)
    torso.BrickColor = BrickColor.new("Really black")
    torso.Material = Enum.Material.Neon
    torso.Anchored = false
    torso.CanCollide = true
    torso.Transparency = 0
    torso.Name = "Torso"
    torso.Parent = monster
    
    -- Голова
    local head = Instance.new("Part")
    head.Size = Vector3.new(1.8, 1.8, 0.2)
    head.Position = torso.Position + Vector3.new(0, 2.6, 0)
    head.BrickColor = BrickColor.new("Dark red")
    head.Material = Enum.Material.Neon
    head.Anchored = false
    head.CanCollide = true
    head.Transparency = 0
    head.Name = "Head"
    head.Parent = monster
    
    -- Глаза (белые)
    for i, offset in ipairs({-0.6, 0.6}) do
        local eye = Instance.new("Part")
        eye.Size = Vector3.new(0.5, 0.5, 0.2)
        eye.Position = head.Position + Vector3.new(offset, 0.2, 0.15)
        eye.BrickColor = BrickColor.new("White")
        eye.Material = Enum.Material.Neon
        eye.Anchored = false
        eye.CanCollide = false
        eye.Transparency = 0
        eye.Name = "Eye" .. i
        eye.Parent = monster
        
        -- Зрачок (красный)
        local pupil = Instance.new("Part")
        pupil.Size = Vector3.new(0.25, 0.25, 0.2)
        pupil.Position = eye.Position + Vector3.new(0, 0, 0.15)
        pupil.BrickColor = BrickColor.new("Bright red")
        pupil.Material = Enum.Material.Neon
        pupil.Anchored = false
        pupil.CanCollide = false
        pupil.Transparency = 0
        pupil.Name = "Pupil" .. i
        pupil.Parent = monster
        
        -- Сварка глаза к голове
        local weldEye = Instance.new("Weld")
        weldEye.Part0 = head
        weldEye.Part1 = eye
        weldEye.C0 = CFrame.new(offset, 0.2, 0.15)
        weldEye.Parent = head
        
        local weldPupil = Instance.new("Weld")
        weldPupil.Part0 = eye
        weldPupil.Part1 = pupil
        weldPupil.C0 = CFrame.new(0, 0, 0.15)
        weldPupil.Parent = eye
    end
    
    -- Руки (плоские палки)
    for i, offset in ipairs({-1.9, 1.9}) do
        local arm = Instance.new("Part")
        arm.Size = Vector3.new(0.3, 2.5, 0.2)
        arm.Position = torso.Position + Vector3.new(offset, 0.5, 0)
        arm.BrickColor = BrickColor.new("Dark grey")
        arm.Material = Enum.Material.Neon
        arm.Anchored = false
        arm.CanCollide = true
        arm.Transparency = 0
        arm.Name = "Arm" .. i
        arm.Parent = monster
        
        local hand = Instance.new("Part")
        hand.Size = Vector3.new(0.7, 0.7, 0.2)
        hand.Position = arm.Position + Vector3.new(0, -1.5, 0)
        hand.BrickColor = BrickColor.new("Dark grey")
        hand.Material = Enum.Material.Neon
        hand.Anchored = false
        hand.CanCollide = true
        hand.Transparency = 0
        hand.Name = "Hand" .. i
        hand.Parent = monster
        
        local weldArm = Instance.new("Weld")
        weldArm.Part0 = torso
        weldArm.Part1 = arm
        weldArm.C0 = CFrame.new(offset, 0.5, 0)
        weldArm.Parent = torso
        
        local weldHand = Instance.new("Weld")
        weldHand.Part0 = arm
        weldHand.Part1 = hand
        weldHand.C0 = CFrame.new(0, -1.5, 0)
        weldHand.Parent = arm
    end
    
    -- Ноги
    for i, offset in ipairs({-0.8, 0.8}) do
        local leg = Instance.new("Part")
        leg.Size = Vector3.new(0.5, 2, 0.2)
        leg.Position = torso.Position + Vector3.new(offset, -2.5, 0)
        leg.BrickColor = BrickColor.new("Dark grey")
        leg.Material = Enum.Material.Neon
        leg.Anchored = false
        leg.CanCollide = true
        leg.Transparency = 0
        leg.Name = "Leg" .. i
        leg.Parent = monster
        
        local weldLeg = Instance.new("Weld")
        weldLeg.Part0 = torso
        weldLeg.Part1 = leg
        weldLeg.C0 = CFrame.new(offset, -2.5, 0)
        weldLeg.Parent = torso
    end
    
    -- Привязываем монстра к игроку (через Weld к HumanoidRootPart)
    local rootWeld = Instance.new("Weld")
    rootWeld.Part0 = humanoidRoot
    rootWeld.Part1 = torso
    rootWeld.C0 = CFrame.new(0, 2, 0)
    rootWeld.Parent = torso
    
    -- Сохраняем монстра
    MonsterModel = monster
    IsMonster = true
    
    -- Звук превращения (локально для всех через SoundService)
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9120271354"
    sound.Volume = 1
    sound.Parent = SoundService
    sound:Play()
    game:GetService("Debris"):AddItem(sound, 3)
    
    -- Анимация появления (мерцание)
    for i = 1, 8 do
        task.wait(0.08)
        for _, part in ipairs(monster:GetChildren()) do
            if part:IsA("BasePart") then
                part.Transparency = (i % 2 == 0) and 0.3 or 0
            end
        end
    end
    for _, part in ipairs(monster:GetChildren()) do
        if part:IsA("BasePart") then
            part.Transparency = 0
        end
    end
    
    -- Автоматическое движение глаз (зрачки следят за ближайшим игроком)
    coroutine.wrap(function()
        while IsMonster and MonsterModel do
            task.wait(0.3)
            local target = nil
            local minDist = math.huge
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= Player and plr.Character then
                    local root = plr.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        local dist = (root.Position - humanoidRoot.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            target = root
                        end
                    end
                end
            end
            if target then
                local dir = (target.Position - humanoidRoot.Position).Unit
                local angle = math.atan2(dir.X, dir.Z)
                for _, pupil in ipairs(monster:GetChildren()) do
                    if pupil.Name:match("Pupil") then
                        local eye = pupil.Parent
                        if eye then
                            local offset = Vector3.new(math.sin(angle) * 0.3, math.cos(angle) * 0.2, 0.15)
                            pupil.CFrame = eye.CFrame * CFrame.new(offset)
                        end
                    end
                end
            end
        end
    end)()
    
    return monster
end

-- Функция возврата в человека
local function RevertToHuman()
    if MonsterModel then
        MonsterModel:Destroy()
        MonsterModel = nil
    end
    IsMonster = false
    
    local char = Player.Character
    if char then
        for part, transparency in pairs(OriginalParts) do
            if part and part.Parent then
                part.Transparency = transparency
            end
        end
    end
    OriginalParts = {}
    
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9120276890"
    sound.Volume = 0.5
    sound.Parent = SoundService
    sound:Play()
    game:GetService("Debris"):AddItem(sound, 2)
end

-- --- GUI МЕНЮ (полностью рабочий интерфейс) ---
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MonsterGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = Player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 340)
frame.Position = UDim2.new(0.5, -140, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(15, 0, 25)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 3
frame.BorderColor3 = Color3.fromRGB(255, 0, 50)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🔴 2D МОНСТР"
title.TextColor3 = Color3.fromRGB(255, 30, 30)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Кнопка "Стать монстром"
local btnMonster = Instance.new("TextButton")
btnMonster.Size = UDim2.new(0.8, 0, 0, 55)
btnMonster.Position = UDim2.new(0.1, 0, 0.25, 10)
btnMonster.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
btnMonster.Text = "🔥 СТАТЬ МОНСТРОМ"
btnMonster.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMonster.TextScaled = true
btnMonster.Font = Enum.Font.GothamBold
btnMonster.BorderSizePixel = 0
btnMonster.Parent = frame

-- Кнопка "Вернуться"
local btnRevert = Instance.new("TextButton")
btnRevert.Size = UDim2.new(0.8, 0, 0, 55)
btnRevert.Position = UDim2.new(0.1, 0, 0.5, 10)
btnRevert.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
btnRevert.Text = "👤 ВЕРНУТЬСЯ"
btnRevert.TextColor3 = Color3.fromRGB(200, 200, 200)
btnRevert.TextScaled = true
btnRevert.Font = Enum.Font.GothamBold
btnRevert.BorderSizePixel = 0
btnRevert.Parent = frame

-- Индикатор статуса
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 40)
status.Position = UDim2.new(0, 0, 0.75, 10)
status.BackgroundTransparency = 1
status.Text = "Статус: Человек"
status.TextColor3 = Color3.fromRGB(0, 255, 100)
status.TextScaled = true
status.Font = Enum.Font.GothamBold
status.Parent = frame

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = frame

closeBtn.MouseButton1Click:Connect(function()
    screenGui.Enabled = false
end)

-- Обработчики
btnMonster.MouseButton1Click:Connect(function()
    if IsMonster then
        RevertToHuman()
        task.wait(0.2)
    end
    CreateMonster()
    status.Text = "Статус: 🟢 МОНСТР"
    status.TextColor3 = Color3.fromRGB(255, 0, 0)
end)

btnRevert.MouseButton1Click:Connect(function()
    RevertToHuman()
    status.Text = "Статус: Человек"
    status.TextColor3 = Color3.fromRGB(0, 255, 100)
end)

-- Горячая клавиша "M" для быстрого переключения
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.M then
        if IsMonster then
            btnRevert:TriggerClick()
        else
            btnMonster:TriggerClick()
        end
    end
end)

-- Очистка при смерти/респавне
Player.CharacterAdded:Connect(function()
    if IsMonster then
        task.wait(1)
        CreateMonster()
    end
end)

print("[Vor] Delta 2D Monster Menu загружен. Нажми M для переключения.")
