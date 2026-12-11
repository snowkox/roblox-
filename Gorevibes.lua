-- Garante que o jogo carregou
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- Define o local seguro da UI para funcionar em qualquer executor (PC/Mobile)
local function getSafeParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local UIParent = getSafeParent()

-- Remove versões antigas caso execute novamente
for _, name in ipairs({"NeonAnimsHub", "NeonAnimsHub_Load"}) do
    local old = UIParent:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ==========================================
-- 1. TELA DE LOADING MODERNA (SPLASH SCREEN)
-- ==========================================
local LoadGui = Instance.new("ScreenGui")
LoadGui.Name = "NeonAnimsHub_Load"
LoadGui.IgnoreGuiInset = true
LoadGui.Parent = UIParent

local LoadFrame = Instance.new("Frame")
LoadFrame.Size = UDim2.new(0, 320, 0, 125)
LoadFrame.Position = UDim2.new(0.5, -160, 0.5, -62)
LoadFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
LoadFrame.BorderSizePixel = 0
LoadFrame.Parent = LoadGui

local LoadCorner = Instance.new("UICorner")
LoadCorner.CornerRadius = UDim.new(0, 14)
LoadCorner.Parent = LoadFrame

local LoadStroke = Instance.new("UIStroke")
LoadStroke.Color = Color3.fromRGB(125, 65, 255)
LoadStroke.Thickness = 1.5
LoadStroke.Transparency = 0.2
LoadStroke.Parent = LoadFrame

local LoadTitle = Instance.new("TextLabel")
LoadTitle.Size = UDim2.new(1, 0, 0, 35)
LoadTitle.Position = UDim2.new(0, 0, 0, 14)
LoadTitle.BackgroundTransparency = 1
LoadTitle.Text = "NEON ANIMS HUB"
LoadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
LoadTitle.TextSize = 17
LoadTitle.Font = Enum.Font.GothamBold
LoadTitle.Parent = LoadFrame

local LoadSub = Instance.new("TextLabel")
LoadSub.Size = UDim2.new(1, 0, 0, 20)
LoadSub.Position = UDim2.new(0, 0, 0, 44)
LoadSub.BackgroundTransparency = 1
LoadSub.Text = "Carregando módulos R15 & R6..."
LoadSub.TextColor3 = Color3.fromRGB(165, 165, 185)
LoadSub.TextSize = 12
LoadSub.Font = Enum.Font.Gotham
LoadSub.Parent = LoadFrame

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(0.84, 0, 0, 8)
BarBg.Position = UDim2.new(0.08, 0, 0, 82)
BarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
BarBg.BorderSizePixel = 0
BarBg.Parent = LoadFrame

Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = Color3.fromRGB(135, 70, 255)
BarFill.BorderSizePixel = 0
BarFill.Parent = BarBg

Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

local BarGradient = Instance.new("UIGradient")
BarGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 55, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 210, 255))
})
BarGradient.Parent = BarFill

TweenService:Create(BarFill, TweenInfo.new(0.95, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
    Size = UDim2.new(1, 0, 1, 0)
}):Play()
task.wait(1.1)
LoadGui:Destroy()

-- ==========================================
-- 2. INTERFACE PRINCIPAL DO HUB
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NeonAnimsHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 540, 0, 360)
MainFrame.Position = UDim2.new(0.5, -270, 0.5, -180)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(115, 65, 240)
MainStroke.Thickness = 1.4
MainStroke.Transparency = 0.35
MainStroke.Parent = MainFrame

-- Barra Superior (Header)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 1)
TopLine.Position = UDim2.new(0, 0, 1, -1)
TopLine.BackgroundColor3 = Color3.fromRGB(45, 45, 62)
TopLine.BorderSizePixel = 0
TopLine.Parent = TopBar

local TitleDot = Instance.new("Frame")
TitleDot.Size = UDim2.new(0, 10, 0, 10)
TitleDot.Position = UDim2.new(0, 16, 0.5, -5)
TitleDot.BackgroundColor3 = Color3.fromRGB(145, 75, 255)
TitleDot.BorderSizePixel = 0
TitleDot.Parent = TopBar
Instance.new("UICorner", TitleDot).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.6, 0, 1, 0)
TitleLabel.Position = UDim2.new(0, 34, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "NEON ANIMS HUB  •  FE"
TitleLabel.TextColor3 = Color3.fromRGB(245, 245, 255)
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

-- Botão Minimizar
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -72, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 52)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(220, 220, 235)
MinBtn.TextSize = 13
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

-- Botão Fechar
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(205, 45, 65)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

-- Sistema de Arraste Universal (PC e Mobile)
do
    local dragging = false
    local dragStart, startPos
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Corpo Principal (Abaixo da TopBar)
local BodyFrame = Instance.new("Frame")
BodyFrame.Size = UDim2.new(1, 0, 1, -44)
BodyFrame.Position = UDim2.new(0, 0, 0, 44)
BodyFrame.BackgroundTransparency = 1
BodyFrame.Parent = MainFrame

-- Menu Lateral (Sidebar)
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 145, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(19, 19, 26)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = BodyFrame

local SideLine = Instance.new("Frame")
SideLine.Size = UDim2.new(0, 1, 1, 0)
SideLine.Position = UDim2.new(1, -1, 0, 0)
SideLine.BackgroundColor3 = Color3.fromRGB(38, 38, 52)
SideLine.BorderSizePixel = 0
SideLine.Parent = Sidebar

-- Badge de Detecção Automática de Rig
local RigBadge = Instance.new("Frame")
RigBadge.Size = UDim2.new(1, -20, 0, 42)
RigBadge.Position = UDim2.new(0, 10, 0, 12)
RigBadge.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
RigBadge.BorderSizePixel = 0
RigBadge.Parent = Sidebar
Instance.new("UICorner", RigBadge).CornerRadius = UDim.new(0, 8)

local RigStroke = Instance.new("UIStroke")
RigStroke.Color = Color3.fromRGB(60, 60, 85)
RigStroke.Thickness = 1
RigStroke.Parent = RigBadge

local RigLabel = Instance.new("TextLabel")
RigLabel.Size = UDim2.new(1, 0, 1, 0)
RigLabel.BackgroundTransparency = 1
RigLabel.Text = "Seu Rig: ..."
RigLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
RigLabel.TextSize = 12
RigLabel.Font = Enum.Font.GothamBold
RigLabel.Parent = RigBadge

local function updateRigBadge()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local rigName = (hum.RigType == Enum.HumanoidRigType.R15) and "R15" or "R6"
        RigLabel.Text = "Seu Rig: " .. rigName
        RigLabel.TextColor3 = (rigName == "R15") and Color3.fromRGB(170, 130, 255) or Color3.fromRGB(90, 225, 255)
    else
        RigLabel.Text = "Seu Rig: N/A"
    end
end
updateRigBadge()

-- Área de Conteúdo à Direita
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -145, 1, 0)
ContentArea.Position = UDim2.new(0, 145, 0, 0)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = BodyFrame

-- Barra de Status
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 24)
StatusLabel.Position = UDim2.new(0, 12, 0, 10)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Selecione uma animação para executar"
StatusLabel.TextColor3 = Color3.fromRGB(160, 235, 175)
StatusLabel.TextSize = 12
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = ContentArea

-- Container das Páginas (R15 e R6)
local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, -20, 1, -125)
PagesHolder.Position = UDim2.new(0, 10, 0, 38)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = ContentArea

-- Painel Inferior (Velocidade + Botão Parar)
local BottomBar = Instance.new("Frame")
BottomBar.Size = UDim2.new(1, -20, 0, 76)
BottomBar.Position = UDim2.new(0, 10, 1, -84)
BottomBar.BackgroundTransparency = 1
BottomBar.Parent = ContentArea

-- ==========================================
-- 3. MOTOR DE ANIMAÇÃO (COM LOOP E PCALL)
-- ==========================================
local currentTrack = nil
local loopConn = nil
local currentSpeed = 1
local activeCardButton = nil
local activeCardStroke = nil

local function resetActiveCardVisual()
    if activeCardButton then
        TweenService:Create(activeCardButton, TweenInfo.new(0.18), {
            BackgroundColor3 = Color3.fromRGB(27, 27, 36)
        }):Play()
    end
    if activeCardStroke then
        activeCardStroke.Color = Color3.fromRGB(50, 50, 70)
        activeCardStroke.Thickness = 1
    end
    activeCardButton = nil
    activeCardStroke = nil
end

local function StopAllAnimations()
    if loopConn then
        loopConn:Disconnect()
        loopConn = nil
    end
    if currentTrack then
        pcall(function() currentTrack:Stop(0.1) end)
        currentTrack = nil
    end
    resetActiveCardVisual()
end

local function PlayCustomAnimation(data, cardBtn, cardStroke)
    -- Se clicar no mesmo botão que já está tocando, ele para (toggle)
    if activeCardButton == cardBtn then
        StopAllAnimations()
        StatusLabel.Text = "Animação pausada."
        StatusLabel.TextColor3 = Color3.fromRGB(240, 220, 130)
        return
    end

    StopAllAnimations()

    local char = LocalPlayer.Character
    if not char then
        StatusLabel.Text = "Erro: Personagem não encontrado."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 110, 110)
        return
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then
        StatusLabel.Text = "Erro: Humanoid não encontrado."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 110, 110)
        return
    end

    -- Verifica se o Rig do personagem bate com a aba escolhida
    local isR15 = (hum.RigType == Enum.HumanoidRigType.R15)
    if data.rig == "R15" and not isR15 then
        StatusLabel.Text = "Aviso: Seu avatar é R6! Use a aba R6."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 190, 90)
        return
    elseif data.rig == "R6" and isR15 then
        StatusLabel.Text = "Aviso: Seu avatar é R15! Use a aba R15."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 190, 90)
        return
    end

    -- Usa Animator existente para manter replicação FE para todos os jogadores
    local animator = hum:FindFirstChildOfClass("Animator")
    local animObj = Instance.new("Animation")
    animObj.AnimationId = "rbxassetid://" .. tostring(data.id)

    local ok, track = pcall(function()
        if animator then
            return animator:LoadAnimation(animObj)
        else
            return hum:LoadAnimation(animObj)
        end
    end)

    if not ok or not track then
        StatusLabel.Text = "Falha ao carregar: " .. data.name .. " (Bloqueado pelo jogo)"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 105, 105)
        return
    end

    currentTrack = track
    pcall(function()
        currentTrack.Priority = Enum.AnimationPriority.Action4
        currentTrack.Looped = not data.rangeLoop
    end)

    local speedMult = currentSpeed * (data.baseSpeed or 1)
    pcall(function()
        currentTrack:Play(0.1, 1, speedMult)
        if data.startTime then
            currentTrack.TimePosition = data.startTime
        end
    end)

    -- Destaca visualmente o card selecionado
    activeCardButton = cardBtn
    activeCardStroke = cardStroke
    TweenService:Create(cardBtn, TweenInfo.new(0.18), {
        BackgroundColor3 = Color3.fromRGB(45, 32, 72)
    }):Play()
    cardStroke.Color = Color3.fromRGB(150, 90, 255)
    cardStroke.Thickness = 1.6

    StatusLabel.Text = "Executando (" .. data.rig .. "): " .. data.name
    StatusLabel.TextColor3 = Color3.fromRGB(145, 245, 175)

    -- Mantém a animação em loop contínuo sem parar
    loopConn = RunService.Heartbeat:Connect(function()
        if not currentTrack or not hum or hum.Health <= 0 then
            StopAllAnimations()
            return
        end

        local targetSpeed = currentSpeed * (data.baseSpeed or 1)
        pcall(function()
            if data.rangeLoop then
                if not currentTrack.IsPlaying then
                    currentTrack:Play(0.05, 1, targetSpeed)
                    currentTrack.TimePosition = data.minT
                elseif currentTrack.TimePosition >= data.maxT or currentTrack.TimePosition < data.minT then
                    currentTrack.TimePosition = data.minT
                end
                currentTrack:AdjustSpeed(targetSpeed)
            else
                if not currentTrack.IsPlaying then
                    currentTrack:Play(0.1, 1, targetSpeed)
                end
                currentTrack:AdjustSpeed(targetSpeed)
            end
        end)
    end)
end

-- ==========================================
-- 4. CONTROLE DE VELOCIDADE + BOTÃO PARAR
-- ==========================================
local SpeedBar = Instance.new("Frame")
SpeedBar.Size = UDim2.new(1, 0, 0, 30)
SpeedBar.BackgroundTransparency = 1
SpeedBar.Parent = BottomBar

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(0, 90, 1, 0)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Velocidade:"
SpeedLabel.TextColor3 = Color3.fromRGB(185, 185, 205)
SpeedLabel.TextSize = 12
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = SpeedBar

local speedPresets = {0.5, 1, 2, 3}
local speedBtns = {}

for i, spd in ipairs(speedPresets) do
    local sBtn = Instance.new("TextButton")
    sBtn.Size = UDim2.new(0, 56, 0, 26)
    sBtn.Position = UDim2.new(0, 92 + (i - 1) * 64, 0, 2)
    sBtn.BackgroundColor3 = (spd == 1) and Color3.fromRGB(125, 65, 245) or Color3.fromRGB(32, 32, 44)
    sBtn.Text = tostring(spd) .. "x"
    sBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sBtn.TextSize = 12
    sBtn.Font = Enum.Font.GothamBold
    sBtn.Parent = SpeedBar
    Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 6)

    table.insert(speedBtns, {btn = sBtn, val = spd})

    sBtn.MouseButton1Click:Connect(function()
        currentSpeed = spd
        for _, item in ipairs(speedBtns) do
            TweenService:Create(item.btn, TweenInfo.new(0.15), {
                BackgroundColor3 = (item.val == spd) and Color3.fromRGB(125, 65, 245) or Color3.fromRGB(32, 32, 44)
            }):Play()
        end
    end)
end

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(1, 0, 0, 38)
StopBtn.Position = UDim2.new(0, 0, 0, 38)
StopBtn.BackgroundColor3 = Color3.fromRGB(190, 42, 62)
StopBtn.Text = "PARAR TODAS AS ANIMAÇÕES"
StopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StopBtn.TextSize = 13
StopBtn.Font = Enum.Font.GothamBold
StopBtn.Parent = BottomBar
Instance.new("UICorner", StopBtn).CornerRadius = UDim.new(0, 8)

StopBtn.MouseButton1Click:Connect(function()
    StopAllAnimations()
    StatusLabel.Text = "Todas as animações foram paradas."
    StatusLabel.TextColor3 = Color3.fromRGB(240, 220, 130)
end)

-- ==========================================
-- 5. CRIAÇÃO DAS ABAS (R15 & R6) E BOTÕES
-- ==========================================
local pages = {}
local tabButtons = {}

local function createTabPage(tabKey, tabText, orderIndex)
    -- Botão na Sidebar
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(1, -20, 0, 40)
    tBtn.Position = UDim2.new(0, 10, 0, 68 + (orderIndex - 1) * 48)
    tBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    tBtn.Text = tabText
    tBtn.TextColor3 = Color3.fromRGB(190, 190, 210)
    tBtn.TextSize = 13
    tBtn.Font = Enum.Font.GothamBold
    tBtn.Parent = Sidebar
    Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 8)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 4, 0, 20)
    indicator.Position = UDim2.new(0, 4, 0.5, -10)
    indicator.BackgroundColor3 = Color3.fromRGB(145, 75, 255)
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = tBtn
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)

    -- Página ScrollingFrame
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(120, 70, 235)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = PagesHolder

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 178, 0, 58)
    grid.CellPadding = UDim2.new(0, 10, 0, 10)
    grid.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.Parent = page

    pages[tabKey] = page
    tabButtons[tabKey] = {btn = tBtn, ind = indicator}

    tBtn.MouseButton1Click:Connect(function()
        for k, p in pairs(pages) do
            p.Visible = (k == tabKey)
            local tb = tabButtons[k]
            tb.ind.Visible = (k == tabKey)
            TweenService:Create(tb.btn, TweenInfo.new(0.18), {
                BackgroundColor3 = (k == tabKey) and Color3.fromRGB(45, 34, 72) or Color3.fromRGB(28, 28, 38),
                TextColor3 = (k == tabKey) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 185, 205)
            }):Play()
        end
    end)

    return page
end

local function addAnimCard(parentPage, animData)
    local card = Instance.new("TextButton")
    card.BackgroundColor3 = Color3.fromRGB(27, 27, 36)
    card.Text = ""
    card.AutoButtonColor = false
    card.Parent = parentPage
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(50, 50, 70)
    stroke.Thickness = 1
    stroke.Parent = card

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -16, 0, 22)
    nameLbl.Position = UDim2.new(0, 10, 0, 9)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = animData.name
    nameLbl.TextColor3 = Color3.fromRGB(245, 245, 255)
    nameLbl.TextSize = 13
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Parent = card

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -16, 0, 16)
    subLbl.Position = UDim2.new(0, 10, 0, 32)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = animData.desc
    subLbl.TextColor3 = Color3.fromRGB(145, 145, 175)
    subLbl.TextSize = 11
    subLbl.Font = Enum.Font.Gotham
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Parent = card

    card.MouseEnter:Connect(function()
        if activeCardButton ~= card then
            TweenService:Create(card, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(36, 36, 48)
            }):Play()
        end
    end)

    card.MouseLeave:Connect(function()
        if activeCardButton ~= card then
            TweenService:Create(card, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(27, 27, 36)
            }):Play()
        end
    end)

    card.MouseButton1Click:Connect(function()
        PlayCustomAnimation(animData, card, stroke)
    end)
end

-- Criando as duas abas solicitadas
local PageR15 = createTabPage("R15", "Animações R15", 1)
local PageR6  = createTabPage("R6",  "Animações R6",  2)

-- Lista R15 (IDs públicos funcionais R15)
local ListR15 = {
    { name = "Bend",         desc = "Curvado para frente (R15)", id = 696096087,  rig = "R15", baseSpeed = 1 },
    { name = "Bang",         desc = "Movimento contínuo (R15)",  id = 5918726674, rig = "R15", baseSpeed = 1.8 },
    { name = "Missionária",  desc = "Deitado de costas (R15)",   id = 4686925579, rig = "R15", baseSpeed = 1 },
    { name = "Cachorro",     desc = "Abaixado apoiado (R15)",    id = 5104344710, rig = "R15", baseSpeed = 1 },
    { name = "Jerk Motion",  desc = "Loop sincronizado (R15)",   id = 698251653,  rig = "R15", rangeLoop = true, minT = 0.55, maxT = 0.72, startTime = 0.55, baseSpeed = 0.75 },
    { name = "Agachado",     desc = "Pose encolhida (R15)",      id = 4940563117, rig = "R15", baseSpeed = 1 },
}

-- Lista R6 (IDs equivalentes funcionais R6)
local ListR6 = {
    { name = "Bend",         desc = "Curvado para frente (R6)",  id = 204292303,  rig = "R6", baseSpeed = 1 },
    { name = "Bang",         desc = "Clássica R6 (R6)",          id = 148840371,  rig = "R6", baseSpeed = 2 },
    { name = "Missionária",  desc = "Deitado no chão (R6)",      id = 181526230,  rig = "R6", baseSpeed = 1 },
    { name = "Cachorro",     desc = "De quatro no chão (R6)",    id = 282574440,  rig = "R6", baseSpeed = 1 },
    { name = "Jerk Motion",  desc = "Loop sincronizado (R6)",    id = 72042024,   rig = "R6", rangeLoop = true, minT = 0.55, maxT = 0.72, startTime = 0.55, baseSpeed = 0.7 },
    { name = "Agachado",     desc = "Pose agachada (R6)",        id = 182724289,  rig = "R6", baseSpeed = 1 },
}

for _, item in ipairs(ListR15) do addAnimCard(PageR15, item) end
for _, item in ipairs(ListR6)  do addAnimCard(PageR6,  item) end

-- Abre automaticamente a aba correspondente ao Rig atual do usuário
do
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local startTab = (hum and hum.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
    pages[startTab].Visible = true
    tabButtons[startTab].ind.Visible = true
    tabButtons[startTab].btn.BackgroundColor3 = Color3.fromRGB(45, 34, 72)
    tabButtons[startTab].btn.TextColor3 = Color3.fromRGB(255, 255, 255)
end

-- ==========================================
-- 6. EVENTOS DE MINIMIZAR, FECHAR E RESPAWN
-- ==========================================
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MinBtn.Text = "+"
        BodyFrame.Visible = false
        TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 540, 0, 44)
        }):Play()
    else
        MinBtn.Text = "—"
        TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 540, 0, 360)
        }):Play()
        task.delay(0.12, function()
            if not minimized then BodyFrame.Visible = true end
        end)
    end
end)

local charConn = LocalPlayer.CharacterAdded:Connect(function()
    StopAllAnimations()
    task.wait(0.5)
    updateRigBadge()
end)

CloseBtn.MouseButton1Click:Connect(function()
    StopAllAnimations()
    if charConn then charConn:Disconnect() end
    ScreenGui:Destroy()
end)
