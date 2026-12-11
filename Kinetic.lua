-- =========================================================================
-- KINETIC FE STUDIO — FULLSCREEN BATTLE LOADING + MINIMALIST MOBILE HUB
-- =========================================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local SAVE_FILE = "KineticFEStudio_Saves.json"

local function getSafeParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local UIParent = getSafeParent()

for _, oldName in ipairs({"KineticFEStudio", "KineticFEStudio_Load"}) do
    local old = UIParent:FindFirstChild(oldName)
    if old then old:Destroy() end
end

-- ==========================================
-- 1. LOADING EM TELA CHEIA COM BATALHA REAL
-- ==========================================
do
    local LoadGui = Instance.new("ScreenGui")
    LoadGui.Name = "KineticFEStudio_Load"
    LoadGui.IgnoreGuiInset = true
    LoadGui.DisplayOrder = 999
    LoadGui.Parent = UIParent

    local Backdrop = Instance.new("Frame")
    Backdrop.Size = UDim2.new(1, 0, 1, 0)
    Backdrop.BackgroundColor3 = Color3.fromRGB(7, 7, 11)
    Backdrop.BorderSizePixel = 0
    Backdrop.Parent = LoadGui

    -- Grade sutil de fundo
    local SubtleGlow = Instance.new("Frame")
    SubtleGlow.Size = UDim2.new(0.7, 0, 0.6, 0)
    SubtleGlow.Position = UDim2.new(0.5, 0, 0.45, 0)
    SubtleGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    SubtleGlow.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
    SubtleGlow.BackgroundTransparency = 0.65
    SubtleGlow.BorderSizePixel = 0
    SubtleGlow.Parent = Backdrop
    Instance.new("UICorner", SubtleGlow).CornerRadius = UDim.new(1, 0)

    -- Palco centralizado com escala automática para qualquer celular/PC
    local Stage = Instance.new("Frame")
    Stage.Size = UDim2.new(0, 520, 0, 220)
    Stage.Position = UDim2.new(0.5, 0, 0.44, 0)
    Stage.AnchorPoint = Vector2.new(0.5, 0.5)
    Stage.BackgroundTransparency = 1
    Stage.ClipsDescendants = false
    Stage.Parent = Backdrop

    local StageScale = Instance.new("UIScale")
    StageScale.Parent = Stage
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(900, 450)
    StageScale.Scale = math.clamp(math.min((vp.X * 0.92) / 520, (vp.Y * 0.62) / 220), 0.55, 1.5)

    -- Linha do chão da arena
    local Floor = Instance.new("Frame")
    Floor.Size = UDim2.new(1, -40, 0, 2)
    Floor.Position = UDim2.new(0, 20, 0, 180)
    Floor.BackgroundColor3 = Color3.fromRGB(55, 55, 80)
    Floor.BorderSizePixel = 0
    Floor.Parent = Stage

    local FloorGrad = Instance.new("UIGradient")
    FloorGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.15, 0.2),
        NumberSequenceKeypoint.new(0.85, 0.2),
        NumberSequenceKeypoint.new(1, 1)
    })
    FloorGrad.Parent = Floor

    -- Construtor de lutador articulado completo (cabeça, tronco, 2 pernas, 2 braços + espada)
    local function createFighter(xPos, accent, dir)
        local root = Instance.new("Frame")
        root.Size = UDim2.new(0, 34, 0, 72)
        root.Position = UDim2.new(0, xPos, 0, 144)
        root.AnchorPoint = Vector2.new(0.5, 0.5)
        root.BackgroundTransparency = 1
        root.Parent = Stage

        local head = Instance.new("Frame")
        head.Size = UDim2.new(0, 14, 0, 14)
        head.Position = UDim2.new(0.5, 0, 0, 8)
        head.AnchorPoint = Vector2.new(0.5, 0.5)
        head.BackgroundColor3 = Color3.fromRGB(245, 245, 255)
        head.BorderSizePixel = 0
        head.Parent = root
        Instance.new("UICorner", head).CornerRadius = UDim.new(1, 0)

        local visor = Instance.new("Frame")
        visor.Size = UDim2.new(0, 7, 0, 3)
        visor.Position = UDim2.new(0.5, dir * 3, 0.5, -1)
        visor.AnchorPoint = Vector2.new(0.5, 0.5)
        visor.BackgroundColor3 = accent
        visor.BorderSizePixel = 0
        visor.Parent = head

        local torso = Instance.new("Frame")
        torso.Size = UDim2.new(0, 6, 0, 26)
        torso.Position = UDim2.new(0.5, 0, 0, 29)
        torso.AnchorPoint = Vector2.new(0.5, 0.5)
        torso.BackgroundColor3 = Color3.fromRGB(235, 235, 250)
        torso.BorderSizePixel = 0
        torso.Parent = root
        Instance.new("UICorner", torso).CornerRadius = UDim.new(1, 0)

        local legL = Instance.new("Frame")
        legL.Size = UDim2.new(0, 4, 0, 24)
        legL.Position = UDim2.new(0.5, -3, 0, 41)
        legL.AnchorPoint = Vector2.new(0.5, 0)
        legL.Rotation = 20
        legL.BackgroundColor3 = Color3.fromRGB(190, 190, 215)
        legL.BorderSizePixel = 0
        legL.Parent = root
        Instance.new("UICorner", legL).CornerRadius = UDim.new(1, 0)

        local legR = Instance.new("Frame")
        legR.Size = UDim2.new(0, 4, 0, 24)
        legR.Position = UDim2.new(0.5, 3, 0, 41)
        legR.AnchorPoint = Vector2.new(0.5, 0)
        legR.Rotation = -20
        legR.BackgroundColor3 = Color3.fromRGB(220, 220, 240)
        legR.BorderSizePixel = 0
        legR.Parent = root
        Instance.new("UICorner", legR).CornerRadius = UDim.new(1, 0)

        local backArm = Instance.new("Frame")
        backArm.Size = UDim2.new(0, 4, 0, 20)
        backArm.Position = UDim2.new(0.5, -dir * 2, 0, 19)
        backArm.AnchorPoint = Vector2.new(0.5, 0.1)
        backArm.Rotation = (dir == 1) and 38 or -38
        backArm.BackgroundColor3 = Color3.fromRGB(170, 170, 195)
        backArm.BorderSizePixel = 0
        backArm.Parent = root
        Instance.new("UICorner", backArm).CornerRadius = UDim.new(1, 0)

        local arm = Instance.new("Frame")
        arm.Size = UDim2.new(0, 4, 0, 21)
        arm.Position = UDim2.new(0.5, dir * 2, 0, 19)
        arm.AnchorPoint = Vector2.new(0.5, 0.1)
        arm.Rotation = (dir == 1) and -35 or 35
        arm.BackgroundColor3 = Color3.fromRGB(245, 245, 255)
        arm.BorderSizePixel = 0
        arm.Parent = root
        Instance.new("UICorner", arm).CornerRadius = UDim.new(1, 0)

        local blade = Instance.new("Frame")
        blade.Size = UDim2.new(0, 3, 0, 30)
        blade.Position = UDim2.new(0.5, 0, 1, -2)
        blade.AnchorPoint = Vector2.new(0.5, 0)
        blade.BackgroundColor3 = accent
        blade.BorderSizePixel = 0
        blade.Parent = arm
        Instance.new("UICorner", blade).CornerRadius = UDim.new(1, 0)

        return { root = root, arm = arm, backArm = backArm, legL = legL, legR = legR, blade = blade }
    end

    local function shakeStage(intensity)
        task.spawn(function()
            for _ = 1, 3 do
                Stage.Position = UDim2.new(0.5, math.random(-intensity, intensity), 0.44, math.random(-intensity, intensity))
                task.wait(0.03)
            end
            Stage.Position = UDim2.new(0.5, 0, 0.44, 0)
        end)
    end

    local function spawnImpact(xPos, yPos, col1, col2, maxDiam, sparkCount)
        local ring = Instance.new("Frame")
        ring.Size = UDim2.new(0, 8, 0, 8)
        ring.Position = UDim2.new(0, xPos, 0, yPos)
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.Parent = Stage
        Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)

        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(255, 255, 255)
        st.Thickness = 2.4
        st.Parent = ring

        TweenService:Create(ring, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, maxDiam, 0, maxDiam)
        }):Play()
        TweenService:Create(st, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Transparency = 1,
            Color = col2
        }):Play()

        for s = 1, sparkCount do
            local sp = Instance.new("Frame")
            sp.Size = UDim2.new(0, 4, 0, 4)
            sp.Position = UDim2.new(0, xPos, 0, yPos)
            sp.AnchorPoint = Vector2.new(0.5, 0.5)
            sp.BackgroundColor3 = (s % 2 == 0) and col1 or col2
            sp.BorderSizePixel = 0
            sp.Parent = Stage
            Instance.new("UICorner", sp).CornerRadius = UDim.new(1, 0)

            local ang = math.rad((360 / sparkCount) * s + math.random(-15, 15))
            local dist = math.random(28, 62)
            TweenService:Create(sp, TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, xPos + math.cos(ang) * dist, 0, yPos + math.sin(ang) * dist),
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 1, 0, 1)
            }):Play()
            task.delay(0.38, function() if sp then sp:Destroy() end end)
        end
        task.delay(0.4, function() if ring then ring:Destroy() end end)
    end

    local cyan = Color3.fromRGB(56, 189, 248)
    local violet = Color3.fromRGB(168, 85, 247)
    local F1 = createFighter(85, cyan, 1)
    local F2 = createFighter(435, violet, -1)

    -- HUD de carregamento centralizado na parte inferior da tela cheia
    local HudHolder = Instance.new("Frame")
    HudHolder.Size = UDim2.new(0, 320, 0, 56)
    HudHolder.Position = UDim2.new(0.5, 0, 0.82, 0)
    HudHolder.AnchorPoint = Vector2.new(0.5, 0.5)
    HudHolder.BackgroundTransparency = 1
    HudHolder.Parent = Backdrop

    local BrandLbl = Instance.new("TextLabel")
    BrandLbl.Size = UDim2.new(0.6, 0, 0, 20)
    BrandLbl.BackgroundTransparency = 1
    BrandLbl.Text = "KINETIC STUDIO  •  FE"
    BrandLbl.TextColor3 = Color3.fromRGB(244, 244, 250)
    BrandLbl.TextSize = 13
    BrandLbl.Font = Enum.Font.GothamBold
    BrandLbl.TextXAlignment = Enum.TextXAlignment.Left
    BrandLbl.Parent = HudHolder

    local PctLbl = Instance.new("TextLabel")
    PctLbl.Size = UDim2.new(0.4, 0, 0, 20)
    PctLbl.Position = UDim2.new(0.6, 0, 0, 0)
    PctLbl.BackgroundTransparency = 1
    PctLbl.Text = "0%"
    PctLbl.TextColor3 = cyan
    PctLbl.TextSize = 12
    PctLbl.Font = Enum.Font.GothamBold
    PctLbl.TextXAlignment = Enum.TextXAlignment.Right
    PctLbl.Parent = HudHolder

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, 0, 0, 5)
    BarBg.Position = UDim2.new(0, 0, 0, 26)
    BarBg.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
    BarBg.BorderSizePixel = 0
    BarBg.Parent = HudHolder
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = violet
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg
    Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

    local BarGrad = Instance.new("UIGradient")
    BarGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, cyan),
        ColorSequenceKeypoint.new(1, violet)
    })
    BarGrad.Parent = BarFill

    local SubLbl = Instance.new("TextLabel")
    SubLbl.Size = UDim2.new(1, 0, 0, 18)
    SubLbl.Position = UDim2.new(0, 0, 0, 36)
    SubLbl.BackgroundTransparency = 1
    SubLbl.Text = "Preparando arena..."
    SubLbl.TextColor3 = Color3.fromRGB(130, 130, 155)
    SubLbl.TextSize = 11
    SubLbl.Font = Enum.Font.GothamMedium
    SubLbl.Parent = HudHolder

    -- Atualiza a porcentagem suavemente durante 3.1s
    local startClock = os.clock()
    local totalTime = 3.05
    local pctConn = RunService.RenderStepped:Connect(function()
        local alpha = math.clamp((os.clock() - startClock) / totalTime, 0, 1)
        BarFill.Size = UDim2.new(alpha, 0, 1, 0)
        PctLbl.Text = tostring(math.floor(alpha * 100)) .. "%"
    end)

    -- Coreografia protegida em pcall para NUNCA travar o fechamento
    pcall(function()
        -- 1. Postura de combate
        SubLbl.Text = "Carregando módulos FE..."
        TweenService:Create(F1.root, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Rotation = 15, Position = UDim2.new(0, 95, 0, 148) }):Play()
        TweenService:Create(F2.root, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Rotation = -15, Position = UDim2.new(0, 425, 0, 148) }):Play()
        TweenService:Create(F1.legL, TweenInfo.new(0.28), { Rotation = 32 }):Play()
        TweenService:Create(F2.legR, TweenInfo.new(0.28), { Rotation = -32 }):Play()
        task.wait(0.35)

        -- 2. Dash para o centro e troca de 3 golpes rápidos!
        SubLbl.Text = "Sincronizando R15 & R6..."
        TweenService:Create(F1.root, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 236, 0, 144), Rotation = 20
        }):Play()
        TweenService:Create(F2.root, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 284, 0, 144), Rotation = -20
        }):Play()
        task.wait(0.2)

        -- Golpe 1
        TweenService:Create(F1.arm, TweenInfo.new(0.11), { Rotation = -125 }):Play()
        TweenService:Create(F2.arm, TweenInfo.new(0.11), { Rotation = 125 }):Play()
        task.wait(0.11)
        spawnImpact(260, 132, cyan, violet, 52, 6)
        shakeStage(3)

        -- Golpe 2 (troca de ângulo)
        TweenService:Create(F1.arm, TweenInfo.new(0.12), { Rotation = 25 }):Play()
        TweenService:Create(F2.arm, TweenInfo.new(0.12), { Rotation = -25 }):Play()
        TweenService:Create(F1.backArm, TweenInfo.new(0.12), { Rotation = -95 }):Play()
        TweenService:Create(F2.backArm, TweenInfo.new(0.12), { Rotation = 95 }):Play()
        task.wait(0.13)
        spawnImpact(260, 140, violet, cyan, 48, 6)
        shakeStage(3)

        -- Golpe 3 (Chute + Esquiva)
        SubLbl.Text = "Carregando Editor de Camadas..."
        TweenService:Create(F1.root, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Position = UDim2.new(0, 224, 0, 136), Rotation = -24 }):Play()
        TweenService:Create(F1.legR, TweenInfo.new(0.16), { Rotation = -85 }):Play()
        TweenService:Create(F2.root, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Position = UDim2.new(0, 305, 0, 154), Rotation = 16 }):Play()
        TweenService:Create(F2.arm, TweenInfo.new(0.16), { Rotation = 110 }):Play()
        task.wait(0.22)
        spawnImpact(275, 138, cyan, violet, 62, 8)
        shakeStage(4)

        -- 3. Salto aéreo duplo + Colisão no ar!
        TweenService:Create(F1.legR, TweenInfo.new(0.15), { Rotation = -20 }):Play()
        TweenService:Create(F1.root, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 145, 0, 78), Rotation = -18
        }):Play()
        TweenService:Create(F2.root, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 375, 0, 78), Rotation = 18
        }):Play()
        TweenService:Create(F1.arm, TweenInfo.new(0.22), { Rotation = -30 }):Play()
        TweenService:Create(F2.arm, TweenInfo.new(0.22), { Rotation = 30 }):Play()
        task.wait(0.3)

        -- Investida aérea central!
        SubLbl.Text = "Finalizando..."
        TweenService:Create(F1.root, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Position = UDim2.new(0, 240, 0, 88), Rotation = 28
        }):Play()
        TweenService:Create(F2.root, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Position = UDim2.new(0, 280, 0, 88), Rotation = -28
        }):Play()
        TweenService:Create(F1.arm, TweenInfo.new(0.18), { Rotation = -125 }):Play()
        TweenService:Create(F2.arm, TweenInfo.new(0.18), { Rotation = 125 }):Play()
        task.wait(0.2)
        spawnImpact(260, 84, cyan, violet, 96, 12)
        shakeStage(6)
        task.wait(0.16)

        -- 4. Cross-Slash Final (um atravessa o outro em velocidade máxima!)
        local SlashLine = Instance.new("Frame")
        SlashLine.Size = UDim2.new(0, 40, 0, 2)
        SlashLine.Position = UDim2.new(0, 260, 0, 122)
        SlashLine.AnchorPoint = Vector2.new(0.5, 0.5)
        SlashLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        SlashLine.BorderSizePixel = 0
        SlashLine.Parent = Stage
        TweenService:Create(SlashLine, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 440, 0, 1),
            BackgroundTransparency = 1
        }):Play()

        TweenService:Create(F1.root, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 405, 0, 146), Rotation = 10
        }):Play()
        TweenService:Create(F2.root, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 115, 0, 146), Rotation = -10
        }):Play()
        TweenService:Create(F1.arm, TweenInfo.new(0.25), { Rotation = 55 }):Play()
        TweenService:Create(F2.arm, TweenInfo.new(0.25), { Rotation = -55 }):Play()
        task.wait(0.55)
    end)

    -- Garantia absoluta de atingir 100% e sair do loading!
    if pctConn then pctConn:Disconnect() end
    BarFill.Size = UDim2.new(1, 0, 1, 0)
    PctLbl.Text = "100%"
    SubLbl.Text = "Pronto!"
    task.wait(0.25)

    pcall(function()
        TweenService:Create(Backdrop, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(StageScale, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Scale = StageScale.Scale * 1.1 }):Play()
        task.wait(0.26)
    end)
    LoadGui:Destroy()
end

-- ==========================================
-- 2. DADOS DAS ANIMAÇÕES PRONTAS & BIBLIOTECA
-- ==========================================
local ReadyR15 = {
    {
        name = "Bend", desc = "Curvado natural • R15",
        layers = {
            { enabled = true, id = "696096087", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Bang", desc = "Movimento contínuo • R15",
        layers = {
            { enabled = true, id = "5918726674", weight = 1.0, speed = 1.8, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Missionária", desc = "Estrela aberta • Mix FE",
        layers = {
            { enabled = true, id = "4686925579", weight = 1.0, speed = 0.0, startTime = 0.90, endTime = 0, priority = "Action4" },
            { enabled = true, id = "507767968",  weight = 0.6, speed = 1.0, startTime = 0.00, endTime = 0, priority = "Action3" }
        }
    },
    {
        name = "Cachorro", desc = "Apoio no chão • R15",
        layers = {
            { enabled = true, id = "5104344710", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Jerk Motion", desc = "Loop recortado • R15",
        layers = {
            { enabled = true, id = "698251653", weight = 1.0, speed = 0.75, startTime = 0.55, endTime = 0.72, priority = "Action4" }
        }
    },
    {
        name = "Agachado", desc = "Pose encolhida • R15",
        layers = {
            { enabled = true, id = "4940563117", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Flutuar", desc = "Gravidade zero • R15",
        layers = {
            { enabled = true, id = "891617961", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Deitado", desc = "Sleep congelado • R15",
        layers = {
            { enabled = true, id = "4686925579", weight = 1.0, speed = 0.0, startTime = 0.95, endTime = 0, priority = "Action4" }
        }
    }
}

local ReadyR6 = {
    {
        name = "Bend", desc = "Inclinado limpo • R6",
        layers = {
            { enabled = true, id = "182724289", weight = 1.0, speed = 0.0, startTime = 0.45, endTime = 0, priority = "Action4" },
            { enabled = true, id = "180436148", weight = 0.25, speed = 1.0, startTime = 0.0, endTime = 0, priority = "Action3" }
        }
    },
    {
        name = "Bang", desc = "Clássica contínua • R6",
        layers = {
            { enabled = true, id = "148840371", weight = 1.0, speed = 2.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Missionária", desc = "Estrela aberta • Mix R6",
        layers = {
            { enabled = true, id = "181525546", weight = 1.0, speed = 0.0, startTime = 0.80, endTime = 0, priority = "Action4" },
            { enabled = true, id = "180436148", weight = 0.65, speed = 1.0, startTime = 0.0, endTime = 0, priority = "Action3" }
        }
    },
    {
        name = "Cachorro", desc = "De quatro no chão • R6",
        layers = {
            { enabled = true, id = "282574440", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Jerk Motion", desc = "Loop recortado • R6",
        layers = {
            { enabled = true, id = "72042024", weight = 1.0, speed = 0.7, startTime = 0.55, endTime = 0.72, priority = "Action4" }
        }
    },
    {
        name = "Agachado", desc = "Crouch clássico • R6",
        layers = {
            { enabled = true, id = "182724289", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Flutuar", desc = "Levitação • R6",
        layers = {
            { enabled = true, id = "313762630", weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }
    },
    {
        name = "Deitado", desc = "Faint no chão • R6",
        layers = {
            { enabled = true, id = "181526230", weight = 1.0, speed = 0.0, startTime = 0.85, endTime = 0, priority = "Action4" }
        }
    }
}

local LibraryAnims = {
    { name = "Sleep (Deitar)",        rig = "R15", id = 4686925579, cat = "Pose" },
    { name = "Fall (Abrir Pernas)",   rig = "R15", id = 507767968,  cat = "Mistura" },
    { name = "Swim (Nadar Aberto)",   rig = "R15", id = 507784897,  cat = "Mistura" },
    { name = "Hero Landing",          rig = "R15", id = 5104344710, cat = "Pose" },
    { name = "Cower (Encolhido)",     rig = "R15", id = 4940563117, cat = "Pose" },
    { name = "Sit (Sentado)",         rig = "R15", id = 507768133,  cat = "Pose" },
    { name = "Climb (Escalar)",       rig = "R15", id = 507765644,  cat = "Movimento" },
    { name = "Astronaut Float",       rig = "R15", id = 891617961,  cat = "Mistura" },
    { name = "Bend / Bow",            rig = "R15", id = 696096087,  cat = "Pose" },
    { name = "Dolphin (Bang)",        rig = "R15", id = 5918726674, cat = "Movimento" },
    { name = "Swing (Base Jerk)",     rig = "R15", id = 698251653,  cat = "Movimento" },
    { name = "Wave (Acenar)",         rig = "R15", id = 507770239,  cat = "Emote" },
    { name = "Point (Apontar)",       rig = "R15", id = 507770453,  cat = "Emote" },
    { name = "Dance 1",               rig = "R15", id = 507771019,  cat = "Dança" },
    { name = "Dance 2",               rig = "R15", id = 507776043,  cat = "Dança" },
    { name = "Dance 3",               rig = "R15", id = 507777268,  cat = "Dança" },
    { name = "Floor Crawl (4 Apoios)",rig = "R6",  id = 282574440,  cat = "Pose" },
    { name = "Floor Faint (Deitar)",  rig = "R6",  id = 181525546,  cat = "Pose" },
    { name = "Faint (Desmaiar)",      rig = "R6",  id = 181526230,  cat = "Pose" },
    { name = "Crouch (Agachar)",      rig = "R6",  id = 182724289,  cat = "Pose" },
    { name = "Float Sit",             rig = "R6",  id = 179224234,  cat = "Pose" },
    { name = "Levitate",              rig = "R6",  id = 313762630,  cat = "Pose" },
    { name = "Fall R6 (Abrir)",       rig = "R6",  id = 180436148,  cat = "Mistura" },
    { name = "Climb R6",              rig = "R6",  id = 180436334,  cat = "Movimento" },
    { name = "Bang R6",               rig = "R6",  id = 148840371,  cat = "Movimento" },
    { name = "RapidSlash (Base Jerk)",rig = "R6",  id = 72042024,   cat = "Movimento" },
    { name = "Dance 1 R6",            rig = "R6",  id = 182435998,  cat = "Dança" },
    { name = "Dance 2 R6",            rig = "R6",  id = 182491037,  cat = "Dança" },
}

local EditorLayers = {
    { enabled = true,  id = "4686925579", weight = 1.0, speed = 0.0, startTime = 0.90, endTime = 0.0, priority = "Action4" },
    { enabled = true,  id = "507767968",  weight = 0.6, speed = 1.0, startTime = 0.00, endTime = 0.0, priority = "Action3" },
    { enabled = false, id = "",           weight = 1.0, speed = 1.0, startTime = 0.00, endTime = 0.0, priority = "Action2" },
}
local selectedLayerIdx = 1
local SavedPresets = {}

local function cloneLayers(src)
    local out = {}
    for i = 1, 3 do
        local l = src[i] or {}
        out[i] = {
            enabled = (l.enabled == true),
            id = tostring(l.id or ""),
            weight = tonumber(l.weight) or 1.0,
            speed = tonumber(l.speed) or 1.0,
            startTime = tonumber(l.startTime) or 0.0,
            endTime = tonumber(l.endTime) or 0.0,
            priority = tostring(l.priority or "Action4"),
        }
    end
    return out
end

local function SaveToDisk()
    pcall(function()
        if type(writefile) == "function" then
            writefile(SAVE_FILE, HttpService:JSONEncode(SavedPresets))
        end
    end)
end

local function LoadFromDisk()
    local loaded = false
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_FILE) then
            local dec = HttpService:JSONDecode(readfile(SAVE_FILE))
            if type(dec) == "table" and #dec > 0 then
                SavedPresets = dec
                loaded = true
            end
        end
    end)
    if not loaded then
        SavedPresets = {
            { name = "Estrela Aberta (R15)", rig = "R15", layers = cloneLayers(ReadyR15[3].layers) },
            { name = "Estrela Aberta (R6)",  rig = "R6",  layers = cloneLayers(ReadyR6[3].layers) }
        }
        SaveToDisk()
    end
end
LoadFromDisk()

-- ==========================================
-- 3. MOTOR DE REPRODUÇÃO FE
-- ==========================================
local activeTracks = {}
local engineConn = nil
local isPlaying = false
local globalSpeedMult = 1
local StatusLabel = nil
local clearReadyActiveVisual = nil

local function setStatus(msg, col)
    if StatusLabel then
        StatusLabel.Text = msg
        StatusLabel.TextColor3 = col or Color3.fromRGB(165, 235, 185)
    end
end

local function StopEngine()
    isPlaying = false
    if engineConn then engineConn:Disconnect(); engineConn = nil end
    for _, item in ipairs(activeTracks) do
        if item.track then pcall(function() item.track:Stop(0.08) end) end
    end
    activeTracks = {}
    if clearReadyActiveVisual then clearReadyActiveVisual() end
end

local function PlayLayers(layersTable, labelName, expectedRig, useSpeedMult)
    StopEngine()

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then
        setStatus("Personagem não encontrado.", Color3.fromRGB(248, 113, 113))
        return false
    end

    local actualRig = (hum.RigType == Enum.HumanoidRigType.R15) and "R15" or "R6"
    if expectedRig and expectedRig ~= actualRig then
        setStatus("Avatar atual é " .. actualRig .. " — selecione a aba " .. actualRig .. ".", Color3.fromRGB(251, 191, 36))
        return false
    end

    local animator = hum:FindFirstChildOfClass("Animator")
    local loaded = 0

    for i = 1, 3 do
        local cfg = layersTable[i]
        if cfg and cfg.enabled and cfg.id ~= "" then
            local cleanId = string.match(tostring(cfg.id), "%d+")
            if cleanId then
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://" .. cleanId
                local ok, tr = pcall(function()
                    return animator and animator:LoadAnimation(anim) or hum:LoadAnimation(anim)
                end)
                if ok and tr then
                    local spd = cfg.speed * (useSpeedMult and globalSpeedMult or 1)
                    pcall(function()
                        tr.Priority = Enum.AnimationPriority[cfg.priority] or Enum.AnimationPriority.Action4
                        tr.Looped = (cfg.endTime <= cfg.startTime) and (spd ~= 0)
                        tr:Play(0.08, cfg.weight, spd)
                        if cfg.startTime > 0 then tr.TimePosition = cfg.startTime end
                    end)
                    table.insert(activeTracks, { track = tr, cfg = cfg, useMult = useSpeedMult })
                    loaded += 1
                end
            end
        end
    end

    if loaded == 0 then
        setStatus("Nenhuma camada válida ativa.", Color3.fromRGB(251, 191, 36))
        return false
    end

    isPlaying = true
    setStatus("Rodando FE • " .. (labelName or "Custom"), Color3.fromRGB(134, 239, 172))

    engineConn = RunService.Heartbeat:Connect(function()
        if not isPlaying or not hum or hum.Health <= 0 then
            StopEngine()
            return
        end
        for _, item in ipairs(activeTracks) do
            local tr, c = item.track, item.cfg
            local spd = c.speed * (item.useMult and globalSpeedMult or 1)
            pcall(function()
                tr:AdjustWeight(c.weight, 0)
                tr:AdjustSpeed(spd)
                if c.speed == 0 then
                    if not tr.IsPlaying then tr:Play(0, c.weight, 0) end
                    local targetT = c.startTime
                    if tr.Length > 0 then
                        targetT = math.clamp(targetT, 0, math.max(0, tr.Length - 0.02))
                    end
                    tr.TimePosition = targetT
                else
                    if not tr.IsPlaying then
                        tr:Play(0.05, c.weight, spd)
                        if c.startTime > 0 then tr.TimePosition = c.startTime end
                    elseif c.endTime > c.startTime then
                        if spd > 0 and (tr.TimePosition >= c.endTime or tr.TimePosition < c.startTime) then
                            tr.TimePosition = c.startTime
                        elseif spd < 0 and (tr.TimePosition <= c.startTime or tr.TimePosition > c.endTime) then
                            tr.TimePosition = c.endTime
                        end
                    end
                end
            end)
        end
    end)
    return true
end

-- ==========================================
-- 4. INTERFACE MINIMALISTA (ADAPTADA P/ CELULAR)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KineticFEStudio"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 470, 0, 345)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(9, 9, 12)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(36, 36, 48)
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

local UIScale = Instance.new("UIScale")
UIScale.Parent = MainFrame

local isFullscreen = false
local savedWindowPos = MainFrame.Position

local function updateResponsiveScale()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(850, 400)
    local baseScale = math.clamp(math.min((vp.X * 0.94) / 470, (vp.Y * 0.92) / 345), 0.65, 1.25)
    UIScale.Scale = baseScale
    if isFullscreen then
        MainFrame.Size = UDim2.new(0, vp.X / baseScale, 0, vp.Y / baseScale)
        MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    end
end
updateResponsiveScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
end

-- Bolha Minimalista Flutuante
local BubbleBtn = Instance.new("TextButton")
BubbleBtn.Size = UDim2.new(0, 52, 0, 52)
BubbleBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
BubbleBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
BubbleBtn.Text = "FE"
BubbleBtn.TextColor3 = Color3.fromRGB(244, 244, 248)
BubbleBtn.TextSize = 13
BubbleBtn.Font = Enum.Font.GothamBold
BubbleBtn.Visible = false
BubbleBtn.Parent = ScreenGui
Instance.new("UICorner", BubbleBtn).CornerRadius = UDim.new(1, 0)

local BubbleStroke = Instance.new("UIStroke")
BubbleStroke.Color = Color3.fromRGB(139, 92, 246)
BubbleStroke.Thickness = 1.6
BubbleStroke.Parent = BubbleBtn

local function makeDraggable(dragObj, targetObj, onTap, allowDragFn)
    local dragging, dragStart, startPos = false, nil, nil
    dragObj.InputBegan:Connect(function(input)
        if allowDragFn and not allowDragFn() then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetObj.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            targetObj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if onTap and (input.Position - dragStart).Magnitude < 10 then
                onTap()
            end
        end
    end)
end

-- Header Minimalista
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
makeDraggable(TopBar, MainFrame, nil, function() return not isFullscreen end)

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
TopDivider.BorderSizePixel = 0
TopDivider.Parent = TopBar

local AccentDot = Instance.new("Frame")
AccentDot.Size = UDim2.new(0, 7, 0, 7)
AccentDot.Position = UDim2.new(0, 14, 0.5, -3)
AccentDot.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
AccentDot.BorderSizePixel = 0
AccentDot.Parent = TopBar
Instance.new("UICorner", AccentDot).CornerRadius = UDim.new(1, 0)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0.45, 0, 1, 0)
TitleLbl.Position = UDim2.new(0, 28, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "KINETIC STUDIO"
TitleLbl.TextColor3 = Color3.fromRGB(244, 244, 248)
TitleLbl.TextSize = 12
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = TopBar

local RigPill = Instance.new("TextLabel")
RigPill.Size = UDim2.new(0, 42, 0, 20)
RigPill.Position = UDim2.new(1, -148, 0.5, -10)
RigPill.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
RigPill.Text = "R15"
RigPill.TextColor3 = Color3.fromRGB(167, 139, 250)
RigPill.TextSize = 10
RigPill.Font = Enum.Font.GothamBold
RigPill.Parent = TopBar
Instance.new("UICorner", RigPill).CornerRadius = UDim.new(1, 0)

local function refreshRigPill()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local isR15 = (hum.RigType == Enum.HumanoidRigType.R15)
        RigPill.Text = isR15 and "R15" or "R6"
        RigPill.TextColor3 = isR15 and Color3.fromRGB(167, 139, 250) or Color3.fromRGB(56, 189, 248)
    end
end
refreshRigPill()

-- Botão Tela Cheia (⛶)
local FullBtn = Instance.new("TextButton")
FullBtn.Size = UDim2.new(0, 26, 0, 26)
FullBtn.Position = UDim2.new(1, -100, 0.5, -13)
FullBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
FullBtn.Text = "⛶"
FullBtn.TextColor3 = Color3.fromRGB(190, 190, 215)
FullBtn.TextSize = 13
FullBtn.Font = Enum.Font.GothamBold
FullBtn.Parent = TopBar
Instance.new("UICorner", FullBtn).CornerRadius = UDim.new(0, 7)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -68, 0.5, -13)
MinBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(190, 190, 210)
MinBtn.TextSize = 12
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(28, 20, 24)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
CloseBtn.TextSize = 11
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

FullBtn.MouseButton1Click:Connect(function()
    isFullscreen = not isFullscreen
    if isFullscreen then
        savedWindowPos = MainFrame.Position
        MainCorner.CornerRadius = UDim.new(0, 0)
        MainStroke.Thickness = 0
        FullBtn.TextColor3 = Color3.fromRGB(139, 92, 246)
        updateResponsiveScale()
    else
        MainCorner.CornerRadius = UDim.new(0, 14)
        MainStroke.Thickness = 1.2
        FullBtn.TextColor3 = Color3.fromRGB(190, 190, 215)
        MainFrame.Size = UDim2.new(0, 470, 0, 345)
        MainFrame.Position = savedWindowPos
    end
end)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    BubbleBtn.Visible = true
end)

makeDraggable(BubbleBtn, BubbleBtn, function()
    BubbleBtn.Visible = false
    MainFrame.Visible = true
end, nil)

-- Barra de Navegação Minimalista (4 Abas)
local NavBar = Instance.new("Frame")
NavBar.Size = UDim2.new(1, -24, 0, 32)
NavBar.Position = UDim2.new(0, 12, 0, 48)
NavBar.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
NavBar.BorderSizePixel = 0
NavBar.Parent = MainFrame
Instance.new("UICorner", NavBar).CornerRadius = UDim.new(0, 8)

local NavStroke = Instance.new("UIStroke")
NavStroke.Color = Color3.fromRGB(30, 30, 42)
NavStroke.Thickness = 1
NavStroke.Parent = NavBar

StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 16)
StatusLabel.Position = UDim2.new(0, 12, 0, 84)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Pronto • Selecione uma pose ou crie no Editor."
StatusLabel.TextColor3 = Color3.fromRGB(126, 126, 150)
StatusLabel.TextSize = 10
StatusLabel.Font = Enum.Font.GothamMedium
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, -24, 1, -112)
PagesHolder.Position = UDim2.new(0, 12, 0, 103)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = MainFrame

local tabPages, tabBtns = {}, {}

local function switchTab(key)
    for k, page in pairs(tabPages) do
        local active = (k == key)
        page.Visible = active
        TweenService:Create(tabBtns[k], TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(32, 26, 48) or Color3.fromRGB(15, 15, 20),
            TextColor3 = active and Color3.fromRGB(244, 244, 248) or Color3.fromRGB(126, 126, 150)
        }):Play()
    end
end

local tabDefs = {
    { key = "Ready",   label = "Prontas" },
    { key = "Editor",  label = "Editor" },
    { key = "Library", label = "Biblioteca" },
    { key = "Saved",   label = "Salvas" }
}

for i, info in ipairs(tabDefs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.25, -4, 1, -4)
    b.Position = UDim2.new((i - 1) * 0.25, 2, 0, 2)
    b.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    b.Text = info.label
    b.TextColor3 = Color3.fromRGB(126, 126, 150)
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.Parent = NavBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local p = Instance.new("Frame")
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.Visible = false
    p.Parent = PagesHolder

    tabBtns[info.key] = b
    tabPages[info.key] = p
    b.MouseButton1Click:Connect(function() switchTab(info.key) end)
end

-- ==========================================
-- 5. ABA 1: ANIMAÇÕES PRONTAS (R15 & R6)
-- ==========================================
do
    local ReadyPage = tabPages["Ready"]
    local activeReadyBtn, activeReadyStroke, activeReadyDot = nil, nil, nil

    clearReadyActiveVisual = function()
        if activeReadyBtn then
            TweenService:Create(activeReadyBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(18, 18, 25) }):Play()
        end
        if activeReadyStroke then activeReadyStroke.Color = Color3.fromRGB(34, 34, 48) end
        if activeReadyDot then activeReadyDot.BackgroundColor3 = Color3.fromRGB(52, 52, 72) end
        activeReadyBtn, activeReadyStroke, activeReadyDot = nil, nil, nil
    end

    local TopControls = Instance.new("Frame")
    TopControls.Size = UDim2.new(1, 0, 0, 30)
    TopControls.BackgroundTransparency = 1
    TopControls.Parent = ReadyPage

    local RigSwitch = Instance.new("Frame")
    RigSwitch.Size = UDim2.new(0, 96, 1, 0)
    RigSwitch.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
    RigSwitch.Parent = TopControls
    Instance.new("UICorner", RigSwitch).CornerRadius = UDim.new(0, 7)

    local RigSwitchStroke = Instance.new("UIStroke")
    RigSwitchStroke.Color = Color3.fromRGB(34, 34, 48)
    RigSwitchStroke.Thickness = 1
    RigSwitchStroke.Parent = RigSwitch

    local BtnR15 = Instance.new("TextButton")
    BtnR15.Size = UDim2.new(0.5, -2, 1, -4)
    BtnR15.Position = UDim2.new(0, 2, 0, 2)
    BtnR15.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
    BtnR15.Text = "R15"
    BtnR15.TextColor3 = Color3.fromRGB(255, 255, 255)
    BtnR15.TextSize = 11
    BtnR15.Font = Enum.Font.GothamBold
    BtnR15.Parent = RigSwitch
    Instance.new("UICorner", BtnR15).CornerRadius = UDim.new(0, 5)

    local BtnR6 = Instance.new("TextButton")
    BtnR6.Size = UDim2.new(0.5, -2, 1, -4)
    BtnR6.Position = UDim2.new(0.5, 0, 0, 2)
    BtnR6.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
    BtnR6.Text = "R6"
    BtnR6.TextColor3 = Color3.fromRGB(130, 130, 155)
    BtnR6.TextSize = 11
    BtnR6.Font = Enum.Font.GothamBold
    BtnR6.Parent = RigSwitch
    Instance.new("UICorner", BtnR6).CornerRadius = UDim.new(0, 5)

    local SearchReady = Instance.new("TextBox")
    SearchReady.Size = UDim2.new(1, -228, 1, 0)
    SearchReady.Position = UDim2.new(0, 102, 0, 0)
    SearchReady.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
    SearchReady.PlaceholderText = "Buscar..."
    SearchReady.PlaceholderColor3 = Color3.fromRGB(100, 100, 125)
    SearchReady.Text = ""
    SearchReady.TextColor3 = Color3.fromRGB(240, 240, 250)
    SearchReady.TextSize = 11
    SearchReady.Font = Enum.Font.GothamMedium
    SearchReady.ClearTextOnFocus = false
    SearchReady.Parent = TopControls
    Instance.new("UICorner", SearchReady).CornerRadius = UDim.new(0, 7)

    local speeds = {1, 2, 0.5}
    local SpeedPill = Instance.new("TextButton")
    SpeedPill.Size = UDim2.new(0, 48, 1, 0)
    SpeedPill.Position = UDim2.new(1, -120, 0, 0)
    SpeedPill.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
    SpeedPill.Text = "1x"
    SpeedPill.TextColor3 = Color3.fromRGB(200, 200, 225)
    SpeedPill.TextSize = 11
    SpeedPill.Font = Enum.Font.GothamBold
    SpeedPill.Parent = TopControls
    Instance.new("UICorner", SpeedPill).CornerRadius = UDim.new(0, 7)

    SpeedPill.MouseButton1Click:Connect(function()
        local idx = table.find(speeds, globalSpeedMult) or 1
        globalSpeedMult = speeds[(idx % #speeds) + 1]
        SpeedPill.Text = tostring(globalSpeedMult) .. "x"
    end)

    local StopReadyBtn = Instance.new("TextButton")
    StopReadyBtn.Size = UDim2.new(0, 66, 1, 0)
    StopReadyBtn.Position = UDim2.new(1, -66, 0, 0)
    StopReadyBtn.BackgroundColor3 = Color3.fromRGB(36, 20, 26)
    StopReadyBtn.Text = "■ Parar"
    StopReadyBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
    StopReadyBtn.TextSize = 11
    StopReadyBtn.Font = Enum.Font.GothamBold
    StopReadyBtn.Parent = TopControls
    Instance.new("UICorner", StopReadyBtn).CornerRadius = UDim.new(0, 7)

    StopReadyBtn.MouseButton1Click:Connect(function()
        StopEngine()
        setStatus("Animação parada.", Color3.fromRGB(251, 191, 36))
    end)

    local ReadyScroll = Instance.new("ScrollingFrame")
    ReadyScroll.Size = UDim2.new(1, 0, 1, -38)
    ReadyScroll.Position = UDim2.new(0, 0, 0, 38)
    ReadyScroll.BackgroundTransparency = 1
    ReadyScroll.BorderSizePixel = 0
    ReadyScroll.ScrollBarThickness = 3
    ReadyScroll.ScrollBarImageColor3 = Color3.fromRGB(80, 60, 140)
    ReadyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    ReadyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ReadyScroll.Parent = ReadyPage

    local ReadyGrid = Instance.new("UIGridLayout")
    ReadyGrid.CellSize = UDim2.new(0.5, -5, 0, 48)
    ReadyGrid.CellPadding = UDim2.new(0, 8, 0, 8)
    ReadyGrid.Parent = ReadyScroll

    local readyCards = {}

    local function buildReadyGrid(rigMode)
        clearReadyActiveVisual()
        for _, c in ipairs(ReadyScroll:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        readyCards = {}

        local isR15 = (rigMode == "R15")
        BtnR15.BackgroundColor3 = isR15 and Color3.fromRGB(139, 92, 246) or Color3.fromRGB(18, 18, 25)
        BtnR15.TextColor3 = isR15 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(130, 130, 155)
        BtnR6.BackgroundColor3 = (not isR15) and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(18, 18, 25)
        BtnR6.TextColor3 = (not isR15) and Color3.fromRGB(10, 15, 22) or Color3.fromRGB(130, 130, 155)

        local list = isR15 and ReadyR15 or ReadyR6
        for _, preset in ipairs(list) do
            local card = Instance.new("TextButton")
            card.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
            card.Text = ""
            card.AutoButtonColor = false
            card.Parent = ReadyScroll
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

            local st = Instance.new("UIStroke")
            st.Color = Color3.fromRGB(34, 34, 48)
            st.Thickness = 1
            st.Parent = card

            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 7, 0, 7)
            dot.Position = UDim2.new(1, -18, 0.5, -3)
            dot.BackgroundColor3 = Color3.fromRGB(52, 52, 72)
            dot.BorderSizePixel = 0
            dot.Parent = card
            Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -28, 0, 18)
            t.Position = UDim2.new(0, 10, 0, 7)
            t.BackgroundTransparency = 1
            t.Text = preset.name
            t.TextColor3 = Color3.fromRGB(244, 244, 248)
            t.TextSize = 12
            t.Font = Enum.Font.GothamBold
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = card

            local d = Instance.new("TextLabel")
            d.Size = UDim2.new(1, -28, 0, 14)
            d.Position = UDim2.new(0, 10, 0, 26)
            d.BackgroundTransparency = 1
            d.Text = preset.desc
            d.TextColor3 = Color3.fromRGB(115, 115, 138)
            d.TextSize = 10
            d.Font = Enum.Font.Gotham
            d.TextXAlignment = Enum.TextXAlignment.Left
            d.Parent = card

            card.MouseButton1Click:Connect(function()
                if activeReadyBtn == card then
                    StopEngine()
                    setStatus("Pausado.", Color3.fromRGB(251, 191, 36))
                    return
                end
                local ok = PlayLayers(preset.layers, preset.name .. " (" .. rigMode .. ")", rigMode, true)
                if ok then
                    activeReadyBtn, activeReadyStroke, activeReadyDot = card, st, dot
                    TweenService:Create(card, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(30, 24, 48) }):Play()
                    st.Color = isR15 and Color3.fromRGB(139, 92, 246) or Color3.fromRGB(56, 189, 248)
                    dot.BackgroundColor3 = st.Color
                end
            end)

            table.insert(readyCards, { frame = card, name = string.lower(preset.name) })
        end
    end

    BtnR15.MouseButton1Click:Connect(function() buildReadyGrid("R15") end)
    BtnR6.MouseButton1Click:Connect(function() buildReadyGrid("R6") end)

    SearchReady:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(SearchReady.Text)
        for _, item in ipairs(readyCards) do
            item.frame.Visible = (q == "" or string.find(item.name, q, 1, true) ~= nil)
        end
    end)

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local startRig = (hum and hum.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
    buildReadyGrid(startRig)
end

-- ==========================================
-- 6. ABA 2: EDITOR DE ANIMAÇÃO (3 CAMADAS)
-- ==========================================
local refreshEditorUI, refreshSavedList

do
    local EditorPage = tabPages["Editor"]

    local LayerTabs = Instance.new("Frame")
    LayerTabs.Size = UDim2.new(1, 0, 0, 28)
    LayerTabs.BackgroundTransparency = 1
    LayerTabs.Parent = EditorPage

    local layerSelBtns = {}
    for i = 1, 3 do
        local lb = Instance.new("TextButton")
        lb.Size = UDim2.new(1/3, -4, 1, 0)
        lb.Position = UDim2.new((i - 1)/3, 2, 0, 0)
        lb.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
        lb.Text = "Camada " .. i
        lb.TextColor3 = Color3.fromRGB(220, 220, 240)
        lb.TextSize = 11
        lb.Font = Enum.Font.GothamBold
        lb.Parent = LayerTabs
        Instance.new("UICorner", lb).CornerRadius = UDim.new(0, 7)

        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(34, 34, 48)
        st.Thickness = 1
        st.Parent = lb

        layerSelBtns[i] = { btn = lb, stroke = st }
        lb.MouseButton1Click:Connect(function()
            selectedLayerIdx = i
            refreshEditorUI()
        end)
    end

    local ControlsScroll = Instance.new("ScrollingFrame")
    ControlsScroll.Size = UDim2.new(1, 0, 1, -104)
    ControlsScroll.Position = UDim2.new(0, 0, 0, 32)
    ControlsScroll.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
    ControlsScroll.BorderSizePixel = 0
    ControlsScroll.ScrollBarThickness = 3
    ControlsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    ControlsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ControlsScroll.Parent = EditorPage
    Instance.new("UICorner", ControlsScroll).CornerRadius = UDim.new(0, 9)

    local ListLayout = Instance.new("UIListLayout")
    ListLayout.Padding = UDim.new(0, 6)
    ListLayout.Parent = ControlsScroll

    local Pad = Instance.new("UIPadding")
    Pad.PaddingTop, Pad.PaddingBottom = UDim.new(0, 7), UDim.new(0, 7)
    Pad.PaddingLeft, Pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
    Pad.Parent = ControlsScroll

    local RowToggle = Instance.new("Frame")
    RowToggle.Size = UDim2.new(1, 0, 0, 28)
    RowToggle.BackgroundTransparency = 1
    RowToggle.Parent = ControlsScroll

    local EnableBtn = Instance.new("TextButton")
    EnableBtn.Size = UDim2.new(0.49, 0, 1, 0)
    EnableBtn.BackgroundColor3 = Color3.fromRGB(22, 60, 42)
    EnableBtn.Text = "Camada: ON"
    EnableBtn.TextColor3 = Color3.fromRGB(134, 239, 172)
    EnableBtn.TextSize = 11
    EnableBtn.Font = Enum.Font.GothamBold
    EnableBtn.Parent = RowToggle
    Instance.new("UICorner", EnableBtn).CornerRadius = UDim.new(0, 6)

    local PriorityBtn = Instance.new("TextButton")
    PriorityBtn.Size = UDim2.new(0.49, 0, 1, 0)
    PriorityBtn.Position = UDim2.new(0.51, 0, 0, 0)
    PriorityBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
    PriorityBtn.Text = "Prioridade: Action4"
    PriorityBtn.TextColor3 = Color3.fromRGB(210, 210, 235)
    PriorityBtn.TextSize = 11
    PriorityBtn.Font = Enum.Font.GothamBold
    PriorityBtn.Parent = RowToggle
    Instance.new("UICorner", PriorityBtn).CornerRadius = UDim.new(0, 6)

    local RowID = Instance.new("Frame")
    RowID.Size = UDim2.new(1, 0, 0, 30)
    RowID.BackgroundTransparency = 1
    RowID.Parent = ControlsScroll

    local IdBox = Instance.new("TextBox")
    IdBox.Size = UDim2.new(0.65, 0, 1, 0)
    IdBox.BackgroundColor3 = Color3.fromRGB(22, 22, 31)
    IdBox.PlaceholderText = "ID da animação..."
    IdBox.PlaceholderColor3 = Color3.fromRGB(105, 105, 130)
    IdBox.Text = ""
    IdBox.TextColor3 = Color3.fromRGB(245, 245, 255)
    IdBox.TextSize = 11
    IdBox.Font = Enum.Font.GothamMedium
    IdBox.ClearTextOnFocus = false
    IdBox.Parent = RowID
    Instance.new("UICorner", IdBox).CornerRadius = UDim.new(0, 6)

    local PickLibBtn = Instance.new("TextButton")
    PickLibBtn.Size = UDim2.new(0.33, 0, 1, 0)
    PickLibBtn.Position = UDim2.new(0.67, 0, 0, 0)
    PickLibBtn.BackgroundColor3 = Color3.fromRGB(125, 70, 235)
    PickLibBtn.Text = "Biblioteca"
    PickLibBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    PickLibBtn.TextSize = 11
    PickLibBtn.Font = Enum.Font.GothamBold
    PickLibBtn.Parent = RowID
    Instance.new("UICorner", PickLibBtn).CornerRadius = UDim.new(0, 6)

    PickLibBtn.MouseButton1Click:Connect(function()
        switchTab("Library")
        setStatus("Escolha um ID para enviar à Camada " .. selectedLayerIdx, Color3.fromRGB(165, 220, 255))
    end)

    local function createStepper(label, step, minVal, maxVal, fmt, onChange, extraText, onExtra)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 28)
        row.BackgroundTransparency = 1
        row.Parent = ControlsScroll

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.36, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = Color3.fromRGB(185, 185, 205)
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local minus = Instance.new("TextButton")
        minus.Size = UDim2.new(0, 32, 1, 0)
        minus.Position = UDim2.new(0.38, 0, 0, 0)
        minus.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
        minus.Text = "-"
        minus.TextColor3 = Color3.fromRGB(240, 240, 250)
        minus.TextSize = 14
        minus.Font = Enum.Font.GothamBold
        minus.Parent = row
        Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6)

        local valBox = Instance.new("TextBox")
        valBox.Size = UDim2.new(0, 58, 1, 0)
        valBox.Position = UDim2.new(0.38, 36, 0, 0)
        valBox.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
        valBox.Text = "0"
        valBox.TextColor3 = Color3.fromRGB(245, 245, 255)
        valBox.TextSize = 11
        valBox.Font = Enum.Font.GothamBold
        valBox.ClearTextOnFocus = false
        valBox.Parent = row
        Instance.new("UICorner", valBox).CornerRadius = UDim.new(0, 6)

        local plus = Instance.new("TextButton")
        plus.Size = UDim2.new(0, 32, 1, 0)
        plus.Position = UDim2.new(0.38, 98, 0, 0)
        plus.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
        plus.Text = "+"
        plus.TextColor3 = Color3.fromRGB(240, 240, 250)
        plus.TextSize = 14
        plus.Font = Enum.Font.GothamBold
        plus.Parent = row
        Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6)

        if extraText then
            local ex = Instance.new("TextButton")
            ex.Size = UDim2.new(0, 62, 1, 0)
            ex.Position = UDim2.new(1, -62, 0, 0)
            ex.BackgroundColor3 = Color3.fromRGB(38, 30, 60)
            ex.Text = extraText
            ex.TextColor3 = Color3.fromRGB(215, 195, 255)
            ex.TextSize = 10
            ex.Font = Enum.Font.GothamBold
            ex.Parent = row
            Instance.new("UICorner", ex).CornerRadius = UDim.new(0, 6)
            ex.MouseButton1Click:Connect(onExtra)
        end

        local function applyNew(num)
            local clamped = math.clamp(math.floor(num * 100 + 0.5) / 100, minVal, maxVal)
            valBox.Text = string.format(fmt, clamped)
            onChange(clamped)
        end

        minus.MouseButton1Click:Connect(function() applyNew((tonumber(valBox.Text) or 0) - step) end)
        plus.MouseButton1Click:Connect(function() applyNew((tonumber(valBox.Text) or 0) + step) end)
        valBox.FocusLost:Connect(function()
            local cur = tonumber(valBox.Text)
            if cur then applyNew(cur) else refreshEditorUI() end
        end)
        return valBox
    end

    local function liveRefresh()
        if isPlaying then PlayLayers(EditorLayers, "Editando Ao Vivo", nil, false) end
    end

    local WeightBox = createStepper("Peso (Mistura):", 0.1, 0.0, 1.0, "%.2f", function(v)
        EditorLayers[selectedLayerIdx].weight = v
    end)

    local SpeedBox = createStepper("Velocidade:", 0.1, -3.0, 5.0, "%.2f", function(v)
        EditorLayers[selectedLayerIdx].speed = v
    end, "Congelar", function()
        EditorLayers[selectedLayerIdx].speed = 0
        refreshEditorUI()
        liveRefresh()
    end)

    local StartBox = createStepper("Início (seg):", 0.05, 0.0, 10.0, "%.2f", function(v)
        EditorLayers[selectedLayerIdx].startTime = v
    end)

    local EndBox = createStepper("Fim (0=Tudo):", 0.05, 0.0, 10.0, "%.2f", function(v)
        EditorLayers[selectedLayerIdx].endTime = v
    end, "Livre", function()
        EditorLayers[selectedLayerIdx].endTime = 0
        refreshEditorUI()
        liveRefresh()
    end)

    EnableBtn.MouseButton1Click:Connect(function()
        EditorLayers[selectedLayerIdx].enabled = not EditorLayers[selectedLayerIdx].enabled
        refreshEditorUI()
        liveRefresh()
    end)

    local prios = {"Action4", "Action3", "Action2", "Action"}
    PriorityBtn.MouseButton1Click:Connect(function()
        local l = EditorLayers[selectedLayerIdx]
        l.priority = prios[((table.find(prios, l.priority) or 1) % #prios) + 1]
        refreshEditorUI()
        liveRefresh()
    end)

    IdBox.FocusLost:Connect(function()
        local clean = string.match(IdBox.Text, "%d+") or ""
        EditorLayers[selectedLayerIdx].id = clean
        IdBox.Text = clean
        liveRefresh()
    end)

    local ActionBar = Instance.new("Frame")
    ActionBar.Size = UDim2.new(1, 0, 0, 66)
    ActionBar.Position = UDim2.new(0, 0, 1, -66)
    ActionBar.BackgroundTransparency = 1
    ActionBar.Parent = EditorPage

    local TestBtn = Instance.new("TextButton")
    TestBtn.Size = UDim2.new(0.49, 0, 0, 30)
    TestBtn.BackgroundColor3 = Color3.fromRGB(24, 72, 48)
    TestBtn.Text = "▶ Testar Ao Vivo (FE)"
    TestBtn.TextColor3 = Color3.fromRGB(134, 239, 172)
    TestBtn.TextSize = 11
    TestBtn.Font = Enum.Font.GothamBold
    TestBtn.Parent = ActionBar
    Instance.new("UICorner", TestBtn).CornerRadius = UDim.new(0, 7)

    local StopEditorBtn = Instance.new("TextButton")
    StopEditorBtn.Size = UDim2.new(0.49, 0, 0, 30)
    StopEditorBtn.Position = UDim2.new(0.51, 0, 0, 0)
    StopEditorBtn.BackgroundColor3 = Color3.fromRGB(48, 22, 28)
    StopEditorBtn.Text = "■ Parar"
    StopEditorBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
    StopEditorBtn.TextSize = 11
    StopEditorBtn.Font = Enum.Font.GothamBold
    StopEditorBtn.Parent = ActionBar
    Instance.new("UICorner", StopEditorBtn).CornerRadius = UDim.new(0, 7)

    local SaveNameBox = Instance.new("TextBox")
    SaveNameBox.Size = UDim2.new(0.66, 0, 0, 30)
    SaveNameBox.Position = UDim2.new(0, 0, 0, 36)
    SaveNameBox.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    SaveNameBox.PlaceholderText = "Nome da sua criação..."
    SaveNameBox.PlaceholderColor3 = Color3.fromRGB(105, 105, 130)
    SaveNameBox.Text = ""
    SaveNameBox.TextColor3 = Color3.fromRGB(245, 245, 255)
    SaveNameBox.TextSize = 11
    SaveNameBox.Font = Enum.Font.GothamMedium
    SaveNameBox.ClearTextOnFocus = false
    SaveNameBox.Parent = ActionBar
    Instance.new("UICorner", SaveNameBox).CornerRadius = UDim.new(0, 7)

    local SaveBtn = Instance.new("TextButton")
    SaveBtn.Size = UDim2.new(0.32, 0, 0, 30)
    SaveBtn.Position = UDim2.new(0.68, 0, 0, 36)
    SaveBtn.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
    SaveBtn.Text = "Salvar"
    SaveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SaveBtn.TextSize = 11
    SaveBtn.Font = Enum.Font.GothamBold
    SaveBtn.Parent = ActionBar
    Instance.new("UICorner", SaveBtn).CornerRadius = UDim.new(0, 7)

    TestBtn.MouseButton1Click:Connect(function()
        PlayLayers(EditorLayers, "Preview do Editor", nil, false)
    end)

    StopEditorBtn.MouseButton1Click:Connect(function()
        StopEngine()
        setStatus("Animação parada.", Color3.fromRGB(251, 191, 36))
    end)

    SaveBtn.MouseButton1Click:Connect(function()
        local nome = SaveNameBox.Text
        if nome == "" or string.gsub(nome, "%s+", "") == "" then
            nome = "Criação #" .. (#SavedPresets + 1)
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local rigTag = (hum and hum.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"

        table.insert(SavedPresets, 1, {
            name = nome, rig = rigTag, layers = cloneLayers(EditorLayers)
        })
        SaveToDisk()
        refreshSavedList()
        SaveNameBox.Text = ""
        setStatus("Salvo em Salvas: '" .. nome .. "'", Color3.fromRGB(134, 239, 172))
    end)

    refreshEditorUI = function()
        for i = 1, 3 do
            local sel = (i == selectedLayerIdx)
            local l = EditorLayers[i]
            layerSelBtns[i].btn.BackgroundColor3 = sel and Color3.fromRGB(32, 26, 48) or Color3.fromRGB(18, 18, 25)
            layerSelBtns[i].btn.Text = "Cam " .. i .. (l.enabled and " •" or "")
            layerSelBtns[i].stroke.Color = sel and Color3.fromRGB(139, 92, 246) or Color3.fromRGB(34, 34, 48)
        end
        local cur = EditorLayers[selectedLayerIdx]
        EnableBtn.Text = cur.enabled and "Camada: ON" or "Camada: OFF"
        EnableBtn.BackgroundColor3 = cur.enabled and Color3.fromRGB(22, 60, 42) or Color3.fromRGB(38, 38, 52)
        EnableBtn.TextColor3 = cur.enabled and Color3.fromRGB(134, 239, 172) or Color3.fromRGB(160, 160, 185)
        PriorityBtn.Text = "Prioridade: " .. cur.priority
        IdBox.Text = cur.id
        WeightBox.Text = string.format("%.2f", cur.weight)
        SpeedBox.Text = string.format("%.2f", cur.speed)
        StartBox.Text = string.format("%.2f", cur.startTime)
        EndBox.Text = string.format("%.2f", cur.endTime)
    end
    refreshEditorUI()
end

-- ==========================================
-- 7. ABA 3: BIBLIOTECA OFICIAL
-- ==========================================
do
    local LibPage = tabPages["Library"]

    local SearchLib = Instance.new("TextBox")
    SearchLib.Size = UDim2.new(0.65, 0, 0, 30)
    SearchLib.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
    SearchLib.PlaceholderText = "Buscar ID oficial..."
    SearchLib.PlaceholderColor3 = Color3.fromRGB(100, 100, 125)
    SearchLib.Text = ""
    SearchLib.TextColor3 = Color3.fromRGB(245, 245, 255)
    SearchLib.TextSize = 11
    SearchLib.Font = Enum.Font.GothamMedium
    SearchLib.ClearTextOnFocus = false
    SearchLib.Parent = LibPage
    Instance.new("UICorner", SearchLib).CornerRadius = UDim.new(0, 7)

    local filterMode = "ALL"
    local FilterBtn = Instance.new("TextButton")
    FilterBtn.Size = UDim2.new(0.33, 0, 0, 30)
    FilterBtn.Position = UDim2.new(0.67, 0, 0, 0)
    FilterBtn.BackgroundColor3 = Color3.fromRGB(28, 24, 44)
    FilterBtn.Text = "Rig: TODOS"
    FilterBtn.TextColor3 = Color3.fromRGB(220, 210, 250)
    FilterBtn.TextSize = 11
    FilterBtn.Font = Enum.Font.GothamBold
    FilterBtn.Parent = LibPage
    Instance.new("UICorner", FilterBtn).CornerRadius = UDim.new(0, 7)

    local LibScroll = Instance.new("ScrollingFrame")
    LibScroll.Size = UDim2.new(1, 0, 1, -38)
    LibScroll.Position = UDim2.new(0, 0, 0, 38)
    LibScroll.BackgroundTransparency = 1
    LibScroll.BorderSizePixel = 0
    LibScroll.ScrollBarThickness = 3
    LibScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    LibScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    LibScroll.Parent = LibPage

    local Grid = Instance.new("UIGridLayout")
    Grid.CellSize = UDim2.new(0.5, -5, 0, 46)
    Grid.CellPadding = UDim2.new(0, 8, 0, 8)
    Grid.Parent = LibScroll

    local libCards = {}
    for _, item in ipairs(LibraryAnims) do
        local c = Instance.new("TextButton")
        c.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
        c.Text = ""
        c.Parent = LibScroll
        Instance.new("UICorner", c).CornerRadius = UDim.new(0, 8)

        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(34, 34, 48)
        st.Thickness = 1
        st.Parent = c

        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, -14, 0, 18)
        t.Position = UDim2.new(0, 9, 0, 6)
        t.BackgroundTransparency = 1
        t.Text = item.name
        t.TextColor3 = Color3.fromRGB(244, 244, 248)
        t.TextSize = 11
        t.Font = Enum.Font.GothamBold
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextTruncate = Enum.TextTruncate.AtEnd
        t.Parent = c

        local sub = Instance.new("TextLabel")
        sub.Size = UDim2.new(1, -14, 0, 14)
        sub.Position = UDim2.new(0, 9, 0, 25)
        sub.BackgroundTransparency = 1
        sub.Text = item.rig .. " • " .. item.cat .. " • " .. item.id
        sub.TextColor3 = (item.rig == "R15") and Color3.fromRGB(167, 139, 250) or Color3.fromRGB(56, 189, 248)
        sub.TextSize = 10
        sub.Font = Enum.Font.Gotham
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.Parent = c

        c.MouseButton1Click:Connect(function()
            EditorLayers[selectedLayerIdx].id = tostring(item.id)
            EditorLayers[selectedLayerIdx].enabled = true
            refreshEditorUI()
            switchTab("Editor")
            setStatus("'" .. item.name .. "' colocado na Camada " .. selectedLayerIdx .. ".", Color3.fromRGB(134, 239, 172))
            if isPlaying then PlayLayers(EditorLayers, "Editando Ao Vivo", nil, false) end
        end)

        table.insert(libCards, { frame = c, name = string.lower(item.name), rig = item.rig })
    end

    local function applyLibFilter()
        local q = string.lower(SearchLib.Text)
        for _, entry in ipairs(libCards) do
            entry.frame.Visible = (q == "" or string.find(entry.name, q, 1, true) ~= nil)
                and (filterMode == "ALL" or entry.rig == filterMode)
        end
    end
    SearchLib:GetPropertyChangedSignal("Text"):Connect(applyLibFilter)

    local modes = {"ALL", "R15", "R6"}
    FilterBtn.MouseButton1Click:Connect(function()
        filterMode = modes[((table.find(modes, filterMode) or 1) % #modes) + 1]
        FilterBtn.Text = "Rig: " .. (filterMode == "ALL" and "TODOS" or filterMode)
        applyLibFilter()
    end)
end

-- ==========================================
-- 8. ABA 4: SALVAS + EXPORTADOR LUA
-- ==========================================
local function buildExportScript(preset)
    local lines = {
        "-- Kinetic Studio Export: " .. preset.name,
        "local Players = game:GetService('Players')",
        "local RunService = game:GetService('RunService')",
        "local hum = Players.LocalPlayer.Character:WaitForChild('Humanoid')",
        "local anim = hum:FindFirstChildOfClass('Animator')",
        "local layers = {"
    }
    for _, l in ipairs(preset.layers) do
        if l.enabled and l.id ~= "" then
            table.insert(lines, string.format(
                "  {id='%s', weight=%.2f, speed=%.2f, startT=%.2f, endT=%.2f, prio='%s'},",
                l.id, l.weight, l.speed, l.startTime, l.endTime, l.priority
            ))
        end
    end
    table.insert(lines, "}")
    table.insert(lines, "local tracks = {}")
    table.insert(lines, "for _, c in ipairs(layers) do")
    table.insert(lines, "  local a = Instance.new('Animation'); a.AnimationId = 'rbxassetid://'..c.id")
    table.insert(lines, "  local t = anim and anim:LoadAnimation(a) or hum:LoadAnimation(a)")
    table.insert(lines, "  t.Priority = Enum.AnimationPriority[c.prio]")
    table.insert(lines, "  t.Looped = (c.endT <= c.startT) and (c.speed ~= 0)")
    table.insert(lines, "  t:Play(0.08, c.weight, c.speed); t.TimePosition = c.startT")
    table.insert(lines, "  table.insert(tracks, {t=t, c=c})")
    table.insert(lines, "end")
    table.insert(lines, "RunService.Heartbeat:Connect(function()")
    table.insert(lines, "  for _, x in ipairs(tracks) do local t,c = x.t, x.c")
    table.insert(lines, "    t:AdjustWeight(c.weight,0); t:AdjustSpeed(c.speed)")
    table.insert(lines, "    if c.speed == 0 then if not t.IsPlaying then t:Play(0,c.weight,0) end t.TimePosition = c.startT")
    table.insert(lines, "    elseif not t.IsPlaying then t:Play(0.05,c.weight,c.speed); t.TimePosition = c.startT")
    table.insert(lines, "    elseif c.endT > c.startT and (t.TimePosition >= c.endT or t.TimePosition < c.startT) then t.TimePosition = c.startT end")
    table.insert(lines, "  end")
    table.insert(lines, "end)")
    return table.concat(lines, "\n")
end

local ExportModal = Instance.new("Frame")
ExportModal.Size = UDim2.new(0.88, 0, 0.80, 0)
ExportModal.Position = UDim2.new(0.06, 0, 0.10, 0)
ExportModal.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
ExportModal.Visible = false
ExportModal.ZIndex = 20
ExportModal.Parent = MainFrame
Instance.new("UICorner", ExportModal).CornerRadius = UDim.new(0, 12)
local ExStroke = Instance.new("UIStroke")
ExStroke.Color = Color3.fromRGB(139, 92, 246)
ExStroke.Thickness = 1.2
ExStroke.Parent = ExportModal

local ExTitle = Instance.new("TextLabel")
ExTitle.Size = UDim2.new(1, -46, 0, 30)
ExTitle.Position = UDim2.new(0, 12, 0, 4)
ExTitle.BackgroundTransparency = 1
ExTitle.Text = "Código Lua Exportado"
ExTitle.TextColor3 = Color3.fromRGB(244, 244, 248)
ExTitle.TextSize = 12
ExTitle.Font = Enum.Font.GothamBold
ExTitle.TextXAlignment = Enum.TextXAlignment.Left
ExTitle.ZIndex = 21
ExTitle.Parent = ExportModal

local ExClose = Instance.new("TextButton")
ExClose.Size = UDim2.new(0, 24, 0, 24)
ExClose.Position = UDim2.new(1, -30, 0, 6)
ExClose.BackgroundColor3 = Color3.fromRGB(48, 22, 28)
ExClose.Text = "✕"
ExClose.TextColor3 = Color3.fromRGB(248, 113, 113)
ExClose.TextSize = 11
ExClose.Font = Enum.Font.GothamBold
ExClose.ZIndex = 21
ExClose.Parent = ExportModal
Instance.new("UICorner", ExClose).CornerRadius = UDim.new(0, 6)
ExClose.MouseButton1Click:Connect(function() ExportModal.Visible = false end)

local ExCodeBox = Instance.new("TextBox")
ExCodeBox.Size = UDim2.new(1, -20, 1, -42)
ExCodeBox.Position = UDim2.new(0, 10, 0, 34)
ExCodeBox.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
ExCodeBox.TextColor3 = Color3.fromRGB(134, 239, 172)
ExCodeBox.TextSize = 10
ExCodeBox.Font = Enum.Font.Code
ExCodeBox.MultiLine = true
ExCodeBox.TextWrapped = true
ExCodeBox.TextXAlignment = Enum.TextXAlignment.Left
ExCodeBox.TextYAlignment = Enum.TextYAlignment.Top
ExCodeBox.ClearTextOnFocus = false
ExCodeBox.ZIndex = 21
ExCodeBox.Parent = ExportModal
Instance.new("UICorner", ExCodeBox).CornerRadius = UDim.new(0, 8)

do
    local SavedPage = tabPages["Saved"]

    local StopSavedBtn = Instance.new("TextButton")
    StopSavedBtn.Size = UDim2.new(1, 0, 0, 28)
    StopSavedBtn.BackgroundColor3 = Color3.fromRGB(48, 22, 28)
    StopSavedBtn.Text = "■ Parar Animação Atual"
    StopSavedBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
    StopSavedBtn.TextSize = 11
    StopSavedBtn.Font = Enum.Font.GothamBold
    StopSavedBtn.Parent = SavedPage
    Instance.new("UICorner", StopSavedBtn).CornerRadius = UDim.new(0, 7)
    StopSavedBtn.MouseButton1Click:Connect(function()
        StopEngine()
        setStatus("Animação parada.", Color3.fromRGB(251, 191, 36))
    end)

    local SavedScroll = Instance.new("ScrollingFrame")
    SavedScroll.Size = UDim2.new(1, 0, 1, -36)
    SavedScroll.Position = UDim2.new(0, 0, 0, 36)
    SavedScroll.BackgroundTransparency = 1
    SavedScroll.BorderSizePixel = 0
    SavedScroll.ScrollBarThickness = 3
    SavedScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    SavedScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    SavedScroll.Parent = SavedPage

    local SLayout = Instance.new("UIListLayout")
    SLayout.Padding = UDim.new(0, 7)
    SLayout.Parent = SavedScroll

    refreshSavedList = function()
        for _, child in ipairs(SavedScroll:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end
        for idx, preset in ipairs(SavedPresets) do
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -4, 0, 58)
            card.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
            card.Parent = SavedScroll
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

            local st = Instance.new("UIStroke")
            st.Color = Color3.fromRGB(34, 34, 48)
            st.Thickness = 1
            st.Parent = card

            local title = Instance.new("TextLabel")
            title.Size = UDim2.new(1, -16, 0, 18)
            title.Position = UDim2.new(0, 10, 0, 5)
            title.BackgroundTransparency = 1
            title.Text = preset.name .. "  •  " .. (preset.rig or "R15")
            title.TextColor3 = Color3.fromRGB(244, 244, 248)
            title.TextSize = 11
            title.Font = Enum.Font.GothamBold
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.Parent = card

            local btnRow = Instance.new("Frame")
            btnRow.Size = UDim2.new(1, -20, 0, 24)
            btnRow.Position = UDim2.new(0, 10, 0, 28)
            btnRow.BackgroundTransparency = 1
            btnRow.Parent = card

            local function mkBtn(txt, posS, sizeS, bg, fg, fn)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(sizeS, -4, 1, 0)
                b.Position = UDim2.new(posS, 0, 0, 0)
                b.BackgroundColor3 = bg
                b.Text = txt
                b.TextColor3 = fg
                b.TextSize = 10
                b.Font = Enum.Font.GothamBold
                b.Parent = btnRow
                Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
                b.MouseButton1Click:Connect(fn)
            end

            mkBtn("▶ Usar", 0.00, 0.28, Color3.fromRGB(24, 72, 48), Color3.fromRGB(134, 239, 172), function()
                PlayLayers(preset.layers, preset.name, nil, false)
            end)
            mkBtn("Editar", 0.28, 0.24, Color3.fromRGB(36, 28, 58), Color3.fromRGB(205, 185, 255), function()
                EditorLayers = cloneLayers(preset.layers)
                selectedLayerIdx = 1
                refreshEditorUI()
                switchTab("Editor")
                setStatus("Editando '" .. preset.name .. "'", Color3.fromRGB(165, 220, 255))
            end)
            mkBtn("Lua", 0.52, 0.24, Color3.fromRGB(24, 42, 68), Color3.fromRGB(147, 197, 253), function()
                local code = buildExportScript(preset)
                local copied = pcall(function()
                    if type(setclipboard) == "function" then setclipboard(code) end
                end)
                ExCodeBox.Text = code
                ExportModal.Visible = true
                if copied then setStatus("Script copiado!", Color3.fromRGB(134, 239, 172)) end
            end)
            mkBtn("Apagar", 0.76, 0.24, Color3.fromRGB(48, 22, 28), Color3.fromRGB(248, 113, 113), function()
                table.remove(SavedPresets, idx)
                SaveToDisk()
                refreshSavedList()
            end)
        end
    end
    refreshSavedList()
end

-- Inicia diretamente na aba Prontas
switchTab("Ready")

-- ==========================================
-- 9. RESPAWN & FECHAR
-- ==========================================
local charConn = LocalPlayer.CharacterAdded:Connect(function()
    StopEngine()
    task.wait(0.6)
    refreshRigPill()
end)

CloseBtn.MouseButton1Click:Connect(function()
    StopEngine()
    if charConn then charConn:Disconnect() end
    ScreenGui:Destroy()
end)
