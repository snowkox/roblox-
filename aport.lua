-- Garante que o jogo carregou totalmente
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- Obtém o local seguro da UI para qualquer executor (PC / Mobile)
local function getSafeParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local UIParent = getSafeParent()

-- Remove versões anteriores para evitar sobreposição
for _, name in ipairs({"ApexAnimHub", "ApexAnimHub_Load"}) do
    local old = UIParent:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ==========================================
-- 1. TELA DE LOADING DE ELITE (SPLASH SCREEN)
-- ==========================================
local LoadGui = Instance.new("ScreenGui")
LoadGui.Name = "ApexAnimHub_Load"
LoadGui.IgnoreGuiInset = true
LoadGui.Parent = UIParent

local LoadFrame = Instance.new("Frame")
LoadFrame.Size = UDim2.new(0, 340, 0, 130)
LoadFrame.Position = UDim2.new(0.5, -170, 0.5, -65)
LoadFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
LoadFrame.BorderSizePixel = 0
LoadFrame.Parent = LoadGui

Instance.new("UICorner", LoadFrame).CornerRadius = UDim.new(0, 16)

local LoadStroke = Instance.new("UIStroke")
LoadStroke.Color = Color3.fromRGB(140, 60, 255)
LoadStroke.Thickness = 1.5
LoadStroke.Transparency = 0.3
LoadStroke.Parent = LoadFrame

local LoadTitle = Instance.new("TextLabel")
LoadTitle.Size = UDim2.new(1, 0, 0, 40)
LoadTitle.Position = UDim2.new(0, 0, 0, 15)
LoadTitle.BackgroundTransparency = 1
LoadTitle.Text = "APEX ANIM HUB"
LoadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
LoadTitle.TextSize = 18
LoadTitle.Font = Enum.Font.GothamBold
LoadTitle.Parent = LoadFrame

local LoadSub = Instance.new("TextLabel")
LoadSub.Size = UDim2.new(1, 0, 0, 20)
LoadSub.Position = UDim2.new(0, 0, 0, 48)
LoadSub.BackgroundTransparency = 1
LoadSub.Text = "Inicializando motores FE R15 & R6..."
LoadSub.TextColor3 = Color3.fromRGB(150, 150, 175)
LoadSub.TextSize = 12
LoadSub.Font = Enum.Font.Gotham
LoadSub.Parent = LoadFrame

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(0.85, 0, 0, 8)
BarBg.Position = UDim2.new(0.075, 0, 0, 88)
BarBg.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
BarBg.BorderSizePixel = 0
BarBg.Parent = LoadFrame

Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = Color3.fromRGB(140, 60, 255)
BarFill.BorderSizePixel = 0
BarFill.Parent = BarBg

Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

local BarGradient = Instance.new("UIGradient")
BarGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(130, 50, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 220, 255))
})
BarGradient.Parent = BarFill

TweenService:Create(BarFill, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
    Size = UDim2.new(1, 0, 1, 0)
}):Play()
task.wait(1.2)
LoadGui:Destroy()

-- ==========================================
-- 2. INTERFACE PRINCIPAL (UI DE ALTO PADRÃO)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ApexAnimHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 580, 0, 390)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -195)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(130, 60, 255)
MainStroke.Thickness = 1.4
MainStroke.Transparency = 0.4
MainStroke.Parent = MainFrame

-- Barra Superior (Header)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 1)
TopLine.Position = UDim2.new(0, 0, 1, -1)
TopLine.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
TopLine.BorderSizePixel = 0
TopLine.Parent = TopBar

local TitleDot = Instance.new("Frame")
TitleDot.Size = UDim2.new(0, 10, 0, 10)
TitleDot.Position = UDim2.new(0, 18, 0.5, -5)
TitleDot.BackgroundColor3 = Color3.fromRGB(140, 60, 255)
TitleDot.BorderSizePixel = 0
TitleDot.Parent = TopBar
Instance.new("UICorner", TitleDot).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.5, 0, 1, 0)
TitleLabel.Position = UDim2.new(0, 36, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "APEX ANIMATIONS  •  ULTIMATE FE"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 255)
TitleLabel.TextSize = 13
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

-- Botão Minimizar
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -76, 0.5, -15)
MinBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(200, 200, 220)
MinBtn.TextSize = 13
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

-- Botão Fechar
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(210, 45, 65)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- Arraste Universal (PC e Mobile)
do
    local dragging, dragStart, startPos
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Corpo do Menu
local BodyFrame = Instance.new("Frame")
BodyFrame.Size = UDim2.new(1, 0, 1, -48)
BodyFrame.Position = UDim2.new(0, 0, 0, 48)
BodyFrame.BackgroundTransparency = 1
BodyFrame.Parent = MainFrame

-- Sidebar Esquerda
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 155, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = BodyFrame

local SideLine = Instance.new("Frame")
SideLine.Size = UDim2.new(0, 1, 1, 0)
SideLine.Position = UDim2.new(1, -1, 0, 0)
SideLine.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
SideLine.BorderSizePixel = 0
SideLine.Parent = Sidebar

-- Rig Badge
local RigBadge = Instance.new("Frame")
RigBadge.Size = UDim2.new(1, -20, 0, 40)
RigBadge.Position = UDim2.new(0, 10, 0, 14)
RigBadge.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
RigBadge.BorderSizePixel = 0
RigBadge.Parent = Sidebar
Instance.new("UICorner", RigBadge).CornerRadius = UDim.new(0, 8)

local RigLabel = Instance.new("TextLabel")
RigLabel.Size = UDim2.new(1, 0, 1, 0)
RigLabel.BackgroundTransparency = 1
RigLabel.Text = "Rig: Detectando..."
RigLabel.TextColor3 = Color3.fromRGB(170, 130, 255)
RigLabel.TextSize = 12
RigLabel.Font = Enum.Font.GothamBold
RigLabel.Parent = RigBadge

local function updateRigBadge()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local r = (hum.RigType == Enum.HumanoidRigType.R15) and "R15" or "R6"
        RigLabel.Text = "Seu Avatar: " .. r
    end
end
updateRigBadge()

-- Área de Conteúdo (Direita)
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -155, 1, 0)
ContentArea.Position = UDim2.new(0, 155, 0, 0)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = BodyFrame

-- Barra de Pesquisa (Search Bar de alta qualidade)
local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -24, 0, 36)
SearchBox.Position = UDim2.new(0, 12, 0, 12)
SearchBox.BackgroundColor3 = Color3.fromRGB(16, 16, 23)
SearchBox.PlaceholderText = "Pesquisar animação..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(110, 110, 135)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(240, 240, 255)
SearchBox.TextSize, SearchBox.Font = 13, Enum.Font.GothamMedium
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = ContentArea

Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 8)
local SearchStroke = Instance.new("UIStroke")
SearchStroke.Color = Color3.fromRGB(45, 45, 65)
SearchStroke.Thickness = 1
SearchStroke.Parent = SearchBox

-- Status Text
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 20)
StatusLabel.Position = UDim2.new(0, 12, 0, 54)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Pronto para uso."
StatusLabel.TextColor3 = Color3.fromRGB(150, 230, 165)
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = ContentArea

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, -24, 1, -145)
PagesHolder.Position = UDim2.new(0, 12, 0, 76)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = ContentArea

-- Painel Inferior (Velocidade + Parar)
local BottomBar = Instance.new("Frame")
BottomBar.Size = UDim2.new(1, -24, 0, 60)
BottomBar.Position = UDim2.new(0, 12, 1, -66)
BottomBar.BackgroundTransparency = 1
BottomBar.Parent = ContentArea

-- ==========================================
-- 3. MOTOR DE EXECUÇÃO & LOOP INTELIGENTE
-- ==========================================
local currentTrack = nil
local loopConn = nil
local currentSpeed = 1
local activeCardBtn, activeCardStroke = nil, nil

local function resetCardVisual()
    if activeCardBtn then
        TweenService:Create(activeCardBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(18, 18, 26)}):Play()
    end
    if activeCardStroke then
        activeCardStroke.Color = Color3.fromRGB(40, 40, 58)
        activeCardStroke.Thickness = 1
    end
    activeCardBtn, activeCardStroke = nil, nil
end

local function StopAnimations()
    if loopConn then loopConn:Disconnect(); loopConn = nil end
    if currentTrack then
        pcall(function() currentTrack:Stop(0.1) end)
        currentTrack = nil
    end
    resetCardVisual()
end

local function RunAnim(data, cardBtn, cardStroke)
    if activeCardBtn == cardBtn then
        StopAnimations()
        StatusLabel.Text = "Animação pausada."
        StatusLabel.TextColor3 = Color3.fromRGB(235, 215, 120)
        return
    end

    StopAnimations()

    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local isR15 = (hum.RigType == Enum.HumanoidRigType.R15)
    if data.rig == "R15" and not isR15 then
        StatusLabel.Text = "Aviso: Seu avatar é R6! Mude para a aba R6."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 80)
        return
    elseif data.rig == "R6" and isR15 then
        StatusLabel.Text = "Aviso: Seu avatar é R15! Mude para a aba R15."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 80)
        return
    end

    local animator = hum:FindFirstChildOfClass("Animator")
    local animObj = Instance.new("Animation")
    animObj.AnimationId = "rbxassetid://" .. tostring(data.id)

    local ok, track = pcall(function()
        return animator and animator:LoadAnimation(animObj) or hum:LoadAnimation(animObj)
    end)

    if not ok or not track then
        StatusLabel.Text = "Erro: Animação indisponível ou bloqueada."
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    currentTrack = track
    pcall(function()
        currentTrack.Priority = Enum.AnimationPriority.Action4
        currentTrack.Looped = not data.rangeLoop
    end)

    local speedVal = currentSpeed * (data.baseSpeed or 1)
    pcall(function()
        currentTrack:Play(0.1, 1, speedVal)
        if data.startTime then currentTrack.TimePosition = data.startTime end
    end)

    activeCardBtn = cardBtn
    activeCardStroke = cardStroke
    TweenService:Create(cardBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(48, 30, 80)}):Play()
    cardStroke.Color = Color3.fromRGB(155, 90, 255)
    cardStroke.Thickness = 1.6

    StatusLabel.Text = "Tocando (" .. data.rig .. "): " .. data.name
    StatusLabel.TextColor3 = Color3.fromRGB(150, 245, 175)

    loopConn = RunService.Heartbeat:Connect(function()
        if not currentTrack or not hum or hum.Health <= 0 then
            StopAnimations()
            return
        end
        local spd = currentSpeed * (data.baseSpeed or 1)
        pcall(function()
            if data.rangeLoop then
                if not currentTrack.IsPlaying then
                    currentTrack:Play(0.05, 1, spd)
                    currentTrack.TimePosition = data.minT
                elseif currentTrack.TimePosition >= data.maxT or currentTrack.TimePosition < data.minT then
                    currentTrack.TimePosition = data.minT
                end
                currentTrack:AdjustSpeed(spd)
            else
                if not currentTrack.IsPlaying then currentTrack:Play(0.1, 1, spd) end
                currentTrack:AdjustSpeed(spd)
            end
        end)
    end)
end

-- ==========================================
-- 4. CONTROLES INFERIORES
-- ==========================================
local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(1, 0, 0, 36)
StopBtn.Position = UDim2.new(0, 0, 0, 12)
StopBtn.BackgroundColor3 = Color3.fromRGB(195, 45, 65)
StopBtn.Text = "PARAR TUDO"
StopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StopBtn.TextSize, StopBtn.Font = 13, Enum.Font.GothamBold
StopBtn.Parent = BottomBar
Instance.new("UICorner", StopBtn).CornerRadius = UDim.new(0, 8)

StopBtn.MouseButton1Click:Connect(function()
    StopAnimations()
    StatusLabel.Text = "Todas as animações foram paradas."
    StatusLabel.TextColor3 = Color3.fromRGB(240, 220, 120)
end)

-- ==========================================
-- 5. ABAS E CARDS DE ANIMAÇÃO
-- ==========================================
local pages = {}
local tabButtons = {}
local allCards = {}

local function createTabPage(key, title, idx)
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(1, -20, 0, 38)
    tBtn.Position = UDim2.new(0, 10, 0, 64 + (idx - 1) * 44)
    tBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
    tBtn.Text = title
    tBtn.TextColor3 = Color3.fromRGB(170, 170, 195)
    tBtn.TextSize, tBtn.Font = 13, Enum.Font.GothamBold
    tBtn.Parent = Sidebar
    Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 8)

    local ind = Instance.new("Frame")
    ind.Size = UDim2.new(0, 4, 0, 18)
    ind.Position = UDim2.new(0, 4, 0.5, -9)
    ind.BackgroundColor3 = Color3.fromRGB(140, 60, 255)
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.Parent = tBtn
    Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(140, 60, 255)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = PagesHolder

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 195, 0, 56)
    grid.CellPadding = UDim2.new(0, 10, 0, 10)
    grid.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop, pad.PaddingLeft, pad.PaddingBottom = UDim.new(0, 2), UDim.new(0, 2), UDim.new(0, 8)
    pad.Parent = page

    pages[key] = page
    tabButtons[key] = {btn = tBtn, ind = ind}

    tBtn.MouseButton1Click:Connect(function()
        for k, p in pairs(pages) do
            p.Visible = (k == key)
            tabButtons[k].ind.Visible = (k == key)
            TweenService:Create(tabButtons[k].btn, TweenInfo.new(0.15), {
                BackgroundColor3 = (k == key) and Color3.fromRGB(42, 28, 75) or Color3.fromRGB(18, 18, 25),
                TextColor3 = (k == key) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 170, 195)
            }):Play()
        end
    end)
    return page
end

local PageR15 = createTabPage("R15", "Aba R15", 1)
local PageR6  = createTabPage("R6",  "Aba R6",  2)

local function registerCard(parentPage, data)
    local card = Instance.new("TextButton")
    card.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
    card.Text = ""
    card.AutoButtonColor = false
    card.Parent = parentPage
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(40, 40, 58)
    stroke.Thickness = 1
    stroke.Parent = card

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -16, 0, 20)
    nameLbl.Position = UDim2.new(0, 10, 0, 8)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = data.name
    nameLbl.TextColor3 = Color3.fromRGB(245, 245, 255)
    nameLbl.TextSize = 13
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -16, 0, 18)
    descLbl.Position = UDim2.new(0, 10, 0, 28)
    descLbl.BackgroundTransparency = 1
    descLbl.Text = data.desc
    descLbl.TextColor3 = Color3.fromRGB(135, 135, 160)
    descLbl.TextSize = 11
    descLbl.Font = Enum.Font.Gotham
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.Parent = card

    card.MouseEnter:Connect(function()
        if activeCardBtn ~= card then
            TweenService:Create(card, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(26, 26, 38)}):Play()
        end
    end)
    card.MouseLeave:Connect(function()
        if activeCardBtn ~= card then
            TweenService:Create(card, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(18, 18, 26)}):Play()
        end
    end)

    card.MouseButton1Click:Connect(function()
        RunAnim(data, card, stroke)
    end)

    table.insert(allCards, {card = card, name = string.lower(data.name), rig = data.rig})
end

-- ==========================================
-- 6. DADOS REVISADOS (MISSIONÁRIA ESTRELA + BEND R6 CORRIGIDO)
-- ==========================================

-- Lista R15
local ListR15 = {
    { name = "Bend",         desc = "Curvado natural",     id = 696096087,  rig = "R15", baseSpeed = 1 },
    { name = "Bang",         desc = "Ritmo contínuo",      id = 5918726674, rig = "R15", baseSpeed = 1.8 },
    { name = "Missionária",  desc = "Pernas abertas / Estrela", id = 5333621740, rig = "R15", baseSpeed = 1 },
    { name = "Cachorro",     desc = "Apoio de quatro",     id = 5104344710, rig = "R15", baseSpeed = 1 },
    { name = "Jerk Motion",  desc = "Loop sincronizado",   id = 698251653,  rig = "R15", rangeLoop = true, minT = 0.55, maxT = 0.72, startTime = 0.55, baseSpeed = 0.75 },
    { name = "Agachado",     desc = "Pose compacta",       id = 4940563117, rig = "R15", baseSpeed = 1 },
}

-- Lista R6 (Bend corrigido para não esticar braços e Missionária ajustada)
local ListR6 = {
    { name = "Bend",         desc = "Inclinado para frente", id = 27432328,   rig = "R6", baseSpeed = 1 },
    { name = "Bang",         desc = "Ritmo clássico R6",     id = 148840371,  rig = "R6", baseSpeed = 2 },
    { name = "Missionária",  desc = "Deitado pernas abertas", id = 129831773,  rig = "R6", baseSpeed = 1 },
    { name = "Cachorro",     desc = "Posição de quatro R6",  id = 282574440,  rig = "R6", baseSpeed = 1 },
    { name = "Jerk Motion",  desc = "Loop sincronizado R6",  id = 72042024,   rig = "R6", rangeLoop = true, minT = 0.55, maxT = 0.72, startTime = 0.55, baseSpeed = 0.7 },
    { name = "Agachado",     desc = "Baixo perfil R6",       id = 182724289,  rig = "R6", baseSpeed = 1 },
}

for _, d in ipairs(ListR15) do registerCard(PageR15, d) end
for _, d in ipairs(ListR6)  do registerCard(PageR6,  d) end

-- Filtro da barra de pesquisa em tempo real
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(SearchBox.Text)
    for _, info in ipairs(allCards) do
        if query == "" or string.find(info.name, query) then
            info.card.Visible = true
        else
            info.card.Visible = false
        end
    end
end)

-- Abre na aba correta dependendo se o rig for R15 ou R6
do
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local initTab = (hum and hum.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
    pages[initTab].Visible = true
    tabButtons[initTab].ind.Visible = true
    tabButtons[initTab].btn.BackgroundColor3 = Color3.fromRGB(42, 28, 75)
    tabButtons[initTab].btn.TextColor3 = Color3.fromRGB(255, 255, 255)
end

-- ==========================================
-- 7. EVENTOS DE FECHAR E GERENCIAR RIG
-- ==========================================
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MinBtn.Text = "+"
        BodyFrame.Visible = false
        TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Size = UDim2.new(0, 580, 0, 48)}):Play()
    else
        MinBtn.Text = "—"
        TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Size = UDim2.new(0, 580, 0, 390)}):Play()
        task.delay(0.1, function() if not minimized then BodyFrame.Visible = true end end)
    end
end)

local charConn = LocalPlayer.CharacterAdded:Connect(function()
    StopAnimations()
    task.wait(0.6)
    updateRigBadge()
end)

CloseBtn.MouseButton1Click:Connect(function()
    StopAnimations()
    if charConn then charConn:Disconnect() end
    ScreenGui:Destroy()
end)
