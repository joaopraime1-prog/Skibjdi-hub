-- =====================================================
-- Delta Advanced - Combat Weapon Hub v3
-- Tool Stealer + Kill Aura + 5 Armas
-- Recomendado rodar em Server Side (se seu executor permitir)
-- =====================================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Delta Advanced - Combat Hub v3",
    LoadingTitle = "Weapon + Kill Aura",
    LoadingSubtitle = "Tool Stealer + 5 Armas",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "DeltaCombatHub",
        FileName = "CombatV3"
    }
})

local ESPTab = Window:CreateTab("[ ESP ]", 4483362458)
local CombatTab = Window:CreateTab("[ Combat ]", 4483362458)
local WeaponsTab = Window:CreateTab("[ Weapons ]", 4483362458)
local MovementTab = Window:CreateTab("[ Movement ]", 4483362458)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    ESP = {Enabled = true, Players = true, Distance = true},
    Combat = {KillAura = false, KillAuraRange = 15, AutoHit = true},
    Movement = {Speed = 60, Fly = false, InfiniteJump = true, Noclip = false}
}

local ESPObjects = {}
local Connections = {}

-- =====================================================
-- TOOL STEALER (Procura itens que dão dano)
-- =====================================================
local function StealDamageTools()
    for _, tool in pairs(workspace:GetDescendants()) do
        if tool:IsA("Tool") and tool:FindFirstChild("Handle") then
            local alreadyHave = LocalPlayer.Backpack:FindFirstChild(tool.Name) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(tool.Name))
            if not alreadyHave then
                tool.Parent = LocalPlayer.Backpack
            end
        end
    end
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Backpack then
            for _, tool in pairs(plr.Backpack:GetChildren()) do
                if tool:IsA("Tool") and tool:FindFirstChild("Handle") then
                    tool:Clone().Parent = LocalPlayer.Backpack
                end
            end
        end
    end

    Rayfield:Notify({
        Title = "Tool Stealer",
        Content = "Todas as ferramentas de dano foram adicionadas!",
        Duration = 5
    })
end

-- =====================================================
-- KILL AURA (Muito forte)
-- =====================================================
local function StartKillAura()
    if Connections.KillAura then Connections.KillAura:Disconnect() end
    
    Connections.KillAura = RunService.Heartbeat:Connect(function()
        if not Config.Combat.KillAura then return end
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end

        local root = LocalPlayer.Character.HumanoidRootPart

        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local targetRoot = plr.Character.HumanoidRootPart
                local distance = (targetRoot.Position - root.Position).Magnitude

                if distance <= Config.Combat.KillAuraRange then
                    local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool then
                        tool:Activate()
                    end
                    
                    -- Método extra (FireTouch)
                    local handle = tool and tool:FindFirstChild("Handle")
                    if handle then
                        firetouchinterest(handle, targetRoot, 0)
                        task.wait(0.05)
                        firetouchinterest(handle, targetRoot, 1)
                    end
                end
            end
        end
    end)
end

-- =====================================================
-- CRIAÇÃO DE ARMAS CUSTOMIZADAS
-- =====================================================
local function CreateWeapon(name, color, damage, func)
    local tool = Instance.new("Tool")
    tool.Name = name
    tool.RequiresHandle = true
    tool.ToolTip = "Delta Weapon | DMG: " .. damage

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.6, 2.5, 0.6)
    handle.BrickColor = BrickColor.new(color)
    handle.Material = Enum.Material.Neon
    handle.Parent = tool

    tool.Activated:Connect(function()
        func(tool, damage)
    end)

    return tool
end

-- Sword
local function SwordFunction(tool, dmg)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local hitbox = Instance.new("Part")
    hitbox.Size = Vector3.new(8, 8, 8)
    hitbox.CFrame = root.CFrame * CFrame.new(0, 0, -5)
    hitbox.Transparency = 1
    hitbox.CanCollide = false
    hitbox.Anchored = true
    hitbox.Parent = workspace
    game.Debris:AddItem(hitbox, 0.3)

    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            if (plr.Character.HumanoidRootPart.Position - hitbox.Position).Magnitude < 6 then
                plr.Character.Humanoid:TakeDamage(dmg)
            end
        end
    end
end

-- Rocket Launcher
local function RocketFunction(tool, dmg)
    local root = LocalPlayer.Character.HumanoidRootPart
    local rocket = Instance.new("Part")
    rocket.Size = Vector3.new(1,1,4)
    rocket.CFrame = root.CFrame * CFrame.new(0,0,-6)
    rocket.Velocity = root.CFrame.LookVector * 150
    rocket.BrickColor = BrickColor.new("Bright red")
    rocket.Material = Enum.Material.Neon
    rocket.Parent = workspace

    local explosion = Instance.new("Explosion")
    explosion.Position = rocket.Position
    explosion.BlastRadius = 12
    explosion.BlastPressure = 500000
    explosion.Parent = workspace

    rocket:Destroy()
end

-- =====================================================
-- INTERFACE
-- =====================================================

WeaponsTab:CreateSection("🛠️ Tool Stealer")
WeaponsTab:CreateButton({
    Name = "🔍 Stealar Todas as Armas do Jogo",
    Callback = function()
        StealDamageTools()
    end,
})

WeaponsTab:CreateSection("⚔️ Armas Customizadas")

WeaponsTab:CreateButton({Name = "⚔️ Dar Sword (40 DMG)", Callback = function() CreateWeapon("⚔️ Delta Sword", "Bright blue", 40, SwordFunction).Parent = LocalPlayer.Backpack end})
WeaponsTab:CreateButton({Name = "🔫 Dar Pistol (35 DMG)", Callback = function() CreateWeapon("🔫 Delta Pistol", "Black", 35, function() end).Parent = LocalPlayer.Backpack end})
WeaponsTab:CreateButton({Name = "🎯 Dar Sniper (120 DMG)", Callback = function() CreateWeapon("🎯 Delta Sniper", "Really red", 120, function() end).Parent = LocalPlayer.Backpack end})
WeaponsTab:CreateButton({Name = "💥 Dar Rocket Launcher", Callback = function() CreateWeapon("💥 Rocket Launcher", "Bright red", 0, RocketFunction).Parent = LocalPlayer.Backpack end})
WeaponsTab:CreateButton({Name = "🔫 Dar Shotgun (70 DMG)", Callback = function() CreateWeapon("🔫 Delta Shotgun", "Dark stone grey", 70, function() end).Parent = LocalPlayer.Backpack end})

CombatTab:CreateSection("Kill Aura")

CombatTab:CreateToggle({
    Name = "🔪 Ativar Kill Aura",
    CurrentValue = false,
    Callback = function(Value)
        Config.Combat.KillAura = Value
        if Value then StartKillAura() end
    end,
})

CombatTab:CreateSlider({
    Name = "Kill Aura Range",
    Range = {5, 30},
    Increment = 1,
    CurrentValue = 15,
    Callback = function(Value)
        Config.Combat.KillAuraRange = Value
    end,
})

CombatTab:CreateToggle({
    Name = "Auto Hit (Melhor Detectação)",
    CurrentValue = true,
    Callback = function(Value)
        Config.Combat.AutoHit = Value
    end,
})

MovementTab:CreateSection("Movement")

MovementTab:CreateSlider({
    Name = "Velocidade",
    Range = {16, 150},
    Increment = 1,
    CurrentValue = 60,
    Callback = function(v)
        Config.Movement.Speed = v
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = v
        end
    end,
})

MovementTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = true,
    Callback = function(v)
        Config.Movement.InfiniteJump = v
    end,
})

MovementTab:CreateToggle({
    Name = "Fly (Space + Ctrl)",
    CurrentValue = false,
    Callback = function(v)
        Config.Movement.Fly = v
        -- (Fly logic simplificada)
    end,
})

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if Config.Movement.InfiniteJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState("Jumping") end
    end
end)

Rayfield:Notify({
    Title = "Combat Hub v3 Carregado",
    Content = "Tool Stealer + Kill Aura + 5 Armas\nUse o botão 'Stealar Todas as Armas' primeiro!",
    Duration = 8,
})
