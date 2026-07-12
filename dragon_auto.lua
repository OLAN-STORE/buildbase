-- ==============================================
-- 🔥 DRAGON AUTO-SWITCH FARM - BLOX FRUITS 🔥
-- ==============================================
-- Executor : Delta / Hydrogen / Arceus X
-- Version : Dragon V1 (Full Menu + Auto Switch)
-- Fitur : Auto Farm, Auto Switch, Auto Haki, dll
-- ==============================================

-- ==============================================
-- [1] LOAD LIBRARY BUAT MENU
-- ==============================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/7kafe/UI-Library/main/Library.lua"))()

-- ==============================================
-- [2] SETUP VARIABLE GLOBAL
-- ==============================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")

local Dragon = {
    Settings = {
        AutoFarm = false,
        AutoSwitch = true,
        FarmMode = "Fruit", -- Fruit / Sword / Auto
        AutoHaki = false,
        AutoStats = false,
        AutoCollect = false,
        AntiAFK = false,
        TargetDistance = 1000,
        SwitchDelay = 2, -- delay sebelum ganti weapon (detik)
        CurrentWeapon = "Fruit",
        FarmedCount = 0
    },
    NPCs = {},
    Weapons = {
        Fruit = {},
        Sword = {}
    }
}

-- ==============================================
-- [3] FUNCTION: CEK WEAPON
-- ==============================================
local function getCurrentWeapon()
    local char = player.Character
    if not char then return "Unknown" end
    
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return "None" end
    
    local name = tool.Name:lower()
    if name:find("sword") or name:find("blade") or name:find("katana") or name:find("cutlass") or name:find("saber") or name:find("pole") then
        return "Sword"
    elseif name:find("fruit") or name:find("buddha") or name:find("light") or name:find("flame") or name:find("ice") or name:find("dark") or name:find("dragon") or name:find("leopard") or name:find("venom") then
        return "Fruit"
    else
        return "Other"
    end
end

-- ==============================================
-- [4] FUNCTION: SWITCH WEAPON
-- ==============================================
local function switchWeapon(mode)
    local char = player.Character
    if not char then return false end
    
    -- Unequip semua tool dulu
    for _, tool in pairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            humanoid:UnequipTool(tool)
        end
    end
    
    wait(0.5)
    
    -- Cari weapon di backpack
    local backpack = player.Backpack
    local found = false
    
    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            local name = tool.Name:lower()
            
            if mode == "Sword" then
                if name:find("sword") or name:find("blade") or name:find("katana") or name:find("cutlass") or name:find("saber") then
                    humanoid:EquipTool(tool)
                    Dragon.Settings.CurrentWeapon = "Sword"
                    found = true
                    print("[DRAGON] ✅ Switch ke SWORD: " .. tool.Name)
                    break
                end
            elseif mode == "Fruit" then
                if name:find("fruit") or name:find("buddha") or name:find("light") or name:find("flame") or name:find("ice") or name:find("dark") or name:find("dragon") then
                    humanoid:EquipTool(tool)
                    Dragon.Settings.CurrentWeapon = "Fruit"
                    found = true
                    print("[DRAGON] ✅ Switch ke FRUIT: " .. tool.Name)
                    break
                end
            end
        end
    end
    
    -- Fallback: kalo ga ketemu, coba equip apapun yang ada
    if not found then
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                humanoid:EquipTool(tool)
                print("[DRAGON] ⚠️ Fallback equip: " .. tool.Name)
                break
            end
        end
    end
    
    return found
end

-- ==============================================
-- [5] FUNCTION: DAPATIN NPC TERDEKAT
-- ==============================================
local function getNearestNPC()
    local char = player.Character
    if not char then return nil end
    
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    
    local nearest = nil
    local nearestDist = Dragon.Settings.TargetDistance
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local hum = v:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                -- Cek apakah itu NPC (bukan player)
                if not v:FindFirstChild("Player") then
                    local part = v:FindFirstChild("HumanoidRootPart")
                    if part then
                        local dist = (part.Position - root.Position).Magnitude
                        if dist < nearestDist then
                            nearest = v
                            nearestDist = dist
                        end
                    end
                end
            end
        end
    end
    
    return nearest
end

-- ==============================================
-- [6] FUNCTION: AUTO FARM ENGINE
-- ==============================================
local function autoFarm()
    if not Dragon.Settings.AutoFarm then return end
    
    local char = player.Character
    if not char then return end
    
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    -- Cek weapon dan switch kalo perlu
    local currentWeapon = getCurrentWeapon()
    local targetMode = Dragon.Settings.FarmMode
    
    if Dragon.Settings.AutoSwitch then
        if targetMode == "Auto" then
            -- Auto mode: cek NPC, kalo boss pake Fruit, kalo biasa pake Sword
            local npc = getNearestNPC()
            if npc then
                local npcName = npc.Name:lower()
                if npcName:find("boss") or npcName:find("king") or npcName:find("lord") or npcName:find("dragon") then
                    if currentWeapon ~= "Fruit" then
                        switchWeapon("Fruit")
                    end
                else
                    if currentWeapon ~= "Sword" then
                        switchWeapon("Sword")
                    end
                end
            end
        elseif targetMode == "Fruit" then
            if currentWeapon ~= "Fruit" then
                switchWeapon("Fruit")
            end
        elseif targetMode == "Sword" then
            if currentWeapon ~= "Sword" then
                switchWeapon("Sword")
            end
        end
    end
    
    -- Cari NPC target
    local target = getNearestNPC()
    if not target then
        print("[DRAGON] ❌ Tidak ada NPC di sekitar")
        return
    end
    
    local targetPart = target:FindFirstChild("HumanoidRootPart")
    if not targetPart then return end
    
    -- Gerak ke NPC
    root.CFrame = CFrame.new(targetPart.Position)
    wait(0.2)
    
    -- Attack NPC
    local hum = target:FindFirstChild("Humanoid")
    if hum and hum.Health > 0 then
        -- Coba pake remote attack
        for _, v in pairs(getconnections(game:GetService("ReplicatedStorage").RemoteEvent.OnClientEvent)) do
            v.Function("Attack")
        end
        -- Atau pake mouse click
        game:GetService("VirtualUser"):Button1Down(Vector2.new())
        wait(0.1)
        game:GetService("VirtualUser"):Button1Up(Vector2.new())
        
        Dragon.Settings.FarmedCount = Dragon.Settings.FarmedCount + 1
        print("[DRAGON] ⚔️ Farming " .. target.Name .. " (" .. Dragon.Settings.FarmedCount .. ")")
    end
end

-- ==============================================
-- [7] FUNCTION: ANTI AFK
-- ==============================================
local function antiAFK()
    if not Dragon.Settings.AntiAFK then return end
    
    local vuser = game:GetService("VirtualUser")
    vuser:Button2Down(Vector2.new())
    wait(0.1)
    vuser:Button2Up(Vector2.new())
end

-- ==============================================
-- [8] FUNCTION: AUTO COLLECT ITEMS
-- ==============================================
local function autoCollect()
    if not Dragon.Settings.AutoCollect then return end
    
    local char = player.Character
    if not char then return end
    
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Handle") then
            local dist = (v.Handle.Position - root.Position).Magnitude
            if dist < 50 then
                root.CFrame = CFrame.new(v.Handle.Position)
                wait(0.2)
                -- Collect item
                fireproximityprompt(v:FindFirstChildWhichIsA("ProximityPrompt"))
            end
        end
    end
end

-- ==============================================
-- [9] FUNCTION: AUTO STATS
-- ==============================================
local function autoStats()
    if not Dragon.Settings.AutoStats then return end
    
    local player = game.Players.LocalPlayer
    local stats = player:FindFirstChild("PlayerStats")
    if not stats then return end
    
    -- Auto upgrade ke stats tertentu
    -- Contoh: upgrade melee & defense
    local statPoints = stats:FindFirstChild("StatPoints")
    if statPoints and statPoints.Value > 0 then
        -- Cari remote buat upgrade
        for _, remote in pairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
            if remote.Name:find("Upgrade") or remote.Name:find("Stat") then
                remote:FireServer("Melee")
                break
            end
        end
    end
end

-- ==============================================
-- [10] SETUP MENU GUI
-- ==============================================
local Window = Library:CreateWindow("DRAGON AUTO FARM 🔥")
local MainTab = Window:CreateTab("⚙️ Main")
local CombatTab = Window:CreateTab("⚔️ Combat")
local UtilsTab = Window:CreateTab("🛠️ Utils")

-- MAIN TAB
MainTab:CreateToggle("Auto Farm", function(state)
    Dragon.Settings.AutoFarm = state
    print("[DRAGON] Auto Farm: " .. tostring(state))
end)

MainTab:CreateToggle("Auto Switch Weapon", function(state)
    Dragon.Settings.AutoSwitch = state
    print("[DRAGON] Auto Switch: " .. tostring(state))
end)

MainTab:CreateDropdown("Farm Mode", {"Fruit", "Sword", "Auto"}, function(selected)
    Dragon.Settings.FarmMode = selected
    print("[DRAGON] Farm Mode: " .. selected)
end)

MainTab:CreateSlider("Target Distance", 0, 2000, 1000, function(value)
    Dragon.Settings.TargetDistance = value
    print("[DRAGON] Target Distance: " .. value)
end)

MainTab:CreateButton("Switch to Fruit", function()
    switchWeapon("Fruit")
end)

MainTab:CreateButton("Switch to Sword", function()
    switchWeapon("Sword")
end)

-- COMBAT TAB
CombatTab:CreateToggle("Auto Haki", function(state)
    Dragon.Settings.AutoHaki = state
    print("[DRAGON] Auto Haki: " .. tostring(state))
end)

CombatTab:CreateToggle("Auto Stats", function(state)
    Dragon.Settings.AutoStats = state
    print("[DRAGON] Auto Stats: " .. tostring(state))
end)

CombatTab:CreateToggle("Auto Collect Items", function(state)
    Dragon.Settings.AutoCollect = state
    print("[DRAGON] Auto Collect: " .. tostring(state))
end)

CombatTab:CreateButton("Attack Nearest NPC", function()
    local npc = getNearestNPC()
    if npc then
        print("[DRAGON] Attack " .. npc.Name)
    end
end)

-- UTILS TAB
UtilsTab:CreateToggle("Anti AFK", function(state)
    Dragon.Settings.AntiAFK = state
    print("[DRAGON] Anti AFK: " .. tostring(state))
end)

UtilsTab:CreateButton("Kill All NPC", function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local hum = v:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                hum.Health = 0
            end
        end
    end
    print("[DRAGON] 💀 All NPC killed!")
end)

UtilsTab:CreateButton("Teleport to NPC", function()
    local npc = getNearestNPC()
    if npc then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(npc.HumanoidRootPart.Position)
            print("[DRAGON] 🌀 Teleport to " .. npc.Name)
        end
    end
end)

UtilsTab:CreateButton("Refresh Weapons", function()
    Dragon.Weapons.Fruit = {}
    Dragon.Weapons.Sword = {}
    for _, tool in pairs(player.Backpack:GetChildren()) do
        if tool:IsA("Tool") then
            local name = tool.Name:lower()
            if name:find("fruit") or name:find("buddha") or name:find("light") then
                table.insert(Dragon.Weapons.Fruit, tool.Name)
            elseif name:find("sword") or name:find("blade") then
                table.insert(Dragon.Weapons.Sword, tool.Name)
            end
        end
    end
    print("[DRAGON] 🔄 Weapons refreshed!")
end)

UtilsTab:CreateLabel("Farmed: 0")
UtilsTab:CreateLabel("Current Weapon: None")

-- ==============================================
-- [11] MAIN LOOP
-- ==============================================
local function mainLoop()
    while true do
        wait(1)
        
        -- Update label di menu
        local farmedLabel = UtilsTab:GetLabel("Farmed: 0")
        farmedLabel:SetText("Farmed: " .. Dragon.Settings.FarmedCount)
        
        local weaponLabel = UtilsTab:GetLabel("Current Weapon: None")
        weaponLabel:SetText("Current Weapon: " .. getCurrentWeapon())
        
        -- Jalanin function
        pcall(autoFarm)
        pcall(autoCollect)
        pcall(antiAFK)
        
        if Dragon.Settings.AutoHaki then
            -- Auto enable haki (sesuai game)
            pcall(function()
                game:GetService("ReplicatedStorage").RemoteEvent:FireServer("EnableHaki")
            end)
        end
        
        if Dragon.Settings.AutoStats then
            pcall(autoStats)
        end
    end
end

-- ==============================================
-- [12] START
-- ==============================================
print("========================================")
print("  🔥 DRAGON AUTO FARM ACTIVATED 🔥")
print("========================================")
print("  👑 Script by Dragon")
print("  📡 Version: V1 (Full Menu)")
print("  🚀 Menu loaded! Enjoy!")
print("========================================")

spawn(mainLoop)

-- ==============================================
-- Copyright © Dragon
-- ==============================================
