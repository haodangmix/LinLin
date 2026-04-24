--// SERVICES
local player = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local vu = game:GetService("VirtualUser")

--// SETTINGS
_G.FastAttack = true
_G.FastAttackDelay = 0.12
_G.Magnet = true
_G.AutoSkill = true

--// QUEST FULL SEA 1
local QuestTable = {
    {Lv=1, Name="BanditQuest1", LvQ=1, Mob="Bandit", QuestPos=Vector3.new(1060,16,1547)},
    {Lv=10, Name="MonkeyQuest", LvQ=1, Mob="Monkey", QuestPos=Vector3.new(-1600,36,150)},
    {Lv=30, Name="BuggyQuest1", LvQ=1, Mob="Pirate", QuestPos=Vector3.new(-1140,4,3830)},
    {Lv=60, Name="DesertQuest", LvQ=1, Mob="Desert Bandit", QuestPos=Vector3.new(896,6,4390)},
    {Lv=90, Name="SnowQuest", LvQ=1, Mob="Snow Bandit", QuestPos=Vector3.new(1380,87,-1290)},
    {Lv=120, Name="MarineQuest2", LvQ=1, Mob="Chief Petty Officer", QuestPos=Vector3.new(-5030,28,4320)},
    {Lv=150, Name="SkyQuest", LvQ=1, Mob="Sky Bandit", QuestPos=Vector3.new(-4840,716,-2620)},
    {Lv=190, Name="PrisonerQuest", LvQ=1, Mob="Dangerous Prisoner", QuestPos=Vector3.new(5300,2,480)},
    {Lv=210, Name="ColosseumQuest", LvQ=1, Mob="Toga Warrior", QuestPos=Vector3.new(-1570,7,-2980)},
    {Lv=250, Name="ColosseumQuest", LvQ=2, Mob="Gladiator", QuestPos=Vector3.new(-1570,7,-2980)},
    {Lv=300, Name="MagmaQuest", LvQ=1, Mob="Military Soldier", QuestPos=Vector3.new(-5310,12,8510)},
    {Lv=375, Name="FishmanQuest", LvQ=1, Mob="Fishman Warrior", QuestPos=Vector3.new(61120,18,1560)},
    {Lv=450, Name="SkyExp1Quest", LvQ=1, Mob="God's Guard", QuestPos=Vector3.new(-4720,845,-1950)},
    {Lv=525, Name="SkyExp2Quest", LvQ=1, Mob="Royal Squad", QuestPos=Vector3.new(-7900,563,-1400)},
    {Lv=625, Name="FountainQuest", LvQ=1, Mob="Galley Pirate", QuestPos=Vector3.new(5250,38,4050)},
}

--// GET LEVEL
function GetLevel()
    return player.Data.Level.Value
end

--// SELECT QUEST
function GetQuest()
    local lv = GetLevel()
    local selected

    for i,v in pairs(QuestTable) do
        if lv >= v.Lv then
            selected = v
        end
    end

    return selected
end

--// TELEPORT
function TP(pos)
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = CFrame.new(pos)
    end
end

--// START QUEST
function StartQuest()
    local q = GetQuest()
    if not q then return end

    TP(q.QuestPos)
    task.wait(1)

    rs.Remotes.CommF_:InvokeServer("StartQuest", q.Name, q.LvQ)
end

--// MAGNET SYSTEM
function Magnet(mobName)
    if not _G.Magnet then return end

    for _, mob in pairs(workspace.Enemies:GetChildren()) do
        if mob.Name == mobName and mob:FindFirstChild("HumanoidRootPart") then
            mob.HumanoidRootPart.CFrame =
                player.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,-6)
        end
    end
end

--// AUTO SKILL
function UseSkills()
    if not _G.AutoSkill then return end

    game:GetService("VirtualInputManager"):SendKeyEvent(true,"Z",false,game)
    game:GetService("VirtualInputManager"):SendKeyEvent(true,"X",false,game)
    game:GetService("VirtualInputManager"):SendKeyEvent(true,"C",false,game)
end

--// ATTACK ENGINE
function Attack()
    if _G.FastAttack then
        vu:Button1Down(Vector2.new(0,0))
        task.wait(_G.FastAttackDelay)
        vu:Button1Up(Vector2.new(0,0))
    end
end

--// FARM SYSTEM
function Farm()
    local q = GetQuest()
    if not q then return end

    for _, mob in pairs(workspace.Enemies:GetChildren()) do
        if mob.Name == q.Mob and mob:FindFirstChild("Humanoid") then

            repeat
                task.wait()

                TP(mob.HumanoidRootPart.Position + Vector3.new(0,8,0))
                Magnet(q.Mob)

                Attack()
                UseSkills()

            until mob.Humanoid.Health <= 0 or not mob.Parent
        end
    end
end

--// AUTO DIE (ANTI BUG)
function AutoDie()
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum and hum.Health < 15 then
        hum.Health = 0
    end
end

--// RESPAWN
player.CharacterAdded:Connect(function()
    task.wait(4)
    StartQuest()
end)

--// ISLAND MANAGER
function CheckProgress()
    local lv = GetLevel()

    if lv >= 700 then
        print(">>> GO SEA 2 <<<")
        rs.Remotes.CommF_:InvokeServer("TravelZou")
    end
end

--// ANTI STUCK
function AntiStuck()
    if player.Character.HumanoidRootPart.Velocity.Magnitude < 1 then
        TP(player.Character.HumanoidRootPart.Position + Vector3.new(0,5,0))
    end
end

--// MAIN LOOP
while task.wait(0.8) do
    pcall(function()

        StartQuest()
        Farm()
        AutoDie()
        AntiStuck()
        CheckProgress()

    end)
end