--[======================================================================]--
--   UNIVERSAL EXECUTOR AI v3 — CHAT INTELIGENTE + SPY + MOBILE DRAG      --
--[======================================================================]--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Remove instância anterior caso seja re-executado
local UI_NAME = "UniversalExecutorAI_v3"
pcall(function()
    if CoreGui:FindFirstChild(UI_NAME) then CoreGui[UI_NAME]:Destroy() end
end)
pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg and pg:FindFirstChild(UI_NAME) then pg[UI_NAME]:Destroy() end
end)

-- =========================================================================
-- 1. CAMADA DE COMPATIBILIDADE UNIVERSAL (DELTA & QUALQUER EXECUTOR)
-- =========================================================================
local Compat = {
    Connections = {}
}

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

function Compat.DetectExecutor()
    local name = "Universal Executor"
    pcall(function()
        if typeof(identifyexecutor) == "function" then
            local ex, ver = identifyexecutor()
            if ex then name = tostring(ex) .. (ver and (" " .. tostring(ver)) or "") end
        elseif typeof(getexecutorname) == "function" then
            local ex = getexecutorname()
            if ex then name = tostring(ex) end
        end
    end)
    return name
end

Compat.ExecutorName = Compat.DetectExecutor()
Compat.IsMobile = UserInputService.TouchEnabled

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
        return nil, "Executor sem função HTTP (request/http_request)."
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
local SAVE_FILE = "UniversalExecutorAI_v3.json"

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
-- 3. SISTEMA SPY AO VIVO + LEITOR POR LINHAS
-- =========================================================================
local Spy = {
    GameName = "Carregando...",
    PlaceId = game.PlaceId,
    Entries = {},
    SeenPaths = {},
    OnUpdate = nil
}

pcall(function()
    local info = MarketplaceService:GetProductInfo(game.PlaceId)
    if info and info.Name then Spy.GameName = info.Name end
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
    if Spy.OnUpdate then pcall(Spy.OnUpdate) end
end

function Spy.FullScan()
    Spy.Entries = {}
    Spy.SeenPaths = {}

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
    local function hook(container)
        pcall(function()
            trackConn(container.DescendantAdded:Connect(function(desc)
                if Config.LiveSpyEnabled then
                    addSpyEntry(desc, true)
                end
            end))
        end)
    end
    hook(ReplicatedStorage)
    hook(Workspace)
end

function Spy.GetEnvironmentSnapshot()
    local parts = {}
    table.insert(parts, string.format(
        "AMBIENTE: Executor Client-Side (%s) | Plataforma: %s",
        Compat.ExecutorName,
        Compat.IsMobile and "Mobile (Android/Touch)" or "Desktop"
    ))
    table.insert(parts, string.format(
        "JOGO: %s | PlaceId: %d | Jogadores: %d",
        Spy.GameName, Spy.PlaceId, #Players:GetPlayers()
    ))

    pcall(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            table.insert(parts, string.format("Posição LocalPlayer: (%.1f, %.1f, %.1f)", root.Position.X, root.Position.Y, root.Position.Z))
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

    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            local stats = {}
            for _, v in ipairs(ls:GetChildren()) do
                if v:IsA("ValueBase") then table.insert(stats, v.Name .. "=" .. tostring(v.Value)) end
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
    linesPerChunk = linesPerChunk or 80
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
-- 4. MODELOS GRÁTIS & CLIENTE IA (COM AUTO-COSTURA SILENCIOSA)
-- =========================================================================
local ModelManager = {
    Models = {
        TokenHarbor = { "deepseek-v4.1-flash:free", "qwen3.8-27b:free" },
        OpenRouter = { "openrouter/free", "meta-llama/llama-3.2-3b-instruct:free", "deepseek/deepseek-chat:free" }
    },
    Fetching = { TokenHarbor = false, OpenRouter = false },
    OnModelsUpdated = nil
}

local function isFreeModelEntry(modelObj)
    local id = tostring(modelObj.id or "")
    if id == "" then return false end
    if id:sub(-5) == ":free" or id == "openrouter/free" then return true end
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

        local loaded = {}
        if res and res.StatusCode == 200 and res.Body then
            local ok, decoded = pcall(function() return HttpService:JSONDecode(res.Body) end)
            if ok and typeof(decoded) == "table" and typeof(decoded.data) == "table" then
                for _, m in ipairs(decoded.data) do
                    if typeof(m) == "table" and m.id then
                        if (not Config.OnlyFreeModels) or isFreeModelEntry(m) then
                            table.insert(loaded, m.id)
                        end
                    end
                end
                table.sort(loaded)
            end
        end

        if #loaded > 0 then
            ModelManager.Models[provider] = loaded
            if Config.CurrentProvider == provider then
                local found = false
                for _, id in ipairs(loaded) do
                    if id == Config.CurrentModel then found = true break end
                end
                if not found then Config.CurrentModel = loaded[1] end
            end
        end

        ModelManager.Fetching[provider] = false
        if ModelManager.OnModelsUpdated then pcall(ModelManager.OnModelsUpdated, provider, #loaded, err) end
        if callback then pcall(callback, ModelManager.Models[provider]) end
    end)
end

local AIClient = {}

local function postChatCompletion(messages, maxTokens)
    local isTH = (Config.CurrentProvider == "TokenHarbor")
    local url = isTH and Config.TokenHarborUrl or Config.OpenRouterUrl
    local key = isTH and Config.TokenHarborKey or Config.OpenRouterKey

    local headers = {
        ["Content-Type"] = "application/json",
        ["Authorization"] = "Bearer " .. key
    }
    if not isTH then
        headers["HTTP-Referer"] = "https://roblox.com"
        headers["X-Title"] = "Universal Executor AI"
    end

    local payload = {
        model = Config.CurrentModel,
        messages = messages,
        temperature = Config.Temperature
    }
    if maxTokens then
        payload.max_tokens = maxTokens
    end

    local res, reqErr = Compat.SafeRequest({
        Url = url,
        Method = "POST",
        Headers = headers,
        Body = HttpService:JSONEncode(payload)
    })

    if not res then
        return false, "Falha de rede: " .. tostring(reqErr), false
    end

    if res.StatusCode ~= 200 then
        local detail = ""
        pcall(function()
            local errJson = HttpService:JSONDecode(res.Body)
            if errJson and errJson.error and errJson.error.message then
                detail = " — " .. tostring(errJson.error.message)
            end
        end)
        return false, string.format("Erro HTTP %d%s", tonumber(res.StatusCode) or 0, detail), false
    end

    local ok, decoded = pcall(function() return HttpService:JSONDecode(res.Body) end)
    if ok and decoded and decoded.choices and decoded.choices[1] and decoded.choices[1].message then
        local choice = decoded.choices[1]
        return true, tostring(choice.message.content or ""), (choice.finish_reason == "length")
    end

    return false, "Resposta inválida da API.", false
end

-- Envia sem limite artificial e costura automaticamente caso o provedor corte por length
function AIClient.SendComplete(messages, onProgress, callback)
    task.spawn(function()
        local ok, fullReply, truncated = postChatCompletion(messages, nil)
        if not ok then
            callback(false, fullReply)
            return
        end

        local continuations = 0
        local runningMsgs = {}
        for _, m in ipairs(messages) do
            table.insert(runningMsgs, { role = m.role, content = m.content })
        end

        while truncated and continuations < 2 do
            continuations += 1
            if onProgress then
                pcall(onProgress, string.format("⚡ Completando código automaticamente (%d/2)...", continuations))
            end
            table.insert(runningMsgs, { role = "assistant", content = fullReply })
            table.insert(runningMsgs, { role = "user", content = "Continue imediatamente de onde parou sem repetir nada anterior e feche os blocos normalmente." })

            local ok2, partReply, trunc2 = postChatCompletion(runningMsgs, nil)
            if not ok2 then break end
            fullReply = fullReply .. "\n" .. partReply
            truncated = trunc2
            task.wait(0.25)
        end

        callback(true, fullReply)
    end)
end

-- =========================================================================
-- 5. SYSTEM PROMPT (EXECUTOR CLIENT-SIDE UNIVERSAL — NUNCA ROBLOX STUDIO)
-- =========================================================================
local SYSTEM_PROMPT = [[Você é um Engenheiro Especialista em Luau para EXECUTORES CLIENT-SIDE de Roblox (como Delta, Codex, Arceus X, Fluxus, Hydrogen, Solara, Wave, etc.).
ATENÇÃO CRÍTICA SOBRE O AMBIENTE:
1. Você NÃO está no Roblox Studio. O usuário está executando seus scripts ao vivo DENTRO DE UM EXECUTOR CLIENT-SIDE no jogo rodando no celular ou PC.
2. NUNCA crie scripts de servidor (ServerScriptService, ServerStorage, DataStoreService, Players.PlayerAdded para dar moedas/dados, nem instruções de "crie um Script no Workspace do Roblox Studio").
3. TODO código gerado deve rodar 100% no CLIENTE (`game:GetService("Players").LocalPlayer`) como um ÚNICO SCRIPT AUTÔNOMO pronto para rodar via loadstring.
4. COMPATIBILIDADE UNIVERSAL EM QUALQUER EXECUTOR:
   - Sempre proteja chamadas com `pcall`.
   - Para UIs, tente `CoreGui` dentro de `pcall` e faça fallback seguro para `LocalPlayer:WaitForChild("PlayerGui")`.
   - Use `UserInputService` para suportar toque mobile (Android/Delta) e mouse sem depender de `Draggable` legado.
   - Nunca dependa de funções exclusivas de um único executor sem checar antes (`typeof(...) == "function"`).
   - Use os nomes e caminhos reais de `RemoteEvent`, `RemoteFunction`, `ProximityPrompt`, `Workspace` e `ReplicatedStorage` coletados pelo SPY.
5. ENTREGA COMPLETA DE UMA SÓ VEZ:
   - Entregue o script 100% completo em uma única resposta.
   - NUNCA abrevie, NUNCA coloque `-- coloque o resto aqui` e NUNCA peça para continuar.
   - Envolva o código completo em um bloco markdown ```lua ... ```.
   - Responda sempre em Português.]]

local ChatManager = {
    Chats = {},
    ActiveChatId = nil
}

function ChatManager.SaveToDisk()
    Compat.SaveJSON(SAVE_FILE, {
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
    })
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

function ChatManager.ClearActiveChat()
    local c = ChatManager.GetActiveChat()
    if c then
        c.Messages = { { role = "system", content = SYSTEM_PROMPT } }
        c.Title = "Novo Chat"
        ChatManager.SaveToDisk()
    end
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
            for _, c in ipairs(saved.Chats) do
                if c.Messages and c.Messages[1] and c.Messages[1].role == "system" then
                    c.Messages[1].content = SYSTEM_PROMPT
                end
            end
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
-- 6. UTILITÁRIOS DE DESIGN & ARRASTE TOTAL DA UI
-- =========================================================================
local THEME = {
    Bg = Color3.fromRGB(11, 14, 20),
    Sidebar = Color3.fromRGB(16, 20, 29),
    Card = Color3.fromRGB(24, 30, 44),
    CardHover = Color3.fromRGB(33, 41, 60),
    UserBubble = Color3.fromRGB(30, 41, 74),
    AiBubble = Color3.fromRGB(19, 24, 35),
    CodeBg = Color3.fromRGB(8, 10, 15),
    Accent = Color3.fromRGB(16, 185, 129),
    AccentBlue = Color3.fromRGB(59, 130, 246),
    Text = Color3.fromRGB(241, 245, 249),
    Muted = Color3.fromRGB(148, 163, 184),
    Border = Color3.fromRGB(45, 55, 78)
}

local function addCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
    return c
end

local function addStroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.35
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

-- Sistema inteligente que torna TODA a UI arrastável sem atrapalhar Scroll nem TextBox
local blockDragUntil = 0
local function registerDragBlocker(guiObj)
    trackConn(guiObj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            blockDragUntil = os.clock() + 0.12
        end
    end))
end

local function makeWindowMovable(surface, targetFrame, checkBlocker)
    local tracking = false
    local moving = false
    local dragStart, startPos

    trackConn(surface.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if checkBlocker and os.clock() < blockDragUntil then
                return
            end
            tracking = true
            moving = false
            dragStart = input.Position
            startPos = targetFrame.Position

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

    trackConn(UserInputService.InputChanged:Connect(function(input)
        if tracking and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if not moving and delta.Magnitude > 6 then
                moving = true
            end
            if moving then
                targetFrame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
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
-- 7. INTERFACE MOBILE REDESIGNADA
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

    -- Ajuste responsivo automático para qualquer tela Android/PC
    local uiScale = Instance.new("UIScale", screenGui)
    local function updateScale()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local sx = (vp.X * 0.94) / 730
        local sy = (vp.Y * 0.90) / 410
        uiScale.Scale = math.clamp(math.min(sx, sy), 0.52, 1.15)
    end
    updateScale()
    if Workspace.CurrentCamera then
        trackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
    end

    -- Pílula Flutuante (Minimizada e 100% móvel)
    local miniPill = Instance.new("TextButton", screenGui)
    miniPill.Size = UDim2.new(0, 126, 0, 38)
    miniPill.Position = UDim2.new(0, 20, 0, 20)
    miniPill.BackgroundColor3 = THEME.Sidebar
    miniPill.TextColor3 = THEME.Text
    miniPill.Font = Enum.Font.GothamBold
    miniPill.TextSize = 12
    miniPill.Text = "⚡ Executor AI"
    miniPill.Visible = false
    addCorner(miniPill, 19)
    addStroke(miniPill, THEME.Accent, 1.5, 0.1)
    addGradient(miniPill, Color3.fromRGB(22, 32, 48), Color3.fromRGB(14, 18, 28), 45)
    makeWindowMovable(miniPill, miniPill, false)

    -- Janela Principal (Toda a UI é móvel!)
    local mainFrame = Instance.new("Frame", screenGui)
    mainFrame.Size = UDim2.new(0, 730, 0, 410)
    mainFrame.Position = UDim2.new(0.5, -365, 0.5, -205)
    mainFrame.BackgroundColor3 = THEME.Bg
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    addCorner(mainFrame, 14)
    addStroke(mainFrame, THEME.Border, 1.3, 0.2)
    makeWindowMovable(mainFrame, mainFrame, true)

    -- ---------------------------------------------------------------------
    -- SIDEBAR (ESQUERDA)
    -- ---------------------------------------------------------------------
    local sidebar = Instance.new("Frame", mainFrame)
    sidebar.Size = UDim2.new(0, 184, 1, 0)
    sidebar.BackgroundColor3 = THEME.Sidebar
    sidebar.BorderSizePixel = 0
    addGradient(sidebar, Color3.fromRGB(19, 24, 36), Color3.fromRGB(13, 17, 25), 180)

    local sbBorder = Instance.new("Frame", sidebar)
    sbBorder.Size = UDim2.new(0, 1, 1, 0)
    sbBorder.Position = UDim2.new(1, -1, 0, 0)
    sbBorder.BackgroundColor3 = THEME.Border
    sbBorder.BackgroundTransparency = 0.4
    sbBorder.BorderSizePixel = 0

    local brandLbl = Instance.new("TextLabel", sidebar)
    brandLbl.Size = UDim2.new(1, -16, 0, 24)
    brandLbl.Position = UDim2.new(0, 12, 0, 8)
    brandLbl.BackgroundTransparency = 1
    brandLbl.TextColor3 = THEME.Text
    brandLbl.Font = Enum.Font.GothamBold
    brandLbl.TextSize = 13
    brandLbl.TextXAlignment = Enum.TextXAlignment.Left
    brandLbl.Text = "⚡ EXECUTOR AI"

    local execBadge = Instance.new("TextLabel", sidebar)
    execBadge.Size = UDim2.new(1, -16, 0, 14)
    execBadge.Position = UDim2.new(0, 12, 0, 29)
    execBadge.BackgroundTransparency = 1
    execBadge.TextColor3 = THEME.Accent
    execBadge.Font = Enum.Font.Code
    execBadge.TextSize = 10
    execBadge.TextXAlignment = Enum.TextXAlignment.Left
    execBadge.TextTruncate = Enum.TextTruncate.AtEnd
    execBadge.Text = "● " .. Compat.ExecutorName

    local newChatBtn = Instance.new("TextButton", sidebar)
    newChatBtn.Size = UDim2.new(1, -20, 0, 34)
    newChatBtn.Position = UDim2.new(0, 10, 0, 50)
    newChatBtn.BackgroundColor3 = THEME.Accent
    newChatBtn.TextColor3 = Color3.fromRGB(8, 22, 16)
    newChatBtn.Font = Enum.Font.GothamBold
    newChatBtn.TextSize = 12
    newChatBtn.Text = "+ Novo Chat"
    addCorner(newChatBtn, 8)
    addGradient(newChatBtn, Color3.fromRGB(20, 210, 145), Color3.fromRGB(12, 165, 115), 90)

    local historyScroll = Instance.new("ScrollingFrame", sidebar)
    historyScroll.Size = UDim2.new(1, -12, 1, -176)
    historyScroll.Position = UDim2.new(0, 6, 0, 92)
    historyScroll.BackgroundTransparency = 1
    historyScroll.BorderSizePixel = 0
    historyScroll.ScrollBarThickness = 3
    historyScroll.ScrollBarImageColor3 = THEME.Border
    historyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    historyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    registerDragBlocker(historyScroll)

    local historyLayout = Instance.new("UIListLayout", historyScroll)
    historyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    historyLayout.Padding = UDim.new(0, 5)

    local navHolder = Instance.new("Frame", sidebar)
    navHolder.Size = UDim2.new(1, -16, 0, 74)
    navHolder.Position = UDim2.new(0, 8, 1, -80)
    navHolder.BackgroundTransparency = 1

    local navSpyBtn = Instance.new("TextButton", navHolder)
    navSpyBtn.Size = UDim2.new(1, 0, 0, 33)
    navSpyBtn.BackgroundColor3 = THEME.Card
    navSpyBtn.TextColor3 = THEME.Text
    navSpyBtn.Font = Enum.Font.GothamSemibold
    navSpyBtn.TextSize = 11
    navSpyBtn.Text = "📡 Inspetor SPY"
    addCorner(navSpyBtn, 7)
    addStroke(navSpyBtn, THEME.Border, 1, 0.4)

    local navCfgBtn = Instance.new("TextButton", navHolder)
    navCfgBtn.Size = UDim2.new(1, 0, 0, 33)
    navCfgBtn.Position = UDim2.new(0, 0, 0, 39)
    navCfgBtn.BackgroundColor3 = THEME.Card
    navCfgBtn.TextColor3 = THEME.Text
    navCfgBtn.Font = Enum.Font.GothamSemibold
    navCfgBtn.TextSize = 11
    navCfgBtn.Text = "⚙ Config & APIs"
    addCorner(navCfgBtn, 7)
    addStroke(navCfgBtn, THEME.Border, 1, 0.4)

    -- ---------------------------------------------------------------------
    -- ÁREA PRINCIPAL (DIREITA)
    -- ---------------------------------------------------------------------
    local rightArea = Instance.new("Frame", mainFrame)
    rightArea.Size = UDim2.new(1, -184, 1, 0)
    rightArea.Position = UDim2.new(0, 184, 0, 0)
    rightArea.BackgroundTransparency = 1

    local topBar = Instance.new("Frame", rightArea)
    topBar.Size = UDim2.new(1, 0, 0, 44)
    topBar.BackgroundColor3 = THEME.Sidebar
    topBar.BorderSizePixel = 0

    local tbBorder = Instance.new("Frame", topBar)
    tbBorder.Size = UDim2.new(1, 0, 0, 1)
    tbBorder.Position = UDim2.new(0, 0, 1, -1)
    tbBorder.BackgroundColor3 = THEME.Border
    tbBorder.BackgroundTransparency = 0.4
    tbBorder.BorderSizePixel = 0

    local toggleSbBtn = Instance.new("TextButton", topBar)
    toggleSbBtn.Size = UDim2.new(0, 32, 0, 30)
    toggleSbBtn.Position = UDim2.new(0, 8, 0, 7)
    toggleSbBtn.BackgroundColor3 = THEME.Card
    toggleSbBtn.TextColor3 = THEME.Text
    toggleSbBtn.Font = Enum.Font.GothamBold
    toggleSbBtn.TextSize = 14
    toggleSbBtn.Text = "☰"
    addCorner(toggleSbBtn, 7)

    local providerBtn = Instance.new("TextButton", topBar)
    providerBtn.Size = UDim2.new(0, 96, 0, 30)
    providerBtn.Position = UDim2.new(0, 45, 0, 7)
    providerBtn.BackgroundColor3 = THEME.AccentBlue
    providerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    providerBtn.Font = Enum.Font.GothamBold
    providerBtn.TextSize = 11
    providerBtn.Text = Config.CurrentProvider
    addCorner(providerBtn, 7)
    addGradient(providerBtn, Color3.fromRGB(70, 140, 250), Color3.fromRGB(50, 100, 220), 90)

    local modelBtn = Instance.new("TextButton", topBar)
    modelBtn.Size = UDim2.new(0, 194, 0, 30)
    modelBtn.Position = UDim2.new(0, 146, 0, 7)
    modelBtn.BackgroundColor3 = THEME.Card
    modelBtn.TextColor3 = THEME.Accent
    modelBtn.Font = Enum.Font.Code
    modelBtn.TextSize = 10
    modelBtn.TextTruncate = Enum.TextTruncate.AtEnd
    modelBtn.Text = " " .. Config.CurrentModel .. " ▾"
    addCorner(modelBtn, 7)
    addStroke(modelBtn, THEME.Border, 1, 0.35)

    local spyBadge = Instance.new("TextButton", topBar)
    spyBadge.Size = UDim2.new(0, 76, 0, 30)
    spyBadge.Position = UDim2.new(1, -184, 0, 7)
    spyBadge.BackgroundColor3 = Color3.fromRGB(16, 44, 34)
    spyBadge.TextColor3 = THEME.Accent
    spyBadge.Font = Enum.Font.GothamBold
    spyBadge.TextSize = 10
    spyBadge.Text = "● SPY: 0"
    addCorner(spyBadge, 7)
    addStroke(spyBadge, THEME.Accent, 1, 0.5)

    local clearChatBtn = Instance.new("TextButton", topBar)
    clearChatBtn.Size = UDim2.new(0, 30, 0, 30)
    clearChatBtn.Position = UDim2.new(1, -102, 0, 7)
    clearChatBtn.BackgroundColor3 = THEME.Card
    clearChatBtn.TextColor3 = THEME.Muted
    clearChatBtn.Font = Enum.Font.GothamBold
    clearChatBtn.TextSize = 12
    clearChatBtn.Text = "🗑"
    addCorner(clearChatBtn, 7)

    local minBtn = Instance.new("TextButton", topBar)
    minBtn.Size = UDim2.new(0, 30, 0, 30)
    minBtn.Position = UDim2.new(1, -68, 0, 7)
    minBtn.BackgroundColor3 = THEME.Card
    minBtn.TextColor3 = THEME.Text
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 13
    minBtn.Text = "—"
    addCorner(minBtn, 7)

    local closeBtn = Instance.new("TextButton", topBar)
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -34, 0, 7)
    closeBtn.BackgroundColor3 = Color3.fromRGB(95, 32, 38)
    closeBtn.TextColor3 = Color3.fromRGB(255, 215, 215)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.Text = "✕"
    addCorner(closeBtn, 7)

    local viewHolder = Instance.new("Frame", rightArea)
    viewHolder.Size = UDim2.new(1, 0, 1, -44)
    viewHolder.Position = UDim2.new(0, 0, 0, 44)
    viewHolder.BackgroundTransparency = 1

    -- =====================================================================
    -- VIEW 1: CHAT PRINCIPAL
    -- =====================================================================
    local chatView = Instance.new("Frame", viewHolder)
    chatView.Size = UDim2.new(1, 0, 1, 0)
    chatView.BackgroundTransparency = 1

    local msgScroll = Instance.new("ScrollingFrame", chatView)
    msgScroll.Size = UDim2.new(1, -16, 1, -84)
    msgScroll.Position = UDim2.new(0, 8, 0, 6)
    msgScroll.BackgroundTransparency = 1
    msgScroll.BorderSizePixel = 0
    msgScroll.ScrollBarThickness = 4
    msgScroll.ScrollBarImageColor3 = THEME.Border
    msgScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    msgScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    registerDragBlocker(msgScroll)

    local msgLayout = Instance.new("UIListLayout", msgScroll)
    msgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    msgLayout.Padding = UDim.new(0, 10)

    local statusLbl = Instance.new("TextLabel", chatView)
    statusLbl.Size = UDim2.new(1, -20, 0, 18)
    statusLbl.Position = UDim2.new(0, 10, 1, -74)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = THEME.Muted
    statusLbl.Font = Enum.Font.GothamMedium
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Text = "Pronto • Jogo: " .. Spy.GameName .. " (" .. Compat.ExecutorName .. ")"

    local inputBar = Instance.new("Frame", chatView)
    inputBar.Size = UDim2.new(1, -16, 0, 46)
    inputBar.Position = UDim2.new(0, 8, 1, -54)
    inputBar.BackgroundColor3 = THEME.Card
    addCorner(inputBar, 10)
    addStroke(inputBar, THEME.Border, 1, 0.25)

    local deepToggleBtn = Instance.new("TextButton", inputBar)
    deepToggleBtn.Size = UDim2.new(0, 68, 0, 32)
    deepToggleBtn.Position = UDim2.new(0, 7, 0, 7)
    deepToggleBtn.BackgroundColor3 = Config.ChunkedDeepRead and Color3.fromRGB(20, 58, 44) or THEME.CardHover
    deepToggleBtn.TextColor3 = Config.ChunkedDeepRead and THEME.Accent or THEME.Muted
    deepToggleBtn.Font = Enum.Font.GothamBold
    deepToggleBtn.TextSize = 10
    deepToggleBtn.Text = "🔬 Blocos"
    addCorner(deepToggleBtn, 7)

    local promptBox = Instance.new("TextBox", inputBar)
    promptBox.Size = UDim2.new(1, -130, 1, -8)
    promptBox.Position = UDim2.new(0, 82, 0, 4)
    promptBox.BackgroundTransparency = 1
    promptBox.TextColor3 = THEME.Text
    promptBox.PlaceholderColor3 = THEME.Muted
    promptBox.PlaceholderText = "Peça um script completo para seu executor..."
    promptBox.Text = ""
    promptBox.TextSize = 12
    promptBox.Font = Enum.Font.Gotham
    promptBox.TextXAlignment = Enum.TextXAlignment.Left
    promptBox.ClearTextOnFocus = false
    registerDragBlocker(promptBox)

    local sendBtn = Instance.new("TextButton", inputBar)
    sendBtn.Size = UDim2.new(0, 38, 0, 34)
    sendBtn.Position = UDim2.new(1, -44, 0, 6)
    sendBtn.BackgroundColor3 = THEME.Accent
    sendBtn.TextColor3 = Color3.fromRGB(8, 22, 16)
    sendBtn.Font = Enum.Font.GothamBold
    sendBtn.TextSize = 15
    sendBtn.Text = "➤"
    addCorner(sendBtn, 8)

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
    spySearchBox.Size = UDim2.new(1, -212, 0, 32)
    spySearchBox.Position = UDim2.new(0, 0, 0, 2)
    spySearchBox.BackgroundColor3 = THEME.Card
    spySearchBox.TextColor3 = THEME.Text
    spySearchBox.PlaceholderColor3 = THEME.Muted
    spySearchBox.PlaceholderText = "🔍 Filtrar RemoteEvent, Prompt, Caminho..."
    spySearchBox.Text = ""
    spySearchBox.TextSize = 11
    spySearchBox.Font = Enum.Font.Gotham
    spySearchBox.ClearTextOnFocus = false
    addCorner(spySearchBox, 7)
    addStroke(spySearchBox, THEME.Border, 1, 0.3)
    registerDragBlocker(spySearchBox)

    local rescanBtn = Instance.new("TextButton", spyHeader)
    rescanBtn.Size = UDim2.new(0, 96, 0, 32)
    rescanBtn.Position = UDim2.new(1, -204, 0, 2)
    rescanBtn.BackgroundColor3 = THEME.AccentBlue
    rescanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    rescanBtn.Font = Enum.Font.GothamBold
    rescanBtn.TextSize = 11
    rescanBtn.Text = "↻ Re-escanear"
    addCorner(rescanBtn, 7)

    local liveBtn = Instance.new("TextButton", spyHeader)
    liveBtn.Size = UDim2.new(0, 102, 0, 32)
    liveBtn.Position = UDim2.new(1, -102, 0, 2)
    liveBtn.BackgroundColor3 = Config.LiveSpyEnabled and THEME.Accent or THEME.Card
    liveBtn.TextColor3 = Config.LiveSpyEnabled and Color3.fromRGB(8, 22, 16) or THEME.Text
    liveBtn.Font = Enum.Font.GothamBold
    liveBtn.TextSize = 11
    liveBtn.Text = Config.LiveSpyEnabled and "● Ao Vivo: ON" or "○ Ao Vivo: OFF"
    addCorner(liveBtn, 7)

    local spyListScroll = Instance.new("ScrollingFrame", spyView)
    spyListScroll.Size = UDim2.new(1, -16, 1, -54)
    spyListScroll.Position = UDim2.new(0, 8, 0, 48)
    spyListScroll.BackgroundColor3 = THEME.CodeBg
    spyListScroll.BorderSizePixel = 0
    spyListScroll.ScrollBarThickness = 4
    spyListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    spyListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    addCorner(spyListScroll, 8)
    addStroke(spyListScroll, THEME.Border, 1, 0.35)
    registerDragBlocker(spyListScroll)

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
    registerDragBlocker(cfgView)

    local cfgLayout = Instance.new("UIListLayout", cfgView)
    cfgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cfgLayout.Padding = UDim.new(0, 8)

    local function createConfigField(labelTxt, initialVal)
        local boxHolder = Instance.new("Frame", cfgView)
        boxHolder.Size = UDim2.new(1, -8, 0, 54)
        boxHolder.BackgroundColor3 = THEME.Card
        addCorner(boxHolder, 8)
        addStroke(boxHolder, THEME.Border, 1, 0.4)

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
        tb.Size = UDim2.new(1, -20, 0, 25)
        tb.Position = UDim2.new(0, 10, 0, 23)
        tb.BackgroundColor3 = THEME.CodeBg
        tb.TextColor3 = THEME.Text
        tb.Font = Enum.Font.Code
        tb.TextSize = 10
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.TextTruncate = Enum.TextTruncate.AtEnd
        tb.ClearTextOnFocus = false
        tb.Text = initialVal
        addCorner(tb, 5)
        registerDragBlocker(tb)
        return tb
    end

    local thKeyBox = createConfigField("TokenHarbor API Key", Config.TokenHarborKey)
    local orKeyBox = createConfigField("OpenRouter API Key", Config.OpenRouterKey)

    local cfgActions = Instance.new("Frame", cfgView)
    cfgActions.Size = UDim2.new(1, -8, 0, 38)
    cfgActions.BackgroundTransparency = 1

    local freeFilterBtn = Instance.new("TextButton", cfgActions)
    freeFilterBtn.Size = UDim2.new(0, 190, 0, 34)
    freeFilterBtn.BackgroundColor3 = Config.OnlyFreeModels and THEME.AccentBlue or THEME.Card
    freeFilterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    freeFilterBtn.Font = Enum.Font.GothamBold
    freeFilterBtn.TextSize = 11
    freeFilterBtn.Text = Config.OnlyFreeModels and "✓ Só Modelos Grátis" or "Todos os Modelos"
    addCorner(freeFilterBtn, 7)

    local saveCfgBtn = Instance.new("TextButton", cfgActions)
    saveCfgBtn.Size = UDim2.new(0, 170, 0, 34)
    saveCfgBtn.Position = UDim2.new(0, 198, 0, 0)
    saveCfgBtn.BackgroundColor3 = THEME.Accent
    saveCfgBtn.TextColor3 = Color3.fromRGB(8, 22, 16)
    saveCfgBtn.Font = Enum.Font.GothamBold
    saveCfgBtn.TextSize = 11
    saveCfgBtn.Text = "💾 Salvar & Atualizar"
    addCorner(saveCfgBtn, 7)

    -- =====================================================================
    -- DROPDOWN FLUTUANTE DE MODELOS
    -- =====================================================================
    local modelDropdown = Instance.new("Frame", mainFrame)
    modelDropdown.Size = UDim2.new(0, 300, 0, 245)
    modelDropdown.Position = UDim2.new(0, 326, 0, 48)
    modelDropdown.BackgroundColor3 = THEME.Sidebar
    modelDropdown.Visible = false
    modelDropdown.ZIndex = 20
    addCorner(modelDropdown, 10)
    addStroke(modelDropdown, THEME.Accent, 1.3, 0.2)

    local mdHeader = Instance.new("Frame", modelDropdown)
    mdHeader.Size = UDim2.new(1, 0, 0, 36)
    mdHeader.BackgroundTransparency = 1
    mdHeader.ZIndex = 21

    local mdSearch = Instance.new("TextBox", mdHeader)
    mdSearch.Size = UDim2.new(1, -46, 0, 28)
    mdSearch.Position = UDim2.new(0, 6, 0, 4)
    mdSearch.BackgroundColor3 = THEME.CodeBg
    mdSearch.TextColor3 = THEME.Text
    mdSearch.PlaceholderColor3 = THEME.Muted
    mdSearch.PlaceholderText = "🔍 Buscar modelo..."
    mdSearch.Text = ""
    mdSearch.TextSize = 11
    mdSearch.Font = Enum.Font.Gotham
    mdSearch.ZIndex = 21
    addCorner(mdSearch, 6)
    registerDragBlocker(mdSearch)

    local mdRefresh = Instance.new("TextButton", mdHeader)
    mdRefresh.Size = UDim2.new(0, 32, 0, 28)
    mdRefresh.Position = UDim2.new(1, -36, 0, 4)
    mdRefresh.BackgroundColor3 = THEME.CardHover
    mdRefresh.TextColor3 = THEME.Accent
    mdRefresh.Font = Enum.Font.GothamBold
    mdRefresh.TextSize = 14
    mdRefresh.Text = "↻"
    mdRefresh.ZIndex = 21
    addCorner(mdRefresh, 6)

    local mdScroll = Instance.new("ScrollingFrame", modelDropdown)
    mdScroll.Size = UDim2.new(1, -10, 1, -42)
    mdScroll.Position = UDim2.new(0, 5, 0, 38)
    mdScroll.BackgroundTransparency = 1
    mdScroll.BorderSizePixel = 0
    mdScroll.ScrollBarThickness = 4
    mdScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    mdScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    mdScroll.ZIndex = 21
    registerDragBlocker(mdScroll)

    local mdLayout = Instance.new("UIListLayout", mdScroll)
    mdLayout.SortOrder = Enum.SortOrder.LayoutOrder
    mdLayout.Padding = UDim.new(0, 4)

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
                item.Size = UDim2.new(1, -4, 0, 28)
                item.BackgroundColor3 = (modelId == Config.CurrentModel) and Color3.fromRGB(20, 58, 44) or THEME.Card
                item.TextColor3 = (modelId == Config.CurrentModel) and THEME.Accent or THEME.Text
                item.Font = Enum.Font.Code
                item.TextSize = 10
                item.TextXAlignment = Enum.TextXAlignment.Left
                item.TextTruncate = Enum.TextTruncate.AtEnd
                item.Text = "  " .. modelId
                item.ZIndex = 22
                addCorner(item, 5)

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
                if shown > 120 then break end

                local row = Instance.new("TextButton", spyListScroll)
                row.Size = UDim2.new(1, -8, 0, 28)
                row.BackgroundColor3 = THEME.Card
                row.TextColor3 = entry.live and THEME.Accent or THEME.Text
                row.Font = Enum.Font.Code
                row.TextSize = 10
                row.TextXAlignment = Enum.TextXAlignment.Left
                row.TextTruncate = Enum.TextTruncate.AtEnd
                row.Text = string.format(" [%s] %s", entry.kind, entry.path)
                addCorner(row, 5)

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
        feedbackBtn.Text = "Rodando..."
        task.spawn(function()
            local fn, compileErr = Compat.LoadstringFn(code)
            if not fn then
                feedbackBtn.Text = "Erro Sintaxe"
                statusLbl.Text = "❌ Erro de sintaxe: " .. tostring(compileErr)
                task.wait(2.2)
                feedbackBtn.Text = "▶ Executar"
                return
            end
            local ok, runErr = pcall(fn)
            if ok then
                feedbackBtn.Text = "✓ Rodou!"
                statusLbl.Text = "✓ Script executado com sucesso no cliente (" .. Compat.ExecutorName .. ")."
            else
                feedbackBtn.Text = "Erro Exec."
                statusLbl.Text = "❌ Erro ao executar: " .. tostring(runErr)
            end
            task.wait(2.2)
            feedbackBtn.Text = "▶ Executar"
        end)
    end

    renderMessages = function()
        for _, c in ipairs(msgScroll:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end

        local chat = ChatManager.GetActiveChat()
        if not chat then return end

        for _, msg in ipairs(chat.Messages) do
            if msg.role ~= "system" then
                local isUser = (msg.role == "user")
                local bubble = Instance.new("Frame", msgScroll)
                bubble.Size = UDim2.new(1, -8, 0, 0)
                bubble.AutomaticSize = Enum.AutomaticSize.Y
                bubble.BackgroundColor3 = isUser and THEME.UserBubble or THEME.AiBubble
                addCorner(bubble, 10)
                addStroke(bubble, isUser and THEME.AccentBlue or THEME.Border, 1, 0.3)

                local bPad = Instance.new("UIPadding", bubble)
                bPad.PaddingTop = UDim.new(0, 9)
                bPad.PaddingBottom = UDim.new(0, 9)
                bPad.PaddingLeft = UDim.new(0, 11)
                bPad.PaddingRight = UDim.new(0, 11)

                local bLayout = Instance.new("UIListLayout", bubble)
                bLayout.SortOrder = Enum.SortOrder.LayoutOrder
                bLayout.Padding = UDim.new(0, 6)

                local roleHdr = Instance.new("TextLabel", bubble)
                roleHdr.Size = UDim2.new(1, 0, 0, 16)
                roleHdr.BackgroundTransparency = 1
                roleHdr.TextColor3 = isUser and Color3.fromRGB(147, 197, 253) or THEME.Accent
                roleHdr.Font = Enum.Font.GothamBold
                roleHdr.TextSize = 11
                roleHdr.TextXAlignment = Enum.TextXAlignment.Left
                roleHdr.Text = isUser and "👤 Você" or ("⚡ " .. (msg.model or Config.CurrentModel))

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
                        local lineCount = 1
                        for _ in seg.content:gmatch("\n") do lineCount += 1 end

                        local codeCard = Instance.new("Frame", bubble)
                        codeCard.Size = UDim2.new(1, 0, 0, 0)
                        codeCard.AutomaticSize = Enum.AutomaticSize.Y
                        codeCard.BackgroundColor3 = THEME.CodeBg
                        addCorner(codeCard, 8)
                        addStroke(codeCard, THEME.Border, 1, 0.25)

                        local ccLayout = Instance.new("UIListLayout", codeCard)
                        ccLayout.SortOrder = Enum.SortOrder.LayoutOrder

                        local ccBar = Instance.new("Frame", codeCard)
                        ccBar.Size = UDim2.new(1, 0, 0, 32)
                        ccBar.BackgroundColor3 = THEME.Sidebar
                        addCorner(ccBar, 8)

                        local langLbl = Instance.new("TextLabel", ccBar)
                        langLbl.Size = UDim2.new(0, 150, 1, 0)
                        langLbl.Position = UDim2.new(0, 10, 0, 0)
                        langLbl.BackgroundTransparency = 1
                        langLbl.TextColor3 = THEME.Muted
                        langLbl.Font = Enum.Font.Code
                        langLbl.TextSize = 10
                        langLbl.TextXAlignment = Enum.TextXAlignment.Left
                        langLbl.Text = string.format("%s • %d linhas", seg.lang or "luau", lineCount)

                        local copyBtn = Instance.new("TextButton", ccBar)
                        copyBtn.Size = UDim2.new(0, 78, 0, 22)
                        copyBtn.Position = UDim2.new(1, -170, 0, 5)
                        copyBtn.BackgroundColor3 = THEME.CardHover
                        copyBtn.TextColor3 = THEME.Text
                        copyBtn.Font = Enum.Font.GothamBold
                        copyBtn.TextSize = 10
                        copyBtn.Text = "📋 Copiar"
                        addCorner(copyBtn, 5)

                        local runBtn = Instance.new("TextButton", ccBar)
                        runBtn.Size = UDim2.new(0, 82, 0, 22)
                        runBtn.Position = UDim2.new(1, -86, 0, 5)
                        runBtn.BackgroundColor3 = THEME.Accent
                        runBtn.TextColor3 = Color3.fromRGB(8, 22, 16)
                        runBtn.Font = Enum.Font.GothamBold
                        runBtn.TextSize = 10
                        runBtn.Text = "▶ Executar"
                        addCorner(runBtn, 5)

                        local codeLbl = Instance.new("TextLabel", codeCard)
                        codeLbl.Size = UDim2.new(1, 0, 0, 0)
                        codeLbl.AutomaticSize = Enum.AutomaticSize.Y
                        codeLbl.BackgroundTransparency = 1
                        codeLbl.TextColor3 = Color3.fromRGB(185, 246, 210)
                        codeLbl.Font = Enum.Font.Code
                        codeLbl.TextSize = 11
                        codeLbl.TextWrapped = true
                        codeLbl.TextXAlignment = Enum.TextXAlignment.Left
                        codeLbl.TextYAlignment = Enum.TextYAlignment.Top
                        codeLbl.Text = seg.content

                        local cPad = Instance.new("UIPadding", codeLbl)
                        cPad.PaddingTop = UDim.new(0, 8)
                        cPad.PaddingBottom = UDim.new(0, 10)
                        cPad.PaddingLeft = UDim.new(0, 10)
                        cPad.PaddingRight = UDim.new(0, 10)

                        copyBtn.MouseButton1Click:Connect(function()
                            if Compat.Copy(seg.content) then
                                copyBtn.Text = "✓ Copiado!"
                                task.wait(1.5)
                                copyBtn.Text = "📋 Copiar"
                            else
                                copyBtn.Text = "Sem suporte"
                            end
                        end)

                        runBtn.MouseButton1Click:Connect(function()
                            executeCodeSnippet(seg.content, runBtn)
                        end)
                    end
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
            row.Size = UDim2.new(1, 0, 0, 34)
            row.BackgroundColor3 = isSel and THEME.CardHover or THEME.Card
            addCorner(row, 7)
            if isSel then addStroke(row, THEME.Accent, 1, 0.2) end

            local selBtn = Instance.new("TextButton", row)
            selBtn.Size = UDim2.new(1, -30, 1, 0)
            selBtn.BackgroundTransparency = 1
            selBtn.TextColor3 = isSel and THEME.Text or THEME.Muted
            selBtn.Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham
            selBtn.TextSize = 11
            selBtn.TextXAlignment = Enum.TextXAlignment.Left
            selBtn.TextTruncate = Enum.TextTruncate.AtEnd
            selBtn.Text = "  " .. chat.Title

            local delBtn = Instance.new("TextButton", row)
            delBtn.Size = UDim2.new(0, 24, 0, 24)
            delBtn.Position = UDim2.new(1, -28, 0, 5)
            delBtn.BackgroundColor3 = Color3.fromRGB(95, 32, 38)
            delBtn.TextColor3 = Color3.fromRGB(255, 215, 215)
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 10
            delBtn.Text = "✕"
            addCorner(delBtn, 5)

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
    -- ENVIO COMPLETO + AUTO-LEITURA DO SPY
    -- =====================================================================
    local function handleSend()
        if isBusy then return end
        local text = promptBox.Text:match("^%s*(.-)%s*$")
        if not text or text == "" then return end

        local chat = ChatManager.GetActiveChat()
        if not chat then return end

        promptBox.Text = ""
        isBusy = true

        if #chat.Messages <= 1 then
            chat.Title = (#text > 20) and (text:sub(1, 20) .. "...") or text
            refreshHistoryUI()
        end

        table.insert(chat.Messages, { role = "user", content = text })
        renderMessages()

        task.spawn(function()
            local snapshot = Spy.GetEnvironmentSnapshot()
            local chunks, totalLines = Spy.GetChunks(85)
            local compiledContext = ""

            if #chunks == 0 then
                compiledContext = snapshot .. "\n(Nenhum RemoteEvent ou objeto especial detectado no jogo ainda.)"
            elseif #chunks == 1 or not Config.ChunkedDeepRead then
                compiledContext = snapshot .. "\n\nObjetos/Remotes do SPY (" .. totalLines .. " linhas):\n" .. chunks[1]
            else
                local maxChunks = math.min(#chunks, 4)
                local summaries = {}
                for i = 1, maxChunks do
                    statusLbl.Text = string.format("📖 Analisando bloco %d/%d do SPY (%d linhas)...", i, maxChunks, totalLines)
                    local done, okRes, partSummary = false, false, ""
                    AIClient.SendComplete({
                        {
                            role = "system",
                            content = "Extraia de forma direta e curta apenas os caminhos de RemoteEvent, RemoteFunction, ProximityPrompt e objetos deste bloco relevantes para o pedido do usuário."
                        },
                        {
                            role = "user",
                            content = string.format("Pedido: %s\n\nBloco %d/%d:\n%s", text, i, maxChunks, chunks[i])
                        }
                    }, nil, function(ok, reply)
                        okRes = ok
                        partSummary = reply
                        done = true
                    end)
                    while not done do task.wait(0.08) end
                    if okRes then
                        table.insert(summaries, string.format("[Bloco %d/%d]:\n%s", i, maxChunks, partSummary))
                    end
                    task.wait(0.25)
                end
                compiledContext = snapshot .. "\n\nResumo completo dos " .. totalLines .. " itens do SPY:\n" .. table.concat(summaries, "\n\n")
            end

            statusLbl.Text = string.format("⏳ Criando script completo (%s • %s)...", Config.CurrentProvider, Config.CurrentModel)

            local apiMsgs = {}
            for i, m in ipairs(chat.Messages) do
                if i == #chat.Messages then
                    table.insert(apiMsgs, {
                        role = "user",
                        content = compiledContext .. "\n\n=== SOLICITAÇÃO DO USUÁRIO (SCRIPT EXECUTOR CLIENT-SIDE COMPLETO) ===\n" .. m.content
                    })
                else
                    table.insert(apiMsgs, { role = m.role, content = m.content })
                end
            end

            AIClient.SendComplete(apiMsgs, function(progressTxt)
                statusLbl.Text = progressTxt
            end, function(ok, reply)
                isBusy = false
                if ok then
                    table.insert(chat.Messages, {
                        role = "assistant",
                        content = reply,
                        model = Config.CurrentModel
                    })
                    statusLbl.Text = "✓ Completo • " .. Config.CurrentProvider .. " (" .. Config.CurrentModel .. ")"
                    ChatManager.SaveToDisk()
                    renderMessages()
                else
                    table.insert(chat.Messages, {
                        role = "assistant",
                        content = "❌ **Falha na API:** " .. tostring(reply),
                        model = Config.CurrentModel
                    })
                    statusLbl.Text = "❌ Erro na requisição"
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

    clearChatBtn.MouseButton1Click:Connect(function()
        if isBusy then return end
        ChatManager.ClearActiveChat()
        refreshHistoryUI()
        renderMessages()
        statusLbl.Text = "Chat limpo • Pronto"
    end)

    local sidebarOpen = true
    toggleSbBtn.MouseButton1Click:Connect(function()
        sidebarOpen = not sidebarOpen
        sidebar.Visible = sidebarOpen
        if sidebarOpen then
            rightArea.Size = UDim2.new(1, -184, 1, 0)
            rightArea.Position = UDim2.new(0, 184, 0, 0)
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
        deepToggleBtn.BackgroundColor3 = Config.ChunkedDeepRead and Color3.fromRGB(20, 58, 44) or THEME.CardHover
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
        liveBtn.TextColor3 = Config.LiveSpyEnabled and Color3.fromRGB(8, 22, 16) or THEME.Text
        liveBtn.Text = Config.LiveSpyEnabled and "● Ao Vivo: ON" or "○ Ao Vivo: OFF"
        ChatManager.SaveToDisk()
    end)

    freeFilterBtn.MouseButton1Click:Connect(function()
        Config.OnlyFreeModels = not Config.OnlyFreeModels
        freeFilterBtn.BackgroundColor3 = Config.OnlyFreeModels and THEME.AccentBlue or THEME.Card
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

    Spy.OnUpdate = renderSpyList
    ModelManager.OnModelsUpdated = function(provider, count)
        if provider == Config.CurrentProvider then
            modelBtn.Text = " " .. Config.CurrentModel .. " ▾"
            if modelDropdown.Visible then refreshModelDropdown() end
            statusLbl.Text = string.format("Pronto • %d modelos grátis (%s) • %s", count, provider, Compat.ExecutorName)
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
print("[Universal Executor AI v3] Carregado com sucesso em: " .. Compat.ExecutorName)
