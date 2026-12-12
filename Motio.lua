-- =========================================================================
-- MOTION STUDIO PRO — LOCOMOTION + ROBLOX EMOTE WHEEL + 3D ANIM EDITOR
-- Clean Studio UI | Mobile & PC | catálogo oficial + auto-stop de emotes
-- Nota: resultados dependem dos itens públicos e das permissões do Roblox.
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

local FILES = {
    FAVS = "MotionStudioPro_Favorites.json",
    SAVES = "MotionStudioPro_CustomAnims.json",
    LOCO = "MotionStudioPro_Locomotion.json",
}

local function getSafeParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local UIParent = getSafeParent()

for _, oldName in ipairs({"MotionStudioPro", "MotionStudioPro_Load"}) do
    local old = UIParent:FindFirstChild(oldName)
    if old then old:Destroy() end
end

-- ==========================================
-- 1. PRELOADER LIMPO E PROFISSIONAL
-- ==========================================
do
    local LoadGui = Instance.new("ScreenGui")
    LoadGui.Name = "MotionStudioPro_Load"
    LoadGui.IgnoreGuiInset = true
    LoadGui.DisplayOrder = 500
    LoadGui.Parent = UIParent

    local Box = Instance.new("Frame")
    Box.Size = UDim2.new(0, 290, 0, 96)
    Box.Position = UDim2.new(0.5, 0, 0.5, 0)
    Box.AnchorPoint = Vector2.new(0.5, 0.5)
    Box.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    Box.BorderSizePixel = 0
    Box.Parent = LoadGui
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 10)

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(46, 51, 64)
    Stroke.Thickness = 1
    Stroke.Parent = Box

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -28, 0, 22)
    Title.Position = UDim2.new(0, 14, 0, 14)
    Title.BackgroundTransparency = 1
    Title.Text = "Motion Studio"
    Title.TextColor3 = Color3.fromRGB(243, 244, 246)
    Title.TextSize = 15
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Box

    local Sub = Instance.new("TextLabel")
    Sub.Size = UDim2.new(1, -28, 0, 16)
    Sub.Position = UDim2.new(0, 14, 0, 38)
    Sub.BackgroundTransparency = 1
    Sub.Text = "Carregando módulos e catálogo..."
    Sub.TextColor3 = Color3.fromRGB(156, 163, 175)
    Sub.TextSize = 11
    Sub.Font = Enum.Font.Gotham
    Sub.TextXAlignment = Enum.TextXAlignment.Left
    Sub.Parent = Box

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, -28, 0, 4)
    BarBg.Position = UDim2.new(0, 14, 0, 68)
    BarBg.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
    BarBg.BorderSizePixel = 0
    BarBg.Parent = Box
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg
    Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

    TweenService:Create(BarFill, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 1, 0)
    }):Play()
    task.wait(0.75)
    LoadGui:Destroy()
end

-- ==========================================
-- 2. BANCO DE PACOTES DE LOCOMOÇÃO & EMOTES
-- ==========================================
local LocomotionPacks = {
    { name = "Padrão",     idle1="507766666",  idle2="507766951",  walk="507777826",  run="507767714",  jump="507765000",  fall="507767968",  climb="507765644",  swim="507784897",  swimidle="507785072" },
    { name = "Ninja",      idle1="656117400",  idle2="656118341",  walk="656121766",  run="656118852",  jump="656117878",  fall="656115606",  climb="656114359",  swim="656119721",  swimidle="656121397" },
    { name = "Superhero",  idle1="616111295",  idle2="616113536",  walk="616122287",  run="616117076",  jump="616115533",  fall="616108001",  climb="616104706",  swim="616119360",  swimidle="616120861" },
    { name = "Vampire",    idle1="1083445855", idle2="1083450166", walk="1083473930", run="1083462077", jump="1083455352", fall="1083443587", climb="1083439238", swim="1083464683", swimidle="1083467779" },
    { name = "Zombie",     idle1="616158929",  idle2="616160636",  walk="616168032",  run="616163682",  jump="616161997",  fall="616157476",  climb="616156119",  swim="616165109",  swimidle="616166655" },
    { name = "Toy",        idle1="782841498",  idle2="782845736",  walk="782843345",  run="782842708",  jump="782847020",  fall="782846423",  climb="782843869",  swim="782844582",  swimidle="782845186" },
    { name = "Astronaut",  idle1="891621366",  idle2="891633237",  walk="891636393",  run="891636393",  jump="891627522",  fall="891617961",  climb="891609353",  swim="891639666",  swimidle="891663592" },
    { name = "Bubbly",     idle1="910004836",  idle2="910009958",  walk="910034870",  run="910025107",  jump="910016857",  fall="910001910",  climb="909997997",  swim="910028158",  swimidle="910030921" },
    { name = "Cartoony",   idle1="742637544",  idle2="742638445",  walk="742640026",  run="742638842",  jump="742637942",  fall="742637151",  climb="742636889",  swim="742639220",  swimidle="742639812" },
    { name = "Elder",      idle1="845397899",  idle2="845400520",  walk="845403856",  run="845386501",  jump="845398858",  fall="845396048",  climb="845392038",  swim="845401742",  swimidle="845403127" },
    { name = "Knight",     idle1="657595757",  idle2="657568135",  walk="657552124",  run="657564596",  jump="658409194",  fall="657600338",  climb="658360781",  swim="657560551",  swimidle="657557095" },
    { name = "Levitation", idle1="616006778",  idle2="616008087",  walk="616013216",  run="616010382",  jump="616008936",  fall="616005863",  climb="616003713",  swim="616011509",  swimidle="616012453" },
    { name = "Mage",       idle1="707742142",  idle2="707855907",  walk="707897309",  run="707861613",  jump="707853694",  fall="707829716",  climb="707826056",  swim="707876443",  swimidle="707894699" },
    { name = "Pirate",     idle1="750781874",  idle2="750782770",  walk="750785693",  run="750783738",  jump="750782230",  fall="750780242",  climb="750779899",  swim="750784579",  swimidle="750784579" },
    { name = "Robot",      idle1="616088211",  idle2="616089559",  walk="616095330",  run="616091570",  jump="616090535",  fall="616087089",  climb="616086039",  swim="616092998",  swimidle="616094091" },
    { name = "Rthro",      idle1="2510197257", idle2="2510196951", walk="2510202577", run="2510198475", jump="2510197830", fall="2510195892", climb="2510192778", swim="2510199791", swimidle="2510201162" },
    { name = "Stylish",    idle1="616136790",  idle2="616138447",  walk="616146177",  run="616140816",  jump="616139451",  fall="616134815",  climb="616133594",  swim="616143378",  swimidle="616144772" },
    { name = "Werewolf",   idle1="1083195517", idle2="1083214717", walk="1083178339", run="1083216690", jump="1083218792", fall="1083189019", climb="1083182000", swim="1083222527", swimidle="1083225406" },
    { name = "Confident",  idle1="1069977950", idle2="1069987858", walk="1070017263", run="1070001516", jump="1069984524", fall="1069973677", climb="1069946257", swim="1070009914", swimidle="1070012133" },
}

-- Lista instantânea de Emotes Oficiais da Roblox (complementada ao vivo via catálogo)
local AllEmotes = {
    { name = "Air Dance",          animId = "4555782893", catalogId = nil },
    { name = "Air Guitar",         animId = "3695300085", catalogId = nil },
    { name = "Annyeong",           animId = "9527883498", catalogId = nil },
    { name = "AOK",                animId = "7942885103", catalogId = nil },
    { name = "Applaud",            animId = "5915693819", catalogId = nil },
    { name = "Around Town",        animId = "3303391864", catalogId = nil },
    { name = "Baby Dance",         animId = "4265725525", catalogId = nil },
    { name = "Beckon",             animId = "5230598276", catalogId = nil },
    { name = "Bodybuilder",        animId = "3333387824", catalogId = nil },
    { name = "Bored",              animId = "5230599789", catalogId = nil },
    { name = "Borock",             animId = "3236842542", catalogId = nil },
    { name = "Bunny Hop",          animId = "4641985101", catalogId = nil },
    { name = "Celebrate",          animId = "3338097973", catalogId = nil },
    { name = "Cha Cha",            animId = "3695322025", catalogId = nil },
    { name = "Cheer",              animId = "507770677",  catalogId = nil },
    { name = "Cobra Arms",         animId = "7942890105", catalogId = nil },
    { name = "Country Line Dance", animId = "5915712534", catalogId = nil },
    { name = "Cower",              animId = "4940563117", catalogId = nil },
    { name = "Curtsy",             animId = "4555816777", catalogId = nil },
    { name = "Dance 1",            animId = "507771019",  catalogId = nil },
    { name = "Dance 2",            animId = "507776043",  catalogId = nil },
    { name = "Dance 3",            animId = "507777268",  catalogId = nil },
    { name = "Dismissive Wave",    animId = "3333272779", catalogId = nil },
    { name = "Dizzy",              animId = "3361426436", catalogId = nil },
    { name = "Dolphin",            animId = "5918726674", catalogId = nil },
    { name = "Dorky Dance",        animId = "4212455378", catalogId = nil },
    { name = "Fancy Feet",         animId = "3333432454", catalogId = nil },
    { name = "Fashionable",        animId = "3333331310", catalogId = nil },
    { name = "Fishing",            animId = "3334832150", catalogId = nil },
    { name = "Floss",              animId = "5917459365", catalogId = nil },
    { name = "Get Out",            animId = "3333272779", catalogId = nil },
    { name = "Godlike",            animId = "3337994105", catalogId = nil },
    { name = "Greatest",           animId = "3338042785", catalogId = nil },
    { name = "Haha",               animId = "3337966527", catalogId = nil },
    { name = "Hands Up",           animId = "4265701731", catalogId = nil },
    { name = "Happy",              animId = "4841405708", catalogId = nil },
    { name = "Hello",              animId = "3344650532", catalogId = nil },
    { name = "Hero Landing",       animId = "5104344710", catalogId = nil },
    { name = "Hwaiting",           animId = "9527885267", catalogId = nil },
    { name = "Hype",               animId = "3695333486", catalogId = nil },
    { name = "Idol",               animId = "4101966434", catalogId = nil },
    { name = "Jumping Jacks",      animId = "3338066331", catalogId = nil },
    { name = "Laugh",              animId = "507770818",  catalogId = nil },
    { name = "Line Dance",         animId = "4049037604", catalogId = nil },
    { name = "Loud Laugh",         animId = "3338083565", catalogId = nil },
    { name = "Monkey",             animId = "3333499508", catalogId = nil },
    { name = "Panini Dance",       animId = "5915713518", catalogId = nil },
    { name = "Point",              animId = "507770453",  catalogId = nil },
    { name = "Robot",              animId = "3338025566", catalogId = nil },
    { name = "Sad",                animId = "4841407203", catalogId = nil },
    { name = "Salute",             animId = "3333474484", catalogId = nil },
    { name = "Saturday Dance",     animId = "7422807549", catalogId = nil },
    { name = "Shuffle",            animId = "4349242221", catalogId = nil },
    { name = "Shy",                animId = "3337978742", catalogId = nil },
    { name = "Side to Side",       animId = "3333136415", catalogId = nil },
    { name = "Sleep",              animId = "4686925579", catalogId = nil },
    { name = "Sneaky",             animId = "3334424322", catalogId = nil },
    { name = "Superhero Reveal",   animId = "3695373233", catalogId = nil },
    { name = "Swoosh",             animId = "3361481910", catalogId = nil },
    { name = "T Pose",             animId = "3338010159", catalogId = nil },
    { name = "Top Rock",           animId = "3361276673", catalogId = nil },
    { name = "Tree",               animId = "4049551434", catalogId = nil },
    { name = "Twirl",              animId = "3334968680", catalogId = nil },
    { name = "Udzal",              animId = "3303161675", catalogId = nil },
    { name = "Wave",               animId = "507770239",  catalogId = nil },
    { name = "Y Pose",             animId = "4349285876", catalogId = nil },
    { name = "Zombie",             animId = "4210116953", catalogId = nil },
}

local LibraryAnims = {
    { name = "Sleep (Deitar)",       id = "4686925579" },
    { name = "Fall (Abrir Membros)", id = "507767968" },
    { name = "Swim (Aberto)",        id = "507784897" },
    { name = "Hero Landing",         id = "5104344710" },
    { name = "Cower",                id = "4940563117" },
    { name = "Sit",                  id = "507768133" },
    { name = "Climb",                id = "507765644" },
    { name = "Astronaut Float",      id = "891617961" },
    { name = "Levitation Idle",      id = "616006778" },
    { name = "Ninja Idle",           id = "656117400" },
    { name = "Ninja Jump",           id = "656117878" },
    { name = "Dolphin",              id = "5918726674" },
    { name = "T Pose",               id = "3338010159" },
    { name = "Salute",               id = "3333474484" },
    { name = "Wave",                 id = "507770239" },
    { name = "Dance 1",              id = "507771019" },
    { name = "Floss",                id = "5917459365" },
    { name = "Robot",                id = "3338025566" },
}

-- ==========================================
-- 3. PERSISTÊNCIA (FAVORITOS, SAVES, LOCOMOÇÃO)
-- ==========================================
local Favorites = {} -- [emoteKey] = orderTimestamp
local CustomSaves = {}
local ActiveLocomotion = nil -- tabela de IDs para reaplicar no respawn

local function readJSON(file)
    local out = nil
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(file) then
            out = HttpService:JSONDecode(readfile(file))
        end
    end)
    return out
end

local function writeJSON(file, data)
    pcall(function()
        if type(writefile) == "function" then
            writefile(file, HttpService:JSONEncode(data))
        end
    end)
end

do
    local favs = readJSON(FILES.FAVS)
    if type(favs) == "table" then Favorites = favs end

    local saves = readJSON(FILES.SAVES)
    if type(saves) == "table" and #saves > 0 then
        CustomSaves = saves
    else
        CustomSaves = {
            {
                name = "Pose Aberta (Exemplo)",
                layers = {
                    { enabled = true,  id = "4686925579", weight = 1.0, speed = 0.0, startTime = 0.90, endTime = 0, priority = "Action4" },
                    { enabled = true,  id = "507767968",  weight = 0.55,speed = 1.0, startTime = 0.00, endTime = 0, priority = "Action3" },
                    { enabled = false, id = "",           weight = 1.0, speed = 1.0, startTime = 0.00, endTime = 0, priority = "Action2" },
                }
            }
        }
    end

    local loco = readJSON(FILES.LOCO)
    if type(loco) == "table" and loco.walk then
        ActiveLocomotion = loco
    end
end

local function getEmoteKey(em)
    return tostring(em.catalogId or em.animId or em.name)
end

-- ==========================================
-- 4. RESOLVEDOR DE EMOTES & BUSCA NO CATÁLOGO
-- ==========================================
local EmoteIndexByKey = {}
for _, e in ipairs(AllEmotes) do
    EmoteIndexByKey[getEmoteKey(e)] = true
    EmoteIndexByKey[string.lower(e.name)] = true
end

local ResolvedAnimCache = {}
local WheelRefreshCallback = nil
local CatalogStatsLabel = nil

local function resolveEmoteAnimId(em)
    if em.animId and em.animId ~= "" then
        return tostring(em.animId)
    end
    local cid = em.catalogId
    if not cid then return nil end
    if ResolvedAnimCache[cid] then
        em.animId = ResolvedAnimCache[cid]
        return em.animId
    end

    local foundId = nil
    pcall(function()
        local objs = game:GetObjects("rbxassetid://" .. tostring(cid))
        if objs and objs[1] then
            local a = objs[1]:IsA("Animation") and objs[1] or objs[1]:FindFirstChildOfClass("Animation", true)
            if a and a.AnimationId ~= "" then
                foundId = string.match(a.AnimationId, "%d+")
            end
        end
    end)

    if foundId then
        ResolvedAnimCache[cid] = foundId
        em.animId = foundId
    end
    return foundId
end

local function addCatalogEmote(name, catalogId)
    if not name or not catalogId then return end
    local lower = string.lower(name)
    local key = tostring(catalogId)
    if EmoteIndexByKey[key] or EmoteIndexByKey[lower] then return end
    EmoteIndexByKey[key] = true
    EmoteIndexByKey[lower] = true
    table.insert(AllEmotes, { name = name, catalogId = catalogId, animId = nil })
end

-- Busca todos os emotes oficiais do catálogo em segundo plano (otimizado, sem travar FPS)
task.spawn(function()
    pcall(function()
        local AES = game:GetService("AvatarEditorService")
        if AES and CatalogSearchParams then
            local params = CatalogSearchParams.new()
            params.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
            params.SalesTypeFilter = Enum.SalesTypeFilter.All
            params.Limit = 100
            local pages = AES:SearchCatalogAsync(params)
            local pageCount = 0
            while pages and pageCount < 8 do
                pageCount += 1
                local items = pages:GetCurrentPage()
                for _, item in ipairs(items) do
                    if item.Name and item.Id then
                        addCatalogEmote(item.Name, tonumber(item.Id))
                    end
                end
                if CatalogStatsLabel then
                    CatalogStatsLabel.Text = "Resultados públicos do catálogo: " .. #AllEmotes
                end
                if pages.IsFinished then break end
                pages:AdvanceToNextPageAsync()
                task.wait(0.12)
            end
        end
    end)

    -- O catálogo oficial é a fonte automática. Não usamos proxy HTTP de terceiros:
    -- ele não é necessário no Roblox Studio e pode devolver dados incompletos.

    if WheelRefreshCallback then
        WheelRefreshCallback()
    end
end)

-- ==========================================
-- 5. MOTORES FE (ANIMAÇÕES, EMOTES, LOCOMOÇÃO E PREVIEW 3D)
-- ==========================================
local activeTracks = {}
local engineConn = nil
local isPlayingAnim = false
local activePlaybackKind = nil
local movementStopConnections = {}
local StatusBarText = nil

local function setStatus(msg, color)
    if StatusBarText then
        StatusBarText.Text = msg
        StatusBarText.TextColor3 = color or Color3.fromRGB(156, 163, 175)
    end
end

local function StopAllCustomTracks()
    isPlayingAnim = false
    activePlaybackKind = nil
    if engineConn then engineConn:Disconnect(); engineConn = nil end
    for _, item in ipairs(activeTracks) do
        if item.track then pcall(function() item.track:Stop(0.1) end) end
    end
    activeTracks = {}
end

local function PlayLayersOnPlayer(layersTable, label)
    StopAllCustomTracks()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then
        setStatus("Personagem não encontrado.", Color3.fromRGB(239, 68, 68))
        return false
    end
    local animator = hum:FindFirstChildOfClass("Animator")
    local count = 0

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
                    pcall(function()
                        tr.Priority = Enum.AnimationPriority[cfg.priority] or Enum.AnimationPriority.Action4
                        tr.Looped = (cfg.endTime <= cfg.startTime) and (cfg.speed ~= 0)
                        tr:Play(0.08, cfg.weight, cfg.speed)
                        if cfg.startTime > 0 then tr.TimePosition = cfg.startTime end
                    end)
                    table.insert(activeTracks, { track = tr, cfg = cfg })
                    count += 1
                end
            end
        end
    end

    if count == 0 then
        setStatus("Ative ao menos 1 camada com ID válido.", Color3.fromRGB(245, 158, 11))
        return false
    end

    isPlayingAnim = true
    setStatus("Tocando (FE): " .. (label or "Custom"), Color3.fromRGB(16, 185, 129))

    engineConn = RunService.Heartbeat:Connect(function()
        if not isPlayingAnim or not hum or hum.Health <= 0 then
            StopAllCustomTracks()
            return
        end
        for _, item in ipairs(activeTracks) do
            local tr, c = item.track, item.cfg
            pcall(function()
                tr:AdjustWeight(c.weight, 0)
                tr:AdjustSpeed(c.speed)
                if c.speed == 0 then
                    if not tr.IsPlaying then tr:Play(0, c.weight, 0) end
                    local targetT = c.startTime
                    if tr.Length > 0 then
                        targetT = math.clamp(targetT, 0, math.max(0, tr.Length - 0.02))
                    end
                    tr.TimePosition = targetT
                else
                    if not tr.IsPlaying then
                        tr:Play(0.05, c.weight, c.speed)
                        if c.startTime > 0 then tr.TimePosition = c.startTime end
                    elseif c.endTime > c.startTime then
                        if c.speed > 0 and (tr.TimePosition >= c.endTime or tr.TimePosition < c.startTime) then
                            tr.TimePosition = c.startTime
                        elseif c.speed < 0 and (tr.TimePosition <= c.startTime or tr.TimePosition > c.endTime) then
                            tr.TimePosition = c.endTime
                        end
                    end
                end
            end)
        end
    end)
    return true
end

local function bindAutomaticEmoteStop(hum)
    for _, connection in ipairs(movementStopConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(movementStopConnections)
    if not hum then return end

    -- O evento Running detecta o início da caminhada/corrida sem depender de polling.
    table.insert(movementStopConnections, hum.Running:Connect(function(speed)
        if activePlaybackKind == "emote" and speed > 0.75 then
            StopAllCustomTracks()
            setStatus("Emote interrompido: movimento detectado.", Color3.fromRGB(156, 163, 175))
        end
    end))

    table.insert(movementStopConnections, hum.StateChanged:Connect(function(_, newState)
        if activePlaybackKind ~= "emote" then return end
        if newState == Enum.HumanoidStateType.Jumping
            or newState == Enum.HumanoidStateType.Freefall
            or newState == Enum.HumanoidStateType.Climbing
            or newState == Enum.HumanoidStateType.Swimming then
            StopAllCustomTracks()
            setStatus("Emote interrompido: estado do personagem alterado.", Color3.fromRGB(156, 163, 175))
        end
    end))
end

local function PlayEmoteFE(emote)
    StopAllCustomTracks()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if hum.MoveDirection.Magnitude > 0.05 then
        setStatus("Pare de se mover antes de iniciar o emote.", Color3.fromRGB(245, 158, 11))
        return
    end

    local animId = resolveEmoteAnimId(emote)
    if animId then
        local ok = PlayLayersOnPlayer({
            { enabled = true, id = animId, weight = 1.0, speed = 1.0, startTime = 0, endTime = 0, priority = "Action4" }
        }, emote.name)
        if ok then
            activePlaybackKind = "emote"
            bindAutomaticEmoteStop(hum)
        end
    elseif emote.catalogId then
        local ok, track = pcall(function()
            return hum:PlayEmoteAndGetAnimTrackById(emote.catalogId)
        end)
        if ok and track then
            table.insert(activeTracks, { track = track, cfg = { weight = 1, speed = 1 } })
            activePlaybackKind = "emote"
            bindAutomaticEmoteStop(hum)
            setStatus("Emote tocando: " .. emote.name, Color3.fromRGB(16, 185, 129))
        else
            setStatus("Não foi possível carregar: " .. emote.name, Color3.fromRGB(239, 68, 68))
        end
    end
end

local function ApplyLocomotionPack(pack, silent)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local animate = char and char:FindFirstChild("Animate")
    if not hum or not animate then
        if not silent then
            setStatus("Script Animate não encontrado no personagem.", Color3.fromRGB(239, 68, 68))
        end
        return false
    end

    local function setSlot(folder, child, id)
        local f = animate:FindFirstChild(folder)
        local obj = f and f:FindFirstChild(child)
        if obj and obj:IsA("Animation") and id and id ~= "" then
            obj.AnimationId = "http://www.roblox.com/asset/?id=" .. tostring(id)
        end
    end

    setSlot("idle", "Animation1", pack.idle1)
    setSlot("idle", "Animation2", pack.idle2 or pack.idle1)
    setSlot("walk", "WalkAnim", pack.walk)
    setSlot("run", "RunAnim", pack.run or pack.walk)
    setSlot("jump", "JumpAnim", pack.jump)
    setSlot("fall", "FallAnim", pack.fall)
    setSlot("climb", "ClimbAnim", pack.climb)
    setSlot("swim", "Swim", pack.swim)
    setSlot("swimidle", "SwimIdle", pack.swimidle or pack.swim)

    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
            pcall(function() tr:Stop(0) end)
        end
    end
    pcall(function() hum.Jump = true end)

    ActiveLocomotion = {
        name = pack.name or "Personalizado",
        idle1 = pack.idle1, idle2 = pack.idle2, walk = pack.walk, run = pack.run,
        jump = pack.jump, fall = pack.fall, climb = pack.climb, swim = pack.swim, swimidle = pack.swimidle
    }
    writeJSON(FILES.LOCO, ActiveLocomotion)
    if not silent then
        setStatus("Locomoção aplicada (FE): " .. ActiveLocomotion.name, Color3.fromRGB(16, 185, 129))
    end
    return true
end

-- Construtor de Rig 3D leve e otimizado para ViewportFrames (Preview do Editor e Roleta)
local function createViewportDummy(viewportFrame, camDist, camHeight)
    local world = Instance.new("WorldModel")
    world.Parent = viewportFrame

    local cam = Instance.new("Camera")
    cam.FieldOfView = 42
    cam.Parent = viewportFrame
    viewportFrame.CurrentCamera = cam

    local dummy = nil
    local ok = pcall(function()
        local desc = Instance.new("HumanoidDescription")
        desc.HeadColor = Color3.fromRGB(220, 224, 232)
        desc.TorsoColor = Color3.fromRGB(70, 95, 145)
        desc.LeftArmColor = Color3.fromRGB(210, 215, 224)
        desc.RightArmColor = Color3.fromRGB(210, 215, 224)
        desc.LeftLegColor = Color3.fromRGB(52, 58, 72)
        desc.RightLegColor = Color3.fromRGB(52, 58, 72)
        dummy = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
    end)

    if not ok or not dummy then
        return nil
    end

    for _, d in ipairs(dummy:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored = (d.Name == "HumanoidRootPart")
            d.CanCollide = false
        end
    end

    local hum = dummy:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.RequiresNeck = false
    end

    dummy.Parent = world
    if dummy.PrimaryPart then
        dummy:PivotTo(CFrame.new(0, 0, 0))
    end

    local pivotPos = dummy:GetPivot().Position
    cam.CFrame = CFrame.lookAt(pivotPos + Vector3.new(0, camHeight or 0.6, -(camDist or 6.2)), pivotPos + Vector3.new(0, 0.2, 0))

    local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
    return { world = world, cam = cam, dummy = dummy, animator = animator, pivot = pivotPos, tracks = {} }
end

-- ==========================================
-- 6. INTERFACE PRINCIPAL PROFISSIONAL (FLUENT / ROBLOX DARK)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MotionStudioPro"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 520, 0, 355)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(43, 48, 59)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

local UIScale = Instance.new("UIScale")
UIScale.Parent = MainFrame

-- Bolha discreta para minimizar no celular
local MiniPill = Instance.new("TextButton")
MiniPill.Size = UDim2.new(0, 86, 0, 34)
MiniPill.Position = UDim2.new(0.03, 0, 0.16, 0)
MiniPill.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
MiniPill.Text = "Studio"
MiniPill.TextColor3 = Color3.fromRGB(243, 244, 246)
MiniPill.TextSize = 12
MiniPill.Font = Enum.Font.GothamBold
MiniPill.Visible = false
MiniPill.Parent = ScreenGui
Instance.new("UICorner", MiniPill).CornerRadius = UDim.new(1, 0)
local MiniStroke = Instance.new("UIStroke")
MiniStroke.Color = Color3.fromRGB(59, 130, 246)
MiniStroke.Thickness = 1.2
MiniStroke.Parent = MiniPill

local function makeDraggable(handle, target, onTap)
    local dragging, dragStart, startPos = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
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

-- Header
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
makeDraggable(TopBar, MainFrame, nil)

local TopDiv = Instance.new("Frame")
TopDiv.Size = UDim2.new(1, 0, 0, 1)
TopDiv.Position = UDim2.new(0, 0, 1, -1)
TopDiv.BackgroundColor3 = Color3.fromRGB(43, 48, 59)
TopDiv.BorderSizePixel = 0
TopDiv.Parent = TopBar

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 22, 0, 22)
LogoBadge.Position = UDim2.new(0, 12, 0.5, -11)
LogoBadge.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
LogoBadge.BorderSizePixel = 0
LogoBadge.Parent = TopBar
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 6)

local LogoTxt = Instance.new("TextLabel")
LogoTxt.Size = UDim2.new(1, 0, 1, 0)
LogoTxt.BackgroundTransparency = 1
LogoTxt.Text = "M"
LogoTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoTxt.TextSize = 12
LogoTxt.Font = Enum.Font.GothamBold
LogoTxt.Parent = LogoBadge

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(0.55, 0, 1, 0)
HeaderTitle.Position = UDim2.new(0, 42, 0, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "Motion Studio"
HeaderTitle.TextColor3 = Color3.fromRGB(243, 244, 246)
HeaderTitle.TextSize = 13
HeaderTitle.Font = Enum.Font.GothamBold
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 26)
MinBtn.Position = UDim2.new(1, -68, 0.5, -13)
MinBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(209, 213, 219)
MinBtn.TextSize = 12
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 26)
CloseBtn.Position = UDim2.new(1, -35, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 34)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
CloseBtn.TextSize = 11
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    MiniPill.Visible = true
end)

makeDraggable(MiniPill, MiniPill, function()
    MiniPill.Visible = false
    MainFrame.Visible = true
end)

-- Sidebar Esquerda
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 132, 1, -42)
Sidebar.Position = UDim2.new(0, 0, 0, 42)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 24, 31)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SideDiv = Instance.new("Frame")
SideDiv.Size = UDim2.new(0, 1, 1, 0)
SideDiv.Position = UDim2.new(1, -1, 0, 0)
SideDiv.BackgroundColor3 = Color3.fromRGB(43, 48, 59)
SideDiv.BorderSizePixel = 0
SideDiv.Parent = Sidebar

-- Área Principal à Direita
local RightArea = Instance.new("Frame")
RightArea.Size = UDim2.new(1, -132, 1, -42)
RightArea.Position = UDim2.new(0, 132, 0, 42)
RightArea.BackgroundTransparency = 1
RightArea.Parent = MainFrame

StatusBarText = Instance.new("TextLabel")
StatusBarText.Size = UDim2.new(1, -20, 0, 20)
StatusBarText.Position = UDim2.new(0, 10, 1, -24)
StatusBarText.BackgroundTransparency = 1
StatusBarText.Text = "Pronto."
StatusBarText.TextColor3 = Color3.fromRGB(156, 163, 175)
StatusBarText.TextSize = 10
StatusBarText.Font = Enum.Font.GothamMedium
StatusBarText.TextXAlignment = Enum.TextXAlignment.Left
StatusBarText.Parent = RightArea

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, -20, 1, -34)
PagesHolder.Position = UDim2.new(0, 10, 0, 8)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = RightArea

local tabPages, tabBtns = {}, {}
local onTabChangedCallback = nil

local function switchTab(key)
    for k, page in pairs(tabPages) do
        local active = (k == key)
        page.Visible = active
        TweenService:Create(tabBtns[k].btn, TweenInfo.new(0.14), {
            BackgroundColor3 = active and Color3.fromRGB(33, 38, 49) or Color3.fromRGB(22, 24, 31),
            TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(156, 163, 175)
        }):Play()
        tabBtns[k].bar.Visible = active
    end
    if onTabChangedCallback then onTabChangedCallback(key) end
end

local navTabs = {
    { key = "Locomotion", label = "Locomoção" },
    { key = "WheelTab",   label = "Roleta Emotes" },
    { key = "Editor",     label = "Criar Animação" },
}

for i, info in ipairs(navTabs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 34)
    b.Position = UDim2.new(0, 8, 0, 12 + (i - 1) * 40)
    b.BackgroundColor3 = Color3.fromRGB(22, 24, 31)
    b.Text = "   " .. info.label
    b.TextColor3 = Color3.fromRGB(156, 163, 175)
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = Sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 0, 18)
    bar.Position = UDim2.new(0, 4, 0.5, -9)
    bar.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    bar.BorderSizePixel = 0
    bar.Visible = false
    bar.Parent = b
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = PagesHolder

    tabBtns[info.key] = { btn = b, bar = bar }
    tabPages[info.key] = page
    b.MouseButton1Click:Connect(function() switchTab(info.key) end)
end

-- ==========================================
-- 7. ABA 1: LOCOMOÇÃO (ANDAR, CORRER, IDLE, ETC.)
-- ==========================================
do
    local LocoPage = tabPages["Locomotion"]

    -- Sub-navegação: Pacotes Prontos | Personalizar Slots
    local SubBar = Instance.new("Frame")
    SubBar.Size = UDim2.new(1, 0, 0, 28)
    SubBar.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
    SubBar.Parent = LocoPage
    Instance.new("UICorner", SubBar).CornerRadius = UDim.new(0, 7)

    local BtnPacks = Instance.new("TextButton")
    BtnPacks.Size = UDim2.new(0.5, -2, 1, -4)
    BtnPacks.Position = UDim2.new(0, 2, 0, 2)
    BtnPacks.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    BtnPacks.Text = "Pacotes Completos"
    BtnPacks.TextColor3 = Color3.fromRGB(255, 255, 255)
    BtnPacks.TextSize = 11
    BtnPacks.Font = Enum.Font.GothamBold
    BtnPacks.Parent = SubBar
    Instance.new("UICorner", BtnPacks).CornerRadius = UDim.new(0, 5)

    local BtnCustom = Instance.new("TextButton")
    BtnCustom.Size = UDim2.new(0.5, -2, 1, -4)
    BtnCustom.Position = UDim2.new(0.5, 0, 0, 2)
    BtnCustom.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
    BtnCustom.Text = "Misturar Slots"
    BtnCustom.TextColor3 = Color3.fromRGB(156, 163, 175)
    BtnCustom.TextSize = 11
    BtnCustom.Font = Enum.Font.GothamBold
    BtnCustom.Parent = SubBar
    Instance.new("UICorner", BtnCustom).CornerRadius = UDim.new(0, 5)

    local PacksScroll = Instance.new("ScrollingFrame")
    PacksScroll.Size = UDim2.new(1, 0, 1, -36)
    PacksScroll.Position = UDim2.new(0, 0, 0, 36)
    PacksScroll.BackgroundTransparency = 1
    PacksScroll.BorderSizePixel = 0
    PacksScroll.ScrollBarThickness = 3
    PacksScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    PacksScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    PacksScroll.Parent = LocoPage

    local PacksGrid = Instance.new("UIGridLayout")
    PacksGrid.CellSize = UDim2.new(0.333, -6, 0, 38)
    PacksGrid.CellPadding = UDim2.new(0, 6, 0, 6)
    PacksGrid.Parent = PacksScroll

    local activePackBtn = nil
    local CustomSlotInputs = {}
    local getSlotChoices

    local function syncCustomInputs(p)
        for k, box in pairs(CustomSlotInputs) do
            local id = tostring(p[k] or "")
            local choices = getSlotChoices(k)
            local found = false
            for index, choice in ipairs(choices) do
                if choice.id == id then
                    box:SetAttribute("AnimationId", id)
                    box.Text = choice.name .. "  ·  " .. id
                    found = true
                    break
                end
            end
            if not found then
                box:SetAttribute("AnimationId", id)
                box.Text = (id ~= "" and ("Personalizada · " .. id) or "Selecionar animação")
            end
        end
    end

    for _, pack in ipairs(LocomotionPacks) do
        local b = Instance.new("TextButton")
        b.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
        b.Text = pack.name
        b.TextColor3 = Color3.fromRGB(229, 231, 235)
        b.TextSize = 11
        b.Font = Enum.Font.GothamSemibold
        b.Parent = PacksScroll
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(45, 50, 62)
        st.Thickness = 1
        st.Parent = b

        b.MouseButton1Click:Connect(function()
            if ApplyLocomotionPack(pack, false) then
                if activePackBtn then
                    activePackBtn.btn.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
                    activePackBtn.stroke.Color = Color3.fromRGB(45, 50, 62)
                end
                b.BackgroundColor3 = Color3.fromRGB(32, 48, 78)
                st.Color = Color3.fromRGB(59, 130, 246)
                activePackBtn = { btn = b, stroke = st }
                syncCustomInputs(pack)
            end
        end)
    end

    -- Sub-tela Misturar Slots Individuais
    local CustomScroll = Instance.new("ScrollingFrame")
    CustomScroll.Size = UDim2.new(1, 0, 1, -74)
    CustomScroll.Position = UDim2.new(0, 0, 0, 36)
    CustomScroll.BackgroundTransparency = 1
    CustomScroll.BorderSizePixel = 0
    CustomScroll.ScrollBarThickness = 3
    CustomScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    CustomScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    CustomScroll.Visible = false
    CustomScroll.Parent = LocoPage

    local CLayout = Instance.new("UIListLayout")
    CLayout.Padding = UDim.new(0, 5)
    CLayout.Parent = CustomScroll

    local slotDefs = {
        { key = "idle1", label = "Parado (Idle 1)" },
        { key = "idle2", label = "Parado (Idle 2)" },
        { key = "walk",  label = "Andar (Walk)" },
        { key = "run",   label = "Correr (Run)" },
        { key = "jump",  label = "Pular (Jump)" },
        { key = "fall",  label = "Cair (Fall)" },
        { key = "climb", label = "Escalar (Climb)" },
        { key = "swim",  label = "Nadar (Swim)" },
        { key = "swimidle", label = "Nado parado (Swim Idle)" },
    }

    getSlotChoices = function(slotKey)
        local choices, seen = {}, {}
        for _, pack in ipairs(LocomotionPacks) do
            local value = pack[slotKey]
            if value and value ~= "" and not seen[tostring(value)] then
                seen[tostring(value)] = true
                table.insert(choices, { id = tostring(value), name = pack.name })
            end
        end
        return choices
    end

    local baseRef = ActiveLocomotion or LocomotionPacks[1]
    for _, s in ipairs(slotDefs) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -4, 0, 28)
        row.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
        row.Parent = CustomScroll
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.45, 0, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = s.label
        lbl.TextColor3 = Color3.fromRGB(209, 213, 219)
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local box = Instance.new("TextButton")
        box.Size = UDim2.new(0.5, -10, 0, 22)
        box.Position = UDim2.new(0.5, 0, 0.5, -11)
        box.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
        box.TextColor3 = Color3.fromRGB(243, 244, 246)
        box.TextSize = 10
        box.Font = Enum.Font.GothamMedium
        box.TextTruncate = Enum.TextTruncate.AtEnd
        box.AutoButtonColor = true
        box.Parent = row
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

        local choices = getSlotChoices(s.key)
        local selectedIndex = 1
        local initialId = tostring(baseRef[s.key] or "")
        for index, choice in ipairs(choices) do
            if choice.id == initialId then selectedIndex = index break end
        end
        local function setChoice(index)
            if #choices == 0 then
                box.Text = "Sem opções"
                box:SetAttribute("AnimationId", "")
                return
            end
            selectedIndex = ((index - 1) % #choices) + 1
            local choice = choices[selectedIndex]
            box:SetAttribute("AnimationId", choice.id)
            box.Text = choice.name .. "  ·  " .. choice.id
        end
        setChoice(selectedIndex)
        box.MouseButton1Click:Connect(function()
            setChoice(selectedIndex + 1)
        end)
        CustomSlotInputs[s.key] = box
    end

    local ApplyCustomBtn = Instance.new("TextButton")
    ApplyCustomBtn.Size = UDim2.new(1, 0, 0, 30)
    ApplyCustomBtn.Position = UDim2.new(0, 0, 1, -32)
    ApplyCustomBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    ApplyCustomBtn.Text = "Aplicar Slots Personalizados (FE)"
    ApplyCustomBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ApplyCustomBtn.TextSize = 11
    ApplyCustomBtn.Font = Enum.Font.GothamBold
    ApplyCustomBtn.Visible = false
    ApplyCustomBtn.Parent = LocoPage
    Instance.new("UICorner", ApplyCustomBtn).CornerRadius = UDim.new(0, 7)

    ApplyCustomBtn.MouseButton1Click:Connect(function()
        local custom = { name = "Personalizado" }
        for k, box in pairs(CustomSlotInputs) do
            custom[k] = tostring(box:GetAttribute("AnimationId") or "")
        end
        ApplyLocomotionPack(custom, false)
    end)

    BtnPacks.MouseButton1Click:Connect(function()
        PacksScroll.Visible = true
        CustomScroll.Visible = false
        ApplyCustomBtn.Visible = false
        BtnPacks.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
        BtnPacks.TextColor3 = Color3.fromRGB(255, 255, 255)
        BtnCustom.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
        BtnCustom.TextColor3 = Color3.fromRGB(156, 163, 175)
    end)

    BtnCustom.MouseButton1Click:Connect(function()
        PacksScroll.Visible = false
        CustomScroll.Visible = true
        ApplyCustomBtn.Visible = true
        BtnCustom.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
        BtnCustom.TextColor3 = Color3.fromRGB(255, 255, 255)
        BtnPacks.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
        BtnPacks.TextColor3 = Color3.fromRGB(156, 163, 175)
    end)
end

-- ==========================================
-- 8. ROLETA DE EMOTES ESTILO ROBLOX (6 SLOTS + PREVIEW 3D + FAVORITOS + BUSCA)
-- ==========================================
local wheelEnabled = false
local wheelOpen = false
local wheelPage = 1
local currentFilteredEmotes = {}

-- Botão flutuante para abrir a roleta + parar emote
local EmoteShortcutBar = Instance.new("Frame")
EmoteShortcutBar.Size = UDim2.new(0, 128, 0, 36)
EmoteShortcutBar.Position = UDim2.new(0.84, 0, 0.22, 0)
EmoteShortcutBar.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
EmoteShortcutBar.Visible = false
EmoteShortcutBar.Parent = ScreenGui
Instance.new("UICorner", EmoteShortcutBar).CornerRadius = UDim.new(1, 0)
local ESStroke = Instance.new("UIStroke")
ESStroke.Color = Color3.fromRGB(55, 62, 78)
ESStroke.Thickness = 1.2
ESStroke.Parent = EmoteShortcutBar

local OpenWheelBtn = Instance.new("TextButton")
OpenWheelBtn.Size = UDim2.new(1, -38, 1, -6)
OpenWheelBtn.Position = UDim2.new(0, 4, 0, 3)
OpenWheelBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
OpenWheelBtn.Text = "Emotes"
OpenWheelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenWheelBtn.TextSize = 11
OpenWheelBtn.Font = Enum.Font.GothamBold
OpenWheelBtn.Parent = EmoteShortcutBar
Instance.new("UICorner", OpenWheelBtn).CornerRadius = UDim.new(1, 0)

local StopEmoteBtn = Instance.new("TextButton")
StopEmoteBtn.Size = UDim2.new(0, 28, 0, 28)
StopEmoteBtn.Position = UDim2.new(1, -32, 0.5, -14)
StopEmoteBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 34)
StopEmoteBtn.Text = "■"
StopEmoteBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
StopEmoteBtn.TextSize = 11
StopEmoteBtn.Font = Enum.Font.GothamBold
StopEmoteBtn.Parent = EmoteShortcutBar
Instance.new("UICorner", StopEmoteBtn).CornerRadius = UDim.new(1, 0)

StopEmoteBtn.MouseButton1Click:Connect(function()
    StopAllCustomTracks()
    setStatus("Emote parado.", Color3.fromRGB(156, 163, 175))
end)

makeDraggable(EmoteShortcutBar, EmoteShortcutBar, nil)

-- Overlay da Roleta Circular (Estilo Roblox)
local WheelOverlay = Instance.new("Frame")
WheelOverlay.Size = UDim2.new(1, 0, 1, 0)
WheelOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
WheelOverlay.BackgroundTransparency = 0.52
WheelOverlay.Visible = false
WheelOverlay.ZIndex = 30
WheelOverlay.Parent = ScreenGui

local WheelContainer = Instance.new("Frame")
WheelContainer.Size = UDim2.new(0, 360, 0, 405)
WheelContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
WheelContainer.AnchorPoint = Vector2.new(0.5, 0.5)
WheelContainer.BackgroundTransparency = 1
WheelContainer.ZIndex = 31
WheelContainer.Parent = WheelOverlay

local WheelScale = Instance.new("UIScale")
WheelScale.Parent = WheelContainer

-- Barra de Pesquisa em cima da Roleta
local WheelSearch = Instance.new("TextBox")
WheelSearch.Size = UDim2.new(0, 290, 0, 34)
WheelSearch.Position = UDim2.new(0.5, 0, 0, 8)
WheelSearch.AnchorPoint = Vector2.new(0.5, 0)
WheelSearch.BackgroundColor3 = Color3.fromRGB(25, 27, 33)
WheelSearch.PlaceholderText = "Pesquisar emote (ex: a)..."
WheelSearch.PlaceholderColor3 = Color3.fromRGB(140, 145, 160)
WheelSearch.Text = ""
WheelSearch.TextColor3 = Color3.fromRGB(245, 245, 248)
WheelSearch.TextSize = 12
WheelSearch.Font = Enum.Font.GothamMedium
WheelSearch.ClearTextOnFocus = false
WheelSearch.ZIndex = 32
WheelSearch.Parent = WheelContainer
Instance.new("UICorner", WheelSearch).CornerRadius = UDim.new(1, 0)

local WSStroke = Instance.new("UIStroke")
WSStroke.Color = Color3.fromRGB(58, 63, 75)
WSStroke.Thickness = 1.2
WSStroke.Parent = WheelSearch

-- Disco Circular da Roleta (340 x 340, igual ao Roblox)
local WheelDisc = Instance.new("Frame")
WheelDisc.Size = UDim2.new(0, 340, 0, 340)
WheelDisc.Position = UDim2.new(0.5, 0, 0, 54)
WheelDisc.AnchorPoint = Vector2.new(0.5, 0)
WheelDisc.BackgroundColor3 = Color3.fromRGB(22, 24, 29)
WheelDisc.BackgroundTransparency = 0.12
WheelDisc.BorderSizePixel = 0
WheelDisc.ZIndex = 32
WheelDisc.Parent = WheelContainer
Instance.new("UICorner", WheelDisc).CornerRadius = UDim.new(1, 0)

local DiscStroke = Instance.new("UIStroke")
DiscStroke.Color = Color3.fromRGB(65, 70, 84)
DiscStroke.Thickness = 1.8
DiscStroke.Parent = WheelDisc

-- 3 Linhas Diametrais formando os 6 gomos perfeitos de 60°
for _, ang in ipairs({0, 60, -60}) do
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 336, 0, 1)
    line.Position = UDim2.new(0.5, 0, 0.5, 0)
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Rotation = ang
    line.BackgroundColor3 = Color3.fromRGB(68, 74, 88)
    line.BackgroundTransparency = 0.35
    line.BorderSizePixel = 0
    line.ZIndex = 33
    line.Parent = WheelDisc
end

-- Centro da Roleta (Hub Central com nome, páginas e fechar)
local CenterHub = Instance.new("Frame")
CenterHub.Size = UDim2.new(0, 110, 0, 110)
CenterHub.Position = UDim2.new(0.5, 0, 0.5, 0)
CenterHub.AnchorPoint = Vector2.new(0.5, 0.5)
CenterHub.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
CenterHub.BorderSizePixel = 0
CenterHub.ZIndex = 38
CenterHub.Parent = WheelDisc
Instance.new("UICorner", CenterHub).CornerRadius = UDim.new(1, 0)

local HubStroke = Instance.new("UIStroke")
HubStroke.Color = Color3.fromRGB(72, 78, 94)
HubStroke.Thickness = 1.6
HubStroke.Parent = CenterHub

local HubEmoteName = Instance.new("TextLabel")
HubEmoteName.Size = UDim2.new(1, -16, 0, 32)
HubEmoteName.Position = UDim2.new(0, 8, 0, 14)
HubEmoteName.BackgroundTransparency = 1
HubEmoteName.Text = "Emotes"
HubEmoteName.TextColor3 = Color3.fromRGB(244, 245, 248)
HubEmoteName.TextSize = 11
HubEmoteName.Font = Enum.Font.GothamBold
HubEmoteName.TextWrapped = true
HubEmoteName.ZIndex = 39
HubEmoteName.Parent = CenterHub

local HubPageLbl = Instance.new("TextLabel")
HubPageLbl.Size = UDim2.new(0, 44, 0, 20)
HubPageLbl.Position = UDim2.new(0.5, -22, 0, 48)
HubPageLbl.BackgroundTransparency = 1
HubPageLbl.Text = "1/1"
HubPageLbl.TextColor3 = Color3.fromRGB(156, 163, 175)
HubPageLbl.TextSize = 10
HubPageLbl.Font = Enum.Font.GothamBold
HubPageLbl.ZIndex = 39
HubPageLbl.Parent = CenterHub

local PrevPageBtn = Instance.new("TextButton")
PrevPageBtn.Size = UDim2.new(0, 24, 0, 24)
PrevPageBtn.Position = UDim2.new(0, 8, 0, 46)
PrevPageBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
PrevPageBtn.Text = "<"
PrevPageBtn.TextColor3 = Color3.fromRGB(240, 242, 245)
PrevPageBtn.TextSize = 12
PrevPageBtn.Font = Enum.Font.GothamBold
PrevPageBtn.ZIndex = 39
PrevPageBtn.Parent = CenterHub
Instance.new("UICorner", PrevPageBtn).CornerRadius = UDim.new(1, 0)

local NextPageBtn = Instance.new("TextButton")
NextPageBtn.Size = UDim2.new(0, 24, 0, 24)
NextPageBtn.Position = UDim2.new(1, -32, 0, 46)
NextPageBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
NextPageBtn.Text = ">"
NextPageBtn.TextColor3 = Color3.fromRGB(240, 242, 245)
NextPageBtn.TextSize = 12
NextPageBtn.Font = Enum.Font.GothamBold
NextPageBtn.ZIndex = 39
NextPageBtn.Parent = CenterHub
Instance.new("UICorner", NextPageBtn).CornerRadius = UDim.new(1, 0)

local CloseWheelBtn = Instance.new("TextButton")
CloseWheelBtn.Size = UDim2.new(0, 28, 0, 24)
CloseWheelBtn.Position = UDim2.new(0.5, -14, 1, -30)
CloseWheelBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 34)
CloseWheelBtn.Text = "✕"
CloseWheelBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
CloseWheelBtn.TextSize = 11
CloseWheelBtn.Font = Enum.Font.GothamBold
CloseWheelBtn.ZIndex = 39
CloseWheelBtn.Parent = CenterHub
Instance.new("UICorner", CloseWheelBtn).CornerRadius = UDim.new(1, 0)

-- Cria os 6 Slots Radiais da Roleta com Preview 3D Otimizado
local WheelSlotAngles = { -90, -30, 30, 90, 150, 210 }
local WheelSlots = {}

for i = 1, 6 do
    local rad = math.rad(WheelSlotAngles[i])
    local r = 112
    local cx = 170 + r * math.cos(rad)
    local cy = 170 + r * math.sin(rad)

    local slotBtn = Instance.new("TextButton")
    slotBtn.Size = UDim2.new(0, 86, 0, 86)
    slotBtn.Position = UDim2.new(0, cx, 0, cy)
    slotBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    slotBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 41)
    slotBtn.BackgroundTransparency = 0.25
    slotBtn.Text = ""
    slotBtn.AutoButtonColor = false
    slotBtn.ZIndex = 35
    slotBtn.Parent = WheelDisc
    Instance.new("UICorner", slotBtn).CornerRadius = UDim.new(0, 14)

    local slotStroke = Instance.new("UIStroke")
    slotStroke.Color = Color3.fromRGB(58, 63, 76)
    slotStroke.Thickness = 1
    slotStroke.Transparency = 0.35
    slotStroke.Parent = slotBtn

    local vpFrame = Instance.new("ViewportFrame")
    vpFrame.Size = UDim2.new(0, 62, 0, 58)
    vpFrame.Position = UDim2.new(0.5, 0, 0, 3)
    vpFrame.AnchorPoint = Vector2.new(0.5, 0)
    vpFrame.BackgroundTransparency = 1
    vpFrame.Ambient = Color3.fromRGB(190, 195, 205)
    vpFrame.LightColor = Color3.fromRGB(255, 255, 255)
    vpFrame.ZIndex = 36
    vpFrame.Parent = slotBtn

    local rigObj = createViewportDummy(vpFrame, 5.8, 0.5)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -8, 0, 20)
    nameLbl.Position = UDim2.new(0, 4, 1, -22)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = ""
    nameLbl.TextColor3 = Color3.fromRGB(235, 238, 244)
    nameLbl.TextSize = 10
    nameLbl.Font = Enum.Font.GothamSemibold
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.ZIndex = 37
    nameLbl.Parent = slotBtn

    local numBadge = Instance.new("TextLabel")
    numBadge.Size = UDim2.new(0, 16, 0, 16)
    numBadge.Position = UDim2.new(0, 4, 0, 4)
    numBadge.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    numBadge.BackgroundTransparency = 0.2
    numBadge.Text = tostring(i)
    numBadge.TextColor3 = Color3.fromRGB(156, 163, 175)
    numBadge.TextSize = 9
    numBadge.Font = Enum.Font.GothamBold
    numBadge.ZIndex = 37
    numBadge.Parent = slotBtn
    Instance.new("UICorner", numBadge).CornerRadius = UDim.new(1, 0)

    local favBtn = Instance.new("TextButton")
    favBtn.Size = UDim2.new(0, 22, 0, 22)
    favBtn.Position = UDim2.new(1, -2, 0, 2)
    favBtn.AnchorPoint = Vector2.new(1, 0)
    favBtn.BackgroundTransparency = 1
    favBtn.Text = "☆"
    favBtn.TextColor3 = Color3.fromRGB(156, 163, 175)
    favBtn.TextSize = 14
    favBtn.Font = Enum.Font.GothamBold
    favBtn.ZIndex = 40
    favBtn.Parent = slotBtn

    WheelSlots[i] = {
        btn = slotBtn, stroke = slotStroke, vp = vpFrame, rig = rigObj,
        nameLbl = nameLbl, favBtn = favBtn, emote = nil, previewTrack = nil
    }
end

local function stopAllWheelPreviews()
    for _, slot in ipairs(WheelSlots) do
        if slot.previewTrack then
            pcall(function() slot.previewTrack:Stop(0) end)
            slot.previewTrack = nil
        end
    end
end

local function buildFilteredEmotes()
    local q = string.lower(string.gsub(WheelSearch.Text, "^%s*(.-)%s*$", "%1"))
    local startsFav, startsNorm, contFav, contNorm = {}, {}, {}, {}

    for _, em in ipairs(AllEmotes) do
        local lname = string.lower(em.name)
        local isFav = (Favorites[getEmoteKey(em)] ~= nil)

        if q == "" then
            if isFav then
                table.insert(startsFav, em)
            else
                table.insert(startsNorm, em)
            end
        else
            local isStart = (string.sub(lname, 1, #q) == q)
            if isStart then
                if isFav then table.insert(startsFav, em) else table.insert(startsNorm, em) end
            elseif #q >= 2 and string.find(lname, q, 1, true) ~= nil then
                if isFav then table.insert(contFav, em) else table.insert(contNorm, em) end
            end
        end
    end

    -- Favoritos mais recentes / ordenados alfabeticamente aparecem primeiro nas páginas iniciais
    table.sort(startsFav, function(a, b) return (Favorites[getEmoteKey(a)] or 0) < (Favorites[getEmoteKey(b)] or 0) end)
    table.sort(contFav, function(a, b) return (Favorites[getEmoteKey(a)] or 0) < (Favorites[getEmoteKey(b)] or 0) end)
    table.sort(startsNorm, function(a, b) return a.name < b.name end)
    table.sort(contNorm, function(a, b) return a.name < b.name end)

    local out = {}
    for _, e in ipairs(startsFav) do table.insert(out, e) end
    for _, e in ipairs(startsNorm) do table.insert(out, e) end
    for _, e in ipairs(contFav) do table.insert(out, e) end
    for _, e in ipairs(contNorm) do table.insert(out, e) end
    currentFilteredEmotes = out
end

local renderGen = 0
local function renderWheelPage()
    renderGen += 1
    local myGen = renderGen

    stopAllWheelPreviews()
    buildFilteredEmotes()

    local totalPages = math.max(1, math.ceil(#currentFilteredEmotes / 6))
    wheelPage = math.clamp(wheelPage, 1, totalPages)
    HubPageLbl.Text = wheelPage .. "/" .. totalPages

    local startIdx = (wheelPage - 1) * 6

    for i = 1, 6 do
        local slot = WheelSlots[i]
        local em = currentFilteredEmotes[startIdx + i]
        slot.emote = em

        if em then
            slot.btn.Visible = true
            slot.nameLbl.Text = em.name
            local isFav = (Favorites[getEmoteKey(em)] ~= nil)
            slot.favBtn.Text = isFav and "★" or "☆"
            slot.favBtn.TextColor3 = isFav and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(156, 163, 175)

            -- Carrega o preview 3D animado de forma assíncrona e otimizada só para os 6 slots visíveis
            if wheelOpen and slot.rig and slot.rig.animator then
                task.spawn(function()
                    local animId = resolveEmoteAnimId(em)
                    if myGen ~= renderGen or not wheelOpen then return end
                    if animId then
                        local animObj = Instance.new("Animation")
                        animObj.AnimationId = "rbxassetid://" .. animId
                        local ok, tr = pcall(function()
                            return slot.rig.animator:LoadAnimation(animObj)
                        end)
                        if ok and tr and myGen == renderGen and wheelOpen then
                            pcall(function()
                                tr.Priority = Enum.AnimationPriority.Action4
                                tr.Looped = true
                                tr:Play(0.05, 1, 1)
                            end)
                            slot.previewTrack = tr
                        end
                    end
                end)
            end
        else
            slot.btn.Visible = false
        end
    end
end

WheelRefreshCallback = function()
    if wheelOpen then
        renderWheelPage()
    end
end

local function setWheelOpen(openState)
    wheelOpen = openState
    WheelOverlay.Visible = openState
    if openState then
        HubEmoteName.Text = "Emotes"
        renderWheelPage()
    else
        stopAllWheelPreviews()
    end
end

-- Eventos dos 6 slots da Roleta
for i = 1, 6 do
    local slot = WheelSlots[i]
    slot.btn.MouseEnter:Connect(function()
        if slot.emote then
            HubEmoteName.Text = slot.emote.name
            slot.stroke.Color = Color3.fromRGB(59, 130, 246)
            slot.stroke.Transparency = 0
            slot.btn.BackgroundColor3 = Color3.fromRGB(40, 46, 58)
        end
    end)
    slot.btn.MouseLeave:Connect(function()
        slot.stroke.Color = Color3.fromRGB(58, 63, 76)
        slot.stroke.Transparency = 0.35
        slot.btn.BackgroundColor3 = Color3.fromRGB(30, 33, 41)
    end)
    slot.btn.MouseButton1Click:Connect(function()
        if slot.emote then
            local chosen = slot.emote
            setWheelOpen(false)
            PlayEmoteFE(chosen)
        end
    end)
    slot.favBtn.MouseButton1Click:Connect(function()
        if not slot.emote then return end
        local key = getEmoteKey(slot.emote)
        if Favorites[key] then
            Favorites[key] = nil
        else
            Favorites[key] = os.clock()
        end
        writeJSON(FILES.FAVS, Favorites)
        renderWheelPage()
    end)
end

PrevPageBtn.MouseButton1Click:Connect(function()
    local total = math.max(1, math.ceil(#currentFilteredEmotes / 6))
    wheelPage = (wheelPage > 1) and (wheelPage - 1) or total
    renderWheelPage()
end)

NextPageBtn.MouseButton1Click:Connect(function()
    local total = math.max(1, math.ceil(#currentFilteredEmotes / 6))
    wheelPage = (wheelPage < total) and (wheelPage + 1) or 1
    renderWheelPage()
end)

WheelSearch:GetPropertyChangedSignal("Text"):Connect(function()
    wheelPage = 1
    if wheelOpen then renderWheelPage() end
end)

CloseWheelBtn.MouseButton1Click:Connect(function()
    setWheelOpen(false)
end)

OpenWheelBtn.MouseButton1Click:Connect(function()
    setWheelOpen(not wheelOpen)
end)

-- Aba 2 dentro do Painel Principal: Configurar Roleta de Emotes
do
    local WheelTab = tabPages["WheelTab"]

    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, 0, 0, 146)
    Card.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
    Card.Parent = WheelTab
    Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(43, 48, 59)
    st.Thickness = 1
    st.Parent = Card

    local T1 = Instance.new("TextLabel")
    T1.Size = UDim2.new(1, -24, 0, 22)
    T1.Position = UDim2.new(0, 12, 0, 10)
    T1.BackgroundTransparency = 1
    T1.Text = "Roleta de Emotes (Estilo Roblox)"
    T1.TextColor3 = Color3.fromRGB(243, 244, 246)
    T1.TextSize = 13
    T1.Font = Enum.Font.GothamBold
    T1.TextXAlignment = Enum.TextXAlignment.Left
    T1.Parent = Card

    local Desc = Instance.new("TextLabel")
    Desc.Size = UDim2.new(1, -24, 0, 34)
    Desc.Position = UDim2.new(0, 12, 0, 32)
    Desc.BackgroundTransparency = 1
    Desc.Text = "Catálogo oficial automático, busca, favoritos e preview 3D. O emote para ao caminhar, correr, pular, nadar ou escalar."
    Desc.TextColor3 = Color3.fromRGB(156, 163, 175)
    Desc.TextSize = 10
    Desc.Font = Enum.Font.Gotham
    Desc.TextWrapped = true
    Desc.TextXAlignment = Enum.TextXAlignment.Left
    Desc.Parent = Card

    CatalogStatsLabel = Instance.new("TextLabel")
    CatalogStatsLabel.Size = UDim2.new(1, -24, 0, 16)
    CatalogStatsLabel.Position = UDim2.new(0, 12, 0, 72)
    CatalogStatsLabel.BackgroundTransparency = 1
    CatalogStatsLabel.Text = "Resultados públicos do catálogo: " .. #AllEmotes
    CatalogStatsLabel.TextColor3 = Color3.fromRGB(96, 165, 250)
    CatalogStatsLabel.TextSize = 10
    CatalogStatsLabel.Font = Enum.Font.GothamMedium
    CatalogStatsLabel.TextXAlignment = Enum.TextXAlignment.Left
    CatalogStatsLabel.Parent = Card

    local ToggleWheelBtn = Instance.new("TextButton")
    ToggleWheelBtn.Size = UDim2.new(0.55, -14, 0, 34)
    ToggleWheelBtn.Position = UDim2.new(0, 12, 0, 98)
    ToggleWheelBtn.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
    ToggleWheelBtn.Text = "Ativar Roleta: OFF"
    ToggleWheelBtn.TextColor3 = Color3.fromRGB(229, 231, 235)
    ToggleWheelBtn.TextSize = 11
    ToggleWheelBtn.Font = Enum.Font.GothamBold
    ToggleWheelBtn.Parent = Card
    Instance.new("UICorner", ToggleWheelBtn).CornerRadius = UDim.new(0, 7)

    local OpenNowBtn = Instance.new("TextButton")
    OpenNowBtn.Size = UDim2.new(0.45, -14, 0, 34)
    OpenNowBtn.Position = UDim2.new(0.55, 2, 0, 98)
    OpenNowBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    OpenNowBtn.Text = "Abrir Roleta Agora"
    OpenNowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    OpenNowBtn.TextSize = 11
    OpenNowBtn.Font = Enum.Font.GothamBold
    OpenNowBtn.Parent = Card
    Instance.new("UICorner", OpenNowBtn).CornerRadius = UDim.new(0, 7)

    local function syncToggle()
        EmoteShortcutBar.Visible = wheelEnabled
        ToggleWheelBtn.Text = wheelEnabled and "Roleta Ativada: ON" or "Ativar Roleta: OFF"
        ToggleWheelBtn.BackgroundColor3 = wheelEnabled and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(36, 40, 50)
    end

    ToggleWheelBtn.MouseButton1Click:Connect(function()
        wheelEnabled = not wheelEnabled
        syncToggle()
        if not wheelEnabled then setWheelOpen(false) end
        setStatus(wheelEnabled and "Roleta ativada! Use o botão 'Emotes' ou tecla B." or "Roleta desativada.", Color3.fromRGB(156, 163, 175))
    end)

    OpenNowBtn.MouseButton1Click:Connect(function()
        if not wheelEnabled then
            wheelEnabled = true
            syncToggle()
        end
        setWheelOpen(true)
    end)

    local ClearFavsBtn = Instance.new("TextButton")
    ClearFavsBtn.Size = UDim2.new(1, 0, 0, 32)
    ClearFavsBtn.Position = UDim2.new(0, 0, 0, 158)
    ClearFavsBtn.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
    ClearFavsBtn.Text = "Limpar Todos os Favoritos"
    ClearFavsBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
    ClearFavsBtn.TextSize = 11
    ClearFavsBtn.Font = Enum.Font.GothamSemibold
    ClearFavsBtn.Parent = WheelTab
    Instance.new("UICorner", ClearFavsBtn).CornerRadius = UDim.new(0, 7)

    ClearFavsBtn.MouseButton1Click:Connect(function()
        Favorites = {}
        writeJSON(FILES.FAVS, Favorites)
        if wheelOpen then renderWheelPage() end
        setStatus("Favoritos limpos.", Color3.fromRGB(245, 158, 11))
    end)
end

-- Atalho de teclado B para abrir/fechar Roleta quando ativada
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if wheelEnabled and input.KeyCode == Enum.KeyCode.B then
        setWheelOpen(not wheelOpen)
    end
end)

-- ==========================================
-- 9. ABA 3: CRIAR ANIMAÇÃO (COM PREVIEW 3D AO VIVO + SALVAS)
-- ==========================================
do
    local EditorPage = tabPages["Editor"]

    local EditorLayers = {
        { enabled = true,  id = "4686925579", weight = 1.0, speed = 0.0, startTime = 0.90, endTime = 0.0, priority = "Action4" },
        { enabled = true,  id = "507767968",  weight = 0.55,speed = 1.0, startTime = 0.00, endTime = 0.0, priority = "Action3" },
        { enabled = false, id = "",           weight = 1.0, speed = 1.0, startTime = 0.00, endTime = 0.0, priority = "Action2" },
    }
    local selLayer = 1

    -- Sub-tabs: Criar | Minhas Salvas | IDs Base
    local SubNav = Instance.new("Frame")
    SubNav.Size = UDim2.new(1, 0, 0, 26)
    SubNav.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
    SubNav.Parent = EditorPage
    Instance.new("UICorner", SubNav).CornerRadius = UDim.new(0, 6)

    local subViews, subBtns = {}, {}
    local function switchSub(k)
        for key, v in pairs(subViews) do
            v.Visible = (key == k)
            subBtns[key].BackgroundColor3 = (key == k) and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(26, 29, 36)
            subBtns[key].TextColor3 = (key == k) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(156, 163, 175)
        end
    end

    for i, def in ipairs({
        { k = "Build", t = "Editor + Preview" },
        { k = "Saves", t = "Salvas" },
        { k = "Bases", t = "IDs Base" }
    }) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1/3, -2, 1, -4)
        b.Position = UDim2.new((i - 1)/3, 1, 0, 2)
        b.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
        b.Text = def.t
        b.TextColor3 = Color3.fromRGB(156, 163, 175)
        b.TextSize = 10
        b.Font = Enum.Font.GothamBold
        b.Parent = SubNav
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)

        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 1, -32)
        f.Position = UDim2.new(0, 0, 0, 32)
        f.BackgroundTransparency = 1
        f.Visible = false
        f.Parent = EditorPage

        subBtns[def.k] = b
        subViews[def.k] = f
        b.MouseButton1Click:Connect(function() switchSub(def.k) end)
    end

    -- == SUB-TELA: EDITOR + PREVIEW 3D AO VIVO ==
    local BuildView = subViews["Build"]

    -- Lado Esquerdo: Controles das 3 Camadas
    local LeftEd = Instance.new("Frame")
    LeftEd.Size = UDim2.new(0.60, -4, 1, 0)
    LeftEd.BackgroundTransparency = 1
    LeftEd.Parent = BuildView

    -- Lado Direito: Preview 3D ao vivo!
    local RightPrev = Instance.new("Frame")
    RightPrev.Size = UDim2.new(0.40, 0, 1, 0)
    RightPrev.Position = UDim2.new(0.60, 4, 0, 0)
    RightPrev.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    RightPrev.Parent = BuildView
    Instance.new("UICorner", RightPrev).CornerRadius = UDim.new(0, 8)
    local PrevStroke = Instance.new("UIStroke")
    PrevStroke.Color = Color3.fromRGB(43, 48, 59)
    PrevStroke.Thickness = 1
    PrevStroke.Parent = RightPrev

    local PrevTitle = Instance.new("TextLabel")
    PrevTitle.Size = UDim2.new(1, 0, 0, 20)
    PrevTitle.BackgroundTransparency = 1
    PrevTitle.Text = "Preview 3D"
    PrevTitle.TextColor3 = Color3.fromRGB(209, 213, 219)
    PrevTitle.TextSize = 10
    PrevTitle.Font = Enum.Font.GothamBold
    PrevTitle.Parent = RightPrev

    local EditorVP = Instance.new("ViewportFrame")
    EditorVP.Size = UDim2.new(1, -8, 1, -56)
    EditorVP.Position = UDim2.new(0, 4, 0, 20)
    EditorVP.BackgroundColor3 = Color3.fromRGB(16, 18, 23)
    EditorVP.Ambient = Color3.fromRGB(190, 195, 205)
    EditorVP.LightColor = Color3.fromRGB(255, 255, 255)
    EditorVP.Parent = RightPrev
    Instance.new("UICorner", EditorVP).CornerRadius = UDim.new(0, 6)

    local editorDummy = createViewportDummy(EditorVP, 6.4, 0.5)
    local prevAngle = 0
    local prevTracks = {}
    local prevConn = nil

    local function stopEditorPreview()
        if prevConn then prevConn:Disconnect(); prevConn = nil end
        for _, item in ipairs(prevTracks) do
            if item.track then pcall(function() item.track:Stop(0) end) end
        end
        prevTracks = {}
    end

    local function updateEditorPreview()
        stopEditorPreview()
        if not editorDummy or not editorDummy.animator then return end
        if not MainFrame.Visible or not tabPages["Editor"].Visible then return end

        for i = 1, 3 do
            local cfg = EditorLayers[i]
            if cfg.enabled and cfg.id ~= "" then
                local cleanId = string.match(cfg.id, "%d+")
                if cleanId then
                    local a = Instance.new("Animation")
                    a.AnimationId = "rbxassetid://" .. cleanId
                    local ok, tr = pcall(function() return editorDummy.animator:LoadAnimation(a) end)
                    if ok and tr then
                        pcall(function()
                            tr.Priority = Enum.AnimationPriority[cfg.priority] or Enum.AnimationPriority.Action4
                            tr.Looped = (cfg.endTime <= cfg.startTime) and (cfg.speed ~= 0)
                            tr:Play(0.05, cfg.weight, cfg.speed)
                            if cfg.startTime > 0 then tr.TimePosition = cfg.startTime end
                        end)
                        table.insert(prevTracks, { track = tr, cfg = cfg })
                    end
                end
            end
        end

        if #prevTracks > 0 then
            prevConn = RunService.Heartbeat:Connect(function()
                if not MainFrame.Visible or not tabPages["Editor"].Visible then
                    stopEditorPreview()
                    return
                end
                for _, item in ipairs(prevTracks) do
                    local tr, c = item.track, item.cfg
                    pcall(function()
                        tr:AdjustWeight(c.weight, 0)
                        tr:AdjustSpeed(c.speed)
                        if c.speed == 0 then
                            if not tr.IsPlaying then tr:Play(0, c.weight, 0) end
                            local tPos = c.startTime
                            if tr.Length > 0 then tPos = math.clamp(tPos, 0, math.max(0, tr.Length - 0.02)) end
                            tr.TimePosition = tPos
                        else
                            if not tr.IsPlaying then
                                tr:Play(0.05, c.weight, c.speed)
                                if c.startTime > 0 then tr.TimePosition = c.startTime end
                            elseif c.endTime > c.startTime then
                                if c.speed > 0 and (tr.TimePosition >= c.endTime or tr.TimePosition < c.startTime) then
                                    tr.TimePosition = c.startTime
                                elseif c.speed < 0 and (tr.TimePosition <= c.startTime or tr.TimePosition > c.endTime) then
                                    tr.TimePosition = c.endTime
                                end
                            end
                        end
                    end)
                end
            end)
        end
    end

    -- Botões de girar câmera do Preview 3D
    local RotLeft = Instance.new("TextButton")
    RotLeft.Size = UDim2.new(0.46, 0, 0, 24)
    RotLeft.Position = UDim2.new(0.03, 0, 1, -28)
    RotLeft.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
    RotLeft.Text = "⟲ Girar"
    RotLeft.TextColor3 = Color3.fromRGB(220, 224, 232)
    RotLeft.TextSize = 10
    RotLeft.Font = Enum.Font.GothamBold
    RotLeft.Parent = RightPrev
    Instance.new("UICorner", RotLeft).CornerRadius = UDim.new(0, 5)

    local RotRight = Instance.new("TextButton")
    RotRight.Size = UDim2.new(0.46, 0, 0, 24)
    RotRight.Position = UDim2.new(0.51, 0, 1, -28)
    RotRight.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
    RotRight.Text = "Girar ⟳"
    RotRight.TextColor3 = Color3.fromRGB(220, 224, 232)
    RotRight.TextSize = 10
    RotRight.Font = Enum.Font.GothamBold
    RotRight.Parent = RightPrev
    Instance.new("UICorner", RotRight).CornerRadius = UDim.new(0, 5)

    local function rotateCam(delta)
        if not editorDummy then return end
        prevAngle += math.rad(delta)
        local p = editorDummy.pivot
        local offset = Vector3.new(math.sin(prevAngle) * 6.4, 0.5, -math.cos(prevAngle) * 6.4)
        editorDummy.cam.CFrame = CFrame.lookAt(p + offset, p + Vector3.new(0, 0.2, 0))
    end
    RotLeft.MouseButton1Click:Connect(function() rotateCam(-45) end)
    RotRight.MouseButton1Click:Connect(function() rotateCam(45) end)

    -- Controles da Esquerda
    local LayerPills = Instance.new("Frame")
    LayerPills.Size = UDim2.new(1, 0, 0, 24)
    LayerPills.BackgroundTransparency = 1
    LayerPills.Parent = LeftEd

    local layerBtns = {}
    local EdScroll = Instance.new("ScrollingFrame")
    EdScroll.Size = UDim2.new(1, 0, 1, -92)
    EdScroll.Position = UDim2.new(0, 0, 0, 28)
    EdScroll.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    EdScroll.BorderSizePixel = 0
    EdScroll.ScrollBarThickness = 3
    EdScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    EdScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    EdScroll.Parent = LeftEd
    Instance.new("UICorner", EdScroll).CornerRadius = UDim.new(0, 7)

    local EdLayout = Instance.new("UIListLayout")
    EdLayout.Padding = UDim.new(0, 5)
    EdLayout.Parent = EdScroll
    local EdPad = Instance.new("UIPadding")
    EdPad.PaddingTop, EdPad.PaddingBottom, EdPad.PaddingLeft, EdPad.PaddingRight = UDim.new(0,6), UDim.new(0,6), UDim.new(0,6), UDim.new(0,6)
    EdPad.Parent = EdScroll

    local RowEn = Instance.new("Frame")
    RowEn.Size = UDim2.new(1, 0, 0, 24)
    RowEn.BackgroundTransparency = 1
    RowEn.Parent = EdScroll

    local EnBtn = Instance.new("TextButton")
    EnBtn.Size = UDim2.new(0.48, 0, 1, 0)
    EnBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    EnBtn.Text = "Ativa: ON"
    EnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    EnBtn.TextSize = 10
    EnBtn.Font = Enum.Font.GothamBold
    EnBtn.Parent = RowEn
    Instance.new("UICorner", EnBtn).CornerRadius = UDim.new(0, 5)

    local IdInput = Instance.new("TextBox")
    IdInput.Size = UDim2.new(0.50, 0, 1, 0)
    IdInput.Position = UDim2.new(0.50, 0, 0, 0)
    IdInput.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
    IdInput.PlaceholderText = "ID..."
    IdInput.Text = ""
    IdInput.TextColor3 = Color3.fromRGB(243, 244, 246)
    IdInput.TextSize = 10
    IdInput.Font = Enum.Font.Gotham
    IdInput.ClearTextOnFocus = false
    IdInput.Parent = RowEn
    Instance.new("UICorner", IdInput).CornerRadius = UDim.new(0, 5)

    local refreshEdFields
    local function mkStep(lblTxt, step, minV, maxV, fmt, fn)
        local r = Instance.new("Frame")
        r.Size = UDim2.new(1, 0, 0, 24)
        r.BackgroundTransparency = 1
        r.Parent = EdScroll

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0.40, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.Text = lblTxt
        l.TextColor3 = Color3.fromRGB(185, 190, 202)
        l.TextSize = 10
        l.Font = Enum.Font.GothamMedium
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = r

        local m = Instance.new("TextButton")
        m.Size = UDim2.new(0, 26, 1, 0)
        m.Position = UDim2.new(0.42, 0, 0, 0)
        m.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
        m.Text = "-"
        m.TextColor3 = Color3.fromRGB(240, 242, 245)
        m.TextSize = 13
        m.Font = Enum.Font.GothamBold
        m.Parent = r
        Instance.new("UICorner", m).CornerRadius = UDim.new(0, 5)

        local vb = Instance.new("TextBox")
        vb.Size = UDim2.new(0, 48, 1, 0)
        vb.Position = UDim2.new(0.42, 29, 0, 0)
        vb.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
        vb.Text = "0"
        vb.TextColor3 = Color3.fromRGB(243, 244, 246)
        vb.TextSize = 10
        vb.Font = Enum.Font.GothamBold
        vb.ClearTextOnFocus = false
        vb.Parent = r
        Instance.new("UICorner", vb).CornerRadius = UDim.new(0, 5)

        local p = Instance.new("TextButton")
        p.Size = UDim2.new(0, 26, 1, 0)
        p.Position = UDim2.new(0.42, 80, 0, 0)
        p.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
        p.Text = "+"
        p.TextColor3 = Color3.fromRGB(240, 242, 245)
        p.TextSize = 13
        p.Font = Enum.Font.GothamBold
        p.Parent = r
        Instance.new("UICorner", p).CornerRadius = UDim.new(0, 5)

        local function setVal(n)
            local c = math.clamp(math.floor(n * 100 + 0.5) / 100, minV, maxV)
            vb.Text = string.format(fmt, c)
            fn(c)
            updateEditorPreview()
        end
        m.MouseButton1Click:Connect(function() setVal((tonumber(vb.Text) or 0) - step) end)
        p.MouseButton1Click:Connect(function() setVal((tonumber(vb.Text) or 0) + step) end)
        vb.FocusLost:Connect(function()
            local cur = tonumber(vb.Text)
            if cur then setVal(cur) else refreshEdFields() end
        end)
        return vb
    end

    local WBox = mkStep("Peso:", 0.1, 0, 1, "%.2f", function(v) EditorLayers[selLayer].weight = v end)
    local SBox = mkStep("Veloc.:", 0.1, -3, 5, "%.2f", function(v) EditorLayers[selLayer].speed = v end)
    local StBox = mkStep("Início:", 0.05, 0, 10, "%.2f", function(v) EditorLayers[selLayer].startTime = v end)
    local EnBox = mkStep("Fim:", 0.05, 0, 10, "%.2f", function(v) EditorLayers[selLayer].endTime = v end)

    EnBtn.MouseButton1Click:Connect(function()
        EditorLayers[selLayer].enabled = not EditorLayers[selLayer].enabled
        refreshEdFields()
        updateEditorPreview()
    end)

    IdInput.FocusLost:Connect(function()
        local clean = string.match(IdInput.Text, "%d+") or ""
        EditorLayers[selLayer].id = clean
        IdInput.Text = clean
        updateEditorPreview()
    end)

    for i = 1, 3 do
        local lb = Instance.new("TextButton")
        lb.Size = UDim2.new(1/3, -3, 1, 0)
        lb.Position = UDim2.new((i - 1)/3, 1, 0, 0)
        lb.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
        lb.Text = "Cam " .. i
        lb.TextColor3 = Color3.fromRGB(209, 213, 219)
        lb.TextSize = 10
        lb.Font = Enum.Font.GothamBold
        lb.Parent = LayerPills
        Instance.new("UICorner", lb).CornerRadius = UDim.new(0, 5)
        layerBtns[i] = lb
        lb.MouseButton1Click:Connect(function()
            selLayer = i
            refreshEdFields()
        end)
    end

    -- Barra de Usar no Avatar + Salvar
    local EdBottom = Instance.new("Frame")
    EdBottom.Size = UDim2.new(1, 0, 0, 60)
    EdBottom.Position = UDim2.new(0, 0, 1, -60)
    EdBottom.BackgroundTransparency = 1
    EdBottom.Parent = LeftEd

    local UseMeBtn = Instance.new("TextButton")
    UseMeBtn.Size = UDim2.new(0.64, 0, 0, 28)
    UseMeBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    UseMeBtn.Text = "Usar no Meu Avatar (FE)"
    UseMeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    UseMeBtn.TextSize = 10
    UseMeBtn.Font = Enum.Font.GothamBold
    UseMeBtn.Parent = EdBottom
    Instance.new("UICorner", UseMeBtn).CornerRadius = UDim.new(0, 6)

    local StopMeBtn = Instance.new("TextButton")
    StopMeBtn.Size = UDim2.new(0.34, 0, 0, 28)
    StopMeBtn.Position = UDim2.new(0.66, 0, 0, 0)
    StopMeBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 34)
    StopMeBtn.Text = "Parar"
    StopMeBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
    StopMeBtn.TextSize = 10
    StopMeBtn.Font = Enum.Font.GothamBold
    StopMeBtn.Parent = EdBottom
    Instance.new("UICorner", StopMeBtn).CornerRadius = UDim.new(0, 6)

    local SaveName = Instance.new("TextBox")
    SaveName.Size = UDim2.new(0.64, 0, 0, 28)
    SaveName.Position = UDim2.new(0, 0, 0, 32)
    SaveName.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
    SaveName.PlaceholderText = "Nome p/ salvar..."
    SaveName.Text = ""
    SaveName.TextColor3 = Color3.fromRGB(243, 244, 246)
    SaveName.TextSize = 10
    SaveName.Font = Enum.Font.Gotham
    SaveName.ClearTextOnFocus = false
    SaveName.Parent = EdBottom
    Instance.new("UICorner", SaveName).CornerRadius = UDim.new(0, 6)

    local SaveCreateBtn = Instance.new("TextButton")
    SaveCreateBtn.Size = UDim2.new(0.34, 0, 0, 28)
    SaveCreateBtn.Position = UDim2.new(0.66, 0, 0, 32)
    SaveCreateBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    SaveCreateBtn.Text = "Salvar"
    SaveCreateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SaveCreateBtn.TextSize = 10
    SaveCreateBtn.Font = Enum.Font.GothamBold
    SaveCreateBtn.Parent = EdBottom
    Instance.new("UICorner", SaveCreateBtn).CornerRadius = UDim.new(0, 6)

    UseMeBtn.MouseButton1Click:Connect(function()
        PlayLayersOnPlayer(EditorLayers, "Animação Criada")
    end)

    StopMeBtn.MouseButton1Click:Connect(function()
        StopAllCustomTracks()
        setStatus("Animação parada.", Color3.fromRGB(156, 163, 175))
    end)

    -- == SUB-TELA: SALVAS ==
    local SavesView = subViews["Saves"]
    local SavesScroll = Instance.new("ScrollingFrame")
    SavesScroll.Size = UDim2.new(1, 0, 1, 0)
    SavesScroll.BackgroundTransparency = 1
    SavesScroll.BorderSizePixel = 0
    SavesScroll.ScrollBarThickness = 3
    SavesScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    SavesScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    SavesScroll.Parent = SavesView
    local SLayout = Instance.new("UIListLayout")
    SLayout.Padding = UDim.new(0, 6)
    SLayout.Parent = SavesScroll

    local function cloneLayers(src)
        local out = {}
        for i = 1, 3 do
            local l = src[i] or {}
            out[i] = {
                enabled = (l.enabled == true), id = tostring(l.id or ""),
                weight = tonumber(l.weight) or 1, speed = tonumber(l.speed) or 1,
                startTime = tonumber(l.startTime) or 0, endTime = tonumber(l.endTime) or 0,
                priority = tostring(l.priority or "Action4"),
            }
        end
        return out
    end

    local function renderSaves()
        for _, c in ipairs(SavesScroll:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        for idx, sv in ipairs(CustomSaves) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 36)
            row.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
            row.Parent = SavesScroll
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

            local nm = Instance.new("TextLabel")
            nm.Size = UDim2.new(0.46, 0, 1, 0)
            nm.Position = UDim2.new(0, 10, 0, 0)
            nm.BackgroundTransparency = 1
            nm.Text = sv.name
            nm.TextColor3 = Color3.fromRGB(243, 244, 246)
            nm.TextSize = 11
            nm.Font = Enum.Font.GothamBold
            nm.TextXAlignment = Enum.TextXAlignment.Left
            nm.TextTruncate = Enum.TextTruncate.AtEnd
            nm.Parent = row

            local function mkB(txt, xS, wS, bg, fg, fn)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(wS, -3, 0, 24)
                b.Position = UDim2.new(xS, 0, 0.5, -12)
                b.BackgroundColor3 = bg
                b.Text = txt
                b.TextColor3 = fg
                b.TextSize = 10
                b.Font = Enum.Font.GothamBold
                b.Parent = row
                Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
                b.MouseButton1Click:Connect(fn)
            end

            mkB("Usar", 0.48, 0.18, Color3.fromRGB(16, 185, 129), Color3.fromRGB(255, 255, 255), function()
                PlayLayersOnPlayer(sv.layers, sv.name)
            end)
            mkB("Editar", 0.66, 0.18, Color3.fromRGB(59, 130, 246), Color3.fromRGB(255, 255, 255), function()
                EditorLayers = cloneLayers(sv.layers)
                selLayer = 1
                refreshEdFields()
                switchSub("Build")
                updateEditorPreview()
            end)
            mkB("✕", 0.84, 0.15, Color3.fromRGB(48, 30, 34), Color3.fromRGB(248, 113, 113), function()
                table.remove(CustomSaves, idx)
                writeJSON(FILES.SAVES, CustomSaves)
                renderSaves()
            end)
        end
    end

    SaveCreateBtn.MouseButton1Click:Connect(function()
        local nm = SaveName.Text
        if nm == "" or string.gsub(nm, "%s+", "") == "" then
            nm = "Animação #" .. (#CustomSaves + 1)
        end
        table.insert(CustomSaves, 1, { name = nm, layers = cloneLayers(EditorLayers) })
        writeJSON(FILES.SAVES, CustomSaves)
        SaveName.Text = ""
        renderSaves()
        setStatus("Salvo com sucesso: " .. nm, Color3.fromRGB(16, 185, 129))
    end)

    -- == SUB-TELA: IDS BASE ==
    local BasesView = subViews["Bases"]
    local BasesScroll = Instance.new("ScrollingFrame")
    BasesScroll.Size = UDim2.new(1, 0, 1, 0)
    BasesScroll.BackgroundTransparency = 1
    BasesScroll.BorderSizePixel = 0
    BasesScroll.ScrollBarThickness = 3
    BasesScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    BasesScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    BasesScroll.Parent = BasesView

    local BGrid = Instance.new("UIGridLayout")
    BGrid.CellSize = UDim2.new(0.5, -4, 0, 34)
    BGrid.CellPadding = UDim2.new(0, 6, 0, 6)
    BGrid.Parent = BasesScroll

    for _, item in ipairs(LibraryAnims) do
        local b = Instance.new("TextButton")
        b.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
        b.Text = item.name
        b.TextColor3 = Color3.fromRGB(229, 231, 235)
        b.TextSize = 10
        b.Font = Enum.Font.GothamSemibold
        b.Parent = BasesScroll
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

        b.MouseButton1Click:Connect(function()
            EditorLayers[selLayer].id = item.id
            EditorLayers[selLayer].enabled = true
            refreshEdFields()
            switchSub("Build")
            updateEditorPreview()
            setStatus(item.name .. " enviado à Camada " .. selLayer, Color3.fromRGB(96, 165, 250))
        end)
    end

    refreshEdFields = function()
        for i = 1, 3 do
            local sel = (i == selLayer)
            layerBtns[i].BackgroundColor3 = sel and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(26, 29, 36)
            layerBtns[i].TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(156, 163, 175)
            layerBtns[i].Text = "Cam " .. i .. (EditorLayers[i].enabled and " •" or "")
        end
        local c = EditorLayers[selLayer]
        EnBtn.Text = c.enabled and "Ativa: ON" or "Ativa: OFF"
        EnBtn.BackgroundColor3 = c.enabled and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(55, 60, 72)
        IdInput.Text = c.id
        WBox.Text = string.format("%.2f", c.weight)
        SBox.Text = string.format("%.2f", c.speed)
        StBox.Text = string.format("%.2f", c.startTime)
        EnBox.Text = string.format("%.2f", c.endTime)
    end

    onTabChangedCallback = function(tabKey)
        if tabKey == "Editor" then
            updateEditorPreview()
        else
            stopEditorPreview()
        end
    end

    refreshEdFields()
    renderSaves()
    switchSub("Build")
end

-- ==========================================
-- 10. ESCALA RESPONSIVA + RESPAWN + FECHAR
-- ==========================================
local function updateAllScales()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(900, 450)
    UIScale.Scale = math.clamp(math.min((vp.X * 0.94) / 520, (vp.Y * 0.92) / 355), 0.62, 1.22)
    WheelScale.Scale = math.clamp(math.min((vp.X * 0.92) / 360, (vp.Y * 0.92) / 405), 0.65, 1.18)
end
updateAllScales()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAllScales)
end

-- Reaplica automaticamente o pacote de locomoção ao renascer
local charConn = LocalPlayer.CharacterAdded:Connect(function(character)
    StopAllCustomTracks()
    for _, connection in ipairs(movementStopConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(movementStopConnections)
    local newHumanoid = character:WaitForChild("Humanoid", 10)
    if newHumanoid then bindAutomaticEmoteStop(newHumanoid) end
    if ActiveLocomotion then
        task.wait(0.8)
        ApplyLocomotionPack(ActiveLocomotion, true)
    end
end)

-- Se já houver locomoção salva do uso anterior, aplica ao iniciar
if ActiveLocomotion and LocalPlayer.Character then
    task.spawn(function()
        task.wait(0.4)
        ApplyLocomotionPack(ActiveLocomotion, true)
    end)
end

switchTab("Locomotion")

CloseBtn.MouseButton1Click:Connect(function()
    StopAllCustomTracks()
    stopAllWheelPreviews()
    for _, connection in ipairs(movementStopConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(movementStopConnections)
    if charConn then charConn:Disconnect() end
    ScreenGui:Destroy()
end)
