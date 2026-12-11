--[======================================================================]--
--      GDOT HUB v2.0 // UNIVERSAL FE, SARRAR WALK & MOBILE SUITE         --
--[======================================================================]--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local UI_NAME = "GdotHub_v2"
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
-- PALETA LUNAR & UTILITÁRIOS
-- =========================================================================
local T = {
    Bg        = Color3.fromRGB(11, 13, 19),
    Sidebar   = Color3.fromRGB(16, 19, 28),
    Surface   = Color3.fromRGB(22, 26, 37),
    SurfaceUp = Color3.fromRGB(31, 36, 51),
    Border    = Color3.fromRGB(48, 56, 78),
    Text      = Color3.fromRGB(244, 247, 255),
    Muted     = Color3.fromRGB(142, 154, 178),
    Moon      = Color3.fromRGB(235, 241, 255),
    Accent    = Color3.fromRGB(129, 140, 248),
    Cyan      = Color3.fromRGB(56, 189, 248),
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

local function addGradient(obj, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    g.Parent = obj
    return g
end

local function detectExecutor()
    local name = "Universal"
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
-- 1. TELA DE CARREGAMENTO LUNAR APRIMORADA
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
    card.Size = UDim2.new(0, 320, 0, 218)
    card.Position = UDim2.new(0.5, -160, 0.5, -109)
    card.BackgroundColor3 = T.Bg
    card.BorderSizePixel = 0
    addCorner(card, 18)
    addStroke(card, T.Accent, 1.4, 0.2)
    addGradient(card, Color3.fromRGB(20, 24, 38), Color3.fromRGB(10, 11, 17), 135)

    -- Palco Celestial da Lua
    local moonStage = Instance.new("Frame", card)
    moonStage.Size = UDim2.new(0, 108, 0, 108)
    moonStage.Position = UDim2.new(0.5, -54, 0, 12)
    moonStage.BackgroundTransparency = 1

    -- Halo de luar pulsante externo
    local haloOuter = Instance.new("Frame", moonStage)
    haloOuter.Size = UDim2.new(0, 96, 0, 96)
    haloOuter.Position = UDim2.new(0.5, -48, 0.5, -48)
    haloOuter.BackgroundColor3 = T.Accent
    haloOuter.BackgroundTransparency = 0.91
    haloOuter.BorderSizePixel = 0
    addCorner(haloOuter, 99)

    -- Anel Orbital 1 (com satélite luminoso)
    local orbit1 = Instance.new("Frame", moonStage)
    orbit1.Size = UDim2.new(0, 86, 0, 86)
    orbit1.Position = UDim2.new(0.5, -43, 0.5, -43)
    orbit1.BackgroundTransparency = 1
    addCorner(orbit1, 99)
    local o1Stroke = addStroke(orbit1, T.Accent, 1.4, 0.25)
    local o1Grad = Instance.new("UIGradient", o1Stroke)
    o1Grad.Color = ColorSequence.new(T.Moon, T.Accent)
    o1Grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.45, 0.65),
        NumberSequenceKeypoint.new(1, 1)
    })

    local sat1 = Instance.new("Frame", orbit1)
    sat1.Size = UDim2.new(0, 6, 0, 6)
    sat1.Position = UDim2.new(0.5, -3, 0, -3)
    sat1.BackgroundColor3 = T.Moon
    sat1.BorderSizePixel = 0
    addCorner(sat1, 99)

    -- Anel Orbital 2 (interno girando inverso)
    local orbit2 = Instance.new("Frame", moonStage)
    orbit2.Size = UDim2.new(0, 68, 0, 68)
    orbit2.Position = UDim2.new(0.5, -34, 0.5, -34)
    orbit2.BackgroundTransparency = 1
    addCorner(orbit2, 99)
    local o2Stroke = addStroke(orbit2, T.Cyan, 1.1, 0.35)
    local o2Grad = Instance.new("UIGradient", o2Stroke)
    o2Grad.Color = ColorSequence.new(T.Cyan, T.Bg)
    o2Grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.5, 0.8),
        NumberSequenceKeypoint.new(1, 1)
    })

    local sat2 = Instance.new("Frame", orbit2)
    sat2.Size = UDim2.new(0, 4, 0, 4)
    sat2.Position = UDim2.new(0.5, -2, 1, -2)
    sat2.BackgroundColor3 = T.Cyan
    sat2.BorderSizePixel = 0
    addCorner(sat2, 99)

    -- Lua Crescente Detalhada Giratória (com crateras que giram junto!)
    local moonSpinner = Instance.new("Frame", moonStage)
    moonSpinner.Size = UDim2.new(0, 50, 0, 50)
    moonSpinner.Position = UDim2.new(0.5, -25, 0.5, -25)
    moonSpinner.BackgroundTransparency = 1
    moonSpinner.ClipsDescendants = false

    local moonDisc = Instance.new("Frame", moonSpinner)
    moonDisc.Size = UDim2.new(0, 46, 0, 46)
    moonDisc.Position = UDim2.new(0.5, -23, 0.5, -23)
    moonDisc.BackgroundColor3 = T.Moon
    moonDisc.BorderSizePixel = 0
    moonDisc.ClipsDescendants = true
    addCorner(moonDisc, 99)
    addGradient(moonDisc, Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 182, 248), 45)

    -- Crateras lunares sutis
    local craters = {
        { s = 9, x = 8, y = 26 },
        { s = 6, x = 14, y = 12 },
        { s = 5, x = 22, y = 34 }
    }
    for _, cr in ipairs(craters) do
        local c = Instance.new("Frame", moonDisc)
        c.Size = UDim2.new(0, cr.s, 0, cr.s)
        c.Position = UDim2.new(0, cr.x, 0, cr.y)
        c.BackgroundColor3 = Color3.fromRGB(145, 160, 215)
        c.BackgroundTransparency = 0.55
        c.BorderSizePixel = 0
        addCorner(c, 99)
    end

    -- Corte crescente perfeito
    local moonCut = Instance.new("Frame", moonDisc)
    moonCut.Size = UDim2.new(0, 38, 0, 38)
    moonCut.Position = UDim2.new(0, 15, 0, -4)
    moonCut.BackgroundColor3 = Color3.fromRGB(16, 19, 30)
    moonCut.BorderSizePixel = 0
    addCorner(moonCut, 99)

    -- Estrelas cintilantes pelo card
    local stars = {}
    local starCoords = {
        {0.12, 0.14}, {0.86, 0.16}, {0.16, 0.48}, {0.84, 0.44}, {0.24, 0.28}, {0.75, 0.25}
    }
    for _, sc in ipairs(starCoords) do
        local st = Instance.new("Frame", card)
        st.Size = UDim2.new(0, 3, 0, 3)
        st.Position = UDim2.new(sc[1], 0, sc[2], 0)
        st.BackgroundColor3 = T.Moon
        st.BorderSizePixel = 0
        addCorner(st, 99)
        table.insert(stars, st)
    end

    -- Título e Porcentagem
    local brand = Instance.new("TextLabel", card)
    brand.Size = UDim2.new(1, 0, 0, 26)
    brand.Position = UDim2.new(0, 0, 0, 122)
    brand.BackgroundTransparency = 1
    brand.TextColor3 = T.Text
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 21
    brand.Text = "gdot"

    local sub = Instance.new("TextLabel", card)
    sub.Size = UDim2.new(1, -40, 0, 18)
    sub.Position = UDim2.new(0, 20, 0, 150)
    sub.BackgroundTransparency = 1
    sub.TextColor3 = T.Muted
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 11
    sub.Text = "Inicializando..."

    local pctLbl = Instance.new("TextLabel", card)
    pctLbl.Size = UDim2.new(1, -48, 0, 14)
    pctLbl.Position = UDim2.new(0, 24, 0, 170)
    pctLbl.BackgroundTransparency = 1
    pctLbl.TextColor3 = T.Accent
    pctLbl.Font = Enum.Font.Code
    pctLbl.TextSize = 10
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.Text = "0%"

    local barBg = Instance.new("Frame", card)
    barBg.Size = UDim2.new(1, -48, 0, 6)
    barBg.Position = UDim2.new(0, 24, 0, 188)
    barBg.BackgroundColor3 = T.Surface
    barBg.BorderSizePixel = 0
    addCorner(barBg, 99)

    local barFill = Instance.new("Frame", barBg)
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = T.Moon
    barFill.BorderSizePixel = 0
    addCorner(barFill, 99)
    addGradient(barFill, T.Accent, T.Moon, 0)

    local spinConn = RunService.RenderStepped:Connect(function(dt)
        moonSpinner.Rotation = (moonSpinner.Rotation + dt * 95) % 360
        orbit1.Rotation = (orbit1.Rotation + dt * 150) % 360
        orbit2.Rotation = (orbit2.Rotation - dt * 210) % 360
        local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3.5)
        haloOuter.BackgroundTransparency = 0.88 + pulse * 0.08
        for i, st in ipairs(stars) do
            st.BackgroundTransparency = 0.15 + 0.75 * (0.5 + 0.5 * math.sin(os.clock() * 4.5 + i * 1.4))
        end
    end)

    local steps = {
        { p = 0.25, pct = "25%",  t = "Detectando " .. detectExecutor() .. "..." },
        { p = 0.55, pct = "55%",  t = "Carregando módulos FE (" .. getRigType() .. ")..." },
        { p = 0.85, pct = "85%",  t = "Preparando interface mobile..." },
        { p = 1.00, pct = "100%", t = "gdot pronto!" }
    }

    for _, st in ipairs(steps) do
        sub.Text = st.t
        pctLbl.Text = st.pct
        TweenService:Create(barFill, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(st.p, 0, 1, 0)
        }):Play()
        task.wait(0.36)
    end

    task.wait(0.25)
    spinConn:Disconnect()
    loaderGui:Destroy()
end

-- =========================================================================
-- 2. ESTADO GLOBAL & MOTORES FE
-- =========================================================================
local State = {
    -- Target / Sarrar / Orbit
    SelectedPlayer = nil,
    FollowActive = false,   -- Anda até atrás e fica indo para frente e para trás rápido (sarrar)
    OrbitActive = false,
    SpectateActive = false,
    FollowConn = nil,
    OrbitAngle = 0,
    BangSpeed = 24,         -- Velocidade do vai e vem

    -- Físicas FE
    SpinActive = false,
    SpinSpeed = 35,
    SpinObj = nil,
    JitterActive = false,
    JitterConn = nil,
    FreezeActive = false,
    CrazyWalkActive = false,
    LookNearestActive = false,
    LookConn = nil,
    LowGravActive = false,
    OriginalGravity = Workspace.Gravity,

    -- Animações FE
    CurrentAnim = nil,
    CurrentTrack = nil,
    AnimSpeed = 2.0,
    AnimLoopConn = nil,

    -- Sua (Personagem, Câmera, ESP, Pacotes)
    FlyActive = false,
    FlySpeed = 55,
    FlyVert = 0,
    FlyConn = nil,
    FlyBV = nil,
    FlyBG = nil,
    InfJumpActive = false,
    BhopActive = false,
    NoclipActive = false,
    NoclipConn = nil,
    AntiAfkActive = false,
    CustomWalkSpeed = 16,
    CustomJumpPower = 50,
    FullBrightActive = false,
    OrigLighting = {
        Brightness = Lighting.Brightness,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        FogEnd = Lighting.FogEnd,
        GlobalShadows = Lighting.GlobalShadows
    },
    UnzoomActive = false,
    OrigMaxZoom = LocalPlayer.CameraMaxZoomDistance,
    CameraFOV = 70,
    EspActive = false,
    EspObjects = {},
    OriginalAnimateIds = nil
}

local function getTargetCharacter()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil, math.huge end

    if State.SelectedPlayer and State.SelectedPlayer.Parent == Players then
        local ch = State.SelectedPlayer.Character
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        if r then
            return ch, State.SelectedPlayer, (myRoot.Position - r.Position).Magnitude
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
    return nearestChar, nearestPlr, minDist
end

-- =========================================================================
-- 2A. SARRAR / IR ANDANDO ATRÁS (ANDA ATÉ LÁ + VAI E VEM RÁPIDO!)
-- =========================================================================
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
    if hum then
        hum.AutoRotate = true
        pcall(function() hum:Move(Vector3.zero, false) end)
        if root then pcall(function() hum:MoveTo(root.Position) end) end
    end
end

local function startFollowLoop()
    if State.FollowConn then State.FollowConn:Disconnect() end
    local nextStep = 0
    local inBangRange = false

    State.FollowConn = RunService.Heartbeat:Connect(function(dt)
        if not State.FollowActive and not State.OrbitActive then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then return end

        local tChar = getTargetCharacter()
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        if not tRoot then
            hum.AutoRotate = true
            return
        end

        if State.OrbitActive then
            hum.AutoRotate = true
            State.OrbitAngle = (State.OrbitAngle + dt * 3.2) % (math.pi * 2)
            local radius = 4.2
            local dest = tRoot.Position + Vector3.new(math.cos(State.OrbitAngle) * radius, 0, math.sin(State.OrbitAngle) * radius)
            if tick() >= nextStep then
                nextStep = tick() + 0.08
                hum:MoveTo(dest)
            end
            if (root.Position - tRoot.Position).Magnitude <= 8 then
                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z))
            end
            return
        end

        -- MODO SARRAR (Vai andando até atrás e depois mexe pra frente e pra trás bem rápido!)
        local behindBase = tRoot.CFrame * CFrame.new(0, 0, 2.3)
        local distToBehind = (root.Position - behindBase.Position).Magnitude

        -- Histerese para não ficar alternando bruscamente na borda
        if distToBehind > 6.2 then
            inBangRange = false
        elseif distToBehind <= 4.3 then
            inBangRange = true
        end

        if not inBangRange then
            -- Passo 1: Ir ANDANDO até atrás do player (sem teleporte)
            hum.AutoRotate = true
            if tick() >= nextStep then
                nextStep = tick() + 0.10
                hum:MoveTo(behindBase.Position)
            end
        else
            -- Passo 2: Já está atrás -> mexe para frente e para trás rápido nas costas do player!
            hum.AutoRotate = false
            local phase = math.sin(os.clock() * State.BangSpeed)
            -- Oscila entre 0.85 studs (colado) e 3.15 studs (afastado) atrás das costas do alvo
            local zOffset = 2.0 + (phase * 1.15)
            local targetCF = tRoot.CFrame * CFrame.new(0, 0, zOffset)

            local yDiff = math.abs(tRoot.Position.Y - root.Position.Y)
            local useY = (yDiff > 2.2) and tRoot.Position.Y or root.Position.Y
            local destPos = Vector3.new(targetCF.Position.X, useY, targetCF.Position.Z)
            local lookAtPos = Vector3.new(tRoot.Position.X, useY, tRoot.Position.Z)

            if (destPos - lookAtPos).Magnitude > 0.05 then
                root.CFrame = CFrame.lookAt(destPos, lookAtPos)
            else
                root.CFrame = targetCF
            end
            -- Zera velocidade horizontal residual para não ser jogado longe ao encostar
            root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
            -- Aciona animação natural nas pernas
            hum:Move(tRoot.CFrame.LookVector * (-phase), false)
        end
    end)
end

-- =========================================================================
-- 2B. OUTRAS FUNÇÕES FUN & FÍSICAS FE
-- =========================================================================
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

local function setJitter(enabled)
    State.JitterActive = enabled
    if State.JitterConn then State.JitterConn:Disconnect() State.JitterConn = nil end
    if enabled then
        local dir = 1
        State.JitterConn = RunService.Heartbeat:Connect(function()
            if not State.JitterActive then return end
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                dir = -dir
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(dir * 26), 0)
            end
        end)
    end
end

local function setFreeze(enabled)
    State.FreezeActive = enabled
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then root.Anchored = enabled end
end

local function setLookNearest(enabled)
    State.LookNearestActive = enabled
    if State.LookConn then State.LookConn:Disconnect() State.LookConn = nil end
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

-- =========================================================================
-- 2C. ANIMAÇÕES FE VERIFICADAS (R6 & R15) + BEND INCLINADO CORRIGIDO
-- =========================================================================
local FE_ANIMS = {
    { Name = "Jerk (Loop)",      R15 = "rbxassetid://698251653", R6 = "rbxassetid://72042024",  Window = { R15 = {0.58, 0.72}, R6 = {0.55, 0.69} } },
    { Name = "Bend (Inclinado)", R15 = "rbxassetid://696096087", R6 = "rbxassetid://204292303", Ratio  = { R15 = {0.38, 0.62}, R6 = {0.34, 0.64} } },
    { Name = "Agachar (Crouch)", R15 = "rbxassetid://696096087", R6 = "rbxassetid://182724289" },
    { Name = "Fling Arms",       R15 = "rbxassetid://754656200", R6 = "rbxassetid://259438880" },
    { Name = "Spinner",          R15 = "rbxassetid://754658275", R6 = "rbxassetid://188632011" },
    { Name = "Levitar",          R15 = "rbxassetid://616006778", R6 = "rbxassetid://313762630" },
    { Name = "Desmaiar",         R15 = "rbxassetid://616166655", R6 = "rbxassetid://181526230" },
    { Name = "Rastejar (Crawl)", R15 = "rbxassetid://616011509", R6 = "rbxassetid://282574440" },
    { Name = "Zumbi",            R15 = "rbxassetid://616158929", R6 = "rbxassetid://183294396" },
    { Name = "Braços Abertos",   R15 = "rbxassetid://582384156", R6 = "rbxassetid://27432691" },
    { Name = "Assustado",        R15 = "rbxassetid://708553116", R6 = "rbxassetid://180612465" },
    { Name = "Sentar no Ar",     R15 = "rbxassetid://507768133", R6 = "rbxassetid://179224234" },
    { Name = "Dança 1",          R15 = "rbxassetid://507771019", R6 = "rbxassetid://182435998" },
    { Name = "Dança 2",          R15 = "rbxassetid://507771955", R6 = "rbxassetid://182436842" },
    { Name = "Rir",              R15 = "rbxassetid://507770818", R6 = "rbxassetid://129423131" },
    { Name = "Acenar",           R15 = "rbxassetid://507770239", R6 = "rbxassetid://128777973" }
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

local function playFEAnim(entry)
    stopFEAnim()
    if not entry then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)

    local rig = getRigType()
    local anim = Instance.new("Animation")
    anim.AnimationId = (rig == "R15") and entry.R15 or entry.R6

    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if not ok or not track then return end

    State.CurrentAnim = entry
    State.CurrentTrack = track
    track.Priority = Enum.AnimationPriority.Action4

    if entry.Window or entry.Ratio then
        track.Looped = false
        track:Play(0, 1, State.AnimSpeed)
        State.AnimLoopConn = RunService.RenderStepped:Connect(function()
            if not State.CurrentTrack then return end
            local len = track.Length
            local tMin, tMax
            if entry.Window then
                local w = (rig == "R15") and entry.Window.R15 or entry.Window.R6
                tMin, tMax = w[1], w[2]
            elseif entry.Ratio and len > 0.1 then
                local r = (rig == "R15") and entry.Ratio.R15 or entry.Ratio.R6
                tMin, tMax = len * r[1], len * r[2]
            end

            if tMin and tMax and (len == 0 or len > tMin) then
                if (not track.IsPlaying) or track.TimePosition >= tMax or track.TimePosition < (tMin - 0.04) then
                    track:Play(0, 1, State.AnimSpeed)
                    track.TimePosition = tMin
                end
            elseif not track.IsPlaying then
                track:Play(0, 1, State.AnimSpeed)
            end
            track:AdjustSpeed(State.AnimSpeed)
        end)
    else
        track.Looped = true
        track:Play(0.1, 1, State.AnimSpeed)
        track:AdjustSpeed(State.AnimSpeed)
    end
end

-- =========================================================================
-- 2D. PACOTES DE ANIMAÇÃO R15 FE (ABA SUA)
-- =========================================================================
local R15_PACKS = {
    ["Levitation"] = { idle1=616006778, idle2=616008087, walk=616013216, run=616010382, jump=616008936, fall=616005863, climb=616003713, swim=616011509, swimidle=616012453 },
    ["Zombie"]     = { idle1=616158929, idle2=616160636, walk=616168032, run=616163682, jump=616161997, fall=616157476, climb=616156119, swim=616165109, swimidle=616166655 },
    ["Ninja"]      = { idle1=656117400, idle2=656118341, walk=656121766, run=656118852, jump=656117878, fall=656115606, climb=656114359, swim=656119721, swimidle=656121397 },
    ["Vampire"]    = { idle1=1083445855,idle2=1083450166,walk=1083473930,run=1083462077,jump=1083455352,fall=1083443587,climb=1083439238,swim=1083464683,swimidle=1083467779 },
    ["Superhero"]  = { idle1=616111295, idle2=616113536, walk=616122287, run=616117076, jump=616115533, fall=616108001, climb=616104706, swim=616119360, swimidle=616120861 },
    ["Mage"]       = { idle1=707742142, idle2=707855907, walk=707897309, run=707861613, jump=707853694, fall=707829716, climb=707826056, swim=707876443, swimidle=707894699 },
    ["Robot"]      = { idle1=616088211, idle2=616089559, walk=616095330, run=616091570, jump=616090535, fall=616087089, climb=616086039, swim=616092998, swimidle=616094091 },
    ["Cartoony"]   = { idle1=742637544, idle2=742638445, walk=742640026, run=742638842, jump=742637942, fall=742637151, climb=742636889, swim=742639220, swimidle=742639812 },
    ["Toy"]        = { idle1=782841498, idle2=782845736, walk=782843345, run=782842708, jump=782847020, fall=782846423, climb=782843869, swim=782844582, swimidle=782845186 }
}

local function cacheOriginalAnimate(animate)
    if State.OriginalAnimateIds or not animate then return end
    local c = {}
    pcall(function()
        c.idle1    = animate.idle.Animation1.AnimationId
        c.idle2    = animate.idle.Animation2.AnimationId
        c.walk     = animate.walk.WalkAnim.AnimationId
        c.run      = animate.run.RunAnim.AnimationId
        c.jump     = animate.jump.JumpAnim.AnimationId
        c.fall     = animate.fall.FallAnim.AnimationId
        c.climb    = animate.climb.ClimbAnim.AnimationId
        c.swim     = animate.swim.Swim.AnimationId
        c.swimidle = animate.swimidle.SwimIdle.AnimationId
    end)
    State.OriginalAnimateIds = c
end

local function applyR15Pack(packData)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local animate = char and char:FindFirstChild("Animate")
    if not hum or not animate or getRigType() ~= "R15" then return false end

    cacheOriginalAnimate(animate)
    local function fmt(id)
        return (typeof(id) == "number") and ("http://www.roblox.com/asset/?id=" .. id) or tostring(id)
    end

    pcall(function()
        animate.Disabled = true
        animate.idle.Animation1.AnimationId = fmt(packData.idle1)
        animate.idle.Animation2.AnimationId = fmt(packData.idle2)
        animate.walk.WalkAnim.AnimationId = fmt(packData.walk)
        animate.run.RunAnim.AnimationId = fmt(packData.run)
        animate.jump.JumpAnim.AnimationId = fmt(packData.jump)
        animate.fall.FallAnim.AnimationId = fmt(packData.fall)
        animate.climb.ClimbAnim.AnimationId = fmt(packData.climb)
        animate.swim.Swim.AnimationId = fmt(packData.swim)
        animate.swimidle.SwimIdle.AnimationId = fmt(packData.swimidle)
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
        animate.Disabled = false
        hum:ChangeState(Enum.HumanoidStateType.Landed)
    end)
    return true
end

-- =========================================================================
-- 2E. MOBILE FLY, NOCLIP, ESP, FULLBRIGHT, ZOOM
-- =========================================================================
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
            vel = (cam.CFrame.LookVector * moveDir:Dot(flatLook)) + (cam.CFrame.RightVector * moveDir:Dot(flatRight))
        end

        vel = vel + Vector3.new(0, State.FlyVert, 0)
        if vel.Magnitude > 1 then vel = vel.Unit end
        State.FlyBV.Velocity = vel * State.FlySpeed
        State.FlyBG.CFrame = cam.CFrame
    end)
end

local function setNoclip(enabled)
    State.NoclipActive = enabled
    if State.NoclipConn then State.NoclipConn:Disconnect() State.NoclipConn = nil end
    if enabled then
        State.NoclipConn = RunService.Stepped:Connect(function()
            if not State.NoclipActive then return end
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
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

local function setFullBright(enabled)
    State.FullBrightActive = enabled
    if enabled then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = State.OrigLighting.Brightness
        Lighting.Ambient = State.OrigLighting.Ambient
        Lighting.OutdoorAmbient = State.OrigLighting.OutdoorAmbient
        Lighting.FogEnd = State.OrigLighting.FogEnd
        Lighting.GlobalShadows = State.OrigLighting.GlobalShadows
    end
end

-- ESP com Highlight + BillboardGui
local function clearESP()
    for _, obj in ipairs(State.EspObjects) do
        pcall(function() obj:Destroy() end)
    end
    State.EspObjects = {}
end

local function attachESPToPlayer(plr)
    if plr == LocalPlayer or not State.EspActive then return end
    local function onChar(char)
        if not State.EspActive or not char then return end
        task.wait(0.2)
        if not State.EspActive then return end
        local head = char:FindFirstChild("Head") or char:WaitForChild("HumanoidRootPart", 4)
        if not head then return end

        local hl = Instance.new("Highlight")
        hl.Name = "GdotESP_HL"
        hl.FillColor = T.Accent
        hl.OutlineColor = T.Moon
        hl.FillTransparency = 0.65
        hl.OutlineTransparency = 0.1
        hl.Adornee = char
        hl.Parent = char
        table.insert(State.EspObjects, hl)

        local bb = Instance.new("BillboardGui")
        bb.Name = "GdotESP_Tag"
        bb.Adornee = head
        bb.Size = UDim2.new(0, 120, 0, 26)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Parent = head

        local lbl = Instance.new("TextLabel", bb)
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = T.Moon
        lbl.TextStrokeTransparency = 0.4
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.Text = plr.DisplayName
        table.insert(State.EspObjects, bb)
    end

    if plr.Character then task.spawn(onChar, plr.Character) end
    track(plr.CharacterAdded:Connect(onChar))
end

local function setESP(enabled)
    State.EspActive = enabled
    clearESP()
    if enabled then
        for _, p in ipairs(Players:GetPlayers()) do attachESPToPlayer(p) end
    end
end

track(Players.PlayerAdded:Connect(function(p)
    if State.EspActive then attachESPToPlayer(p) end
end))

track(UserInputService.JumpRequest:Connect(function()
    if State.InfJumpActive then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

track(LocalPlayer.Idled:Connect(function()
    if State.AntiAfkActive then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

track(RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if State.CustomWalkSpeed ~= 16 then hum.WalkSpeed = State.CustomWalkSpeed end
        if State.CustomJumpPower ~= 50 then
            if hum.UseJumpPower then hum.JumpPower = State.CustomJumpPower else hum.JumpHeight = State.CustomJumpPower * 0.144 end
        end
        if State.BhopActive and hum.FloorMaterial ~= Enum.Material.Air and hum.MoveDirection.Magnitude > 0.1 then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if State.CrazyWalkActive then
            for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
                if tr.Name == "WalkAnim" or tr.Name == "RunAnim" then tr:AdjustSpeed(5.0) end
            end
        end
    end
    if Workspace.CurrentCamera and State.CameraFOV ~= 70 then
        Workspace.CurrentCamera.FieldOfView = State.CameraFOV
    end
end))

-- =========================================================================
-- 3. CONSTRUÇÃO DA INTERFACE & SUB-UIs (100% MÓVEL NO CELULAR)
-- =========================================================================
local hubGui = Instance.new("ScreenGui")
hubGui.Name = UI_NAME
hubGui.ResetOnSpawn = false
hubGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local okP = pcall(function() hubGui.Parent = CoreGui end)
if not okP or not hubGui.Parent then hubGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local uiScale = Instance.new("UIScale", hubGui)
local manualScale = nil
local function updateAutoScale()
    if manualScale then uiScale.Scale = manualScale return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    uiScale.Scale = math.clamp(math.min((vp.X * 0.93) / 500, (vp.Y * 0.90) / 315), 0.56, 1.15)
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

-- Pílula Flutuante
local miniPill = Instance.new("TextButton", hubGui)
miniPill.Size = UDim2.new(0, 96, 0, 34)
miniPill.Position = UDim2.new(0, 16, 0, 16)
miniPill.BackgroundColor3 = T.Bg
miniPill.TextColor3 = T.Moon
miniPill.Font = Enum.Font.GothamBold
miniPill.TextSize = 12
miniPill.Text = "🌙 gdot"
miniPill.Visible = false
addCorner(miniPill, 17)
addStroke(miniPill, T.Accent, 1.4, 0.2)
makeMovable(miniPill, miniPill, false)

-- Sub-UI Builder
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
    addStroke(win, T.Accent, 1.2, 0.25)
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
    xBtn.MouseButton1Click:Connect(function() win.Visible = false end)

    table.insert(SubUIs, win)
    return win
end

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
        onToggle(active)
    end)
    return b, function(val)
        active = val
        b.BackgroundColor3 = val and T.Accent or T.Surface
        b.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Text
        b.Text = txt .. (val and ": ON" or ": OFF")
    end
end

-- SUB-UI 1: TARGET HUB (COM SARRAR & VELOCIDADE)
local targetWin = createSubWindow("🎯 gdot // Target Hub", 246, 272, UDim2.new(0.03, 0, 0.16, 0))
local targetNameLbl = Instance.new("TextLabel", targetWin)
targetNameLbl.Size = UDim2.new(1, -76, 0, 28)
targetNameLbl.Position = UDim2.new(0, 38, 0, 40)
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
prevTargetBtn.Position = UDim2.new(0, 8, 0, 40)
prevTargetBtn.BackgroundColor3 = T.SurfaceUp
prevTargetBtn.TextColor3 = T.Text
prevTargetBtn.Font = Enum.Font.GothamBold
prevTargetBtn.TextSize = 12
prevTargetBtn.Text = "<"
prevTargetBtn.ZIndex = 11
addCorner(prevTargetBtn, 6)

local nextTargetBtn = Instance.new("TextButton", targetWin)
nextTargetBtn.Size = UDim2.new(0, 26, 0, 28)
nextTargetBtn.Position = UDim2.new(1, -34, 0, 40)
nextTargetBtn.BackgroundColor3 = T.SurfaceUp
nextTargetBtn.TextColor3 = T.Text
nextTargetBtn.Font = Enum.Font.GothamBold
nextTargetBtn.TextSize = 12
nextTargetBtn.Text = ">"
nextTargetBtn.ZIndex = 11
addCorner(nextTargetBtn, 6)

local targetIdx = 0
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

local _, setTFollowVisual
local _, setTOrbitVisual
_, setTFollowVisual = makeSubToggle(targetWin, 76, "🔥 Sarrar (Andar Atrás)", function(on)
    if on then State.OrbitActive = false setTOrbitVisual(false) end
    State.FollowActive = on
    setTFollowVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

local bangSpdBtn = Instance.new("TextButton", targetWin)
bangSpdBtn.Size = UDim2.new(1, -20, 0, 26)
bangSpdBtn.Position = UDim2.new(0, 10, 0, 112)
bangSpdBtn.BackgroundColor3 = T.SurfaceUp
bangSpdBtn.TextColor3 = T.Accent
bangSpdBtn.Font = Enum.Font.Code
bangSpdBtn.TextSize = 10
bangSpdBtn.Text = "Ritmo Sarrar: Rápido (24)"
bangSpdBtn.ZIndex = 11
addCorner(bangSpdBtn, 6)
local bangPresets = { {lbl="Suave (16)", v=16}, {lbl="Rápido (24)", v=24}, {lbl="Turbo (36)", v=36} }
local bangIdx = 2
bangSpdBtn.MouseButton1Click:Connect(function()
    bangIdx = (bangIdx % #bangPresets) + 1
    State.BangSpeed = bangPresets[bangIdx].v
    bangSpdBtn.Text = "Ritmo Sarrar: " .. bangPresets[bangIdx].lbl
end)

_, setTOrbitVisual = makeSubToggle(targetWin, 144, "🪐 Orbitar Andando", function(on)
    if on then State.FollowActive = false setTFollowVisual(false) end
    State.OrbitActive = on
    setTOrbitVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setTSpecVisual = makeSubToggle(targetWin, 182, "👁 Espionar (Spectate)", function(on)
    setSpectate(on)
end)

local tpOnceBtn = Instance.new("TextButton", targetWin)
tpOnceBtn.Size = UDim2.new(1, -20, 0, 32)
tpOnceBtn.Position = UDim2.new(0, 10, 0, 224)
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
    if root and tRoot then root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3) end
end)

-- SUB-UI 2: FE FÍSICAS
local physWin = createSubWindow("🌀 gdot // FE Físicas", 224, 240, UDim2.new(0.66, 0, 0.16, 0))
local _, setSpinVisual = makeSubToggle(physWin, 40, "🌀 Pião FE", function(on) setSpin(on) end)
local spinSpdBtn = Instance.new("TextButton", physWin)
spinSpdBtn.Size = UDim2.new(1, -20, 0, 26)
spinSpdBtn.Position = UDim2.new(0, 10, 0, 76)
spinSpdBtn.BackgroundColor3 = T.SurfaceUp
spinSpdBtn.TextColor3 = T.Accent
spinSpdBtn.Font = Enum.Font.Code
spinSpdBtn.TextSize = 10
spinSpdBtn.Text = "Força Pião: 35"
spinSpdBtn.ZIndex = 11
addCorner(spinSpdBtn, 6)
local spinSpeeds = {15, 35, 70, 120}
local spinIdx = 2
spinSpdBtn.MouseButton1Click:Connect(function()
    spinIdx = (spinIdx % #spinSpeeds) + 1
    State.SpinSpeed = spinSpeeds[spinIdx]
    spinSpdBtn.Text = "Força Pião: " .. State.SpinSpeed
    if State.SpinObj then State.SpinObj.AngularVelocity = Vector3.new(0, State.SpinSpeed, 0) end
end)
local _, setJitterVisual = makeSubToggle(physWin, 108, "⚡ FE Jitter / Tremer", function(on) setJitter(on) end)
local _, setFreezeVisual = makeSubToggle(physWin, 146, "🧊 Estátua (Freeze)", function(on) setFreeze(on) end)
local _, setLowGravVisual = makeSubToggle(physWin, 184, "🌙 Gravidade Lunar", function(on)
    State.LowGravActive = on
    Workspace.Gravity = on and 55 or State.OriginalGravity
end)

-- SUB-UI 3: MOBILE FLY
local flyWin = createSubWindow("🕊 gdot // Mobile Fly", 224, 180, UDim2.new(0.66, 0, 0.50, 0))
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
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then State.FlyVert = 1 end
end)
upBtn.InputEnded:Connect(function() if State.FlyVert == 1 then State.FlyVert = 0 end end)
downBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then State.FlyVert = -1 end
end)
downBtn.InputEnded:Connect(function() if State.FlyVert == -1 then State.FlyVert = 0 end end)

-- SUB-UI 4: BARRA RÁPIDA FE
local animBarWin = createSubWindow("⚡ Barra Rápida FE", 240, 126, UDim2.new(0.03, 0, 0.65, 0))
local quickGrid = Instance.new("Frame", animBarWin)
quickGrid.Size = UDim2.new(1, -16, 1, -40)
quickGrid.Position = UDim2.new(0, 8, 0, 36)
quickGrid.BackgroundTransparency = 1
quickGrid.ZIndex = 11
local qLayout = Instance.new("UIGridLayout", quickGrid)
qLayout.CellSize = UDim2.new(0.5, -4, 0, 36)
qLayout.CellPadding = UDim2.new(0, 6, 0, 6)

for _, qIdx in ipairs({1, 2, 4}) do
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

-- SUB-UI 5: PACOTES DE ANIMAÇÃO R15 FE (PARA ABA SUA)
local packWin = createSubWindow("🎭 Pacotes FE (R15)", 246, 232, UDim2.new(0.36, 0, 0.25, 0))
local packScroll = Instance.new("ScrollingFrame", packWin)
packScroll.Size = UDim2.new(1, -14, 1, -42)
packScroll.Position = UDim2.new(0, 7, 0, 36)
packScroll.BackgroundTransparency = 1
packScroll.BorderSizePixel = 0
packScroll.ScrollBarThickness = 3
packScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
packScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
packScroll.ZIndex = 11
blockDragOn(packScroll)
local pkGrid = Instance.new("UIGridLayout", packScroll)
pkGrid.CellSize = UDim2.new(0.5, -4, 0, 32)
pkGrid.CellPadding = UDim2.new(0, 6, 0, 6)

for pName, pData in pairs(R15_PACKS) do
    local pb = Instance.new("TextButton", packScroll)
    pb.BackgroundColor3 = T.Surface
    pb.TextColor3 = T.Text
    pb.Font = Enum.Font.GothamSemibold
    pb.TextSize = 11
    pb.Text = pName
    pb.ZIndex = 12
    addCorner(pb, 6)
    pb.MouseButton1Click:Connect(function()
        local ok = applyR15Pack(pData)
        pb.Text = ok and ("✓ " .. pName) or "Requer R15"
        task.wait(1.2)
        pb.Text = pName
    end)
end
local resetPackBtn = Instance.new("TextButton", packScroll)
resetPackBtn.BackgroundColor3 = Color3.fromRGB(58, 30, 38)
resetPackBtn.TextColor3 = T.Red
resetPackBtn.Font = Enum.Font.GothamBold
resetPackBtn.TextSize = 11
resetPackBtn.Text = "Restaurar Padrão"
resetPackBtn.ZIndex = 12
addCorner(resetPackBtn, 6)
resetPackBtn.MouseButton1Click:Connect(function()
    if State.OriginalAnimateIds then applyR15Pack(State.OriginalAnimateIds) end
end)

-- =========================================================================
-- JANELA PRINCIPAL DO GDOT HUB
-- =========================================================================
local mainFrame = Instance.new("Frame", hubGui)
mainFrame.Size = UDim2.new(0, 500, 0, 310)
mainFrame.Position = UDim2.new(0.5, -250, 0.5, -155)
mainFrame.BackgroundColor3 = T.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
addCorner(mainFrame, 14)
addStroke(mainFrame, T.Border, 1.3, 0.2)
makeMovable(mainFrame, mainFrame, true)

local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, 122, 1, 0)
sidebar.BackgroundColor3 = T.Sidebar
sidebar.BorderSizePixel = 0
addGradient(sidebar, Color3.fromRGB(18, 22, 33), Color3.fromRGB(12, 14, 21), 180)

local sbLine = Instance.new("Frame", sidebar)
sbLine.Size = UDim2.new(0, 1, 1, 0)
sbLine.Position = UDim2.new(1, -1, 0, 0)
sbLine.BackgroundColor3 = T.Border
sbLine.BackgroundTransparency = 0.45
sbLine.BorderSizePixel = 0

local brandLbl = Instance.new("TextLabel", sidebar)
brandLbl.Size = UDim2.new(1, -16, 0, 26)
brandLbl.Position = UDim2.new(0, 12, 0, 10)
brandLbl.BackgroundTransparency = 1
brandLbl.TextColor3 = T.Moon
brandLbl.Font = Enum.Font.GothamBold
brandLbl.TextSize = 17
brandLbl.TextXAlignment = Enum.TextXAlignment.Left
brandLbl.Text = "🌙 gdot"

local verLbl = Instance.new("TextLabel", sidebar)
verLbl.Size = UDim2.new(1, -16, 0, 14)
verLbl.Position = UDim2.new(0, 14, 0, 34)
verLbl.BackgroundTransparency = 1
verLbl.TextColor3 = T.Accent
verLbl.Font = Enum.Font.Code
verLbl.TextSize = 9
verLbl.TextXAlignment = Enum.TextXAlignment.Left
verLbl.Text = "v2.0 • " .. getRigType()

local tabList = Instance.new("Frame", sidebar)
tabList.Size = UDim2.new(1, -14, 1, -60)
tabList.Position = UDim2.new(0, 7, 0, 54)
tabList.BackgroundTransparency = 1
local tlLayout = Instance.new("UIListLayout", tabList)
tlLayout.SortOrder = Enum.SortOrder.LayoutOrder
tlLayout.Padding = UDim.new(0, 5)

local rightArea = Instance.new("Frame", mainFrame)
rightArea.Size = UDim2.new(1, -122, 1, 0)
rightArea.Position = UDim2.new(0, 122, 0, 0)
rightArea.BackgroundTransparency = 1

local topBar = Instance.new("Frame", rightArea)
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundTransparency = 1

local tabTitleLbl = Instance.new("TextLabel", topBar)
tabTitleLbl.Size = UDim2.new(1, -80, 1, 0)
tabTitleLbl.Position = UDim2.new(0, 12, 0, 0)
tabTitleLbl.BackgroundTransparency = 1
tabTitleLbl.TextColor3 = T.Text
tabTitleLbl.Font = Enum.Font.GothamBold
tabTitleLbl.TextSize = 12
tabTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
tabTitleLbl.Text = "🏠 Início"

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
contentHolder.Size = UDim2.new(1, -16, 1, -70)
contentHolder.Position = UDim2.new(0, 8, 0, 42)
contentHolder.BackgroundTransparency = 1

local footerLbl = Instance.new("TextLabel", rightArea)
footerLbl.Size = UDim2.new(1, -20, 0, 20)
footerLbl.Position = UDim2.new(0, 10, 1, -24)
footerLbl.BackgroundTransparency = 1
footerLbl.TextColor3 = T.Muted
footerLbl.Font = Enum.Font.Code
footerLbl.TextSize = 10
footerLbl.TextXAlignment = Enum.TextXAlignment.Left
footerLbl.TextTruncate = Enum.TextTruncate.AtEnd
footerLbl.Text = "Alvo próximo: Calculando..."

-- =========================================================================
-- ABAS E ELEMENTOS
-- =========================================================================
local Tabs, TabButtons = {}, {}

local function createTabPage(id, label)
    local btn = Instance.new("TextButton", tabList)
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = T.Surface
    btn.BackgroundTransparency = 1
    btn.TextColor3 = T.Muted
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Text = "   " .. label
    addCorner(btn, 7)

    local ind = Instance.new("Frame", btn)
    ind.Size = UDim2.new(0, 3, 0, 18)
    ind.Position = UDim2.new(0, 2, 0.5, -9)
    ind.BackgroundColor3 = T.Accent
    ind.Visible = false
    addCorner(ind, 9)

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
    TabButtons[id] = { btn = btn, ind = ind, label = label }

    btn.MouseButton1Click:Connect(function()
        for k, p in pairs(Tabs) do
            local act = (k == id)
            p.Visible = act
            TabButtons[k].btn.BackgroundTransparency = act and 0 or 1
            TabButtons[k].btn.TextColor3 = act and T.Moon or T.Muted
            TabButtons[k].ind.Visible = act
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
    tLbl.Size = UDim2.new(1, -94, 0, 18)
    tLbl.Position = UDim2.new(0, 12, 0, sub and 6 or 10)
    tLbl.BackgroundTransparency = 1
    tLbl.TextColor3 = T.Text
    tLbl.Font = Enum.Font.GothamSemibold
    tLbl.TextSize = 12
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.Text = title

    if sub then
        local sLbl = Instance.new("TextLabel", card)
        sLbl.Size = UDim2.new(1, -94, 0, 14)
        sLbl.Position = UDim2.new(0, 12, 0, 26)
        sLbl.BackgroundTransparency = 1
        sLbl.TextColor3 = T.Muted
        sLbl.Font = Enum.Font.Gotham
        sLbl.TextSize = 10
        sLbl.TextXAlignment = Enum.TextXAlignment.Left
        sLbl.Text = sub
    end

    local badge = Instance.new("TextLabel", card)
    badge.Size = UDim2.new(0, 74, 0, 24)
    badge.Position = UDim2.new(1, -84, 0.5, -12)
    badge.BackgroundColor3 = T.SurfaceUp
    badge.TextColor3 = T.Accent
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 10
    badge.Text = badgeTxt or "Abrir"
    addCorner(badge, 6)

    card.MouseButton1Click:Connect(function() onClick(card, badge) end)
    return card, badge
end

local function addToggleCard(parent, title, sub, onChange)
    local active = false
    local card, badge = addActionBtn(parent, title, sub, "OFF", function(_, b)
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

local pHome  = createTabPage("home",  "🏠 Início")
local pFun   = createTabPage("fun",   "🎉 Fun")
local pAnims = createTabPage("anims", "🕺 FE Anims")
local pSua   = createTabPage("sua",   "👤 Sua")
local pCfg   = createTabPage("cfg",   "⚙ Ajustes")

-- --- ABA 1: INÍCIO ---
local infoBox = Instance.new("Frame", pHome)
infoBox.Size = UDim2.new(1, -6, 0, 74)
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
    "Jogo: %s\nExecutor: %s  |  Rig: %s\nStatus: Tudo operacional (FE Universal)",
    GameName, detectExecutor(), getRigType()
)

local panicStopAll
addActionBtn(pHome, "🛑 Parar Tudo (Reset Geral)", "Desliga Sarrar, Anims, Fly, Spin, Noclip e Câmera", "Parar", function(_, b)
    panicStopAll()
    b.Text = "✓ Limpo"
    task.wait(1)
    b.Text = "Parar"
end)

addActionBtn(pHome, "📷 Restaurar Câmera", "Volta a visão para o seu próprio personagem", "Resetar", function()
    setSpectate(false)
    setTSpecVisual(false)
end)

-- --- ABA 2: FUN ---
addActionBtn(pFun, "🎯 Target Hub (Sub-UI)", "Escolher alvo, Sarrar, Orbitar e Espionar", "Abrir UI", function()
    targetWin.Visible = not targetWin.Visible
end)

addActionBtn(pFun, "🌀 FE Spin & Físicas (Sub-UI)", "Pião FE, Jitter, Estátua e Gravidade Lunar", "Abrir UI", function()
    physWin.Visible = not physWin.Visible
end)

local _, setSarrarQuick = addToggleCard(pFun, "🔥 Sarrar no Mais Próximo", "Vai andando até atrás e mexe frente/trás rápido", function(on)
    State.SelectedPlayer = nil
    State.OrbitActive = false
    setTOrbitVisual(false)
    State.FollowActive = on
    setTFollowVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setLookQuick = addToggleCard(pFun, "👀 Encarar Jogador Mais Próximo", "Mantém seu avatar virado para o player próximo", function(on)
    setLookNearest(on)
end)

local _, setCrazyWalkVisual = addToggleCard(pFun, "🤪 Andar Cartoon (5x Anim)", "Acelera a animação dos passos no servidor", function(on)
    State.CrazyWalkActive = on
end)

addActionBtn(pFun, "🪑 Sentar em Qualquer Lugar", "Ativa estado de sentado onde você estiver", "Sentar", function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.Sit = true end
end)

-- --- ABA 3: FE ANIMS ---
addActionBtn(pAnims, "⚡ Barra Rápida FE (Sub-UI)", "Mini painel flutuante com atalhos rápidos", "Abrir UI", function()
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
spdCycleBtn.Text = "Velocidade: 2.0x"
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
agLayout.CellSize = UDim2.new(0.5, -4, 0, 36)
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

local animSpeeds = { 0.7, 1.3, 2.0, 3.5, 5.5 }
local animSpdIdx = 3
spdCycleBtn.MouseButton1Click:Connect(function()
    animSpdIdx = (animSpdIdx % #animSpeeds) + 1
    State.AnimSpeed = animSpeeds[animSpdIdx]
    spdCycleBtn.Text = "Velocidade: " .. State.AnimSpeed .. "x"
    if State.CurrentTrack then pcall(function() State.CurrentTrack:AdjustSpeed(State.AnimSpeed) end) end
end)

stopAnimBtn.MouseButton1Click:Connect(function()
    stopFEAnim()
    for _, btn in pairs(animCards) do
        btn.BackgroundColor3 = T.Surface
        btn.TextColor3 = T.Text
    end
end)

-- --- ABA 4: SUA (PERSONAGEM, PACOTES FE, CÂMERA & ESP) ---
addActionBtn(pSua, "🕊 Mobile Fly (Sub-UI)", "Voo pelo analógico + botões táteis Subir/Descer", "Abrir UI", function()
    flyWin.Visible = not flyWin.Visible
end)

addActionBtn(pSua, "🎭 Pacotes de Andar/Idle FE (Sub-UI)", "Zombie, Levitation, Ninja, Vampire, Robot (R15)", "Abrir UI", function()
    packWin.Visible = not packWin.Visible
end)

local _, setEspVisual = addToggleCard(pSua, "👁 ESP Jogadores", "Destaca jogadores e exibe nome através das paredes", function(on)
    setESP(on)
end)

local walkSpeeds = { 16, 28, 45, 75, 110 }
local wsIdx = 1
addActionBtn(pSua, "👟 Velocidade (WalkSpeed)", "Altera a velocidade da sua corrida", "16", function(_, b)
    wsIdx = (wsIdx % #walkSpeeds) + 1
    State.CustomWalkSpeed = walkSpeeds[wsIdx]
    b.Text = tostring(State.CustomWalkSpeed)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = State.CustomWalkSpeed end
end)

local jumpPowers = { 50, 85, 130, 180 }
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

local _, setInfJumpVisual = addToggleCard(pSua, "☁ Pulo Infinito", "Pule livremente no ar", function(on) State.InfJumpActive = on end)
local _, setBhopVisual = addToggleCard(pSua, "🐇 Bunny Hop (Auto Pulo)", "Pula automaticamente ao correr", function(on) State.BhopActive = on end)
local _, setNoclipVisual = addToggleCard(pSua, "👻 Noclip", "Atravesse paredes e objetos sólidos", function(on) setNoclip(on) end)
local _, setFbVisual = addToggleCard(pSua, "☀ FullBright (Visão Noturna)", "Clareia mapas muito escuros", function(on) setFullBright(on) end)
local _, setZoomVisual = addToggleCard(pSua, "🔭 Zoom Infinito", "Destrava o zoom máximo da câmera", function(on)
    State.UnzoomActive = on
    LocalPlayer.CameraMaxZoomDistance = on and 9999 or State.OrigMaxZoom
end)

local fovs = { 70, 90, 110, 120 }
local fovIdx = 1
addActionBtn(pSua, "🎥 Campo de Visão (FOV)", "Ajusta o ângulo da câmera", "70", function(_, b)
    fovIdx = (fovIdx % #fovs) + 1
    State.CameraFOV = fovs[fovIdx]
    b.Text = tostring(State.CameraFOV)
    if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = State.CameraFOV end
end)

local _, setAntiAfkVisual = addToggleCard(pSua, "🛡 Anti-AFK", "Evita kick por inatividade", function(on) State.AntiAfkActive = on end)

-- --- ABA 5: AJUSTES ---
local scales = { {lbl = "Auto", val = nil}, {lbl = "0.80x", val = 0.80}, {lbl = "1.00x", val = 1.00}, {lbl = "1.20x", val = 1.20} }
local scIdx = 1
addActionBtn(pCfg, "📱 Escala da UI (Celular)", "Ajuste o tamanho do gdot na sua tela", "Auto", function(_, b)
    scIdx = (scIdx % #scales) + 1
    manualScale = scales[scIdx].val
    b.Text = scales[scIdx].lbl
    updateAutoScale()
end)

addActionBtn(pCfg, "🗂 Fechar Todas Sub-UIs", "Oculta as janelas auxiliares abertas", "Fechar", function()
    for _, w in ipairs(SubUIs) do w.Visible = false end
end)

addActionBtn(pCfg, "❌ Encerrar gdot Hub", "Desativa tudo e remove da tela", "Encerrar", function()
    panicStopAll()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    hubGui:Destroy()
end)

-- =========================================================================
-- LOOP DE RODAPÉ AO VIVO & CONTROLES GLOBAIS
-- =========================================================================
track(task.spawn(function()
    while hubGui.Parent do
        local _, plr, dist = getTargetCharacter()
        if plr and dist < math.huge then
            footerLbl.Text = string.format("Alvo: %s (%.1f studs) • %d players • Rig: %s", plr.DisplayName, dist, #Players:GetPlayers(), getRigType())
        else
            footerLbl.Text = string.format("Nenhum player próximo • %d players • Rig: %s", #Players:GetPlayers(), getRigType())
        end
        task.wait(0.35)
    end
end))

panicStopAll = function()
    stopFollowOrbit()
    setTFollowVisual(false)
    setTOrbitVisual(false)
    setSarrarQuick(false)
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
    State.LowGravActive = false
    setLowGravVisual(false)
    Workspace.Gravity = State.OriginalGravity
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
    State.BhopActive = false
    setBhopVisual(false)
    setNoclip(false)
    setNoclipVisual(false)
    setFullBright(false)
    setFbVisual(false)
    State.UnzoomActive = false
    setZoomVisual(false)
    LocalPlayer.CameraMaxZoomDistance = State.OrigMaxZoom
    State.CameraFOV = 70
    if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = 70 end
    setESP(false)
    setEspVisual(false)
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

-- Reaplicação automática ao renascer
track(LocalPlayer.CharacterAdded:Connect(function()
    local savedAnim = State.CurrentAnim
    task.wait(1)
    if savedAnim then playFEAnim(savedAnim) end
    if State.SpinActive then setSpin(true) end
    if State.FlyActive then startFly() end
end))

-- Inicializa na aba Início
Tabs["home"].Visible = true
TabButtons["home"].btn.BackgroundTransparency = 0
TabButtons["home"].btn.TextColor3 = T.Moon
TabButtons["home"].ind.Visible = true

print("[gdot v2.0] Carregado com sucesso! Executor:", detectExecutor())
