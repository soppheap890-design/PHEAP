local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

local function notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration or 3,
        })
    end)
end

local getupvalues = debug.getupvalues or getupvalues
local setupvalue = debug.setupvalue or setupvalue

if not getupvalues or not setupvalue then
    notify("Silent Aim", "Fail: Executor khong ho tro getupvalues/setupvalue", 4)
    return
end

local LocalPlayer = Players.LocalPlayer
if LocalPlayer:GetAttribute("Shooter_Client_Loaded") ~= true then
    LocalPlayer:GetAttributeChangedSignal("Shooter_Client_Loaded"):Wait()
end

local Modules = ReplicatedStorage:WaitForChild("Modules")
local AutoShootModule = require(Modules:WaitForChild("AutoShootModule"))
local CrosshairView = require(Modules:WaitForChild("CrosshairView"))

local RequestActionSync = ReplicatedStorage
    :WaitForChild("SystemResources")
    :WaitForChild("BufferCache")
    :WaitForChild("RequestActionSync")

local ReplicateFakeBullet = ReplicatedStorage
    :WaitForChild("Events")
    :WaitForChild("RemoteEvents")
    :WaitForChild("ReplicateFakeBullet")

local AttemptShoot = nil
for _, uv in pairs(getupvalues(AutoShootModule.OnShoot)) do
    if typeof(uv) == "function" then
        for _, innerUv in pairs(getupvalues(uv)) do
            if innerUv == RequestActionSync then
                AttemptShoot = uv
                break
            end
        end
    end
    if AttemptShoot then
        break
    end
end

if not AttemptShoot then
    notify("Silent Aim", "Fail: Khong tim thay AttemptShoot (co the da bat truoc do)", 4)
    return
end

getgenv().SilentAim = {
    Enabled = true,
    TargetBots = true,
    TargetDummies = true,
    HitPart = "Head",
    HeadshotChance = 100,
    HitChance = 100,
    MaxDistance = 1000,
    ESPEnabled = true,
    ESPColor = Color3.fromRGB(255, 60, 60),
    ESPBotColor = Color3.fromRGB(255, 180, 50),
}

local espRoot = Instance.new("Folder")
espRoot.Name = "ESPHighlights"
espRoot.Parent = (gethui and gethui()) or CoreGui

local espPool = {}
local activeESP = {}

local function acquireHighlight()
    local hl = table.remove(espPool)
    if not hl then
        hl = Instance.new("Highlight")
        hl.FillTransparency = 1
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = espRoot
    end
    return hl
end

local function releaseHighlight(model)
    local hl = activeESP[model]
    if hl then
        activeESP[model] = nil
        hl.Enabled = false
        hl.Adornee = nil
        table.insert(espPool, hl)
    end
end

local function attachESP(model, color)
    local cfg = getgenv().SilentAim
    if not cfg.ESPEnabled or not model or model == LocalPlayer.Character then
        return
    end
    local hl = activeESP[model]
    if not hl then
        hl = acquireHighlight()
        activeESP[model] = hl
    end
    hl.OutlineColor = color
    hl.Adornee = model
    hl.Enabled = true
end

local function watchModelESP(model, color)
    if not model or model == LocalPlayer.Character then
        return
    end
    attachESP(model, color)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Died:Connect(function()
            releaseHighlight(model)
        end)
    end
    model.AncestryChanged:Connect(function(_, parent)
        if not parent then
            releaseHighlight(model)
        end
    end)
end

local function watchPlayerESP(p)
    if p == LocalPlayer then
        return
    end
    if p.Character then
        watchModelESP(p.Character, getgenv().SilentAim.ESPColor)
    end
    p.CharacterAdded:Connect(function(char)
        watchModelESP(char, getgenv().SilentAim.ESPColor)
    end)
    p.CharacterRemoving:Connect(function(char)
        releaseHighlight(char)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    watchPlayerESP(p)
end
Players.PlayerAdded:Connect(watchPlayerESP)
Players.PlayerRemoving:Connect(function(p)
    if p.Character then
        releaseHighlight(p.Character)
    end
end)

local cachedBots = workspace:FindFirstChild("BotCharacters")
if cachedBots then
    for _, m in ipairs(cachedBots:GetChildren()) do
        if m:IsA("Model") then
            watchModelESP(m, getgenv().SilentAim.ESPBotColor)
        end
    end
    cachedBots.ChildAdded:Connect(function(m)
        if m:IsA("Model") then
            watchModelESP(m, getgenv().SilentAim.ESPBotColor)
        end
    end)
end

local hitEntry = {
    position = Vector3.zero,
    instance = nil,
    model = nil,
    humanoid = nil,
    headshot = false,
}
local hitsList = { hitEntry }

local bestModel = nil
local bestPart = nil
local bestHumanoid = nil
local bestPos = nil
local bestDistSq = math.huge
local cam = workspace.CurrentCamera
local cx, cy = 0, 0
local maxDistSq = 1000000
local currentOrigin = Vector3.zero
local cachedDummies = nil
local lastTargetPos = nil

local function getTargetPart(model, hitPart, hsChance)
    local partName = hitPart
    if partName == "Random" then
        partName = (math.random(1, 100) <= hsChance) and "Head" or "UpperTorso"
    end
    if partName == "Head" then
        return model:FindFirstChild("Head")
            or model:FindFirstChild("HeadHitbox")
            or model:FindFirstChild("UpperTorso")
            or model:FindFirstChild("HumanoidRootPart")
    end
    return model:FindFirstChild(partName) or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
end

local function checkCandidate(model, hitPart, hsChance)
    if not model or model == LocalPlayer.Character then
        return
    end
    if model:GetAttribute("CurrentHighlight") == "SpawnProtection" then
        return
    end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then
        return
    end

    local part = getTargetPart(model, hitPart, hsChance)
    if not part or not part:IsA("BasePart") then
        return
    end

    local pos = part.Position
    local dx3 = pos.X - currentOrigin.X
    local dy3 = pos.Y - currentOrigin.Y
    local dz3 = pos.Z - currentOrigin.Z
    if (dx3 * dx3 + dy3 * dy3 + dz3 * dz3) > maxDistSq then
        return
    end

    local screenPos, onScreen = cam:WorldToViewportPoint(pos)
    if not onScreen or screenPos.Z <= 0 then
        return
    end

    local dx = screenPos.X - cx
    local dy = screenPos.Y - cy
    local distSq = dx * dx + dy * dy
    if distSq < bestDistSq then
        bestDistSq = distSq
        bestModel = model
        bestPart = part
        bestHumanoid = hum
        bestPos = pos
    end
end

local function findClosestToCrosshair(origin, cfg)
    cam = workspace.CurrentCamera
    if not cam then
        return false
    end

    local vp = cam.ViewportSize
    cx = vp.X * 0.5
    cy = vp.Y * 0.5
    maxDistSq = cfg.MaxDistance * cfg.MaxDistance
    currentOrigin = origin

    bestModel = nil
    bestPart = nil
    bestHumanoid = nil
    bestPos = nil
    bestDistSq = math.huge

    local hitPart = cfg.HitPart
    local hsChance = cfg.HeadshotChance
    local inRange = LocalPlayer:GetAttribute("InShootingRange") == true

    local players = Players:GetPlayers()
    for i = 1, #players do
        local p = players[i]
        if p ~= LocalPlayer and p:GetAttribute("Deployed") ~= false then
            if not inRange and p:GetAttribute("InShootingRange") ~= true then
                local char = p.Character
                if char then
                    checkCandidate(char, hitPart, hsChance)
                end
            end
        end
    end

    if cfg.TargetBots then
        if not cachedBots or not cachedBots.Parent then
            cachedBots = workspace:FindFirstChild("BotCharacters")
        end
        if cachedBots then
            local bots = cachedBots:GetChildren()
            for i = 1, #bots do
                local m = bots[i]
                if m:IsA("Model") then
                    checkCandidate(m, hitPart, hsChance)
                end
            end
        end
    end

    if cfg.TargetDummies then
        if not cachedDummies or not cachedDummies.Parent then
            local sr = workspace:FindFirstChild("Shooting Range")
            cachedDummies = sr and sr:FindFirstChild("Dummies") or nil
        end
        if cachedDummies then
            local dummies = cachedDummies:GetChildren()
            for i = 1, #dummies do
                local m = dummies[i]
                if m:IsA("Model") then
                    checkCandidate(m, hitPart, hsChance)
                end
            end
        end
    end

    return bestModel ~= nil
end

local ProxyActionSync = {}
function ProxyActionSync:FireServer(payload, ...)
    local cfg = getgenv().SilentAim
    if cfg.Enabled and typeof(payload) == "table" and payload.origin and payload.direction and payload.hits then
        if cfg.HitChance >= 100 or math.random(1, 100) <= cfg.HitChance then
            if findClosestToCrosshair(payload.origin, cfg) then
                local isHeadshot = (bestPart.Name == "Head" or bestPart.Name == "HeadHitbox")
                payload.direction = (bestPos - payload.origin).Unit
                payload.hitPosition = nil
                payload.hitInstance = nil

                hitEntry.position = bestPos
                hitEntry.instance = bestPart
                hitEntry.model = bestModel
                hitEntry.humanoid = bestHumanoid
                hitEntry.headshot = isHeadshot
                payload.hits = hitsList

                lastTargetPos = bestPos
                CrosshairView.hitmarker(isHeadshot)
            else
                lastTargetPos = nil
            end
        end
    end
    return RequestActionSync:FireServer(payload, ...)
end

local ProxyFakeBullet = {}
function ProxyFakeBullet:FireServer(muzzleCF, lookVec, dist, ...)
    if getgenv().SilentAim.Enabled and lastTargetPos and typeof(muzzleCF) == "CFrame" then
        local delta = lastTargetPos - muzzleCF.Position
        local mag = delta.Magnitude
        if mag > 0.5 then
            lookVec = delta / mag
            dist = mag
        end
    end
    return ReplicateFakeBullet:FireServer(muzzleCF, lookVec, dist, ...)
end

local hookedSync = false
for idx, uv in pairs(getupvalues(AttemptShoot)) do
    if uv == RequestActionSync then
        setupvalue(AttemptShoot, idx, ProxyActionSync)
        hookedSync = true
    elseif uv == ReplicateFakeBullet then
        setupvalue(AttemptShoot, idx, ProxyFakeBullet)
    end
end

if hookedSync then
    notify("Silent Aim", "Thanh cong: Da bat Silent Aim + ESP", 3)
else
    notify("Silent Aim", "Fail: Khong gan duoc proxy vao RequestActionSync", 4)
end
