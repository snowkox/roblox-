-- [[ COSMIC STUDIO HUB v3.5 - MOBILE & PC EDITION (R6 & R15) ]]
-- Corrigido: Loading 100%, Seleção de Cabelo/Acessórios, Controle Livre do Corpo, Minimizar e UI Mobile.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local function getChar()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    return char, hum, root
end

local Cam = workspace.CurrentCamera
local Viewport = Cam and Cam.ViewportSize or Vector2.new(800, 600)
local IsPortrait = Viewport.X < 580
local IsShortLandscape = (not IsPortrait) and (Viewport.Y < 500)

-- Calcula dimensões confortáveis para celular vertical, celular deitado ou PC
local HubWidth, HubHeight
if IsPortrait then
    HubWidth = math.clamp(Viewport.X - 24, 285, 385)
    HubHeight = math.clamp(Viewport.Y - 135, 380, 495)
elseif IsShortLandscape then
    HubWidth = math.clamp(Viewport.X - 80, 470, 580)
    HubHeight = math.clamp(Viewport.Y - 36, 265, 330)
else
    HubWidth = 690
    HubHeight = 440
end

local SafeParent = (gethui and gethui())
if not SafeParent then
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    SafeParent = (ok and core) or LocalPlayer:WaitForChild("PlayerGui")
end

if SafeParent:FindFirstChild("CosmicStudioHubV35") then
    SafeParent.CosmicStudioHubV35:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CosmicStudioHubV35"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = SafeParent

-- =========================================================================
-- 1. TELA DE LOADING CÓSMICA: METEORO CAINDO NA TERRA (0% -> 100%)
-- =========================================================================
local function PlayMeteorLoading(onComplete)
    local done = false
    local LoadFrame = Instance.new("Frame")
    LoadFrame.Name = "MeteorLoading"
    LoadFrame.Size = UDim2.fromScale(1, 1)
    LoadFrame.BackgroundColor3 = Color3.fromRGB(5, 7, 20)
    LoadFrame.BorderSizePixel = 0
    LoadFrame.ZIndex = 200
    LoadFrame.ClipsDescendants = true
    LoadFrame.Parent = ScreenGui

    local BgGrad = Instance.new("UIGradient")
    BgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 6, 18)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 12, 38)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(32, 16, 54))
    })
    BgGrad.Rotation = 40
    BgGrad.Parent = LoadFrame

    -- Brilho de Nebulosa atrás da Terra
    local Nebula = Instance.new("Frame")
    Nebula.Size = UDim2.fromOffset(380, 380)
    Nebula.AnchorPoint = Vector2.new(0.5, 0.5)
    Nebula.Position = UDim2.new(0.72, 0, 0.58, 0)
    Nebula.BackgroundColor3 = Color3.fromRGB(90, 60, 210)
    Nebula.BackgroundTransparency = 0.88
    Nebula.BorderSizePixel = 0
    Nebula.ZIndex = 201
    Nebula.Parent = LoadFrame
    Instance.new("UICorner", Nebula).CornerRadius = UDim.new(1, 0)

    -- Estrelas cintilantes
    for i = 1, 65 do
        local star = Instance.new("Frame")
        local s = math.random(2, 4)
        star.Size = UDim2.fromOffset(s, s)
        star.Position = UDim2.fromScale(math.random() * 0.98, math.random() * 0.96)
        star.BackgroundColor3 = (i % 6 == 0) and Color3.fromRGB(140, 225, 255) or Color3.fromRGB(255, 245, 220)
        star.BackgroundTransparency = math.random(2, 7) / 10
        star.BorderSizePixel = 0
        star.ZIndex = 201
        star.Parent = LoadFrame
        Instance.new("UICorner", star).CornerRadius = UDim.new(1, 0)

        task.spawn(function()
            while LoadFrame.Parent and not done do
                local tw = TweenService:Create(star, TweenInfo.new(math.random(7, 15) / 10, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = math.random(1, 9) / 10
                })
                tw:Play()
                tw.Completed:Wait()
            end
        end)
    end

    -- Saturno com anel no canto superior
    local Saturn = Instance.new("Frame")
    Saturn.Size = UDim2.fromOffset(34, 34)
    Saturn.Position = UDim2.new(0.78, 0, 0.14, 0)
    Saturn.BackgroundColor3 = Color3.fromRGB(245, 200, 130)
    Saturn.BorderSizePixel = 0
    Saturn.ZIndex = 202
    Saturn.Parent = LoadFrame
    Instance.new("UICorner", Saturn).CornerRadius = UDim.new(1, 0)
    local Ring = Instance.new("Frame")
    Ring.Size = UDim2.fromOffset(60, 13)
    Ring.AnchorPoint = Vector2.new(0.5, 0.5)
    Ring.Position = UDim2.fromScale(0.5, 0.5)
    Ring.Rotation = -18
    Ring.BackgroundTransparency = 1
    Ring.ZIndex = 203
    Ring.Parent = Saturn
    Instance.new("UICorner", Ring).CornerRadius = UDim.new(1, 0)
    local rSt = Instance.new("UIStroke")
    rSt.Color = Color3.fromRGB(255, 225, 175)
    rSt.Thickness = 2.2
    rSt.Transparency = 0.25
    rSt.Parent = Ring

    -- Botão Pular
    local SkipBtn = Instance.new("TextButton")
    SkipBtn.Size = UDim2.fromOffset(82, 30)
    SkipBtn.Position = UDim2.new(1, -94, 0, 38)
    SkipBtn.BackgroundColor3 = Color3.fromRGB(25, 30, 56)
    SkipBtn.BackgroundTransparency = 0.15
    SkipBtn.Text = "Pular ⏭"
    SkipBtn.TextColor3 = Color3.fromRGB(235, 242, 255)
    SkipBtn.Font = Enum.Font.GothamBold
    SkipBtn.TextSize = 12
    SkipBtn.ZIndex = 235
    SkipBtn.Parent = LoadFrame
    Instance.new("UICorner", SkipBtn).CornerRadius = UDim.new(0, 8)
    local skSt = Instance.new("UIStroke")
    skSt.Color = Color3.fromRGB(0, 210, 211)
    skSt.Thickness = 1
    skSt.Parent = SkipBtn

    -- Planeta Terra
    local earthSize = IsPortrait and 132 or (IsShortLandscape and 120 or 175)
    local EarthPos = IsPortrait and UDim2.new(0.72, 0, 0.56, 0) or UDim2.new(0.74, 0, 0.58, 0)

    local EarthGlow = Instance.new("Frame")
    EarthGlow.Size = UDim2.fromOffset(earthSize + 52, earthSize + 52)
    EarthGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    EarthGlow.Position = EarthPos
    EarthGlow.BackgroundColor3 = Color3.fromRGB(45, 175, 255)
    EarthGlow.BackgroundTransparency = 0.80
    EarthGlow.BorderSizePixel = 0
    EarthGlow.ZIndex = 202
    EarthGlow.Parent = LoadFrame
    Instance.new("UICorner", EarthGlow).CornerRadius = UDim.new(1, 0)

    local Earth = Instance.new("Frame")
    Earth.Size = UDim2.fromOffset(earthSize, earthSize)
    Earth.AnchorPoint = Vector2.new(0.5, 0.5)
    Earth.Position = EarthPos
    Earth.BackgroundColor3 = Color3.fromRGB(16, 102, 195)
    Earth.BorderSizePixel = 0
    Earth.ClipsDescendants = true
    Earth.ZIndex = 203
    Earth.Parent = LoadFrame
    Instance.new("UICorner", Earth).CornerRadius = UDim.new(1, 0)

    local EarthGrad = Instance.new("UIGradient")
    EarthGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 195, 255)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(18, 102, 192)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 28, 72))
    })
    EarthGrad.Rotation = 35
    EarthGrad.Parent = Earth

    local EarthStroke = Instance.new("UIStroke")
    EarthStroke.Color = Color3.fromRGB(135, 235, 255)
    EarthStroke.Thickness = 2.8
    EarthStroke.Transparency = 0.25
    EarthStroke.Parent = Earth

    local function addContinent(pos, size, rot)
        local c = Instance.new("Frame")
        c.Position = pos
        c.Size = size
        c.Rotation = rot
        c.BackgroundColor3 = Color3.fromRGB(56, 214, 122)
        c.BorderSizePixel = 0
        c.ZIndex = 204
        c.Parent = Earth
        Instance.new("UICorner", c).CornerRadius = UDim.new(0.45, 0)
    end
    addContinent(UDim2.fromScale(0.10, 0.16), UDim2.fromScale(0.42, 0.28), 18)
    addContinent(UDim2.fromScale(0.50, 0.44), UDim2.fromScale(0.40, 0.34), -14)
    addContinent(UDim2.fromScale(0.18, 0.65), UDim2.fromScale(0.28, 0.18), 10)

    for cl = 1, 2 do
        local Cloud = Instance.new("Frame")
        Cloud.Size = UDim2.fromScale(0.48, 0.10)
        Cloud.Position = UDim2.fromScale(-0.4, cl == 1 and 0.28 or 0.56)
        Cloud.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Cloud.BackgroundTransparency = 0.35
        Cloud.BorderSizePixel = 0
        Cloud.ZIndex = 205
        Cloud.Parent = Earth
        Instance.new("UICorner", Cloud).CornerRadius = UDim.new(1, 0)
        TweenService:Create(Cloud, TweenInfo.new(2.8 + cl, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
            Position = UDim2.fromScale(1.15, Cloud.Position.Y.Scale)
        }):Play()
    end

    -- Lua pequena
    local Moon = Instance.new("Frame")
    Moon.Size = UDim2.fromOffset(24, 24)
    Moon.AnchorPoint = Vector2.new(0.5, 0.5)
    Moon.Position = EarthPos + UDim2.fromOffset(earthSize * 0.65, -earthSize * 0.52)
    Moon.BackgroundColor3 = Color3.fromRGB(232, 236, 248)
    Moon.BorderSizePixel = 0
    Moon.ZIndex = 204
    Moon.Parent = LoadFrame
    Instance.new("UICorner", Moon).CornerRadius = UDim.new(1, 0)

    -- Meteoro com Cauda Flamejante
    local StartPos = UDim2.new(0.14, 0, 0.15, 0)
    local ImpactPos = UDim2.new(EarthPos.X.Scale - 0.04, 0, EarthPos.Y.Scale - 0.04, 0)

    local Meteor = Instance.new("Frame")
    Meteor.Size = UDim2.fromOffset(38, 38)
    Meteor.AnchorPoint = Vector2.new(0.5, 0.5)
    Meteor.Position = StartPos
    Meteor.BackgroundColor3 = Color3.fromRGB(255, 165, 25)
    Meteor.BorderSizePixel = 0
    Meteor.ZIndex = 214
    Meteor.Parent = LoadFrame
    Instance.new("UICorner", Meteor).CornerRadius = UDim.new(1, 0)

    -- Cauda alongada atrás do meteoro
    local FlameTail = Instance.new("Frame")
    FlameTail.Size = UDim2.fromOffset(90, 26)
    FlameTail.AnchorPoint = Vector2.new(1, 0.5)
    FlameTail.Position = UDim2.fromScale(0.35, 0.5)
    FlameTail.Rotation = 38
    FlameTail.BackgroundColor3 = Color3.fromRGB(255, 120, 20)
    FlameTail.BackgroundTransparency = 0.25
    FlameTail.BorderSizePixel = 0
    FlameTail.ZIndex = 213
    FlameTail.Parent = Meteor
    Instance.new("UICorner", FlameTail).CornerRadius = UDim.new(1, 0)
    local TailGrad = Instance.new("UIGradient")
    TailGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 0)
    })
    TailGrad.Parent = FlameTail

    local MeteorAura = Instance.new("UIStroke")
    MeteorAura.Color = Color3.fromRGB(255, 105, 25)
    MeteorAura.Thickness = 5
    MeteorAura.Transparency = 0.2
    MeteorAura.Parent = Meteor

    local RockCore = Instance.new("Frame")
    RockCore.Size = UDim2.fromScale(0.56, 0.56)
    RockCore.AnchorPoint = Vector2.new(0.5, 0.5)
    RockCore.Position = UDim2.fromScale(0.5, 0.5)
    RockCore.BackgroundColor3 = Color3.fromRGB(72, 34, 28)
    RockCore.BorderSizePixel = 0
    RockCore.ZIndex = 215
    RockCore.Parent = Meteor
    Instance.new("UICorner", RockCore).CornerRadius = UDim.new(1, 0)

    -- Card Glassmorphism de Progresso
    local HudCard = Instance.new("Frame")
    HudCard.Size = UDim2.new(0.88, 0, 0, 96)
    HudCard.AnchorPoint = Vector2.new(0.5, 1)
    HudCard.Position = UDim2.new(0.5, 0, 0.92, 0)
    HudCard.BackgroundColor3 = Color3.fromRGB(16, 20, 40)
    HudCard.BackgroundTransparency = 0.25
    HudCard.BorderSizePixel = 0
    HudCard.ZIndex = 218
    HudCard.Parent = LoadFrame
    Instance.new("UICorner", HudCard).CornerRadius = UDim.new(0, 12)
    local hSt = Instance.new("UIStroke")
    hSt.Color = Color3.fromRGB(80, 100, 190)
    hSt.Thickness = 1.2
    hSt.Transparency = 0.35
    hSt.Parent = HudCard
    local hudLimit = Instance.new("UISizeConstraint")
    hudLimit.MaxSize = Vector2.new(390, 96)
    hudLimit.Parent = HudCard

    local TitleLoad = Instance.new("TextLabel")
    TitleLoad.Size = UDim2.new(1, -24, 0, 26)
    TitleLoad.Position = UDim2.new(0, 12, 0, 10)
    TitleLoad.BackgroundTransparency = 1
    TitleLoad.Text = "☄️ COSMIC STUDIO HUB"
    TitleLoad.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLoad.Font = Enum.Font.GothamBlack
    TitleLoad.TextSize = IsPortrait and 16 or 19
    TitleLoad.ZIndex = 219
    TitleLoad.Parent = HudCard

    local StatusText = Instance.new("TextLabel")
    StatusText.Size = UDim2.new(0.75, -12, 0, 20)
    StatusText.Position = UDim2.new(0, 14, 0, 38)
    StatusText.BackgroundTransparency = 1
    StatusText.Text = "Preparando avatar 3D..."
    StatusText.TextColor3 = Color3.fromRGB(170, 205, 255)
    StatusText.Font = Enum.Font.GothamMedium
    StatusText.TextSize = 12
    StatusText.TextXAlignment = Enum.TextXAlignment.Left
    StatusText.ZIndex = 219
    StatusText.Parent = HudCard

    local PercentText = Instance.new("TextLabel")
    PercentText.Size = UDim2.new(0.25, -14, 0, 20)
    PercentText.Position = UDim2.new(0.75, 0, 0, 38)
    PercentText.BackgroundTransparency = 1
    PercentText.Text = "0%"
    PercentText.TextColor3 = Color3.fromRGB(255, 190, 70)
    PercentText.Font = Enum.Font.GothamBold
    PercentText.TextSize = 13
    PercentText.TextXAlignment = Enum.TextXAlignment.Right
    PercentText.ZIndex = 219
    PercentText.Parent = HudCard

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, -28, 0, 12)
    BarBg.Position = UDim2.new(0, 14, 0, 66)
    BarBg.BackgroundColor3 = Color3.fromRGB(12, 14, 30)
    BarBg.BorderSizePixel = 0
    BarBg.ZIndex = 219
    BarBg.Parent = HudCard
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(255, 140, 30)
    BarFill.BorderSizePixel = 0
    BarFill.ZIndex = 220
    BarFill.Parent = BarBg
    Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)
    local FillGrad = Instance.new("UIGradient")
    FillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(108, 92, 231)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 120, 40)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 225, 100))
    })
    FillGrad.Parent = BarFill

    local conn
    local function finishLoading()
        if done then return end
        done = true
        if conn then pcall(function() conn:Disconnect() end) end
        if LoadFrame and LoadFrame.Parent then LoadFrame:Destroy() end
        if onComplete then onComplete() end
    end
    SkipBtn.MouseButton1Click:Connect(finishLoading)

    local duration = 2.8
    local elapsed = 0
    local trailTimer = 0
    local impacting = false

    -- Failsafe absoluto: garante que a tela fecha mesmo se algo externo atrasar
    task.delay(duration + 1.5, function()
        if not done then finishLoading() end
    end)

    conn = RunService.RenderStepped:Connect(function(dt)
        if done or impacting then return end
        elapsed = math.min(elapsed + dt, duration)
        local t = elapsed / duration
        local alpha = math.pow(t, 1.45)
        local pct = math.floor(alpha * 100)

        Meteor.Position = UDim2.new(
            StartPos.X.Scale + (ImpactPos.X.Scale - StartPos.X.Scale) * alpha, 0,
            StartPos.Y.Scale + (ImpactPos.Y.Scale - StartPos.Y.Scale) * alpha, 0
        )
        local s = 38 + (alpha * 8)
        Meteor.Size = UDim2.fromOffset(s, s)
        BarFill.Size = UDim2.new(alpha, 0, 1, 0)
        PercentText.Text = pct .. "%"

        if pct < 30 then
            StatusText.Text = "Escaneando avatar R6/R15..."
        elseif pct < 65 then
            StatusText.Text = "Iniciando motor físico FE..."
        elseif pct < 92 then
            StatusText.Text = "Carregando Preview 3D..."
        else
            StatusText.Text = "IMPACTO IMINENTE!"
            StatusText.TextColor3 = Color3.fromRGB(255, 115, 95)
        end

        trailTimer = trailTimer + dt
        if trailTimer >= 0.025 then
            trailTimer = 0
            local ember = Instance.new("Frame")
            local es = math.random(10, 22)
            ember.Size = UDim2.fromOffset(es, es)
            ember.AnchorPoint = Vector2.new(0.5, 0.5)
            ember.Position = Meteor.Position + UDim2.fromOffset(math.random(-6, 6), math.random(-6, 6))
            ember.BackgroundColor3 = (math.random(1, 2) == 1) and Color3.fromRGB(255, 115, 25) or Color3.fromRGB(255, 210, 70)
            ember.BackgroundTransparency = 0.12
            ember.BorderSizePixel = 0
            ember.ZIndex = 212
            ember.Parent = LoadFrame
            Instance.new("UICorner", ember).CornerRadius = UDim.new(1, 0)

            local tw = TweenService:Create(ember, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(2, 2),
                BackgroundTransparency = 1
            })
            tw:Play()
            tw.Completed:Connect(function() ember:Destroy() end)
        end

        if t >= 1 then
            impacting = true
            conn:Disconnect()
            task.spawn(function()
                PercentText.Text = "100%"
                StatusText.Text = "IMPACTO CONCLUÍDO!"
                StatusText.TextColor3 = Color3.fromRGB(100, 255, 160)
                Meteor.Visible = false

                pcall(function()
                    for ring = 1, 2 do
                        local Sw = Instance.new("Frame")
                        Sw.Size = UDim2.fromOffset(20, 20)
                        Sw.AnchorPoint = Vector2.new(0.5, 0.5)
                        Sw.Position = ImpactPos
                        Sw.BackgroundTransparency = 1
                        Sw.ZIndex = 222 + ring
                        Sw.Parent = LoadFrame
                        Instance.new("UICorner", Sw).CornerRadius = UDim.new(1, 0)
                        local SwSt = Instance.new("UIStroke")
                        SwSt.Color = (ring == 1) and Color3.fromRGB(255, 195, 85) or Color3.fromRGB(110, 230, 255)
                        SwSt.Thickness = (ring == 1) and 8 or 5
                        SwSt.Parent = Sw
                        TweenService:Create(Sw, TweenInfo.new(0.5 + ring * 0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                            Size = UDim2.fromOffset(320 + ring * 120, 320 + ring * 120)
                        }):Play()
                        TweenService:Create(SwSt, TweenInfo.new(0.5 + ring * 0.15, Enum.EasingStyle.Quad), {
                            Transparency = 1, Thickness = 1
                        }):Play()
                    end

                    for d = 1, 14 do
                        local deb = Instance.new("Frame")
                        local ds = math.random(5, 10)
                        deb.Size = UDim2.fromOffset(ds, ds)
                        deb.AnchorPoint = Vector2.new(0.5, 0.5)
                        deb.Position = ImpactPos
                        deb.BackgroundColor3 = (d % 2 == 0) and Color3.fromRGB(255, 145, 45) or Color3.fromRGB(255, 225, 130)
                        deb.BorderSizePixel = 0
                        deb.ZIndex = 224
                        deb.Parent = LoadFrame
                        Instance.new("UICorner", deb).CornerRadius = UDim.new(1, 0)
                        local ang = math.rad(math.random(0, 360))
                        local dist = math.random(65, 155)
                        TweenService:Create(deb, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = ImpactPos + UDim2.fromOffset(math.cos(ang) * dist, math.sin(ang) * dist),
                            BackgroundTransparency = 1
                        }):Play()
                    end

                    local Flash = Instance.new("Frame")
                    Flash.Size = UDim2.fromScale(1, 1)
                    Flash.BackgroundColor3 = Color3.fromRGB(255, 228, 185)
                    Flash.BackgroundTransparency = 0.45
                    Flash.BorderSizePixel = 0
                    Flash.ZIndex = 226
                    Flash.Parent = LoadFrame
                    TweenService:Create(Flash, TweenInfo.new(0.45, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()

                    local Crater = Instance.new("Frame")
                    Crater.Size = UDim2.fromOffset(24, 24)
                    Crater.AnchorPoint = Vector2.new(0.5, 0.5)
                    Crater.Position = UDim2.fromScale(0.32, 0.35)
                    Crater.BackgroundColor3 = Color3.fromRGB(255, 95, 25)
                    Crater.BackgroundTransparency = 0.15
                    Crater.BorderSizePixel = 0
                    Crater.ZIndex = 206
                    Crater.Parent = Earth
                    Instance.new("UICorner", Crater).CornerRadius = UDim.new(1, 0)
                end)

                task.spawn(function()
                    for i = 1, 6 do
                        if not LoadFrame.Parent then break end
                        LoadFrame.Position = UDim2.fromOffset(math.random(-8, 8), math.random(-8, 8))
                        task.wait(0.03)
                    end
                    if LoadFrame.Parent then LoadFrame.Position = UDim2.fromScale(0, 0) end
                end)

                task.wait(0.6)
                if done then return end
                TweenService:Create(LoadFrame, TweenInfo.new(0.38, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
                for _, obj in ipairs(LoadFrame:GetDescendants()) do
                    if obj:IsA("GuiObject") then
                        pcall(function() TweenService:Create(obj, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play() end)
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                            pcall(function() TweenService:Create(obj, TweenInfo.new(0.3), {TextTransparency = 1}):Play() end)
                        end
                    elseif obj:IsA("UIStroke") then
                        pcall(function() TweenService:Create(obj, TweenInfo.new(0.3), {Transparency = 1}):Play() end)
                    end
                end
                task.wait(0.38)
                finishLoading()
            end)
        end
    end)
end

-- =========================================================================
-- 2. TOASTS & FUNÇÕES AUXILIARES R6/R15
-- =========================================================================
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(0, IsPortrait and 230 or 280, 1, -20)
ToastHolder.Position = UDim2.new(1, IsPortrait and -240 or -295, 0, 10)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 190
ToastHolder.Parent = ScreenGui

local ToastLayout = Instance.new("UIListLayout")
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.Padding = UDim.new(0, 6)
ToastLayout.Parent = ToastHolder

local function Notify(msg, accentColor)
    accentColor = accentColor or Color3.fromRGB(0, 210, 211)
    local Toast = Instance.new("Frame")
    Toast.Size = UDim2.new(1, 0, 0, 38)
    Toast.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
    Toast.BackgroundTransparency = 0.08
    Toast.BorderSizePixel = 0
    Toast.ZIndex = 191
    Toast.Parent = ToastHolder
    Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke")
    st.Color = accentColor
    st.Thickness = 1.4
    st.Parent = Toast

    local Strip = Instance.new("Frame")
    Strip.Size = UDim2.new(0, 4, 1, -10)
    Strip.Position = UDim2.new(0, 6, 0, 5)
    Strip.BackgroundColor3 = accentColor
    Strip.BorderSizePixel = 0
    Strip.ZIndex = 192
    Strip.Parent = Toast
    Instance.new("UICorner", Strip).CornerRadius = UDim.new(1, 0)

    local Txt = Instance.new("TextLabel")
    Txt.Size = UDim2.new(1, -20, 1, 0)
    Txt.Position = UDim2.new(0, 15, 0, 0)
    Txt.BackgroundTransparency = 1
    Txt.Text = msg
    Txt.TextColor3 = Color3.fromRGB(245, 248, 255)
    Txt.Font = Enum.Font.GothamMedium
    Txt.TextSize = 11
    Txt.TextWrapped = true
    Txt.TextXAlignment = Enum.TextXAlignment.Left
    Txt.ZIndex = 192
    Txt.Parent = Toast

    task.delay(2.3, function()
        if Toast.Parent then
            TweenService:Create(Toast, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
            TweenService:Create(Txt, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
            TweenService:Create(st, TweenInfo.new(0.25), {Transparency = 1}):Play()
            task.wait(0.26)
            Toast:Destroy()
        end
    end)
end

local function IsR15(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return hum and hum.RigType == Enum.HumanoidRigType.R15
end

local function GetBonePart(char, boneKey)
    if not char then return nil end
    if boneKey == "Head" then
        return char:FindFirstChild("Head")
    elseif boneKey == "Torso" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    elseif boneKey == "RightHand" then
        return char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    elseif boneKey == "LeftHand" then
        return char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
    elseif boneKey == "RightFoot" then
        return char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Leg")
    else
        return char:FindFirstChild("HumanoidRootPart")
    end
end

-- =========================================================================
-- 3. MOTOR FE PHYSICS PARA CABELOS, CHAPÉUS E ACESSÓRIOS
-- =========================================================================
local ControlledAccessories = {}
local ActiveHandles = {}
local SelectedAccName = nil

pcall(function() settings().Physics.AllowSleep = false end)

local NetlessConn = RunService.Heartbeat:Connect(function()
    pcall(function()
        if sethiddenproperty then sethiddenproperty(LocalPlayer, "SimulationRadius", 9e9) end
    end)
    for handle, _ in pairs(ActiveHandles) do
        if handle and handle.Parent then
            handle.AssemblyLinearVelocity = Vector3.new(0, 26.5, 0)
        else
            ActiveHandles[handle] = nil
        end
    end
end)

local function ApplyAccessoryTransform(data)
    if not data or not data.TargetAtt then return end
    data.TargetAtt.CFrame = CFrame.new(data.Offset) * CFrame.Angles(
        math.rad(data.Rotation.X),
        math.rad(data.Rotation.Y),
        math.rad(data.Rotation.Z)
    )
end

local function ConvertToPhysics(acc)
    if ControlledAccessories[acc.Name] and ControlledAccessories[acc.Name].Accessory == acc then
        return ControlledAccessories[acc.Name]
    end
    local char, _, root = getChar()
    local handle = acc:FindFirstChild("Handle") or acc:FindFirstChildWhichIsA("BasePart")
    if not handle then return nil end

    -- Remove soldas em QUALQUER lugar do personagem conectadas a este cabelo/chapéu (inclusive na Head!)
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("Weld") or obj:IsA("WeldConstraint") or obj:IsA("Motor6D") then
            if obj.Part0 == handle or obj.Part1 == handle or obj:IsDescendantOf(acc) then
                obj:Destroy()
            end
        end
    end

    handle.CanCollide = false
    handle.Massless = true
    handle.Anchored = false

    local att0 = handle:FindFirstChild("Cosmic_Att0") or Instance.new("Attachment", handle)
    att0.Name = "Cosmic_Att0"

    local att1 = root:FindFirstChild("Cosmic_Target_" .. acc.Name) or Instance.new("Attachment", root)
    att1.Name = "Cosmic_Target_" .. acc.Name

    local ap = handle:FindFirstChild("Cosmic_AlignPos") or Instance.new("AlignPosition", handle)
    ap.Name = "Cosmic_AlignPos"
    ap.Attachment0 = att0
    ap.Attachment1 = att1
    ap.MaxForce = 9e9
    ap.Responsiveness = 200
    ap.RigidityEnabled = false
    ap.ReactionForceEnabled = false

    local ao = handle:FindFirstChild("Cosmic_AlignOrient") or Instance.new("AlignOrientation", handle)
    ao.Name = "Cosmic_AlignOrient"
    ao.Attachment0 = att0
    ao.Attachment1 = att1
    ao.MaxTorque = 9e9
    ao.Responsiveness = 200
    ao.RigidityEnabled = false
    ao.ReactionForceEnabled = false

    ActiveHandles[handle] = true

    ControlledAccessories[acc.Name] = {
        Accessory = acc,
        Handle = handle,
        TargetAtt = att1,
        BoneKey = "Head",
        Offset = Vector3.new(0, 0.3, 0),
        Rotation = Vector3.new(0, 0, 0),
        Orbiting = false
    }

    local head = GetBonePart(char, "Head")
    if head then att1.Parent = head end
    ApplyAccessoryTransform(ControlledAccessories[acc.Name])

    return ControlledAccessories[acc.Name]
end

-- =========================================================================
-- 4. STUDIO HUB UI RESPONSIVO + BOTÃO DE MINIMIZAR + PREVIEW 3D
-- =========================================================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainStudioHub"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.49, 0)
MainFrame.Size = UDim2.fromOffset(HubWidth, HubHeight)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 15, 26)
MainFrame.BackgroundTransparency = 0.03
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(108, 92, 231)
MainStroke.Thickness = 1.6
MainStroke.Transparency = 0.2
MainStroke.Parent = MainFrame

-- Pílula Flutuante de Minimizado (Fácil de tocar no celular!)
local FloatingPill = Instance.new("TextButton")
FloatingPill.Name = "FloatingMinimizePill"
FloatingPill.Size = UDim2.fromOffset(118, 36)
FloatingPill.Position = UDim2.new(0.04, 0, 0.12, 0)
FloatingPill.BackgroundColor3 = Color3.fromRGB(18, 22, 42)
FloatingPill.Text = "☄️ Abrir Hub"
FloatingPill.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingPill.Font = Enum.Font.GothamBold
FloatingPill.TextSize = 12
FloatingPill.Visible = false
FloatingPill.ZIndex = 180
FloatingPill.Parent = ScreenGui
Instance.new("UICorner", FloatingPill).CornerRadius = UDim.new(1, 0)
local PillStroke = Instance.new("UIStroke")
PillStroke.Color = Color3.fromRGB(0, 210, 211)
PillStroke.Thickness = 1.8
PillStroke.Parent = FloatingPill

local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos, moved
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 5 then moved = true end
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    return function() return moved end
end

-- Header Superior
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
MakeDraggable(TopBar, MainFrame)
local didDragPill = MakeDraggable(FloatingPill, FloatingPill)

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.new(1, -155, 1, 0)
HubTitle.Position = UDim2.new(0, 12, 0, 0)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "☄️ COSMIC STUDIO"
HubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HubTitle.Font = Enum.Font.GothamBlack
HubTitle.TextSize = 13
HubTitle.TextXAlignment = Enum.TextXAlignment.Left
HubTitle.Parent = TopBar

local RigBadge = Instance.new("TextLabel")
RigBadge.Size = UDim2.fromOffset(36, 22)
RigBadge.Position = UDim2.new(1, -138, 0, 9)
RigBadge.BackgroundColor3 = Color3.fromRGB(32, 38, 66)
RigBadge.Text = "R15"
RigBadge.TextColor3 = Color3.fromRGB(0, 210, 211)
RigBadge.Font = Enum.Font.GothamBold
RigBadge.TextSize = 10
RigBadge.Parent = TopBar
Instance.new("UICorner", RigBadge).CornerRadius = UDim.new(0, 6)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(58, 26)
MinBtn.Position = UDim2.new(1, -96, 0, 7)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 95)
MinBtn.Text = "— Min"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 11
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(28, 26)
CloseBtn.Position = UDim2.new(1, -34, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(205, 55, 70)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingPill.Visible = true
end)
FloatingPill.MouseButton1Click:Connect(function()
    if didDragPill() then return end
    FloatingPill.Visible = false
    MainFrame.Visible = true
end)
CloseBtn.MouseButton1Click:Connect(function()
    if NetlessConn then NetlessConn:Disconnect() end
    ScreenGui:Destroy()
end)

-- =========================================================================
-- PAINEL DE PREVIEW 3D DO PERSONAGEM
-- =========================================================================
local PvHeight = IsPortrait and 138 or (HubHeight - 54)
local PvWidth = IsPortrait and (HubWidth - 16) or (IsShortLandscape and 180 or 230)

local PreviewPanel = Instance.new("Frame")
PreviewPanel.Size = UDim2.fromOffset(PvWidth, PvHeight)
PreviewPanel.Position = UDim2.new(0, 8, 0, 46)
PreviewPanel.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
PreviewPanel.BorderSizePixel = 0
PreviewPanel.ClipsDescendants = true
PreviewPanel.Parent = MainFrame
Instance.new("UICorner", PreviewPanel).CornerRadius = UDim.new(0, 10)
local PvStroke = Instance.new("UIStroke")
PvStroke.Color = Color3.fromRGB(48, 58, 100)
PvStroke.Thickness = 1.2
PvStroke.Parent = PreviewPanel

local ViewportFrame = Instance.new("ViewportFrame")
ViewportFrame.Size = UDim2.fromScale(1, 1)
ViewportFrame.BackgroundTransparency = 1
ViewportFrame.Ambient = Color3.fromRGB(195, 205, 230)
ViewportFrame.LightColor = Color3.fromRGB(255, 255, 255)
ViewportFrame.LightDirection = Vector3.new(-1, -1, 1)
ViewportFrame.Parent = PreviewPanel

local WorldModel = Instance.new("WorldModel")
WorldModel.Parent = ViewportFrame

local PvCamera = Instance.new("Camera")
PvCamera.FieldOfView = 45
PvCamera.Parent = ViewportFrame
ViewportFrame.CurrentCamera = PvCamera

local DragHint = Instance.new("TextLabel")
DragHint.Size = UDim2.new(1, -10, 0, 18)
DragHint.Position = UDim2.new(0, 5, 1, -20)
DragHint.BackgroundTransparency = 1
DragHint.Text = "↔ Arraste p/ girar 360°"
DragHint.TextColor3 = Color3.fromRGB(145, 165, 210)
DragHint.Font = Enum.Font.GothamMedium
DragHint.TextSize = 10
DragHint.Parent = PreviewPanel

local RefreshPvBtn = Instance.new("TextButton")
RefreshPvBtn.Size = UDim2.fromOffset(72, 22)
RefreshPvBtn.Position = UDim2.new(1, -78, 0, 6)
RefreshPvBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 66)
RefreshPvBtn.BackgroundTransparency = 0.2
RefreshPvBtn.Text = "🔄 Avatar"
RefreshPvBtn.TextColor3 = Color3.fromRGB(235, 240, 255)
RefreshPvBtn.Font = Enum.Font.GothamBold
RefreshPvBtn.TextSize = 10
RefreshPvBtn.Parent = PreviewPanel
Instance.new("UICorner", RefreshPvBtn).CornerRadius = UDim.new(0, 6)

local PreviewYaw = 0
local PreviewZoom = IsPortrait and 6.0 or 6.5
local PvDragging, PvLastX = false, 0

ViewportFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        PvDragging = true
        PvLastX = input.Position.X
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then PvDragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if PvDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local dx = input.Position.X - PvLastX
        PvLastX = input.Position.X
        PreviewYaw = PreviewYaw - (dx * 0.016)
    end
end)

local PreviewClone = nil
local PreviewJointOrigC0 = {}

local function RebuildCharacterPreview()
    if PreviewClone then PreviewClone:Destroy(); PreviewClone = nil end
    for _, old in ipairs(WorldModel:GetChildren()) do
        if old:IsA("Model") or old:IsA("BasePart") then old:Destroy() end
    end
    PreviewJointOrigC0 = {}

    local char = getChar()
    RigBadge.Text = IsR15(char) and "R15" or "R6"

    pcall(function()
        local prevArch = char.Archivable
        char.Archivable = true
        local clone = char:Clone()
        char.Archivable = prevArch
        if not clone then return end

        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") or d:IsA("ForceField") then
                d:Destroy()
            elseif d:IsA("AlignPosition") or d:IsA("AlignOrientation") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.CanCollide = false
            elseif d:IsA("Motor6D") then
                PreviewJointOrigC0[d] = d.C0
            end
        end

        local hum = clone:FindFirstChildOfClass("Humanoid")
        if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end

        local root = clone:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored = true end

        for _, acc in ipairs(clone:GetChildren()) do
            if acc:IsA("Accoutrement") then
                local h = acc:FindFirstChild("Handle") or acc:FindFirstChildWhichIsA("BasePart")
                if h then
                    for _, w in ipairs(clone:GetDescendants()) do
                        if (w:IsA("Weld") or w:IsA("WeldConstraint")) and (w.Part0 == h or w.Part1 == h) then
                            w:Destroy()
                        end
                    end
                    h.Anchored = true
                end
            end
        end

        clone.Parent = WorldModel
        clone:PivotTo(CFrame.new(0, 0, 0))
        PreviewClone = clone

        local ped = Instance.new("Part")
        ped.Size = Vector3.new(4.2, 0.2, 4.2)
        ped.Shape = Enum.PartType.Cylinder
        ped.Orientation = Vector3.new(0, 0, 90)
        ped.Color = Color3.fromRGB(0, 210, 211)
        ped.Material = Enum.Material.Neon
        ped.Transparency = 0.45
        ped.Anchored = true
        ped.Position = Vector3.new(0, -3.1, 0)
        ped.Parent = WorldModel
    end)
end

RefreshPvBtn.MouseButton1Click:Connect(function()
    RebuildCharacterPreview()
    Notify("Preview 3D atualizado!", Color3.fromRGB(0, 210, 211))
end)

-- =========================================================================
-- PAINEL DE CONTROLES & ABAS
-- =========================================================================
local RightPanel = Instance.new("Frame")
if IsPortrait then
    RightPanel.Size = UDim2.fromOffset(HubWidth - 16, HubHeight - (46 + PvHeight + 12))
    RightPanel.Position = UDim2.new(0, 8, 0, 46 + PvHeight + 6)
else
    RightPanel.Size = UDim2.fromOffset(HubWidth - (PvWidth + 24), HubHeight - 54)
    RightPanel.Position = UDim2.new(0, PvWidth + 16, 0, 46)
end
RightPanel.BackgroundTransparency = 1
RightPanel.Parent = MainFrame

local TabRow = Instance.new("Frame")
TabRow.Size = UDim2.new(1, 0, 0, 32)
TabRow.BackgroundTransparency = 1
TabRow.Parent = RightPanel
local TRLayout = Instance.new("UIListLayout")
TRLayout.FillDirection = Enum.FillDirection.Horizontal
TRLayout.Padding = UDim.new(0, 6)
TRLayout.Parent = TabRow

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, 0, 1, -38)
PagesHolder.Position = UDim2.new(0, 0, 0, 38)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = RightPanel

local Tabs, TabPages = {}, {}

local function CreateTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.32, 0, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(24, 28, 46)
    btn.Text = icon .. " " .. name
    btn.TextColor3 = Color3.fromRGB(165, 175, 205)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = IsPortrait and 11 or 12
    btn.Parent = TabRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(108, 92, 231)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = PagesHolder

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 7)
    lay.Parent = page

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(TabPages) do p.Visible = false end
        for _, b in pairs(Tabs) do
            TweenService:Create(b, TweenInfo.new(0.18), {
                BackgroundColor3 = Color3.fromRGB(24, 28, 46),
                TextColor3 = Color3.fromRGB(165, 175, 205)
            }):Play()
        end
        page.Visible = true
        TweenService:Create(btn, TweenInfo.new(0.18), {
            BackgroundColor3 = Color3.fromRGB(108, 92, 231),
            TextColor3 = Color3.fromRGB(255, 255, 255)
        }):Play()
    end)

    table.insert(Tabs, btn)
    TabPages[name] = page
    return page, btn
end

local AccPage, FirstTabBtn = CreateTab("Itens", "🎩")
local BodyPage = CreateTab("Corpo", "🧍")
local PhysPage = CreateTab("Física", "⚡")

AccPage.Visible = true
FirstTabBtn.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
FirstTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

-- =========================================================================
-- ABA 1: ITENS & CABELOS (LISTA DIRETA SEM BUGS + POSICIONADOR FE)
-- =========================================================================
local RefreshItemsBtn = Instance.new("TextButton")
RefreshItemsBtn.Size = UDim2.new(1, -6, 0, 32)
RefreshItemsBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 66)
RefreshItemsBtn.Text = "🔄 Atualizar Meus Cabelos / Chapéus"
RefreshItemsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RefreshItemsBtn.Font = Enum.Font.GothamBold
RefreshItemsBtn.TextSize = 11
RefreshItemsBtn.Parent = AccPage
Instance.new("UICorner", RefreshItemsBtn).CornerRadius = UDim.new(0, 7)

local ItemsBar = Instance.new("ScrollingFrame")
ItemsBar.Size = UDim2.new(1, -6, 0, 68)
ItemsBar.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
ItemsBar.BorderSizePixel = 0
ItemsBar.ScrollingDirection = Enum.ScrollingDirection.X
ItemsBar.ScrollBarThickness = 3
ItemsBar.AutomaticCanvasSize = Enum.AutomaticSize.X
ItemsBar.CanvasSize = UDim2.new(0, 0, 0, 0)
ItemsBar.Parent = AccPage
Instance.new("UICorner", ItemsBar).CornerRadius = UDim.new(0, 8)
local ItemsLayout = Instance.new("UIListLayout")
ItemsLayout.FillDirection = Enum.FillDirection.Horizontal
ItemsLayout.Padding = UDim.new(0, 6)
ItemsLayout.Parent = ItemsBar
local ItemsPad = Instance.new("UIPadding")
ItemsPad.PaddingLeft = UDim.new(0, 6)
ItemsPad.PaddingTop = UDim.new(0, 6)
ItemsPad.Parent = ItemsBar

local SelectedLabel = Instance.new("TextLabel")
SelectedLabel.Size = UDim2.new(1, -6, 0, 20)
SelectedLabel.BackgroundTransparency = 1
SelectedLabel.Text = "Toque em um item acima para editar"
SelectedLabel.TextColor3 = Color3.fromRGB(0, 210, 211)
SelectedLabel.Font = Enum.Font.GothamBold
SelectedLabel.TextSize = 11
SelectedLabel.Parent = AccPage

local ItemChipBtns = {}

local function PopulateAccessoryBar()
    for _, c in ipairs(ItemsBar:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    ItemChipBtns = {}

    local char = getChar()
    local count = 0
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Accoutrement") and (item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart")) then
            count = count + 1
            local chip = Instance.new("TextButton")
            chip.Size = UDim2.fromOffset(125, 54)
            chip.BackgroundColor3 = (SelectedAccName == item.Name) and Color3.fromRGB(108, 92, 231) or Color3.fromRGB(28, 33, 55)
            chip.Text = ""
            chip.Parent = ItemsBar
            Instance.new("UICorner", chip).CornerRadius = UDim.new(0, 7)

            local txt = Instance.new("TextLabel")
            txt.Size = UDim2.new(1, -10, 1, -6)
            txt.Position = UDim2.new(0, 5, 0, 3)
            txt.BackgroundTransparency = 1
            txt.Text = "📌 " .. item.Name
            txt.TextColor3 = Color3.fromRGB(240, 245, 255)
            txt.Font = Enum.Font.GothamSemibold
            txt.TextSize = 11
            txt.TextWrapped = true
            txt.Parent = chip

            ItemChipBtns[item.Name] = chip

            chip.MouseButton1Click:Connect(function()
                local data = ConvertToPhysics(item)
                if data then
                    SelectedAccName = item.Name
                    SelectedLabel.Text = "Editando: " .. item.Name .. " (Visível p/ Todos)"
                    for name, b in pairs(ItemChipBtns) do
                        b.BackgroundColor3 = (name == item.Name) and Color3.fromRGB(108, 92, 231) or Color3.fromRGB(28, 33, 55)
                    end
                    Notify("Selecionado: " .. item.Name, Color3.fromRGB(46, 204, 113))
                else
                    Notify("Erro ao soltar este item.", Color3.fromRGB(255, 90, 90))
                end
            end)
        end
    end
    if count == 0 then
        SelectedLabel.Text = "Nenhum chapéu/cabelo encontrado no avatar!"
    end
end

RefreshItemsBtn.MouseButton1Click:Connect(PopulateAccessoryBar)

-- Onde prender o acessório
local BoneRow = Instance.new("Frame")
BoneRow.Size = UDim2.new(1, -6, 0, 62)
BoneRow.BackgroundTransparency = 1
BoneRow.Parent = AccPage
local BoneGrid = Instance.new("UIGridLayout")
BoneGrid.CellSize = UDim2.new(0.315, 0, 0, 27)
BoneGrid.CellPadding = UDim2.new(0.02, 0, 0, 5)
BoneGrid.Parent = BoneRow

local BoneBtns = {}
for _, bone in ipairs({
    {label = "Cabeça", key = "Head"},
    {label = "Torso", key = "Torso"},
    {label = "Mão Dir.", key = "RightHand"},
    {label = "Mão Esq.", key = "LeftHand"},
    {label = "Pé Dir.", key = "RightFoot"},
    {label = "Centro", key = "Root"}
}) do
    local bb = Instance.new("TextButton")
    bb.BackgroundColor3 = (bone.key == "Head") and Color3.fromRGB(0, 180, 160) or Color3.fromRGB(26, 30, 50)
    bb.Text = bone.label
    bb.TextColor3 = Color3.fromRGB(255, 255, 255)
    bb.Font = Enum.Font.GothamBold
    bb.TextSize = 11
    bb.Parent = BoneRow
    Instance.new("UICorner", bb).CornerRadius = UDim.new(0, 6)
    BoneBtns[bone.key] = bb

    bb.MouseButton1Click:Connect(function()
        local data = SelectedAccName and ControlledAccessories[SelectedAccName]
        if not data then Notify("Toque em um item acima primeiro!", Color3.fromRGB(255, 180, 60)) return end
        for _, other in pairs(BoneBtns) do other.BackgroundColor3 = Color3.fromRGB(26, 30, 50) end
        bb.BackgroundColor3 = Color3.fromRGB(0, 180, 160)

        local char = getChar()
        local targetPart = GetBonePart(char, bone.key)
        if targetPart and data.TargetAtt then
            data.Orbiting = false
            data.BoneKey = bone.key
            data.Offset = Vector3.new(0, 0, 0)
            data.TargetAtt.Parent = targetPart
            ApplyAccessoryTransform(data)
            Notify("Preso em: " .. bone.label, Color3.fromRGB(0, 210, 211))
        end
    end)
end

-- Controles X/Y/Z e Rotação do Item
local function CreateAccControl(labelText, axisKey, stepS, stepB, isRot)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
    row.Parent = AccPage
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.40, 0, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText .. ": 0"
    lbl.TextColor3 = Color3.fromRGB(235, 240, 255)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local function mk(txt, xS, col, delta)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.135, 0, 0, 22)
        b.Position = UDim2.new(xS, 0, 0, 5)
        b.BackgroundColor3 = col
        b.Text = txt
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.Parent = row
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
        b.MouseButton1Click:Connect(function()
            local data = SelectedAccName and ControlledAccessories[SelectedAccName]
            if not data then Notify("Selecione um item acima!", Color3.fromRGB(255, 180, 60)) return end
            data.Orbiting = false
            if isRot then
                local r = data.Rotation
                if axisKey == "RX" then data.Rotation = Vector3.new(r.X + delta, r.Y, r.Z)
                elseif axisKey == "RY" then data.Rotation = Vector3.new(r.X, r.Y + delta, r.Z)
                elseif axisKey == "RZ" then data.Rotation = Vector3.new(r.X, r.Y, r.Z + delta) end
                local v = (axisKey == "RX" and data.Rotation.X) or (axisKey == "RY" and data.Rotation.Y) or data.Rotation.Z
                lbl.Text = labelText .. ": " .. tostring(v) .. "°"
            else
                local o = data.Offset
                if axisKey == "X" then data.Offset = Vector3.new(o.X + delta, o.Y, o.Z)
                elseif axisKey == "Y" then data.Offset = Vector3.new(o.X, o.Y + delta, o.Z)
                elseif axisKey == "Z" then data.Offset = Vector3.new(o.X, o.Y, o.Z + delta) end
                local v = (axisKey == "X" and data.Offset.X) or (axisKey == "Y" and data.Offset.Y) or data.Offset.Z
                lbl.Text = labelText .. ": " .. string.format("%.1f", v)
            end
            ApplyAccessoryTransform(data)
        end)
    end
    mk("-" .. stepB, 0.41, Color3.fromRGB(45, 50, 75), -stepB)
    mk("-" .. stepS, 0.555, Color3.fromRGB(36, 40, 62), -stepS)
    mk("+" .. stepS, 0.70, Color3.fromRGB(72, 65, 165), stepS)
    mk("+" .. stepB, 0.845, Color3.fromRGB(108, 92, 231), stepB)
end

CreateAccControl("Pos X", "X", 0.2, 1, false)
CreateAccControl("Pos Y", "Y", 0.2, 1, false)
CreateAccControl("Pos Z", "Z", 0.2, 1, false)
CreateAccControl("Girar X", "RX", 15, 45, true)
CreateAccControl("Girar Y", "RY", 15, 45, true)
CreateAccControl("Girar Z", "RZ", 15, 45, true)

local function CreateButton(parent, text, color, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 32)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(cb)
    return b
end

CreateButton(AccPage, "🪐 Órbita Cósmica (Girar ao redor)", Color3.fromRGB(108, 92, 231), function()
    local data = SelectedAccName and ControlledAccessories[SelectedAccName]
    if not data then Notify("Selecione um item acima!", Color3.fromRGB(255, 180, 60)) return end
    local _, _, root = getChar()
    data.BoneKey = "Root"
    data.TargetAtt.Parent = root
    data.Orbiting = not data.Orbiting
    Notify(data.Orbiting and "Órbita ativada!" or "Órbita pausada.", Color3.fromRGB(0, 210, 211))
end)

-- =========================================================================
-- ABA 2: MEXER O CORPO LIVREMENTE (SEM PRECISAR DE ACESSÓRIO - R6 & R15)
-- =========================================================================
local LimbRotations = {
    Head = Vector3.new(0, 0, 0),
    Torso = Vector3.new(0, 0, 0),
    RightArm = Vector3.new(0, 0, 0),
    LeftArm = Vector3.new(0, 0, 0),
    RightLeg = Vector3.new(0, 0, 0),
    LeftLeg = Vector3.new(0, 0, 0)
}
local SelectedLimb = "RightArm"

local LimbJointMap = {
    R6 = {
        Head = "Neck",
        Torso = "RootJoint",
        RightArm = "Right Shoulder",
        LeftArm = "Left Shoulder",
        RightLeg = "Right Hip",
        LeftLeg = "Left Hip"
    },
    R15 = {
        Head = "Neck",
        Torso = "Waist",
        RightArm = "RightShoulder",
        LeftArm = "LeftShoulder",
        RightLeg = "RightHip",
        LeftLeg = "LeftHip"
    }
}

local BodyNote = Instance.new("TextLabel")
BodyNote.Size = UDim2.new(1, -6, 0, 18)
BodyNote.BackgroundTransparency = 1
BodyNote.Text = "🧍 Selecione a parte do corpo para mover:"
BodyNote.TextColor3 = Color3.fromRGB(190, 205, 240)
BodyNote.Font = Enum.Font.GothamSemibold
BodyNote.TextSize = 11
BodyNote.TextXAlignment = Enum.TextXAlignment.Left
BodyNote.Parent = BodyPage

local LimbGridHolder = Instance.new("Frame")
LimbGridHolder.Size = UDim2.new(1, -6, 0, 62)
LimbGridHolder.BackgroundTransparency = 1
LimbGridHolder.Parent = BodyPage
local LGrid = Instance.new("UIGridLayout")
LGrid.CellSize = UDim2.new(0.315, 0, 0, 27)
LGrid.CellPadding = UDim2.new(0.02, 0, 0, 5)
LGrid.Parent = LimbGridHolder

local LimbBtns = {}
local LimbAxisLabels = {}

local function RefreshLimbLabels()
    local r = LimbRotations[SelectedLimb]
    if LimbAxisLabels.X then LimbAxisLabels.X.Text = "Eixo X: " .. r.X .. "°" end
    if LimbAxisLabels.Y then LimbAxisLabels.Y.Text = "Eixo Y: " .. r.Y .. "°" end
    if LimbAxisLabels.Z then LimbAxisLabels.Z.Text = "Eixo Z: " .. r.Z .. "°" end
end

local function SyncPreviewBodyJoints()
    if not PreviewClone then return end
    local rigKey = IsR15(PreviewClone) and "R15" or "R6"
    local map = LimbJointMap[rigKey]
    for m6d, origC0 in pairs(PreviewJointOrigC0) do
        if m6d and m6d.Parent then
            local applied = CFrame.new()
            for limbKey, jName in pairs(map) do
                if m6d.Name == jName then
                    local r = LimbRotations[limbKey]
                    applied = CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
                    break
                end
            end
            m6d.C0 = origC0 * applied
        end
    end
end

for _, lb in ipairs({
    {label = "Cabeça", key = "Head"},
    {label = "Torso", key = "Torso"},
    {label = "Braço Dir.", key = "RightArm"},
    {label = "Braço Esq.", key = "LeftArm"},
    {label = "Perna Dir.", key = "RightLeg"},
    {label = "Perna Esq.", key = "LeftLeg"}
}) do
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = (lb.key == SelectedLimb) and Color3.fromRGB(108, 92, 231) or Color3.fromRGB(26, 30, 50)
    b.Text = lb.label
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = LimbGridHolder
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    LimbBtns[lb.key] = b

    b.MouseButton1Click:Connect(function()
        SelectedLimb = lb.key
        for k, btn in pairs(LimbBtns) do
            btn.BackgroundColor3 = (k == SelectedLimb) and Color3.fromRGB(108, 92, 231) or Color3.fromRGB(26, 30, 50)
        end
        RefreshLimbLabels()
    end)
end

local function CreateLimbRotControl(axis)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
    row.Parent = BodyPage
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.40, 0, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Eixo " .. axis .. ": 0°"
    lbl.TextColor3 = Color3.fromRGB(235, 240, 255)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    LimbAxisLabels[axis] = lbl

    local function mk(txt, xS, col, delta)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.135, 0, 0, 22)
        btn.Position = UDim2.new(xS, 0, 0, 5)
        btn.BackgroundColor3 = col
        btn.Text = txt
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 10
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        btn.MouseButton1Click:Connect(function()
            local r = LimbRotations[SelectedLimb]
            if axis == "X" then LimbRotations[SelectedLimb] = Vector3.new(r.X + delta, r.Y, r.Z)
            elseif axis == "Y" then LimbRotations[SelectedLimb] = Vector3.new(r.X, r.Y + delta, r.Z)
            elseif axis == "Z" then LimbRotations[SelectedLimb] = Vector3.new(r.X, r.Y, r.Z + delta) end
            RefreshLimbLabels()
            SyncPreviewBodyJoints()
        end)
    end
    mk("-45", 0.41, Color3.fromRGB(45, 50, 75), -45)
    mk("-15", 0.555, Color3.fromRGB(36, 40, 62), -15)
    mk("+15", 0.70, Color3.fromRGB(0, 145, 145), 15)
    mk("+45", 0.845, Color3.fromRGB(0, 185, 175), 45)
end

CreateLimbRotControl("X")
CreateLimbRotControl("Y")
CreateLimbRotControl("Z")

-- Aplica no personagem real em PreSimulation (depois do Animator para nunca ser sobrescrito!)
local PoseSignal = RunService.PreSimulation or RunService.Stepped
PoseSignal:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hasAny = false
    for _, v in pairs(LimbRotations) do
        if v.Magnitude > 0.01 then hasAny = true break end
    end
    if not hasAny then return end

    local rigKey = IsR15(char) and "R15" or "R6"
    local map = LimbJointMap[rigKey]
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") then
            for limbKey, jName in pairs(map) do
                if d.Name == jName then
                    local r = LimbRotations[limbKey]
                    if r.Magnitude > 0.01 then
                        d.Transform = CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
                    end
                    break
                end
            end
        end
    end
end)

-- Poses Prontas Rápidas
CreateButton(BodyPage, "🧍 Pose T-Pose", Color3.fromRGB(108, 92, 231), function()
    local char = getChar()
    if IsR15(char) then
        LimbRotations.RightArm = Vector3.new(0, 0, 88)
        LimbRotations.LeftArm = Vector3.new(0, 0, -88)
    else
        LimbRotations.RightArm = Vector3.new(0, 0, 90)
        LimbRotations.LeftArm = Vector3.new(0, 0, -90)
    end
    RefreshLimbLabels()
    SyncPreviewBodyJoints()
    Notify("T-Pose aplicada!", Color3.fromRGB(0, 210, 211))
end)

CreateButton(BodyPage, "🙌 Braços para o Alto", Color3.fromRGB(0, 168, 255), function()
    local char = getChar()
    if IsR15(char) then
        LimbRotations.RightArm = Vector3.new(0, 0, 170)
        LimbRotations.LeftArm = Vector3.new(0, 0, -170)
    else
        LimbRotations.RightArm = Vector3.new(0, 0, 175)
        LimbRotations.LeftArm = Vector3.new(0, 0, -175)
    end
    RefreshLimbLabels()
    SyncPreviewBodyJoints()
    Notify("Braços levantados!", Color3.fromRGB(0, 210, 211))
end)

CreateButton(BodyPage, "🔄 Resetar Corpo (Normal)", Color3.fromRGB(52, 73, 94), function()
    for k in pairs(LimbRotations) do LimbRotations[k] = Vector3.new(0, 0, 0) end
    RefreshLimbLabels()
    SyncPreviewBodyJoints()
    Notify("Corpo resetado!", Color3.fromRGB(255, 180, 60))
end)

-- =========================================================================
-- ABA 3: FÍSICA FE DO CORPO (TODO MUNDO VÊ NO SERVIDOR)
-- =========================================================================
local SpinActive, FloatActive = false, false

CreateButton(PhysPage, "🌪️ Super Giro Físico (Spinbot FE)", Color3.fromRGB(231, 76, 60), function()
    local _, _, root = getChar()
    SpinActive = not SpinActive
    local old = root:FindFirstChild("Cosmic_Spin")
    if old then old:Destroy() end
    if SpinActive then
        local bav = Instance.new("BodyAngularVelocity")
        bav.Name = "Cosmic_Spin"
        bav.MaxTorque = Vector3.new(0, math.huge, 0)
        bav.AngularVelocity = Vector3.new(0, 38, 0)
        bav.Parent = root
        Notify("Spinbot FE ativado!", Color3.fromRGB(231, 76, 60))
    else
        Notify("Spinbot desativado.", Color3.fromRGB(255, 180, 60))
    end
end)

CreateButton(PhysPage, "🪂 Levitar no Ar (Float FE)", Color3.fromRGB(142, 68, 173), function()
    local _, _, root = getChar()
    FloatActive = not FloatActive
    local old = root:FindFirstChild("Cosmic_Float")
    if old then old:Destroy() end
    if FloatActive then
        local bp = Instance.new("BodyPosition")
        bp.Name = "Cosmic_Float"
        bp.MaxForce = Vector3.new(0, math.huge, 0)
        bp.Position = root.Position + Vector3.new(0, 7, 0)
        bp.Parent = root
        Notify("Levitação FE ativada!", Color3.fromRGB(155, 89, 182))
    else
        Notify("Levitação desativada.", Color3.fromRGB(255, 180, 60))
    end
end)

CreateButton(PhysPage, "🙃 Andar Inclinado / Deitado (FE)", Color3.fromRGB(0, 151, 230), function()
    local _, _, root = getChar()
    local old = root:FindFirstChild("Cosmic_Tilt")
    if old then
        old:Destroy()
        Notify("Inclinação removida!", Color3.fromRGB(255, 180, 60))
    else
        local bg = Instance.new("BodyGyro")
        bg.Name = "Cosmic_Tilt"
        bg.MaxTorque = Vector3.new(math.huge, 0, math.huge)
        bg.CFrame = root.CFrame * CFrame.Angles(0, 0, math.rad(65))
        bg.Parent = root
        Notify("Corpo inclinado (FE)!", Color3.fromRGB(0, 210, 211))
    end
end)

local function CreateStatStepper(title, def, step, minV, maxV, cb)
    local val = def
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -6, 0, 36)
    box.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
    box.Parent = PhysPage
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -86, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title .. ": " .. tostring(val)
    lbl.TextColor3 = Color3.fromRGB(240, 244, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = box

    local m = Instance.new("TextButton")
    m.Size = UDim2.fromOffset(30, 24)
    m.Position = UDim2.new(1, -70, 0, 6)
    m.BackgroundColor3 = Color3.fromRGB(40, 46, 72)
    m.Text = "-"
    m.TextColor3 = Color3.fromRGB(255, 255, 255)
    m.Font = Enum.Font.GothamBold
    m.TextSize = 14
    m.Parent = box
    Instance.new("UICorner", m).CornerRadius = UDim.new(0, 6)

    local p = Instance.new("TextButton")
    p.Size = UDim2.fromOffset(30, 24)
    p.Position = UDim2.new(1, -36, 0, 6)
    p.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
    p.Text = "+"
    p.TextColor3 = Color3.fromRGB(255, 255, 255)
    p.Font = Enum.Font.GothamBold
    p.TextSize = 14
    p.Parent = box
    Instance.new("UICorner", p).CornerRadius = UDim.new(0, 6)

    m.MouseButton1Click:Connect(function()
        val = math.max(minV, val - step)
        lbl.Text = title .. ": " .. tostring(val)
        cb(val)
    end)
    p.MouseButton1Click:Connect(function()
        val = math.min(maxV, val + step)
        lbl.Text = title .. ": " .. tostring(val)
        cb(val)
    end)
end

CreateStatStepper("🏃 Velocidade", 16, 8, 8, 150, function(v)
    local _, hum = getChar()
    hum.WalkSpeed = v
end)

CreateStatStepper("🦘 Pulo", 50, 15, 20, 250, function(v)
    local _, hum = getChar()
    hum.UseJumpPower = true
    hum.JumpPower = v
end)

CreateButton(PhysPage, "🧹 Resetar Toda Física FE", Color3.fromRGB(52, 73, 94), function()
    local _, _, root = getChar()
    for _, name in ipairs({"Cosmic_Spin", "Cosmic_Float", "Cosmic_Tilt"}) do
        local obj = root:FindFirstChild(name)
        if obj then obj:Destroy() end
    end
    SpinActive = false
    FloatActive = false
    Notify("Física resetada!", Color3.fromRGB(255, 180, 60))
end)

-- =========================================================================
-- LOOP DE PREVIEW 3D & ÓRBITA + RESPAWN
-- =========================================================================
local OrbitAngle = 0
RunService.RenderStepped:Connect(function(dt)
    OrbitAngle = OrbitAngle + (dt * 3.2)
    for _, data in pairs(ControlledAccessories) do
        if data.Orbiting and data.TargetAtt then
            data.Offset = Vector3.new(math.cos(OrbitAngle) * 4.5, 1.2, math.sin(OrbitAngle) * 4.5)
            data.Rotation = Vector3.new(0, math.deg(-OrbitAngle), 0)
            ApplyAccessoryTransform(data)
        end
    end

    if MainFrame.Visible and PreviewClone then
        local center = Vector3.new(0, 0.2, 0)
        local camOffset = Vector3.new(math.sin(PreviewYaw) * PreviewZoom, 0.55, -math.cos(PreviewYaw) * PreviewZoom)
        PvCamera.CFrame = CFrame.lookAt(center + camOffset, center)

        for accName, data in pairs(ControlledAccessories) do
            local pvAcc = PreviewClone:FindFirstChild(accName)
            local pvBone = GetBonePart(PreviewClone, data.BoneKey)
            if pvAcc and pvBone then
                local pvHandle = pvAcc:FindFirstChild("Handle") or pvAcc:FindFirstChildWhichIsA("BasePart")
                if pvHandle then
                    pvHandle.CFrame = pvBone.CFrame * CFrame.new(data.Offset) * CFrame.Angles(
                        math.rad(data.Rotation.X),
                        math.rad(data.Rotation.Y),
                        math.rad(data.Rotation.Z)
                    )
                end
            end
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    ControlledAccessories = {}
    ActiveHandles = {}
    SelectedAccName = nil
    SelectedLabel.Text = "Toque em um item acima para editar"
    task.wait(0.8)
    RebuildCharacterPreview()
    PopulateAccessoryBar()
end)

-- =========================================================================
-- INICIALIZAÇÃO
-- =========================================================================
task.spawn(function()
    RebuildCharacterPreview()
    PopulateAccessoryBar()
end)

PlayMeteorLoading(function()
    MainFrame.Size = UDim2.fromOffset(30, 30)
    MainFrame.Visible = true
    TweenService:Create(MainFrame, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(HubWidth, HubHeight)
    }):Play()
    RebuildCharacterPreview()
    PopulateAccessoryBar()
    Notify("Cosmic Studio v3.5 pronto!", Color3.fromRGB(0, 210, 211))
end)
