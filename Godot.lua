--[======================================================================]--
--         GDOT HUB // UNIVERSAL FE & MOBILE SUITE (DELTA / ANDROID)      --
--[======================================================================]--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Limpa execução anterior do Gdot
local UI_NAME = "GdotHub_Universal"
pcall(function()
    if CoreGui:FindFirstChild(UI_NAME) then CoreGui[UI_NAME]:Destroy() end
    if CoreGui:FindFirstChild(UI_NAME .. "_Loader") then CoreGui[UI_NAME .. "_Loader"]:Destroy() end
end)
pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        if pg:FindFirstChild(UI_NAME) then pg[UI_NAME]:Destroy() end
        if pg:FindFirstChild(UI_NAME .. "_Loader") then pg[UI_NAME .. "_Loader"]:Destroy() end
    end
end)

-- =========================================================================
-- PALETA & UTILITÁRIOS
-- =========================================================================
local T = {
    Bg        = Color3.fromRGB(12, 13, 18),
    Sidebar   = Color3.fromRGB(16, 18, 25),
    Surface   = Color3.fromRGB(22, 25, 34),
    SurfaceUp = Color3.fromRGB(30, 34, 46),
    Border    = Color3.fromRGB(46, 52, 70),
    Text      = Color3.fromRGB(242, 245, 252),
    Muted     = Color3.fromRGB(138, 148, 170),
    Moon      = Color3.fromRGB(232, 238, 255),
    Accent    = Color3.fromRGB(129, 140, 248), -- Lunar Indigo
    Green     = Color3.fromRGB(52, 211, 153),
    Red       = Color3.fromRGB(248, 113, 113)
}

local Connections = {}
local function track(conn)
    if conn then table.insert(Connections, conn) end
    return conn
end

local function addCorner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = obj
    return c
end

local function addStroke(obj, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or T.Border
    s.Thickness = thick or 1
    s.Transparency = trans or 0.35
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function detectExecutor()
    local name = "Executor Universal"
    pcall(function()
        if typeof(identifyexecutor) == "function" then
            local ex = identifyexecutor()
            if ex then name = tostring(ex) end
        elseif typeof(getexecutorname) == "function" then
            local ex = getexecutorname()
            if ex then name = tostring(ex) end
        end
    end)
    return name
end

local function getRigType()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.RigType == Enum.HumanoidRigType.R15 then
        return "R15"
    end
    return "R6"
end

local GameName = "Roblox"
pcall(function()
    local info = MarketplaceService:GetProductInfo(game.PlaceId)
    if info and info.Name then GameName = info.Name end
end)

-- =========================================================================
-- 1. TELA DE CARREGAMENTO BONITA (LUA GIRANDO + BARRA)
-- =========================================================================
do
    local loaderGui = Instance.new("ScreenGui")
    loaderGui.Name = UI_NAME .. "_Loader"
    loaderGui.ResetOnSpawn = false
    loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okC = pcall(function() loaderGui.Parent = CoreGui end)
    if not okC or not loaderGui.Parent then
        loaderGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    local card = Instance.new("Frame", loaderGui)
    card.Size = UDim2.new(0, 300, 0, 196)
    card.Position = UDim2.new(0.5, -150, 0.5, -98)
    card.BackgroundColor3 = T.Bg
    card.BorderSizePixel = 0
    addCorner(card, 16)
    addStroke(card, T.Accent, 1.4, 0.25)

    local bgGrad = Instance.new("UIGradient", card)
    bgGrad.Color = ColorSequence.new(Color3.fromRGB(18, 21, 32), Color3.fromRGB(10, 11, 16))
    bgGrad.Rotation = 135

    -- Palco da Lua
    local moonStage = Instance.new("Frame", card)
    moonStage.Size = UDim2.new(0, 82, 0, 82)
    moonStage.Position = UDim2.new(0.5, -41, 0, 16)
    moonStage.BackgroundTransparency = 1

    -- Anel Orbital Giratório
    local orbitRing = Instance.new("Frame", moonStage)
    orbitRing.Size = UDim2.new(0, 74, 0, 74)
    orbitRing.Position = UDim2.new(0.5, -37, 0.5, -37)
    orbitRing.BackgroundTransparency = 1
    addCorner(orbitRing, 99)
    local ringStroke = addStroke(orbitRing, T.Accent, 1.5, 0.15)
    local ringGrad = Instance.new("UIGradient", ringStroke)
    ringGrad.Color = ColorSequence.new(T.Moon, T.Bg)
    ringGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.6, 0.7),
        NumberSequenceKeypoint.new(1, 1)
    })

    -- Estrelinhas ao redor
    local stars = {}
    local starOffsets = {
        UDim2.new(0, 6, 0, 14),
        UDim2.new(1, -10, 0, 22),
        UDim2.new(0, 16, 1, -12)
    }
    for _, pos in ipairs(starOffsets) do
        local st = Instance.new("Frame", moonStage)
        st.Size = UDim2.new(0, 4, 0, 4)
        st.Position = pos
        st.BackgroundColor3 = T.Moon
        st.BorderSizePixel = 0
        addCorner(st, 9)
        table.insert(stars, st)
    end

    -- Lua Crescente Giratória (feita com círculos vetoriais)
    local moonSpinner = Instance.new("Frame", moonStage)
    moonSpinner.Size = UDim2.new(0, 46, 0, 46)
    moonSpinner.Position = UDim2.new(0.5, -23, 0.5, -23)
    moonSpinner.BackgroundTransparency = 1

    local moonGlow = Instance.new("Frame", moonSpinner)
    moonGlow.Size = UDim2.new(0, 42, 0, 42)
    moonGlow.Position = UDim2.new(0.5, -21, 0.5, -21)
    moonGlow.BackgroundColor3 = T.Moon
    moonGlow.BorderSizePixel = 0
    addCorner(moonGlow, 99)
    local mGrad = Instance.new("UIGradient", moonGlow)
    mGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(175, 190, 250))
    mGrad.Rotation = 45

    local moonShadow = Instance.new("Frame", moonSpinner)
    moonShadow.Size = UDim2.new(0, 35, 0, 35)
    moonShadow.Position = UDim2.new(0.5, -9, 0.5, -24)
    moonShadow.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
    moonShadow.BorderSizePixel = 0
    addCorner(moonShadow, 99)

    -- Título & Status
    local brand = Instance.new("TextLabel", card)
    brand.Size = UDim2.new(1, 0, 0, 26)
    brand.Position = UDim2.new(0, 0, 0, 102)
    brand.BackgroundTransparency = 1
    brand.TextColor3 = T.Text
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 20
    brand.Text = "gdot"

    local sub = Instance.new("TextLabel", card)
    sub.Size = UDim2.new(1, -30, 0, 18)
    sub.Position = UDim2.new(0, 15, 0, 130)
    sub.BackgroundTransparency = 1
    sub.TextColor3 = T.Muted
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 11
    sub.Text = "Preparando ambiente..."

    -- Barra de Progresso
    local barBg = Instance.new("Frame", card)
    barBg.Size = UDim2.new(1, -48, 0, 6)
    barBg.Position = UDim2.new(0, 24, 0, 160)
    barBg.BackgroundColor3 = T.Surface
    barBg.BorderSizePixel = 0
    addCorner(barBg, 99)

    local barFill = Instance.new("Frame", barBg)
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = T.Moon
    barFill.BorderSizePixel = 0
    addCorner(barFill, 99)
    local bGrad = Instance.new("UIGradient", barFill)
    bGrad.Color = ColorSequence.new(T.Accent, T.Moon)

    -- Animação da Lua Girando em 60 FPS
    local spinConn = RunService.RenderStepped:Connect(function(dt)
        moonSpinner.Rotation = (moonSpinner.Rotation + dt * 115) % 360
        orbitRing.Rotation = (orbitRing.Rotation - dt * 180) % 360
        for i, st in ipairs(stars) do
            st.BackgroundTransparency = 0.2 + 0.65 * (0.5 + 0.5 * math.sin(os.clock() * 4 + i * 1.7))
        end
    end)

    local steps = {
        { p = 0.28, t = "Detectando " .. detectExecutor() .. "..." },
        { p = 0.58, t = "Verificando Rig (" .. getRigType() .. ") & Módulos FE..." },
        { p = 0.86, t = "Construindo Hub Mobile..." },
        { p = 1.00, t = "Bem-vindo ao gdot!" }
    }

    for _, st in ipairs(steps) do
        sub.Text = st.t
        TweenService:Create(barFill, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(st.p, 0, 1, 0)
        }):Play()
        task.wait(0.38)
    end

    task.wait(0.25)
    spinConn:Disconnect()
    loaderGui:Destroy()
end

-- =========================================================================
-- 2. MOTORES FE UNIVERSAIS (FUNCIONAM EM QUALQUER JOGO R6 / R15)
-- =========================================================================
local State = {
    -- Target / Follow
    TargetMode = "Mais Próximo", -- ou Player object
    SelectedPlayer = nil,
    FollowActive = false,
    OrbitActive = false,
    SpectateActive = false,
    FollowConn = nil,
    OrbitAngle = 0,

    -- FE Spin & Físicas
    SpinActive = false,
    SpinSpeed = 35,
    SpinObj = nil,
    JitterActive = false,
    JitterConn = nil,
    FreezeActive = false,
    CrazyWalkActive = false,
    LookNearestActive = false,
    LookConn = nil,

    -- FE Animações
    CurrentAnim = nil,
    CurrentTrack = nil,
    AnimSpeed = 2.4,
    AnimLoopConn = nil,

    -- Sua / Personagem
    FlyActive = false,
    FlySpeed = 55,
    FlyVert = 0,
    FlyConn = nil,
    FlyBV = nil,
    FlyBG = nil,
    InfJumpActive = false,
    NoclipActive = false,
    NoclipConn = nil,
    AntiAfkActive = false,
    CustomWalkSpeed = 16,
    CustomJumpPower = 50,
    MoveOverrideConn = nil
}

-- Helper para achar o alvo atual
local function getTargetCharacter()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil end

    if State.SelectedPlayer and State.SelectedPlayer.Parent == Players then
        local ch = State.SelectedPlayer.Character
        if ch and ch:FindFirstChild("HumanoidRootPart") then
            return ch, State.SelectedPlayer
        end
    end

    local nearestChar, nearestPlr, minDist = nil, nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (myRoot.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < minDist then
                minDist = d
                nearestChar = p.Character
                nearestPlr = p
            end
        end
    end
    return nearestChar, nearestPlr
end

-- 2A. Follow (Andar Atrás) & Orbitar
local function stopFollowOrbit()
    State.FollowActive = false
    State.OrbitActive = false
    if State.FollowConn then
        State.FollowConn:Disconnect()
        State.FollowConn = nil
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum and root then
        pcall(function() hum:MoveTo(root.Position) end)
    end
end

local function startFollowLoop()
    if State.FollowConn then State.FollowConn:Disconnect() end
    local nextStep = 0
    State.FollowConn = RunService.Heartbeat:Connect(function(dt)
        if not State.FollowActive and not State.OrbitActive then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end

        local tChar = getTargetCharacter()
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        if not tRoot then return end

        if State.OrbitActive then
            State.OrbitAngle = (State.OrbitAngle + dt * 3.2) % (math.pi * 2)
            local radius = 4.2
            local offset = Vector3.new(math.cos(State.OrbitAngle) * radius, 0, math.sin(State.OrbitAngle) * radius)
            local dest = tRoot.Position + offset
            if tick() >= nextStep then
                nextStep = tick() + 0.08
                hum:MoveTo(dest)
            end
            if (root.Position - tRoot.Position).Magnitude <= 8 then
                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z))
            end
        elseif State.FollowActive then
            local behind = (tRoot.CFrame * CFrame.new(0, 0, 2.7)).Position
            if tick() >= nextStep then
                nextStep = tick() + 0.11
                hum:MoveTo(behind)
            end
            if (root.Position - behind).Magnitude <= 3.8 then
                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z))
            end
        end
    end)
end

-- 2B. Spectate
local function setSpectate(enabled)
    State.SpectateActive = enabled
    if enabled then
        local tChar = getTargetCharacter()
        local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
        if tHum and Workspace.CurrentCamera then
            Workspace.CurrentCamera.CameraSubject = tHum
        end
    else
        local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if myHum and Workspace.CurrentCamera then
            Workspace.CurrentCamera.CameraSubject = myHum
        end
    end
end

-- 2C. FE Spin (Física replicada no servidor)
local function setSpin(enabled)
    State.SpinActive = enabled
    if State.SpinObj then
        pcall(function() State.SpinObj:Destroy() end)
        State.SpinObj = nil
    end
    if enabled then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local bav = Instance.new("BodyAngularVelocity")
            bav.Name = "GdotSpin"
            bav.MaxTorque = Vector3.new(0, math.huge, 0)
            bav.P = 1250
            bav.AngularVelocity = Vector3.new(0, State.SpinSpeed, 0)
            bav.Parent = root
            State.SpinObj = bav
        end
    end
end

-- 2D. FE Jitter / Tremor
local function setJitter(enabled)
    State.JitterActive = enabled
    if State.JitterConn then
        State.JitterConn:Disconnect()
        State.JitterConn = nil
    end
    if enabled then
        local dir = 1
        State.JitterConn = RunService.Heartbeat:Connect(function()
            if not State.JitterActive then return end
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                dir = -dir
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(dir * 28), 0)
            end
        end)
    end
end

-- 2E. FE Estátua (Freeze)
local function setFreeze(enabled)
    State.FreezeActive = enabled
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        root.Anchored = enabled
    end
end

-- 2F. FE Look At Nearest
local function setLookNearest(enabled)
    State.LookNearestActive = enabled
    if State.LookConn then
        State.LookConn:Disconnect()
        State.LookConn = nil
    end
    if enabled then
        State.LookConn = RunService.RenderStepped:Connect(function()
            if not State.LookNearestActive then return end
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local tChar = getTargetCharacter()
            local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
            if root and tRoot then
                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z))
            end
        end)
    end
end

-- 2G. Catálogo de Animações FE Universais (IDs Oficiais Roblox R6/R15)
local FE_ANIMS = {
    { Name = "Jerk (Loop)",    R15 = "rbxassetid://698251653", R6 = "rbxassetid://72042024",  TimeLoop = { R15 = {0.58, 0.72}, R6 = {0.55, 0.69} } },
    { Name = "Fling Arms",     R15 = "rbxassetid://754656200", R6 = "rbxassetid://259438880" },
    { Name = "Spinner",        R15 = "rbxassetid://754658275", R6 = "rbxassetid://188632011" },
    { Name = "Levitar",        R15 = "rbxassetid://717879555", R6 = "rbxassetid://313762630" },
    { Name = "Desmaiar",       R15 = "rbxassetid://582384156", R6 = "rbxassetid://181526230" },
    { Name = "Zumbi",          R15 = "rbxassetid://708553116", R6 = "rbxassetid://282574440" },
    { Name = "Inclinar (Bend)",R15 = "rbxassetid://696096087", R6 = "rbxassetid://182724289" },
    { Name = "Mortal / Roll",  R15 = "rbxassetid://674871189", R6 = "rbxassetid://136801964" },
    { Name = "Dança 1",        R15 = "rbxassetid://507771019", R6 = "rbxassetid://182435998" },
    { Name = "Dança 2",        R15 = "rbxassetid://507771955", R6 = "rbxassetid://182436842" },
    { Name = "Rir",            R15 = "rbxassetid://507770818", R6 = "rbxassetid://129423131" },
    { Name = "Acenar",         R15 = "rbxassetid://507770239", R6 = "rbxassetid://128777973" }
}

local function stopFEAnim()
    State.CurrentAnim = nil
    if State.AnimLoopConn then
        State.AnimLoopConn:Disconnect()
        State.AnimLoopConn = nil
    end
    if State.CurrentTrack then
        pcall(function()
            State.CurrentTrack:Stop()
            State.CurrentTrack:Destroy()
        end)
        State.CurrentTrack = nil
    end
end

local function playFEAnim(animEntry)
    stopFEAnim()
    if not animEntry then return end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)

    local rig = getRigType()
    local animId = (rig == "R15") and animEntry.R15 or animEntry.R6
    local anim = Instance.new("Animation")
    anim.AnimationId = animId

    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if not ok or not track then return end

    State.CurrentAnim = animEntry
    State.CurrentTrack = track
    track.Priority = Enum.AnimationPriority.Action4

    if animEntry.TimeLoop then
        local win = (rig == "R15") and animEntry.TimeLoop.R15 or animEntry.TimeLoop.R6
        track.Looped = false
        track:Play(0, 1, State.AnimSpeed)
        track.TimePosition = win[1]
        State.AnimLoopConn = RunService.RenderStepped:Connect(function()
            if not State.CurrentTrack then return end
            if (not track.IsPlaying) or track.TimePosition >= win[2] or track.TimePosition < win[1] - 0.05 then
                track:Play(0, 1, State.AnimSpeed)
                track.TimePosition = win[1]
            end
            track:AdjustSpeed(State.AnimSpeed)
        end)
    else
        track.Looped = true
        track:Play(0.1, 1, State.AnimSpeed)
        track:AdjustSpeed(State.AnimSpeed)
    end
end

-- 2H. Mobile Fly (Funciona com o analógico de toque do Android!)
local function stopFly()
    State.FlyActive = false
    State.FlyVert = 0
    if State.FlyConn then State.FlyConn:Disconnect() State.FlyConn = nil end
    if State.FlyBV then pcall(function() State.FlyBV:Destroy() end) State.FlyBV = nil end
    if State.FlyBG then pcall(function() State.FlyBG:Destroy() end) State.FlyBG = nil end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function startFly()
    stopFly()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    State.FlyActive = true
    hum.PlatformStand = true

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    State.FlyBV = bv

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bg.P = 9000
    bg.D = 500
    bg.CFrame = root.CFrame
    bg.Parent = root
    State.FlyBG = bg

    State.FlyConn = RunService.RenderStepped:Connect(function()
        if not State.FlyActive then return end
        local c = LocalPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        local r = c and c:FindFirstChild("HumanoidRootPart")
        local cam = Workspace.CurrentCamera
        if not h or not r or not cam or not State.FlyBV or not State.FlyBG then return end

        h.PlatformStand = true
        local moveDir = h.MoveDirection
        local vel = Vector3.zero

        if moveDir.Magnitude > 0.05 then
            local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            local flatRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
            if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit end
            if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end
            local fwd = moveDir:Dot(flatLook)
            local side = moveDir:Dot(flatRight)
            vel = (cam.CFrame.LookVector * fwd) + (cam.CFrame.RightVector * side)
        end

        vel = vel + Vector3.new(0, State.FlyVert, 0)
        if vel.Magnitude > 1 then vel = vel.Unit end

        State.FlyBV.Velocity = vel * State.FlySpeed
        State.FlyBG.CFrame = cam.CFrame
    end)
end

-- 2I. Noclip
local function setNoclip(enabled)
    State.NoclipActive = enabled
    if State.NoclipConn then
        State.NoclipConn:Disconnect()
        State.NoclipConn = nil
    end
    if enabled then
        State.NoclipConn = RunService.Stepped:Connect(function()
            if not State.NoclipActive then return end
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        local char = LocalPlayer.Character
        if char then
            for _, name in ipairs({"Torso", "UpperTorso", "LowerTorso", "Head", "HumanoidRootPart"}) do
                local p = char:FindFirstChild(name)
                if p and p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end

-- Pulo Infinito
track(UserInputService.JumpRequest:Connect(function()
    if State.InfJumpActive then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- Anti-AFK
track(LocalPlayer.Idled:Connect(function()
    if State.AntiAfkActive then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- WalkSpeed / JumpPower / CrazyWalk loop
State.MoveOverrideConn = track(RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if State.CustomWalkSpeed ~= 16 then hum.WalkSpeed = State.CustomWalkSpeed end
    if State.CustomJumpPower ~= 50 then
        if hum.UseJumpPower then hum.JumpPower = State.CustomJumpPower else hum.JumpHeight = State.CustomJumpPower * 0.144 end
    end
    if State.CrazyWalkActive then
        for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
            if tr.Name == "WalkAnim" or tr.Name == "RunAnim" then
                tr:AdjustSpeed(5.0)
            end
        end
    end
end))

-- =========================================================================
-- 3. ARRASTE UNIVERSAL TOUCH & MOUSE + CONSTRUÇÃO DO HUB & SUB-UIs
-- =========================================================================
local hubGui = Instance.new("ScreenGui")
hubGui.Name = UI_NAME
hubGui.ResetOnSpawn = false
hubGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local okParent = pcall(function() hubGui.Parent = CoreGui end)
if not okParent or not hubGui.Parent then
    hubGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local uiScale = Instance.new("UIScale", hubGui)
local manualScale = nil
local function updateAutoScale()
    if manualScale then
        uiScale.Scale = manualScale
        return
    end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local sx = (vp.X * 0.92) / 480
    local sy = (vp.Y * 0.88) / 290
    uiScale.Scale = math.clamp(math.min(sx, sy), 0.60, 1.15)
end
updateAutoScale()
if Workspace.CurrentCamera then
    track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAutoScale))
end

local blockDragUntil = 0
local function blockDragOn(obj)
    track(obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            blockDragUntil = os.clock() + 0.12
        end
    end))
end

local function makeMovable(surface, target, useBlocker)
    local tracking, moving = false, false
    local dragStart, startPos
    track(surface.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if useBlocker and os.clock() < blockDragUntil then return end
            tracking = true
            moving = false
            dragStart = input.Position
            startPos = target.Position
            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    tracking = false
                    moving = false
                    if endConn then endConn:Disconnect() end
                end
            end)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if tracking and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if not moving and delta.Magnitude > 6 then moving = true end
            if moving then
                target.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end
    end))
end

-- Pílula Flutuante Minimizada (🌙 gdot)
local miniPill = Instance.new("TextButton", hubGui)
miniPill.Size = UDim2.new(0, 92, 0, 32)
miniPill.Position = UDim2.new(0, 16, 0, 16)
miniPill.BackgroundColor3 = T.Bg
miniPill.TextColor3 = T.Moon
miniPill.Font = Enum.Font.GothamBold
miniPill.TextSize = 12
miniPill.Text = "🌙 gdot"
miniPill.Visible = false
addCorner(miniPill, 16)
addStroke(miniPill, T.Accent, 1.3, 0.2)
makeMovable(miniPill, miniPill, false)

-- =========================================================================
-- SUB-UIS INDEPENDENTES (JANELAS FLUTUANTES QUE ABREM POR BOTÃO)
-- =========================================================================
local SubUIs = {}

local function createSubWindow(titleTxt, w, h, defaultPos)
    local win = Instance.new("Frame", hubGui)
    win.Size = UDim2.new(0, w, 0, h)
    win.Position = defaultPos
    win.BackgroundColor3 = T.Bg
    win.BorderSizePixel = 0
    win.Visible = false
    win.ZIndex = 10
    addCorner(win, 12)
    addStroke(win, T.Accent, 1.2, 0.3)
    makeMovable(win, win, true)

    local bar = Instance.new("Frame", win)
    bar.Size = UDim2.new(1, 0, 0, 32)
    bar.BackgroundColor3 = T.Sidebar
    bar.BorderSizePixel = 0
    bar.ZIndex = 11
    addCorner(bar, 12)

    local ttl = Instance.new("TextLabel", bar)
    ttl.Size = UDim2.new(1, -36, 1, 0)
    ttl.Position = UDim2.new(0, 10, 0, 0)
    ttl.BackgroundTransparency = 1
    ttl.TextColor3 = T.Text
    ttl.Font = Enum.Font.GothamBold
    ttl.TextSize = 11
    ttl.TextXAlignment = Enum.TextXAlignment.Left
    ttl.Text = titleTxt
    ttl.ZIndex = 11

    local xBtn = Instance.new("TextButton", bar)
    xBtn.Size = UDim2.new(0, 22, 0, 22)
    xBtn.Position = UDim2.new(1, -27, 0, 5)
    xBtn.BackgroundColor3 = T.SurfaceUp
    xBtn.TextColor3 = T.Muted
    xBtn.Font = Enum.Font.GothamBold
    xBtn.TextSize = 10
    xBtn.Text = "✕"
    xBtn.ZIndex = 12
    addCorner(xBtn, 5)
    xBtn.MouseButton1Click:Connect(function()
        win.Visible = false
    end)

    table.insert(SubUIs, win)
    return win
end

-- SUB-UI 1: TARGET HUB
local targetWin = createSubWindow("🎯 gdot // Target Hub", 240, 238, UDim2.new(0.05, 0, 0.2, 0))
local targetNameLbl = Instance.new("TextLabel", targetWin)
targetNameLbl.Size = UDim2.new(1, -76, 0, 28)
targetNameLbl.Position = UDim2.new(0, 40, 0, 40)
targetNameLbl.BackgroundColor3 = T.Surface
targetNameLbl.TextColor3 = T.Moon
targetNameLbl.Font = Enum.Font.GothamBold
targetNameLbl.TextSize = 11
targetNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
targetNameLbl.Text = "Mais Próximo"
targetNameLbl.ZIndex = 11
addCorner(targetNameLbl, 6)

local prevTargetBtn = Instance.new("TextButton", targetWin)
prevTargetBtn.Size = UDim2.new(0, 26, 0, 28)
prevTargetBtn.Position = UDim2.new(0, 10, 0, 40)
prevTargetBtn.BackgroundColor3 = T.SurfaceUp
prevTargetBtn.TextColor3 = T.Text
prevTargetBtn.Font = Enum.Font.GothamBold
prevTargetBtn.TextSize = 12
prevTargetBtn.Text = "<"
prevTargetBtn.ZIndex = 11
addCorner(prevTargetBtn, 6)

local nextTargetBtn = Instance.new("TextButton", targetWin)
nextTargetBtn.Size = UDim2.new(0, 26, 0, 28)
nextTargetBtn.Position = UDim2.new(1, -36, 0, 40)
nextTargetBtn.BackgroundColor3 = T.SurfaceUp
nextTargetBtn.TextColor3 = T.Text
nextTargetBtn.Font = Enum.Font.GothamBold
nextTargetBtn.TextSize = 12
nextTargetBtn.Text = ">"
nextTargetBtn.ZIndex = 11
addCorner(nextTargetBtn, 6)

local targetIdx = 0 -- 0 = Mais Próximo
local function cycleTarget(step)
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p) end
    end
    targetIdx = targetIdx + step
    if targetIdx < 0 then targetIdx = #list end
    if targetIdx > #list then targetIdx = 0 end
    if targetIdx == 0 or not list[targetIdx] then
        State.SelectedPlayer = nil
        targetNameLbl.Text = "Mais Próximo"
    else
        State.SelectedPlayer = list[targetIdx]
        targetNameLbl.Text = list[targetIdx].DisplayName or list[targetIdx].Name
    end
    if State.SpectateActive then setSpectate(true) end
end
prevTargetBtn.MouseButton1Click:Connect(function() cycleTarget(-1) end)
nextTargetBtn.MouseButton1Click:Connect(function() cycleTarget(1) end)

local function makeSubToggle(parent, y, txt, onToggle)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1, -20, 0, 32)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = T.Surface
    b.TextColor3 = T.Text
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.Text = txt .. ": OFF"
    b.ZIndex = 11
    addCorner(b, 7)
    addStroke(b, T.Border, 1, 0.4)
    local active = false
    b.MouseButton1Click:Connect(function()
        active = not active
        onToggle(active, b)
    end)
    return b, function(val)
        active = val
        b.BackgroundColor3 = val and T.Accent or T.Surface
        b.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Text
        b.Text = txt .. (val and ": ON" or ": OFF")
    end
end

local tFollowBtn, setTFollowVisual
local tOrbitBtn, setTOrbitVisual
tFollowBtn, setTFollowVisual = makeSubToggle(targetWin, 76, "🚶 Andar Atrás", function(on)
    if on then State.OrbitActive = false setTOrbitVisual(false) end
    State.FollowActive = on
    setTFollowVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

tOrbitBtn, setTOrbitVisual = makeSubToggle(targetWin, 114, "🪐 Orbitar Andando", function(on)
    if on then State.FollowActive = false setTFollowVisual(false) end
    State.OrbitActive = on
    setTOrbitVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setTSpecVisual = makeSubToggle(targetWin, 152, "👁 Espionar (Spectate)", function(on)
    setSpectate(on)
end)

local tpOnceBtn = Instance.new("TextButton", targetWin)
tpOnceBtn.Size = UDim2.new(1, -20, 0, 32)
tpOnceBtn.Position = UDim2.new(0, 10, 0, 190)
tpOnceBtn.BackgroundColor3 = T.SurfaceUp
tpOnceBtn.TextColor3 = T.Moon
tpOnceBtn.Font = Enum.Font.GothamBold
tpOnceBtn.TextSize = 11
tpOnceBtn.Text = "⚡ Ir Até (1x)"
tpOnceBtn.ZIndex = 11
addCorner(tpOnceBtn, 7)
tpOnceBtn.MouseButton1Click:Connect(function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local tChar = getTargetCharacter()
    local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
    if root and tRoot then
        root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
    end
end)

-- SUB-UI 2: FE SPIN & FÍSICAS
local physWin = createSubWindow("🌀 gdot // FE Físicas", 220, 206, UDim2.new(0.68, 0, 0.2, 0))
local _, setSpinVisual = makeSubToggle(physWin, 40, "🌀 Pião FE", function(on)
    setSpin(on)
end)
local spinSpdBtn = Instance.new("TextButton", physWin)
spinSpdBtn.Size = UDim2.new(1, -20, 0, 28)
spinSpdBtn.Position = UDim2.new(0, 10, 0, 76)
spinSpdBtn.BackgroundColor3 = T.SurfaceUp
spinSpdBtn.TextColor3 = T.Accent
spinSpdBtn.Font = Enum.Font.Code
spinSpdBtn.TextSize = 10
spinSpdBtn.Text = "Força Pião: 35 (Toque p/ mudar)"
spinSpdBtn.ZIndex = 11
addCorner(spinSpdBtn, 6)
local spinSpeeds = {15, 35, 70, 120}
local spinIdx = 2
spinSpdBtn.MouseButton1Click:Connect(function()
    spinIdx = (spinIdx % #spinSpeeds) + 1
    State.SpinSpeed = spinSpeeds[spinIdx]
    spinSpdBtn.Text = "Força Pião: " .. State.SpinSpeed .. " (Toque p/ mudar)"
    if State.SpinObj then State.SpinObj.AngularVelocity = Vector3.new(0, State.SpinSpeed, 0) end
end)

local _, setJitterVisual = makeSubToggle(physWin, 110, "⚡ FE Jitter / Tremer", function(on)
    setJitter(on)
end)
local _, setFreezeVisual = makeSubToggle(physWin, 148, "🧊 Estátua (Freeze)", function(on)
    setFreeze(on)
end)

-- SUB-UI 3: MOBILE FLY CONTROLLER
local flyWin = createSubWindow("🕊 gdot // Mobile Fly", 220, 180, UDim2.new(0.68, 0, 0.52, 0))
local _, setFlyVisual = makeSubToggle(flyWin, 40, "🕊 Voar (Analógico)", function(on)
    if on then startFly() else stopFly() end
end)

local flySpdBtn = Instance.new("TextButton", flyWin)
flySpdBtn.Size = UDim2.new(1, -20, 0, 28)
flySpdBtn.Position = UDim2.new(0, 10, 0, 78)
flySpdBtn.BackgroundColor3 = T.SurfaceUp
flySpdBtn.TextColor3 = T.Moon
flySpdBtn.Font = Enum.Font.Code
flySpdBtn.TextSize = 10
flySpdBtn.Text = "Velocidade Fly: 55"
flySpdBtn.ZIndex = 11
addCorner(flySpdBtn, 6)
local flySpeeds = {30, 55, 95, 150}
local flyIdx = 2
flySpdBtn.MouseButton1Click:Connect(function()
    flyIdx = (flyIdx % #flySpeeds) + 1
    State.FlySpeed = flySpeeds[flyIdx]
    flySpdBtn.Text = "Velocidade Fly: " .. State.FlySpeed
end)

local upBtn = Instance.new("TextButton", flyWin)
upBtn.Size = UDim2.new(0.5, -14, 0, 44)
upBtn.Position = UDim2.new(0, 10, 0, 116)
upBtn.BackgroundColor3 = T.Surface
upBtn.TextColor3 = T.Green
upBtn.Font = Enum.Font.GothamBold
upBtn.TextSize = 12
upBtn.Text = "▲ Subir"
upBtn.ZIndex = 11
addCorner(upBtn, 8)
addStroke(upBtn, T.Border, 1, 0.3)
blockDragOn(upBtn)

local downBtn = Instance.new("TextButton", flyWin)
downBtn.Size = UDim2.new(0.5, -14, 0, 44)
downBtn.Position = UDim2.new(0.5, 4, 0, 116)
downBtn.BackgroundColor3 = T.Surface
downBtn.TextColor3 = T.Red
downBtn.Font = Enum.Font.GothamBold
downBtn.TextSize = 12
downBtn.Text = "▼ Descer"
downBtn.ZIndex = 11
addCorner(downBtn, 8)
addStroke(downBtn, T.Border, 1, 0.3)
blockDragOn(downBtn)

upBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        State.FlyVert = 1
    end
end)
upBtn.InputEnded:Connect(function() if State.FlyVert == 1 then State.FlyVert = 0 end end)

downBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        State.FlyVert = -1
    end
end)
downBtn.InputEnded:Connect(function() if State.FlyVert == -1 then State.FlyVert = 0 end end)

-- SUB-UI 4: BARRA RÁPIDA FE ANIMS
local animBarWin = createSubWindow("⚡ Barra Rápida FE", 230, 122, UDim2.new(0.05, 0, 0.65, 0))
local quickGrid = Instance.new("Frame", animBarWin)
quickGrid.Size = UDim2.new(1, -16, 1, -40)
quickGrid.Position = UDim2.new(0, 8, 0, 36)
quickGrid.BackgroundTransparency = 1
quickGrid.ZIndex = 11
local qLayout = Instance.new("UIGridLayout", quickGrid)
qLayout.CellSize = UDim2.new(0.5, -4, 0, 34)
qLayout.CellPadding = UDim2.new(0, 6, 0, 6)

for _, qIdx in ipairs({1, 2, 3}) do
    local entry = FE_ANIMS[qIdx]
    local qb = Instance.new("TextButton", quickGrid)
    qb.BackgroundColor3 = T.Surface
    qb.TextColor3 = T.Text
    qb.Font = Enum.Font.GothamSemibold
    qb.TextSize = 10
    qb.Text = entry.Name
    qb.ZIndex = 11
    addCorner(qb, 6)
    qb.MouseButton1Click:Connect(function()
        if State.CurrentAnim == entry then stopFEAnim() else playFEAnim(entry) end
    end)
end
local qStop = Instance.new("TextButton", quickGrid)
qStop.BackgroundColor3 = Color3.fromRGB(70, 28, 32)
qStop.TextColor3 = T.Red
qStop.Font = Enum.Font.GothamBold
qStop.TextSize = 10
qStop.Text = "■ Parar"
qStop.ZIndex = 11
addCorner(qStop, 6)
qStop.MouseButton1Click:Connect(stopFEAnim)

-- =========================================================================
-- JANELA PRINCIPAL DO GDOT HUB
-- =========================================================================
local mainFrame = Instance.new("Frame", hubGui)
mainFrame.Size = UDim2.new(0, 480, 0, 290)
mainFrame.Position = UDim2.new(0.5, -240, 0.5, -145)
mainFrame.BackgroundColor3 = T.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
addCorner(mainFrame, 14)
addStroke(mainFrame, T.Border, 1.2, 0.25)
makeMovable(mainFrame, mainFrame, true)

-- Sidebar Minimalista (Esquerda)
local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, 118, 1, 0)
sidebar.BackgroundColor3 = T.Sidebar
sidebar.BorderSizePixel = 0

local sbLine = Instance.new("Frame", sidebar)
sbLine.Size = UDim2.new(0, 1, 1, 0)
sbLine.Position = UDim2.new(1, -1, 0, 0)
sbLine.BackgroundColor3 = T.Border
sbLine.BackgroundTransparency = 0.45
sbLine.BorderSizePixel = 0

local brandLbl = Instance.new("TextLabel", sidebar)
brandLbl.Size = UDim2.new(1, -16, 0, 36)
brandLbl.Position = UDim2.new(0, 12, 0, 6)
brandLbl.BackgroundTransparency = 1
brandLbl.TextColor3 = T.Moon
brandLbl.Font = Enum.Font.GothamBold
brandLbl.TextSize = 16
brandLbl.TextXAlignment = Enum.TextXAlignment.Left
brandLbl.Text = "🌙 gdot"

local tabList = Instance.new("Frame", sidebar)
tabList.Size = UDim2.new(1, -14, 1, -54)
tabList.Position = UDim2.new(0, 7, 0, 46)
tabList.BackgroundTransparency = 1
local tlLayout = Instance.new("UIListLayout", tabList)
tlLayout.SortOrder = Enum.SortOrder.LayoutOrder
tlLayout.Padding = UDim.new(0, 5)

-- Área Direita
local rightArea = Instance.new("Frame", mainFrame)
rightArea.Size = UDim2.new(1, -118, 1, 0)
rightArea.Position = UDim2.new(0, 118, 0, 0)
rightArea.BackgroundTransparency = 1

local topBar = Instance.new("Frame", rightArea)
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundTransparency = 1

local tabTitleLbl = Instance.new("TextLabel", topBar)
tabTitleLbl.Size = UDim2.new(1, -80, 1, 0)
tabTitleLbl.Position = UDim2.new(0, 12, 0, 0)
tabTitleLbl.BackgroundTransparency = 1
tabTitleLbl.TextColor3 = T.Muted
tabTitleLbl.Font = Enum.Font.GothamMedium
tabTitleLbl.TextSize = 11
tabTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
tabTitleLbl.Text = "Início"

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 26, 0, 24)
minBtn.Position = UDim2.new(1, -60, 0, 7)
minBtn.BackgroundColor3 = T.Surface
minBtn.TextColor3 = T.Text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.Text = "—"
addCorner(minBtn, 6)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 26, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 7)
closeBtn.BackgroundColor3 = Color3.fromRGB(68, 26, 30)
closeBtn.TextColor3 = T.Red
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
closeBtn.Text = "✕"
addCorner(closeBtn, 6)

local tbLine = Instance.new("Frame", rightArea)
tbLine.Size = UDim2.new(1, -20, 0, 1)
tbLine.Position = UDim2.new(0, 10, 0, 38)
tbLine.BackgroundColor3 = T.Border
tbLine.BackgroundTransparency = 0.5
tbLine.BorderSizePixel = 0

local contentHolder = Instance.new("Frame", rightArea)
contentHolder.Size = UDim2.new(1, -16, 1, -46)
contentHolder.Position = UDim2.new(0, 8, 0, 42)
contentHolder.BackgroundTransparency = 1

-- =========================================================================
-- GERENCIADOR DE ABAS & CONSTRUTORES DE CARDS
-- =========================================================================
local Tabs = {}
local TabButtons = {}

local function createTabPage(id, label)
    local btn = Instance.new("TextButton", tabList)
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = T.Surface
    btn.BackgroundTransparency = 1
    btn.TextColor3 = T.Muted
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Text = "  " .. label
    addCorner(btn, 7)

    local page = Instance.new("ScrollingFrame", contentHolder)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = T.Border
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    blockDragOn(page)

    local layout = Instance.new("UIListLayout", page)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 7)

    Tabs[id] = page
    TabButtons[id] = { btn = btn, label = label }

    btn.MouseButton1Click:Connect(function()
        for k, p in pairs(Tabs) do
            local act = (k == id)
            p.Visible = act
            TabButtons[k].btn.BackgroundTransparency = act and 0 or 1
            TabButtons[k].btn.TextColor3 = act and T.Moon or T.Muted
        end
        tabTitleLbl.Text = label
    end)

    return page
end

local function addActionBtn(parent, title, sub, badgeTxt, onClick)
    local card = Instance.new("TextButton", parent)
    card.Size = UDim2.new(1, -6, 0, sub and 48 or 38)
    card.BackgroundColor3 = T.Surface
    card.Text = ""
    addCorner(card, 8)
    addStroke(card, T.Border, 1, 0.45)

    local tLbl = Instance.new("TextLabel", card)
    tLbl.Size = UDim2.new(1, -90, 0, 18)
    tLbl.Position = UDim2.new(0, 12, 0, sub and 6 or 10)
    tLbl.BackgroundTransparency = 1
    tLbl.TextColor3 = T.Text
    tLbl.Font = Enum.Font.GothamSemibold
    tLbl.TextSize = 12
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.Text = title

    if sub then
        local sLbl = Instance.new("TextLabel", card)
        sLbl.Size = UDim2.new(1, -90, 0, 14)
        sLbl.Position = UDim2.new(0, 12, 0, 26)
        sLbl.BackgroundTransparency = 1
        sLbl.TextColor3 = T.Muted
        sLbl.Font = Enum.Font.Gotham
        sLbl.TextSize = 10
        sLbl.TextXAlignment = Enum.TextXAlignment.Left
        sLbl.Text = sub
    end

    local badge = Instance.new("TextLabel", card)
    badge.Size = UDim2.new(0, 72, 0, 24)
    badge.Position = UDim2.new(1, -82, 0.5, -12)
    badge.BackgroundColor3 = T.SurfaceUp
    badge.TextColor3 = T.Accent
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 10
    badge.Text = badgeTxt or "Abrir"
    addCorner(badge, 6)

    card.MouseButton1Click:Connect(function()
        onClick(card, badge)
    end)
    return card, badge
end

local function addToggleCard(parent, title, sub, onChange)
    local active = false
    local card, badge = addActionBtn(parent, title, sub, "OFF", function(c, b)
        active = not active
        b.BackgroundColor3 = active and T.Accent or T.SurfaceUp
        b.TextColor3 = active and Color3.fromRGB(10, 12, 20) or T.Muted
        b.Text = active and "ON" or "OFF"
        onChange(active)
    end)
    badge.TextColor3 = T.Muted
    return card, function(val)
        active = val
        badge.BackgroundColor3 = val and T.Accent or T.SurfaceUp
        badge.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Muted
        badge.Text = val and "ON" or "OFF"
    end
end

-- =========================================================================
-- CRIANDO AS 5 ABAS
-- =========================================================================
local pHome  = createTabPage("home",  "🏠 Início")
local pFun   = createTabPage("fun",   "🎉 Fun")
local pAnims = createTabPage("anims", "🕺 FE Anims")
local pSua   = createTabPage("sua",   "👤 Sua")
local pCfg   = createTabPage("cfg",   "⚙ Ajustes")

-- --- ABA 1: INÍCIO ---
local infoBox = Instance.new("Frame", pHome)
infoBox.Size = UDim2.new(1, -6, 0, 76)
infoBox.BackgroundColor3 = T.Surface
addCorner(infoBox, 8)
addStroke(infoBox, T.Border, 1, 0.4)

local infoTxt = Instance.new("TextLabel", infoBox)
infoTxt.Size = UDim2.new(1, -20, 1, -12)
infoTxt.Position = UDim2.new(0, 10, 0, 6)
infoTxt.BackgroundTransparency = 1
infoTxt.TextColor3 = T.Text
infoTxt.Font = Enum.Font.Gotham
infoTxt.TextSize = 11
infoTxt.TextXAlignment = Enum.TextXAlignment.Left
infoTxt.TextYAlignment = Enum.TextYAlignment.Top
infoTxt.TextWrapped = true
infoTxt.Text = string.format(
    "Jogo: %s\nExecutor: %s\nRig do Avatar: %s  |  Jogadores: %d",
    GameName, detectExecutor(), getRigType(), #Players:GetPlayers()
)

local panicStopAll
addActionBtn(pHome, "🛑 Parar Todos os Scripts", "Desliga Follow, Anims, Fly, Spin, Noclip e Câmera", "Parar", function(_, b)
    panicStopAll()
    b.Text = "✓ Limpo"
    task.wait(1)
    b.Text = "Parar"
end)

addActionBtn(pHome, "📷 Restaurar Câmera", "Volta a câmera para o seu avatar", "Resetar", function()
    setSpectate(false)
    setTSpecVisual(false)
end)

-- --- ABA 2: FUN ---
addActionBtn(pFun, "🎯 Abrir Target Hub (Sub-UI)", "Andar atrás, orbitar, espionar e escolher alvo", "Abrir UI", function()
    targetWin.Visible = not targetWin.Visible
end)

addActionBtn(pFun, "🌀 Abrir FE Spin & Físicas (Sub-UI)", "Pião FE, Jitter rápido e Estátua", "Abrir UI", function()
    physWin.Visible = not physWin.Visible
end)

local _, setWalkBehindQuick = addToggleCard(pFun, "🚶 Andar Atrás do Mais Próximo", "Caminha suavemente sem teleporte", function(on)
    State.SelectedPlayer = nil
    State.FollowActive = on
    setTFollowVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setLookQuick = addToggleCard(pFun, "👀 Encarar Jogador Mais Próximo", "Vira seu personagem automaticamente (FE)", function(on)
    setLookNearest(on)
end)

local _, setCrazyWalkVisual = addToggleCard(pFun, "🤪 Andar Cartoon (5x Anim)", "Acelera a animação de caminhada no server", function(on)
    State.CrazyWalkActive = on
end)

addActionBtn(pFun, "🪑 Sentar em Qualquer Lugar (FE)", "Força o estado de sentado do seu personagem", "Sentar", function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.Sit = true end
end)

-- --- ABA 3: FE ANIMS ---
addActionBtn(pAnims, "⚡ Abrir Barra Rápida FE (Sub-UI)", "Mini janela flutuante com atalhos de animação", "Abrir UI", function()
    animBarWin.Visible = not animBarWin.Visible
end)

local animCtrlRow = Instance.new("Frame", pAnims)
animCtrlRow.Size = UDim2.new(1, -6, 0, 34)
animCtrlRow.BackgroundTransparency = 1

local spdCycleBtn = Instance.new("TextButton", animCtrlRow)
spdCycleBtn.Size = UDim2.new(0.55, -3, 1, 0)
spdCycleBtn.BackgroundColor3 = T.SurfaceUp
spdCycleBtn.TextColor3 = T.Moon
spdCycleBtn.Font = Enum.Font.Code
spdCycleBtn.TextSize = 11
spdCycleBtn.Text = "Velocidade: 2.4x"
addCorner(spdCycleBtn, 7)

local stopAnimBtn = Instance.new("TextButton", animCtrlRow)
stopAnimBtn.Size = UDim2.new(0.45, -3, 1, 0)
stopAnimBtn.Position = UDim2.new(0.55, 3, 0, 0)
stopAnimBtn.BackgroundColor3 = Color3.fromRGB(70, 28, 32)
stopAnimBtn.TextColor3 = T.Red
stopAnimBtn.Font = Enum.Font.GothamBold
stopAnimBtn.TextSize = 11
stopAnimBtn.Text = "■ Parar Anim"
addCorner(stopAnimBtn, 7)

local animGridHolder = Instance.new("Frame", pAnims)
animGridHolder.Size = UDim2.new(1, -6, 0, 0)
animGridHolder.AutomaticSize = Enum.AutomaticSize.Y
animGridHolder.BackgroundTransparency = 1
local agLayout = Instance.new("UIGridLayout", animGridHolder)
agLayout.CellSize = UDim2.new(0.5, -4, 0, 38)
agLayout.CellPadding = UDim2.new(0, 6, 0, 6)

local animCards = {}
for _, entry in ipairs(FE_ANIMS) do
    local c = Instance.new("TextButton", animGridHolder)
    c.BackgroundColor3 = T.Surface
    c.TextColor3 = T.Text
    c.Font = Enum.Font.GothamSemibold
    c.TextSize = 11
    c.Text = entry.Name
    addCorner(c, 7)
    addStroke(c, T.Border, 1, 0.45)
    animCards[entry.Name] = c

    c.MouseButton1Click:Connect(function()
        if State.CurrentAnim == entry then
            stopFEAnim()
            c.BackgroundColor3 = T.Surface
            c.TextColor3 = T.Text
        else
            playFEAnim(entry)
            for n, btn in pairs(animCards) do
                local act = (n == entry.Name)
                btn.BackgroundColor3 = act and T.Accent or T.Surface
                btn.TextColor3 = act and Color3.fromRGB(10, 12, 20) or T.Text
            end
        end
    end)
end

local animSpeeds = { 0.8, 1.5, 2.4, 4.0, 6.0 }
local animSpdIdx = 3
spdCycleBtn.MouseButton1Click:Connect(function()
    animSpdIdx = (animSpdIdx % #animSpeeds) + 1
    State.AnimSpeed = animSpeeds[animSpdIdx]
    spdCycleBtn.Text = "Velocidade: " .. State.AnimSpeed .. "x"
    if State.CurrentTrack then
        pcall(function() State.CurrentTrack:AdjustSpeed(State.AnimSpeed) end)
    end
end)

stopAnimBtn.MouseButton1Click:Connect(function()
    stopFEAnim()
    for _, btn in pairs(animCards) do
        btn.BackgroundColor3 = T.Surface
        btn.TextColor3 = T.Text
    end
end)

-- --- ABA 4: SUA (SEU AVATAR / LOCALPLAYER) ---
addActionBtn(pSua, "🕊 Abrir Mobile Fly (Sub-UI)", "Voo com analógico + botões Subir/Descer", "Abrir UI", function()
    flyWin.Visible = not flyWin.Visible
end)

local walkSpeeds = { 16, 32, 55, 90 }
local wsIdx = 1
addActionBtn(pSua, "👟 Velocidade (WalkSpeed)", "Altera sua velocidade de corrida", "16", function(_, b)
    wsIdx = (wsIdx % #walkSpeeds) + 1
    State.CustomWalkSpeed = walkSpeeds[wsIdx]
    b.Text = tostring(State.CustomWalkSpeed)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = State.CustomWalkSpeed end
end)

local jumpPowers = { 50, 85, 130 }
local jpIdx = 1
addActionBtn(pSua, "🦘 Força do Pulo (JumpPower)", "Altera a altura do seu pulo", "50", function(_, b)
    jpIdx = (jpIdx % #jumpPowers) + 1
    State.CustomJumpPower = jumpPowers[jpIdx]
    b.Text = tostring(State.CustomJumpPower)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.UseJumpPower then hum.JumpPower = State.CustomJumpPower else hum.JumpHeight = State.CustomJumpPower * 0.144 end
    end
end)

local _, setInfJumpVisual = addToggleCard(pSua, "☁ Pulo Infinito", "Permite pular várias vezes no ar", function(on)
    State.InfJumpActive = on
end)

local _, setNoclipVisual = addToggleCard(pSua, "👻 Noclip", "Atravessa paredes e objetos", function(on)
    setNoclip(on)
end)

local _, setAntiAfkVisual = addToggleCard(pSua, "🛡 Anti-AFK", "Evita desconexão por inatividade", function(on)
    State.AntiAfkActive = on
end)

-- --- ABA 5: AJUSTES ---
local scales = { {lbl = "Auto", val = nil}, {lbl = "0.80x", val = 0.80}, {lbl = "1.00x", val = 1.00}, {lbl = "1.20x", val = 1.20} }
local scIdx = 1
addActionBtn(pCfg, "📱 Escala da UI (Celular)", "Ajuste o tamanho do menu na sua tela", "Auto", function(_, b)
    scIdx = (scIdx % #scales) + 1
    manualScale = scales[scIdx].val
    b.Text = scales[scIdx].lbl
    updateAutoScale()
end)

addActionBtn(pCfg, "🗂 Fechar Todas Sub-UIs", "Oculta as janelas auxiliares abertas", "Fechar", function()
    for _, w in ipairs(SubUIs) do w.Visible = false end
end)

addActionBtn(pCfg, "❌ Encerrar gdot Hub", "Desliga tudo e remove o script da tela", "Encerrar", function()
    panicStopAll()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    hubGui:Destroy()
end)

-- =========================================================================
-- FUNÇÃO GLOBAL DE PARADA & CONTROLES DA JANELA
-- =========================================================================
panicStopAll = function()
    stopFollowOrbit()
    setTFollowVisual(false)
    setTOrbitVisual(false)
    setWalkBehindQuick(false)
    setSpectate(false)
    setTSpecVisual(false)
    setSpin(false)
    setSpinVisual(false)
    setJitter(false)
    setJitterVisual(false)
    setFreeze(false)
    setFreezeVisual(false)
    setLookNearest(false)
    setLookQuick(false)
    State.CrazyWalkActive = false
    setCrazyWalkVisual(false)
    stopFEAnim()
    for _, btn in pairs(animCards) do
        btn.BackgroundColor3 = T.Surface
        btn.TextColor3 = T.Text
    end
    stopFly()
    setFlyVisual(false)
    State.InfJumpActive = false
    setInfJumpVisual(false)
    setNoclip(false)
    setNoclipVisual(false)
    State.AntiAfkActive = false
    setAntiAfkVisual(false)
    State.CustomWalkSpeed = 16
    State.CustomJumpPower = 50
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
    end
end

minBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    miniPill.Visible = true
end)

miniPill.MouseButton1Click:Connect(function()
    miniPill.Visible = false
    mainFrame.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    panicStopAll()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    hubGui:Destroy()
end)

-- Inicializa na aba Início
Tabs["home"].Visible = true
TabButtons["home"].btn.BackgroundTransparency = 0
TabButtons["home"].btn.TextColor3 = T.Moon

print("[gdot] Hub carregado com sucesso! Executor:", detectExecutor())
