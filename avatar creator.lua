-- [[ COSMIC AVATAR HUB v2.0 - UNIVERSAL ]]
-- Funciona em PC e Mobile (Delta, Hydrogen, Solara, Wave, Fluxus, etc.)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local InsertService = game:GetService("InsertService")

local LocalPlayer = Players.LocalPlayer

local function getChar()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    return char, hum
end

-- Parent seguro para funcionar em qualquer executor e não sumir ao morrer
local SafeParent = (gethui and gethui())
if not SafeParent then
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    SafeParent = (ok and core) or LocalPlayer:WaitForChild("PlayerGui")
end

-- Remove versão anterior se já estiver aberta
if SafeParent:FindFirstChild("CosmicAvatarHubV2") then
    SafeParent.CosmicAvatarHubV2:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CosmicAvatarHubV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = SafeParent

-- =========================================================================
-- 1. TELA DE LOADING: METEORO CAINDO NA TERRA (0% -> 100% IMPACTO)
-- =========================================================================
local function PlayMeteorLoading(onComplete)
    local LoadFrame = Instance.new("Frame")
    LoadFrame.Name = "MeteorLoading"
    LoadFrame.Size = UDim2.fromScale(1, 1)
    LoadFrame.BackgroundColor3 = Color3.fromRGB(5, 7, 18)
    LoadFrame.BorderSizePixel = 0
    LoadFrame.ZIndex = 100
    LoadFrame.ClipsDescendants = true
    LoadFrame.Parent = ScreenGui

    local BgGrad = Instance.new("UIGradient")
    BgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 6, 16)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(12, 10, 32)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 12, 38))
    })
    BgGrad.Rotation = 45
    BgGrad.Parent = LoadFrame

    -- Estrelas cintilantes
    local stars = {}
    for i = 1, 55 do
        local star = Instance.new("Frame")
        local s = math.random(2, 4)
        star.Size = UDim2.fromOffset(s, s)
        star.Position = UDim2.fromScale(math.random() * 0.98, math.random() * 0.98)
        star.BackgroundColor3 = Color3.fromRGB(220, 235, 255)
        star.BackgroundTransparency = math.random(2, 7) / 10
        star.BorderSizePixel = 0
        star.ZIndex = 101
        star.Parent = LoadFrame
        Instance.new("UICorner", star).CornerRadius = UDim.new(1, 0)
        table.insert(stars, star)

        task.spawn(function()
            while LoadFrame.Parent do
                local tw = TweenService:Create(star, TweenInfo.new(math.random(8, 18)/10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    BackgroundTransparency = math.random(1, 9) / 10
                })
                tw:Play()
                tw.Completed:Wait()
            end
        end)
    end

    -- Planeta Terra (Canto inferior direito)
    local EarthPos = UDim2.new(0.76, 0, 0.65, 0)
    local EarthGlow = Instance.new("Frame")
    EarthGlow.Size = UDim2.fromOffset(230, 230)
    EarthGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    EarthGlow.Position = EarthPos
    EarthGlow.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
    EarthGlow.BackgroundTransparency = 0.82
    EarthGlow.BorderSizePixel = 0
    EarthGlow.ZIndex = 102
    EarthGlow.Parent = LoadFrame
    Instance.new("UICorner", EarthGlow).CornerRadius = UDim.new(1, 0)
    Instance.new("UIAspectRatioConstraint", EarthGlow)

    local Earth = Instance.new("Frame")
    Earth.Size = UDim2.fromOffset(175, 175)
    Earth.AnchorPoint = Vector2.new(0.5, 0.5)
    Earth.Position = EarthPos
    Earth.BackgroundColor3 = Color3.fromRGB(14, 92, 173)
    Earth.BorderSizePixel = 0
    Earth.ClipsDescendants = true
    Earth.ZIndex = 103
    Earth.Parent = LoadFrame
    Instance.new("UICorner", Earth).CornerRadius = UDim.new(1, 0)
    Instance.new("UIAspectRatioConstraint", Earth)

    local EarthGrad = Instance.new("UIGradient")
    EarthGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 165, 255)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(16, 95, 185)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 25, 65))
    })
    EarthGrad.Rotation = 35
    EarthGrad.Parent = Earth

    local EarthStroke = Instance.new("UIStroke")
    EarthStroke.Color = Color3.fromRGB(110, 215, 255)
    EarthStroke.Thickness = 3
    EarthStroke.Transparency = 0.35
    EarthStroke.Parent = Earth

    -- Continentes estilizados dentro da Terra
    local function addContinent(pos, size, rot)
        local c = Instance.new("Frame")
        c.Position = pos
        c.Size = size
        c.Rotation = rot
        c.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
        c.BackgroundTransparency = 0.1
        c.BorderSizePixel = 0
        c.ZIndex = 104
        c.Parent = Earth
        Instance.new("UICorner", c).CornerRadius = UDim.new(0.45, 0)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(Color3.fromRGB(68, 225, 130), Color3.fromRGB(22, 115, 65))
        g.Parent = c
    end
    addContinent(UDim2.fromScale(0.12, 0.18), UDim2.fromScale(0.42, 0.28), 18)
    addContinent(UDim2.fromScale(0.52, 0.45), UDim2.fromScale(0.38, 0.35), -15)
    addContinent(UDim2.fromScale(0.20, 0.62), UDim2.fromScale(0.26, 0.22), 10)

    -- Nuvens sutis passando pela Terra
    local Cloud = Instance.new("Frame")
    Cloud.Size = UDim2.fromScale(0.55, 0.11)
    Cloud.Position = UDim2.fromScale(-0.3, 0.32)
    Cloud.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Cloud.BackgroundTransparency = 0.45
    Cloud.BorderSizePixel = 0
    Cloud.ZIndex = 105
    Cloud.Parent = Earth
    Instance.new("UICorner", Cloud).CornerRadius = UDim.new(1, 0)
    TweenService:Create(Cloud, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
        Position = UDim2.fromScale(1.1, 0.32)
    }):Play()

    -- Meteoro em chamas
    local StartPos = UDim2.new(0.12, 0, 0.14, 0)
    local ImpactPos = UDim2.new(0.73, 0, 0.61, 0)

    local Meteor = Instance.new("Frame")
    Meteor.Size = UDim2.fromOffset(44, 44)
    Meteor.AnchorPoint = Vector2.new(0.5, 0.5)
    Meteor.Position = StartPos
    Meteor.BackgroundColor3 = Color3.fromRGB(255, 145, 0)
    Meteor.BorderSizePixel = 0
    Meteor.ZIndex = 110
    Meteor.Parent = LoadFrame
    Instance.new("UICorner", Meteor).CornerRadius = UDim.new(1, 0)
    Instance.new("UIAspectRatioConstraint", Meteor)

    local MeteorGrad = Instance.new("UIGradient")
    MeteorGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 220)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 130, 15)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 30, 10))
    })
    MeteorGrad.Rotation = 45
    MeteorGrad.Parent = Meteor

    local MeteorAura = Instance.new("UIStroke")
    MeteorAura.Color = Color3.fromRGB(255, 95, 20)
    MeteorAura.Thickness = 6
    MeteorAura.Transparency = 0.25
    MeteorAura.Parent = Meteor

    -- Núcleo rochoso escuro dentro do meteoro
    local RockCore = Instance.new("Frame")
    RockCore.Size = UDim2.fromScale(0.62, 0.62)
    RockCore.AnchorPoint = Vector2.new(0.5, 0.5)
    RockCore.Position = UDim2.fromScale(0.5, 0.5)
    RockCore.BackgroundColor3 = Color3.fromRGB(65, 30, 25)
    RockCore.BorderSizePixel = 0
    RockCore.ZIndex = 111
    RockCore.Parent = Meteor
    Instance.new("UICorner", RockCore).CornerRadius = UDim.new(1, 0)

    -- HUD de Carregamento (Barra + Porcentagem)
    local HudContainer = Instance.new("Frame")
    HudContainer.Size = UDim2.new(0, 380, 0, 100)
    HudContainer.AnchorPoint = Vector2.new(0.5, 1)
    HudContainer.Position = UDim2.new(0.5, 0, 0.92, 0)
    HudContainer.BackgroundTransparency = 1
    HudContainer.ZIndex = 115
    HudContainer.Parent = LoadFrame

    local TitleLoad = Instance.new("TextLabel")
    TitleLoad.Size = UDim2.new(1, 0, 0, 30)
    TitleLoad.BackgroundTransparency = 1
    TitleLoad.Text = "COSMIC AVATAR ENGINE"
    TitleLoad.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLoad.Font = Enum.Font.GothamBlack
    TitleLoad.TextSize = 22
    TitleLoad.ZIndex = 116
    TitleLoad.Parent = HudContainer

    local StatusText = Instance.new("TextLabel")
    StatusText.Size = UDim2.new(0.75, 0, 0, 22)
    StatusText.Position = UDim2.new(0, 0, 0, 34)
    StatusText.BackgroundTransparency = 1
    StatusText.Text = "Aproximando meteoro do sistema..."
    StatusText.TextColor3 = Color3.fromRGB(165, 195, 255)
    StatusText.Font = Enum.Font.GothamMedium
    StatusText.TextSize = 13
    StatusText.TextXAlignment = Enum.TextXAlignment.Left
    StatusText.ZIndex = 116
    StatusText.Parent = HudContainer

    local PercentText = Instance.new("TextLabel")
    PercentText.Size = UDim2.new(0.25, 0, 0, 22)
    PercentText.Position = UDim2.new(0.75, 0, 0, 34)
    PercentText.BackgroundTransparency = 1
    PercentText.Text = "0%"
    PercentText.TextColor3 = Color3.fromRGB(255, 180, 60)
    PercentText.Font = Enum.Font.GothamBold
    PercentText.TextSize = 14
    PercentText.TextXAlignment = Enum.TextXAlignment.Right
    PercentText.ZIndex = 116
    PercentText.Parent = HudContainer

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, 0, 0, 12)
    BarBg.Position = UDim2.new(0, 0, 0, 64)
    BarBg.BackgroundColor3 = Color3.fromRGB(20, 24, 45)
    BarBg.BorderSizePixel = 0
    BarBg.ZIndex = 116
    BarBg.Parent = HudContainer
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)
    local BarStroke = Instance.new("UIStroke")
    BarStroke.Color = Color3.fromRGB(70, 90, 150)
    BarStroke.Thickness = 1.5
    BarStroke.Parent = BarBg

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(255, 140, 30)
    BarFill.BorderSizePixel = 0
    BarFill.ZIndex = 117
    BarFill.Parent = BarBg
    Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)
    local FillGrad = Instance.new("UIGradient")
    FillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(108, 92, 231)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 120, 40)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 225, 100))
    })
    FillGrad.Parent = BarFill

    -- Loop de queda do meteoro + rastro de brasas
    local duration = 3.6 -- Duração total até o impacto
    local elapsed = 0
    local trailTimer = 0
    local finished = false

    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        if finished then return end
        elapsed = math.min(elapsed + dt, duration)
        local t = elapsed / duration
        -- Curva de aceleração gravitacional (começa suave e acelera na entrada da atmosfera)
        local alpha = math.pow(t, 1.45)
        local pct = math.floor(alpha * 100)

        -- Move o meteoro até a Terra
        Meteor.Position = UDim2.new(
            StartPos.X.Scale + (ImpactPos.X.Scale - StartPos.X.Scale) * alpha, 0,
            StartPos.Y.Scale + (ImpactPos.Y.Scale - StartPos.Y.Scale) * alpha, 0
        )
        -- Aumenta levemente o brilho perto da atmosfera
        local s = 44 + (alpha * 10)
        Meteor.Size = UDim2.fromOffset(s, s)

        -- Atualiza barra e textos
        BarFill.Size = UDim2.new(alpha, 0, 1, 0)
        PercentText.Text = pct .. "%"

        if pct < 30 then
            StatusText.Text = "Conectando ao Catálogo Universal..."
        elseif pct < 65 then
            StatusText.Text = "Entrando na atmosfera (R6/R15 Engine)..."
        elseif pct < 92 then
            StatusText.Text = "Carregando módulos visuais..."
        else
            StatusText.Text = "IMPACTO IMINENTE!"
            StatusText.TextColor3 = Color3.fromRGB(255, 110, 90)
        end

        -- Spawna partículas de fogo no rastro
        trailTimer += dt
        if trailTimer >= 0.022 then
            trailTimer = 0
            local ember = Instance.new("Frame")
            local es = math.random(12, 26)
            ember.Size = UDim2.fromOffset(es, es)
            ember.AnchorPoint = Vector2.new(0.5, 0.5)
            ember.Position = Meteor.Position + UDim2.fromOffset(math.random(-8, 8), math.random(-8, 8))
            ember.BackgroundColor3 = (math.random(1, 2) == 1) and Color3.fromRGB(255, 110, 20) or Color3.fromRGB(255, 200, 60)
            ember.BackgroundTransparency = 0.15
            ember.BorderSizePixel = 0
            ember.ZIndex = 109
            ember.Parent = LoadFrame
            Instance.new("UICorner", ember).CornerRadius = UDim.new(1, 0)

            local tw = TweenService:Create(ember, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(2, 2),
                BackgroundTransparency = 1
            })
            tw:Play()
            tw.Completed:Connect(function() ember:Destroy() end)
        end

        -- IMPACTO EM 100%!
        if t >= 1 then
            finished = true
            conn:Disconnect()
            PercentText.Text = "100%"
            StatusText.Text = "IMPACTO CONCLUÍDO!"
            StatusText.TextColor3 = Color3.fromRGB(100, 255, 160)
            Meteor.Visible = false

            -- Onda de Choque (Shockwave)
            local Shockwave = Instance.new("Frame")
            Shockwave.Size = UDim2.fromOffset(20, 20)
            Shockwave.AnchorPoint = Vector2.new(0.5, 0.5)
            Shockwave.Position = ImpactPos
            Shockwave.BackgroundTransparency = 1
            Shockwave.ZIndex = 120
            Shockwave.Parent = LoadFrame
            Instance.new("UICorner", Shockwave).CornerRadius = UDim.new(1, 0)
            local SwStroke = Instance.new("UIStroke")
            SwStroke.Color = Color3.fromRGB(255, 190, 80)
            SwStroke.Thickness = 8
            SwStroke.Parent = Shockwave

            TweenService:Create(Shockwave, TweenInfo.new(0.65, Enum.EasingStyle.Expo, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(550, 550)
            }):Play()
            TweenService:Create(SwStroke, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Transparency = 1,
                Thickness = 1
            }):Play()

            -- Flash de impacto
            local Flash = Instance.new("Frame")
            Flash.Size = UDim2.fromScale(1, 1)
            Flash.BackgroundColor3 = Color3.fromRGB(255, 220, 170)
            Flash.BackgroundTransparency = 0.45
            Flash.BorderSizePixel = 0
            Flash.ZIndex = 125
            Flash.Parent = LoadFrame
            TweenService:Create(Flash, TweenInfo.new(0.55, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()

            -- Cratera brilhante na Terra
            local Crater = Instance.new("Frame")
            Crater.Size = UDim2.fromOffset(32, 32)
            Crater.AnchorPoint = Vector2.new(0.5, 0.5)
            Crater.Position = UDim2.fromScale(0.32, 0.35)
            Crater.BackgroundColor3 = Color3.fromRGB(255, 90, 20)
            Crater.BackgroundTransparency = 0.2
            Crater.BorderSizePixel = 0
            Crater.ZIndex = 106
            Crater.Parent = Earth
            Instance.new("UICorner", Crater).CornerRadius = UDim.new(1, 0)

            -- Tremor leve de tela
            task.spawn(function()
                for i = 1, 8 do
                    LoadFrame.Position = UDim2.fromOffset(math.random(-10, 10), math.random(-10, 10))
                    task.wait(0.03)
                end
                LoadFrame.Position = UDim2.fromScale(0, 0)
            end)

            task.wait(0.75)
            -- Desaparece suavemente e abre o Hub
            TweenService:Create(LoadFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
            for _, obj in ipairs(LoadFrame:GetDescendants()) do
                if obj:IsA("GuiObject") then
                    pcall(function() TweenService:Create(obj, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play() end)
                    if obj:IsA("TextLabel") then
                        pcall(function() TweenService:Create(obj, TweenInfo.new(0.4), {TextTransparency = 1}):Play() end)
                    end
                elseif obj:IsA("UIStroke") then
                    pcall(function() TweenService:Create(obj, TweenInfo.new(0.4), {Transparency = 1}):Play() end)
                end
            end
            task.wait(0.48)
            LoadFrame:Destroy()
            if onComplete then onComplete() end
        end
    end)
end

-- =========================================================================
-- 2. MOTOR DE AVATAR & UTILITÁRIOS (BACKUPS, GETOBJECTS, KORBLOX, CLONER)
-- =========================================================================
local OriginalState = {
    Accessories = {},
    Shirt = nil,
    Pants = nil,
    ShirtGraphic = nil,
    FaceTexture = nil
}

local function SaveOriginalAvatar()
    local char = getChar()
    OriginalState.Accessories = {}
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Accessory") or v:IsA("Hat") then
            table.insert(OriginalState.Accessories, v:Clone())
        elseif v:IsA("Shirt") then
            OriginalState.Shirt = v.ShirtTemplate
        elseif v:IsA("Pants") then
            OriginalState.Pants = v.PantsTemplate
        elseif v:IsA("ShirtGraphic") then
            OriginalState.ShirtGraphic = v.Graphic
        end
    end
    local head = char:FindFirstChild("Head")
    if head and head:FindFirstChild("face") then
        OriginalState.FaceTexture = head.face.Texture
    end
end
task.spawn(SaveOriginalAvatar)

-- Sistema Toast de Notificações
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(0, 290, 1, -20)
ToastHolder.Position = UDim2.new(1, -305, 0, 10)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 90
ToastHolder.Parent = ScreenGui

local ToastLayout = Instance.new("UIListLayout")
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.Padding = UDim.new(0, 8)
ToastLayout.Parent = ToastHolder

local function Notify(msg, accentColor)
    accentColor = accentColor or Color3.fromRGB(0, 210, 211)
    local Toast = Instance.new("Frame")
    Toast.Size = UDim2.new(1, 0, 0, 44)
    Toast.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
    Toast.BackgroundTransparency = 0.08
    Toast.BorderSizePixel = 0
    Toast.ZIndex = 91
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
    Strip.ZIndex = 92
    Strip.Parent = Toast
    Instance.new("UICorner", Strip).CornerRadius = UDim.new(1, 0)

    local Txt = Instance.new("TextLabel")
    Txt.Size = UDim2.new(1, -24, 1, 0)
    Txt.Position = UDim2.new(0, 18, 0, 0)
    Txt.BackgroundTransparency = 1
    Txt.Text = msg
    Txt.TextColor3 = Color3.fromRGB(245, 248, 255)
    Txt.Font = Enum.Font.GothamMedium
    Txt.TextSize = 13
    Txt.TextWrapped = true
    Txt.TextXAlignment = Enum.TextXAlignment.Left
    Txt.ZIndex = 92
    Txt.Parent = Toast

    task.delay(3, function()
        if Toast.Parent then
            TweenService:Create(Toast, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
            TweenService:Create(Txt, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
            TweenService:Create(st, TweenInfo.new(0.35), {Transparency = 1}):Play()
            task.wait(0.36)
            Toast:Destroy()
        end
    end)
end

-- Carregador Universal de Assets (GetObjects -> InsertService)
local function FetchAssetObjects(assetId)
    local ok, objs = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(assetId))
    end)
    if ok and objs and #objs > 0 then
        return objs
    end
    local ok2, model = pcall(function()
        return InsertService:LoadAsset(tonumber(assetId))
    end)
    if ok2 and model then
        return model:GetChildren()
    end
    return nil
end

local function EquipAssetById(assetId, customName)
    local id = tonumber(assetId)
    if not id then
        Notify("ID inválido! Digite apenas números.", Color3.fromRGB(255, 90, 90))
        return
    end
    local char, hum = getChar()
    Notify("Carregando item (" .. (customName or id) .. ")...", Color3.fromRGB(108, 92, 231))

    task.spawn(function()
        local objs = FetchAssetObjects(id)
        if not objs or #objs == 0 then
            Notify("Falha ao carregar o asset " .. id .. ". Verifique o ID.", Color3.fromRGB(255, 90, 90))
            return
        end

        local equippedAny = false
        for _, item in ipairs(objs) do
            if item:IsA("Accessory") or item:IsA("Hat") then
                local clone = item:Clone()
                local okAcc = pcall(function() hum:AddAccessory(clone) end)
                if not okAcc or clone.Parent ~= char then
                    clone.Parent = char
                end
                equippedAny = true
            elseif item:IsA("Shirt") then
                for _, old in ipairs(char:GetChildren()) do if old:IsA("Shirt") then old:Destroy() end end
                item:Clone().Parent = char
                equippedAny = true
            elseif item:IsA("Pants") then
                for _, old in ipairs(char:GetChildren()) do if old:IsA("Pants") then old:Destroy() end end
                item:Clone().Parent = char
                equippedAny = true
            elseif item:IsA("ShirtGraphic") then
                for _, old in ipairs(char:GetChildren()) do if old:IsA("ShirtGraphic") then old:Destroy() end end
                item:Clone().Parent = char
                equippedAny = true
            elseif item:IsA("Decal") then
                local head = char:FindFirstChild("Head")
                if head then
                    local face = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
                    if face then
                        face.Texture = item.Texture
                    else
                        item:Clone().Parent = head
                    end
                    equippedAny = true
                end
            elseif item:IsA("Tool") then
                item:Clone().Parent = LocalPlayer:WaitForChild("Backpack")
                equippedAny = true
            end
        end

        if equippedAny then
            Notify("Equipado: " .. (customName or ("ID " .. id)), Color3.fromRGB(46, 204, 113))
        else
            Notify("Tipo de item não suportado diretamente.", Color3.fromRGB(255, 180, 60))
        end
    end)
end

-- Headless & Korblox Universais (R6 & R15)
local HeadlessActive = false
local KorbloxActive = false
local HeadlessConn = nil

local function ToggleHeadless(enable)
    local char = getChar()
    local head = char:FindFirstChild("Head")
    if not head then return end

    if HeadlessConn then HeadlessConn:Disconnect(); HeadlessConn = nil end

    if enable then
        HeadlessActive = true
        head.Transparency = 1
        local face = head:FindFirstChild("face")
        if face then face.Transparency = 1 end
        for _, m in ipairs(head:GetChildren()) do
            if m.Name == "CosmicHeadlessMesh" then m:Destroy() end
        end
        local mesh = Instance.new("SpecialMesh")
        mesh.Name = "CosmicHeadlessMesh"
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = "rbxassetid://1095708"
        mesh.Scale = Vector3.new(0.001, 0.001, 0.001)
        mesh.Parent = head

        HeadlessConn = head:GetPropertyChangedSignal("Transparency"):Connect(function()
            if HeadlessActive and head.Transparency ~= 1 then head.Transparency = 1 end
        end)
        Notify("Headless ativado (Local)!", Color3.fromRGB(0, 210, 211))
    else
        HeadlessActive = false
        head.Transparency = 0
        local face = head:FindFirstChild("face")
        if face then face.Transparency = 0 end
        for _, m in ipairs(head:GetChildren()) do
            if m.Name == "CosmicHeadlessMesh" then m:Destroy() end
        end
        Notify("Cabeça restaurada!", Color3.fromRGB(255, 180, 60))
    end
end

local function ToggleKorblox(enable)
    local char = getChar()
    local r6Leg = char:FindFirstChild("Right Leg")
    local r15Upper = char:FindFirstChild("RightUpperLeg")
    local r15Lower = char:FindFirstChild("RightLowerLeg")
    local r15Foot = char:FindFirstChild("RightFoot")

    -- Limpa instância visual anterior
    if char:FindFirstChild("CosmicKorbloxPart") then char.CosmicKorbloxPart:Destroy() end

    if enable then
        KorbloxActive = true
        if r6Leg then
            for _, c in ipairs(r6Leg:GetChildren()) do
                if c:IsA("SpecialMesh") or c:IsA("CharacterMesh") then c:Destroy() end
            end
            r6Leg.Color = Color3.fromRGB(64, 64, 64)
            local m = Instance.new("SpecialMesh")
            m.Name = "CosmicKorbloxMesh"
            m.MeshType = Enum.MeshType.FileMesh
            m.MeshId = "rbxassetid://101851696"
            m.TextureId = "rbxassetid://101851254"
            m.Scale = Vector3.new(1, 1, 1)
            m.Parent = r6Leg
        elseif r15Upper then
            r15Upper.Transparency = 1
            if r15Lower then r15Lower.Transparency = 1 end
            if r15Foot then r15Foot.Transparency = 1 end

            local fakeLeg = Instance.new("Part")
            fakeLeg.Name = "CosmicKorbloxPart"
            fakeLeg.Size = Vector3.new(1, 2, 1)
            fakeLeg.CanCollide = false
            fakeLeg.Massless = true
            fakeLeg.Color = Color3.fromRGB(64, 64, 64)
            fakeLeg.CFrame = r15Upper.CFrame * CFrame.new(0, -0.35, 0)
            fakeLeg.Parent = char

            local m = Instance.new("SpecialMesh")
            m.MeshType = Enum.MeshType.FileMesh
            m.MeshId = "rbxassetid://101851696"
            m.TextureId = "rbxassetid://101851254"
            m.Scale = Vector3.new(1, 1, 1)
            m.Parent = fakeLeg

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = r15Upper
            weld.Part1 = fakeLeg
            weld.Parent = fakeLeg
        end
        Notify("Korblox Right Leg ativado!", Color3.fromRGB(0, 210, 211))
    else
        KorbloxActive = false
        if r6Leg then
            for _, c in ipairs(r6Leg:GetChildren()) do
                if c.Name == "CosmicKorbloxMesh" then c:Destroy() end
            end
        elseif r15Upper then
            r15Upper.Transparency = 0
            if r15Lower then r15Lower.Transparency = 0 end
            if r15Foot then r15Foot.Transparency = 0 end
        end
        Notify("Perna restaurada!", Color3.fromRGB(255, 180, 60))
    end
end

-- =========================================================================
-- 3. CONSTRUÇÃO DO HUB PRINCIPAL (COSMIC GLASSMORPHISM)
-- =========================================================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainHub"
MainFrame.Size = UDim2.new(0, 610, 0, 410)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 15, 26)
MainFrame.BackgroundTransparency = 0.04
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(108, 92, 231)
MainStroke.Thickness = 1.6
MainStroke.Transparency = 0.25
MainStroke.Parent = MainFrame

-- Responsividade automática em telas menores (Mobile)
local SizeConstraint = Instance.new("UISizeConstraint")
SizeConstraint.MaxSize = Vector2.new(610, 410)
SizeConstraint.MinSize = Vector2.new(440, 310)
SizeConstraint.Parent = MainFrame

-- Botão Flutuante (Minimizado)
local FloatingOrb = Instance.new("TextButton")
FloatingOrb.Size = UDim2.fromOffset(52, 52)
FloatingOrb.Position = UDim2.new(0.03, 0, 0.2, 0)
FloatingOrb.BackgroundColor3 = Color3.fromRGB(18, 21, 38)
FloatingOrb.Text = "☄️"
FloatingOrb.TextSize = 24
FloatingOrb.Visible = false
FloatingOrb.Parent = ScreenGui
Instance.new("UICorner", FloatingOrb).CornerRadius = UDim.new(1, 0)
local OrbStroke = Instance.new("UIStroke")
OrbStroke.Color = Color3.fromRGB(0, 210, 211)
OrbStroke.Thickness = 2
OrbStroke.Parent = FloatingOrb

-- Sistema Universal de Arrastar (PC + Mobile Touch)
local function MakeDraggable(dragHandle, target)
    local dragging, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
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

-- Sidebar Esquerda
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 165, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 21, 36)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local LogoLabel = Instance.new("TextLabel")
LogoLabel.Size = UDim2.new(1, -20, 0, 50)
LogoLabel.Position = UDim2.new(0, 12, 0, 8)
LogoLabel.BackgroundTransparency = 1
LogoLabel.Text = "☄️ COSMIC\nCATALOG v2"
LogoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoLabel.Font = Enum.Font.GothamBlack
LogoLabel.TextSize = 15
LogoLabel.TextXAlignment = Enum.TextXAlignment.Left
LogoLabel.Parent = Sidebar

local NavList = Instance.new("Frame")
NavList.Size = UDim2.new(1, -16, 1, -110)
NavList.Position = UDim2.new(0, 8, 0, 68)
NavList.BackgroundTransparency = 1
NavList.Parent = Sidebar
local NavLayout = Instance.new("UIListLayout")
NavLayout.Padding = UDim.new(0, 6)
NavLayout.Parent = NavList

local BadgeFE = Instance.new("TextLabel")
BadgeFE.Size = UDim2.new(1, -16, 0, 30)
BadgeFE.Position = UDim2.new(0, 8, 1, -38)
BadgeFE.BackgroundColor3 = Color3.fromRGB(28, 32, 54)
BadgeFE.Text = "⚡ Client-Side FE"
BadgeFE.TextColor3 = Color3.fromRGB(0, 210, 211)
BadgeFE.Font = Enum.Font.GothamBold
BadgeFE.TextSize = 11
BadgeFE.Parent = Sidebar
Instance.new("UICorner", BadgeFE).CornerRadius = UDim.new(0, 6)

-- Barra Superior Direita
local TopHeader = Instance.new("Frame")
TopHeader.Size = UDim2.new(1, -165, 0, 46)
TopHeader.Position = UDim2.new(0, 165, 0, 0)
TopHeader.BackgroundTransparency = 1
TopHeader.Parent = MainFrame
MakeDraggable(TopHeader, MainFrame)
MakeDraggable(Sidebar, MainFrame)
MakeDraggable(FloatingOrb, FloatingOrb)

local PageTitle = Instance.new("TextLabel")
PageTitle.Size = UDim2.new(1, -90, 1, 0)
PageTitle.Position = UDim2.new(0, 16, 0, 0)
PageTitle.BackgroundTransparency = 1
PageTitle.Text = "Catálogo Universal"
PageTitle.TextColor3 = Color3.fromRGB(240, 244, 255)
PageTitle.Font = Enum.Font.GothamBold
PageTitle.TextSize = 16
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Parent = TopHeader

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(28, 28)
MinBtn.Position = UDim2.new(1, -68, 0, 9)
MinBtn.BackgroundColor3 = Color3.fromRGB(38, 44, 72)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = TopHeader
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(28, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 9)
CloseBtn.BackgroundColor3 = Color3.fromRGB(205, 55, 70)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = TopHeader
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingOrb.Visible = true
end)
FloatingOrb.MouseButton1Click:Connect(function()
    FloatingOrb.Visible = false
    MainFrame.Visible = true
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightControl then
        local vis = not MainFrame.Visible
        MainFrame.Visible = vis
        FloatingOrb.Visible = not vis
    end
end)

-- Container de Páginas
local PagesContainer = Instance.new("Frame")
PagesContainer.Size = UDim2.new(1, -181, 1, -56)
PagesContainer.Position = UDim2.new(0, 173, 0, 48)
PagesContainer.BackgroundTransparency = 1
PagesContainer.Parent = MainFrame

local Pages = {}
local NavButtons = {}

local function CreateTab(name, icon, titleText)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(26, 30, 50)
    btn.BackgroundTransparency = 1
    btn.Text = "  " .. icon .. "  " .. name
    btn.TextColor3 = Color3.fromRGB(165, 175, 205)
    btn.Font = Enum.Font.GothamSemiBold
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = NavList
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
    page.Parent = PagesContainer

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        for _, b in pairs(NavButtons) do
            TweenService:Create(b, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(165, 175, 205)}):Play()
        end
        page.Visible = true
        PageTitle.Text = titleText
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(108, 92, 231), TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)

    Pages[name] = page
    NavButtons[name] = btn
    return page, btn
end

local CatalogPage, FirstBtn = CreateTab("Catálogo", "🛍️", "Catálogo & Busca por ID")
local SpecialsPage = CreateTab("Especiais", "💀", "Headless, Korblox & Cores")
local ClonerPage = CreateTab("Clonar", "👥", "Clonar Avatar do Servidor")
local ExtrasPage = CreateTab("Extras", "⚙️", "Físicas, Escala & Aura")

-- Ativa a primeira aba
CatalogPage.Visible = true
FirstBtn.BackgroundTransparency = 0
FirstBtn.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
FirstBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

-- =========================================================================
-- ABA 1: CATÁLOGO + BUSCA + GRID COM IMAGENS REAIS
-- =========================================================================
local SearchRow = Instance.new("Frame")
SearchRow.Size = UDim2.new(1, -8, 0, 38)
SearchRow.BackgroundTransparency = 1
SearchRow.Parent = CatalogPage

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -110, 1, 0)
SearchBox.BackgroundColor3 = Color3.fromRGB(24, 28, 46)
SearchBox.PlaceholderText = "Digite o ID ou Nome (ex: Dominus, 1365767)..."
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = SearchRow
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 8)
local sbPadding = Instance.new("UIPadding")
sbPadding.PaddingLeft = UDim.new(0, 10)
sbPadding.Parent = SearchBox

local ActionSearchBtn = Instance.new("TextButton")
ActionSearchBtn.Size = UDim2.new(0, 102, 1, 0)
ActionSearchBtn.Position = UDim2.new(1, -102, 0, 0)
ActionSearchBtn.BackgroundColor3 = Color3.fromRGB(0, 184, 148)
ActionSearchBtn.Text = "Equipar / Buscar"
ActionSearchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ActionSearchBtn.Font = Enum.Font.GothamBold
ActionSearchBtn.TextSize = 12
ActionSearchBtn.Parent = SearchRow
Instance.new("UICorner", ActionSearchBtn).CornerRadius = UDim.new(0, 8)

local GridHolder = Instance.new("Frame")
GridHolder.Size = UDim2.new(1, -8, 0, 300)
GridHolder.Position = UDim2.new(0, 0, 0, 48)
GridHolder.BackgroundTransparency = 1
GridHolder.AutomaticSize = Enum.AutomaticSize.Y
GridHolder.Parent = CatalogPage

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0, 132, 0, 155)
GridLayout.CellPadding = UDim2.new(0, 8, 0, 8)
GridLayout.Parent = GridHolder

local PresetCatalog = {
    {name = "Dominus Empyreus", id = 21070012},
    {name = "Valkyrie Helm", id = 1365767},
    {name = "Dominus Messor", id = 64444871},
    {name = "Clockworks Shades", id = 11748356},
    {name = "Majestic Ice Wings", id = 188702967},
    {name = "Gilded Wings", id = 250405532},
    {name = "Demon Skeleton Wings", id = 133554007},
    {name = "Black Wings", id = 215719598},
    {name = "DIY Dominus", id = 151789690},
    {name = "Hockey Mask", id = 5161514},
    {name = "Super Happy Face", id = 494291269},
    {name = "DIY Valk", id = 2222631729}
}

local function RenderCatalogItems(list)
    for _, child in ipairs(GridHolder:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for _, item in ipairs(list) do
        local Card = Instance.new("Frame")
        Card.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
        Card.BorderSizePixel = 0
        Card.Parent = GridHolder
        Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 8)
        local cStroke = Instance.new("UIStroke")
        cStroke.Color = Color3.fromRGB(48, 56, 92)
        cStroke.Thickness = 1
        cStroke.Parent = Card

        local Thumb = Instance.new("ImageLabel")
        Thumb.Size = UDim2.new(1, -16, 0, 82)
        Thumb.Position = UDim2.new(0, 8, 0, 6)
        Thumb.BackgroundColor3 = Color3.fromRGB(15, 18, 30)
        Thumb.Image = "rbxthumb://type=Asset&id=" .. tostring(item.id) .. "&w=150&h=150"
        Thumb.ScaleType = Enum.ScaleType.Fit
        Thumb.Parent = Card
        Instance.new("UICorner", Thumb).CornerRadius = UDim.new(0, 6)

        local NameLbl = Instance.new("TextLabel")
        NameLbl.Size = UDim2.new(1, -12, 0, 28)
        NameLbl.Position = UDim2.new(0, 6, 0, 91)
        NameLbl.BackgroundTransparency = 1
        NameLbl.Text = item.name
        NameLbl.TextColor3 = Color3.fromRGB(235, 240, 255)
        NameLbl.Font = Enum.Font.GothamSemiBold
        NameLbl.TextSize = 11
        NameLbl.TextWrapped = true
        NameLbl.Parent = Card

        local EqBtn = Instance.new("TextButton")
        EqBtn.Size = UDim2.new(1, -14, 0, 26)
        EqBtn.Position = UDim2.new(0, 7, 1, -32)
        EqBtn.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
        EqBtn.Text = "Equipar"
        EqBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        EqBtn.Font = Enum.Font.GothamBold
        EqBtn.TextSize = 11
        EqBtn.Parent = Card
        Instance.new("UICorner", EqBtn).CornerRadius = UDim.new(0, 6)

        EqBtn.MouseButton1Click:Connect(function()
            EquipAssetById(item.id, item.name)
        end)
    end
end
RenderCatalogItems(PresetCatalog)

ActionSearchBtn.MouseButton1Click:Connect(function()
    local q = SearchBox.Text
    if q == "" then
        RenderCatalogItems(PresetCatalog)
        return
    end
    if tonumber(q) then
        EquipAssetById(tonumber(q))
        return
    end

    -- Busca na API pública via Proxy (se suportado pelo executor) + filtro local
    Notify("Buscando '" .. q .. "' no catálogo...", Color3.fromRGB(0, 210, 211))
    task.spawn(function()
        local results = {}
        local ok = pcall(function()
            local url = "https://catalog.roproxy.com/v1/search/items/details?Category=1&Keyword=" .. HttpService:UrlEncode(q) .. "&Limit=12"
            local raw = game:HttpGet(url)
            local decoded = HttpService:JSONDecode(raw)
            if decoded and decoded.data then
                for _, d in ipairs(decoded.data) do
                    if d.id and d.name then
                        table.insert(results, {name = d.name, id = d.id})
                    end
                end
            end
        end)

        if #results == 0 then
            for _, p in ipairs(PresetCatalog) do
                if string.find(string.lower(p.name), string.lower(q), 1, true) then
                    table.insert(results, p)
                end
            end
        end

        if #results > 0 then
            RenderCatalogItems(results)
            Notify("Encontrados " .. #results .. " itens!", Color3.fromRGB(46, 204, 113))
        else
            Notify("Nenhum item encontrado. Tente pelo ID numérico.", Color3.fromRGB(255, 180, 60))
        end
    end)
end)

-- =========================================================================
-- ABA 2: ESPECIAIS (HEADLESS, KORBLOX, RESTAURAR, TONS DE PELE)
-- =========================================================================
local SpecLayout = Instance.new("UIListLayout")
SpecLayout.Padding = UDim.new(0, 10)
SpecLayout.Parent = SpecialsPage

local function CreateBigButton(parent, text, color, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 42)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(callback)
    return b
end

CreateBigButton(SpecialsPage, "💀 Alternar Headless Horseman (R6 / R15)", Color3.fromRGB(108, 92, 231), function()
    ToggleHeadless(not HeadlessActive)
end)

CreateBigButton(SpecialsPage, "🦴 Alternar Korblox Right Leg (R6 / R15)", Color3.fromRGB(9, 132, 227), function()
    ToggleKorblox(not KorbloxActive)
end)

CreateBigButton(SpecialsPage, "🧹 Remover Todos os Acessórios", Color3.fromRGB(214, 48, 49), function()
    local char = getChar()
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Accessory") or v:IsA("Hat") then v:Destroy() end
    end
    Notify("Acessórios removidos!", Color3.fromRGB(255, 180, 60))
end)

CreateBigButton(SpecialsPage, "🔄 Restaurar Avatar Original", Color3.fromRGB(0, 184, 148), function()
    if HeadlessActive then ToggleHeadless(false) end
    if KorbloxActive then ToggleKorblox(false) end
    local char, hum = getChar()
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Accessory") or v:IsA("Hat") then v:Destroy() end
    end
    for _, acc in ipairs(OriginalState.Accessories) do
        pcall(function() hum:AddAccessory(acc:Clone()) end)
    end
    local shirt = char:FindFirstChildOfClass("Shirt")
    if shirt and OriginalState.Shirt then shirt.ShirtTemplate = OriginalState.Shirt end
    local pants = char:FindFirstChildOfClass("Pants")
    if pants and OriginalState.Pants then pants.PantsTemplate = OriginalState.Pants end
    local head = char:FindFirstChild("Head")
    if head and head:FindFirstChild("face") and OriginalState.FaceTexture then
        head.face.Texture = OriginalState.FaceTexture
    end
    Notify("Avatar original restaurado!", Color3.fromRGB(46, 204, 113))
end)

-- Paleta de Cores de Pele
local ColorBox = Instance.new("Frame")
ColorBox.Size = UDim2.new(1, -10, 0, 76)
ColorBox.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
ColorBox.Parent = SpecialsPage
Instance.new("UICorner", ColorBox).CornerRadius = UDim.new(0, 8)

local ColorTitle = Instance.new("TextLabel")
ColorTitle.Size = UDim2.new(1, -16, 0, 24)
ColorTitle.Position = UDim2.new(0, 10, 0, 4)
ColorTitle.BackgroundTransparency = 1
ColorTitle.Text = "🎨 Cor do Corpo (Local)"
ColorTitle.TextColor3 = Color3.fromRGB(230, 235, 255)
ColorTitle.Font = Enum.Font.GothamBold
ColorTitle.TextSize = 12
ColorTitle.TextXAlignment = Enum.TextXAlignment.Left
ColorTitle.Parent = ColorBox

local SwatchRow = Instance.new("Frame")
SwatchRow.Size = UDim2.new(1, -20, 0, 34)
SwatchRow.Position = UDim2.new(0, 10, 0, 32)
SwatchRow.BackgroundTransparency = 1
SwatchRow.Parent = ColorBox
local SwLayout = Instance.new("UIListLayout")
SwLayout.FillDirection = Enum.FillDirection.Horizontal
SwLayout.Padding = UDim.new(0, 8)
SwLayout.Parent = SwatchRow

local SkinColors = {
    Color3.fromRGB(255, 224, 189),
    Color3.fromRGB(210, 160, 120),
    Color3.fromRGB(115, 70, 45),
    Color3.fromRGB(245, 245, 255),
    Color3.fromRGB(25, 25, 30),
    Color3.fromRGB(0, 210, 211),
    Color3.fromRGB(220, 50, 70)
}
for _, col in ipairs(SkinColors) do
    local sw = Instance.new("TextButton")
    sw.Size = UDim2.fromOffset(32, 32)
    sw.BackgroundColor3 = col
    sw.Text = ""
    sw.Parent = SwatchRow
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
    sw.MouseButton1Click:Connect(function()
        local char = getChar()
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then part.Color = col end
        end
        Notify("Cor aplicada ao personagem!", col)
    end)
end

-- =========================================================================
-- ABA 3: CLONAR AVATAR DE JOGADORES NO SERVIDOR
-- =========================================================================
local ClonerLayout = Instance.new("UIListLayout")
ClonerLayout.Padding = UDim.new(0, 8)
ClonerLayout.Parent = ClonerPage

local RefreshBtn = CreateBigButton(ClonerPage, "🔄 Atualizar Lista de Jogadores", Color3.fromRGB(0, 168, 255), function() end)

local function RefreshPlayers()
    for _, child in ipairs(ClonerPage:GetChildren()) do
        if child:IsA("Frame") and child.Name == "PlayerCard" then child:Destroy() end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local pCard = Instance.new("Frame")
            pCard.Name = "PlayerCard"
            pCard.Size = UDim2.new(1, -10, 0, 54)
            pCard.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
            pCard.Parent = ClonerPage
            Instance.new("UICorner", pCard).CornerRadius = UDim.new(0, 8)

            local AvImg = Instance.new("ImageLabel")
            AvImg.Size = UDim2.fromOffset(42, 42)
            AvImg.Position = UDim2.new(0, 6, 0, 6)
            AvImg.BackgroundColor3 = Color3.fromRGB(15, 18, 30)
            AvImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=100&h=100"
            AvImg.Parent = pCard
            Instance.new("UICorner", AvImg).CornerRadius = UDim.new(1, 0)

            local PName = Instance.new("TextLabel")
            PName.Size = UDim2.new(1, -165, 1, 0)
            PName.Position = UDim2.new(0, 58, 0, 0)
            PName.BackgroundTransparency = 1
            PName.Text = plr.DisplayName .. "\n@" .. plr.Name
            PName.TextColor3 = Color3.fromRGB(240, 245, 255)
            PName.Font = Enum.Font.GothamMedium
            PName.TextSize = 12
            PName.TextXAlignment = Enum.TextXAlignment.Left
            PName.Parent = pCard

            local CloneBtn = Instance.new("TextButton")
            CloneBtn.Size = UDim2.new(0, 96, 0, 32)
            CloneBtn.Position = UDim2.new(1, -104, 0, 11)
            CloneBtn.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
            CloneBtn.Text = "Clonar Skin"
            CloneBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            CloneBtn.Font = Enum.Font.GothamBold
            CloneBtn.TextSize = 12
            CloneBtn.Parent = pCard
            Instance.new("UICorner", CloneBtn).CornerRadius = UDim.new(0, 6)

            CloneBtn.MouseButton1Click:Connect(function()
                local targetChar = plr.Character
                if not targetChar then
                    Notify("Personagem de " .. plr.Name .. " não carregado.", Color3.fromRGB(255, 90, 90))
                    return
                end
                local myChar, myHum = getChar()

                -- Limpa itens atuais
                for _, v in ipairs(myChar:GetChildren()) do
                    if v:IsA("Accessory") or v:IsA("Hat") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("ShirtGraphic") then
                        v:Destroy()
                    end
                end

                -- Clona roupas, acessórios e cores
                for _, item in ipairs(targetChar:GetChildren()) do
                    if item:IsA("Accessory") or item:IsA("Hat") then
                        pcall(function() myHum:AddAccessory(item:Clone()) end)
                    elseif item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
                        item:Clone().Parent = myChar
                    elseif item:IsA("BasePart") then
                        local myPart = myChar:FindFirstChild(item.Name)
                        if myPart and myPart:IsA("BasePart") then
                            myPart.Color = item.Color
                        end
                    end
                end

                -- Clona rosto
                local tHead = targetChar:FindFirstChild("Head")
                local mHead = myChar:FindFirstChild("Head")
                if tHead and mHead and tHead:FindFirstChild("face") and mHead:FindFirstChild("face") then
                    mHead.face.Texture = tHead.face.Texture
                end

                Notify("Skin de " .. plr.DisplayName .. " clonada!", Color3.fromRGB(46, 204, 113))
            end)
        end
    end
end
RefreshBtn.MouseButton1Click:Connect(RefreshPlayers)
task.spawn(RefreshPlayers)

-- =========================================================================
-- ABA 4: EXTRAS (VELOCIDADE, PULO, ESCALA E AURA CÓSMICA)
-- =========================================================================
local ExtLayout = Instance.new("UIListLayout")
ExtLayout.Padding = UDim.new(0, 10)
ExtLayout.Parent = ExtrasPage

local function CreateStepper(title, defaultVal, step, minVal, maxVal, onChange)
    local val = defaultVal
    local Box = Instance.new("Frame")
    Box.Size = UDim2.new(1, -10, 0, 48)
    Box.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
    Box.Parent = ExtrasPage
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 8)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -130, 1, 0)
    Lbl.Position = UDim2.new(0, 12, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = title .. ": " .. tostring(val)
    Lbl.TextColor3 = Color3.fromRGB(240, 244, 255)
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextSize = 13
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Box

    local Minus = Instance.new("TextButton")
    Minus.Size = UDim2.fromOffset(36, 32)
    Minus.Position = UDim2.new(1, -88, 0, 8)
    Minus.BackgroundColor3 = Color3.fromRGB(42, 48, 78)
    Minus.Text = "-"
    Minus.TextColor3 = Color3.fromRGB(255, 255, 255)
    Minus.Font = Enum.Font.GothamBold
    Minus.TextSize = 16
    Minus.Parent = Box
    Instance.new("UICorner", Minus).CornerRadius = UDim.new(0, 6)

    local Plus = Instance.new("TextButton")
    Plus.Size = UDim2.fromOffset(36, 32)
    Plus.Position = UDim2.new(1, -44, 0, 8)
    Plus.BackgroundColor3 = Color3.fromRGB(108, 92, 231)
    Plus.Text = "+"
    Plus.TextColor3 = Color3.fromRGB(255, 255, 255)
    Plus.Font = Enum.Font.GothamBold
    Plus.TextSize = 16
    Plus.Parent = Box
    Instance.new("UICorner", Plus).CornerRadius = UDim.new(0, 6)

    Minus.MouseButton1Click:Connect(function()
        val = math.max(minVal, math.floor((val - step) * 10 + 0.5) / 10)
        Lbl.Text = title .. ": " .. tostring(val)
        onChange(val)
    end)
    Plus.MouseButton1Click:Connect(function()
        val = math.min(maxVal, math.floor((val + step) * 10 + 0.5) / 10)
        Lbl.Text = title .. ": " .. tostring(val)
        onChange(val)
    end)
end

CreateStepper("⚡ Velocidade (WalkSpeed)", 16, 8, 8, 150, function(v)
    local _, hum = getChar()
    hum.WalkSpeed = v
end)

CreateStepper("🦘 Força do Pulo (JumpPower)", 50, 15, 20, 250, function(v)
    local _, hum = getChar()
    hum.UseJumpPower = true
    hum.JumpPower = v
end)

CreateStepper("📏 Escala do Avatar (R15)", 1, 0.2, 0.4, 3, function(v)
    local _, hum = getChar()
    for _, name in ipairs({"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}) do
        local sc = hum:FindFirstChild(name)
        if sc and sc:IsA("NumberValue") then sc.Value = v end
    end
end)

local AuraActive = false
CreateBigButton(ExtrasPage, "✨ Alternar Aura Cósmica no Personagem", Color3.fromRGB(142, 68, 173), function()
    local char = getChar()
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local old = root:FindFirstChild("CosmicAuraEmitter")
    if old then
        old:Destroy()
        AuraActive = false
        Notify("Aura Cósmica desativada.", Color3.fromRGB(255, 180, 60))
    else
        AuraActive = true
        local pe = Instance.new("ParticleEmitter")
        pe.Name = "CosmicAuraEmitter"
        pe.Color = ColorSequence.new(Color3.fromRGB(108, 92, 231), Color3.fromRGB(0, 210, 211))
        pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0)})
        pe.Rate = 25
        pe.Lifetime = NumberRange.new(0.8, 1.4)
        pe.Speed = NumberRange.new(2, 4)
        pe.SpreadAngle = Vector2.new(180, 180)
        pe.LightEmission = 1
        pe.Parent = root
        Notify("Aura Cósmica ativada!", Color3.fromRGB(0, 210, 211))
    end
end)

-- =========================================================================
-- 4. INICIALIZAÇÃO COM A ANIMAÇÃO DO METEORO
-- =========================================================================
PlayMeteorLoading(function()
    MainFrame.Size = UDim2.new(0, 50, 0, 50)
    MainFrame.Visible = true
    TweenService:Create(MainFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 610, 0, 410)
    }):Play()
    Notify("Cosmic Avatar Hub carregado! (RightCtrl para ocultar)", Color3.fromRGB(0, 210, 211))
end)
