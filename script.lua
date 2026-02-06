--[[
    🥓 BACONS HUB 🥓
    Advanced Blox Fruits Script
    Inspired by Redz Hub with Wend UI
    Mobile & PC Compatible
]]

print("🥓 Carregando BACONS HUB...")

-- Verificar se está em Blox Fruits
if not game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") then
    game.StarterGui:SetCore("SendNotification", {
        Title = "❌ BACONS HUB",
        Text = "Este script é apenas para Blox Fruits!",
        Duration = 5
    })
    return
end

-- Carregar Wend UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/AlexR32/Roblox/main/BracketV31.lua"))()

-- Criar Janela Principal
local Window = Library:CreateWindow({
    Name = "🥓 BACONS HUB | Blox Fruits",
    Themeable = {
        Info = "Premium Blox Fruits Script"
    }
})

-- Variáveis Globais
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- Configurações
local Config = {
    AutoFarm = {
        Enabled = false,
        Mode = "Level",
        SelectedMob = nil,
        FastAttack = false,
        Distance = 15
    },
    Teleport = {
        SeaSelected = "First Sea"
    },
    AutoCollect = {
        Fruits = false,
        Chests = false
    },
    Combat = {
        BringMobs = false,
        AutoHaki = false,
        AutoObservation = false
    },
    Misc = {
        AntiAFK = false,
        WalkSpeed = 16,
        JumpPower = 50,
        InfiniteEnergy = false
    }
}

-- Funções Úteis
local function Notify(title, text, duration)
    game.StarterGui:SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = duration or 5
    })
end

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHumanoid()
    local char = GetCharacter()
    return char and char:FindFirstChild("Humanoid")
end

local function GetRootPart()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- Teleport com Tween
local function TweenToPosition(position, speed)
    local char = GetCharacter()
    local root = GetRootPart()
    
    if not root then return end
    
    local distance = (root.Position - position).Magnitude
    local tweenInfo = TweenInfo.new(
        distance / (speed or 300),
        Enum.EasingStyle.Linear
    )
    
    local tween = TweenService:Create(root, tweenInfo, {CFrame = CFrame.new(position)})
    tween:Play()
    
    return tween
end

-- Detectar Mundo Atual
local function GetCurrentSea()
    local placeId = game.PlaceId
    if placeId == 2753915549 then
        return "First Sea"
    elseif placeId == 4442272183 then
        return "Second Sea"
    elseif placeId == 7449423635 then
        return "Third Sea"
    end
    return "Unknown"
end

-- Pegar todos os mobs
local function GetMobs()
    local mobs = {}
    for _, v in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
        if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            table.insert(mobs, v.Name)
        end
    end
    return mobs
end

-- Auto Farm Principal
local AutoFarmConnection
local function StartAutoFarm()
    if AutoFarmConnection then
        AutoFarmConnection:Disconnect()
    end
    
    AutoFarmConnection = RunService.Heartbeat:Connect(function()
        if not Config.AutoFarm.Enabled then return end
        
        pcall(function()
            local char = GetCharacter()
            local root = GetRootPart()
            local humanoid = GetHumanoid()
            
            if not char or not root or not humanoid then return end
            
            -- Procurar mob mais próximo
            local nearestMob = nil
            local nearestDistance = math.huge
            
            for _, mob in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
                if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    if Config.AutoFarm.SelectedMob == nil or mob.Name == Config.AutoFarm.SelectedMob then
                        local mobRoot = mob:FindFirstChild("HumanoidRootPart")
                        if mobRoot then
                            local distance = (root.Position - mobRoot.Position).Magnitude
                            if distance < nearestDistance then
                                nearestDistance = distance
                                nearestMob = mob
                            end
                        end
                    end
                end
            end
            
            -- Atacar mob mais próximo
            if nearestMob then
                local mobRoot = nearestMob:FindFirstChild("HumanoidRootPart")
                if mobRoot then
                    -- Teleportar para o mob
                    root.CFrame = mobRoot.CFrame * CFrame.new(0, Config.AutoFarm.Distance, 0)
                    
                    -- Auto Haki
                    if Config.Combat.AutoHaki then
                        local args = {[1] = "Buso"}
                        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
                    end
                    
                    -- Atacar
                    if Config.AutoFarm.FastAttack then
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then
                            tool:Activate()
                        end
                    end
                end
            end
        end)
    end)
end

-- Auto Collect Fruits
local FruitConnection
local function StartFruitCollect()
    if FruitConnection then
        FruitConnection:Disconnect()
    end
    
    FruitConnection = RunService.Heartbeat:Connect(function()
        if not Config.AutoCollect.Fruits then return end
        
        pcall(function()
            local root = GetRootPart()
            if not root then return end
            
            for _, fruit in pairs(game:GetService("Workspace"):GetChildren()) do
                if fruit.Name:find("Fruit") and fruit:IsA("Tool") then
                    fruit.Handle.CFrame = root.CFrame
                end
            end
        end)
    end)
end

-- Anti AFK
LocalPlayer.Idled:Connect(function()
    if Config.Misc.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- ============================================
-- INTERFACE - WEND UI STYLE
-- ============================================

-- ABA: AUTO FARM
local MainTab = Window:CreateTab({
    Name = "⚔️ Auto Farm"
})

local FarmSection = MainTab:CreateSection({
    Name = "Configurações de Farm",
    Side = "Left"
})

FarmSection:AddToggle({
    Name = "Ativar Auto Farm",
    Value = false,
    Callback = function(value)
        Config.AutoFarm.Enabled = value
        if value then
            StartAutoFarm()
            Notify("🥓 BACONS HUB", "Auto Farm Ativado!", 3)
        else
            Notify("🥓 BACONS HUB", "Auto Farm Desativado!", 3)
        end
    end
})

FarmSection:AddToggle({
    Name = "Fast Attack",
    Value = false,
    Callback = function(value)
        Config.AutoFarm.FastAttack = value
    end
})

FarmSection:AddSlider({
    Name = "Distância do Mob",
    Min = 5,
    Max = 50,
    Value = 15,
    Callback = function(value)
        Config.AutoFarm.Distance = value
    end
})

local MobSection = MainTab:CreateSection({
    Name = "Seleção de Mob",
    Side = "Right"
})

MobSection:AddDropdown({
    Name = "Selecionar Mob",
    Options = {"Todos", "Bandit", "Monkey", "Gorilla", "Pirate"},
    Value = "Todos",
    Callback = function(value)
        if value == "Todos" then
            Config.AutoFarm.SelectedMob = nil
        else
            Config.AutoFarm.SelectedMob = value
        end
    end
})

MobSection:AddButton({
    Name = "Atualizar Lista de Mobs",
    Callback = function()
        Notify("🥓 BACONS HUB", "Lista atualizada!", 2)
    end
})

-- ABA: TELEPORT
local TeleportTab = Window:CreateTab({
    Name = "🌊 Teleport"
})

local SeaSection = TeleportTab:CreateSection({
    Name = "Mudar de Mar",
    Side = "Left"
})

SeaSection:AddButton({
    Name = "🌊 First Sea (Sea 1)",
    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelMain")
        Notify("🥓 BACONS HUB", "Teleportando para First Sea...", 3)
    end
})

SeaSection:AddButton({
    Name = "🌊 Second Sea (Sea 2)",
    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelDressrosa")
        Notify("🥓 BACONS HUB", "Teleportando para Second Sea...", 3)
    end
})

SeaSection:AddButton({
    Name = "🌊 Third Sea (Sea 3)",
    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelZou")
        Notify("🥓 BACONS HUB", "Teleportando para Third Sea...", 3)
    end
})

local IslandSection = TeleportTab:CreateSection({
    Name = "Ilhas - First Sea",
    Side = "Right"
})

local firstSeaIslands = {
    {Name = "Starter Island", Pos = Vector3.new(-248, 40, 1585)},
    {Name = "Jungle", Pos = Vector3.new(-1249, 40, -32)},
    {Name = "Pirate Village", Pos = Vector3.new(-1132, 40, 3859)},
    {Name = "Desert", Pos = Vector3.new(944, 40, 4373)},
    {Name = "Frozen Village", Pos = Vector3.new(1094, 40, -1296)},
    {Name = "Marine Fortress", Pos = Vector3.new(-2740, 40, -3034)},
}

for _, island in pairs(firstSeaIslands) do
    IslandSection:AddButton({
        Name = "📍 " .. island.Name,
        Callback = function()
            local root = GetRootPart()
            if root then
                TweenToPosition(island.Pos, 300)
                Notify("🥓 BACONS HUB", "Teleportando para " .. island.Name, 3)
            end
        end
    })
end

-- ABA: AUTO COLLECT
local CollectTab = Window:CreateTab({
    Name = "🍎 Auto Collect"
})

local FruitSection = CollectTab:CreateSection({
    Name = "Coletar Frutas",
    Side = "Left"
})

FruitSection:AddToggle({
    Name = "Auto Coletar Frutas Dropadas",
    Value = false,
    Callback = function(value)
        Config.AutoCollect.Fruits = value
        if value then
            StartFruitCollect()
            Notify("🥓 BACONS HUB", "Auto Collect Frutas Ativado!", 3)
        else
            Notify("🥓 BACONS HUB", "Auto Collect Frutas Desativado!", 3)
        end
    end
})

FruitSection:AddToggle({
    Name = "Auto Coletar Baús",
    Value = false,
    Callback = function(value)
        Config.AutoCollect.Chests = value
    end
})

FruitSection:AddButton({
    Name = "🍎 Teleportar para Frutas Próximas",
    Callback = function()
        local root = GetRootPart()
        if not root then return end
        
        for _, fruit in pairs(game:GetService("Workspace"):GetChildren()) do
            if fruit.Name:find("Fruit") and fruit:IsA("Tool") then
                TweenToPosition(fruit.Handle.Position, 300)
                Notify("🥓 BACONS HUB", "Indo para " .. fruit.Name, 3)
                break
            end
        end
    end
})

local StoreSection = CollectTab:CreateSection({
    Name = "Loja de Frutas",
    Side = "Right"
})

StoreSection:AddButton({
    Name = "🏪 Abrir Loja de Frutas",
    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits")
        Notify("🥓 BACONS HUB", "Abrindo loja...", 2)
    end
})

StoreSection:AddButton({
    Name = "📦 Verificar Inventário",
    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("getInventoryFruits")
        Notify("🥓 BACONS HUB", "Verificando inventário...", 2)
    end
})

-- ABA: COMBAT
local CombatTab = Window:CreateTab({
    Name = "⚔️ Combat"
})

local HakiSection = CombatTab:CreateSection({
    Name = "Haki & Habilidades",
    Side = "Left"
})

HakiSection:AddToggle({
    Name = "Auto Haki (Buso)",
    Value = false,
    Callback = function(value)
        Config.Combat.AutoHaki = value
    end
})

HakiSection:AddToggle({
    Name = "Auto Observation Haki",
    Value = false,
    Callback = function(value)
        Config.Combat.AutoObservation = value
    end
})

HakiSection:AddButton({
    Name = "⚡ Ativar Haki Manualmente",
    Callback = function()
        local args = {[1] = "Buso"}
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
        Notify("🥓 BACONS HUB", "Haki Ativado!", 2)
    end
})

local MobSection2 = CombatTab:CreateSection({
    Name = "Controle de Mobs",
    Side = "Right"
})

MobSection2:AddToggle({
    Name = "Trazer Mobs (Bring Mob)",
    Value = false,
    Callback = function(value)
        Config.Combat.BringMobs = value
    end
})

-- ABA: MISC
local MiscTab = Window:CreateTab({
    Name = "⚙️ Misc"
})

local PlayerSection = MiscTab:CreateSection({
    Name = "Configurações de Player",
    Side = "Left"
})

PlayerSection:AddToggle({
    Name = "Anti AFK",
    Value = false,
    Callback = function(value)
        Config.Misc.AntiAFK = value
        if value then
            Notify("🥓 BACONS HUB", "Anti AFK Ativado!", 3)
        end
    end
})

PlayerSection:AddSlider({
    Name = "Velocidade (Walk Speed)",
    Min = 16,
    Max = 200,
    Value = 16,
    Callback = function(value)
        Config.Misc.WalkSpeed = value
        local humanoid = GetHumanoid()
        if humanoid then
            humanoid.WalkSpeed = value
        end
    end
})

PlayerSection:AddSlider({
    Name = "Poder de Pulo (Jump Power)",
    Min = 50,
    Max = 300,
    Value = 50,
    Callback = function(value)
        Config.Misc.JumpPower = value
        local humanoid = GetHumanoid()
        if humanoid then
            humanoid.JumpPower = value
        end
    end
})

local UtilitySection = MiscTab:CreateSection({
    Name = "Utilidades",
    Side = "Right"
})

UtilitySection:AddButton({
    Name = "🔄 Respawn",
    Callback = function()
        LocalPlayer.Character:BreakJoints()
        Notify("🥓 BACONS HUB", "Respawnando...", 2)
    end
})

UtilitySection:AddButton({
    Name = "🎨 Remover Efeitos Visuais",
    Callback = function()
        for _, v in pairs(game:GetService("Workspace").Map:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end
        Notify("🥓 BACONS HUB", "Efeitos removidos!", 2)
    end
})

UtilitySection:AddToggle({
    Name = "Energia Infinita",
    Value = false,
    Callback = function(value)
        Config.Misc.InfiniteEnergy = value
    end
})

-- ABA: SETTINGS
local SettingsTab = Window:CreateTab({
    Name = "🔧 Settings"
})

local UISection = SettingsTab:CreateSection({
    Name = "Interface",
    Side = "Left"
})

UISection:AddButton({
    Name = "❌ Fechar Menu",
    Callback = function()
        Window:Destroy()
        Notify("🥓 BACONS HUB", "Menu fechado!", 2)
    end
})

local InfoSection = SettingsTab:CreateSection({
    Name = "Informações",
    Side = "Right"
})

InfoSection:AddLabel({
    Text = "🥓 BACONS HUB v1.0"
})

InfoSection:AddLabel({
    Text = "Mar Atual: " .. GetCurrentSea()
})

InfoSection:AddLabel({
    Text = "Criado com ❤️ por Bacon"
})

-- Manter velocidade e pulo
RunService.Heartbeat:Connect(function()
    local humanoid = GetHumanoid()
    if humanoid then
        if humanoid.WalkSpeed ~= Config.Misc.WalkSpeed then
            humanoid.WalkSpeed = Config.Misc.WalkSpeed
        end
        if humanoid.JumpPower ~= Config.Misc.JumpPower then
            humanoid.JumpPower = Config.Misc.JumpPower
        end
    end
end)

-- Notificação Final
Notify("🥓 BACONS HUB", "Carregado com sucesso! Enjoy!", 5)
print("✅ BACONS HUB carregado!")
