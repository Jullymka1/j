local Players = game:GetService("Players")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local EXCLUDE_NAMES = { ["ChairDarystalius"] = true }
local PICKUP_RANGE = 30
local HOLD_V_TIME = 1

local function findNearestMonster()
    local nearest = nil
    local shortestDistance = math.huge
    local charRoot = character:FindFirstChild("HumanoidRootPart")
    if not charRoot then return nil end

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
            if hum and root and hum.Health > 0 and not EXCLUDE_NAMES[obj.Name] then
                local isPlayer = false
                pcall(function()
                    if Players:GetPlayerFromCharacter(obj) then isPlayer = true end
                end)
                if not isPlayer then
                    local dist = (root.Position - charRoot.Position).Magnitude
                    if dist < shortestDistance then
                        shortestDistance = dist
                        nearest = root
                    end
                end
            end
        end
    end
    return nearest
end

local function findNearestDrop()
    local charRoot = character:FindFirstChild("HumanoidRootPart")
    if not charRoot then return nil end

    local nearest = nil
    local nearestDist = PICKUP_RANGE

    for _, obj in pairs(workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model")) then
            local part = obj:IsA("Model") and obj.PrimaryPart or obj
            if part and (obj:FindFirstChildOfClass("ProximityPrompt") or obj:FindFirstChildOfClass("ClickDetector")) then
                local dist = (part.Position - charRoot.Position).Magnitude
                if dist < nearestDist then
                    nearestDist = dist
                    nearest = part
                end
            end
        end
    end
    return nearest
end

local function teleportTo(targetPosition)
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(targetPosition + Vector3.new(0, 3, 0))
    end
end

local function attack()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    task.wait(0.03)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end

local function tryPickup()
    local drop = findNearestDrop()
    if drop then
        print("捡取物品: " .. drop.Name)
        teleportTo(drop.Position)
        task.wait(0.02)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.V, false, game)
        task.wait(HOLD_V_TIME)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.V, false, game)
    end
end

local running = true
task.spawn(function()
    print("脚本已启动：打怪+长按V拾取")
    while running do
        local monster = findNearestMonster()
        if monster then
            teleportTo(monster.Position)
            attack()
            task.wait(0.02)   -- 缩短攻击间隔
            attack()
            tryPickup()
        end
        task.wait(0.05)       -- 缩短循环间隔
    end
end)

function stop()
    running = false
    print("脚本已停止")
end
print("输入 stop() 停止")
