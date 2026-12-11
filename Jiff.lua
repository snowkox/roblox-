--[======================================================================]--
--      ROBLOX AI STUDIO v2 — CHAT INTELIGENTE + SPY + STUDIO MOBILE      --
--[======================================================================]--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Remove instância anterior caso o script seja re-executado
local UI_NAME = "RobloxAIStudioV2"
pcall(function()
    if CoreGui:FindFirstChild(UI_NAME) then CoreGui[UI_NAME]:Destroy() end
end)
pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg and pg:FindFirstChild(UI_NAME) then pg[UI_NAME]:Destroy() end
end)

-- =========================================================================
-- 1. CAMADA DE COMPATIBILIDADE UNIVERSAL
-- =========================================================================
local Compat = {}
Compat.Connections = {}

local function trackConn(conn)
    if conn then table.insert(Compat.Connections, conn) end
    return conn
end

function Compat.Cleanup()
    for _, c in ipairs(Compat.Connections) do
        pcall(function() c:Disconnect() end)
    end
    Compat.Connections = {}
end

Compat.RequestFn = (typeof(request) == "function" and request)
    or (typeof(http_request) == "function" and http_request)
    or (typeof(syn) == "table" and typeof(syn.request) == "function" and syn.request)
    or (typeof(http) == "table" and typeof(http.request) == "function" and http.request)
    or nil

Compat.ClipboardFn = (typeof(setclipboard) == "function" and setclipboard)
    or (typeof(toclipboard) == "function" and toclipboard)
    or (typeof(syn) == "table" and typeof(syn.write_clipboard) == "function" and syn.write_clipboard)
    or nil

Compat.HasFS = (typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function")
Compat.LoadstringFn = (typeof(loadstring) == "function" and loadstring) or nil

function Compat.SafeRequest(reqData)
    if not Compat.RequestFn then
        return nil, "Executor sem suporte a HTTP request."
    end
    local ok, res = pcall(function()
        return Compat.RequestFn(reqData)
    end)
    if not ok then
        return nil, tostring(res)
    end
    return res, nil
end

function Compat.Copy(text)
    if Compat.ClipboardFn then
        local ok = pcall(function() Compat.ClipboardFn(tostring(text)) end)
        return ok
    end
    return false
end

function Compat.SaveJSON(filename, data)
    if not Compat.HasFS then return false end
    local ok = pcall(function()
        writefile(filename, HttpService:JSONEncode(data))
    end)
    return ok
end

function Compat.LoadJSON(filename)
    if not Compat.HasFS then return nil end
    local ok, res = pcall(function()
        if isfile(filename) then
            return HttpService:JSONDecode(readfile(filename))
        end
        return nil
    end)
    return ok and res or nil
end

-- =========================================================================
-- 2. CONFIGURAÇÕES E CREDENCIAIS
-- =========================================================================
local SAVE_FILE = "RobloxAIStudioV2_Data.json"

local Config = {
    TokenHarborKey = "thk_live_34mgJWfbFIVxLtuqGkyXAMDPtY_7qr_8VYP2UKsINMlvzn6wwZemz5s9fhnFrrmx",
    TokenHarborUrl = "https://tokenharbor.ai/v1/chat/completions",
    TokenHarborModelsUrl = "https://tokenharbor.ai/v1/models",

    OpenRouterKey = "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",
    OpenRouterUrl = "https://openrouter.ai/api/v1/chat/completions",
    OpenRouterModelsUrl = "https://openrouter.ai/api/v1/models",

    CurrentProvider = "TokenHarbor",
    CurrentModel = "deepseek-v4.1-flash:free",
    OnlyFreeModels = true,
    LiveSpyEnabled = true,
    ChunkedDeepRead = true,
    Temperature = 0.35
}

-- =========================================================================
-- 3. SISTEMA SPY AVANÇADO (ESCANNER + MONITOR AO VIVO + LINHA A LINHA)
-- =========================================================================
local Spy = {
    GameName = "Carregando...",
    PlaceId = game.PlaceId,
    Entries = {},        -- { {kind="RemoteEvent", name="...", path="...", live=false} }
    SeenPaths = {},
    LiveCount = 0,
    OnUpdate = nil
}

pcall(function()
    local info = MarketplaceService:GetProductInfo(game.PlaceId)
    if info and info.Name then
        Spy.GameName = info.Name
    end
end)
if Spy.GameName == "Carregando..." then
    Spy.GameName = game.Name ~= "" and game.Name or ("Place_" .. tostring(game.PlaceId))
end

local INTERESTING_CLASSES = {
    RemoteEvent = true,
    RemoteFunction = true,
    UnreliableRemoteEvent = true,
    BindableEvent = true,
    BindableFunction = true,
    ProximityPrompt = true,
    ClickDetector = true
}

local function addSpyEntry(obj, isLive)
    if not obj or not obj.Parent then return end
    if not INTERESTING_CLASSES[obj.ClassName] then return end

    local fullPath = ""
    local ok = pcall(function() fullPath = obj:GetFullName() end)
    if not ok or fullPath == "" or Spy.SeenPaths[fullPath] then return end

    Spy.SeenPaths[fullPath] = true
    table.insert(Spy.Entries, {
        kind = obj.ClassName,
        name = obj.Name,
        path = fullPath,
        live = isLive == true
    })
    if isLive then Spy.LiveCount += 1 end
    if Spy.OnUpdate then pcall(Spy.OnUpdate) end
end

function Spy.FullScan()
    Spy.Entries = {}
    Spy.SeenPaths = {}
    Spy.LiveCount = 0

    local containers = { ReplicatedStorage, Workspace }
    pcall(function()
        if LocalPlayer:FindFirstChild("PlayerGui") then table.insert(containers, LocalPlayer.PlayerGui) end
        if LocalPlayer:FindFirstChild("Backpack") then table.insert(containers, LocalPlayer.Backpack) end
    end)

    for _, root in ipairs(containers) do
        pcall(function()
            for _, desc in ipairs(root:GetDescendants()) do
                addSpyEntry(desc, false)
            end
        end)
    end

    if Spy.OnUpdate then pcall(Spy.OnUpdate) end
    return #Spy.Entries
end

function Spy.StartLiveMonitor()
    local function hookContainer(container)
        pcall(function()
            trackConn(container.DescendantAdded:Connect(function(desc)
                if Config.LiveSpyEnabled then
                    addSpyEntry(desc, true)
                end
            end))
        end)
    end
    hookContainer(ReplicatedStorage)
    hookContainer(Workspace)
end

function Spy.GetPlayerSnapshot()
    local parts = {}
    table.insert(parts, string.format("Jogo: %s | PlaceId: %d | Players: %d", Spy.GameName, Spy.PlaceId, #Players:GetPlayers()))

    -- Posição e Ferramentas
    pcall(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            table.insert(parts, string.format("Posição Local: (%.1f, %.1f, %.1f)", root.Position.X, root.Position.Y, root.Position.Z))
        end
        local tools = {}
        if char then
            for _, c in ipairs(char:GetChildren()) do
                if c:IsA("Tool") then table.insert(tools, c.Name .. " [Equipada]") end
            end
        end
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") then table.insert(tools, t.Name) end
            end
        end
        if #tools > 0 then
            table.insert(parts, "Tools: " .. table.concat(tools, ", "))
        end
    end)

    -- Leaderstats
    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            local stats = {}
            for _, v in ipairs(ls:GetChildren()) do
                if v:IsA("ValueBase") then
                    table.insert(stats, v.Name .. "=" .. tostring(v.Value))
                end
            end
            if #stats > 0 then
                table.insert(parts, "Leaderstats: " .. table.concat(stats, ", "))
            end
        end
    end)

    return table.concat(parts, "\n")
end

function Spy.GetFormattedLines()
    local lines = {}
    for i, e in ipairs(Spy.Entries) do
        local tag = e.live and " [AO VIVO]" or ""
        table.insert(lines, string.format("[%03d] [%s]%s %s", i, e.kind, tag, e.path))
    end
    return lines
end

function Spy.GetChunks(linesPerChunk)
    linesPerChunk = linesPerChunk or 75
    local lines = Spy.GetFormattedLines()
    local chunks = {}
    for i = 1, #lines, linesPerChunk do
        local slice = {}
        for j = i, math.min(i + linesPerChunk - 1, #lines) do
            table.insert(slice, lines[j])
        end
        table.insert(chunks, table.concat(slice, "\n"))
    end
    return chunks, #lines
end

-- =========================================================================
-- 4. GERENCIADOR DE MODELOS (AUTO-FETCH GRÁTIS) & CLIENTE IA
-- =========================================================================
local ModelManager = {
    Models = {
        TokenHarbor = { "deepseek-v4.1-flash:free", "qwen3.8-27b:free" },
        OpenRouter = { "openrouter/free", "meta-llama/llama-3.2-3b-instruct:free", "deepseek/deepseek-chat:free" }
    },
    Fetching = { TokenHarbor = false, OpenRouter = false },
    OnModelsUpdated = nil
}

local function isFreeModelEntry(provider, modelObj)
    local id = tostring(modelObj.id or "")
    if id == "" then return false end

    if id:sub(-5) == ":free" or id == "openrouter/free" then
        return true
    end

    if typeof(modelObj.pricing) == "table" then
        local p = tostring(modelObj.pricing.prompt or "")
        local c = tostring(modelObj.pricing.completion or "")
        if (p == "0" or p == "0.0") and (c == "0" or c == "0.0") then
            return true
        end
    end

    return false
end

function ModelManager.FetchModels(provider, callback)
    if ModelManager.Fetching[provider] then return end
    ModelManager.Fetching[provider] = true

    task.spawn(function()
        local url = (provider == "TokenHarbor") and Config.TokenHarborModelsUrl or Config.OpenRouterModelsUrl
        local key = (provider == "TokenHarbor") and Config.TokenHarborKey or Config.OpenRouterKey

        local res, err = Compat.SafeRequest({
            Url = url,
            Method = "GET",
            Headers = {
                ["Authorization"] = "Bearer " .. key,
                ["Accept"] = "application/json"
            }
        })

        local loadedList = {}
        if res and res.StatusCode == 200 and res.Body then
            local ok, decoded = pcall(function() return HttpService:JSONDecode(res.Body) end)
            if ok and typeof(decoded) == "table" and typeof(decoded.data) == "table" then
                for _, m in ipairs(decoded.data) do
                    if typeof(m) == "table" and m.id then
                        if (not Config.OnlyFreeModels) or isFreeModelEntry(provider, m) then
                            table.insert(loadedList, m.id)
                        end
                    end
                end
                table.sort(loadedList)
            end
        end

        if #loadedList > 0 then
            ModelManager.Models[provider] = loadedList
            if Config.CurrentProvider == provider then
                local foundCurrent = false
                for _, id in ipairs(loadedList) do
                    if id == Config.CurrentModel then foundCurrent = true break end
                end
                if not foundCurrent then
                    Config.CurrentModel = loadedList[1]
                end
            end
        end

        ModelManager.Fetching[provider] = false
        if ModelManager.OnModelsUpdated then pcall(ModelManager.OnModelsUpdated, provider, #loadedList, err) end
        if callback then pcall(callback, ModelManager.Models[provider]) end
    end)
end

local AIClient = {}

function AIClient.SendRaw(messages, maxTokens, callback)
    task.spawn(function()
        local isTH = (Config.CurrentProvider == "TokenHarbor")
        local url = isTH and Config.TokenHarborUrl or Config.OpenRouterUrl
        local key = isTH and Config.TokenHarborKey or Config.OpenRouterKey

        local headers = {
            ["Content-Type"] = "application/json",
            ["Authorization"] = "Bearer " .. key
        }
        if not isTH then
            headers["HTTP-Referer"] = "https://roblox.com"
            headers["X-Title"] = "Roblox AI Studio"
        end

        local payload = {
            model = Config.CurrentModel,
            messages = messages,
            temperature = Config.Temperature
        }
        if maxTokens then payload.max_tokens = maxTokens end

        local res, reqErr = Compat.SafeRequest({
            Url = url,
            Method = "POST",
            Headers = headers,
            Body = HttpService:JSONEncode(payload)
        })

        if not res then
            callback(false, "Falha de conexão: " .. tostring(reqErr), nil)
            return
        end

        if res.StatusCode ~= 200 then
            local detail = ""
            pcall(function()
                local errJson = HttpService:JSONDecode(res.Body)
                if errJson and errJson.error and errJson.error.message then
                    detail = " — " .. tostring(errJson.error.message)
                end
            end)
            callback(false, string.format("Erro HTTP %d%s", tonumber(res.StatusCode) or 0, detail), nil)
            return
        end

        local ok, decoded = pcall(function() return HttpService:JSONDecode(res.Body) end)
        if ok and decoded and decoded.choices and decoded.choices[1] and decoded.choices[1].message then
            local choice = decoded.choices[1]
            local content = tostring(choice.message.content or "")
            local truncated = (choice.finish_reason == "length")
            callback(true, content, truncated)
        else
            callback(false, "Resposta inesperada da API.", nil)
        end
    end)
end

-- =========================================================================
-- 5. GERENCIADOR DE CHATS & PERSISTÊNCIA
-- =========================================================================
local SYSTEM_PROMPT = [[Você é o Engenheiro Sênior de Luau do Roblox AI Studio.
Você recebe dados reais e ao vivo coletados do jogo pelo sistema SPY (Nome do jogo, PlaceId, Jogador, Leaderstats, Tools, RemoteEvents, RemoteFunctions, ProximityPrompts, etc.).
Diretrizes:
1. Sempre que o usuário pedir um script, escreva código Luau completo, bem estruturado, funcional, com tratamento de erros (pcall) e sem truncar ou substituir partes importantes por comentários genéricos ("-- faça o resto aqui").
2. Use os caminhos exatos dos RemoteEvents/RemoteFunctions e objetos descobertos pelo SPY quando aplicável.
3. Coloque todo código dentro de blocos markdown ```lua ... ``` para que a interface gere automaticamente os botões de Copiar e Executar.
4. Responda em Português de forma clara e objetiva.]]

local ChatManager = {
    Chats = {},
    ActiveChatId = nil
}

function ChatManager.SaveToDisk()
    local data = {
        Config = {
            TokenHarborKey = Config.TokenHarborKey,
            OpenRouterKey = Config.OpenRouterKey,
            CurrentProvider = Config.CurrentProvider,
            CurrentModel = Config.CurrentModel,
            OnlyFreeModels = Config.OnlyFreeModels,
            LiveSpyEnabled = Config.LiveSpyEnabled,
            ChunkedDeepRead = Config.ChunkedDeepRead
        },
        ActiveChatId = ChatManager.ActiveChatId,
        Chats = ChatManager.Chats
    }
    Compat.SaveJSON(SAVE_FILE, data)
end

function ChatManager.NewChat(title)
    local id = string.format("chat_%d_%d", math.floor(os.time()), math.random(100, 999))
    local chat = {
        Id = id,
        Title = title or ("Chat " .. (#ChatManager.Chats + 1)),
        Messages = {
            { role = "system", content = SYSTEM_PROMPT }
        }
    }
    table.insert(ChatManager.Chats, 1, chat)
    ChatManager.ActiveChatId = id
    ChatManager.SaveToDisk()
    return chat
end

function ChatManager.DeleteChat(chatId)
    for i, c in ipairs(ChatManager.Chats) do
        if c.Id == chatId then
            table.remove(ChatManager.Chats, i)
            break
        end
    end
    if ChatManager.ActiveChatId == chatId then
        if #ChatManager.Chats > 0 then
            ChatManager.ActiveChatId = ChatManager.Chats[1].Id
        else
            ChatManager.NewChat("Novo Chat")
        end
    end
    ChatManager.SaveToDisk()
end

function ChatManager.GetActiveChat()
    for _, c in ipairs(ChatManager.Chats) do
        if c.Id == ChatManager.ActiveChatId then return c end
    end
    return ChatManager.Chats[1]
end

function ChatManager.LoadFromDisk()
    local saved = Compat.LoadJSON(SAVE_FILE)
    if saved and typeof(saved) == "table" then
        if typeof(saved.Config) == "table" then
            for k, v in pairs(saved.Config) do
                if Config[k] ~= nil then Config[k] = v end
            end
        end
        if typeof(saved.Chats) == "table" and #saved.Chats > 0 then
            ChatManager.Chats = saved.Chats
            ChatManager.ActiveChatId = saved.ActiveChatId or saved.Chats[1].Id
            return true
        end
    end
    return false
end

if not ChatManager.LoadFromDisk() then
    ChatManager.NewChat("Chat Principal")
end

-- =========================================================================
-- 6. UTILITÁRIOS DE UI & PARSER DE BLOCOS DE CÓDIGO
-- =========================================================================
local THEME = {
    Bg = Color3.fromRGB(15, 17, 23),
    Sidebar = Color3.fromRGB(21, 24, 33),
    Card = Color3.fromRGB(28, 32, 43),
    CardLight = Color3.fromRGB(36, 42, 56),
    UserBubble = Color3.fromRGB(35, 42, 68),
    AiBubble = Color3.fromRGB(23, 27, 36),
    CodeBg = Color3.fromRGB(11, 13, 18),
    Accent = Color3.fromRGB(16, 185, 129),
    AccentIndigo = Color3.fromRGB(99, 102, 241),
    Danger = Color3.fromRGB(220, 60, 60),
    Text = Color3.fromRGB(240, 242, 248),
    Muted = Color3.fromRGB(148, 163, 184),
    Border = Color3.fromRGB(45, 52, 70)
}

local function addCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
    return c
end

local function addStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.Border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function makeDraggable(handle, target)
    local dragging = false
    local dragStart, startPos
    trackConn(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end

local function parseMessageSegments(content)
    local segments = {}
    local inCode = false
    local codeLang = ""
    local buffer = {}

    for line in (tostring(content) .. "\n"):gmatch("([^\r\n]*)\r?\n") do
        local fence = line:match("^%s*```(.*)$")
        if fence then
            if not inCode then
                local txt = table.concat(buffer, "\n"):match("^%s*(.-)%s*$")
                if txt and txt ~= "" then
                    table.insert(segments, { type = "text", content = txt })
                end
                buffer = {}
                inCode = true
                codeLang = fence:match("^%s*(%S*)") or "luau"
                if codeLang == "" then codeLang = "luau" end
            else
                table.insert(segments, { type = "code", lang = codeLang, content = table.concat(buffer, "\n") })
                buffer = {}
                inCode = false
                codeLang = ""
            end
        else
            table.insert(buffer, line)
        end
    end

    local rem = table.concat(buffer, "\n"):match("^%s*(.-)%s*$")
    if rem and rem ~= "" then
        table.insert(segments, { type = inCode and "code" or "text", lang = codeLang, content = rem })
    end
    return segments
end

-- =========================================================================
-- 7. CONSTRUÇÃO DA INTERFACE GRÁFICA (MOBILE LANDSCAPE + SIDEBAR + TABS)
-- =========================================================================
local function BuildUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = UI_NAME
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local okCore = pcall(function() screenGui.Parent = CoreGui end)
    if not okCore or not screenGui.Parent then
        screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    -- Escala responsiva automática para Android Landscape
    local uiScale = Instance.new("UIScale", screenGui)
    local function updateScale()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local sx = (vp.X * 0.94) / 720
        local sy = (vp.Y * 0.90) / 400
        uiScale.Scale = math.clamp(math.min(sx, sy), 0.55, 1.15)
    end
    updateScale()
    if Workspace.CurrentCamera then
        trackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
    end

    -- Pílula Flutuante (Modo Minimizado)
    local miniPill = Instance.new("TextButton", screenGui)
    miniPill.Size = UDim2.new(0, 118, 0, 36)
    miniPill.Position = UDim2.new(0, 18, 0, 18)
    miniPill.BackgroundColor3 = THEME.Sidebar
    miniPill.TextColor3 = THEME.Accent
    miniPill.Font = Enum.Font.GothamBold
    miniPill.TextSize = 13
    miniPill.Text = "🤖 AI Studio"
    miniPill.Visible = false
    addCorner(miniPill, 18)
    addStroke(miniPill, THEME.Accent, 1.5)
    makeDraggable(miniPill, miniPill)

    -- Janela Principal
    local mainFrame = Instance.new("Frame", screenGui)
    mainFrame.Size = UDim2.new(0, 720, 0, 400)
    mainFrame.Position = UDim2.new(0.5, -360, 0.5, -200)
    mainFrame.BackgroundColor3 = THEME.Bg
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    addCorner(mainFrame, 12)
    addStroke(mainFrame, THEME.Border, 1.2)

    -- ---------------------------------------------------------------------
    -- SIDEBAR (ESQUERDA)
    -- ---------------------------------------------------------------------
    local sidebar = Instance.new("Frame", mainFrame)
    sidebar.Size = UDim2.new(0, 178, 1, 0)
    sidebar.BackgroundColor3 = THEME.Sidebar
    sidebar.BorderSizePixel = 0

    local sbDivider = Instance.new("Frame", sidebar)
    sbDivider.Size = UDim2.new(0, 1, 1, 0)
    sbDivider.Position = UDim2.new(1, -1, 0, 0)
    sbDivider.BackgroundColor3 = THEME.Border
    sbDivider.BorderSizePixel = 0

    local brandLbl = Instance.new("TextLabel", sidebar)
    brandLbl.Size = UDim2.new(1, -16, 0, 38)
    brandLbl.Position = UDim2.new(0, 10, 0, 4)
    brandLbl.BackgroundTransparency = 1
    brandLbl.TextColor3 = THEME.Text
    brandLbl.Font = Enum.Font.GothamBold
    brandLbl.TextSize = 13
    brandLbl.TextXAlignment = Enum.TextXAlignment.Left
    brandLbl.Text = "🤖 AI STUDIO v2"

    local newChatBtn = Instance.new("TextButton", sidebar)
    newChatBtn.Size = UDim2.new(1, -20, 0, 32)
    newChatBtn.Position = UDim2.new(0, 10, 0, 44)
    newChatBtn.BackgroundColor3 = THEME.Accent
    newChatBtn.TextColor3 = Color3.fromRGB(10, 20, 15)
    newChatBtn.Font = Enum.Font.GothamBold
    newChatBtn.TextSize = 12
    newChatBtn.Text = "+ Novo Chat"
    addCorner(newChatBtn, 7)

    local historyScroll = Instance.new("ScrollingFrame", sidebar)
    historyScroll.Size = UDim2.new(1, -12, 1, -166)
    historyScroll.Position = UDim2.new(0, 6, 0, 84)
    historyScroll.BackgroundTransparency = 1
    historyScroll.BorderSizePixel = 0
    historyScroll.ScrollBarThickness = 3
    historyScroll.ScrollBarImageColor3 = THEME.Border
    historyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    historyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)

    local historyLayout = Instance.new("UIListLayout", historyScroll)
    historyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    historyLayout.Padding = UDim.new(0, 5)

    -- Botões de Navegação no Rodapé da Sidebar
    local navHolder = Instance.new("Frame", sidebar)
    navHolder.Size = UDim2.new(1, -16, 0, 72)
    navHolder.Position = UDim2.new(0, 8, 1, -78)
    navHolder.BackgroundTransparency = 1

    local navSpyBtn = Instance.new("TextButton", navHolder)
    navSpyBtn.Size = UDim2.new(1, 0, 0, 32)
    navSpyBtn.BackgroundColor3 = THEME.Card
    navSpyBtn.TextColor3 = THEME.Text
    navSpyBtn.Font = Enum.Font.GothamSemibold
    navSpyBtn.TextSize = 11
    navSpyBtn.Text = "📡 Inspetor SPY"
    addCorner(navSpyBtn, 6)
    addStroke(navSpyBtn, THEME.Border, 1)

    local navCfgBtn = Instance.new("TextButton", navHolder)
    navCfgBtn.Size = UDim2.new(1, 0, 0, 32)
    navCfgBtn.Position = UDim2.new(0, 0, 0, 38)
    navCfgBtn.BackgroundColor3 = THEME.Card
    navCfgBtn.TextColor3 = THEME.Text
    navCfgBtn.Font = Enum.Font.GothamSemibold
    navCfgBtn.TextSize = 11
    navCfgBtn.Text = "⚙ Config & APIs"
    addCorner(navCfgBtn, 6)
    addStroke(navCfgBtn, THEME.Border, 1)

    -- ---------------------------------------------------------------------
    -- ÁREA PRINCIPAL (DIREITA)
    -- ---------------------------------------------------------------------
    local rightArea = Instance.new("Frame", mainFrame)
    rightArea.Size = UDim2.new(1, -178, 1, 0)
    rightArea.Position = UDim2.new(0, 178, 0, 0)
    rightArea.BackgroundTransparency = 1

    -- TopBar (Arrastável)
    local topBar = Instance.new("Frame", rightArea)
    topBar.Size = UDim2.new(1, 0, 0, 42)
    topBar.BackgroundColor3 = THEME.Sidebar
    topBar.BorderSizePixel = 0
    makeDraggable(topBar, mainFrame)
    makeDraggable(brandLbl, mainFrame)

    local tbDivider = Instance.new("Frame", topBar)
    tbDivider.Size = UDim2.new(1, 0, 0, 1)
    tbDivider.Position = UDim2.new(0, 0, 1, -1)
    tbDivider.BackgroundColor3 = THEME.Border
    tbDivider.BorderSizePixel = 0

    local toggleSbBtn = Instance.new("TextButton", topBar)
    toggleSbBtn.Size = UDim2.new(0, 30, 0, 28)
    toggleSbBtn.Position = UDim2.new(0, 8, 0, 7)
    toggleSbBtn.BackgroundColor3 = THEME.Card
    toggleSbBtn.TextColor3 = THEME.Text
    toggleSbBtn.Font = Enum.Font.GothamBold
    toggleSbBtn.TextSize = 13
    toggleSbBtn.Text = "☰"
    addCorner(toggleSbBtn, 6)

    local providerBtn = Instance.new("TextButton", topBar)
    providerBtn.Size = UDim2.new(0, 102, 0, 28)
    providerBtn.Position = UDim2.new(0, 44, 0, 7)
    providerBtn.BackgroundColor3 = THEME.AccentIndigo
    providerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    providerBtn.Font = Enum.Font.GothamBold
    providerBtn.TextSize = 11
    providerBtn.Text = Config.CurrentProvider
    addCorner(providerBtn, 6)

    local modelBtn = Instance.new("TextButton", topBar)
    modelBtn.Size = UDim2.new(0, 210, 0, 28)
    modelBtn.Position = UDim2.new(0, 152, 0, 7)
    modelBtn.BackgroundColor3 = THEME.Card
    modelBtn.TextColor3 = THEME.Accent
    modelBtn.Font = Enum.Font.Code
    modelBtn.TextSize = 10
    modelBtn.TextTruncate = Enum.TextTruncate.AtEnd
    modelBtn.Text = " " .. Config.CurrentModel .. " ▾"
    addCorner(modelBtn, 6)
    addStroke(modelBtn, THEME.Border, 1)

    local spyBadge = Instance.new("TextButton", topBar)
    spyBadge.Size = UDim2.new(0, 76, 0, 28)
    spyBadge.Position = UDim2.new(1, -152, 0, 7)
    spyBadge.BackgroundColor3 = Color3.fromRGB(20, 45, 36)
    spyBadge.TextColor3 = THEME.Accent
    spyBadge.Font = Enum.Font.GothamBold
    spyBadge.TextSize = 10
    spyBadge.Text = "● SPY: 0"
    addCorner(spyBadge, 6)

    local minBtn = Instance.new("TextButton", topBar)
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(1, -68, 0, 7)
    minBtn.BackgroundColor3 = THEME.Card
    minBtn.TextColor3 = THEME.Text
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 13
    minBtn.Text = "—"
    addCorner(minBtn, 6)

    local closeBtn = Instance.new("TextButton", topBar)
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -34, 0, 7)
    closeBtn.BackgroundColor3 = Color3.fromRGB(90, 30, 35)
    closeBtn.TextColor3 = Color3.fromRGB(255, 210, 210)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.Text = "✕"
    addCorner(closeBtn, 6)

    -- Container das Views
    local viewHolder = Instance.new("Frame", rightArea)
    viewHolder.Size = UDim2.new(1, 0, 1, -42)
    viewHolder.Position = UDim2.new(0, 0, 0, 42)
    viewHolder.BackgroundTransparency = 1

    -- =====================================================================
    -- VIEW 1: CHAT PRINCIPAL
    -- =====================================================================
    local chatView = Instance.new("Frame", viewHolder)
    chatView.Size = UDim2.new(1, 0, 1, 0)
    chatView.BackgroundTransparency = 1

    local msgScroll = Instance.new("ScrollingFrame", chatView)
    msgScroll.Size = UDim2.new(1, -16, 1, -82)
    msgScroll.Position = UDim2.new(0, 8, 0, 6)
    msgScroll.BackgroundTransparency = 1
    msgScroll.BorderSizePixel = 0
    msgScroll.ScrollBarThickness = 4
    msgScroll.ScrollBarImageColor3 = THEME.Border
    msgScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    msgScroll.CanvasSize = UDim2.new(0, 0, 0, 0)

    local msgLayout = Instance.new("UIListLayout", msgScroll)
    msgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    msgLayout.Padding = UDim.new(0, 8)

    local statusLbl = Instance.new("TextLabel", chatView)
    statusLbl.Size = UDim2.new(1, -20, 0, 18)
    statusLbl.Position = UDim2.new(0, 10, 1, -72)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = THEME.Muted
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Text = "Pronto • Jogo: " .. Spy.GameName

    local inputBar = Instance.new("Frame", chatView)
    inputBar.Size = UDim2.new(1, -16, 0, 44)
    inputBar.Position = UDim2.new(0, 8, 1, -52)
    inputBar.BackgroundColor3 = THEME.Card
    addCorner(inputBar, 8)
    addStroke(inputBar, THEME.Border, 1)

    local deepToggleBtn = Instance.new("TextButton", inputBar)
    deepToggleBtn.Size = UDim2.new(0, 66, 0, 30)
    deepToggleBtn.Position = UDim2.new(0, 6, 0, 7)
    deepToggleBtn.BackgroundColor3 = Config.ChunkedDeepRead and Color3.fromRGB(22, 60, 48) or THEME.CardLight
    deepToggleBtn.TextColor3 = Config.ChunkedDeepRead and THEME.Accent or THEME.Muted
    deepToggleBtn.Font = Enum.Font.GothamBold
    deepToggleBtn.TextSize = 10
    deepToggleBtn.Text = "🔬 Blocos"
    addCorner(deepToggleBtn, 6)

    local promptBox = Instance.new("TextBox", inputBar)
    promptBox.Size = UDim2.new(1, -124, 1, -8)
    promptBox.Position = UDim2.new(0, 78, 0, 4)
    promptBox.BackgroundTransparency = 1
    promptBox.TextColor3 = THEME.Text
    promptBox.PlaceholderColor3 = THEME.Muted
    promptBox.PlaceholderText = "Peça qualquer script ou pergunte sobre o jogo..."
    promptBox.Text = ""
    promptBox.TextSize = 12
    promptBox.Font = Enum.Font.Gotham
    promptBox.TextXAlignment = Enum.TextXAlignment.Left
    promptBox.ClearTextOnFocus = false

    local sendBtn = Instance.new("TextButton", inputBar)
    sendBtn.Size = UDim2.new(0, 36, 0, 32)
    sendBtn.Position = UDim2.new(1, -42, 0, 6)
    sendBtn.BackgroundColor3 = THEME.Accent
    sendBtn.TextColor3 = Color3.fromRGB(10, 20, 15)
    sendBtn.Font = Enum.Font.GothamBold
    sendBtn.TextSize = 15
    sendBtn.Text = "➤"
    addCorner(sendBtn, 6)

    -- =====================================================================
    -- VIEW 2: INSPETOR SPY
    -- =====================================================================
    local spyView = Instance.new("Frame", viewHolder)
    spyView.Size = UDim2.new(1, 0, 1, 0)
    spyView.BackgroundTransparency = 1
    spyView.Visible = false

    local spyHeader = Instance.new("Frame", spyView)
    spyHeader.Size = UDim2.new(1, -16, 0, 36)
    spyHeader.Position = UDim2.new(0, 8, 0, 6)
    spyHeader.BackgroundTransparency = 1

    local spySearchBox = Instance.new("TextBox", spyHeader)
    spySearchBox.Size = UDim2.new(1, -210, 0, 32)
    spySearchBox.Position = UDim2.new(0, 0, 0, 2)
    spySearchBox.BackgroundColor3 = THEME.Card
    spySearchBox.TextColor3 = THEME.Text
    spySearchBox.PlaceholderColor3 = THEME.Muted
    spySearchBox.PlaceholderText = "🔍 Filtrar RemoteEvent, Prompt, Caminho..."
    spySearchBox.Text = ""
    spySearchBox.TextSize = 11
    spySearchBox.Font = Enum.Font.Gotham
    spySearchBox.ClearTextOnFocus = false
    addCorner(spySearchBox, 6)
    addStroke(spySearchBox, THEME.Border, 1)

    local rescanBtn = Instance.new("TextButton", spyHeader)
    rescanBtn.Size = UDim2.new(0, 96, 0, 32)
    rescanBtn.Position = UDim2.new(1, -202, 0, 2)
    rescanBtn.BackgroundColor3 = THEME.AccentIndigo
    rescanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    rescanBtn.Font = Enum.Font.GothamBold
    rescanBtn.TextSize = 11
    rescanBtn.Text = "↻ Re-escanear"
    addCorner(rescanBtn, 6)

    local liveBtn = Instance.new("TextButton", spyHeader)
    liveBtn.Size = UDim2.new(0, 100, 0, 32)
    liveBtn.Position = UDim2.new(1, -100, 0, 2)
    liveBtn.BackgroundColor3 = Config.LiveSpyEnabled and THEME.Accent or THEME.Card
    liveBtn.TextColor3 = Config.LiveSpyEnabled and Color3.fromRGB(10, 20, 15) or THEME.Text
    liveBtn.Font = Enum.Font.GothamBold
    liveBtn.TextSize = 11
    liveBtn.Text = Config.LiveSpyEnabled and "● Ao Vivo: ON" or "○ Ao Vivo: OFF"
    addCorner(liveBtn, 6)

    local spyListScroll = Instance.new("ScrollingFrame", spyView)
    spyListScroll.Size = UDim2.new(1, -16, 1, -54)
    spyListScroll.Position = UDim2.new(0, 8, 0, 48)
    spyListScroll.BackgroundColor3 = THEME.CodeBg
    spyListScroll.BorderSizePixel = 0
    spyListScroll.ScrollBarThickness = 4
    spyListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    spyListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    addCorner(spyListScroll, 8)
    addStroke(spyListScroll, THEME.Border, 1)

    local spyListLayout = Instance.new("UIListLayout", spyListScroll)
    spyListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    spyListLayout.Padding = UDim.new(0, 4)

    -- =====================================================================
    -- VIEW 3: CONFIGURAÇÕES & APIS
    -- =====================================================================
    local cfgView = Instance.new("ScrollingFrame", viewHolder)
    cfgView.Size = UDim2.new(1, -16, 1, -12)
    cfgView.Position = UDim2.new(0, 8, 0, 6)
    cfgView.BackgroundTransparency = 1
    cfgView.BorderSizePixel = 0
    cfgView.ScrollBarThickness = 4
    cfgView.AutomaticCanvasSize = Enum.AutomaticSize.Y
    cfgView.CanvasSize = UDim2.new(0, 0, 0, 0)
    cfgView.Visible = false

    local cfgLayout = Instance.new("UIListLayout", cfgView)
    cfgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cfgLayout.Padding = UDim.new(0, 8)

    local function createConfigField(labelTxt, initialVal)
        local boxHolder = Instance.new("Frame", cfgView)
        boxHolder.Size = UDim2.new(1, -8, 0, 52)
        boxHolder.BackgroundColor3 = THEME.Card
        addCorner(boxHolder, 8)

        local lbl = Instance.new("TextLabel", boxHolder)
        lbl.Size = UDim2.new(1, -16, 0, 18)
        lbl.Position = UDim2.new(0, 10, 0, 4)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = THEME.Muted
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = labelTxt

        local tb = Instance.new("TextBox", boxHolder)
        tb.Size = UDim2.new(1, -20, 0, 24)
        tb.Position = UDim2.new(0, 10, 0, 22)
        tb.BackgroundColor3 = THEME.CodeBg
        tb.TextColor3 = THEME.Text
        tb.Font = Enum.Font.Code
        tb.TextSize = 10
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.TextTruncate = Enum.TextTruncate.AtEnd
        tb.ClearTextOnFocus = false
        tb.Text = initialVal
        addCorner(tb, 5)
        return tb
    end

    local thKeyBox = createConfigField("TokenHarbor API Key", Config.TokenHarborKey)
    local orKeyBox = createConfigField("OpenRouter API Key", Config.OpenRouterKey)

    local cfgActions = Instance.new("Frame", cfgView)
    cfgActions.Size = UDim2.new(1, -8, 0, 36)
    cfgActions.BackgroundTransparency = 1

    local freeFilterBtn = Instance.new("TextButton", cfgActions)
    freeFilterBtn.Size = UDim2.new(0, 190, 0, 32)
    freeFilterBtn.BackgroundColor3 = Config.OnlyFreeModels and THEME.AccentIndigo or THEME.Card
    freeFilterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    freeFilterBtn.Font = Enum.Font.GothamBold
    freeFilterBtn.TextSize = 11
    freeFilterBtn.Text = Config.OnlyFreeModels and "✓ Só Modelos Grátis" or "Todos os Modelos"
    addCorner(freeFilterBtn, 6)

    local saveCfgBtn = Instance.new("TextButton", cfgActions)
    saveCfgBtn.Size = UDim2.new(0, 160, 0, 32)
    saveCfgBtn.Position = UDim2.new(0, 198, 0, 0)
    saveCfgBtn.BackgroundColor3 = THEME.Accent
    saveCfgBtn.TextColor3 = Color3.fromRGB(10, 20, 15)
    saveCfgBtn.Font = Enum.Font.GothamBold
    saveCfgBtn.TextSize = 11
    saveCfgBtn.Text = "💾 Salvar & Atualizar"
    addCorner(saveCfgBtn, 6)

    -- =====================================================================
    -- DROPDOWN FLUTUANTE DE MODELOS
    -- =====================================================================
    local modelDropdown = Instance.new("Frame", mainFrame)
    modelDropdown.Size = UDim2.new(0, 290, 0, 240)
    modelDropdown.Position = UDim2.new(0, 320, 0, 46)
    modelDropdown.BackgroundColor3 = THEME.Sidebar
    modelDropdown.Visible = false
    modelDropdown.ZIndex = 20
    addCorner(modelDropdown, 8)
    addStroke(modelDropdown, THEME.Accent, 1.2)

    local mdHeader = Instance.new("Frame", modelDropdown)
    mdHeader.Size = UDim2.new(1, 0, 0, 34)
    mdHeader.BackgroundTransparency = 1
    mdHeader.ZIndex = 21

    local mdSearch = Instance.new("TextBox", mdHeader)
    mdSearch.Size = UDim2.new(1, -44, 0, 26)
    mdSearch.Position = UDim2.new(0, 6, 0, 4)
    mdSearch.BackgroundColor3 = THEME.CodeBg
    mdSearch.TextColor3 = THEME.Text
    mdSearch.PlaceholderColor3 = THEME.Muted
    mdSearch.PlaceholderText = "Buscar modelo..."
    mdSearch.Text = ""
    mdSearch.TextSize = 11
    mdSearch.Font = Enum.Font.Gotham
    mdSearch.ZIndex = 21
    addCorner(mdSearch, 5)

    local mdRefresh = Instance.new("TextButton", mdHeader)
    mdRefresh.Size = UDim2.new(0, 30, 0, 26)
    mdRefresh.Position = UDim2.new(1, -34, 0, 4)
    mdRefresh.BackgroundColor3 = THEME.CardLight
    mdRefresh.TextColor3 = THEME.Accent
    mdRefresh.Font = Enum.Font.GothamBold
    mdRefresh.TextSize = 13
    mdRefresh.Text = "↻"
    mdRefresh.ZIndex = 21
    addCorner(mdRefresh, 5)

    local mdScroll = Instance.new("ScrollingFrame", modelDropdown)
    mdScroll.Size = UDim2.new(1, -10, 1, -40)
    mdScroll.Position = UDim2.new(0, 5, 0, 36)
    mdScroll.BackgroundTransparency = 1
    mdScroll.BorderSizePixel = 0
    mdScroll.ScrollBarThickness = 4
    mdScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    mdScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    mdScroll.ZIndex = 21

    local mdLayout = Instance.new("UIListLayout", mdScroll)
    mdLayout.SortOrder = Enum.SortOrder.LayoutOrder
    mdLayout.Padding = UDim.new(0, 3)

    -- =====================================================================
    -- FUNÇÕES DE RENDERIZAÇÃO E INTERAÇÃO
    -- =====================================================================
    local function switchView(target)
        chatView.Visible = (target == "chat")
        spyView.Visible = (target == "spy")
        cfgView.Visible = (target == "cfg")
        modelDropdown.Visible = false
    end

    local function refreshModelDropdown()
        for _, c in ipairs(mdScroll:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end
        local list = ModelManager.Models[Config.CurrentProvider] or {}
        local filter = mdSearch.Text:lower()
        for _, modelId in ipairs(list) do
            if filter == "" or modelId:lower():find(filter, 1, true) then
                local item = Instance.new("TextButton", mdScroll)
                item.Size = UDim2.new(1, -4, 0, 26)
                item.BackgroundColor3 = (modelId == Config.CurrentModel) and Color3.fromRGB(22, 60, 48) or THEME.Card
                item.TextColor3 = (modelId == Config.CurrentModel) and THEME.Accent or THEME.Text
                item.Font = Enum.Font.Code
                item.TextSize = 10
                item.TextXAlignment = Enum.TextXAlignment.Left
                item.TextTruncate = Enum.TextTruncate.AtEnd
                item.Text = "  " .. modelId
                item.ZIndex = 22
                addCorner(item, 4)

                item.MouseButton1Click:Connect(function()
                    Config.CurrentModel = modelId
                    modelBtn.Text = " " .. modelId .. " ▾"
                    modelDropdown.Visible = false
                    ChatManager.SaveToDisk()
                    refreshModelDropdown()
                end)
            end
        end
    end

    local function renderSpyList()
        spyBadge.Text = "● SPY: " .. tostring(#Spy.Entries)
        if not spyView.Visible then return end

        for _, c in ipairs(spyListScroll:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end

        local query = spySearchBox.Text:lower()
        local shown = 0
        for _, entry in ipairs(Spy.Entries) do
            if query == "" or entry.path:lower():find(query, 1, true) or entry.kind:lower():find(query, 1, true) then
                shown += 1
                if shown > 120 then break end -- mantém FPS alto no Android

                local row = Instance.new("TextButton", spyListScroll)
                row.Size = UDim2.new(1, -8, 0, 26)
                row.BackgroundColor3 = THEME.Card
                row.TextColor3 = entry.live and THEME.Accent or THEME.Text
                row.Font = Enum.Font.Code
                row.TextSize = 10
                row.TextXAlignment = Enum.TextXAlignment.Left
                row.TextTruncate = Enum.TextTruncate.AtEnd
                row.Text = string.format(" [%s] %s", entry.kind, entry.path)
                addCorner(row, 4)

                row.MouseButton1Click:Connect(function()
                    local copied = Compat.Copy(entry.path)
                    row.Text = copied and (" ✓ Copiado: " .. entry.path) or (" " .. entry.path)
                end)
            end
        end
    end

    local renderMessages
    local refreshHistoryUI
    local isBusy = false

    local function executeCodeSnippet(code, feedbackBtn)
        if not Compat.LoadstringFn then
            feedbackBtn.Text = "Sem loadstring"
            return
        end
        feedbackBtn.Text = "Executando..."
        task.spawn(function()
            local fn, compileErr = Compat.LoadstringFn(code)
            if not fn then
                feedbackBtn.Text = "Erro Sintaxe"
                statusLbl.Text = "Erro de sintaxe: " .. tostring(compileErr)
                task.wait(2)
                feedbackBtn.Text = "▶ Executar"
                return
            end
            local ok, runErr = pcall(fn)
            if ok then
                feedbackBtn.Text = "✓ Rodou!"
                statusLbl.Text = "Script executado com sucesso."
            else
                feedbackBtn.Text = "Erro Runtime"
                statusLbl.Text = "Erro ao executar: " .. tostring(runErr)
            end
            task.wait(2)
            feedbackBtn.Text = "▶ Executar"
        end)
    end

    local function continueLastResponse()
        if isBusy then return end
        local chat = ChatManager.GetActiveChat()
        if not chat then return end
        isBusy = true
        statusLbl.Text = "⏳ Continuando código (" .. Config.CurrentModel .. ")..."

        local apiMsgs = {}
        for _, m in ipairs(chat.Messages) do
            table.insert(apiMsgs, { role = m.role, content = m.content })
        end
        table.insert(apiMsgs, { role = "user", content = "Continue exatamente de onde parou, sem repetir o código já enviado." })

        AIClient.SendRaw(apiMsgs, 4096, function(ok, reply, truncated)
            isBusy = false
            if ok then
                local lastMsg = chat.Messages[#chat.Messages]
                if lastMsg and lastMsg.role == "assistant" then
                    lastMsg.content = lastMsg.content .. "\n" .. reply
                    lastMsg.truncated = truncated
                else
                    table.insert(chat.Messages, { role = "assistant", content = reply, truncated = truncated })
                end
                statusLbl.Text = "Pronto • Continuação concluída"
                ChatManager.SaveToDisk()
                renderMessages()
            else
                statusLbl.Text = "❌ " .. tostring(reply)
            end
        end)
    end

    renderMessages = function()
        for _, c in ipairs(msgScroll:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end

        local chat = ChatManager.GetActiveChat()
        if not chat then return end

        for idx, msg in ipairs(chat.Messages) do
            if msg.role ~= "system" then
                local isUser = (msg.role == "user")
                local bubble = Instance.new("Frame", msgScroll)
                bubble.Size = UDim2.new(1, -8, 0, 0)
                bubble.AutomaticSize = Enum.AutomaticSize.Y
                bubble.BackgroundColor3 = isUser and THEME.UserBubble or THEME.AiBubble
                addCorner(bubble, 8)
                addStroke(bubble, isUser and THEME.AccentIndigo or THEME.Border, 1)

                local bPad = Instance.new("UIPadding", bubble)
                bPad.PaddingTop = UDim.new(0, 8)
                bPad.PaddingBottom = UDim.new(0, 8)
                bPad.PaddingLeft = UDim.new(0, 10)
                bPad.PaddingRight = UDim.new(0, 10)

                local bLayout = Instance.new("UIListLayout", bubble)
                bLayout.SortOrder = Enum.SortOrder.LayoutOrder
                bLayout.Padding = UDim.new(0, 6)

                local roleHdr = Instance.new("TextLabel", bubble)
                roleHdr.Size = UDim2.new(1, 0, 0, 16)
                roleHdr.BackgroundTransparency = 1
                roleHdr.TextColor3 = isUser and Color3.fromRGB(165, 180, 252) or THEME.Accent
                roleHdr.Font = Enum.Font.GothamBold
                roleHdr.TextSize = 11
                roleHdr.TextXAlignment = Enum.TextXAlignment.Left
                roleHdr.Text = isUser and "👤 Você" or ("🤖 " .. (msg.model or Config.CurrentModel))

                local segments = isUser and { { type = "text", content = msg.content } } or parseMessageSegments(msg.content)

                for _, seg in ipairs(segments) do
                    if seg.type == "text" then
                        local txt = Instance.new("TextLabel", bubble)
                        txt.Size = UDim2.new(1, 0, 0, 0)
                        txt.AutomaticSize = Enum.AutomaticSize.Y
                        txt.BackgroundTransparency = 1
                        txt.TextColor3 = THEME.Text
                        txt.Font = Enum.Font.Gotham
                        txt.TextSize = 12
                        txt.TextWrapped = true
                        txt.TextXAlignment = Enum.TextXAlignment.Left
                        txt.TextYAlignment = Enum.TextYAlignment.Top
                        txt.Text = seg.content
                    else
                        -- Card de Código Estilizado
                        local codeCard = Instance.new("Frame", bubble)
                        codeCard.Size = UDim2.new(1, 0, 0, 0)
                        codeCard.AutomaticSize = Enum.AutomaticSize.Y
                        codeCard.BackgroundColor3 = THEME.CodeBg
                        addCorner(codeCard, 6)
                        addStroke(codeCard, THEME.Border, 1)

                        local ccLayout = Instance.new("UIListLayout", codeCard)
                        ccLayout.SortOrder = Enum.SortOrder.LayoutOrder

                        local ccBar = Instance.new("Frame", codeCard)
                        ccBar.Size = UDim2.new(1, 0, 0, 28)
                        ccBar.BackgroundColor3 = THEME.Sidebar
                        addCorner(ccBar, 6)

                        local langLbl = Instance.new("TextLabel", ccBar)
                        langLbl.Size = UDim2.new(0, 100, 1, 0)
                        langLbl.Position = UDim2.new(0, 8, 0, 0)
                        langLbl.BackgroundTransparency = 1
                        langLbl.TextColor3 = THEME.Muted
                        langLbl.Font = Enum.Font.Code
                        langLbl.TextSize = 10
                        langLbl.TextXAlignment = Enum.TextXAlignment.Left
                        langLbl.Text = seg.lang or "luau"

                        local copyBtn = Instance.new("TextButton", ccBar)
                        copyBtn.Size = UDim2.new(0, 74, 0, 20)
                        copyBtn.Position = UDim2.new(1, -162, 0, 4)
                        copyBtn.BackgroundColor3 = THEME.CardLight
                        copyBtn.TextColor3 = THEME.Text
                        copyBtn.Font = Enum.Font.GothamBold
                        copyBtn.TextSize = 10
                        copyBtn.Text = "📋 Copiar"
                        addCorner(copyBtn, 4)

                        local runBtn = Instance.new("TextButton", ccBar)
                        runBtn.Size = UDim2.new(0, 80, 0, 20)
                        runBtn.Position = UDim2.new(1, -84, 0, 4)
                        runBtn.BackgroundColor3 = THEME.Accent
                        runBtn.TextColor3 = Color3.fromRGB(10, 20, 15)
                        runBtn.Font = Enum.Font.GothamBold
                        runBtn.TextSize = 10
                        runBtn.Text = "▶ Executar"
                        addCorner(runBtn, 4)

                        local codeLbl = Instance.new("TextLabel", codeCard)
                        codeLbl.Size = UDim2.new(1, 0, 0, 0)
                        codeLbl.AutomaticSize = Enum.AutomaticSize.Y
                        codeLbl.BackgroundTransparency = 1
                        codeLbl.TextColor3 = Color3.fromRGB(180, 240, 205)
                        codeLbl.Font = Enum.Font.Code
                        codeLbl.TextSize = 11
                        codeLbl.TextWrapped = true
                        codeLbl.TextXAlignment = Enum.TextXAlignment.Left
                        codeLbl.TextYAlignment = Enum.TextYAlignment.Top
                        codeLbl.Text = seg.content

                        local cPad = Instance.new("UIPadding", codeLbl)
                        cPad.PaddingTop = UDim.new(0, 6)
                        cPad.PaddingBottom = UDim.new(0, 8)
                        cPad.PaddingLeft = UDim.new(0, 8)
                        cPad.PaddingRight = UDim.new(0, 8)

                        copyBtn.MouseButton1Click:Connect(function()
                            if Compat.Copy(seg.content) then
                                copyBtn.Text = "✓ Copiado!"
                                task.wait(1.5)
                                copyBtn.Text = "📋 Copiar"
                            else
                                copyBtn.Text = "Indisponível"
                            end
                        end)

                        runBtn.MouseButton1Click:Connect(function()
                            executeCodeSnippet(seg.content, runBtn)
                        end)
                    end
                end

                -- Botão Continuar se a resposta foi cortada
                if msg.truncated and idx == #chat.Messages then
                    local contBtn = Instance.new("TextButton", bubble)
                    contBtn.Size = UDim2.new(0, 150, 0, 26)
                    contBtn.BackgroundColor3 = THEME.AccentIndigo
                    contBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    contBtn.Font = Enum.Font.GothamBold
                    contBtn.TextSize = 11
                    contBtn.Text = "⚡ Continuar Script"
                    addCorner(contBtn, 5)
                    contBtn.MouseButton1Click:Connect(continueLastResponse)
                end
            end
        end

        task.defer(function()
            task.wait(0.05)
            msgScroll.CanvasPosition = Vector2.new(0, msgScroll.AbsoluteCanvasSize.Y)
        end)
    end

    refreshHistoryUI = function()
        for _, c in ipairs(historyScroll:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end

        for _, chat in ipairs(ChatManager.Chats) do
            local isSel = (chat.Id == ChatManager.ActiveChatId)
            local row = Instance.new("Frame", historyScroll)
            row.Size = UDim2.new(1, 0, 0, 32)
            row.BackgroundColor3 = isSel and THEME.CardLight or THEME.Card
            addCorner(row, 6)
            if isSel then addStroke(row, THEME.Accent, 1) end

            local selBtn = Instance.new("TextButton", row)
            selBtn.Size = UDim2.new(1, -28, 1, 0)
            selBtn.BackgroundTransparency = 1
            selBtn.TextColor3 = isSel and THEME.Text or THEME.Muted
            selBtn.Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham
            selBtn.TextSize = 11
            selBtn.TextXAlignment = Enum.TextXAlignment.Left
            selBtn.TextTruncate = Enum.TextTruncate.AtEnd
            selBtn.Text = "  " .. chat.Title

            local delBtn = Instance.new("TextButton", row)
            delBtn.Size = UDim2.new(0, 22, 0, 22)
            delBtn.Position = UDim2.new(1, -26, 0, 5)
            delBtn.BackgroundColor3 = Color3.fromRGB(95, 32, 36)
            delBtn.TextColor3 = Color3.fromRGB(255, 210, 210)
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 10
            delBtn.Text = "✕"
            addCorner(delBtn, 4)

            selBtn.MouseButton1Click:Connect(function()
                ChatManager.ActiveChatId = chat.Id
                switchView("chat")
                refreshHistoryUI()
                renderMessages()
            end)

            delBtn.MouseButton1Click:Connect(function()
                ChatManager.DeleteChat(chat.Id)
                refreshHistoryUI()
                renderMessages()
            end)
        end
    end

    -- =====================================================================
    -- ENVIO INTELIGENTE + LEITURA POR BLOCOS (LINHA A LINHA)
    -- =====================================================================
    local function handleSend()
        if isBusy then return end
        local text = promptBox.Text:match("^%s*(.-)%s*$")
        if not text or text == "" then return end

        local chat = ChatManager.GetActiveChat()
        if not chat then return end

        promptBox.Text = ""
        isBusy = true

        -- Atualiza título do chat automaticamente na primeira mensagem
        if #chat.Messages <= 1 then
            chat.Title = (#text > 20) and (text:sub(1, 20) .. "...") or text
            refreshHistoryUI()
        end

        table.insert(chat.Messages, { role = "user", content = text })
        renderMessages()

        task.spawn(function()
            local snapshot = Spy.GetPlayerSnapshot()
            local chunks, totalLines = Spy.GetChunks(80)
            local compiledSpyContext = ""

            if #chunks == 0 then
                compiledSpyContext = snapshot .. "\n(Nenhum RemoteEvent/Objeto especial detectado ainda.)"
            elseif #chunks == 1 or not Config.ChunkedDeepRead then
                compiledSpyContext = snapshot .. "\n\nObjetos/Remotes do SPY (" .. totalLines .. " linhas):\n" .. chunks[1]
            else
                -- Leitura linha a linha em múltiplos blocos (até 4 blocos para otimizar velocidade/rate limit)
                local maxChunks = math.min(#chunks, 4)
                local summaries = {}
                for i = 1, maxChunks do
                    statusLbl.Text = string.format("📖 Lendo bloco %d/%d do SPY (%d linhas)...", i, maxChunks, totalLines)
                    local done, okRes, partSummary = false, false, ""
                    AIClient.SendRaw({
                        {
                            role = "system",
                            content = "Você é um analisador técnico de Luau. Extraia em tópicos curtos apenas os RemoteEvents, RemoteFunctions e caminhos deste bloco que sejam úteis para o pedido do usuário. Se nada for relevante, diga 'Sem itens relevantes neste bloco'."
                        },
                        {
                            role = "user",
                            content = string.format("Pedido do usuário: %s\n\nBloco %d/%d:\n%s", text, i, maxChunks, chunks[i])
                        }
                    }, 600, function(ok, reply)
                        okRes = ok
                        partSummary = reply
                        done = true
                    end)
                    while not done do task.wait(0.1) end
                    if okRes then
                        table.insert(summaries, string.format("[Bloco %d/%d]:\n%s", i, maxChunks, partSummary))
                    end
                    task.wait(0.35)
                end
                compiledSpyContext = snapshot .. "\n\nAnálise linha-a-linha dos " .. totalLines .. " itens do SPY:\n" .. table.concat(summaries, "\n\n")
            end

            statusLbl.Text = string.format("⏳ Gerando resposta (%s • %s)...", Config.CurrentProvider, Config.CurrentModel)

            local apiMsgs = {}
            for i, m in ipairs(chat.Messages) do
                if i == #chat.Messages then
                    table.insert(apiMsgs, {
                        role = "user",
                        content = compiledSpyContext .. "\n\n=== PEDIDO DO USUÁRIO ===\n" .. m.content
                    })
                else
                    table.insert(apiMsgs, { role = m.role, content = m.content })
                end
            end

            AIClient.SendRaw(apiMsgs, 4096, function(ok, reply, truncated)
                isBusy = false
                if ok then
                    table.insert(chat.Messages, {
                        role = "assistant",
                        content = reply,
                        model = Config.CurrentModel,
                        truncated = truncated
                    })
                    statusLbl.Text = "Pronto • " .. Config.CurrentProvider .. " (" .. Config.CurrentModel .. ")"
                    ChatManager.SaveToDisk()
                    renderMessages()
                else
                    table.insert(chat.Messages, {
                        role = "assistant",
                        content = "❌ **Falha na API:** " .. tostring(reply),
                        model = Config.CurrentModel
                    })
                    statusLbl.Text = "Erro na requisição"
                    renderMessages()
                end
            end)
        end)
    end

    -- =====================================================================
    -- EVENTOS DA INTERFACE
    -- =====================================================================
    sendBtn.MouseButton1Click:Connect(handleSend)
    promptBox.FocusLost:Connect(function(enter)
        if enter then handleSend() end
    end)

    newChatBtn.MouseButton1Click:Connect(function()
        ChatManager.NewChat("Chat " .. (#ChatManager.Chats + 1))
        switchView("chat")
        refreshHistoryUI()
        renderMessages()
    end)

    local sidebarOpen = true
    toggleSbBtn.MouseButton1Click:Connect(function()
        sidebarOpen = not sidebarOpen
        sidebar.Visible = sidebarOpen
        if sidebarOpen then
            rightArea.Size = UDim2.new(1, -178, 1, 0)
            rightArea.Position = UDim2.new(0, 178, 0, 0)
        else
            rightArea.Size = UDim2.new(1, 0, 1, 0)
            rightArea.Position = UDim2.new(0, 0, 0, 0)
        end
    end)

    providerBtn.MouseButton1Click:Connect(function()
        Config.CurrentProvider = (Config.CurrentProvider == "TokenHarbor") and "OpenRouter" or "TokenHarbor"
        providerBtn.Text = Config.CurrentProvider
        local list = ModelManager.Models[Config.CurrentProvider]
        Config.CurrentModel = (list and list[1]) or Config.CurrentModel
        modelBtn.Text = " " .. Config.CurrentModel .. " ▾"
        ChatManager.SaveToDisk()
        refreshModelDropdown()
    end)

    modelBtn.MouseButton1Click:Connect(function()
        modelDropdown.Visible = not modelDropdown.Visible
        if modelDropdown.Visible then refreshModelDropdown() end
    end)

    mdSearch:GetPropertyChangedSignal("Text"):Connect(refreshModelDropdown)
    mdRefresh.MouseButton1Click:Connect(function()
        mdRefresh.Text = "..."
        ModelManager.FetchModels(Config.CurrentProvider, function()
            mdRefresh.Text = "↻"
            modelBtn.Text = " " .. Config.CurrentModel .. " ▾"
            refreshModelDropdown()
        end)
    end)

    deepToggleBtn.MouseButton1Click:Connect(function()
        Config.ChunkedDeepRead = not Config.ChunkedDeepRead
        deepToggleBtn.BackgroundColor3 = Config.ChunkedDeepRead and Color3.fromRGB(22, 60, 48) or THEME.CardLight
        deepToggleBtn.TextColor3 = Config.ChunkedDeepRead and THEME.Accent or THEME.Muted
        ChatManager.SaveToDisk()
    end)

    navSpyBtn.MouseButton1Click:Connect(function()
        switchView(spyView.Visible and "chat" or "spy")
        renderSpyList()
    end)
    spyBadge.MouseButton1Click:Connect(function()
        switchView("spy")
        renderSpyList()
    end)

    navCfgBtn.MouseButton1Click:Connect(function()
        switchView(cfgView.Visible and "chat" or "cfg")
    end)

    spySearchBox:GetPropertyChangedSignal("Text"):Connect(renderSpyList)
    rescanBtn.MouseButton1Click:Connect(function()
        Spy.FullScan()
        renderSpyList()
    end)
    liveBtn.MouseButton1Click:Connect(function()
        Config.LiveSpyEnabled = not Config.LiveSpyEnabled
        liveBtn.BackgroundColor3 = Config.LiveSpyEnabled and THEME.Accent or THEME.Card
        liveBtn.TextColor3 = Config.LiveSpyEnabled and Color3.fromRGB(10, 20, 15) or THEME.Text
        liveBtn.Text = Config.LiveSpyEnabled and "● Ao Vivo: ON" or "○ Ao Vivo: OFF"
        ChatManager.SaveToDisk()
    end)

    freeFilterBtn.MouseButton1Click:Connect(function()
        Config.OnlyFreeModels = not Config.OnlyFreeModels
        freeFilterBtn.BackgroundColor3 = Config.OnlyFreeModels and THEME.AccentIndigo or THEME.Card
        freeFilterBtn.Text = Config.OnlyFreeModels and "✓ Só Modelos Grátis" or "Todos os Modelos"
    end)

    saveCfgBtn.MouseButton1Click:Connect(function()
        local th = thKeyBox.Text:match("^%s*(.-)%s*$")
        local orK = orKeyBox.Text:match("^%s*(.-)%s*$")
        if th ~= "" then Config.TokenHarborKey = th end
        if orK ~= "" then Config.OpenRouterKey = orK end
        ChatManager.SaveToDisk()
        saveCfgBtn.Text = "✓ Salvo!"
        ModelManager.FetchModels("TokenHarbor")
        ModelManager.FetchModels("OpenRouter")
        task.wait(1.2)
        saveCfgBtn.Text = "💾 Salvar & Atualizar"
    end)

    minBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        miniPill.Visible = true
    end)

    miniPill.MouseButton1Click:Connect(function()
        miniPill.Visible = false
        mainFrame.Visible = true
    end)

    closeBtn.MouseButton1Click:Connect(function()
        Compat.Cleanup()
        screenGui:Destroy()
    end)

    -- Hooks iniciais do SPY e Modelos
    Spy.OnUpdate = renderSpyList
    ModelManager.OnModelsUpdated = function(provider, count)
        if provider == Config.CurrentProvider then
            modelBtn.Text = " " .. Config.CurrentModel .. " ▾"
            if modelDropdown.Visible then refreshModelDropdown() end
            statusLbl.Text = string.format("Pronto • %d modelos carregados (%s)", count, provider)
        end
    end

    Spy.FullScan()
    Spy.StartLiveMonitor()
    ModelManager.FetchModels("TokenHarbor")
    ModelManager.FetchModels("OpenRouter")

    refreshHistoryUI()
    renderMessages()
    renderSpyList()
end

BuildUI()
print("[AI Studio v2] Carregado com sucesso!")
