-- // AIMBOT SCRIPT by Senior Luau Dev
-- // Compatible: Delta Executor
-- // Game: Universal (adjustable)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ============================================
-- SETTINGS (bisa diubah sesuai kebutuhan)
-- ============================================
local Settings = {
    Enabled = false,
    FOV = 150,           -- Field of View radius (px)
    Smoothness = 0.15,   -- Smooth: 0.05 = fast, 0.3 = slow
    AimPart = "Head",    -- Target part: "Head" / "HumanoidRootPart" / "Torso"
    TeamCheck = true,    -- true = skip same team
    WallCheck = true,    -- true = skip through walls
    FOVVisible = true,   -- Tampilkan lingkaran FOV
    PredictionEnabled = false,
    PredictionStrength = 0.08,
    TriggerKey = Enum.UserInputType.MouseButton2, -- RMB to aim
}

-- ============================================
-- GUI SETUP
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AimbotGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Pakai syn/Delta compat
if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
end
ScreenGui.Parent = game:GetService("CoreGui")

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 320)
MainFrame.Position = UDim2.new(0, 20, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Corner
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

-- Stroke
local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(80, 120, 255)
Stroke.Thickness = 1.5
Stroke.Parent = MainFrame

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(80, 120, 255)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

-- fix bottom corners of title
local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0.5, 0)
TitleFix.Position = UDim2.new(0, 0, 0.5, 0)
TitleFix.BackgroundColor3 = Color3.fromRGB(80, 120, 255)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "⚡ AIMBOT"
TitleLabel.Size = UDim2.new(1, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.Parent = TitleBar

-- ============================================
-- HELPER: buat element GUI
-- ============================================
local function MakeLabel(text, yPos)
    local lbl = Instance.new("TextLabel")
    lbl.Text = text
    lbl.Size = UDim2.new(1, -20, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(180, 180, 200)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = MainFrame
    return lbl
end

local function MakeToggle(text, yPos, setting, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundColor3 = Settings[setting] and Color3.fromRGB(80, 120, 255) or Color3.fromRGB(40, 40, 55)
    btn.BorderSizePixel = 0
    btn.Text = text .. ": " .. (Settings[setting] and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = MainFrame

    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = btn

    btn.MouseButton1Click:Connect(function()
        Settings[setting] = not Settings[setting]
        btn.BackgroundColor3 = Settings[setting] and Color3.fromRGB(80, 120, 255) or Color3.fromRGB(40, 40, 55)
        btn.Text = text .. ": " .. (Settings[setting] and "ON" or "OFF")
        if callback then callback(Settings[setting]) end
    end)
    return btn
end

local function MakeSlider(text, yPos, setting, min, max, isFloat)
    local lbl = MakeLabel(text .. ": " .. Settings[setting], yPos)

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 10)
    track.Position = UDim2.new(0, 10, 0, yPos + 20)
    track.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    track.BorderSizePixel = 0
    track.Parent = MainFrame

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 5)
    tc.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((Settings[setting] - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(80, 120, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 5)
    fc.Parent = fill

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((Settings[setting] - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Text = ""
    knob.Parent = track

    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local dragging = false
    knob.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    RunService.RenderStepped:Connect(function()
        if dragging then
            local mouseX = UserInputService:GetMouseLocation().X
            local trackPos = track.AbsolutePosition.X
            local trackSize = track.AbsoluteSize.X
            local ratio = math.clamp((mouseX - trackPos) / trackSize, 0, 1)
            local val = min + (max - min) * ratio
            val = isFloat and math.floor(val * 100) / 100 or math.floor(val)
            Settings[setting] = val
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            knob.Position = UDim2.new(ratio, 0, 0.5, 0)
            lbl.Text = text .. ": " .. val
        end
    end)
end

-- ============================================
-- BUILD GUI ELEMENTS
-- ============================================
local yOff = 46

MakeToggle("Aimbot", yOff, "Enabled")        yOff = yOff + 34
MakeToggle("Team Check", yOff, "TeamCheck")   yOff = yOff + 34
MakeToggle("Wall Check", yOff, "WallCheck")   yOff = yOff + 34
MakeToggle("FOV Circle", yOff, "FOVVisible", function(v) fovCircle.Visible = v end) yOff = yOff + 38

MakeSlider("FOV", yOff, "FOV", 50, 500, false)         yOff = yOff + 38
MakeSlider("Smooth", yOff, "Smoothness", 0.01, 0.5, true) yOff = yOff + 34

-- ============================================
-- FOV CIRCLE
-- ============================================
fovCircle = Instance.new("Frame")   -- upvalue biar bisa diakses toggle
fovCircle.Name = "FOVCircle"
fovCircle.Size = UDim2.new(0, Settings.FOV * 2, 0, Settings.FOV * 2)
fovCircle.Position = UDim2.new(0.5, -Settings.FOV, 0.5, -Settings.FOV)
fovCircle.BackgroundTransparency = 1
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Visible = Settings.FOVVisible
fovCircle.Parent = ScreenGui

local fovUICorner = Instance.new("UICorner")
fovUICorner.CornerRadius = UDim.new(1, 0)
fovUICorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(80, 120, 255)
fovStroke.Thickness = 1.5
fovStroke.Parent = fovCircle

-- ============================================
-- AIMBOT CORE LOGIC
-- ============================================
local function IsWallBetween(origin, target)
    local direction = (target - origin)
    local ray = Ray.new(origin, direction)
    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    if hit then
        local hitPlayer = Players:GetPlayerFromCharacter(hit.Parent)
        return hitPlayer == nil
    end
    return false
end

local function GetTarget()
    local closestDist = Settings.FOV
    local target = nil
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Settings.TeamCheck and player.Team == LocalPlayer.Team then continue end

        local char = player.Character
        if not char then continue end

        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end

        local part = char:FindFirstChild(Settings.AimPart)
        if not part then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
        if dist < closestDist then
            if Settings.WallCheck then
                local origin = Camera.CFrame.Position
                if IsWallBetween(origin, part.Position) then continue end
            end
            closestDist = dist
            target = part
        end
    end

    return target
end

local function SmoothAim(target)
    if not target then return end

    local targetPos = target.Position
    -- Prediction
    if Settings.PredictionEnabled and target.Parent and target.Parent:FindFirstChild("HumanoidRootPart") then
        local vel = target.Parent.HumanoidRootPart.AssemblyLinearVelocity
        targetPos = targetPos + vel * Settings.PredictionStrength
    end

    local currentAngle = Camera.CFrame
    local goalCF = CFrame.lookAt(currentAngle.Position, targetPos)

    -- Smooth lerp
    Camera.CFrame = currentAngle:Lerp(goalCF, Settings.Smoothness)
end

-- ============================================
-- UPDATE LOOP
-- ============================================
RunService.RenderStepped:Connect(function()
    -- Update FOV circle size
    fovCircle.Size = UDim2.new(0, Settings.FOV * 2, 0, Settings.FOV * 2)

    if not Settings.Enabled then return end

    local holding = UserInputService:IsMouseButtonPressed(Settings.TriggerKey)
    if not holding then return end

    local target = GetTarget()
    if target then
        SmoothAim(target)
    end
end)

-- ============================================
-- KEYBIND: RightAlt = Toggle GUI
-- ============================================
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightAlt then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("[AIMBOT] Loaded! Tahan RMB untuk aim | RAlt = toggle GUI")
