-- [[ COSMIC STUDIO HUB v3.0 - 3D PREVIEW + FE PHYSICS (R6 & R15) ]]
-- Funciona em Mobile (Delta, Hydrogen, etc.) e PC.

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

-- Parent seguro para qualquer executor
local SafeParent = (gethui and gethui())
if not SafeParent then
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    SafeParent = (ok and core) or LocalPlayer:WaitForChild("PlayerGui")
end

if SafeParent:FindFirstChild("CosmicStudioHubV3") then
    SafeParent.CosmicStudioHubV3:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CosmicStudioHubV3"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = SafeParent

-- =========================================================================
-- 1. TELA DE LOADING: METEORO CAINDO NA TERRA (BONITINHA & COMPLETA)
-- =========================================================================
local function PlayMeteorLoading(onComplete)
    local done = false
    local LoadFrame = Instance.new("Frame")
    LoadFrame.Name = "MeteorLoading"
    LoadFrame.Size = UDim2.fromScale(1, 1)
    LoadFrame.BackgroundColor3 = Color3.fromRGB(6, 8, 22)
    LoadFrame.BorderSizePixel = 0
    LoadFrame.ZIndex = 200
    LoadFrame.ClipsDescendants = true
    LoadFrame.Parent = ScreenGui

    local BgGrad = Instance.new("UIGradient")
    BgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 7, 20)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(14, 12, 38)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 15, 48))
    })
    BgGrad.Rotation = 45
    BgGrad.Parent = LoadFrame

    -- Estrelas cintilantes + estrelinhas coloridas
    for i = 1, 60 do
        local star = Instance.new("Frame")
        local s = math.random(2, 5)
        star.Size = UDim2.fromOffset(s, s)
        star.Position = UDim2.fromScale(math.random() * 0.98, math.random() * 0.96)
        star.BackgroundColor3 = (i % 7 == 0) and Color3.fromRGB(160, 225, 255) or Color3.fromRGB(255, 248, 225)
        star.BackgroundTransparency = math.random(2, 7) / 10
        star.BorderSizePixel = 0
        star.ZIndex = 201
        star.Parent = LoadFrame
        Instance.new("UICorner", star).CornerRadius = UDim.new(1, 0)

        task.spawn(function()
            while LoadFrame.Parent and not done do
                local tw = TweenService:Create(star, TweenInfo.new(math.random(7, 16) / 10, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = math.random(1, 9) / 10
                })
                tw:Play()
                tw.Completed:Wait()
            end
        end)
    end

    -- Planeta Saturno decorativo no fundo
    local Saturn = Instance.new("Frame")
    Saturn.Size = UDim2.fromOffset(36, 36)
    Saturn.Position = UDim2.new(0.82, 0, 0.16, 0)
    Saturn.BackgroundColor3 = Color3.fromRGB(245, 205, 130)
    Saturn.BorderSizePixel = 0
    Saturn.ZIndex = 202
    Saturn.Parent = LoadFrame
    Instance.new("UICorner", Saturn).CornerRadius = UDim.new(1, 0)
    local SaturnRing = Instance.new("Frame")
    SaturnRing.Size = UDim2.fromOffset(62, 14)
    SaturnRing.AnchorPoint = Vector2.new(0.5, 0.5)
    SaturnRing.Position = UDim2.fromScale(0.5, 0.5)
    SaturnRing.Rotation = -18
    SaturnRing.BackgroundTransparency = 1
    SaturnRing.ZIndex = 203
    SaturnRing.Parent = Saturn
    Instance.new("UICorner", SaturnRing).CornerRadius = UDim.new(1, 0)
    local RingStroke = Instance.new("UIStroke")
    RingStroke.Color = Color3.fromRGB(255, 225, 175)
    RingStroke.Thickness = 2.5
    RingStroke.Transparency = 0.25
    RingStroke.Parent = SaturnRing

    -- Botão Pular
    local SkipBtn = Instance.new("TextButton")
    SkipBtn.Size = UDim2.fromOffset(82, 30)
    SkipBtn.Position = UDim2.new(1, -96, 0, 40)
    SkipBtn.BackgroundColor3 = Color3.fromRGB(25, 30, 56)
    SkipBtn.BackgroundTransparency = 0.2
    SkipBtn.Text = "Pular ⏭"
    SkipBtn.TextColor3 = Color3.fromRGB(230, 238, 255)
    SkipBtn.Font = Enum.Font.GothamBold
    SkipBtn.TextSize = 12
    SkipBtn.ZIndex = 230
    SkipBtn.Parent = LoadFrame
    Instance.new("UICorner", SkipBtn).CornerRadius = UDim.new(0, 8)
    local skSt = Instance.new("UIStroke")
    skSt.Color = Color3.fromRGB(90, 120, 200)
    skSt.Thickness = 1
    skSt.Parent = SkipBtn

    -- Planeta Terra (com Lua orbitando ao lado!)
    local earthSize = IsPortrait and 138 or 180
    local EarthPos = IsPortrait and UDim2.new(0.72, 0, 0.60, 0) or UDim2.new(0.74, 0, 0.62, 0)

    local EarthGlow = Instance.new("Frame")
    EarthGlow.Size = UDim2.fromOffset(earthSize + 58, earthSize + 58)
    EarthGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    EarthGlow.Position = EarthPos
    EarthGlow.BackgroundColor3 = Color3.fromRGB(50, 170, 255)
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
        ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 190, 255)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(18, 102, 192)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 30, 75))
    })
    EarthGrad.Rotation = 35
    EarthGrad.Parent = Earth

    local EarthStroke = Instance.new("UIStroke")
    EarthStroke.Color = Color3.fromRGB(130, 230, 255)
    EarthStroke.Thickness = 3
    EarthStroke.Transparency = 0.25
    EarthStroke.Parent = Earth

    -- Continentes e Nuvens fofas na Terra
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

    -- Lua pequena perto da Terra
    local Moon = Instance.new("Frame")
    Moon.Size = UDim2.fromOffset(26, 26)
    Moon.AnchorPoint = Vector2.new(0.5, 0.5)
    Moon.Position = EarthPos + UDim2.fromOffset(earthSize * 0.65, -earthSize * 0.52)
    Moon.BackgroundColor3 = Color3.fromRGB(228, 232, 245)
    Moon.BorderSizePixel = 0
    Moon.ZIndex = 204
    Moon.Parent = LoadFrame
    Instance.new("UICorner", Moon).CornerRadius = UDim.new(1, 0)

    -- Meteoro com Cauda de Fogo
    local StartPos = UDim2.new(0.14, 0, 0.14, 0)
    local ImpactPos = UDim2.new(EarthPos.X.Scale - 0.04, 0, EarthPos.Y.Scale - 0.04, 0)

    local Meteor = Instance.new("Frame")
    Meteor.Size = UDim2.fromOffset(40, 40)
    Meteor.AnchorPoint = Vector2.new(0.5, 0.5)
    Meteor.Position = StartPos
    Meteor.BackgroundColor3 = Color3.fromRGB(255, 160, 20)
    Meteor.BorderSizePixel = 0
    Meteor.ZIndex = 214
    Meteor.Parent = LoadFrame
    Instance.new("UICorner", Meteor).CornerRadius = UDim.new(1, 0)

    local MeteorGrad = Instance.new("UIGradient")
    MeteorGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 230)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 130, 20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 35, 10))
    })
    MeteorGrad.Rotation = 45
    MeteorGrad.Parent = Meteor

    local MeteorAura = Instance.new("UIStroke")
    MeteorAura.Color = Color3.fromRGB(255, 100, 25)
    MeteorAura.Thickness = 6
    MeteorAura.Transparency = 0.2
    MeteorAura.Parent = Meteor

    local RockCore = Instance.new("Frame")
    RockCore.Size = UDim2.fromScale(0.58, 0.58)
    RockCore.AnchorPoint = Vector2.new(0.5, 0.5)
    RockCore.Position = UDim2.fromScale(0.5, 0.5)
    RockCore.BackgroundColor3 = Color3.fromRGB(72, 34, 28)
    RockCore.BorderSizePixel = 0
    RockCore.ZIndex = 215
    RockCore.Parent = Meteor
    Instance.new("UICorner", RockCore).CornerRadius = UDim.new(1, 0)

    -- HUD Inferior
    local HudContainer = Instance.new("Frame")
    HudContainer.Size = UDim2.new(0.86, 0, 0, 102)
    HudContainer.AnchorPoint = Vector2.new(0.5, 1)
    HudContainer.Position = UDim2.new(0.5, 0, 0.91, 0)
    HudContainer.BackgroundTransparency = 1
    HudContainer.ZIndex = 218
    HudContainer.Parent = LoadFrame
    local hudLimit = Instance.new("UISizeConstraint")
    hudLimit.MaxSize = Vector2.new(400, 102)
    hudLimit.Parent = HudContainer

    local TitleLoad = Instance.new("TextLabel")
    TitleLoad.Size = UDim2.new(1, 0, 0, 30)
    TitleLoad.BackgroundTransparency = 1
    TitleLoad.Text = "☄️ COSMIC STUDIO HUB"
    TitleLoad.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLoad.Font = Enum.Font.GothamBlack
    TitleLoad.TextSize = IsPortrait and 18 or 22
    TitleLoad.ZIndex = 219
    TitleLoad.Parent = HudContainer

    local StatusText = Instance.new("TextLabel")
    StatusText.Size = UDim2.new(0.75, 0, 0, 22)
    StatusText.Position = UDim2.new(0, 0, 0, 34)
    StatusText.BackgroundTransparency = 1
    StatusText.Text = "Preparando avatar 3D..."
    StatusText.TextColor3 = Color3.fromRGB(165, 200, 255)
    StatusText.Font = Enum.Font.GothamMedium
    StatusText.TextSize = 12
    StatusText.TextXAlignment = Enum.TextXAlignment.Left
    StatusText.ZIndex = 219
    StatusText.Parent = HudContainer

    local PercentText = Instance.new("TextLabel")
    PercentText.Size = UDim2.new(0.25, 0, 0, 22)
    PercentText.Position = UDim2.new(0.75, 0, 0, 34)
    PercentText.BackgroundTransparency = 1
    PercentText.Text = "0%"
    PercentText.TextColor3 = Color3.fromRGB(255, 185, 65)
    PercentText.Font = Enum.Font.GothamBold
    PercentText.TextSize = 14
    PercentText.TextXAlignment = Enum.TextXAlignment.Right
    PercentText.ZIndex = 219
    PercentText.Parent = HudContainer

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, 0, 0, 12)
    BarBg.Position = UDim2.new(0, 0, 0, 64)
    BarBg.BackgroundColor3 = Color3.fromRGB(20, 24, 46)
    BarBg.BorderSizePixel = 0
    BarBg.ZIndex = 219
    BarBg.Parent = HudContainer
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)
    local BarStroke = Instance.new("UIStroke")
    BarStroke.Color = Color3.fromRGB(75, 100, 170)
    BarStroke.Thickness = 1.5
    BarStroke.Parent = BarBg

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
        if conn then conn:Disconnect() end
        if LoadFrame.Parent then LoadFrame:Destroy() end
        if onComplete then onComplete() end
    end
    SkipBtn.MouseButton1Click:Connect(finishLoading)

    local duration = 3.2
    local elapsed = 0
    local trailTimer = 0
    local impacting = false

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
        local s = 40 + (alpha * 10)
        Meteor.Size = UDim2.fromOffset(s, s)
        BarFill.Size = UDim2.new(alpha, 0, 1, 0)
        PercentText.Text = pct .. "%"

        if pct < 30 then
            StatusText.Text = "Escaneando avatar R6/R15..."
        elseif pct < 65 then
            StatusText.Text = "Ativando motor físico FE..."
        elseif pct < 92 then
            StatusText.Text = "Montando Preview 3D..."
        else
            StatusText.Text = "IMPACTO IMINENTE!"
            StatusText.TextColor3 = Color3.fromRGB(255, 115, 95)
        end

        trailTimer = trailTimer + dt
        if trailTimer >= 0.022 then
            trailTimer = 0
            local ember = Instance.new("Frame")
            local es = math.random(12, 24)
            ember.Size = UDim2.fromOffset(es, es)
            ember.AnchorPoint = Vector2.new(0.5, 0.5)
            ember.Position = Meteor.Position + UDim2.fromOffset(math.random(-7, 7), math.random(-7, 7))
            ember.BackgroundColor3 = (math.random(1, 2) == 1) and Color3.fromRGB(255, 115, 25) or Color3.fromRGB(255, 210, 70)
            ember.BackgroundTransparency = 0.12
            ember.BorderSizePixel = 0
            ember.ZIndex = 212
            ember.Parent = LoadFrame
            Instance.new("UICorner", ember).CornerRadius = UDim.new(1, 0)

            local tw = TweenService:Create(ember, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(2, 2),
                BackgroundTransparency = 1
            })
            tw:Play()
            tw.Completed:Connect(function() ember:Destroy() end)
        end

        if t >= 1 then
            impacting = true
            conn:Disconnect()
            PercentText.Text = "100%"
            StatusText.Text = "IMPACTO CONCLUÍDO!"
            StatusText.TextColor3 = Color3.fromRGB(100, 255, 160)
            Meteor.Visible = false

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
                TweenService:Create(Sw, TweenInfo.new(0.55 + ring * 0.15, Enum.EasingStyle.Expo, Enum.EasingDirection.Out), {
                    Size = UDim2.fromOffset(380 + ring * 130, 380 + ring * 130)
                }):Play()
                TweenService:Create(SwSt, TweenInfo.new(0.55 + ring * 0.15, Enum.EasingStyle.Quad), {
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
                local dist = math.random(70, 165)
                TweenService:Create(deb, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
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
            TweenService:Create(Flash, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()

            local Crater = Instance.new("Frame")
            Crater.Size = UDim2.fromOffset(26, 26)
            Crater.AnchorPoint = Vector2.new(0.5, 0.5)
            Crater.Position = UDim2.fromScale(0.32, 0.35)
            Crater.BackgroundColor3 = Color3.fromRGB(255, 95, 25)
            Crater.BackgroundTransparency = 0.15
            Crater.BorderSizePixel = 0
            Crater.ZIndex = 206
            Crater.Parent = Earth
            Instance.new("UICorner", Crater).CornerRadius = UDim.new(1, 0)

            task.spawn(function()
                for i = 1, 7 do
                    if not LoadFrame.Parent then break end
                    LoadFrame.Position = UDim2.fromOffset(math.random(-9, 9), math.random(-9, 9))
                    task.wait(0.03)
                end
                if LoadFrame.Parent then LoadFrame.Position = UDim2.fromScale(0, 0) end
            end)

            task.wait(0.68)
            if done then return end
            TweenService:Create(LoadFrame, TweenInfo.new(0.42, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
            for _, obj in ipairs(LoadFrame:GetDescendants()) do
                if obj:IsA("GuiObject") then
                    pcall(function() TweenService:Create(obj, TweenInfo.new(0.32), {BackgroundTransparency = 1}):Play() end)
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                        pcall(function() TweenService:Create(obj, TweenInfo.new(0.32), {TextTransparency = 1}):Play() end)
                    end
                elseif obj:IsA("UIStroke") then
                    pcall(function() TweenService:Create(obj, TweenInfo.new(0.32), {Transparency = 1}):Play() end)
                end
            end
            task.wait(0.42)
            finishLoading()
        end
    end)
end

-- =========================================================================
-- 2. SISTEMA DE NOTIFICAÇÕES TOAST & UTILITÁRIOS R6/R15
-- =========================================================================
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(0, IsPortrait and 245 or 290, 1, -20)
ToastHolder.Position = UDim2.new(1, IsPortrait and -255 or -305, 0, 10)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 190
ToastHolder.Parent = ScreenGui

local ToastLayout = Instance.new("UIListLayout")
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.Padding = UDim.new(0, 8)
ToastLayout.Parent = ToastHolder

local function Notify(msg, accentColor)
    accentColor = accentColor or Color3.fromRGB(0, 210, 211)
    local Toast = Instance.new("Frame")
    Toast.Size = UDim2.new(1, 0, 0, 40)
    Toast.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
    Toast.BackgroundTransparency = 0.08
    Toast.BorderSizePixel = 0
    Toast.ZIndex = 191
    Toast.Parent = ToastHolder
    Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke")
    st.Color = accentColor
    st.Thickness = 1.5
    st.Parent = Toast

    local Strip = Instance.new("Frame")
    Strip.Size = UDim2.new(0, 4, 1, -12)
    Strip.Position = UDim2.new(0, 6, 0, 6)
    Strip.BackgroundColor3 = accentColor
    Strip.BorderSizePixel = 0
    Strip.ZIndex = 192
    Strip.Parent = Toast
    Instance.new("UICorner", Strip).CornerRadius = UDim.new(1, 0)

    local Txt = Instance.new("TextLabel")
    Txt.Size = UDim2.new(1, -22, 1, 0)
    Txt.Position = UDim2.new(0, 16, 0, 0)
    Txt.BackgroundTransparency = 1
    Txt.Text = msg
    Txt.TextColor3 = Color3.fromRGB(245, 248, 255)
    Txt.Font = Enum.Font.GothamMedium
    Txt.TextSize = 12
    Txt.TextWrapped = true
    Txt.TextXAlignment = Enum.TextXAlignment.Left
    Txt.ZIndex = 192
    Txt.Parent = Toast

    task.delay(2.5, function()
        if Toast.Parent then
            TweenService:Create(Toast, TweenInfo.new(0.28), {BackgroundTransparency = 1}):Play()
            TweenService:Create(Txt, TweenInfo.new(0.28), {TextTransparency = 1}):Play()
            TweenService:Create(st, TweenInfo.new(0.28), {Transparency = 1}):Play()
            task.wait(0.3)
            Toast:Destroy()
        end
    end)
end

local function IsR15(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hum and hum.RigType == Enum.HumanoidRigType.R15
end

-- Mapeamento inteligente de partes (funciona em R6 e R15)
local function GetBonePart(char, boneKey)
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
-- 3. MOTOR FE PHYSICS (ACESSÓRIOS REPLICADOS PARA TODOS)
-- =========================================================================
local ControlledAccessories = {}
local ActiveHandles = {}
local SelectedAccName = nil
local ActivePoseName = "Normal"

pcall(function() settings().Physics.AllowSleep = false end)

local NetlessConn = RunService.Heartbeat:Connect(function()
    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(LocalPlayer, "SimulationRadius", 9e9)
        end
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
    local cf = CFrame.new(data.Offset) * CFrame.Angles(
        math.rad(data.Rotation.X),
        math.rad(data.Rotation.Y),
        math.rad(data.Rotation.Z)
    )
    data.TargetAtt.CFrame = cf
end

local function ConvertToPhysics(acc)
    if ControlledAccessories[acc.Name] and ControlledAccessories[acc.Name].Accessory == acc then
        return ControlledAccessories[acc.Name]
    end
    local char, _, root = getChar()
    local handle = acc:FindFirstChild("Handle")
    if not handle then return nil end

    for _, obj in ipairs(handle:GetChildren()) do
        if obj:IsA("Weld") or obj:IsA("WeldConstraint") or obj.Name == "AccessoryWeld" then
            obj:Destroy()
        end
    end

    handle.CanCollide = false
    handle.Massless = true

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
        Offset = Vector3.new(0, 0.5, 0),
        Rotation = Vector3.new(0, 0, 0),
        Orbiting = false
    }

    local head = GetBonePart(char, "Head")
    if head then att1.Parent = head end
    ApplyAccessoryTransform(ControlledAccessories[acc.Name])

    return ControlledAccessories[acc.Name]
end

-- =========================================================================
-- 4. STUDIO HUB UI + PREVIEW 3D DO PERSONAGEM (VIEWPORTFRAME)
-- =========================================================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainStudioHub"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = IsPortrait and UDim2.new(0.95, 0, 0.84, 0) or UDim2.new(0, 720, 0, 460)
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

local HubLimit = Instance.new("UISizeConstraint")
HubLimit.MaxSize = IsPortrait and Vector2.new(440, 660) or Vector2.new(720, 460)
HubLimit.MinSize = Vector2.new(290, 380)
HubLimit.Parent = MainFrame

-- Botão Flutuante (Minimizado)
local FloatingOrb = Instance.new("TextButton")
FloatingOrb.Size = UDim2.fromOffset(50, 50)
FloatingOrb.Position = UDim2.new(0.03, 0, 0.16, 0)
FloatingOrb.BackgroundColor3 = Color3.fromRGB(18, 21, 38)
FloatingOrb.Text = "☄️"
FloatingOrb.TextSize = 22
FloatingOrb.Visible = false
FloatingOrb.Parent = ScreenGui
Instance.new("UICorner", FloatingOrb).CornerRadius = UDim.new(1, 0)
local OrbStroke = Instance.new("UIStroke")
OrbStroke.Color = Color3.fromRGB(0, 210, 211)
OrbStroke.Thickness = 2
OrbStroke.Parent = FloatingOrb

local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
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
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Header Superior
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 21, 36)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
MakeDraggable(TopBar, MainFrame)
MakeDraggable(FloatingOrb, FloatingOrb)

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.new(1, -130, 1, 0)
HubTitle.Position = UDim2.new(0, 14, 0, 0)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "☄️ COSMIC STUDIO HUB"
HubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HubTitle.Font = Enum.Font.GothamBlack
HubTitle.TextSize = 14
HubTitle.TextXAlignment = Enum.TextXAlignment.Left
HubTitle.Parent = TopBar

local RigBadge = Instance.new("TextLabel")
RigBadge.Size = UDim2.fromOffset(42, 22)
RigBadge.Position = UDim2.new(1, -118, 0, 10)
RigBadge.BackgroundColor3 = Color3.fromRGB(32, 38, 66)
RigBadge.Text = "R15"
RigBadge.TextColor3 = Color3.fromRGB(0, 210, 211)
RigBadge.Font = Enum.Font.GothamBold
RigBadge.TextSize = 11
RigBadge.Parent = TopBar
Instance.new("UICorner", RigBadge).CornerRadius = UDim.new(0, 6)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(28, 28)
MinBtn.Position = UDim2.new(1, -68, 0, 7)
MinBtn.BackgroundColor3 = Color3.fromRGB(38, 44, 72)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(28, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(205, 55, 70)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

MinBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false; FloatingOrb.Visible = true end)
FloatingOrb.MouseButton1Click:Connect(function() FloatingOrb.Visible = false; MainFrame.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function()
    if NetlessConn then NetlessConn:Disconnect() end
    ScreenGui:Destroy()
end)

-- =========================================================================
-- PAINEL DE PREVIEW 3D DO PERSONAGEM (ESQUERDA NO PC / TOPO NO MOBILE)
-- =========================================================================
local PreviewPanel = Instance.new("Frame")
if IsPortrait then
    PreviewPanel.Size = UDim2.new(1, -16, 0, 175)
    PreviewPanel.Position = UDim2.new(0, 8, 0, 48)
else
    PreviewPanel.Size = UDim2.new(0, 245, 1, -56)
    PreviewPanel.Position = UDim2.new(0, 10, 0, 48)
end
PreviewPanel.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
PreviewPanel.BorderSizePixel = 0
PreviewPanel.ClipsDescendants = true
PreviewPanel.Parent = MainFrame
Instance.new("UICorner", PreviewPanel).CornerRadius = UDim.new(0, 10)
local PvStroke = Instance.new("UIStroke")
PvStroke.Color = Color3.fromRGB(45, 55, 95)
PvStroke.Thickness = 1.2
PvStroke.Parent = PreviewPanel

local PvGrad = Instance.new("UIGradient")
PvGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 26, 48)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 12, 24))
})
PvGrad.Rotation = 90
PvGrad.Parent = PreviewPanel

local ViewportFrame = Instance.new("ViewportFrame")
ViewportFrame.Size = UDim2.fromScale(1, 1)
ViewportFrame.BackgroundTransparency = 1
ViewportFrame.Ambient = Color3.fromRGB(190, 200, 225)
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
DragHint.Size = UDim2.new(1, -12, 0, 20)
DragHint.Position = UDim2.new(0, 6, 1, -24)
DragHint.BackgroundTransparency = 1
DragHint.Text = "↔ Arraste para girar 360°"
DragHint.TextColor3 = Color3.fromRGB(150, 170, 215)
DragHint.Font = Enum.Font.GothamMedium
DragHint.TextSize = 11
DragHint.Parent = PreviewPanel

local RefreshPvBtn = Instance.new("TextButton")
RefreshPvBtn.Size = UDim2.fromOffset(78, 24)
RefreshPvBtn.Position = UDim2.new(1, -84, 0, 6)
RefreshPvBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 66)
RefreshPvBtn.BackgroundTransparency = 0.2
RefreshPvBtn.Text = "🔄 Avatar"
RefreshPvBtn.TextColor3 = Color3.fromRGB(235, 240, 255)
RefreshPvBtn.Font = Enum.Font.GothamBold
RefreshPvBtn.TextSize = 11
RefreshPvBtn.Parent = PreviewPanel
Instance.new("UICorner", RefreshPvBtn).CornerRadius = UDim.new(0, 6)

-- Lógica de Giro 360° no Preview
local PreviewYaw = 0
local PreviewZoom = IsPortrait and 6.2 or 6.6
local PvDragging = false
local PvLastX = 0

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
        PreviewYaw = PreviewYaw - (dx * 0.015)
    end
end)

-- Clonagem segura do Avatar para o Preview 3D
local PreviewClone = nil
local PreviewJointOrigC0 = {}

local function RebuildCharacterPreview()
    if PreviewClone then PreviewClone:Destroy(); PreviewClone = nil end
    for _, old in ipairs(WorldModel:GetChildren()) do
        if old:IsA("Model") or old:IsA("Part") then old:Destroy() end
    end
    PreviewJointOrigC0 = {}

    local char = getChar()
    RigBadge.Text = IsR15(char) and "R15" or "R6"

    local ok = pcall(function()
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
        if hum then
            hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end

        local root = clone:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored = true end

        -- Desativa welds de acessórios no preview para podermos movê-los livremente
        for _, acc in ipairs(clone:GetChildren()) do
            if acc:IsA("Accessory") and acc:FindFirstChild("Handle") then
                local h = acc.Handle
                for _, w in ipairs(h:GetChildren()) do
                    if w:IsA("Weld") or w:IsA("WeldConstraint") then w:Destroy() end
                end
                h.Anchored = true
            end
        end

        clone.Parent = WorldModel
        clone:PivotTo(CFrame.new(0, 0, 0))
        PreviewClone = clone

        -- Pedestal neon embaixo do personagem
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
-- PAINEL DIREITO / INFERIOR: ABAS E CONTROLES
-- =========================================================================
local RightPanel = Instance.new("Frame")
if IsPortrait then
    RightPanel.Size = UDim2.new(1, -16, 1, -234)
    RightPanel.Position = UDim2.new(0, 8, 0, 229)
else
    RightPanel.Size = UDim2.new(1, -273, 1, -56)
    RightPanel.Position = UDim2.new(0, 263, 0, 48)
end
RightPanel.BackgroundTransparency = 1
RightPanel.Parent = MainFrame

local TabRow = Instance.new("Frame")
TabRow.Size = UDim2.new(1, 0, 0, 34)
TabRow.BackgroundTransparency = 1
TabRow.Parent = RightPanel
local TRLayout = Instance.new("UIListLayout")
TRLayout.FillDirection = Enum.FillDirection.Horizontal
TRLayout.Padding = UDim.new(0, 6)
TRLayout.Parent = TabRow

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, 0, 1, -40)
PagesHolder.Position = UDim2.new(0, 0, 0, 40)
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

local AccPage, FirstTabBtn = CreateTab("Acessórios", "🎩")
local PosePage = CreateTab("Corpo/Poses", "🧍")
local PhysPage = CreateTab("Física FE", "⚡")

AccPage.Visible = true
FirstTabBtn.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
FirstTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

-- =========================================================================
-- ABA 1: POSICIONADOR DE ACESSÓRIOS (FE REPLICADO + PREVIEW 3D AO VIVO)
-- =========================================================================
local SelectBtn = Instance.new("TextButton")
SelectBtn.Size = UDim2.new(1, -6, 0, 36)
SelectBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 66)
SelectBtn.Text = "🎩 Selecionar Chapéu / Acessório (Clique Aqui)"
SelectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SelectBtn.Font = Enum.Font.GothamBold
SelectBtn.TextSize = 12
SelectBtn.Parent = AccPage
Instance.new("UICorner", SelectBtn).CornerRadius = UDim.new(0, 8)

local AccDropdown = Instance.new("Frame")
AccDropdown.Size = UDim2.new(1, -6, 0, 0)
AccDropdown.BackgroundTransparency = 1
AccDropdown.AutomaticSize = Enum.AutomaticSize.Y
AccDropdown.Visible = false
AccDropdown.Parent = AccPage
local DdLayout = Instance.new("UIListLayout")
DdLayout.Padding = UDim.new(0, 4)
DdLayout.Parent = AccDropdown

local SelectedLabel = Instance.new("TextLabel")
SelectedLabel.Size = UDim2.new(1, -6, 0, 24)
SelectedLabel.BackgroundTransparency = 1
SelectedLabel.Text = "Nenhum acessório selecionado"
SelectedLabel.TextColor3 = Color3.fromRGB(0, 210, 211)
SelectedLabel.Font = Enum.Font.GothamBold
SelectedLabel.TextSize = 12
SelectedLabel.Parent = AccPage

local function LoadAccessoryDropdown()
    for _, c in ipairs(AccDropdown:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local char = getChar()
    local count = 0
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Accessory") and item:FindFirstChild("Handle") then
            count = count + 1
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, 0, 0, 32)
            b.BackgroundColor3 = Color3.fromRGB(24, 28, 48)
            b.Text = "  📌 " .. item.Name
            b.TextColor3 = Color3.fromRGB(235, 242, 255)
            b.Font = Enum.Font.GothamMedium
            b.TextSize = 12
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Parent = AccDropdown
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

            b.MouseButton1Click:Connect(function()
                local data = ConvertToPhysics(item)
                if data then
                    SelectedAccName = item.Name
                    SelectedLabel.Text = "Editando: " .. item.Name .. " (Visível p/ Todos)"
                    AccDropdown.Visible = false
                    Notify("Acessório ativado na física FE!", Color3.fromRGB(46, 204, 113))
                end
            end)
        end
    end
    if count == 0 then
        SelectedLabel.Text = "Equipe algum chapéu/item no seu avatar!"
    end
end

SelectBtn.MouseButton1Click:Connect(function()
    AccDropdown.Visible = not AccDropdown.Visible
    if AccDropdown.Visible then LoadAccessoryDropdown() end
end)

-- Seletor de Parte do Corpo para Prender o Item (R6 & R15)
local BoneTitle = Instance.new("TextLabel")
BoneTitle.Size = UDim2.new(1, -6, 0, 18)
BoneTitle.BackgroundTransparency = 1
BoneTitle.Text = "📍 Prender na parte do corpo:"
BoneTitle.TextColor3 = Color3.fromRGB(190, 200, 230)
BoneTitle.Font = Enum.Font.GothamSemibold
BoneTitle.TextSize = 11
BoneTitle.TextXAlignment = Enum.TextXAlignment.Left
BoneTitle.Parent = AccPage

local BoneRow = Instance.new("Frame")
BoneRow.Size = UDim2.new(1, -6, 0, 64)
BoneRow.BackgroundTransparency = 1
BoneRow.Parent = AccPage
local BoneGrid = Instance.new("UIGridLayout")
BoneGrid.CellSize = UDim2.new(0.315, 0, 0, 28)
BoneGrid.CellPadding = UDim2.new(0.02, 0, 0, 5)
BoneGrid.Parent = BoneRow

local BoneBtns = {}
local BonesList = {
    {label = "Cabeça", key = "Head"},
    {label = "Torso", key = "Torso"},
    {label = "Mão Dir.", key = "RightHand"},
    {label = "Mão Esq.", key = "LeftHand"},
    {label = "Pé Dir.", key = "RightFoot"},
    {label = "Corpo/Raiz", key = "Root"}
}

for _, bone in ipairs(BonesList) do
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
        if not data then
            Notify("Selecione um acessório primeiro!", Color3.fromRGB(255, 180, 60))
            return
        end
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

-- Controles Precisos de Posição (X, Y, Z) e Rotação (RX, RY, RZ)
local AxisValueLabels = {}

local function CreatePrecisionControl(labelText, axisKey, stepSmall, stepBig, isRotation)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
    row.Parent = AccPage
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.42, 0, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText .. ": 0"
    lbl.TextColor3 = Color3.fromRGB(235, 240, 255)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    AxisValueLabels[axisKey] = {label = lbl, prefix = labelText}

    local function makeBtn(txt, xPos, w, col, delta)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, w, 0, 24)
        b.Position = UDim2.new(xPos, 0, 0, 5)
        b.BackgroundColor3 = col
        b.Text = txt
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Parent = row
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)

        b.MouseButton1Click:Connect(function()
            local data = SelectedAccName and ControlledAccessories[SelectedAccName]
            if not data then
                Notify("Selecione um acessório acima!", Color3.fromRGB(255, 180, 60))
                return
            end
            data.Orbiting = false
            if isRotation then
                local r = data.Rotation
                if axisKey == "RX" then data.Rotation = Vector3.new(r.X + delta, r.Y, r.Z)
                elseif axisKey == "RY" then data.Rotation = Vector3.new(r.X, r.Y + delta, r.Z)
                elseif axisKey == "RZ" then data.Rotation = Vector3.new(r.X, r.Y, r.Z + delta) end
                local val = (axisKey == "RX" and data.Rotation.X) or (axisKey == "RY" and data.Rotation.Y) or data.Rotation.Z
                lbl.Text = labelText .. ": " .. tostring(val) .. "°"
            else
                local o = data.Offset
                if axisKey == "X" then data.Offset = Vector3.new(o.X + delta, o.Y, o.Z)
                elseif axisKey == "Y" then data.Offset = Vector3.new(o.X, o.Y + delta, o.Z)
                elseif axisKey == "Z" then data.Offset = Vector3.new(o.X, o.Y, o.Z + delta) end
                local val = (axisKey == "X" and data.Offset.X) or (axisKey == "Y" and data.Offset.Y) or data.Offset.Z
                lbl.Text = labelText .. ": " .. string.format("%.1f", val)
            end
            ApplyAccessoryTransform(data)
        end)
    end

    makeBtn("-" .. stepBig, 0.44, 34, Color3.fromRGB(45, 50, 75), -stepBig)
    makeBtn("-" .. stepSmall, 0.57, 34, Color3.fromRGB(36, 40, 62), -stepSmall)
    makeBtn("+" .. stepSmall, 0.71, 34, Color3.fromRGB(72, 65, 165), stepSmall)
    makeBtn("+" .. stepBig, 0.85, 34, Color3.fromRGB(108, 92, 231), stepBig)
end

CreatePrecisionControl("Pos X (Lado)", "X", 0.2, 1, false)
CreatePrecisionControl("Pos Y (Alt.)", "Y", 0.2, 1, false)
CreatePrecisionControl("Pos Z (Frente)", "Z", 0.2, 1, false)
CreatePrecisionControl("Girar X", "RX", 15, 45, true)
CreatePrecisionControl("Girar Y", "RY", 15, 45, true)
CreatePrecisionControl("Girar Z", "RZ", 15, 45, true)

-- Presets de Acessórios
local function CreateButton(parent, text, color, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 34)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(cb)
    return b
end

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

    -- Atualiza Câmera e Preview 3D em Tempo Real
    if MainFrame.Visible and PreviewClone then
        local cf, size = PreviewClone:GetBoundingBox()
        local center = Vector3.new(0, 0.2, 0)
        local camOffset = Vector3.new(math.sin(PreviewYaw) * PreviewZoom, 0.6, -math.cos(PreviewYaw) * PreviewZoom)
        PvCamera.CFrame = CFrame.lookAt(center + camOffset, center)

        -- Espelha o movimento exato dos acessórios no Preview 3D!
        for accName, data in pairs(ControlledAccessories) do
            local pvAcc = PreviewClone:FindFirstChild(accName)
            local pvBone = GetBonePart(PreviewClone, data.BoneKey)
            if pvAcc and pvAcc:FindFirstChild("Handle") and pvBone then
                pvAcc.Handle.CFrame = pvBone.CFrame * CFrame.new(data.Offset) * CFrame.Angles(
                    math.rad(data.Rotation.X),
                    math.rad(data.Rotation.Y),
                    math.rad(data.Rotation.Z)
                )
            end
        end
    end
end)

CreateButton(AccPage, "🪐 Órbita Cósmica (Girar ao redor do corpo)", Color3.fromRGB(108, 92, 231), function()
    local data = SelectedAccName and ControlledAccessories[SelectedAccName]
    if not data then Notify("Selecione um acessório primeiro!", Color3.fromRGB(255, 180, 60)) return end
    local _, _, root = getChar()
    data.BoneKey = "Root"
    data.TargetAtt.Parent = root
    data.Orbiting = not data.Orbiting
    Notify(data.Orbiting and "Órbita ativada (FE)!" or "Órbita pausada.", Color3.fromRGB(0, 210, 211))
end)

CreateButton(AccPage, "👑 Halo Flutuante (Acima da Cabeça)", Color3.fromRGB(214, 137, 16), function()
    local data = SelectedAccName and ControlledAccessories[SelectedAccName]
    if not data then Notify("Selecione um acessório primeiro!", Color3.fromRGB(255, 180, 60)) return end
    local char = getChar()
    data.Orbiting = false
    data.BoneKey = "Head"
    data.TargetAtt.Parent = GetBonePart(char, "Head")
    data.Offset = Vector3.new(0, 2.5, 0)
    data.Rotation = Vector3.new(0, 0, 0)
    ApplyAccessoryTransform(data)
    Notify("Posicionado acima da cabeça!", Color3.fromRGB(255, 200, 60))
end)

-- =========================================================================
-- ABA 2: POSES DE CORPO (COMPATÍVEL R6 E R15 SEM ERROS)
-- =========================================================================
local PoseInfo = Instance.new("TextLabel")
PoseInfo.Size = UDim2.new(1, -6, 0, 32)
PoseInfo.BackgroundTransparency = 1
PoseInfo.Text = "Escolha uma pose para seus braços e corpo (R6 / R15):"
PoseInfo.TextColor3 = Color3.fromRGB(190, 200, 230)
PoseInfo.Font = Enum.Font.GothamMedium
PoseInfo.TextSize = 11
PoseInfo.TextWrapped = true
PoseInfo.Parent = PosePage

local PoseTables = {
    R6 = {
        ["Normal"] = {},
        ["T-Pose"] = {
            ["Right Shoulder"] = CFrame.Angles(0, 0, math.rad(90)),
            ["Left Shoulder"] = CFrame.Angles(0, 0, math.rad(-90))
        },
        ["Braços pro Alto"] = {
            ["Right Shoulder"] = CFrame.Angles(0, 0, math.rad(175)),
            ["Left Shoulder"] = CFrame.Angles(0, 0, math.rad(-175))
        },
        ["Zumbi"] = {
            ["Right Shoulder"] = CFrame.Angles(0, 0, math.rad(90)),
            ["Left Shoulder"] = CFrame.Angles(0, 0, math.rad(-90))
        },
        ["Acenar"] = {
            ["Right Shoulder"] = CFrame.Angles(0, 0, math.rad(145)),
            ["Left Shoulder"] = CFrame.Angles(0, 0, math.rad(-10))
        },
        ["Cabeça Torta"] = {
            ["Neck"] = CFrame.Angles(0, math.rad(35), math.rad(35))
        }
    },
    R15 = {
        ["Normal"] = {},
        ["T-Pose"] = {
            ["RightShoulder"] = CFrame.Angles(0, 0, math.rad(88)),
            ["LeftShoulder"] = CFrame.Angles(0, 0, math.rad(-88))
        },
        ["Braços pro Alto"] = {
            ["RightShoulder"] = CFrame.Angles(0, 0, math.rad(172)),
            ["LeftShoulder"] = CFrame.Angles(0, 0, math.rad(-172))
        },
        ["Zumbi"] = {
            ["RightShoulder"] = CFrame.Angles(math.rad(88), 0, 0),
            ["LeftShoulder"] = CFrame.Angles(math.rad(88), 0, 0)
        },
        ["Acenar"] = {
            ["RightShoulder"] = CFrame.Angles(0, 0, math.rad(145)),
            ["RightElbow"] = CFrame.Angles(math.rad(35), 0, 0)
        },
        ["Cabeça Torta"] = {
            ["Neck"] = CFrame.Angles(0, 0, math.rad(40))
        }
    }
}

-- Aplica a pose tanto no personagem real (Stepped -> Transform) quanto no Preview 3D
RunService.Stepped:Connect(function()
    if ActivePoseName == "Normal" then return end
    local char = LocalPlayer.Character
    if not char then return end
    local rigKey = IsR15(char) and "R15" or "R6"
    local map = PoseTables[rigKey][ActivePoseName]
    if not map then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") and map[d.Name] then
            d.Transform = map[d.Name]
        end
    end
end)

local function ApplyPose(poseName)
    ActivePoseName = poseName
    -- Atualiza também no Preview 3D imediatamente
    if PreviewClone then
        local rigKey = IsR15(PreviewClone) and "R15" or "R6"
        local map = PoseTables[rigKey][poseName] or {}
        for m6d, origC0 in pairs(PreviewJointOrigC0) do
            if m6d and m6d.Parent then
                m6d.C0 = origC0 * (map[m6d.Name] or CFrame.new())
            end
        end
    end
    Notify("Pose: " .. poseName, Color3.fromRGB(0, 210, 211))
end

CreateButton(PosePage, "🧍 T-Pose (Clássica)", Color3.fromRGB(108, 92, 231), function() ApplyPose("T-Pose") end)
CreateButton(PosePage, "🙌 Braços pro Alto", Color3.fromRGB(0, 168, 255), function() ApplyPose("Braços pro Alto") end)
CreateButton(PosePage, "🧟 Pose Zumbi", Color3.fromRGB(46, 204, 113), function() ApplyPose("Zumbi") end)
CreateButton(PosePage, "👋 Acenar", Color3.fromRGB(243, 156, 18), function() ApplyPose("Acenar") end)
CreateButton(PosePage, "🤪 Cabeça Torta", Color3.fromRGB(155, 89, 182), function() ApplyPose("Cabeça Torta") end)
CreateButton(PosePage, "🔄 Resetar Pose (Normal)", Color3.fromRGB(52, 73, 94), function() ApplyPose("Normal") end)

-- =========================================================================
-- ABA 3: FÍSICA FE DO CORPO (TODO MUNDO VÊ NO SERVIDOR)
-- =========================================================================
local PhysNote = Instance.new("TextLabel")
PhysNote.Size = UDim2.new(1, -6, 0, 28)
PhysNote.BackgroundTransparency = 1
PhysNote.Text = "⚡ Efeitos de física real replicados para todos os jogadores:"
PhysNote.TextColor3 = Color3.fromRGB(0, 210, 211)
PhysNote.Font = Enum.Font.GothamSemibold
PhysNote.TextSize = 11
PhysNote.TextWrapped = true
PhysNote.Parent = PhysPage

local SpinActive = false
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

local FloatActive = false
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

-- Steppers de Velocidade e Pulo
local function CreateStatStepper(title, def, step, minV, maxV, cb)
    local val = def
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -6, 0, 38)
    box.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
    box.Parent = PhysPage
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -90, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title .. ": " .. tostring(val)
    lbl.TextColor3 = Color3.fromRGB(240, 244, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = box

    local m = Instance.new("TextButton")
    m.Size = UDim2.fromOffset(32, 26)
    m.Position = UDim2.new(1, -74, 0, 6)
    m.BackgroundColor3 = Color3.fromRGB(40, 46, 72)
    m.Text = "-"
    m.TextColor3 = Color3.fromRGB(255, 255, 255)
    m.Font = Enum.Font.GothamBold
    m.TextSize = 15
    m.Parent = box
    Instance.new("UICorner", m).CornerRadius = UDim.new(0, 6)

    local p = Instance.new("TextButton")
    p.Size = UDim2.fromOffset(32, 26)
    p.Position = UDim2.new(1, -38, 0, 6)
    p.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
    p.Text = "+"
    p.TextColor3 = Color3.fromRGB(255, 255, 255)
    p.Font = Enum.Font.GothamBold
    p.TextSize = 15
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

CreateButton(PhysPage, "🧹 Limpar Toda Física do Corpo", Color3.fromRGB(52, 73, 94), function()
    local _, _, root = getChar()
    for _, name in ipairs({"Cosmic_Spin", "Cosmic_Float", "Cosmic_Tilt"}) do
        local obj = root:FindFirstChild(name)
        if obj then obj:Destroy() end
    end
    SpinActive = false
    FloatActive = false
    Notify("Física do corpo resetada!", Color3.fromRGB(255, 180, 60))
end)

-- Atualiza Preview e limpa referências antigas quando o jogador renasce
LocalPlayer.CharacterAdded:Connect(function()
    ControlledAccessories = {}
    ActiveHandles = {}
    SelectedAccName = nil
    SelectedLabel.Text = "Nenhum acessório selecionado"
    task.wait(0.8)
    RebuildCharacterPreview()
end)

-- =========================================================================
-- 5. INICIALIZAÇÃO COM A TELA DO METEORO
-- =========================================================================
task.spawn(RebuildCharacterPreview)

PlayMeteorLoading(function()
    local targetSize = IsPortrait and UDim2.new(0.95, 0, 0.84, 0) or UDim2.new(0, 720, 0, 460)
    MainFrame.Size = UDim2.new(0, 40, 0, 40)
    MainFrame.Visible = true
    TweenService:Create(MainFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = targetSize
    }):Play()
    RebuildCharacterPreview()
    Notify("Cosmic Studio Hub v3.0 pronto!", Color3.fromRGB(0, 210, 211))
end)
