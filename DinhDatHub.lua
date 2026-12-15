--[[=====================================================================
    DinhDatHub   |   v1.0.0   |   Blox Fruits  (Update 30)
    ---------------------------------------------------------------------
    TÍNH NĂNG
      [Farm]     Auto Farm Level, Auto Quest, Bring Mob, Kill Aura,
                 Fast Attack, Auto Haki, Auto Chest, Auto Fruit,
                 Auto Mastery (Kiếm / Súng / Trái)
      [Vũ khí]   Auto Sword, Auto Gun, Auto Fruit + mua tay từng món
      [Tộc/Võ]   Auto Race, Auto Fighting Style + mua tay từng món
      [Khác]     Anti AFK, Auto Rejoin, Teleport, chọn mốc farm
    ---------------------------------------------------------------------
    CÁCH DÙNG
      1. Vào Blox Fruits, đợi load xong ở đảo đầu
      2. Mở executor -> dán toàn bộ file này -> Execute
      3. Bảng điều khiển hiện góc trái trên
      4. Bấm nút để bật/tắt. Kéo thanh tiêu đề để di chuyển.
         Phím tắt ẩn/hiện UI:  RightShift
    ---------------------------------------------------------------------
    GHI CHÚ
      - Đây là script client-side (chạy qua executor).
      - Tên remote / tên quest / toạ độ NPC nằm ở các bảng CONFIG
        phía dưới. Game update đổi tên thì sửa đúng ở đó.
      - Nếu một mốc quest không nhận được, script tự chuyển sang
        đánh quái gần nhất để không bị đứng farm.
=====================================================================--]]

--=====================================================================
-- 0. KHỞI TẠO
--=====================================================================
if not game:IsLoaded() then
    repeat task.wait() until game:IsLoaded()
end

local Players  = game:GetService("Players")
local RS       = game:GetService("ReplicatedStorage")
local WS       = game:GetService("Workspace")
local RunS     = game:GetService("RunService")
local Tween    = game:GetService("TweenService")
local VIM      = game:GetService("VirtualInputManager")
local UIS      = game:GetService("UserInputService")
local Teleport = game:GetService("TeleportService")

local Plr = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 60)
local CommF   = Remotes:WaitForChild("CommF_", 60)
local CommE   = Remotes:FindFirstChild("CommE")

--=====================================================================
-- 1. CONFIG  (sửa ở đây nếu game đổi tên)
--=====================================================================
local Cfg = {
    -- Farm
    AutoFarm      = false,
    AutoQuest     = true,
    BringMob      = true,
    KillAura      = true,
    FastAttack    = true,
    AutoHaki      = true,
    AutoChest     = false,
    AutoFruit     = false,

    -- Mastery
    MasterySword  = false,
    MasteryGun    = false,
    MasteryFruit  = false,

    -- Khác
    AntiAFK       = true,
    AutoRejoin    = false,

    -- Thông số
    FarmRange     = 60,     -- bán kính kéo quái / kill aura
    AttackDelay   = 0.08,   -- độ trễ mỗi lần chém
    BringDist     = 3,      -- khoảng cách kéo quái về người
    AutoBuyAll    = false,  -- tự mua hết kiếm/súng/võ khi đủ tiền
}

--=====================================================================
-- 2. BẢNG DỮ LIỆU QUEST THEO MỐC LEVEL
--    { level, tên quái, tên quest, id quest }
--=====================================================================
local QuestList = {
    {1,    "Bandit",         "BanditQuest",   1},
    {10,   "Monkey",         "JungleQuest",   1},
    {30,   "Brute",          "JungleQuest",   2},
    {60,   "Pirate",         "BuggyQuest",    1},
    {75,   "Brute",          "BuggyQuest",    2},
    {90,   "Pirate",         "BuggyQuest",    2},
    {120,  "Desert Bandit",  "DesertQuest",   1},
    {150,  "Desert Officer", "DesertQuest",   1},
    {180,  "Snow Bandit",    "SnowQuest",     1},
    {210,  "Snowman",        "SnowQuest",     2},
    {240,  "Frost Bandit",   "SnowQuest",     3},
    {300,  "Snowman",        "SnowQuest",     4},
    {375,  "Sea Soldier",    "SkyQuest",      1},
    {450,  "Sky Warrior",    "SkyQuest",      2},
    {525,  "Sky Bandit",     "SkyQuest",      3},
    {600,  "Marine",         "MarineQuest",   1},
    {700,  "Raider",         "MarineQuest",   2},
    {800,  "Mercenary",      "CitizenQuest",  1},
    {900,  "Pirate",         "PirateQuest",   1},
    {1000, "Marine",         "MarineQuest2",  1},
    {1100, "Reborn Skeleton", "CitizenQuest",  2},
    {1200, "Living Zombie",  "CitizenQuest",  3},
    {1300, "Demonic Soul",   "CitizenQuest",  4},
    {1400, "Posessed Mummy","CitizenQuest",  5},
    {1500, "Snow Lurker",    "SnowQuest",     5},
    {1600, "Arctic Warrior", "SnowQuest",     6},
    {1700, "Fishman",        "FishmanQuest",  1},
    {1800, "Fishman Raider", "FishmanQuest",  2},
    {1900, "Cursed Skeleton", "GhostQuest",    1},
    {2000, "Ghost",          "GhostQuest",     2},
    {2100, "Revenant",       "GhostQuest",     3},
    {2200, "Pirate",         "PirateQuest",    2},
    {2300, "Marine",         "MarineQuest3",   1},
    {2400, "Raider",         "MarineQuest3",   2},
    {2500, "Cursed Captain", "PirateQuest",    3},
    {2600, "Dark Warrior",   "PirateQuest",    4},
}

--=====================================================================
-- 3. DANH SÁCH MUA (remote + tên hiển thị)
--    Script thử nhiều chữ ký remote, cái nào ăn thì dùng cái đó.
--=====================================================================
local StyleList = {
    {Name = "Black Leg",       Remote = "BuyBlackLeg"},
    {Name = "Electro",         Remote = "BuyElectro"},
    {Name = "Fishman Karate",  Remote = "BuyFishmanKarate"},
    {Name = "Dragon Talon",    Remote = "BuyDragonTalon"},
    {Name = "Superhuman",      Remote = "BuySuperhuman"},
    {Name = "Death Step",      Remote = "BuyDeathStep"},
    {Name = "Sharkman Karate", Remote = "BuySharkmanKarate"},
    {Name = "Electric Claw",   Remote = "BuyElectricClaw"},
    {Name = "Sanguine Art",    Remote = "BuySanguineArt"},
    {Name = "Godhuman",        Remote = "BuyGodhuman"},
}

local HakiList = {
    {Name = "Buso (Haki)"},
    {Name = "Geppo",   Remote = "BuyHaki", Arg = "Geppo"},
    {Name = "Soru",    Remote = "BuyHaki", Arg = "Soru"},
    {Name = "Kenbunshoku", Remote = "BuyHaki", Arg = "Kenbunshoku"},
}

local SwordList = {
    "Katana", "Cutlass", "Iron Mace", "Bisento", "Dark Blade",
    "Dual Katana", "Pipe", "Saddi", "Shark Saw", "Wando",
    "Koko", "Midnight Blade", "True Triple Katana", "Rengoku",
    "Hallow Scythe", "Dark Dagger", "Serpent Bow",
}

local GunList = {
    "Slingshot", "Flintlock", "Musket", "Revolutionary Rifle",
    "Kabucha", "Cannon", "Bizarre Rifle", "Acidum Rifle",
    "Serpent Bow", "Dragonstorm", "Soul Guitar", "Bazooka",
}

local FruitList = {
    "Rocket", "Spin", "Spring", "Bomb", "Smoke", "Spike", "Flame",
    "Falcon", "Ice", "Sand", "Dark", "Diamond", "Light", "Rubber",
    "Barrier", "Ghost", "Magma", "Quake", "Buddha", "Love", "Spider",
    "Sound", "Phoenix", "Portal", "Rumble", "Pain", "Blizzard",
    "Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", "Venom",
    "Control", "Spirit", "Dragon", "Leopard", "Kitsune", "Yeti",
    "Gas", "Snow", "Bomb-Bomb",
}

--=====================================================================
-- 4. HÀM TIỆN ÍCH
--=====================================================================
local Hub = {}
Hub.Version = "1.0.0"
Hub.Config = Cfg
Hub.Quests = QuestList
Hub.Stats = { Kills = 0, Status = "Chờ lệnh" }
getgenv().DinhDatHub = Hub
_G.DinhDatHub = Hub

local function Char() return Plr.Character end
local function Root()
    local c = Plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function Hum()
    local c = Plr.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function Alive()
    local h = Hum()
    return h and h.Health > 0
end

local function TP(cf)
    local r = Root()
    if r then
        pcall(function() r.CFrame = cf end)
    end
end

local function TPpos(v3)
    TP(CFrame.new(v3))
end

local function dist(a, b)
    return (a - b).Magnitude
end

local function Notify(title, text, color)
    if Hub.Notify then
        pcall(Hub.Notify, title, text, color)
    end
end

local function GetLevel()
    local ok, lv = pcall(function()
        return Plr.Data.Level.Value
    end)
    if ok and type(lv) == "number" then return lv end
    return 1
end

local function GetBeli()
    local ok, b = pcall(function()
        return Plr.Data.Beli.Value
    end)
    if ok and type(b) == "number" then return b end
    return 0
end

-- lấy danh sách quái đang sống
local function GetEnemies()
    local list = {}
    local folder = WS:FindFirstChild("Enemies")
    local src = folder and folder:GetChildren() or WS:GetChildren()
    for _, v in ipairs(src) do
        if v:IsA("Model") then
            local hrp = v:FindFirstChild("HumanoidRootPart")
            local h = v:FindFirstChildOfClass("Humanoid")
            if hrp and h and h.Health > 0 then
                list[#list + 1] = v
            end
        end
    end
    return list
end

local function FindMob(name)
    local best, bestD = nil, math.huge
    local r = Root()
    for _, v in ipairs(GetEnemies()) do
        if v.Name == name then
            local d = r and dist(r.Position, v.HumanoidRootPart.Position) or 0
            if d < bestD then
                best, bestD = v, d
            end
        end
    end
    return best
end

local function FindNearestMob()
    local best, bestD = nil, math.huge
    local r = Root()
    if not r then return nil end
    for _, v in ipairs(GetEnemies()) do
        local d = dist(r.Position, v.HumanoidRootPart.Position)
        if d < bestD then
            best, bestD = v, d
        end
    end
    return best, bestD
end

-- lấy quest theo level
local function GetQuestByLevel(lv)
    local picked = nil
    for _, q in ipairs(QuestList) do
        if lv >= q[1] then
            picked = q
        end
    end
    return picked
end

--=====================================================================
-- 5. HÀNH ĐỘNG (ATTACK / KÉO QUÁI / HAKI...)
--=====================================================================
local lastClick = 0

local function Click()
    pcall(function()
        VIM:SendMouseButtonDown(0, 0, 0, true, game, 0)
        VIM:SendMouseButtonUp(0, 0, 0, true, game, 0)
    end)
end

local function EquipTool()
    local c = Char()
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            if not tool.Enabled then tool.Enabled = true end
        end)
    end
end

local function Attack()
    if not Alive() then return end
    if os.clock() - lastClick < Cfg.AttackDelay then return end
    lastClick = os.clock()

    local c = Char()
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool:IsA("Tool") then
        pcall(function() tool:Activate() end)
    end
    Click()
end

local function BringMobs(targetName)
    if not Cfg.BringMob then return end
    local r = Root()
    if not r then return end
    local myPos = r.Position
    for _, v in ipairs(GetEnemies()) do
        local hrp = v.HumanoidRootPart
        if not targetName or v.Name == targetName then
            if dist(myPos, hrp.Position) <= Cfg.FarmRange then
                local offset = Vector3.new(
                    math.random(-2, 2),
                    0,
                    -Cfg.BringDist
                )
                pcall(function()
                    hrp.CFrame = CFrame.new(myPos + offset)
                end)
            end
        end
    end
end

local function KillAura()
    if not Cfg.KillAura then return end
    local r = Root()
    if not r then return end
    local myPos = r.Position
    for _, v in ipairs(GetEnemies()) do
        local hrp = v.HumanoidRootPart
        if dist(myPos, hrp.Position) <= Cfg.FarmRange then
            pcall(function()
                firetouchinterest(r, hrp, 0)
                firetouchinterest(r, hrp, 1)
            end)
        end
    end
end

local function AutoHaki()
    if not Cfg.AutoHaki then return end
    local c = Char()
    if not c then return end
    if c:FindFirstChild("Buso") then return end
    pcall(function()
        CommF:InvokeServer("Buso")
    end)
end

--=====================================================================
-- 6. QUEST
--=====================================================================
local currentQuest = nil
local lastQuestTry = 0

local function AcceptQuest(quest)
    if not Cfg.AutoQuest or not quest then return end
    if os.clock() - lastQuestTry < 3 then return end
    lastQuestTry = os.clock()

    local qName, qId = quest[3], quest[4]
    if currentQuest and currentQuest[1] == qName and currentQuest[2] == qId then
        return
    end

    local ok = pcall(function()
        CommF:InvokeServer("StartQuest", qName, qId)
    end)

    if ok then
        currentQuest = {qName, qId}
        Hub.Stats.Status = "Quest: " .. qName .. " #" .. tostring(qId)
    else
        Hub.Stats.Status = "Không nhận được quest, farm quái gần nhất"
    end
end

--=====================================================================
-- 7. VÒNG LẶP FARM CHÍNH
--=====================================================================
task.spawn(function()
    while true do
        task.wait(0.1)
        if not Cfg.AutoFarm then
            Hub.Stats.Status = "Đang tắt farm"
        else
            if Alive() then
                local lv = GetLevel()
                local quest = GetQuestByLevel(lv)
                AcceptQuest(quest)

                local mobName = quest and quest[2] or nil
                local mob = mobName and FindMob(mobName) or nil

                if not mob then
                    mob = FindNearestMob()
                    if mob then
                        Hub.Stats.Status = "Farm quái gần nhất: " .. mob.Name
                    else
                        Hub.Stats.Status = "Không thấy quái trong vùng"
                    end
                else
                    Hub.Stats.Status = "Farm: " .. mob.Name .. " (Lv " .. tostring(lv) .. ")"
                end

                if mob and mob:FindFirstChild("HumanoidRootPart") then
                    local r = Root()
                    if r then
                        local d = dist(r.Position, mob.HumanoidRootPart.Position)
                        if d > 60 then
                            TPpos(mob.HumanoidRootPart.Position + Vector3.new(0, 3, 5))
                        end
                    end
                end

                BringMobs(mobName)
                KillAura()
                AutoHaki()
            else
                Hub.Stats.Status = "Đang chết, chờ hồi sinh..."
                task.wait(2)
            end
        end
    end
end)

--=====================================================================
-- 8. FAST ATTACK
--=====================================================================
task.spawn(function()
    while true do
        task.wait(0.02)
        if Cfg.FastAttack and Cfg.AutoFarm and Alive() then
            EquipTool()
            Attack()
        end
    end
end)

--=====================================================================
-- 9. AUTO CHEST
--=====================================================================
local function firetouch(part1, part2)
    pcall(function()
        firetouchinterest(part1, part2, 0)
        firetouchinterest(part1, part2, 1)
    end)
end

task.spawn(function()
    while true do
        task.wait(0.4)
        if Cfg.AutoChest and Alive() then
            local r = Root()
            if r then
                local found = false
                for _, v in ipairs(WS:GetChildren()) do
                    if v.Name == "Chest" and v:IsA("Model") then
                        local part = v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Chest")
                        if part then
                            found = true
                            local old = r.CFrame
                            TPpos(part.Position)
                            task.wait(0.15)
                            firetouch(r, part)
                            local prompt = part:FindFirstChildOfClass("ProximityPrompt")
                            if prompt then
                                pcall(function()
                                    prompt:InputHoldBegin()
                                    task.wait(0.15)
                                    prompt:InputHoldEnd()
                                end)
                            end
                            task.wait(0.15)
                            TP(old)
                            break
                        end
                    end
                end
                if found then
                    task.wait(0.5)
                end
            end
        end
    end
end)

--=====================================================================
-- 10. AUTO FRUIT
--=====================================================================
task.spawn(function()
    while true do
        task.wait(0.6)
        if Cfg.AutoFruit and Alive() then
            local r = Root()
            if r then
                local folders = {WS}
                local f = WS:FindFirstChild("Fruits")
                if f then folders[#folders + 1] = f end
                for _, folder in ipairs(folders) do
                    for _, v in ipairs(folder:GetChildren()) do
                        if v:IsA("Model") and v:FindFirstChild("Handle") then
                            local handle = v.Handle
                            local d = dist(r.Position, handle.Position)
                            if d <= 4000 and v.Name:lower():find("fruit") then
                                local old = r.CFrame
                                TPpos(handle.Position + Vector3.new(0, 2, 0))
                                task.wait(0.2)
                                firetouch(r, handle)
                                task.wait(0.2)
                                TP(old)
                                Notify("Auto Fruit", "Đã lấy: " .. v.Name, Color3.fromRGB(0, 200, 120))
                            end
                        end
                    end
                end
            end
        end
    end
end)

--=====================================================================
-- 11. AUTO MASTERY (KIẾM / SÚNG / TRÁI)
--=====================================================================
local function EquipByName(keyword)
    local c = Char()
    if not c then return false end
    local found = nil
    for _, v in ipairs(c:GetChildren()) do
        if v:IsA("Tool") then
            if v.Name:lower():find(keyword:lower()) then
                found = v
                break
            end
        end
    end
    if not found then
        for _, v in ipairs(Plr.Backpack:GetChildren()) do
            if v:IsA("Tool") and v.Name:lower():find(keyword:lower()) then
                found = v
                break
            end
        end
    end
    if found then
        pcall(function() Hum():EquipTool(found) end)
        return true
    end
    return false
end

task.spawn(function()
    while true do
        task.wait(1)
        if Alive() then
            if Cfg.MasterySword then
                EquipByName("Sword")
            elseif Cfg.MasteryGun then
                EquipByName("Gun")
            elseif Cfg.MasteryFruit then
                EquipByName("Fruit")
            end
        end
    end
end)

--=====================================================================
-- 12. MUA ĐỒ (thử nhiều chữ ký remote)
--=====================================================================
local function TryRemotes(calls)
    local sent = false
    for _, args in ipairs(calls) do
        local ok, res = pcall(function()
            return CommF:InvokeServer(unpack(args))
        end)
        if ok then
            sent = true
            if res ~= nil and res ~= false then
                return true, true
            end
        end
    end
    return false, sent
end

local function Report(tag, name, success, sent)
    if success then
        Notify(tag, name .. " ✔", Color3.fromRGB(0, 200, 120))
        return true
    elseif sent then
        Notify(tag, name .. " → đã gửi lệnh (kiểm tra túi đồ)", Color3.fromRGB(230, 190, 60))
        return true
    end
    Notify(tag, name .. " ✖ (remote không phản hồi / chưa đủ điều kiện)", Color3.fromRGB(230, 90, 90))
    return false
end

local function BuyStyle(entry)
    local calls = {
        {entry.Remote},
        {"BuyFightingStyle", entry.Name},
        {"BuyItem", entry.Name},
    }
    local ok, sent = TryRemotes(calls)
    return Report("Mua võ", entry.Name, ok, sent)
end

local function BuyHaki(entry)
    local calls = {}
    if entry.Remote then
        if entry.Arg then
            calls[#calls + 1] = {entry.Remote, entry.Arg}
            calls[#calls + 1] = {entry.Remote, "Buso"}
        else
            calls[#calls + 1] = {entry.Remote}
        end
    end
    calls[#calls + 1] = {"Buso"}
    local ok, sent = TryRemotes(calls)
    return Report("Haki", entry.Name, ok, sent)
end

local function BuySword(name)
    local calls = {
        {"BuySword", name},
        {"BuyItem", name},
        {"BuyWeapon", name},
    }
    local ok, sent = TryRemotes(calls)
    return Report("Kiếm", name, ok, sent)
end

local function BuyGun(name)
    local calls = {
        {"BuyGun", name},
        {"BuyItem", name},
        {"BuyWeapon", name},
    }
    local ok, sent = TryRemotes(calls)
    return Report("Súng", name, ok, sent)
end

local function BuyFruit(name)
    local calls = {
        {"BuyFruit", name},
        {"BuyItem", name},
    }
    local ok, sent = TryRemotes(calls)
    return Report("Trái", name, ok, sent)
end

local function BuyRace()
    local calls = {
        {"RaceReroll"},
        {"BuyRaceReroll"},
        {"BuyItem", "Race Reroll"},
        {"BuyItem", "Race Reroll (2x)"},
    }
    local ok, sent = TryRemotes(calls)
    return Report("Tộc", "Đổi tộc", ok, sent)
end

--=====================================================================
-- 13. AUTO BUY ALL
--=====================================================================
task.spawn(function()
    while true do
        task.wait(4)
        if Cfg.AutoBuyAll and Alive() then
            for _, s in ipairs(StyleList) do
                pcall(BuyStyle, s)
                task.wait(0.6)
            end
            for _, s in ipairs(SwordList) do
                pcall(BuySword, s)
                task.wait(0.4)
            end
            for _, s in ipairs(GunList) do
                pcall(BuyGun, s)
                task.wait(0.4)
            end
            task.wait(2)
        end
    end
end)

--=====================================================================
-- 14. ANTI AFK
--=====================================================================
local vu = game:GetService("VirtualUser")
Plr.Idled:Connect(function()
    if Cfg.AntiAFK then
        pcall(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end)

--=====================================================================
-- 15. AUTO REJOIN
--=====================================================================
local function Rejoin()
    Notify("Rejoin", "Đang vào lại server...", Color3.fromRGB(0, 170, 255))
    task.wait(1)
    pcall(function()
        Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, Plr)
    end)
end

-- Teleport thất bại -> thử vào lại (có chống lặp)
local rejoinBusy = false
Teleport.TeleportInitFailed:Connect(function(_, result)
    if not Cfg.AutoRejoin then return end
    if rejoinBusy then return end
    rejoinBusy = true
    Notify("Rejoin", "Teleport lỗi (" .. tostring(result) .. "), thử lại sau 8s", Color3.fromRGB(230, 170, 60))
    task.delay(8, function()
        pcall(Rejoin)
        task.wait(10)
        rejoinBusy = false
    end)
end)

-- Bị kick/out -> vào lại (best-effort, chỉ chạy khi còn kết nối)
Plr.AncestryChanged:Connect(function(_, parent)
    if not Cfg.AutoRejoin then return end
    if parent ~= nil then return end
    if rejoinBusy then return end
    rejoinBusy = true
    task.delay(6, function()
        pcall(Rejoin)
    end)
end)

--=====================================================================
-- 16. UI
--=====================================================================
local function CreateUI()
    pcall(function()
        local old = game:GetService("CoreGui"):FindFirstChild("DinhDatHub_UI")
        if old then old:Destroy() end
    end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "DinhDatHub_UI"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    pcall(function()
        gui.Parent = game:GetService("CoreGui")
    end)
    if not gui.Parent then
        gui.Parent = Plr:WaitForChild("PlayerGui")
    end

    -- ---------------- khung chính ----------------
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 580, 0, 380)
    main.Position = UDim2.new(0, 40, 0.5, -190)
    main.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
    main.BorderSizePixel = 0
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", main)
    stroke.Color = Color3.fromRGB(120, 80, 255)
    stroke.Thickness = 1
    stroke.Transparency = 0.4

    -- thanh tiêu đề
    local top = Instance.new("Frame")
    top.Size = UDim2.new(1, 0, 0, 40)
    top.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    top.BorderSizePixel = 0
    top.Parent = main
    local tc = Instance.new("UICorner", top)
    tc.CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 1, 0)
    title.Position = UDim2.new(0, 14, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.TextColor3 = Color3.fromRGB(190, 160, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "DinhDatHub  •  Blox Fruits"
    title.Parent = top

    local ver = Instance.new("TextLabel")
    ver.Size = UDim2.new(0, 100, 1, 0)
    ver.Position = UDim2.new(1, -150, 0, 0)
    ver.BackgroundTransparency = 1
    ver.Font = Enum.Font.Gotham
    ver.TextSize = 11
    ver.TextColor3 = Color3.fromRGB(110, 110, 125)
    ver.TextXAlignment = Enum.TextXAlignment.Right
    ver.Text = "v" .. Hub.Version
    ver.Parent = top

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 24, 0, 24)
    minBtn.Position = UDim2.new(1, -58, 0.5, -12)
    minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    minBtn.Text = "—"
    minBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 13
    minBtn.BorderSizePixel = 0
    minBtn.Parent = top
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60, 35, 45)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(240, 130, 150)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 13
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = top
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

    -- kéo thả
    local dragging = false
    local dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- ---------------- tab trái ----------------
    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(0, 130, 1, -50)
    tabBar.Position = UDim2.new(0, 8, 0, 46)
    tabBar.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
    tabBar.BorderSizePixel = 0
    tabBar.Parent = main
    Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)

    local tabLayout = Instance.new("UIListLayout", tabBar)
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    local tabPad = Instance.new("UIPadding", tabBar)
    tabPad.PaddingTop = UDim.new(0, 6)

    -- ---------------- vùng nội dung ----------------
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -150, 1, -96)
    content.Position = UDim2.new(0, 145, 0, 46)
    content.BackgroundTransparency = 1
    content.Parent = main

    local pages = {}
    local tabs = {}

    local function NewPage()
        local sp = Instance.new("ScrollingFrame")
        sp.Size = UDim2.new(1, 0, 1, 0)
        sp.BackgroundTransparency = 1
        sp.BorderSizePixel = 0
        sp.ScrollBarThickness = 4
        sp.ScrollBarImageColor3 = Color3.fromRGB(90, 70, 160)
        sp.CanvasSize = UDim2.new(0, 0, 0, 0)
        sp.Visible = false
        sp.Parent = content

        local lay = Instance.new("UIListLayout", sp)
        lay.Padding = UDim.new(0, 5)
        lay.SortOrder = Enum.SortOrder.LayoutOrder

        sp.ChildAdded:Connect(function()
            task.wait()
            sp.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 10)
        end)
        return sp
    end

    local function SelectTab(name)
        for n, page in pairs(pages) do
            page.Visible = (n == name)
        end
        for n, btn in pairs(tabs) do
            btn.BackgroundColor3 = (n == name)
                and Color3.fromRGB(70, 50, 130)
                or Color3.fromRGB(30, 30, 38)
        end
    end

    local function NewTab(name, icon)
        local page = NewPage()
        pages[name] = page

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 114, 0, 30)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
        btn.Text = "  " .. icon .. "  " .. name
        btn.TextColor3 = Color3.fromRGB(205, 205, 215)
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.BorderSizePixel = 0
        btn.Parent = tabBar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        tabs[name] = btn

        btn.MouseButton1Click:Connect(function()
            SelectTab(name)
        end)
        return page
    end

    -- ---------------- component ----------------
    local function NewToggle(parent, text, key, cb)
        local holder = Instance.new("TextButton")
        holder.Size = UDim2.new(1, -8, 0, 30)
        holder.BackgroundColor3 = Color3.fromRGB(27, 27, 34)
        holder.AutoButtonColor = false
        holder.Text = ""
        holder.BorderSizePixel = 0
        holder.Parent = parent
        Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -60, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 12
        lbl.TextColor3 = Color3.fromRGB(200, 200, 212)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = text
        lbl.Parent = holder

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 32, 0, 15)
        bar.Position = UDim2.new(1, -40, 0.5, -7)
        bar.BackgroundColor3 = Color3.fromRGB(45, 45, 56)
        bar.BorderSizePixel = 0
        bar.Parent = holder
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 11, 0, 11)
        knob.Position = UDim2.new(0, 2, 0.5, -5)
        knob.BackgroundColor3 = Color3.fromRGB(140, 140, 155)
        knob.BorderSizePixel = 0
        knob.Parent = bar
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local state = Cfg[key] or false
        local function render(anim)
            local info = TweenInfo.new(anim and 0.15 or 0)
            Tween:Create(bar, info, {
                BackgroundColor3 = state and Color3.fromRGB(0, 170, 115) or Color3.fromRGB(45, 45, 56)
            }):Play()
            Tween:Create(knob, info, {
                Position = state and UDim2.new(1, -13, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
            }):Play()
        end
        render(false)

        holder.MouseButton1Click:Connect(function()
            state = not state
            Cfg[key] = state
            render(true)
            if cb then cb(state) end
        end)

        return holder
    end

    local function NewLabel(parent, text, color)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -8, 0, 20)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold
        l.TextSize = 11
        l.TextColor3 = color or Color3.fromRGB(140, 120, 220)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = text
        l.Parent = parent
        return l
    end

    local function NewButton(parent, text, cb, color)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -8, 0, 28)
        b.BackgroundColor3 = color or Color3.fromRGB(38, 38, 50)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(215, 215, 225)
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 12
        b.BorderSizePixel = 0
        b.AutoButtonColor = true
        b.Parent = parent
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(function()
            local ok, err = pcall(cb)
            if not ok then
                Notify("Lỗi", tostring(err), Color3.fromRGB(230, 90, 90))
            end
        end)
        return b
    end

    local function NewSlider(parent, text, key, minV, maxV)
        local holder = Instance.new("Frame")
        holder.Size = UDim2.new(1, -8, 0, 44)
        holder.BackgroundColor3 = Color3.fromRGB(27, 27, 34)
        holder.BorderSizePixel = 0
        holder.Parent = parent
        Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -20, 0, 18)
        lbl.Position = UDim2.new(0, 10, 0, 4)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 11
        lbl.TextColor3 = Color3.fromRGB(190, 190, 205)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = text .. ": " .. tostring(Cfg[key])
        lbl.Parent = holder

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, -20, 0, 5)
        bar.Position = UDim2.new(0, 10, 0, 28)
        bar.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
        bar.BorderSizePixel = 0
        bar.Parent = holder
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((Cfg[key] - minV) / (maxV - minV), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(120, 85, 235)
        fill.BorderSizePixel = 0
        fill.Parent = bar
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local sliding = false
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                sliding = true
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                sliding = false
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then
                local x = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local val = math.floor(minV + (maxV - minV) * x + 0.5)
                Cfg[key] = val
                fill.Size = UDim2.new(x, 0, 1, 0)
                lbl.Text = text .. ": " .. tostring(val)
            end
        end)
        return holder
    end

    -- ---------------- TAB 1: FARM ----------------
    local farm = NewTab("Farm", "🌾")
    NewLabel(farm, "CÀY LEVEL")
    NewToggle(farm, "Auto Farm (cày level)", "AutoFarm")
    NewToggle(farm, "Tự nhận quest theo level", "AutoQuest")
    NewToggle(farm, "Kéo quái về người (Bring Mob)", "BringMob")
    NewToggle(farm, "Kill Aura (đánh mọi quái quanh)", "KillAura")
    NewToggle(farm, "Fast Attack (chém liên tục)", "FastAttack")
    NewToggle(farm, "Auto Haki (Buso)", "AutoHaki")
    NewLabel(farm, "TÀI NGUYÊN")
    NewToggle(farm, "Auto Chest (mở rương)", "AutoChest")
    NewToggle(farm, "Auto Fruit (lượm trái)", "AutoFruit")
    NewLabel(farm, "MASTERY")
    NewToggle(farm, "Luyện Kiếm", "MasterySword")
    NewToggle(farm, "Luyện Súng", "MasteryGun")
    NewToggle(farm, "Luyện Trái", "MasteryFruit")
    NewLabel(farm, "THÔNG SỐ")
    NewSlider(farm, "Bán kính farm", "FarmRange", 20, 300)
    NewSlider(farm, "Độ trễ chém (giây)", "AttackDelay", 0.02, 0.5)

    -- ---------------- TAB 2: VŨ KHÍ ----------------
    local weapon = NewTab("Vũ khí", "⚔️")
    NewLabel(weapon, "TỰ ĐỘNG LẤY")
    NewToggle(weapon, "Tự mua hết kiếm", "AutoBuyAll")
    NewButton(weapon, "🔪 Mua toàn bộ KIẾM", function()
        for _, n in ipairs(SwordList) do
            BuySword(n)
            task.wait(0.5)
        end
    end, Color3.fromRGB(60, 40, 95))

    NewButton(weapon, "🔫 Mua toàn bộ SÚNG", function()
        for _, n in ipairs(GunList) do
            BuyGun(n)
            task.wait(0.5)
        end
    end, Color3.fromRGB(40, 65, 95))

    NewButton(weapon, "🍎 Mua toàn bộ TRÁI", function()
        for _, n in ipairs(FruitList) do
            BuyFruit(n)
            task.wait(0.5)
        end
    end, Color3.fromRGB(95, 70, 40))

    NewLabel(weapon, "MUA LẺ")
    for _, n in ipairs(SwordList) do
        NewButton(weapon, "🔪 " .. n, function() BuySword(n) end)
    end
    for _, n in ipairs(GunList) do
        NewButton(weapon, "🔫 " .. n, function() BuyGun(n) end)
    end

    -- ---------------- TAB 3: TỘC / VÕ ----------------
    local race = NewTab("Tộc/Võ", "🏃")
    NewLabel(race, "TỘC")
    NewButton(race, "🎲 Đổi tộc (Race Reroll)", function() BuyRace() end, Color3.fromRGB(70, 50, 110))
    NewButton(race, "🏝️ Bay tới Đảo Hải Tặc", function()
        TPpos(Vector3.new(-1140, 20, -1520))
        Notify("Teleport", "Đảo Hải Tặc", Color3.fromRGB(0, 170, 255))
    end)
    NewButton(race, "⏳ Bay tới Đền Thời Gian (Race V4)", function()
        TPpos(Vector3.new(-5849, 31, -6554))
        Notify("Teleport", "Đền Thời Gian - làm trial thủ công", Color3.fromRGB(0, 170, 255))
    end)

    NewLabel(race, "VÕ THUẬT")
    for _, s in ipairs(StyleList) do
        NewButton(race, "🥋 " .. s.Name, function() BuyStyle(s) end)
    end

    NewLabel(race, "HAKI")
    for _, h in ipairs(HakiList) do
        NewButton(race, "✨ " .. h.Name, function() BuyHaki(h) end)
    end

    -- ---------------- TAB 4: KHÁC ----------------
    local misc = NewTab("Khác", "🧰")
    NewLabel(misc, "HỆ THỐNG")
    NewToggle(misc, "Anti AFK (chống kick)", "AntiAFK")
    NewToggle(misc, "Auto Rejoin khi bị out", "AutoRejoin")
    NewButton(misc, "🔄 Rejoin server", function() Rejoin() end, Color3.fromRGB(50, 50, 70))
    NewButton(misc, "🔁 Reset nhân vật", function()
        pcall(function() Hum().Health = 0 end)
    end)
    NewLabel(misc, "TELEPORT NHANH")
    NewButton(misc, "🏝️ Đảo Bắt Đầu (Bandit)", function() TPpos(Vector3.new(1059, 16, 1548)) end)
    NewButton(misc, "🌴 Đảo Rừng (Jungle)", function() TPpos(Vector3.new(-1395, 22, -93)) end)
    NewButton(misc, "🏜️ Đảo Sa Mạc", function() TPpos(Vector3.new(1018, 4, 4343)) end)
    NewButton(misc, "❄️ Đảo Tuyết", function() TPpos(Vector3.new(-1472, 4, -2481)) end)
    NewButton(misc, "🎣 Đảo Ngư Nhân", function() TPpos(Vector3.new(-3115, 4, -1920)) end)
    NewButton(misc, "👻 Đảo Ma", function() TPpos(Vector3.new(-9508, 4, -7173)) end)

    -- ---------------- TAB 5: SCRIPT KHÁC ----------------
    local other = NewTab("Script khác", "📜")
    NewLabel(other, "CHẠY SCRIPT NGOÀI (dán link hoặc code)")

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -8, 0, 90)
    box.BackgroundColor3 = Color3.fromRGB(27, 27, 34)
    box.TextColor3 = Color3.fromRGB(200, 200, 215)
    box.PlaceholderText = "https://...  hoặc dán code Lua vào đây"
    box.PlaceholderColor3 = Color3.fromRGB(95, 95, 110)
    box.Font = Enum.Font.Code
    box.TextSize = 11
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = Enum.TextYAlignment.Top
    box.Multiline = true
    box.ClearTextOnFocus = false
    box.Text = ""
    box.BorderSizePixel = 0
    box.Parent = other
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    local pad = Instance.new("UIPadding", box)
    pad.PaddingLeft = UDim.new(0, 6)
    pad.PaddingTop = UDim.new(0, 4)

    NewButton(other, "▶️ Chạy (link hoặc code)", function()
        local src = box.Text
        if not src or src == "" then
            Notify("Script khác", "Chưa có gì để chạy", Color3.fromRGB(230, 170, 60))
            return
        end
        local ok, err
        if src:match("^%s*https?://") then
            ok, err = pcall(function()
                local body = game:HttpGet(src:gsub("%s+", ""))
                local fn = loadstring(body)
                if not fn then error("Không compile được code tải về") end
                fn()
            end)
        else
            local fn, cerr = loadstring(src)
            if not fn then
                Notify("Script khác", "Lỗi cú pháp: " .. tostring(cerr), Color3.fromRGB(230, 90, 90))
                return
            end
            ok, err = pcall(fn)
        end
        Notify("Script khác", ok and "Chạy xong ✔" or ("Lỗi: " .. tostring(err)),
            ok and Color3.fromRGB(0, 200, 120) or Color3.fromRGB(230, 90, 90))
    end, Color3.fromRGB(50, 70, 60))

    NewButton(other, "📋 Dùng API của Hub (getgenv().DinhDatHub)", function()
        box.Text = [[
local Hub = getgenv().DinhDatHub
Hub.SetFarm(true)            -- bật farm
Hub.SetKillAura(true)        -- bật kill aura
Hub.Buy("sword", "Katana")   -- mua kiếm
Hub.Buy("gun", "Musket")     -- mua súng
Hub.Buy("fruit", "Flame")    -- mua trái
Hub.Buy("style", "Superhuman") -- học võ
]]
    end)

    NewLabel(other, "LƯU Ý")
    NewButton(other, "ℹ️ Script ngoài chạy bằng quyền của bạn", function()
        Notify("Lưu ý", "Chỉ chạy code bạn tin tưởng - nó có toàn quyền như script này", Color3.fromRGB(230, 170, 60))
    end)

    -- ---------------- status bar ----------------
    local statusBar = Instance.new("Frame")
    statusBar.Size = UDim2.new(1, -16, 0, 36)
    statusBar.Position = UDim2.new(0, 8, 1, -44)
    statusBar.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    statusBar.BorderSizePixel = 0
    statusBar.Parent = main
    Instance.new("UICorner", statusBar).CornerRadius = UDim.new(0, 7)

    local statLbl = Instance.new("TextLabel")
    statLbl.Size = UDim2.new(1, -20, 1, 0)
    statLbl.Position = UDim2.new(0, 10, 0, 0)
    statLbl.BackgroundTransparency = 1
    statLbl.Font = Enum.Font.GothamMedium
    statLbl.TextSize = 11
    statLbl.TextColor3 = Color3.fromRGB(150, 220, 190)
    statLbl.TextXAlignment = Enum.TextXAlignment.Left
    statLbl.Text = "Lv: ... | Beli: ... | Chờ lệnh"
    statLbl.Parent = statusBar

    task.spawn(function()
        while gui.Parent do
            task.wait(0.35)
            pcall(function()
                local beli = GetBeli()
                local beliStr
                if beli >= 1e9 then
                    beliStr = string.format("%.1fB", beli / 1e9)
                elseif beli >= 1e6 then
                    beliStr = string.format("%.1fM", beli / 1e6)
                elseif beli >= 1e3 then
                    beliStr = string.format("%.1fK", beli / 1e3)
                else
                    beliStr = tostring(beli)
                end
                statLbl.Text = "Lv: " .. tostring(GetLevel())
                    .. "  |  Beli: " .. beliStr
                    .. "  |  " .. tostring(Hub.Stats.Status)
            end)
        end
    end)

    -- ---------------- notification ----------------
    local notiFrame = Instance.new("Frame")
    notiFrame.Size = UDim2.new(0, 300, 0, 0)
    notiFrame.Position = UDim2.new(1, -320, 0, 60)
    notiFrame.BackgroundTransparency = 1
    notiFrame.Parent = gui
    Instance.new("UIListLayout", notiFrame).SortOrder = Enum.SortOrder.LayoutOrder

    Hub.Notify = function(t, text, color)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(1, 0, 0, 46)
        box.BackgroundColor3 = Color3.fromRGB(24, 24, 31)
        box.BorderSizePixel = 0
        box.Parent = notiFrame
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
        local s = Instance.new("UIStroke", box)
        s.Color = color or Color3.fromRGB(120, 85, 235)
        s.Thickness = 1

        local tl = Instance.new("TextLabel")
        tl.Size = UDim2.new(1, -16, 0, 18)
        tl.Position = UDim2.new(0, 10, 0, 5)
        tl.BackgroundTransparency = 1
        tl.Font = Enum.Font.GothamBold
        tl.TextSize = 11
        tl.TextColor3 = color or Color3.fromRGB(150, 120, 235)
        tl.TextXAlignment = Enum.TextXAlignment.Left
        tl.Text = t
        tl.Parent = box

        local tx = Instance.new("TextLabel")
        tx.Size = UDim2.new(1, -16, 0, 16)
        tx.Position = UDim2.new(0, 10, 0, 23)
        tx.BackgroundTransparency = 1
        tx.Font = Enum.Font.Gotham
        tx.TextSize = 10
        tx.TextColor3 = Color3.fromRGB(180, 180, 195)
        tx.TextXAlignment = Enum.TextXAlignment.Left
        tx.TextTruncate = Enum.TextTruncate.AtEnd
        tx.Text = text
        tx.Parent = box

        task.delay(4, function()
            if box and box.Parent then
                Tween:Create(box, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
                task.wait(0.3)
                box:Destroy()
            end
        end)
    end

    -- ---------------- nút ẩn/hiện ----------------
    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.new(0, 44, 0, 44)
    openBtn.Position = UDim2.new(0, 20, 0.5, -22)
    openBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 130)
    openBtn.Text = "D"
    openBtn.TextColor3 = Color3.fromRGB(235, 230, 255)
    openBtn.Font = Enum.Font.GothamBold
    openBtn.TextSize = 18
    openBtn.BorderSizePixel = 0
    openBtn.Visible = false
    openBtn.Parent = gui
    Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)

    local function toggleUI()
        main.Visible = not main.Visible
        openBtn.Visible = not main.Visible
    end

    openBtn.MouseButton1Click:Connect(toggleUI)
    minBtn.MouseButton1Click:Connect(toggleUI)
    closeBtn.MouseButton1Click:Connect(toggleUI)

    UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            toggleUI()
        end
    end)

    SelectTab("Farm")
    Notify("DinhDatHub", "Đã load v" .. Hub.Version .. " • RightShift để ẩn/hiện", Color3.fromRGB(0, 200, 140))
    return gui
end

--=====================================================================
-- 17. CHẠY
--=====================================================================
local okUI, errUI = pcall(CreateUI)
if not okUI then
    warn("[DinhDatHub] Lỗi UI: " .. tostring(errUI))
else
    print("[DinhDatHub] Loaded v" .. Hub.Version)
end

-- API cho script khác gọi lại
Hub.SetFarm = function(v) Cfg.AutoFarm = v end
Hub.SetKillAura = function(v) Cfg.KillAura = v end
Hub.Buy = function(kind, name)
    if kind == "sword" then return BuySword(name) end
    if kind == "gun" then return BuyGun(name) end
    if kind == "fruit" then return BuyFruit(name) end
    if kind == "race" then return BuyRace() end
    for _, s in ipairs(StyleList) do
        if s.Name:lower() == tostring(name):lower() then return BuyStyle(s) end
    end
end
