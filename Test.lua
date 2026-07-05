-- =====================================================
--  SKEET.CS | BROOKHAVEN EDITION (SPIN BOT ADDED)
--  Visuals | Aimbot | Players | Misc (Spin, Fly, BHop)
-- =====================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")

-- ===== CONFIGURATION =====
local Config = {
    Visuals = {
        Enabled = false,
        Box = true,
        Name = true,
        Health = true,
        Distance = true,
        Tracer = true,
        Fov = false,
        FovRadius = 120,
    },
    Aimbot = {
        Enabled = false,
        Smoothness = 0.25,
        Fov = 150,
        Key = Enum.KeyCode.RightButton,
        VisibleCheck = false,
        TeamCheck = false,
        HitPart = "Head",
    },
    Triggerbot = {
        Enabled = false,
        Delay = 0.05,
        Key = Enum.KeyCode.LeftAlt,
    },
    Misc = {
        BHop = false,
        InfiniteJump = false,
        Fly = false,
        FlySpeed = 60,
        SpinBot = false,        -- <-- SPIN BOT
        SpinSpeed = 10,         -- გრადუსი/ფრეიმი
    },
    Players = {
        KillAll = false,
        FlingAll = false,
        TeleportAll = false,
        FreezeAll = false,
    }
}

-- ===== SPIN BOT VARIABLE =====
local spinAngle = 0

-- ===== DRAWING SYSTEM =====
local ESPObjects = {}
local FovCircle = Drawing.new("Circle")
FovCircle.Thickness = 1
FovCircle.NumSides = 60
FovCircle.Transparency = 0.4
FovCircle.Color = Color3.fromRGB(0, 200, 255)
FovCircle.Filled = false
FovCircle.Visible = false
table.insert(ESPObjects, FovCircle)

local function ClearESP()
    for _, obj in pairs(ESPObjects) do
        pcall(function() obj:Remove() end)
    end
    ESPObjects = {}
    FovCircle = Drawing.new("Circle")
    FovCircle.Thickness = 1
    FovCircle.NumSides = 60
    FovCircle.Transparency = 0.4
    FovCircle.Color = Color3.fromRGB(0, 200, 255)
    FovCircle.Filled = false
    FovCircle.Visible = false
    table.insert(ESPObjects, FovCircle)
end

local function AddDrawing(drawType, props)
    local obj = Drawing.new(drawType)
    if drawType == "Square" then
        obj.Thickness = 1
        obj.Filled = false
    elseif drawType == "Text" then
        obj.Size = 13
        obj.Center = true
        obj.Outline = true
    elseif drawType == "Line" then
        obj.Thickness = 1
    end
    for k, v in pairs(props) do
        obj[k] = v
    end
    table.insert(ESPObjects, obj)
    return obj
end

-- ===== VISUALS UPDATE =====
local function UpdateVisuals()
    ClearESP()
    if not Config.Visuals.Enabled then return end

    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    for _, plr in pairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local tChar = plr.Character
        if not tChar then continue end
        local hrp = tChar:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local head = tChar:FindFirstChild("Head") or hrp
        local hum = tChar:FindFirstChild("Humanoid")
        if not hum then continue end

        local screenPos, onScreen = Camera:WorldToScreenPoint(hrp.Position)
        if not onScreen then continue end

        local dist = (hrp.Position - root.Position).Magnitude
        if dist > 800 then continue end

        local headScreen, _ = Camera:WorldToScreenPoint(head.Position)
        local boxSize = math.clamp(180 / (dist / 10), 20, 140)
        local x = screenPos.X - boxSize / 2
        local y = headScreen.Y - boxSize * 0.25
        local height = boxSize * 1.1

        local health = hum.Health / hum.MaxHealth
        local color = Color3.fromRGB(255 - health * 255, health * 255, 0)

        if Config.Visuals.Box then
            AddDrawing("Square", {
                Position = Vector2.new(x, y),
                Size = Vector2.new(boxSize, height),
                Color = Color3.fromRGB(0, 200, 255),
                Transparency = 0.7,
                Visible = true
            })
            AddDrawing("Square", {
                Position = Vector2.new(x - 1, y - 1),
                Size = Vector2.new(boxSize + 2, height + 2),
                Color = Color3.fromRGB(0, 100, 200),
                Transparency = 0.3,
                Visible = true
            })
        end
        if Config.Visuals.Name then
            AddDrawing("Text", {
                Position = Vector2.new(x + boxSize / 2, y - 18),
                Text = plr.Name,
                Color = Color3.fromRGB(255, 255, 255),
                Size = 13,
                Visible = true
            })
        end
        if Config.Visuals.Health then
            AddDrawing("Square", {
                Position = Vector2.new(x, y - 6),
                Size = Vector2.new(boxSize, 4),
                Color = Color3.fromRGB(30, 30, 30),
                Filled = true,
                Transparency = 0.8,
                Visible = true
            })
            AddDrawing("Square", {
                Position = Vector2.new(x, y - 6),
                Size = Vector2.new(boxSize * health, 4),
                Color = color,
                Filled = true,
                Transparency = 0.9,
                Visible = true
            })
        end
        if Config.Visuals.Distance then
            AddDrawing("Text", {
                Position = Vector2.new(x + boxSize / 2, y + height + 4),
                Text = string.format("%.1fm", dist),
                Color = Color3.fromRGB(180, 180, 180),
                Size = 11,
                Visible = true
            })
        end
        if Config.Visuals.Tracer then
            AddDrawing("Line", {
                From = Vector2.new(screenPos.X, screenPos.Y),
                To = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y),
                Color = Color3.fromRGB(0, 200, 255),
                Thickness = 1,
                Transparency = 0.5,
                Visible = true
            })
        end
    end

    if Config.Visuals.Fov then
        local mousePos = UIS:GetMouseLocation()
        FovCircle.Position = mousePos
        FovCircle.Radius = Config.Aimbot.Fov
        FovCircle.Visible = true
    else
        FovCircle.Visible = false
    end
end

-- ===== AIMBOT =====
local function GetAimTarget()
    local char = LocalPlayer.Character
    if not char then return nil end

    local mousePos = UIS:GetMouseLocation()
    local bestTarget = nil
    local bestDist = Config.Aimbot.Fov

    for _, plr in pairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        if Config.Aimbot.TeamCheck and plr.Team == LocalPlayer.Team then continue end

        local tChar = plr.Character
        if not tChar then continue end
        local targetPart = tChar:FindFirstChild(Config.Aimbot.HitPart) or tChar:FindFirstChild("HumanoidRootPart")
        if not targetPart then continue end

        if Config.Aimbot.VisibleCheck then
            local ray = Ray.new(Camera.CFrame.Position, (targetPart.Position - Camera.CFrame.Position).Unit * 1000)
            local hit = Workspace:FindPartOnRay(ray, char)
            if hit and hit.Parent ~= tChar then continue end
        end

        local screenPos, onScreen = Camera:WorldToScreenPoint(targetPart.Position)
        if not onScreen then continue end

        local dx = screenPos.X - mousePos.X
        local dy = screenPos.Y - mousePos.Y
        local dist = math.sqrt(dx * dx + dy * dy)

        if dist < bestDist then
            bestDist = dist
            bestTarget = {plr = plr, part = targetPart, screen = screenPos, dx = dx, dy = dy}
        end
    end
    return bestTarget
end

-- ===== MAIN LOOPS =====
RunService.RenderStepped:Connect(UpdateVisuals)

-- Aimbot
RunService.RenderStepped:Connect(function()
    if not Config.Aimbot.Enabled then return end
    local target = GetAimTarget()
    if not target then return end

    local keyHeld = false
    if Config.Aimbot.Key == Enum.KeyCode.RightButton then
        keyHeld = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    else
        keyHeld = UIS:IsKeyDown(Config.Aimbot.Key)
    end
    if not keyHeld then return end

    local mousePos = UIS:GetMouseLocation()
    local dx = target.screen.X - mousePos.X
    local dy = target.screen.Y - mousePos.Y
    local smooth = Config.Aimbot.Smoothness or 0.25

    dx = dx * smooth
    dy = dy * smooth

    if math.abs(dx) > 0.5 or math.abs(dy) > 0.5 then
        pcall(function() mousemoverel(dx, dy) end)
    end
end)

-- Triggerbot
RunService.RenderStepped:Connect(function()
    if not Config.Triggerbot.Enabled then return end
    if not UIS:IsKeyDown(Config.Triggerbot.Key) then return end
    local target = GetAimTarget()
    if target then
        task.wait(Config.Triggerbot.Delay)
        VIM:SendMouseButtonEvent(Enum.UserInputType.MouseButton1, true, false, 0)
        task.wait(0.01)
        VIM:SendMouseButtonEvent(Enum.UserInputType.MouseButton1, false, false, 0)
    end
end)

-- ===== SPIN BOT =====
local function ToggleSpin()
    Config.Misc.SpinBot = not Config.Misc.SpinBot
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.AutoRotate = not Config.Misc.SpinBot
    end
    if not Config.Misc.SpinBot then
        spinAngle = 0
    end
end

RunService.RenderStepped:Connect(function()
    if not Config.Misc.SpinBot then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local hum = char:FindFirstChild("Humanoid")
    if hum then
        hum.AutoRotate = false
    end
    spinAngle = (spinAngle or 0) + (Config.Misc.SpinSpeed or 10)
    if spinAngle >= 360 then spinAngle = spinAngle - 360 end
    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(spinAngle), 0)
end)

-- ===== BHop =====
local SpacePressed = false
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space then SpacePressed = true end
end)
UIS.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space then SpacePressed = false end
end)

RunService.RenderStepped:Connect(function()
    if not Config.Misc.BHop then return end
    if not SpacePressed then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if not hum then return end
    if hum.FloorMaterial == Enum.Material.Air then return end
    hum:ChangeState(Enum.HumanoidStateType.Jumping)
end)

-- Infinite Jump
UIS.JumpRequest:Connect(function()
    if Config.Misc.InfiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ===== FLY =====
local FlyVel = nil
local function ToggleFly()
    Config.Misc.Fly = not Config.Misc.Fly
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local hum = char:FindFirstChild("Humanoid")

    if Config.Misc.Fly then
        if hum then hum.PlatformStand = true end
        FlyVel = Instance.new("BodyVelocity")
        FlyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        FlyVel.Velocity = Vector3.new(0, 0, 0)
        FlyVel.Parent = hrp
    else
        if hum then hum.PlatformStand = false end
        if FlyVel then FlyVel:Destroy(); FlyVel = nil end
    end
end

RunService.RenderStepped:Connect(function()
    if not Config.Misc.Fly then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp or not FlyVel then return end

    local vel = Vector3.new(0, 0, 0)
    local f = hrp.CFrame.LookVector
    local r = hrp.CFrame.RightVector
    local u = hrp.CFrame.UpVector
    local spd = Config.Misc.FlySpeed or 60

    if UIS:IsKeyDown(Enum.KeyCode.W) then vel = vel + f * spd end
    if UIS:IsKeyDown(Enum.KeyCode.S) then vel = vel - f * spd end
    if UIS:IsKeyDown(Enum.KeyCode.A) then vel = vel - r * spd end
    if UIS:IsKeyDown(Enum.KeyCode.D) then vel = vel + r * spd end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then vel = vel + u * spd end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - u * spd end

    FlyVel.Velocity = vel
end)

-- ===== PLAYERS ACTIONS =====
local function KillAll()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.Health = 0
        end
    end
end

local function FlingAll()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = plr.Character.HumanoidRootPart
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bv.Velocity = Vector3.new(math.random(-500, 500), 500, math.random(-500, 500))
            bv.Parent = hrp
            task.wait(0.1)
            bv:Destroy()
        end
    end
end

local function TeleportAllToMe()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            plr.Character.HumanoidRootPart.CFrame = root.CFrame + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))
        end
    end
end

local function FreezeAll()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.PlatformStand = true
        end
    end
end

local function UnfreezeAll()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.PlatformStand = false
        end
    end
end

-- ===== SKEET-STYLE GUI =====
local function BuildGUI()
    local sg = Instance.new("ScreenGui")
    sg.Name = "SkeetBrookhaven"
    sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
    sg.ResetOnSpawn = false

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 380, 0, 510)
    main.Position = UDim2.new(0.5, -190, 0.5, -255)
    main.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
    main.BackgroundTransparency = 0.05
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true
    main.Parent = sg
    Instance.new("UICorner").CornerRadius = UDim.new(0, 6)

    local border = Instance.new("UIStroke")
    border.Color = Color3.fromRGB(0, 150, 255)
    border.Thickness = 1
    border.Transparency = 0.5
    border.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = "SKEET.CS // BROOKHAVEN"
    title.TextColor3 = Color3.fromRGB(0, 200, 255)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = main

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 28, 0, 28)
    close.Position = UDim2.new(1, -32, 0, 1)
    close.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    close.Text = "✕"
    close.TextColor3 = Color3.new(1,1,1)
    close.TextScaled = true
    close.Font = Enum.Font.GothamBold
    close.Parent = main
    close.MouseButton1Click:Connect(function() sg:Destroy() end)

    local tabs = {"Visuals", "Aimbot", "Players", "Misc"}
    local tabBtns = {}
    local tabFrame = Instance.new("Frame")
    tabFrame.Size = UDim2.new(1, 0, 0, 30)
    tabFrame.Position = UDim2.new(0, 0, 0, 30)
    tabFrame.BackgroundTransparency = 1
    tabFrame.Parent = main

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -10, 1, -70)
    content.Position = UDim2.new(0, 5, 0, 65)
    content.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
    content.BackgroundTransparency = 0.2
    content.BorderSizePixel = 0
    content.Parent = main
    Instance.new("UICorner").CornerRadius = UDim.new(0, 4)

    local function ClearContent()
        for _, v in pairs(content:GetChildren()) do
            if v:IsA("Frame") or v:IsA("TextButton") or v:IsA("ScrollingFrame") then
                v:Destroy()
            end
        end
    end

    local function Btn(parent, txt, y, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.9, 0, 0, 28)
        b.Position = UDim2.new(0.05, 0, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        b.Text = txt
        b.TextColor3 = Color3.new(1,1,1)
        b.TextScaled = true
        b.Font = Enum.Font.GothamSemibold
        b.BorderSizePixel = 0
        b.Parent = parent
        Instance.new("UICorner").CornerRadius = UDim.new(0, 4)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local function Slider(parent, txt, y, min, max, def, cb)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0.9, 0, 0, 40)
        f.Position = UDim2.new(0.05, 0, 0, y)
        f.BackgroundTransparency = 1
        f.Parent = parent

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0.5, 0, 0.5, 0)
        l.BackgroundTransparency = 1
        l.Text = txt..": "..def
        l.TextColor3 = Color3.fromRGB(200,200,200)
        l.TextScaled = true
        l.Font = Enum.Font.GothamMedium
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = f

        local sl = Instance.new("TextButton")
        sl.Size = UDim2.new(0.4, 0, 0.5, 0)
        sl.Position = UDim2.new(0.5, 10, 0.25, 0)
        sl.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
        sl.Text = ""
        sl.BorderSizePixel = 0
        sl.Parent = f
        Instance.new("UICorner").CornerRadius = UDim.new(0, 6)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((def-min)/(max-min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
        fill.BorderSizePixel = 0
        fill.Parent = sl
        Instance.new("UICorner").CornerRadius = UDim.new(0, 6)

        local drag = false
        sl.MouseButton1Down:Connect(function() drag = true end)
        sl.MouseButton1Up:Connect(function() drag = false end)
        sl.MouseLeave:Connect(function() drag = false end)
        sl.MouseMoved:Connect(function()
            if drag then
                local x = (Mouse.X - sl.AbsolutePosition.X) / sl.AbsoluteSize.X
                local val = math.clamp(x, 0, 1)
                local res = math.round(min + (max - min) * val)
                fill.Size = UDim2.new(val, 0, 1, 0)
                l.Text = txt..": "..res
                cb(res)
            end
        end)
        return f
    end

    local function UpdateTab(tab)
        ClearContent()
        if tab == "Visuals" then
            local y = 5
            Btn(content, "Visuals: " .. (Config.Visuals.Enabled and "ON" or "OFF"), y, function()
                Config.Visuals.Enabled = not Config.Visuals.Enabled
            end)
            y = y + 33
            Btn(content, "Box: " .. (Config.Visuals.Box and "ON" or "OFF"), y, function()
                Config.Visuals.Box = not Config.Visuals.Box
            end)
            y = y + 33
            Btn(content, "Name: " .. (C
