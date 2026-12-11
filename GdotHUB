--[======================================================================]--
--        GDOT HUB v3.0 // UNIVERSAL FE (R6/R15) & MOBILE SUITE           --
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

local UI_NAME = "GdotHub_v3"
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
    Bg        = Color3.fromRGB(10, 12, 18),
    Sidebar   = Color3.fromRGB(15, 18, 27),
    Surface   = Color3.fromRGB(22, 26, 38),
    SurfaceUp = Color3.fromRGB(32, 37, 53),
    Border    = Color3.fromRGB(50, 58, 82),
    Text      = Color3.fromRGB(244, 247, 255),
    Muted     = Color3.fromRGB(142, 155, 180),
    Moon      = Color3.fromRGB(238, 243, 255),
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
-- 1. TELA DE CARREGAMENTO CELESTIAL (LUA DETALHADA + ANÉIS + ESTRELAS)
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
    card.Size = UDim2.new(0, 330, 0, 232)
    card.Position = UDim2.new(0.5, -165, 0.5, -116)
    card.BackgroundColor3 = T.Bg
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    addCorner(card, 20)
    addStroke(card, T.Accent, 1.5, 0.2)
    addGradient(card, Color3.fromRGB(22, 26, 44), Color3.fromRGB(9, 10, 16), 145)

    -- Estrelas de fundo cintilantes
    local stars = {}
    local starCoords = {
        {0.10, 0.12, 3}, {0.88, 0.14, 4}, {0.15, 0.42, 2}, {0.84, 0.38, 3},
        {0.25, 0.22, 2}, {0.74, 0.20, 3}, {0.08, 0.65, 3}, {0.91, 0.60, 2},
        {0.31, 0.48, 2}, {0.69, 0.49, 3}
    }
    for _, sc in ipairs(starCoords) do
        local st = Instance.new("Frame", card)
        st.Size = UDim2.new(0, sc[3], 0, sc[3])
        st.Position = UDim2.new(sc[1], 0, sc[2], 0)
        st.BackgroundColor3 = T.Moon
        st.BorderSizePixel = 0
        addCorner(st, 99)
        table.insert(stars, st)
    end

    -- Palco da Lua
    local moonStage = Instance.new("Frame", card)
    moonStage.Size = UDim2.new(0, 120, 0, 120)
    moonStage.Position = UDim2.new(0.5, -60, 0, 10)
    moonStage.BackgroundTransparency = 1

    -- 3 Camadas de Brilho Lunar Pulsante
    local halos = {}
    for idx, size in ipairs({112, 92, 74}) do
        local h = Instance.new("Frame", moonStage)
        h.Size = UDim2.new(0, size, 0, size)
        h.Position = UDim2.new(0.5, -size/2, 0.5, -size/2)
        h.BackgroundColor3 = (idx == 3) and T.Moon or T.Accent
        h.BackgroundTransparency = 0.90 + (idx * 0.015)
        h.BorderSizePixel = 0
        addCorner(h, 99)
        table.insert(halos, h)
    end

    -- Anel Orbital Externo + Satélite
    local orbit1 = Instance.new("Frame", moonStage)
    orbit1.Size = UDim2.new(0, 96, 0, 96)
    orbit1.Position = UDim2.new(0.5, -48, 0.5, -48)
    orbit1.BackgroundTransparency = 1
    addCorner(orbit1, 99)
    local o1Stroke = addStroke(orbit1, T.Accent, 1.5, 0.2)
    local o1Grad = Instance.new("UIGradient", o1Stroke)
    o1Grad.Color = ColorSequence.new(T.Moon, T.Accent)
    o1Grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0.65),
        NumberSequenceKeypoint.new(1, 1)
    })

    local sat1 = Instance.new("Frame", orbit1)
    sat1.Size = UDim2.new(0, 7, 0, 7)
    sat1.Position = UDim2.new(0.5, -3.5, 0, -3.5)
    sat1.BackgroundColor3 = T.Moon
    sat1.BorderSizePixel = 0
    addCorner(sat1, 99)

    -- Anel Orbital Interno + Satélite Ciano
    local orbit2 = Instance.new("Frame", moonStage)
    orbit2.Size = UDim2.new(0, 74, 0, 74)
    orbit2.Position = UDim2.new(0.5, -37, 0.5, -37)
    orbit2.BackgroundTransparency = 1
    addCorner(orbit2, 99)
    local o2Stroke = addStroke(orbit2, T.Cyan, 1.2, 0.3)
    local o2Grad = Instance.new("UIGradient", o2Stroke)
    o2Grad.Color = ColorSequence.new(T.Cyan, T.Bg)
    o2Grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(0.55, 0.8),
        NumberSequenceKeypoint.new(1, 1)
    })

    local sat2 = Instance.new("Frame", orbit2)
    sat2.Size = UDim2.new(0, 5, 0, 5)
    sat2.Position = UDim2.new(0.5, -2.5, 1, -2.5)
    sat2.BackgroundColor3 = T.Cyan
    sat2.BorderSizePixel = 0
    addCorner(sat2, 99)

    -- Lua Crescente com Crateras e Aro Luminoso
    local moonSpinner = Instance.new("Frame", moonStage)
    moonSpinner.Size = UDim2.new(0, 54, 0, 54)
    moonSpinner.Position = UDim2.new(0.5, -27, 0.5, -27)
    moonSpinner.BackgroundTransparency = 1

    local moonDisc = Instance.new("Frame", moonSpinner)
    moonDisc.Size = UDim2.new(0, 50, 0, 50)
    moonDisc.Position = UDim2.new(0.5, -25, 0.5, -25)
    moonDisc.BackgroundColor3 = T.Moon
    moonDisc.BorderSizePixel = 0
    moonDisc.ClipsDescendants = true
    addCorner(moonDisc, 99)
    addStroke(moonDisc, Color3.fromRGB(255, 255, 255), 1, 0.45)
    addGradient(moonDisc, Color3.fromRGB(255, 255, 255), Color3.fromRGB(160, 180, 250), 40)

    for _, cr in ipairs({ {10, 7, 29}, {7, 13, 12}, {6, 23, 37}, {4, 6, 19} }) do
        local c = Instance.new("Frame", moonDisc)
        c.Size = UDim2.new(0, cr[1], 0, cr[1])
        c.Position = UDim2.new(0, cr[2], 0, cr[3])
        c.BackgroundColor3 = Color3.fromRGB(140, 156, 215)
        c.BackgroundTransparency = 0.52
        c.BorderSizePixel = 0
        addCorner(c, 99)
    end

    local moonCut = Instance.new("Frame", moonDisc)
    moonCut.Size = UDim2.new(0, 41, 0, 41)
    moonCut.Position = UDim2.new(0, 16, 0, -5)
    moonCut.BackgroundColor3 = Color3.fromRGB(15, 18, 30)
    moonCut.BorderSizePixel = 0
    addCorner(moonCut, 99)

    -- Textos & Barra
    local brand = Instance.new("TextLabel", card)
    brand.Size = UDim2.new(1, 0, 0, 26)
    brand.Position = UDim2.new(0, 0, 0, 132)
    brand.BackgroundTransparency = 1
    brand.TextColor3 = T.Text
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 22
    brand.Text = "gdot"

    local sub = Instance.new("TextLabel", card)
    sub.Size = UDim2.new(1, -40, 0, 18)
    sub.Position = UDim2.new(0, 20, 0, 162)
    sub.BackgroundTransparency = 1
    sub.TextColor3 = T.Muted
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 11
    sub.Text = "Inicializando..."

    local pctLbl = Instance.new("TextLabel", card)
    pctLbl.Size = UDim2.new(1, -48, 0, 14)
    pctLbl.Position = UDim2.new(0, 24, 0, 182)
    pctLbl.BackgroundTransparency = 1
    pctLbl.TextColor3 = T.Cyan
    pctLbl.Font = Enum.Font.Code
    pctLbl.TextSize = 10
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.Text = "0%"

    local barBg = Instance.new("Frame", card)
    barBg.Size = UDim2.new(1, -48, 0, 6)
    barBg.Position = UDim2.new(0, 24, 0, 200)
    barBg.BackgroundColor3 = T.Surface
    barBg.BorderSizePixel = 0
    addCorner(barBg, 99)

    local barFill = Instance.new("Frame", barBg)
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = T.Moon
    barFill.BorderSizePixel = 0
    addCorner(barFill, 99)
    addGradient(barFill, T.Accent, T.Cyan, 0)

    local spinConn = RunService.RenderStepped:Connect(function(dt)
        moonSpinner.Rotation = (moonSpinner.Rotation + dt * 90) % 360
        orbit1.Rotation = (orbit1.Rotation + dt * 145) % 360
        orbit2.Rotation = (orbit2.Rotation - dt * 215) % 360
        local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3.8)
        for i, h in ipairs(halos) do
            h.BackgroundTransparency = 0.87 + (i * 0.015) + pulse * 0.07
        end
        for i, st in ipairs(stars) do
            st.BackgroundTransparency = 0.1 + 0.8 * (0.5 + 0.5 * math.sin(os.clock() * 4.5 + i * 1.1))
        end
    end)

    local steps = {
        { p = 0.25, pct = "25%",  t = "Executor: " .. detectExecutor() },
        { p = 0.55, pct = "55%",  t = "Mapeando Rig (" .. getRigType() .. ") & Animações FE..." },
        { p = 0.85, pct = "85%",  t = "Montando Hub Mobile..." },
        { p = 1.00, pct = "100%", t = "gdot v3.0 pronto!" }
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
    SelectedPlayer = nil,
    FollowActive = false,
    OrbitActive = false,
    SpectateActive = false,
    FollowConn = nil,
    OrbitAngle = 0,
    BangInterval = 0.26, -- Intervalo de passo frente/trás andando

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
    AnimSpeed = 1.8,
    AnimLoopConn = nil,

    -- Sua (Personagem, Câmera, ESP, Anti-Fling, AirWalk, Visual, Pacotes)
    FlyActive = false,
    FlySpeed = 55,
    FlyVert = 0,
    FlyConn = nil,
    FlyBV = nil,
    FlyBG = nil,
    AirWalkActive = false,
    AirWalkPart = nil,
    AirWalkConn = nil,
    AntiFlingActive = false,
    AntiFlingConn = nil,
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
    OriginalAnimateIds = nil,
    GhostActive = false,
    LightObj = nil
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
-- 2A. SARRAR ANDANDO NATURALMENTE (SEM GRUDAR, SEM TELEPORTE, SEM FICAR DURO)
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
        if State.CustomWalkSpeed == 16 then
            hum.WalkSpeed = 16
        end
        if root then pcall(function() hum:MoveTo(root.Position) end) end
    end
end

local function startFollowLoop()
    if State.FollowConn then State.FollowConn:Disconnect() end
    local nextMoveUpdate = 0
    local nextPhaseFlip = 0
    local stepForward = true
    local inCloseMode = false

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
            State.OrbitAngle = (State.OrbitAngle + dt * 3.0) % (math.pi * 2)
            local dest = tRoot.Position + Vector3.new(math.cos(State.OrbitAngle) * 4.5, 0, math.sin(State.OrbitAngle) * 4.5)
            if os.clock() >= nextMoveUpdate then
                nextMoveUpdate = os.clock() + 0.08
                hum:MoveTo(dest)
            end
            return
        end

        -- MODO SARRAR ANDANDO NATURALMENTE
        local behindSpot = (tRoot.CFrame * CFrame.new(0, 0, 2.6)).Position
        local dist = (root.Position - behindSpot).Magnitude

        if dist > 6.8 then
            inCloseMode = false
        elseif dist <= 4.6 then
            inCloseMode = true
        end

        if not inCloseMode then
            -- Longe: caminha normalmente até o player (sem grudar nem teleportar!)
            hum.AutoRotate = true
            if State.CustomWalkSpeed == 16 then hum.WalkSpeed = 16 end
            if os.clock() >= nextMoveUpdate then
                nextMoveUpdate = os.clock() + 0.10
                hum:MoveTo(behindSpot)
            end
        else
            -- Perto atrás dele: continua ANDANDO (usando Humanoid:MoveTo) para frente e para trás!
            hum.AutoRotate = false
            -- Velocidade ágil só para dar o passo frente/trás com fluidez natural
            if State.CustomWalkSpeed == 16 then
                hum.WalkSpeed = math.clamp(math.floor(7 / State.BangInterval), 20, 32)
            end

            if os.clock() >= nextPhaseFlip then
                nextPhaseFlip = os.clock() + State.BangInterval
                stepForward = not stepForward
            end

            if os.clock() >= nextMoveUpdate then
                nextMoveUpdate = os.clock() + 0.05
                local zGoal = stepForward and 1.25 or 4.15
                local goalPos = (tRoot.CFrame * CFrame.new(0, 0, zGoal)).Position
                hum:MoveTo(goalPos)
            end

            -- Apenas gira suavemente para olhar para as costas do player (sem travar nem teleportar posição!)
            local lookAtTarget = Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z)
            if (lookAtTarget - root.Position).Magnitude > 0.15 then
                local desiredCF = CFrame.lookAt(root.Position, lookAtTarget)
                root.CFrame = root.CFrame:Lerp(desiredCF, 0.35)
            end
        end
    end)
end

-- =========================================================================
-- 2B. FUN & FÍSICAS FE
-- =========================================================================
local function setSpectate(enabled)
    State.SpectateActive = enabled
    if enabled then
        local tChar = getTargetCharacter()
        local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
        if tHum and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = tHum end
    else
        local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if myHum and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = myHum end
    end
end

local function setSpin(enabled)
    State.SpinActive = enabled
    if State.SpinObj then pcall(function() State.SpinObj:Destroy() end) State.SpinObj = nil end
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
-- 2C. CATÁLOGO EXPANDIDO DE 22 ANIMAÇÕES FE (R6 & R15 VERIFICADOS)
-- =========================================================================
local FE_ANIMS = {
    -- Suspeitas / Especiais
    { Name = "Jerk (Loop)",        R15 = "rbxassetid://698251653",  R6 = "rbxassetid://72042024",  Window = { R15 = {0.58, 0.72}, R6 = {0.55, 0.69} } },
    { Name = "Posição Cachorro",   R15 = "rbxassetid://616165109",  R6 = "rbxassetid://282574440" },
    { Name = "Bend (Inclinado)",   R15 = "rbxassetid://696096087",  R6 = "rbxassetid://182724289", Ratio = { R15 = {0.42, 0.56}, R6 = {0.40, 0.75} } },
    { Name = "Bend + (Fundo)",     R15 = "rbxassetid://4686925579", R6 = "rbxassetid://204292303", Ratio = { R15 = {0.35, 0.70}, R6 = {0.32, 0.55} } },
    { Name = "Braços Frente Baixo",R15 = "rbxassetid://3337978742", R6 = "rbxassetid://225975820", FreezeR6 = 3.0 },
    { Name = "Cotoco (Sem Braço)", R15 = "rbxassetid://4940563117", R6 = "rbxassetid://33169583" },
    { Name = "Mãos na Frente",     R15 = "rbxassetid://675025795",  R6 = "rbxassetid://45504977",  FreezeR6 = 3.0 },
    { Name = "Deitado / Sleep",    R15 = "rbxassetid://2695918332", R6 = "rbxassetid://181525546" },
    { Name = "Agachar Hold",       R15 = "rbxassetid://5104344710", R6 = "rbxassetid://287325678", FreezeR6 = 3.0 },
    { Name = "Braços Grandes",     R15 = "rbxassetid://3333387824", R6 = "rbxassetid://161268368", FreezeR6 = 3.0 },
    -- Clássicas & Troll
    { Name = "T-Pose Travado",     R15 = "rbxassetid://2516930867", R6 = "rbxassetid://27432691",  FreezeR15 = 0.0 },
    { Name = "Fling Arms",         R15 = "rbxassetid://754656200",  R6 = "rbxassetid://259438880" },
    { Name = "Spinner",            R15 = "rbxassetid://754658275",  R6 = "rbxassetid://188632011" },
    { Name = "Levitar",            R15 = "rbxassetid://616006778",  R6 = "rbxassetid://313762630" },
    { Name = "Desmaiar",           R15 = "rbxassetid://616166655",  R6 = "rbxassetid://181526230" },
    { Name = "Zumbi",              R15 = "rbxassetid://616158929",  R6 = "rbxassetid://183294396" },
    { Name = "Clone / Bug Chão",   R15 = "rbxassetid://746398327",  R6 = "rbxassetid://215384594" },
    { Name = "Sentar no Ar",       R15 = "rbxassetid://12520993168",R6 = "rbxassetid://179224234" },
    { Name = "Cabeça Solta",       R15 = "rbxassetid://675025570",  R6 = "rbxassetid://35154961" },
    { Name = "Cabeça Flutuante",   R15 = "rbxassetid://582855105",  R6 = "rbxassetid://121572214" },
    { Name = "Dança 1",            R15 = "rbxassetid://5917459365", R6 = "rbxassetid://182435998" },
    { Name = "Dança 2",            R15 = "rbxassetid://5918726674", R6 = "rbxassetid://429703734" }
}

local function stopFEAnim()
    State.CurrentAnim = nil
    if State.AnimLoopConn then State.AnimLoopConn:Disconnect() State.AnimLoopConn = nil end
    if State.CurrentTrack then
        pcall(function() State.CurrentTrack:Stop(0.1) State.CurrentTrack:Destroy() end)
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

    -- Suaviza tracks Idle padrão no R15 para não brigar com a pose FE
    for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
        if tr ~= track and tr.Priority == Enum.AnimationPriority.Core then
            pcall(function() tr:Stop(0.05) end)
        end
    end

    local freezeTarget = (rig == "R15") and entry.FreezeR15 or entry.FreezeR6
    if freezeTarget ~= nil then
        track.Looped = true
        track:Play(0, 1, 0)
        State.AnimLoopConn = RunService.RenderStepped:Connect(function()
            if not State.CurrentTrack then return end
            if not track.IsPlaying then track:Play(0, 1, 0) end
            local len = track.Length
            if len > 0 then
                track.TimePosition = math.clamp(freezeTarget, 0, math.max(0, len - 0.05))
            end
            track:AdjustSpeed(0)
            track:AdjustWeight(1, 0)
        end)
    elseif entry.Window or entry.Ratio then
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
            track:AdjustWeight(1, 0)
        end)
    else
        track.Looped = true
        track:Play(0.05, 1, State.AnimSpeed)
        track:AdjustSpeed(State.AnimSpeed)
        track:AdjustWeight(1, 0)
    end
end

-- =========================================================================
-- 2D. PACOTES DE ANIMAÇÃO R15 FE + VISUAL AVATAR + AIR WALK + ANTI-FLING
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

-- Air Walk (Plataforma invisível nos pés)
local function setAirWalk(enabled)
    State.AirWalkActive = enabled
    if State.AirWalkConn then State.AirWalkConn:Disconnect() State.AirWalkConn = nil end
    if State.AirWalkPart then pcall(function() State.AirWalkPart:Destroy() end) State.AirWalkPart = nil end
    if enabled then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end

        local p = Instance.new("Part")
        p.Name = "GdotAirWalk"
        p.Size = Vector3.new(7, 0.5, 7)
        p.Anchored = true
        p.CanCollide = true
        p.Transparency = 0.72
        p.Color = T.Accent
        p.Material = Enum.Material.ForceField
        p.Parent = Workspace
        State.AirWalkPart = p

        local lockY = root.Position.Y - (hum.HipHeight + 1.4)
        State.AirWalkConn = RunService.RenderStepped:Connect(function()
            if not State.AirWalkActive or not State.AirWalkPart then return end
            local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if not r or not h then return end
            if h.Jump or r.Position.Y - (h.HipHeight + 1.4) > lockY + 0.5 then
                lockY = r.Position.Y - (h.HipHeight + 1.4)
            end
            State.AirWalkPart.CFrame = CFrame.new(r.Position.X, lockY, r.Position.Z)
        end)
    end
end

-- Anti-Fling (Desativa colisão de outros players + trava velocidade abusiva)
local function setAntiFling(enabled)
    State.AntiFlingActive = enabled
    if State.AntiFlingConn then State.AntiFlingConn:Disconnect() State.AntiFlingConn = nil end
    if enabled then
        State.AntiFlingConn = RunService.Stepped:Connect(function()
            if not State.AntiFlingActive then return end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    for _, part in ipairs(plr.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot and not State.FlyActive then
                if myRoot.AssemblyAngularVelocity.Magnitude > 50 then
                    myRoot.AssemblyAngularVelocity = Vector3.zero
                end
                if myRoot.AssemblyLinearVelocity.Magnitude > 140 then
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                end
            end
        end)
    end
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

-- ESP Completo (Highlight + Nome + Distância + Vida)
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
        task.wait(0.25)
        if not State.EspActive then return end
        local head = char:FindFirstChild("Head") or char:WaitForChild("HumanoidRootPart", 4)
        local hum = char:FindFirstChildOfClass("Humanoid")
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
        bb.Size = UDim2.new(0, 150, 0, 34)
        bb.StudsOffset = Vector3.new(0, 2.7, 0)
        bb.AlwaysOnTop = true
        bb.Parent = head

        local lbl = Instance.new("TextLabel", bb)
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = T.Moon
        lbl.TextStrokeTransparency = 0.35
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.Text = plr.DisplayName
        table.insert(State.EspObjects, bb)

        local upd
        upd = RunService.Heartbeat:Connect(function()
            if not State.EspActive or not bb.Parent or not head.Parent then
                upd:Disconnect()
                return
            end
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local dStr = myRoot and string.format("%.0fm", (myRoot.Position - head.Position).Magnitude) or "?"
            local hpStr = hum and string.format("%.0fHP", hum.Health) or ""
            lbl.Text = string.format("%s\n[%s | %s]", plr.DisplayName, hpStr, dStr)
        end)
        table.insert(Connections, upd)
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
    uiScale.Scale = math.clamp(math.min((vp.X * 0.93) / 510, (vp.Y * 0.90) / 315), 0.56, 1.15)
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

-- SUB-UI 1: TARGET HUB
local targetWin = createSubWindow("🎯 gdot // Target Hub", 248, 272, UDim2.new(0.03, 0, 0.16, 0))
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
_, setTFollowVisual = makeSubToggle(targetWin, 76, "🔥 Sarrar (Andando)", function(on)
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
bangSpdBtn.Text = "Ritmo Passos: Rápido"
bangSpdBtn.ZIndex = 11
addCorner(bangSpdBtn, 6)
local bangPresets = { {lbl="Suave", v=0.38}, {lbl="Rápido", v=0.25}, {lbl="Turbo", v=0.16} }
local bangIdx = 2
bangSpdBtn.MouseButton1Click:Connect(function()
    bangIdx = (bangIdx % #bangPresets) + 1
    State.BangInterval = bangPresets[bangIdx].v
    bangSpdBtn.Text = "Ritmo Passos: " .. bangPresets[bangIdx].lbl
end)

_, setTOrbitVisual = makeSubToggle(targetWin, 144, "🪐 Orbitar Andando", function(on)
    if on then State.FollowActive = false setTFollowVisual(false) end
    State.OrbitActive = on
    setTOrbitVisual(on)
    if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setTSpecVisual = makeSubToggle(targetWin, 182, "👁 Espionar (Spectate)", function(on) setSpectate(on) end)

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
local animBarWin = createSubWindow("⚡ Barra Rápida FE", 244, 128, UDim2.new(0.03, 0, 0.65, 0))
local quickGrid = Instance.new("Frame", animBarWin)
quickGrid.Size = UDim2.new(1, -16, 1, -40)
quickGrid.Position = UDim2.new(0, 8, 0, 36)
quickGrid.BackgroundTransparency = 1
quickGrid.ZIndex = 11
local qLayout = Instance.new("UIGridLayout", quickGrid)
qLayout.CellSize = UDim2.new(0.5, -4, 0, 36)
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

-- SUB-UI 5: PACOTES R15 FE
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

-- SUB-UI 6: VISUAL DO AVATAR (CLIENT)
local visWin = createSubWindow("🎨 Visual Avatar (Client)", 232, 232, UDim2.new(0.35, 0, 0.16, 0))
local _, setGhostVisual = makeSubToggle(visWin, 40, "👻 Corpo Fantasma", function(on)
    State.GhostActive = on
    local char = LocalPlayer.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                p.Transparency = on and 0.65 or 0
            end
        end
    end
end)

local _, setGlowVisual = makeSubToggle(visWin, 78, "💡 Aura / Luz Pessoal", function(on)
    if State.LightObj then pcall(function() State.LightObj:Destroy() end) State.LightObj = nil end
    if on then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local pl = Instance.new("PointLight")
            pl.Range = 28
            pl.Brightness = 2.5
            pl.Color = T.Moon
            pl.Parent = root
            State.LightObj = pl
        end
    end
end)

local headlessBtn = Instance.new("TextButton", visWin)
headlessBtn.Size = UDim2.new(1, -20, 0, 32)
headlessBtn.Position = UDim2.new(0, 10, 0, 116)
headlessBtn.BackgroundColor3 = T.Surface
headlessBtn.TextColor3 = T.Text
headlessBtn.Font = Enum.Font.GothamSemibold
headlessBtn.TextSize = 11
headlessBtn.Text = "🎃 Headless (Visual)"
headlessBtn.ZIndex = 11
addCorner(headlessBtn, 7)
local hlOn = false
headlessBtn.MouseButton1Click:Connect(function()
    hlOn = not hlOn
    local head = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
    if head then
        head.Transparency = hlOn and 1 or 0
        for _, d in ipairs(head:GetChildren()) do
            if d:IsA("Decal") then d.Transparency = hlOn and 1 or 0 end
        end
    end
    headlessBtn.BackgroundColor3 = hlOn and T.Accent or T.Surface
    headlessBtn.TextColor3 = hlOn and Color3.fromRGB(10, 12, 20) or T.Text
end)

local noAccBtn = Instance.new("TextButton", visWin)
noAccBtn.Size = UDim2.new(1, -20, 0, 32)
noAccBtn.Position = UDim2.new(0, 10, 0, 154)
noAccBtn.BackgroundColor3 = T.SurfaceUp
noAccBtn.TextColor3 = T.Text
noAccBtn.Font = Enum.Font.GothamSemibold
noAccBtn.TextSize = 11
noAccBtn.Text = "🎩 Ocultar Acessórios"
noAccBtn.ZIndex = 11
addCorner(noAccBtn, 7)
local accHidden = false
noAccBtn.MouseButton1Click:Connect(function()
    accHidden = not accHidden
    local char = LocalPlayer.Character
    if char then
        for _, a in ipairs(char:GetChildren()) do
            if a:IsA("Accessory") then
                for _, p in ipairs(a:GetDescendants()) do
                    if p:IsA("BasePart") then p.Transparency = accHidden and 1 or 0 end
                end
            end
        end
    end
    noAccBtn.Text = accHidden and "🎩 Acessórios Ocultos" or "🎩 Ocultar Acessórios"
end)

local resetVisBtn = Instance.new("TextButton", visWin)
resetVisBtn.Size = UDim2.new(1, -20, 0, 30)
resetVisBtn.Position = UDim2.new(0, 10, 0, 192)
resetVisBtn.BackgroundColor3 = Color3.fromRGB(58, 30, 38)
resetVisBtn.TextColor3 = T.Red
resetVisBtn.Font = Enum.Font.GothamBold
resetVisBtn.TextSize = 10
resetVisBtn.Text = "Restaurar Visual"
resetVisBtn.ZIndex = 11
addCorner(resetVisBtn, 6)
resetVisBtn.MouseButton1Click:Connect(function()
    hlOn = false
    accHidden = false
    State.GhostActive = false
    setGhostVisual(false)
    if State.LightObj then pcall(function() State.LightObj:Destroy() end) State.LightObj = nil end
    setGlowVisual(false)
    headlessBtn.BackgroundColor3 = T.Surface
    headlessBtn.TextColor3 = T.Text
    noAccBtn.Text = "🎩 Ocultar Acessórios"
    local char = LocalPlayer.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if (p:IsA("BasePart") and p.Name ~= "HumanoidRootPart") or p:IsA("Decal") then
                p.Transparency = 0
            end
        end
    end
end)

-- SUB-UI 7: RADAR DE JOGADORES
local radarWin = createSubWindow("📡 Radar & Teleporte", 254, 240, UDim2.new(0.35, 0, 0.45, 0))
local radarRefresh = Instance.new("TextButton", radarWin)
radarRefresh.Size = UDim2.new(1, -20, 0, 26)
radarRefresh.Position = UDim2.new(0, 10, 0, 38)
radarRefresh.BackgroundColor3 = T.SurfaceUp
radarRefresh.TextColor3 = T.Cyan
radarRefresh.Font = Enum.Font.GothamBold
radarRefresh.TextSize = 10
radarRefresh.Text = "↻ Atualizar Lista de Jogadores"
radarRefresh.ZIndex = 11
addCorner(radarRefresh, 6)

local radarScroll = Instance.new("ScrollingFrame", radarWin)
radarScroll.Size = UDim2.new(1, -16, 1, -76)
radarScroll.Position = UDim2.new(0, 8, 0, 68)
radarScroll.BackgroundTransparency = 1
radarScroll.BorderSizePixel = 0
radarScroll.ScrollBarThickness = 3
radarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
radarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
radarScroll.ZIndex = 11
blockDragOn(radarScroll)
local rLayout = Instance.new("UIListLayout", radarScroll)
rLayout.SortOrder = Enum.SortOrder.LayoutOrder
rLayout.Padding = UDim.new(0, 4)

local function refreshRadar()
    for _, c in ipairs(radarScroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local row = Instance.new("Frame", radarScroll)
            row.Size = UDim2.new(1, -4, 0, 28)
            row.BackgroundColor3 = T.Surface
            row.ZIndex = 12
            addCorner(row, 6)

            local tRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local dStr = (myRoot and tRoot) and string.format("%.0fm", (myRoot.Position - tRoot.Position).Magnitude) or "--"

            local nl = Instance.new("TextLabel", row)
            nl.Size = UDim2.new(1, -86, 1, 0)
            nl.Position = UDim2.new(0, 8, 0, 0)
            nl.BackgroundTransparency = 1
            nl.TextColor3 = T.Text
            nl.Font = Enum.Font.Gotham
            nl.TextSize = 10
            nl.TextXAlignment = Enum.TextXAlignment.Left
            nl.TextTruncate = Enum.TextTruncate.AtEnd
            nl.Text = string.format("%s (%s)", plr.DisplayName, dStr)
            nl.ZIndex = 12

            local tpB = Instance.new("TextButton", row)
            tpB.Size = UDim2.new(0, 34, 0, 20)
            tpB.Position = UDim2.new(1, -76, 0, 4)
            tpB.BackgroundColor3 = T.Accent
            tpB.TextColor3 = Color3.fromRGB(10, 12, 20)
            tpB.Font = Enum.Font.GothamBold
            tpB.TextSize = 9
            tpB.Text = "Ir"
            tpB.ZIndex = 12
            addCorner(tpB, 4)
            tpB.MouseButton1Click:Connect(function()
                local mr = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local tr = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if mr and tr then mr.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
            end)

            local spB = Instance.new("TextButton", row)
            spB.Size = UDim2.new(0, 36, 0, 20)
            spB.Position = UDim2.new(1, -39, 0, 4)
            spB.BackgroundColor3 = T.SurfaceUp
            spB.TextColor3 = T.Text
            spB.Font = Enum.Font.GothamBold
            spB.TextSize = 9
            spB.Text = "Ver"
            spB.ZIndex = 12
            addCorner(spB, 4)
            spB.MouseButton1Click:Connect(function()
                State.SelectedPlayer = plr
                targetNameLbl.Text = plr.DisplayName
                setSpectate(true)
                setTSpecVisual(true)
            end)
        end
    end
end
radarRefresh.MouseButton1Click:Connect(refreshRadar)

-- =========================================================================
-- JANELA PRINCIPAL DO GDOT HUB
-- =========================================================================
local mainFrame = Instance.new("Frame", hubGui)
mainFrame.Size = UDim2.new(0, 510, 0, 312)
mainFrame.Position = UDim2.new(0.5, -255, 0.5, -156)
mainFrame.BackgroundColor3 = T.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
addCorner(mainFrame, 14)
addStroke(mainFrame, T.Border, 1.3, 0.2)
makeMovable(mainFrame, mainFrame, true)

local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, 124, 1, 0)
sidebar.BackgroundColor3 = T.Sidebar
sidebar.BorderSizePixel = 0
addGradient(sidebar, Color3.fromRGB(18, 22, 34), Color3.fromRGB(11, 13, 20), 180)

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
verLbl.TextColor3 = T.Cyan
verLbl.Font = Enum.Font.Code
verLbl.TextSize = 9
verLbl.TextXAlignment = Enum.TextXAlignment.Left
verLbl.Text = "v3.0 • " .. getRigType()

local tabList = Instance.new("Frame", sidebar)
tabList.Size = UDim2.new(1, -14, 1, -60)
tabList.Position = UDim2.new(0, 7, 0, 54)
tabList.BackgroundTransparency = 1
local tlLayout = Instance.new("UIListLayout", tabList)
tlLayout.SortOrder = Enum.SortOrder.LayoutOrder
tlLayout.Padding = UDim.new(0, 5)

local rightArea = Instance.new("Frame", mainFrame)
rightArea.Size = UDim2.new(1, -124, 1, 0)
rightArea.Position = UDim2.new(0, 124, 0, 0)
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
-- ABAS & CONSTRUTORES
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
    "Jogo: %s\nExecutor: %s  |  Rig Detectado: %s\nModo: FE Universal (R6 + R15 Otimizado)",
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
addActionBtn(pFun, "🎯 Target Hub (Sub-UI)", "Escolher player, Sarrar andando, Orbitar e Espionar", "Abrir UI", function()
    targetWin.Visible = not targetWin.Visible
end)

addActionBtn(pFun, "🌀 FE Spin & Físicas (Sub-UI)", "Pião FE, Jitter, Estátua e Gravidade Lunar", "Abrir UI", function()
    physWin.Visible = not physWin.Visible
end)

local _, setSarrarQuick = addToggleCard(pFun, "🔥 Sarrar no Mais Próximo (Andando)", "Vai andando até atrás e mexe frente/trás sem grudar", function(on)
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

addActionBtn(pFun, "🪑 Sentar em Qualquer Lugar", "Força o estado de sentado onde você estiver", "Sentar", function()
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
spdCycleBtn.Text = "Velocidade: 1.8x"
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
    c.TextSize = 10
    c.TextTruncate = Enum.TextTruncate.AtEnd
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

local animSpeeds = { 0.6, 1.2, 1.8, 3.0, 5.0 }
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

-- --- ABA 4: SUA (TURBINADA!) ---
addActionBtn(pSua, "🕊 Mobile Fly (Sub-UI)", "Voo pelo analógico + botões táteis Subir/Descer", "Abrir UI", function()
    flyWin.Visible = not flyWin.Visible
end)

addActionBtn(pSua, "📡 Radar & Teleporte (Sub-UI)", "Veja distâncias e vá/assista qualquer player", "Abrir UI", function()
    radarWin.Visible = not radarWin.Visible
    if radarWin.Visible then refreshRadar() end
end)

addActionBtn(pSua, "🎭 Pacotes de Andar/Idle FE (Sub-UI)", "Levitation, Zombie, Ninja, Vampire, Robot (R15)", "Abrir UI", function()
    packWin.Visible = not packWin.Visible
end)

addActionBtn(pSua, "🎨 Visual Avatar Client (Sub-UI)", "Headless, Fantasma, Luz Pessoal e Acessórios", "Abrir UI", function()
    visWin.Visible = not visWin.Visible
end)

local _, setAntiFlingVisual = addToggleCard(pSua, "🛡 Anti-Fling (Proteção)", "Impede outros jogadores de arremessarem você", function(on)
    setAntiFling(on)
end)

local _, setAirWalkVisual = addToggleCard(pSua, "☁ Andar no Ar (Air Walk)", "Plataforma invisível que permite andar no céu", function(on)
    setAirWalk(on)
end)

local _, setEspVisual = addToggleCard(pSua, "👁 ESP Jogadores Completo", "Highlight + Nome + Vida + Distância em metros", function(on)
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

local _, setAntiAfkVisual = addToggleCard(pSua, "⏱ Anti-AFK", "Evita kick por inatividade", function(on) State.AntiAfkActive = on end)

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
task.spawn(function()
    while hubGui.Parent do
        local _, plr, dist = getTargetCharacter()
        if plr and dist < math.huge then
            footerLbl.Text = string.format("Alvo: %s (%.1fm) • %d players • Rig: %s", plr.DisplayName, dist, #Players:GetPlayers(), getRigType())
        else
            footerLbl.Text = string.format("Nenhum player próximo • %d players • Rig: %s", #Players:GetPlayers(), getRigType())
        end
        task.wait(0.35)
    end
end)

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
    setAirWalk(false)
    setAirWalkVisual(false)
    setAntiFling(false)
    setAntiFlingVisual(false)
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

track(LocalPlayer.CharacterAdded:Connect(function()
    local savedAnim = State.CurrentAnim
    task.wait(1)
    verLbl.Text = "v3.0 • " .. getRigType()
    if savedAnim then playFEAnim(savedAnim) end
    if State.SpinActive then setSpin(true) end
    if State.FlyActive then startFly() end
    if State.AirWalkActive then setAirWalk(true) end
end))

Tabs["home"].Visible = true
TabButtons["home"].btn.BackgroundTransparency = 0
TabButtons["home"].btn.TextColor3 = T.Moon
TabButtons["home"].ind.Visible = true

print("[gdot v3.0] Carregado! Executor:", detectExecutor(), "| Rig:", getRigType())
