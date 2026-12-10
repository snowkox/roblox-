--[[
GAME AI STUDIO v2.0 | Roblox / Android landscape / Delta
Multi-provider free-model picker, per-game chat persistence, global API settings,
deep client-side inspector, observational Remote Spy, chunked log analysis.
IMPORTANT:
- API keys and chat/log history are stored locally through executor file APIs when available.
- Generated code is untrusted. Review before running.
- Spy is observational: it records client-originated remote method calls and does not replay,
  modify, block, or fabricate requests.
- Client visibility is limited by Roblox replication/security. This is not server access.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local APP = "GameAIStudio"
local ROOT = "GameAIStudio"
local DATA_FILE = ROOT .. "/data.json"
local PROVIDERS = {
    ["Pollinations"] = {
        chat = "https://gen.pollinations.ai/v1/chat/completions",
        models = "https://gen.pollinations.ai/v1/models",
        keyPrefix = "sk_",
        freeRule = "pricing zero"
    },
    ["OpenRouter"] = {
        chat = "https://openrouter.ai/api/v1/chat/completions",
        models = "https://openrouter.ai/api/v1/models",
        keyPrefix = "",
        freeRule = "IDs ending :free"
    },
    ["Token Harbor"] = {
        chat = "https://tokenharbor.ai/v1/chat/completions",
        models = "https://tokenharbor.ai/v1/models",
        keyPrefix = "thk_",
        freeRule = "IDs ending :free"
    }
}
local DEFAULT_PROVIDER = "Pollinations"
local MAX_LOGS = 1800
local MAX_CHAT_MESSAGES = 100
local MAX_CONTEXT_CHARS = 9000
local CHUNK_LINES = 70

local function safe(fn, fallback)
    local ok, result = pcall(fn)
    if ok then return result end
    return fallback
end
local function requestFunction()
    if typeof(request) == "function" then return request end
    if typeof(http_request) == "function" then return http_request end
    if syn and typeof(syn.request) == "function" then return syn.request end
    return nil
end
local function getParent()
    return safe(function()
        if gethui then return gethui() end
        return CoreGui
    end, LocalPlayer:WaitForChild("PlayerGui"))
end
local function hasFileAPI()
    return type(writefile) == "function" and type(readfile) == "function"
        and type(isfile) == "function" and type(makefolder) == "function"
end
local function readData()
    if not hasFileAPI() then return {} end
    safe(function() if not isfolder or not isfolder(ROOT) then makefolder(ROOT) end end)
    if not safe(function() return isfile(DATA_FILE) end, false) then return {} end
    local raw = safe(function() return readfile(DATA_FILE) end, "")
    if type(raw) ~= "string" or raw == "" then return {} end
    return safe(function() return HttpService:JSONDecode(raw) end, {})
end
local store = readData()
store.settings = store.settings or {provider = DEFAULT_PROVIDER, keys = {}, models = {}}
store.settings.keys = store.settings.keys or {}
store.settings.models = store.settings.models or {}
store.games = store.games or {}

local lastPersistTime = 0
local function saveData(force)
    if not hasFileAPI() then return false end
    local now = os.clock()
    if not force and (now - lastPersistTime) < 1.5 then return true end
    lastPersistTime = now
    safe(function() if not isfolder or not isfolder(ROOT) then makefolder(ROOT) end end)
    return safe(function()
        writefile(DATA_FILE, HttpService:JSONEncode(store))
        return true
    end, false)
end

local gameKey = tostring(game.GameId ~= 0 and game.GameId or game.PlaceId)
store.games[gameKey] = store.games[gameKey] or {chats = {}, active = 1, spy = {}}
local gameData = store.games[gameKey]
gameData.chats = gameData.chats or {}
gameData.spy = gameData.spy or {}
if #gameData.chats == 0 then
    gameData.chats[1] = {title = "Novo chat", messages = {}, created = os.time()}
    gameData.active = 1
end
gameData.active = math.clamp(tonumber(gameData.active) or 1, 1, #gameData.chats)
local chatData = gameData.chats[gameData.active]

local oldParent = getParent()
pcall(function()
    local old = oldParent:FindFirstChild(APP)
    if old then old:Destroy() end
end)

local C = {
    bg = Color3.fromRGB(13, 16, 23),
    panel = Color3.fromRGB(21, 26, 36),
    panel2 = Color3.fromRGB(30, 37, 51),
    panel3 = Color3.fromRGB(39, 48, 65),
    accent = Color3.fromRGB(120, 103, 245),
    text = Color3.fromRGB(239, 242, 250),
    muted = Color3.fromRGB(148, 161, 184),
    green = Color3.fromRGB(72, 190, 135),
    red = Color3.fromRGB(206, 83, 94),
    yellow = Color3.fromRGB(224, 178, 83)
}
local gui = Instance.new("ScreenGui")
gui.Name = APP
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = oldParent

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            pcall(function() obj[k] = v end)
        end
    end
    if parent then obj.Parent = parent end
    return obj
end
local function round(obj, radius)
    new("UICorner", {CornerRadius = UDim.new(0, radius or 9)}, obj)
end
local function stroke(obj, color)
    new("UIStroke", {Color = color or C.panel3, Thickness = 1, Transparency = 0.3}, obj)
end
local function label(parent, text, pos, size, fontSize, color, bold)
    return new("TextLabel", {
        Position = pos, Size = size, BackgroundTransparency = 1,
        Text = text, TextColor3 = color or C.text,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextSize = fontSize or 11, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end
local function button(parent, text, pos, size, color)
    local b = new("TextButton", {
        Position = pos, Size = size, BackgroundColor3 = color or C.panel2,
        Text = text, TextColor3 = C.text, Font = Enum.Font.GothamSemibold,
        TextSize = 11, TextWrapped = true, AutoButtonColor = true,
        BorderSizePixel = 0
    }, parent)
    round(b, 8)
    return b
end
local function box(parent, hint, pos, size, multiline)
    local b = new("TextBox", {
        Position = pos, Size = size, BackgroundColor3 = C.panel,
        TextColor3 = C.text, PlaceholderColor3 = C.muted,
        PlaceholderText = hint, Text = "", ClearTextOnFocus = false,
        Font = Enum.Font.Code, TextSize = 11, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        MultiLine = multiline == true, BorderSizePixel = 0
    }, parent)
    round(b, 8); stroke(b)
    return b
end
local function scroll(parent, pos, size)
    local s = new("ScrollingFrame", {
        Position = pos, Size = size, BackgroundColor3 = C.panel,
        BorderSizePixel = 0, ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0)
    }, parent)
    round(s, 9)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)
    }, s)
    new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, s)
    return s
end

-- Landscape-first responsive shell: navigation rail + wide work area.
local main = new("Frame", {
    Size = UDim2.new(0.97, 0, 0.92, 0), Position = UDim2.new(0.015, 0, 0.04, 0),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true
}, gui)
round(main, 14); stroke(main, C.accent)
local top = new("Frame", {Size = UDim2.new(1, 0, 0, 39), BackgroundColor3 = C.panel, BorderSizePixel = 0}, main)
round(top, 14)
label(top, "GAME AI STUDIO", UDim2.new(0, 12, 0, 0), UDim2.new(0.4, 0, 1, 0), 13, C.text, true)
label(top, "ANDROID  •  LANDSCAPE  •  CLIENT ANALYSIS", UDim2.new(0.37, 0, 0, 0), UDim2.new(0.48, 0, 1, 0), 9, C.muted, false)
local minBtn = button(top, "—", UDim2.new(1, -75, 0, 5), UDim2.new(0, 31, 0, 29))
local closeBtn = button(top, "×", UDim2.new(1, -38, 0, 5), UDim2.new(0, 31, 0, 29), C.red)

local nav = new("Frame", {
    Position = UDim2.new(0, 8, 0, 47), Size = UDim2.new(0, 108, 1, -55),
    BackgroundColor3 = C.panel, BorderSizePixel = 0
}, main)
round(nav, 10)
local content = new("Frame", {
    Position = UDim2.new(0, 124, 0, 47), Size = UDim2.new(1, -132, 1, -55),
    BackgroundTransparency = 1
}, main)

local pageNames = {"CHAT", "CÓDIGO", "INSPECT", "SPY", "AJUSTES"}
local pages, navButtons = {}, {}
for i, name in ipairs(pageNames) do
    local p = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false}, content)
    pages[name] = p
    local b = button(nav, name, UDim2.new(0, 6, 0, (i - 1) * 43 + 8), UDim2.new(1, -12, 0, 36), i == 1 and C.accent or C.panel2)
    navButtons[name] = b
end
local currentPage = pages.CHAT
currentPage.Visible = true
local function showPage(name)
    for k, p in pairs(pages) do p.Visible = (k == name) end
    for k, b in pairs(navButtons) do b.BackgroundColor3 = (k == name) and C.accent or C.panel2 end
    currentPage = pages[name]
end
for name, b in pairs(navButtons) do b.Activated:Connect(function() showPage(name) end) end

-- Touch drag
do
    local dragging, startPos, origin = false, nil, nil
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, startPos, origin = true, input.Position, main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = input.Position - startPos
            main.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
end

-- CHAT layout
local chatTop = new("Frame", {Size = UDim2.new(1, 0, 0, 35), BackgroundTransparency = 1}, pages.CHAT)
local providerBtn = button(chatTop, store.settings.provider, UDim2.new(0, 0, 0, 0), UDim2.new(0, 126, 0, 31), C.panel2)
local modelBtn = button(chatTop, "CARREGAR MODELOS", UDim2.new(0, 132, 0, 0), UDim2.new(0, 190, 0, 31), C.panel2)
local historyBtn = button(chatTop, "CHATS", UDim2.new(0, 330, 0, 0), UDim2.new(0, 76, 0, 31), C.panel2)
local modelStatus = label(chatTop, "Modelos gratuitos", UDim2.new(0, 414, 0, 0), UDim2.new(1, -539, 1, 0), 9, C.muted)
local newChatBtn = button(chatTop, "+ NOVO CHAT", UDim2.new(1, -116, 0, 0), UDim2.new(0, 116, 0, 31), C.accent)
local chatLog = scroll(pages.CHAT, UDim2.new(0, 0, 0, 40), UDim2.new(1, 0, 1, -112))
local promptBox = box(pages.CHAT, "Escreva o que deseja criar, investigar ou corrigir...", UDim2.new(0, 0, 1, -64), UDim2.new(1, -94, 0, 58), true)
local sendBtn = button(pages.CHAT, "ENVIAR", UDim2.new(1, -86, 1, -64), UDim2.new(0, 86, 0, 58), C.accent)

-- CODE layout
label(pages.CÓDIGO, "CÓDIGO GERADO  •  revise antes de executar", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), 11, C.yellow, true)
local codeBox = box(pages.CÓDIGO, "O código completo da IA aparece aqui...", UDim2.new(0, 0, 0, 27), UDim2.new(1, 0, 1, -82), true)
local runBtn = button(pages.CÓDIGO, "EXECUTAR CÓDIGO", UDim2.new(0, 0, 1, -47), UDim2.new(0.55, -4, 0, 42), C.green)
local clearCodeBtn = button(pages.CÓDIGO, "LIMPAR", UDim2.new(0.57, 0, 1, -47), UDim2.new(0.20, 0, 0, 42))
local saveCodeBtn = button(pages.CÓDIGO, "SALVAR .LUA", UDim2.new(0.79, 0, 1, -47), UDim2.new(0.21, 0, 0, 42))

-- INSPECT layout
label(pages.INSPECT, "ANÁLISE PROFUNDA DO CLIENTE", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 23), 11, C.accent, true)
local inspectOutput = box(pages.INSPECT, "O relatório do jogo aparecerá aqui...", UDim2.new(0, 0, 0, 27), UDim2.new(1, 0, 1, -76), true)
inspectOutput.TextEditable = false
local scanBtn = button(pages.INSPECT, "ANALISAR JOGO AGORA", UDim2.new(0, 0, 1, -43), UDim2.new(0.5, -4, 0, 39), C.accent)
local sendScanBtn = button(pages.INSPECT, "ENVIAR CONTEXTO AO CHAT", UDim2.new(0.52, 0, 1, -43), UDim2.new(0.48, 0, 0, 39), C.panel2)

-- SPY layout
label(pages.SPY, "REMOTE SPY  •  MONITORAMENTO LOCAL E PASSIVO", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 23), 11, C.accent, true)
local spyStatus = label(pages.SPY, "Spy desligado", UDim2.new(0, 0, 0, 23), UDim2.new(0.45, 0, 0, 23), 9, C.muted)
local spyStart = button(pages.SPY, "INICIAR SPY", UDim2.new(0.48, 0, 0, 22), UDim2.new(0, 104, 0, 29), C.green)
local spyStop = button(pages.SPY, "PARAR", UDim2.new(0.48, 110, 0, 22), UDim2.new(0, 78, 0, 29), C.red)
local spyClear = button(pages.SPY, "LIMPAR", UDim2.new(0.48, 194, 0, 22), UDim2.new(0, 78, 0, 29))
local spyAnalyze = button(pages.SPY, "ANALISAR LOGS EM LOTES", UDim2.new(1, -190, 0, 22), UDim2.new(0, 190, 0, 29), C.accent)
local spyOutput = box(pages.SPY, "Eventos capturados aparecerão aqui...", UDim2.new(0, 0, 0, 57), UDim2.new(1, 0, 1, -61), true)
spyOutput.TextEditable = false

-- SETTINGS layout
label(pages.AJUSTES, "PROVEDORES E CHAVES API", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 23), 11, C.accent, true)
local settingsProvider = button(pages.AJUSTES, store.settings.provider, UDim2.new(0, 0, 0, 27), UDim2.new(0, 150, 0, 34), C.panel2)
label(pages.AJUSTES, "Chave do provedor selecionado (salva localmente no aparelho)", UDim2.new(0, 160, 0, 27), UDim2.new(1, -160, 0, 34), 10, C.muted)
local keyBox = box(pages.AJUSTES, "Cole sua API key aqui...", UDim2.new(0, 0, 0, 70), UDim2.new(1, -130, 0, 38), false)
local saveKeyBtn = button(pages.AJUSTES, "SALVAR CHAVE", UDim2.new(1, -122, 0, 70), UDim2.new(0, 122, 0, 38), C.accent)
local currentKeyStatus = label(pages.AJUSTES, "", UDim2.new(0, 0, 0, 112), UDim2.new(1, 0, 0, 25), 10, C.green)
local refreshModelsBtn = button(pages.AJUSTES, "ATUALIZAR MODELOS GRATUITOS", UDim2.new(0, 0, 0, 143), UDim2.new(0.48, -4, 0, 38), C.panel2)
local researchBtn = button(pages.AJUSTES, "PESQUISA AUTOMÁTICA: ATIVADA", UDim2.new(0.52, 0, 0, 143), UDim2.new(0.48, 0, 0, 38), C.green)
local autoFixBtn = button(pages.AJUSTES, "AJUDA DE CORREÇÃO: ATIVADA", UDim2.new(0, 0, 0, 188), UDim2.new(0.48, -4, 0, 38), C.green)
local persistenceStatus = label(pages.AJUSTES, "", UDim2.new(0.52, 0, 0, 188), UDim2.new(0.48, 0, 0, 38), 10, C.muted)
label(pages.AJUSTES,
    "Modelos gratuitos são filtrados pela API. Token Harbor informa que conversas em rotas gratuitas podem ser retidas/analisadas após habilitar o uso de modelos grátis. Não envie senhas ou dados pessoais.",
    UDim2.new(0, 0, 0, 235), UDim2.new(1, 0, 0, 64), 10, C.yellow, false)

local provider = store.settings.provider
if not PROVIDERS[provider] then provider = DEFAULT_PROVIDER end
local selectedModel = store.settings.models[provider] or ""
local modelList = {}
local autoResearch = store.settings.autoResearch ~= false
local autoFix = store.settings.autoFix ~= false
local lastScan = ""
local latestCode = ""
local busy = false
local spyRunning = false
local spyLines = {}
local spyConnections = {}
local spyHookInstalled = false
local spyHookWarning = ""
local scanLines = {}

local SYSTEM_PROMPT = [[Você é o Game AI Studio, especialista em Luau/Roblox e análise técnica de jogos.
O usuário usa Android em modo paisagem e executor Delta. Faça UI touch-first, sem exigir mouse.
Use exclusivamente objetos e APIs observáveis no cliente e os dados do relatório fornecido.
Não invente nomes, caminhos, remotes, propriedades ou APIs do executor. Diferencie fatos de hipóteses.
Não solicite nem exponha credenciais. Não crie phishing, roubo de dados, destruição de experiências,
bypass de anti-cheat ou chamadas remotas abusivas. Não reproduza nem dispare remotes observados.
Quando pedirem código, responda com um único bloco ```lua contendo script completo e funcional,
com tratamento de erros e comentários. Se o código ficar longo, use continuação automática.
Se o pedido for um hub, implemente o hub real solicitado e deixe-o na aba CÓDIGO para execução manual.
Nunca diga que testou ou executou algo sem isso ter acontecido.]]

local function activeKey()
    return store.settings.keys[provider] or ""
end
local function persist(force)
    saveData(force)
end
local function chatAdd(role, content)
    table.insert(chatData.messages, {role = role, content = tostring(content), time = os.time()})
    while #chatData.messages > MAX_CHAT_MESSAGES do table.remove(chatData.messages, 1) end
    if role == "user" and chatData.title == "Novo chat" then
        chatData.title = tostring(content):sub(1, 42)
    end
    persist(true)
end
local function clearVisualChat()
    for _, v in ipairs(chatLog:GetChildren()) do
        if v:IsA("TextLabel") then v:Destroy() end
    end
end
local function addBubble(role, content)
    local txt = tostring(content)
    local bubble = new("TextLabel", {
        Size = UDim2.new(1, -2, 0, 40), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = role == "user" and Color3.fromRGB(49, 57, 82) or C.panel2,
        Text = (role == "user" and "VOCÊ
" or "IA
") .. txt,
        TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 11,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0
    }, chatLog)
    round(bubble, 8)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)
    }, bubble)
    task.defer(function()
        if chatLog.Parent then
            chatLog.CanvasPosition = Vector2.new(0, math.max(0, chatLog.AbsoluteCanvasSize.Y))
        end
    end)
end
local function renderChat()
    clearVisualChat()
    for _, m in ipairs(chatData.messages or {}) do
        addBubble(m.role, m.content)
    end
end

local function apiRequest(url, method, key, body)
    local req = requestFunction()
    if not req then return nil, "Executor sem request/http_request." end
    local headers = {["Content-Type"] = "application/json"}
    if key and key ~= "" then headers.Authorization = "Bearer " .. key end
    if provider == "OpenRouter" then
        headers["HTTP-Referer"] = "https://chatgpt.com"
        headers["X-Title"] = "Game AI Studio"
    end
    local callOk, response = pcall(function()
        return req({Url = url, Method = method or "GET", Headers = headers, Body = body})
    end)
    if not callOk then return nil, "Falha na requisição: " .. tostring(response) end
    if not response then return nil, "Sem resposta HTTP." end
    local status = tonumber(response.StatusCode or response.Status or 0)
    local raw = response.Body or response.body or ""
    if status < 200 or status >= 300 then
        return nil, "HTTP " .. tostring(status) .. ": " .. tostring(raw):sub(1, 700)
    end
    return raw
end
local function decode(raw)
    return safe(function() return HttpService:JSONDecode(raw) end, nil)
end
local function freeModelFilter(data)
    local out = {}
    local entries = data.data or data.models or data
    if type(entries) ~= "table" then return out end
    for _, m in ipairs(entries) do
        if type(m) == "table" and type(m.id) == "string" then
            local id = m.id
            local free = false
            if provider == "OpenRouter" or provider == "Token Harbor" then
                free = id:sub(-5) == ":free"
            elseif provider == "Pollinations" then
                local pricing = m.pricing or {}
                local p = tonumber(pricing.prompt or pricing.input or pricing.input_cost)
                local c = tonumber(pricing.completion or pricing.output or pricing.output_cost)
                free = p ~= nil and c ~= nil and p == 0 and c == 0
            end
            if free then
                table.insert(out, {id = id, name = m.name or m.id, context_length = m.context_length})
            end
        end
    end
    table.sort(out, function(a, b) return a.id:lower() < b.id:lower() end)
    return out
end
local function fetchModels()
    local key = activeKey()
    if provider ~= "Pollinations" and key == "" then
        return nil, "Adicione a API key deste provedor em AJUSTES."
    end
    local raw, err = apiRequest(PROVIDERS[provider].models, "GET", key)
    if not raw then return nil, err end
    local decoded = decode(raw)
    if not decoded then return nil, "JSON de modelos inválido." end
    return freeModelFilter(decoded)
end
local function chooseModel()
    local existing = pages.CHAT:FindFirstChild("ModelPickerPopup")
    if existing then existing:Destroy(); return end
    if #modelList == 0 then
        modelStatus.Text = "Nenhum modelo grátis carregado"
        return
    end
    local picker = new("Frame", {
        Name = "ModelPickerPopup",
        Size = UDim2.new(0, 280, 0, math.min(300, #modelList * 34 + 12)),
        Position = UDim2.new(0, 130, 0, 35), BackgroundColor3 = C.panel3, ZIndex = 30, BorderSizePixel = 0
    }, pages.CHAT)
    round(picker, 9); stroke(picker, C.accent)
    local list = new("ScrollingFrame", {
        Size = UDim2.new(1, -10, 1, -10), Position = UDim2.new(0, 5, 0, 5),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 31
    }, picker)
    new("UIListLayout", {Padding = UDim.new(0, 3)}, list)
    for _, m in ipairs(modelList) do
        local b = button(list, m.id, UDim2.new(), UDim2.new(1, -4, 0, 30), m.id == selectedModel and C.accent or C.panel2)
        b.ZIndex = 32
        b.Activated:Connect(function()
            selectedModel = m.id
            store.settings.models[provider] = selectedModel
            modelBtn.Text = selectedModel
            modelStatus.Text = tostring(#modelList) .. " modelos gratuitos"
            persist(true); picker:Destroy()
        end)
    end
    task.delay(15, function() if picker.Parent then picker:Destroy() end end)
end
local function loadModels()
    modelBtn.Text = "BUSCANDO..."
    modelStatus.Text = "Consultando catálogo grátis..."
    task.spawn(function()
        local list, err = fetchModels()
        if list then
            modelList = list
            local found = false
            for _, m in ipairs(list) do
                if m.id == selectedModel then found = true break end
            end
            if not found then selectedModel = list[1] and list[1].id or "" end
            store.settings.models[provider] = selectedModel
            modelBtn.Text = selectedModel ~= "" and selectedModel or "SEM MODELOS GRÁTIS"
            modelStatus.Text = tostring(#list) .. " modelos gratuitos disponíveis"
            persist(true)
        else
            modelBtn.Text = "ERRO AO CARREGAR"
            modelStatus.Text = tostring(err):sub(1, 110)
        end
    end)
end

local function collectContext()
    local info = {
        placeId = game.PlaceId, gameId = game.GameId, placeVersion = game.PlaceVersion,
        jobId = game.JobId, gameName = safe(function() return game.Name end, "?"),
        playerCount = #Players:GetPlayers(), players = {}, services = {}, gui = {}, workspace = {},
        replicatedStorage = {}, playerScripts = {}, character = {}, client = {}, stats = {}
    }
    for _, p in ipairs(Players:GetPlayers()) do
        table.insert(info.players, {
            name = p.Name, displayName = p.DisplayName,
            team = p.Team and p.Team.Name or "None"
        })
    end
    local function scanService(service, limit, target)
        local desc = safe(function() return service:GetDescendants() end, {})
        target.total = #desc; target.classes = {}
        target.items = {}
        for i = 1, math.min(#desc, limit) do
            local o = desc[i]
            target.classes[o.ClassName] = (target.classes[o.ClassName] or 0) + 1
            local entry = {path = safe(function() return o:GetFullName() end, o.Name), class = o.ClassName}
            if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then entry.remoteType = o.ClassName end
            if o:IsA("ValueBase") then entry.value = safe(function() return tostring(o.Value):sub(1, 120) end, "?") end
            if o:IsA("GuiObject") then
                entry.visible = safe(function() return o.Visible end, nil)
                entry.text = safe(function() return o.Text end, nil)
            end
            if o.GetAttribute then
                local attrs = safe(function() return o:GetAttributes() end, nil)
                if type(attrs) == "table" and next(attrs) ~= nil then
                    entry.attributes = {}
                    for attrName, attrValue in pairs(attrs) do
                        entry.attributes[tostring(attrName)] = tostring(attrValue):sub(1, 160)
                    end
                end
            end
            table.insert(target.items, entry)
        end
    end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then scanService(pg, 900, info.gui) end
    scanService(Workspace, 6500, info.workspace)
    scanService(ReplicatedStorage, 2500, info.replicatedStorage)
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    if ps then scanService(ps, 1800, info.playerScripts) end
    local char = LocalPlayer.Character
    if char then
        local h = char:FindFirstChildOfClass("Humanoid")
        info.character = {
            name = char.Name, rig = h and tostring(h.RigType) or "?",
            health = h and h.Health or -1, maxHealth = h and h.MaxHealth or -1,
            walkSpeed = h and h.WalkSpeed or -1, jumpPower = h and h.JumpPower or -1
        }
    end
    info.client = {
        touch = UserInputService.TouchEnabled, keyboard = UserInputService.KeyboardEnabled,
        mouse = UserInputService.MouseEnabled, memoryMB = safe(function() return Stats:GetTotalMemoryUsageMb() end, -1)
    }
    info.stats.fps = safe(function() return math.floor(1 / RunService.Heartbeat:Wait()) end, -1)
    return info
end

local function serializeSpyArg(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "Instance" then
        return "<" .. v.ClassName .. "> " .. safe(function() return v:GetFullName() end, v.Name)
    elseif t == "string" then
        return string.format("%q", v:sub(1, 180))
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "Vector3" or t == "Vector2" or t == "CFrame" or t == "Color3" or t == "UDim2" then
        return tostring(v)
    elseif t == "table" and depth < 2 then
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1; if n > 12 then table.insert(parts, "..."); break end
            table.insert(parts, tostring(k) .. "=" .. serializeSpyArg(x, depth + 1))
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. ">"
end
local function addSpyLine(line)
    table.insert(spyLines, os.date("%H:%M:%S") .. "  " .. line)
    while #spyLines > MAX_LOGS do table.remove(spyLines, 1) end
    gameData.spy = spyLines
    persist(false)
    if #spyLines % 8 == 0 then
        spyOutput.Text = table.concat(spyLines, "
")
    end
    spyStatus.Text = "Spy ativo • " .. tostring(#spyLines) .. " eventos"
end
local function stopSpy()
    spyRunning = false
    for _, c in ipairs(spyConnections) do pcall(function() c:Disconnect() end) end
    spyConnections = {}
    spyStatus.Text = "Spy parado • " .. tostring(#spyLines) .. " linhas"
    spyOutput.Text = table.concat(spyLines, "
")
    persist(true)
end
local function startSpy()
    if spyRunning then return end
    spyRunning = true
    spyLines = gameData.spy or {}
    addSpyLine("SPY INICIADO • " .. tostring(game.Name) .. " / PlaceId " .. tostring(game.PlaceId))
    table.insert(spyConnections, Workspace.DescendantAdded:Connect(function(o)
        if spyRunning then addSpyLine("OBJ+ " .. o.ClassName .. " " .. safe(function() return o:GetFullName() end, o.Name)) end
    end))
    table.insert(spyConnections, Workspace.DescendantRemoving:Connect(function(o)
        if spyRunning then addSpyLine("OBJ- " .. o.ClassName .. " " .. safe(function() return o:GetFullName() end, o.Name)) end
    end))
    table.insert(spyConnections, Players.PlayerAdded:Connect(function(p) addSpyLine("PLAYER+ " .. p.Name) end))
    table.insert(spyConnections, Players.PlayerRemoving:Connect(function(p) addSpyLine("PLAYER- " .. p.Name) end))
    if not spyHookInstalled and type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        local old
        local ok, err = pcall(function()
            old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local method = getnamecallmethod()
                if spyRunning and (method == "FireServer" or method == "InvokeServer") then
                    local caller = false
                    if type(checkcaller) == "function" then caller = safe(function() return checkcaller() end, false) end
                    if not caller and typeof(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
                        local args = {...}; local out = {}
                        for i = 1, math.min(#args, 10) do out[i] = serializeSpyArg(args[i]) end
                        addSpyLine("REMOTE " .. method .. " | " .. safe(function() return self:GetFullName() end, self.Name) ..
                            " | args: " .. table.concat(out, ", "))
                    end
                end
                return old(self, ...)
            end))
        end)
        if ok then spyHookInstalled = true else spyHookWarning = tostring(err) end
    elseif not spyHookInstalled then
        spyHookWarning = "Hook de namecall indisponível neste executor."
    end
    if spyHookWarning ~= "" then addSpyLine("AVISO: " .. spyHookWarning) end
    spyOutput.Text = table.concat(spyLines, "
")
end

local function splitLines(s, limit)
    local out = {}
    for line in (s .. "
"):gmatch("(.-)
") do
        table.insert(out, line)
        if #out >= limit then break end
    end
    return out
end
local function requestAI(userText, extraContext, historyOverride)
    if selectedModel == "" then return nil, "Escolha um modelo gratuito primeiro." end
    local key = activeKey()
    if provider ~= "Pollinations" and key == "" then return nil, "Configure a chave API em AJUSTES." end
    local researchRule = autoResearch and
        "
PESQUISA AUTOMÁTICA: só use busca web se este modelo/provedor realmente oferecer esse recurso; se não houver ferramenta de busca, informe que não pode pesquisar ao vivo. Nunca finja uma pesquisa."
        or ""
    local messages = {{role = "system", content = SYSTEM_PROMPT .. researchRule .. "

JOGO ATUAL:
" .. (lastScan ~= "" and lastScan or "Ainda não analisado.")}}
    local hist = historyOverride or chatData.messages
    local start = math.max(1, #hist - 14)
    for i = start, #hist do
        local m = hist[i]
        if m.role == "user" or m.role == "assistant" then
            table.insert(messages, {role = m.role, content = tostring(m.content):sub(1, 12000)})
        end
    end
    local content = userText
    if extraContext and extraContext ~= "" then content = content .. "

CONTEXTO ADICIONAL:
" .. extraContext end
    table.insert(messages, {role = "user", content = content})

    local assembled = {}
    local maxContinuations = 5
    for pass = 1, maxContinuations + 1 do
        local body = HttpService:JSONEncode({
            model = selectedModel, messages = messages, temperature = 0.25,
            max_tokens = 6000, stream = false
        })
        local raw, err = apiRequest(PROVIDERS[provider].chat, "POST", key, body)
        if not raw then return nil, err end
        local decoded = decode(raw)
        local choice = decoded and decoded.choices and decoded.choices[1]
        local answer = choice and choice.message and choice.message.content
        if type(answer) == "table" then
            local parts = {}
            for _, p in ipairs(answer) do if p.text then table.insert(parts, p.text) end end
            answer = table.concat(parts, "
")
        end
        if type(answer) ~= "string" then return nil, "Resposta inesperada da API: " .. raw:sub(1, 350) end
        table.insert(assembled, answer)
        local finish = choice and choice.finish_reason or ""
        if finish ~= "length" or pass > maxContinuations then break end
        table.insert(messages, {role = "assistant", content = answer})
        table.insert(messages, {role = "user", content = "Continue exatamente de onde parou. Não repita o trecho anterior. Se estiver gerando código, continue o mesmo bloco de código até concluir o script completo."})
    end
    return table.concat(assembled, "
")
end

local function extractCode(answer)
    return answer:match("```lua%s*(.-)```") or answer:match("```Luau%s*(.-)```")
        or answer:match("```%s*(.-)```")
end
local function addAssistantAndSave(text, codeNotice)
    chatAdd("assistant", text); addBubble("assistant", text)
    local code = extractCode(text)
    if code and code:match("%S") then
        latestCode = code; codeBox.Text = code
        addBubble("assistant", codeNotice or "Código detectado e colocado na aba CÓDIGO. Revise antes de executar.")
    end
end

local function sendPrompt(prompt, extra)
    if busy then return end
    if prompt:gsub("%s", "") == "" then return end
    busy = true; sendBtn.Text = "..."
    chatAdd("user", prompt); addBubble("user", prompt)
    task.spawn(function()
        local answer, err = requestAI(prompt, extra)
        if answer then
            addAssistantAndSave(answer, "Código colocado na aba CÓDIGO. Toque em EXECUTAR CÓDIGO quando quiser.")
        else
            addBubble("assistant", "ERRO: " .. tostring(err))
        end
        busy = false; sendBtn.Text = "ENVIAR"
    end)
end

local function analyzeSpyInChunks()
    if busy then return end
    if #spyLines == 0 then spyStatus.Text = "Nenhum log para analisar"; return end
    busy = true; spyAnalyze.Text = "ANALISANDO..."
    task.spawn(function()
        local summaries = {}
        local total = math.ceil(#spyLines / CHUNK_LINES)
        for chunkIndex = 1, total do
            local start = (chunkIndex - 1) * CHUNK_LINES + 1
            local finish = math.min(#spyLines, chunkIndex * CHUNK_LINES)
            local chunk = table.concat(spyLines, "
", start, finish)
            spyStatus.Text = "Analisando lote " .. chunkIndex .. "/" .. total
            local prompt = "Analise SOMENTE este lote de eventos do Spy. Identifique padrões, sequência provável, nomes/caminhos de objetos e incertezas. Não recomende disparar nem abusar de remotes. Retorne resumo técnico curto.
LOTE " .. chunkIndex .. "/" .. total .. ":
" .. chunk
            local answer, err = requestAI(prompt, nil, {})
            if answer then
                table.insert(summaries, "LOTE " .. chunkIndex .. ":
" .. answer)
            else
                table.insert(summaries, "LOTE " .. chunkIndex .. " falhou: " .. tostring(err))
            end
            task.wait(0.2)
        end
        local combined = table.concat(summaries, "

")
        local final, err = requestAI("Una os resumos por lote em uma análise cronológica. Explique padrões confirmados, hipóteses e quais observações adicionais seriam úteis. Não invente fatos nem sugira chamadas remotas abusivas.", combined, {})
        if final then
            chatAdd("user", "[ANÁLISE SPY] " .. #spyLines .. " linhas em " .. total .. " lotes.")
            chatAdd("assistant", final)
            addBubble("assistant", "ANÁLISE DO SPY:
" .. final)
            showPage("CHAT")
        else
            addBubble("assistant", "Falha na síntese final: " .. tostring(err))
        end
        busy = false; spyAnalyze.Text = "ANALISAR LOGS EM LOTES"
        spyStatus.Text = "Análise concluída • " .. #spyLines .. " linhas"
    end)
end

-- UI actions
local function cycleProvider()
    local order = {"Pollinations", "OpenRouter", "Token Harbor"}
    local i = 1
    for n, v in ipairs(order) do if v == provider then i = n break end end
    provider = order[i % #order + 1]
    store.settings.provider = provider
    providerBtn.Text = provider; settingsProvider.Text = provider
    selectedModel = store.settings.models[provider] or ""
    modelBtn.Text = selectedModel ~= "" and selectedModel or "CARREGAR MODELOS"
    currentKeyStatus.Text = activeKey() ~= "" and ("Chave " .. provider .. " já salva neste aparelho.") or "Nenhuma chave salva para " .. provider .. "."
    modelList = {}
    persist(true)
end
providerBtn.Activated:Connect(cycleProvider)
settingsProvider.Activated:Connect(cycleProvider)

modelBtn.Activated:Connect(function()
    if #modelList > 0 then chooseModel() else loadModels() end
end)
refreshModelsBtn.Activated:Connect(loadModels)
saveKeyBtn.Activated:Connect(function()
    store.settings.keys[provider] = keyBox.Text:gsub("%s", "")
    keyBox.Text = ""
    persist(true)
    currentKeyStatus.Text = store.settings.keys[provider] ~= "" and
        ("Chave salva localmente para " .. provider .. ".") or "Chave removida."
end)
researchBtn.Activated:Connect(function()
    autoResearch = not autoResearch; store.settings.autoResearch = autoResearch
    researchBtn.Text = "PESQUISA AUTOMÁTICA: " .. (autoResearch and "ATIVADA" or "DESATIVADA")
    researchBtn.BackgroundColor3 = autoResearch and C.green or C.panel2; persist(true)
end)
autoFixBtn.Activated:Connect(function()
    autoFix = not autoFix; store.settings.autoFix = autoFix
    autoFixBtn.Text = "AJUDA DE CORREÇÃO: " .. (autoFix and "ATIVADA" or "DESATIVADA")
    autoFixBtn.BackgroundColor3 = autoFix and C.green or C.panel2; persist(true)
end)
newChatBtn.Activated:Connect(function()
    table.insert(gameData.chats, {title = "Novo chat", messages = {}, created = os.time()})
    gameData.active = #gameData.chats; chatData = gameData.chats[gameData.active]
    renderChat(); persist(true)
end)
historyBtn.Activated:Connect(function()
    local old = pages.CHAT:FindFirstChild("ChatHistoryPopup")
    if old then old:Destroy(); return end
    local popup = new("Frame", {
        Name = "ChatHistoryPopup", Size = UDim2.new(0, 245, 0, math.min(300, #gameData.chats * 38 + 12)),
        Position = UDim2.new(0, 325, 0, 36), BackgroundColor3 = C.panel3, ZIndex = 40, BorderSizePixel = 0
    }, pages.CHAT)
    round(popup, 9); stroke(popup, C.accent)
    local list = new("ScrollingFrame", {
        Size = UDim2.new(1, -10, 1, -10), Position = UDim2.new(0, 5, 0, 5),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 41
    }, popup)
    new("UIListLayout", {Padding = UDim.new(0, 3)}, list)
    for index, entry in ipairs(gameData.chats) do
        local b = button(list, (index == gameData.active and "● " or "") .. tostring(entry.title or ("Chat " .. index)),
            UDim2.new(), UDim2.new(1, -4, 0, 33), index == gameData.active and C.accent or C.panel2)
        b.ZIndex = 42
        b.Activated:Connect(function()
            gameData.active = index; chatData = gameData.chats[index]
            renderChat(); persist(true); popup:Destroy()
        end)
    end
    task.delay(20, function() if popup.Parent then popup:Destroy() end end)
end)
sendBtn.Activated:Connect(function()
    local p = promptBox.Text; promptBox.Text = ""
    sendPrompt(p)
end)
scanBtn.Activated:Connect(function()
    scanBtn.Text = "ANALISANDO..."
    task.spawn(function()
        local ok, result = pcall(collectContext)
        if ok then
            lastScan = HttpService:JSONEncode(result)
            inspectOutput.Text = lastScan
            scanLines = splitLines(lastScan, 10000)
            scanBtn.Text = "ANÁLISE CONCLUÍDA"
            persist(true)
        else
            inspectOutput.Text = "Falha: " .. tostring(result); scanBtn.Text = "TENTAR NOVAMENTE"
        end
    end)
end)
sendScanBtn.Activated:Connect(function()
    if lastScan == "" then addBubble("assistant", "Faça uma análise primeiro."); showPage("CHAT"); return end
    showPage("CHAT")
    sendPrompt("Analise o relatório atual do jogo. Resuma a estrutura útil para scripts, objetos relevantes, limitações e próximos passos.", lastScan:sub(1, MAX_CONTEXT_CHARS))
end)
spyStart.Activated:Connect(startSpy)
spyStop.Activated:Connect(stopSpy)
spyClear.Activated:Connect(function()
    spyLines = {}; gameData.spy = {}; spyOutput.Text = ""; persist(true)
    spyStatus.Text = "Logs limpos"
end)
spyAnalyze.Activated:Connect(analyzeSpyInChunks)
clearCodeBtn.Activated:Connect(function() codeBox.Text = ""; latestCode = "" end)
saveCodeBtn.Activated:Connect(function()
    if type(writefile) == "function" and codeBox.Text:match("%S") then
        local filename = "GameAIStudio_" .. tostring(game.PlaceId) .. ".lua"
        local ok = pcall(function() writefile(filename, codeBox.Text) end)
        saveCodeBtn.Text = ok and "SALVO!" or "FALHOU"
    else
        saveCodeBtn.Text = "SEM API DE ARQUIVO"
    end
    task.delay(2, function() if saveCodeBtn.Parent then saveCodeBtn.Text = "SALVAR .LUA" end end)
end)
runBtn.Activated:Connect(function()
    local code = codeBox.Text
    if not code:match("%S") then
        runBtn.Text = "SEM CÓDIGO"
        task.delay(1.5, function() if runBtn.Parent then runBtn.Text = "EXECUTAR CÓDIGO" end end)
        return
    end
    if type(loadstring) ~= "function" then
        runBtn.Text = "LOADSTRING INDISPONÍVEL"
        task.delay(2, function() if runBtn.Parent then runBtn.Text = "EXECUTAR CÓDIGO" end end)
        return
    end
    runBtn.Text = "EXECUTANDO..."
    task.spawn(function()
        local fn, compileErr = loadstring(code)
        if not fn then
            addBubble("assistant", "Erro de compilação: " .. tostring(compileErr))
            runBtn.Text = "ERRO DE SINTAXE"
            task.delay(2, function() if runBtn.Parent then runBtn.Text = "EXECUTAR CÓDIGO" end end)
            return
        end
        local ok, err = pcall(fn)
        if ok then
            addBubble("assistant", "O script iniciou/terminou sem erro Lua imediato. Isso não confirma que todos os recursos funcionaram.")
            runBtn.Text = "EXECUTADO"
        else
            addBubble("assistant", "Erro em tempo de execução: " .. tostring(err))
            runBtn.Text = "ERRO"
            if autoFix then
                addBubble("assistant", "Tentando corrigir o erro automaticamente...")
                local fixPrompt = "Corrija o script Luau abaixo para resolver este erro. Preserve o objetivo e os recursos existentes, não invente APIs do executor. Retorne o script COMPLETO em um único bloco ```lua.
ERRO:
" .. tostring(err) .. "
SCRIPT:
" .. codeBox.Text:sub(1, 24000)
                local fixed, fixErr = requestAI(fixPrompt, nil, {})
                local fixedCode = fixed and extractCode(fixed)
                if fixedCode and fixedCode:match("%S") then
                    codeBox.Text = fixedCode; latestCode = fixedCode
                    addBubble("assistant", "Correção sugerida e colocada na aba CÓDIGO. Revise e execute novamente manualmente.")
                else
                    addBubble("assistant", "Não consegui montar uma correção automática: " .. tostring(fixErr or "a IA não retornou um bloco Lua completo."))
                end
            end
        end
        task.delay(2, function() if runBtn.Parent then runBtn.Text = "EXECUTAR CÓDIGO" end end)
    end)
end)

minBtn.Activated:Connect(function()
    local hidden = not nav.Visible
    nav.Visible = hidden; content.Visible = hidden
    main.Size = hidden and UDim2.new(0, 220, 0, 39) or UDim2.new(0.97, 0, 0.92, 0)
    minBtn.Text = hidden and "+" or "—"
end)
closeBtn.Activated:Connect(function()
    stopSpy()
    persist(true)
    gui:Destroy()
end)

-- Restore previous Spy lines and settings state.
spyLines = gameData.spy or {}
spyOutput.Text = table.concat(spyLines, "
")
researchBtn.Text = "PESQUISA AUTOMÁTICA: " .. (autoResearch and "ATIVADA" or "DESATIVADA")
researchBtn.BackgroundColor3 = autoResearch and C.green or C.panel2
autoFixBtn.Text = "AJUDA DE CORREÇÃO: " .. (autoFix and "ATIVADA" or "DESATIVADA")
autoFixBtn.BackgroundColor3 = autoFix and C.green or C.panel2
currentKeyStatus.Text = activeKey() ~= "" and ("Chave " .. provider .. " já salva neste aparelho.") or "Nenhuma chave salva para " .. provider .. "."
persistenceStatus.Text = hasFileAPI() and "Chats por jogo + chaves globais salvos no aparelho." or "Este executor não oferece arquivos: histórico só nesta sessão."
renderChat()
if selectedModel ~= "" then modelBtn.Text = selectedModel end

-- Load free catalog automatically when provider has credentials or Pollinations.
task.defer(loadModels)
addBubble("assistant", "Game AI Studio v2.0 pronto. Escolha um modelo grátis no seletor superior. Chats são separados por jogo; chaves API ficam globais no aparelho quando o executor permite arquivos. O Spy é passivo e os logs são analisados em lotes.")
print("[Game AI Studio] v2.0 carregado.")
