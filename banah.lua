-- // BandyHub MM2 - Красивое Меню + Silent Aim

local Library = loadstring(game:HttpGet("https://pastebin.com/raw/vff1bQ9F"))() 
local Window = Library:CreateWindow({
    Name = "BandyHub | MM2",
    Theme = "Dark"
})

local TabMain = Window:CreateTab("🏠 Главное")
local TabAim = Window:CreateTab("🎯 Aimbot")
local TabTroll = Window:CreateTab("💣 Троллинг")
local TabGun = Window:CreateTab("🔫 Оружие")
local TabMisc = Window:CreateTab("⚙️ Misc")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local SilentAimEnabled = true
local AutoJumpEnabled = true
local FakeBombEnabled = true
local GoldenBombEnabled = false
local ClosestPlayer = nil

-- Silent Aim (только на Murderer)
local function IsMurderer(plr)
    if workspace:FindFirstChild("Murderer") and workspace.Murderer.Value == plr then return true end
    return false
end

local function GetClosestMurderer()
    local closest = nil
    local minDist = math.huge
    for _, plr in pairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") and IsMurderer(plr) then
            local dist = (plr.Character.Head.Position - Camera.CFrame.Position).Magnitude
            if dist < minDist then
                minDist = dist
                closest = plr
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if SilentAimEnabled then
        ClosestPlayer = GetClosestMurderer()
    end
end)

-- Silent Aim Hook
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    if SilentAimEnabled and ClosestPlayer and ClosestPlayer.Character and getnamecallmethod() == "FireServer" then
        if typeof(args[1]) == "Vector3" then
            args[1] = ClosestPlayer.Character.Head.Position
        end
    end
    return old(self, unpack(args))
end)
setreadonly(mt, true)

-- Auto Jump
RunService.JumpRequest:Connect(function()
    if AutoJumpEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid:ChangeState("Jumping")
    end
end)

-- Fake & Golden Bomb (как раньше)
spawn(function()
    while FakeBombEnabled do
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local root = LocalPlayer.Character.HumanoidRootPart
            local bomb = Instance.new("Part")
            bomb.Size = Vector3.new(4,4,4)
            bomb.Shape = Enum.PartType.Ball
            bomb.Color = Color3.fromRGB(255, 100, 0)
            bomb.Transparency = 0.4
            bomb.Anchored = true
            bomb.Position = root.Position + Vector3.new(math.random(-10,10), 8, math.random(-10,10))
            bomb.Parent = Workspace
            game:GetService("Debris"):AddItem(bomb, 1.5)
        end
        wait(0.8)
    end
end)

-- Меню
TabMain:CreateToggle("Auto Jump", true, function(v) AutoJumpEnabled = v end)

TabAim:CreateToggle("Silent Aim (только на Murderer)", true, function(v) SilentAimEnabled = v end)

TabTroll:CreateToggle("Fake Bomb", true, function(v) FakeBombEnabled = v end)
TabTroll:CreateToggle("Golden Bomb", false, function(v) GoldenBombEnabled = v end)

TabGun:CreateButton("Auto Gun ON", function() print("Auto Gun ON") end)

TabMisc:CreateSlider("Speed Hack", 16, 200, 80, function(v)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v
    end
end)

Library:Notify("BandyHub", "Супер меню + Silent Aim на Murderer загружено!", 8)

print("BandyHub MM2 загружен.")
