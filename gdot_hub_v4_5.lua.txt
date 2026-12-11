--[======================================================================]--
--       GDOT HUB v4.5 // UNIVERSAL FE (R6/R15) & MOBILE SUITE            --
--[======================================================================]--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local MarketplaceService = game:GetService("MarketplaceService")
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local UI_NAME = "GdotHub_v4"
pcall(function()
	if CoreGui:FindFirstChild(UI_NAME) then CoreGui[UI_NAME]:Destroy() end
	if CoreGui:FindFirstChild(UI_NAME .. "_Loader") then CoreGui[UI_NAME .. "_Loader"]:Destroy() end
end)
pcall(function()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		if pg:FindFirstChild(UI_NAME) then pg[UI_NAME]:Destroy() end
		if pg:FindFirstChild(UI_NAME .. "_Loader") then pg[UI_NAME .. "_Loader"]:Destroy() end
	end
end)

-- =========================================================================
-- PALETA LUNAR & UTILITÁRIOS
-- =========================================================================
local T = {
	Bg        = Color3.fromRGB(10, 12, 18),
	Sidebar   = Color3.fromRGB(15, 18, 27),
	Surface   = Color3.fromRGB(22, 26, 38),
	SurfaceUp = Color3.fromRGB(32, 37, 53),
	Border    = Color3.fromRGB(50, 58, 82),
	Text      = Color3.fromRGB(244, 247, 255),
	Muted     = Color3.fromRGB(142, 155, 180),
	Moon      = Color3.fromRGB(238, 243, 255),
	Accent    = Color3.fromRGB(129, 140, 248),
	Cyan      = Color3.fromRGB(56, 189, 248),
	Green     = Color3.fromRGB(52, 211, 153),
	Yellow    = Color3.fromRGB(250, 204, 21),
	Red       = Color3.fromRGB(248, 113, 113)
}

local Connections = {}
local function track(conn)
	if conn then table.insert(Connections, conn) end
	return conn
end

local function addCorner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
	return c
end

local function addStroke(obj, color, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = color or T.Border
	s.Thickness = thick or 1
	s.Transparency = trans or 0.35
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

local function detectExecutor()
	local name = "Universal"
	pcall(function()
		if typeof(identifyexecutor) == "function" then
			local ex = identifyexecutor()
			if ex then name = tostring(ex) end
		elseif typeof(getexecutorname) == "function" then
			local ex = getexecutorname()
			if ex then name = tostring(ex) end
		end
	end)
	return name
end

local function getRigType()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.RigType == Enum.HumanoidRigType.R15 then
		return "R15"
	end
	return "R6"
end

local GameName = "Roblox"
pcall(function()
	local info = MarketplaceService:GetProductInfo(game.PlaceId)
	if info and info.Name then GameName = info.Name end
end)

-- =========================================================================
-- 1. TELA DE CARREGAMENTO CELESTIAL
-- =========================================================================
do
	local loaderGui = Instance.new("ScreenGui")
	loaderGui.Name = UI_NAME .. "_Loader"
	loaderGui.ResetOnSpawn = false
	loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local okC = pcall(function() loaderGui.Parent = CoreGui end)
	if not okC or not loaderGui.Parent then
		loaderGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	local card = Instance.new("Frame", loaderGui)
	card.Size = UDim2.new(0, 330, 0, 232)
	card.Position = UDim2.new(0.5, -165, 0.5, -116)
	card.BackgroundColor3 = T.Bg
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	addCorner(card, 20)
	addStroke(card, T.Accent, 1.5, 0.2)
	addGradient(card, Color3.fromRGB(22, 26, 44), Color3.fromRGB(9, 10, 16), 145)

	local stars = {}
	for _, sc in ipairs({
		{0.10, 0.12, 3}, {0.88, 0.14, 4}, {0.15, 0.42, 2}, {0.84, 0.38, 3},
		{0.25, 0.22, 2}, {0.74, 0.20, 3}, {0.08, 0.65, 3}, {0.91, 0.60, 2},
		{0.31, 0.48, 2}, {0.69, 0.49, 3}
	}) do
		local st = Instance.new("Frame", card)
		st.Size = UDim2.new(0, sc[3], 0, sc[3])
		st.Position = UDim2.new(sc[1], 0, sc[2], 0)
		st.BackgroundColor3 = T.Moon
		st.BorderSizePixel = 0
		addCorner(st, 99)
		table.insert(stars, st)
	end

	local moonStage = Instance.new("Frame", card)
	moonStage.Size = UDim2.new(0, 120, 0, 120)
	moonStage.Position = UDim2.new(0.5, -60, 0, 10)
	moonStage.BackgroundTransparency = 1

	local halos = {}
	for idx, size in ipairs({112, 92, 74}) do
		local h = Instance.new("Frame", moonStage)
		h.Size = UDim2.new(0, size, 0, size)
		h.Position = UDim2.new(0.5, -size/2, 0.5, -size/2)
		h.BackgroundColor3 = (idx == 3) and T.Moon or T.Accent
		h.BackgroundTransparency = 0.90 + (idx * 0.015)
		h.BorderSizePixel = 0
		addCorner(h, 99)
		table.insert(halos, h)
	end

	local orbit1 = Instance.new("Frame", moonStage)
	orbit1.Size = UDim2.new(0, 96, 0, 96)
	orbit1.Position = UDim2.new(0.5, -48, 0.5, -48)
	orbit1.BackgroundTransparency = 1
	addCorner(orbit1, 99)
	local o1Stroke = addStroke(orbit1, T.Accent, 1.5, 0.2)
	local o1Grad = Instance.new("UIGradient", o1Stroke)
	o1Grad.Color = ColorSequence.new(T.Moon, T.Accent)
	o1Grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0.65),
		NumberSequenceKeypoint.new(1, 1)
	})

	local sat1 = Instance.new("Frame", orbit1)
	sat1.Size = UDim2.new(0, 7, 0, 7)
	sat1.Position = UDim2.new(0.5, -3.5, 0, -3.5)
	sat1.BackgroundColor3 = T.Moon
	sat1.BorderSizePixel = 0
	addCorner(sat1, 99)

	local orbit2 = Instance.new("Frame", moonStage)
	orbit2.Size = UDim2.new(0, 74, 0, 74)
	orbit2.Position = UDim2.new(0.5, -37, 0.5, -37)
	orbit2.BackgroundTransparency = 1
	addCorner(orbit2, 99)
	local o2Stroke = addStroke(orbit2, T.Cyan, 1.2, 0.3)
	local o2Grad = Instance.new("UIGradient", o2Stroke)
	o2Grad.Color = ColorSequence.new(T.Cyan, T.Bg)
	o2Grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.55, 0.8),
		NumberSequenceKeypoint.new(1, 1)
	})

	local sat2 = Instance.new("Frame", orbit2)
	sat2.Size = UDim2.new(0, 5, 0, 5)
	sat2.Position = UDim2.new(0.5, -2.5, 1, -2.5)
	sat2.BackgroundColor3 = T.Cyan
	sat2.BorderSizePixel = 0
	addCorner(sat2, 99)

	local moonSpinner = Instance.new("Frame", moonStage)
	moonSpinner.Size = UDim2.new(0, 54, 0, 54)
	moonSpinner.Position = UDim2.new(0.5, -27, 0.5, -27)
	moonSpinner.BackgroundTransparency = 1

	local moonDisc = Instance.new("Frame", moonSpinner)
	moonDisc.Size = UDim2.new(0, 50, 0, 50)
	moonDisc.Position = UDim2.new(0.5, -25, 0.5, -25)
	moonDisc.BackgroundColor3 = T.Moon
	moonDisc.BorderSizePixel = 0
	moonDisc.ClipsDescendants = true
	addCorner(moonDisc, 99)
	addStroke(moonDisc, Color3.fromRGB(255, 255, 255), 1, 0.45)
	addGradient(moonDisc, Color3.fromRGB(255, 255, 255), Color3.fromRGB(160, 180, 250), 40)

	for _, cr in ipairs({ {10, 7, 29}, {7, 13, 12}, {6, 23, 37}, {4, 6, 19} }) do
		local c = Instance.new("Frame", moonDisc)
		c.Size = UDim2.new(0, cr[1], 0, cr[1])
		c.Position = UDim2.new(0, cr[2], 0, cr[3])
		c.BackgroundColor3 = Color3.fromRGB(140, 156, 215)
		c.BackgroundTransparency = 0.52
		c.BorderSizePixel = 0
		addCorner(c, 99)
	end

	local moonCut = Instance.new("Frame", moonDisc)
	moonCut.Size = UDim2.new(0, 41, 0, 41)
	moonCut.Position = UDim2.new(0, 16, 0, -5)
	moonCut.BackgroundColor3 = Color3.fromRGB(15, 18, 30)
	moonCut.BorderSizePixel = 0
	addCorner(moonCut, 99)

	local brand = Instance.new("TextLabel", card)
	brand.Size = UDim2.new(1, 0, 0, 26)
	brand.Position = UDim2.new(0, 0, 0, 132)
	brand.BackgroundTransparency = 1
	brand.TextColor3 = T.Text
	brand.Font = Enum.Font.GothamBold
	brand.TextSize = 22
	brand.Text = "gdot"

	local sub = Instance.new("TextLabel", card)
	sub.Size = UDim2.new(1, -40, 0, 18)
	sub.Position = UDim2.new(0, 20, 0, 162)
	sub.BackgroundTransparency = 1
	sub.TextColor3 = T.Muted
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 11
	sub.Text = "Inicializando..."

	local pctLbl = Instance.new("TextLabel", card)
	pctLbl.Size = UDim2.new(1, -48, 0, 14)
	pctLbl.Position = UDim2.new(0, 24, 0, 182)
	pctLbl.BackgroundTransparency = 1
	pctLbl.TextColor3 = T.Cyan
	pctLbl.Font = Enum.Font.Code
	pctLbl.TextSize = 10
	pctLbl.TextXAlignment = Enum.TextXAlignment.Right
	pctLbl.Text = "0%"

	local barBg = Instance.new("Frame", card)
	barBg.Size = UDim2.new(1, -48, 0, 6)
	barBg.Position = UDim2.new(0, 24, 0, 200)
	barBg.BackgroundColor3 = T.Surface
	barBg.BorderSizePixel = 0
	addCorner(barBg, 99)

	local barFill = Instance.new("Frame", barBg)
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = T.Moon
	barFill.BorderSizePixel = 0
	addCorner(barFill, 99)
	addGradient(barFill, T.Accent, T.Cyan, 0)

	local spinConn = RunService.RenderStepped:Connect(function(dt)
		moonSpinner.Rotation = (moonSpinner.Rotation + dt * 90) % 360
		orbit1.Rotation = (orbit1.Rotation + dt * 145) % 360
		orbit2.Rotation = (orbit2.Rotation - dt * 215) % 360
		local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3.8)
		for i, h in ipairs(halos) do
			h.BackgroundTransparency = 0.87 + (i * 0.015) + pulse * 0.07
		end
		for i, st in ipairs(stars) do
			st.BackgroundTransparency = 0.1 + 0.8 * (0.5 + 0.5 * math.sin(os.clock() * 4.5 + i * 1.1))
		end
	end)

	for _, st in ipairs({
		{ p = 0.25, pct = "25%",  t = "Executor: " .. detectExecutor() },
		{ p = 0.55, pct = "55%",  t = "Iniciando Scanner FE Avatar & Rig (" .. getRigType() .. ")..." },
		{ p = 0.85, pct = "85%",  t = "Montando Hub Mobile..." },
		{ p = 1.00, pct = "100%", t = "gdot v4.5 pronto!" }
	}) do
		sub.Text = st.t
		pctLbl.Text = st.pct
		TweenService:Create(barFill, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(st.p, 0, 1, 0)
		}):Play()
		task.wait(0.30)
	end

	task.wait(0.15)
	spinConn:Disconnect()
	loaderGui:Destroy()
end

-- =========================================================================
-- 2. ESTADO GLOBAL & MOTORES
-- =========================================================================
local State = {
	SelectedPlayer = nil,
	FollowActive = false,
	OrbitActive = false,
	SpectateActive = false,
	FollowConn = nil,
	OrbitAngle = 0,
	BangWalkSpeed = 26,
	BangMaxPhaseTime = 0.36,

	SpinActive = false,
	SpinSpeed = 35,
	SpinObj = nil,
	JitterActive = false,
	JitterConn = nil,
	FreezeActive = false,
	CrazyWalkActive = false,
	LookNearestActive = false,
	LookConn = nil,
	LowGravActive = false,
	OriginalGravity = Workspace.Gravity,

	CurrentAnim = nil,
	ActiveTracks = {},
	AnimSpeed = 1.4,
	AnimLoopConn = nil,
	SavedHipHeight = nil,

	FlyActive = false,
	FlySpeed = 55,
	FlyVert = 0,
	FlyConn = nil,
	FlyBV = nil,
	FlyBG = nil,
	AirWalkActive = false,
	AirWalkPart = nil,
	AirWalkConn = nil,
	AntiFlingActive = false,
	AntiFlingConn = nil,
	TpWalkActive = false,
	TpWalkSpeed = 24,
	InfJumpActive = false,
	BhopActive = false,
	NoclipActive = false,
	NoclipConn = nil,
	AntiAfkActive = false,
	CustomWalkSpeed = 16,
	CustomJumpPower = 50,
	FullBrightActive = false,
	OrigLighting = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		FogEnd = Lighting.FogEnd,
		GlobalShadows = Lighting.GlobalShadows
	},
	UnzoomActive = false,
	OrigMaxZoom = LocalPlayer.CameraMaxZoomDistance,
	CameraFOV = 70,
	EspActive = false,
	EspObjects = {},
	OriginalAnimateIds = nil,
	GhostActive = false,
	HeadlessActive = false,
	KorbloxActive = false,
	AccHiddenActive = false,
	LightObj = nil,
	AddedAssetIds = {},
	DummyCloneModel = nil,
	FEHatModeActive = false,
	FEHatConn = nil
}

local function getTargetCharacter()
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil, nil, math.huge end

	if State.SelectedPlayer and State.SelectedPlayer.Parent == Players then
		local ch = State.SelectedPlayer.Character
		local r = ch and ch:FindFirstChild("HumanoidRootPart")
		if r then
			return ch, State.SelectedPlayer, (myRoot.Position - r.Position).Magnitude
		end
	end

	local nearestChar, nearestPlr, minDist = nil, nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local d = (myRoot.Position - p.Character.HumanoidRootPart.Position).Magnitude
			if d < minDist then
				minDist = d
				nearestChar = p.Character
				nearestPlr = p
			end
		end
	end
	return nearestChar, nearestPlr, minDist
end

-- =========================================================================
-- 2A. MOTOR UNIVERSAL DE AVATAR (MULTI-CAMADA FE + REMOTES + PHYSICS + VISUAL)
-- =========================================================================
-- IDs oficiais do catálogo Roblox para Korblox & Headless
local CATALOG_IDS = {
	HeadlessHead = 134082579,
	KorbloxRightLeg = 139607718,
	KorbloxBundle = 192
}

-- 1) Scanner dinâmico de RemoteEvents / RemoteFunctions de Avatar/Catálogo no jogo atual
local function findAvatarRemotes()
	local found = {
		equip = {},
		description = {},
		clone = {},
		bundle = {},
		bodyPart = {}
	}
	local roots = { ReplicatedStorage, Workspace, LocalPlayer:FindFirstChild("PlayerGui"), LocalPlayer:FindFirstChild("PlayerScripts") }
	for _, root in ipairs(roots) do
		if root then
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
					local n = obj.Name:lower()
					local full = obj:GetFullName():lower()
					if n:find("avatar") or n:find("catalog") or n:find("outfit") or n:find("wear")
						or n:find("equip") or n:find("accessory") or n:find("hat") or n:find("cosmetic")
						or n:find("morph") or n:find("character") or n:find("appearance") or n:find("costume")
						or n:find("customiz") or n:find("dress") or n:find("cloth")
						or full:find("avatar") or full:find("catalog") or full:find("editor") then
						if n:find("clone") or n:find("copy") or n:find("load") or n:find("user") or n:find("outfit") then
							table.insert(found.clone, obj)
						elseif n:find("desc") or n:find("apply") or n:find("humanoid") then
							table.insert(found.description, obj)
						elseif n:find("bundle") or n:find("package") or n:find("body") or n:find("leg") or n:find("head") then
							table.insert(found.bodyPart, obj)
						else
							table.insert(found.equip, obj)
						end
					end
				end
			end
		end
	end
	return found
end

local function fireRemoteSafe(rem, ...)
	local args = { ... }
	if rem:IsA("RemoteEvent") then
		return pcall(function() rem:FireServer(table.unpack(args)) end)
	elseif rem:IsA("RemoteFunction") then
		task.spawn(function()
			pcall(function() rem:InvokeServer(table.unpack(args)) end)
		end)
		return true
	end
	return false
end

-- Tenta replicar via remotes do jogo caso o jogo tenha editor de avatar / catálogo aberto (Brookhaven, Catalog Avatar, MeepCity, etc.)
local function tryServerAvatarRemotes(mode, payload)
	local remotes = findAvatarRemotes()
	local firedCount = 0

	if mode == "equip_id" then
		local assetId = tonumber(payload)
		if not assetId then return 0 end
		for _, rem in ipairs(remotes.equip) do
			if fireRemoteSafe(rem, assetId) then firedCount += 1 end
			fireRemoteSafe(rem, tostring(assetId))
			fireRemoteSafe(rem, "Equip", assetId)
			fireRemoteSafe(rem, "Wear", assetId)
			fireRemoteSafe(rem, { AssetId = assetId, Id = assetId })
		end
		for _, rem in ipairs(remotes.bodyPart) do
			if fireRemoteSafe(rem, assetId) then firedCount += 1 end
			fireRemoteSafe(rem, "Equip", assetId)
		end
	elseif mode == "clone_user" then
		local uid = payload.userId
		local uname = payload.username
		local targetPlr = payload.player
		for _, rem in ipairs(remotes.clone) do
			if uid and fireRemoteSafe(rem, uid) then firedCount += 1 end
			if uname then fireRemoteSafe(rem, uname) end
			if targetPlr then fireRemoteSafe(rem, targetPlr) end
			if uid then
				fireRemoteSafe(rem, "LoadUser", uid)
				fireRemoteSafe(rem, "Copy", uid)
			end
		end
		for _, rem in ipairs(remotes.description) do
			if uid and fireRemoteSafe(rem, uid) then firedCount += 1 end
			if targetPlr then fireRemoteSafe(rem, targetPlr) end
		end
	elseif mode == "korblox" then
		for _, rem in ipairs(remotes.bodyPart) do
			if fireRemoteSafe(rem, CATALOG_IDS.KorbloxRightLeg) then firedCount += 1 end
			fireRemoteSafe(rem, CATALOG_IDS.KorbloxBundle)
			fireRemoteSafe(rem, "Korblox")
			fireRemoteSafe(rem, "RightLeg", CATALOG_IDS.KorbloxRightLeg)
		end
		for _, rem in ipairs(remotes.equip) do
			if fireRemoteSafe(rem, CATALOG_IDS.KorbloxRightLeg) then firedCount += 1 end
			fireRemoteSafe(rem, CATALOG_IDS.KorbloxBundle)
		end
	elseif mode == "headless" then
		for _, rem in ipairs(remotes.bodyPart) do
			if fireRemoteSafe(rem, CATALOG_IDS.HeadlessHead) then firedCount += 1 end
			fireRemoteSafe(rem, "Headless")
			fireRemoteSafe(rem, "Head", CATALOG_IDS.HeadlessHead)
		end
		for _, rem in ipairs(remotes.equip) do
			if fireRemoteSafe(rem, CATALOG_IDS.HeadlessHead) then firedCount += 1 end
		end
	end

	return firedCount
end

-- 2) Modo FE Real para Acessórios já equipados no personagem:
-- Remove a malha/textura interna ou reposiciona acessórios que você JÁ TEM equipados via Network Ownership (isso replica para todos no servidor!)
local function stopFEHatMode()
	State.FEHatModeActive = false
	if State.FEHatConn then State.FEHatConn:Disconnect() State.FEHatConn = nil end
end

local function startFEHatOrbitTarget(mode)
	stopFEHatMode()
	State.FEHatModeActive = true
	local angle = 0
	State.FEHatConn = RunService.Heartbeat:Connect(function(dt)
		if not State.FEHatModeActive then return end
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end

		local handles = {}
		for _, acc in ipairs(char:GetChildren()) do
			if acc:IsA("Accessory") then
				local h = acc:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then
					table.insert(handles, h)
				end
			end
		end
		if #handles == 0 then return end

		angle = (angle + dt * 3.5) % (math.pi * 2)
		for idx, h in ipairs(handles) do
			-- Quebra weld local para assumir controle físico replicado pelo NetworkOwnership do cliente
			for _, w in ipairs(h:GetChildren()) do
				if w:IsA("Weld") or w:IsA("Motor6D") or w:IsA("WeldConstraint") then
					pcall(function() w:Destroy() end)
				end
			end
			h.CanCollide = false
			h.Massless = true
			h.Velocity = Vector3.new(0, 25.1, 0) -- mantém network ownership ativo sem cair no void!
			h.RotVelocity = Vector3.new(0, 8, 0)

			if mode == "aura" then
				local a = angle + ((idx - 1) * ((math.pi * 2) / #handles))
				local targetPos = root.Position + Vector3.new(math.cos(a) * 3.2, 1.2 + math.sin(os.clock() * 3 + idx) * 0.6, math.sin(a) * 3.2)
				h.CFrame = CFrame.new(targetPos) * CFrame.Angles(0, a, 0)
			elseif mode == "target" then
				local tChar = getTargetCharacter()
				local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart") or root
				local a = angle + ((idx - 1) * ((math.pi * 2) / #handles))
				local targetPos = tRoot.Position + Vector3.new(math.cos(a) * 2.8, 1.5, math.sin(a) * 2.8)
				h.CFrame = CFrame.new(targetPos) * CFrame.Angles(0, -a, 0)
			end
		end
	end)
end

-- 3) Headless & Korblox (Camada Servidor Remotes + Camada HumanoidDescription + Camada Rig Mesh/Transparência)
local function applyHeadlessState(enabled)
	State.HeadlessActive = enabled
	local char = LocalPlayer.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")

	if enabled then
		-- Tenta replicar via remotes do jogo
		tryServerAvatarRemotes("headless")
		-- Tenta via HumanoidDescription (Head = 134082579)
		if hum then
			pcall(function()
				local desc = hum:GetAppliedDescription()
				desc.Head = CATALOG_IDS.HeadlessHead
				hum:ApplyDescription(desc)
			end)
		end
	end

	-- Garante ocultação visual completa da cabeça, rosto e acessórios de cabeça
	local head = char:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		head.Transparency = enabled and 1 or 0
		for _, d in ipairs(head:GetChildren()) do
			if d:IsA("Decal") or d:IsA("Texture") then
				d.Transparency = enabled and 1 or 0
			end
		end
	end
	if enabled then
		for _, acc in ipairs(char:GetChildren()) do
			if acc:IsA("Accessory") then
				local at = acc.AccessoryType
				if at == Enum.AccessoryType.Hat
					or at == Enum.AccessoryType.Hair
					or at == Enum.AccessoryType.Face
					or at == Enum.AccessoryType.Eyebrow
					or at == Enum.AccessoryType.Eyelash then
					for _, p in ipairs(acc:GetDescendants()) do
						if p:IsA("BasePart") then p.Transparency = 1 end
					end
				end
			end
		end
	end
end

local function applyKorbloxState(enabled)
	State.KorbloxActive = enabled
	local char = LocalPlayer.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")

	if enabled then
		-- Camada 1: Remotes do servidor (se o jogo tiver catálogo/editor)
		tryServerAvatarRemotes("korblox")
		-- Camada 2: HumanoidDescription oficial da perna Korblox (139607718)
		if hum then
			pcall(function()
				local desc = hum:GetAppliedDescription()
				desc.RightLeg = CATALOG_IDS.KorbloxRightLeg
				hum:ApplyDescription(desc)
			end)
		end
	end

	-- Camada 3: Visual garantido na perna direita (R15 e R6)
	local legNames = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" }
	for _, partName in ipairs(legNames) do
		local leg = char:FindFirstChild(partName)
		if leg and leg:IsA("BasePart") then
			leg.Transparency = enabled and 1 or 0
		end
	end
end

local function applyAccessoriesHiddenState(enabled)
	State.AccHiddenActive = enabled
	local char = LocalPlayer.Character
	if not char then return end
	for _, a in ipairs(char:GetChildren()) do
		if a:IsA("Accessory") then
			for _, p in ipairs(a:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Transparency = enabled and 1 or 0
				end
			end
		end
	end
end

local function resolveUserId(inputStr)
	local trimmed = tostring(inputStr or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" then
		local _, plr = getTargetCharacter()
		return plr and plr.UserId or nil, plr and plr.Name or nil, plr
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower() == trimmed:lower() or p.DisplayName:lower() == trimmed:lower() then
			return p.UserId, p.Name, p
		end
	end
	local num = tonumber(trimmed)
	if num then
		local uname = nil
		pcall(function() uname = Players:GetNameFromUserIdAsync(num) end)
		return num, uname or tostring(num), nil
	end
	local uid = nil
	pcall(function() uid = Players:GetUserIdFromNameAsync(trimmed) end)
	return uid, trimmed, nil
end

local function cloneAvatarAppearance(targetInput, spawnDummyIfBlocked)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or not char then
		return false, "Personagem não encontrado"
	end

	local uid, uname, targetPlr = resolveUserId(targetInput)
	if not uid then
		return false, "Jogador / UserId não encontrado"
	end

	-- Camada 1: Tenta disparar remotes de avatar do servidor (para jogos com editor/catálogo replicado)
	local remotesFired = tryServerAvatarRemotes("clone_user", {
		userId = uid,
		username = uname,
		player = targetPlr
	})

	-- Camada 2: Busca HumanoidDescription e aplica no Humanoid
	local okDesc, desc = pcall(function()
		return Players:GetHumanoidDescriptionFromUserId(uid)
	end)
	if not okDesc or not desc then
		if remotesFired > 0 then
			return true, "Comando enviado para " .. remotesFired .. " remote(s) do jogo!"
		end
		return false, "Falha ao buscar avatar de " .. tostring(uname)
	end

	local okApply = pcall(function()
		hum:ApplyDescription(desc)
	end)

	-- Camada 3: Se o alvo está no servidor atual e ApplyDescription falhou, copia Shirt/Pants/BodyColors diretamente
	if not okApply and targetPlr and targetPlr.Character then
		pcall(function()
			local tChar = targetPlr.Character
			for _, cls in ipairs({ "Shirt", "Pants", "ShirtGraphic", "BodyColors" }) do
				local existing = char:FindFirstChildOfClass(cls)
				if existing then existing:Destroy() end
				local tItem = tChar:FindFirstChildOfClass(cls)
				if tItem then tItem:Clone().Parent = char end
			end
			for _, acc in ipairs(char:GetChildren()) do
				if acc:IsA("Accessory") then acc:Destroy() end
			end
			for _, tAcc in ipairs(tChar:GetChildren()) do
				if tAcc:IsA("Accessory") then
					local cl = tAcc:Clone()
					cl.Parent = char
				end
			end
			okApply = true
		end)
	end

	task.defer(function()
		if State.HeadlessActive then applyHeadlessState(true) end
		if State.KorbloxActive then applyKorbloxState(true) end
		if State.AccHiddenActive then applyAccessoriesHiddenState(true) end
	end)

	if okApply then
		local extra = (remotesFired > 0) and (" + " .. remotesFired .. " remote(s) FE") or ""
		return true, "Avatar de " .. tostring(uname) .. " aplicado" .. extra
	end

	if spawnDummyIfBlocked and char:FindFirstChild("HumanoidRootPart") then
		pcall(function()
			if State.DummyCloneModel then State.DummyCloneModel:Destroy() State.DummyCloneModel = nil end
			local dummy = Players:CreateHumanoidModelFromDescription(desc, hum.RigType)
			dummy.Name = "GdotClone_" .. tostring(uname)
			local root = char.HumanoidRootPart
			dummy:PivotTo(root.CFrame * CFrame.new(4.5, 0, -2))
			for _, part in ipairs(dummy:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Anchored = true
					part.CanCollide = false
				end
			end
			dummy.Parent = Workspace
			State.DummyCloneModel = dummy
		end)
		return true, "Clone 3D de " .. tostring(uname) .. " criado ao lado"
	end

	return false, "Jogo bloqueou alteração direta do avatar"
end

local function addItemByAssetId(assetIdRaw)
	local assetId = tonumber(tostring(assetIdRaw or ""):match("%d+"))
	if not assetId then
		return false, "Digite um Asset ID numérico válido"
	end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum then
		return false, "Personagem não encontrado"
	end

	local prodInfo = nil
	pcall(function() prodInfo = MarketplaceService:GetProductInfo(assetId) end)
	local itemName = (prodInfo and prodInfo.Name) or ("Item " .. tostring(assetId))

	-- Camada 1: Dispara remotes de catálogo/equip do servidor (se existirem)
	local remotesFired = tryServerAvatarRemotes("equip_id", assetId)

	-- Camada 2: LoadObjects / InsertService no cliente
	local loadedObj = nil
	pcall(function()
		if typeof(game.GetObjects) == "function" then
			local objs = game:GetObjects("rbxassetid://" .. tostring(assetId))
			if objs and objs[1] then loadedObj = objs[1] end
		end
	end)
	if not loadedObj then
		pcall(function()
			loadedObj = InsertService:LoadLocalAsset("rbxassetid://" .. tostring(assetId))
		end)
	end

	local attached = false
	if loadedObj then
		if loadedObj:IsA("Accessory") then
			loadedObj.Parent = char
			attached = true
		elseif loadedObj:IsA("Shirt") or loadedObj:IsA("Pants") or loadedObj:IsA("ShirtGraphic") then
			local old = char:FindFirstChildOfClass(loadedObj.ClassName)
			if old then old:Destroy() end
			loadedObj.Parent = char
			attached = true
		elseif loadedObj:IsA("Model") or loadedObj:IsA("Folder") then
			local count = 0
			for _, child in ipairs(loadedObj:GetDescendants()) do
				if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants") then
					local cloneAcc = child:Clone()
					cloneAcc.Parent = char
					count += 1
				end
			end
			pcall(function() loadedObj:Destroy() end)
			if count > 0 then attached = true end
		else
			pcall(function() loadedObj:Destroy() end)
		end
	end

	-- Camada 3: HumanoidDescription
	if not attached then
		local okDesc, desc = pcall(function() return hum:GetAppliedDescription() end)
		if okDesc and desc then
			local okAdd = pcall(function()
				local currentAccs = desc:GetAccessories(true)
				table.insert(currentAccs, {
					AssetId = assetId,
					AccessoryType = Enum.AccessoryType.Hat,
					IsLayered = false
				})
				desc:SetAccessories(currentAccs, true)
				hum:ApplyDescription(desc)
			end)
			if okAdd then attached = true end
		end
	end

	if attached or remotesFired > 0 then
		table.insert(State.AddedAssetIds, assetId)
		local suffix = (remotesFired > 0) and (" (FE: " .. remotesFired .. " remote)") or " (Local)"
		return true, "'" .. itemName .. "' aplicado" .. suffix
	end

	return false, "Não foi possível carregar o ID " .. tostring(assetId)
end

-- =========================================================================
-- 2B. SARRAR ANDANDO REAL (HUMANOID:MOVE PING-PONG)
-- =========================================================================
local function stopFollowOrbit()
	State.FollowActive = false
	State.OrbitActive = false
	if State.FollowConn then
		State.FollowConn:Disconnect()
		State.FollowConn = nil
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.AutoRotate = true
		pcall(function() hum:Move(Vector3.zero, false) end)
		if State.CustomWalkSpeed == 16 then hum.WalkSpeed = 16 end
		if root then pcall(function() hum:MoveTo(root.Position) end) end
	end
end

local function startFollowLoop()
	if State.FollowConn then State.FollowConn:Disconnect() end
	local nextChaseUpdate = 0
	local inCloseMode = false
	local goingForward = true
	local phaseStartedAt = os.clock()

	State.FollowConn = RunService.Heartbeat:Connect(function(dt)
		if not State.FollowActive and not State.OrbitActive then return end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return end

		local tChar = getTargetCharacter()
		local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
		if not tRoot then
			hum.AutoRotate = true
			hum:Move(Vector3.zero, false)
			return
		end

		if State.OrbitActive then
			hum.AutoRotate = true
			State.OrbitAngle = (State.OrbitAngle + dt * 3.0) % (math.pi * 2)
			local dest = tRoot.Position + Vector3.new(math.cos(State.OrbitAngle) * 4.5, 0, math.sin(State.OrbitAngle) * 4.5)
			local dirVec = Vector3.new(dest.X - root.Position.X, 0, dest.Z - root.Position.Z)
			if dirVec.Magnitude > 0.1 then
				hum:Move(dirVec.Unit, false)
			end
			return
		end

		local behindBase = (tRoot.CFrame * CFrame.new(0, 0, 2.6)).Position
		local flatDist = Vector3.new(behindBase.X - root.Position.X, 0, behindBase.Z - root.Position.Z).Magnitude

		if flatDist > 7.2 then
			inCloseMode = false
		elseif flatDist <= 5.0 then
			if not inCloseMode then
				inCloseMode = true
				goingForward = true
				phaseStartedAt = os.clock()
			end
		end

		if not inCloseMode then
			hum.AutoRotate = true
			if State.CustomWalkSpeed == 16 then hum.WalkSpeed = 16 end
			if os.clock() >= nextChaseUpdate then
				nextChaseUpdate = os.clock() + 0.12
				hum:MoveTo(behindBase)
			end
		else
			hum.AutoRotate = false
			if State.CustomWalkSpeed == 16 then
				hum.WalkSpeed = State.BangWalkSpeed
			end

			local lookAtTarget = Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z)
			if (lookAtTarget - root.Position).Magnitude > 0.15 then
				local desiredCF = CFrame.lookAt(root.Position, lookAtTarget)
				root.CFrame = root.CFrame:Lerp(desiredCF, 0.32)
			end

			local closePt = (tRoot.CFrame * CFrame.new(0, 0, 1.4)).Position
			local farPt   = (tRoot.CFrame * CFrame.new(0, 0, 4.3)).Position
			local goalPt  = goingForward and closePt or farPt

			local stepVec = Vector3.new(goalPt.X - root.Position.X, 0, goalPt.Z - root.Position.Z)
			local stepDist = stepVec.Magnitude
			local elapsed = os.clock() - phaseStartedAt

			if stepDist <= 0.75 or elapsed >= State.BangMaxPhaseTime then
				goingForward = not goingForward
				phaseStartedAt = os.clock()
				goalPt = goingForward and closePt or farPt
				stepVec = Vector3.new(goalPt.X - root.Position.X, 0, goalPt.Z - root.Position.Z)
				stepDist = stepVec.Magnitude
			end

			if stepDist > 0.05 then
				hum:Move(stepVec.Unit, false)
			end
		end
	end)
end

-- =========================================================================
-- 2C. FUN & FÍSICAS FE
-- =========================================================================
local function setSpectate(enabled)
	State.SpectateActive = enabled
	if enabled then
		local tChar = getTargetCharacter()
		local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
		if tHum and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = tHum end
	else
		local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if myHum and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = myHum end
	end
end

local function setSpin(enabled)
	State.SpinActive = enabled
	if State.SpinObj then pcall(function() State.SpinObj:Destroy() end) State.SpinObj = nil end
	if enabled then
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local bav = Instance.new("BodyAngularVelocity")
			bav.Name = "GdotSpin"
			bav.MaxTorque = Vector3.new(0, math.huge, 0)
			bav.P = 1250
			bav.AngularVelocity = Vector3.new(0, State.SpinSpeed, 0)
			bav.Parent = root
			State.SpinObj = bav
		end
	end
end

local function setJitter(enabled)
	State.JitterActive = enabled
	if State.JitterConn then State.JitterConn:Disconnect() State.JitterConn = nil end
	if enabled then
		local dir = 1
		State.JitterConn = RunService.Heartbeat:Connect(function()
			if not State.JitterActive then return end
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if root then
				dir = -dir
				root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(dir * 26), 0)
			end
		end)
	end
end

local function setFreeze(enabled)
	State.FreezeActive = enabled
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = enabled end
end

local function setLookNearest(enabled)
	State.LookNearestActive = enabled
	if State.LookConn then State.LookConn:Disconnect() State.LookConn = nil end
	if enabled then
		State.LookConn = RunService.RenderStepped:Connect(function()
			if not State.LookNearestActive then return end
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local tChar = getTargetCharacter()
			local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
			if root and tRoot then
				root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z))
			end
		end)
	end
end

-- =========================================================================
-- 2D. MOTOR MULTI-TRACK FE + 24 ANIMAÇÕES ÚNICAS (R6 & R15 VERIFICADAS)
-- =========================================================================
local FE_ANIMS = {
	{
		Name = "Jerk (Loop)",
		R15 = { { id = "rbxassetid://698251653", mode = "window", min = 0.58, max = 0.72, spdScale = 0.65 } },
		R6  = { { id = "rbxassetid://72042024",  mode = "window", min = 0.55, max = 0.69, spdScale = 0.60 } }
	},
	{
		Name = "Mão Frente Vai-Vem",
		R15 = { { id = "rbxassetid://12521002003", mode = "pingpong", minR = 0.15, maxR = 0.85, spdScale = 1.6 } },
		R6  = { { id = "rbxassetid://129967478",   mode = "pingpong", minR = 0.15, maxR = 0.85, spdScale = 1.6 } }
	},
	{
		Name = "Abraço (Hug)",
		R15 = {
			{ id = "rbxassetid://582384156",  mode = "loop", priority = Enum.AnimationPriority.Action3 },
			{ id = "rbxassetid://4555808220", mode = "ratio", min = 0.25, max = 0.55 }
		},
		R6  = {
			{ id = "rbxassetid://283545583", mode = "loop", priority = Enum.AnimationPriority.Action3 },
			{ id = "rbxassetid://225975820", mode = "freeze", time = 0.4 }
		}
	},
	{
		Name = "Posição Cachorro",
		HipOffsetR15 = -0.35,
		HipOffsetR6  = -0.55,
		R15 = {
			{ id = "rbxassetid://5104344710", mode = "ratio", min = 0.35, max = 0.65, priority = Enum.AnimationPriority.Action3 },
			{ id = "rbxassetid://696096087",  mode = "ratio", min = 0.42, max = 0.58 }
		},
		R6  = {
			{ id = "rbxassetid://182724289", mode = "freeze", time = 0.4, priority = Enum.AnimationPriority.Action3 },
			{ id = "rbxassetid://204292303", mode = "ratio", min = 0.35, max = 0.55 }
		}
	},
	{
		Name = "Bend (Inclinado)",
		R15 = { { id = "rbxassetid://696096087", mode = "ratio", min = 0.42, max = 0.58 } },
		R6  = { { id = "rbxassetid://204292303", mode = "ratio", min = 0.32, max = 0.55 } }
	},
	{
		Name = "Bang / Sarrar Anim",
		R15 = { { id = "rbxassetid://5918726674", mode = "loop", spdScale = 1.4 } },
		R6  = { { id = "rbxassetid://148840371",  mode = "loop", spdScale = 1.4 } }
	},
	{
		Name = "Braços Frente Baixo",
		R15 = { { id = "rbxassetid://3337978742", mode = "ratio", min = 0.25, max = 0.80 } },
		R6  = { { id = "rbxassetid://225975820",  mode = "freeze", time = 3.0 } }
	},
	{
		Name = "Braços na Cintura",
		R15 = { { id = "rbxassetid://5230599789", mode = "ratio", min = 0.25, max = 0.85 } },
		R6  = { { id = "rbxassetid://204328711",  mode = "freeze", time = 0.2 } }
	},
	{
		Name = "Cotoco (Sem Braços)",
		R15 = { { id = "rbxassetid://4940563117", mode = "ratio", min = 0.30, max = 0.80 } },
		R6  = { { id = "rbxassetid://33169583",   mode = "loop" } }
	},
	{
		Name = "Mãos no Peito",
		R15 = { { id = "rbxassetid://675025795", mode = "loop" } },
		R6  = { { id = "rbxassetid://45504977",  mode = "freeze", time = 0.45 } }
	},
	{
		Name = "Rastejar (Crawl)",
		HipOffsetR15 = -1.1,
		HipOffsetR6  = -1.2,
		R15 = { { id = "rbxassetid://616165109", mode = "loop" } },
		R6  = { { id = "rbxassetid://282574440", mode = "loop" } }
	},
	{
		Name = "Deitado / Dormir",
		R15 = { { id = "rbxassetid://2695918332", mode = "ratio", min = 0.35, max = 0.85 } },
		R6  = { { id = "rbxassetid://181525546",  mode = "loop" } }
	},
	{
		Name = "Agachado (Crouch)",
		R15 = { { id = "rbxassetid://5104344710", mode = "ratio", min = 0.35, max = 0.65 } },
		R6  = { { id = "rbxassetid://182724289",  mode = "loop" } }
	},
	{
		Name = "Desmaiar (Faint)",
		R15 = { { id = "rbxassetid://4686925579", mode = "ratio", min = 0.30, max = 0.75 } },
		R6  = { { id = "rbxassetid://181526230",  mode = "loop" } }
	},
	{
		Name = "T-Pose Travado",
		R15 = { { id = "rbxassetid://2516930867", mode = "freeze", time = 0.0 } },
		R6  = { { id = "rbxassetid://27432691",   mode = "loop" } }
	},
	{
		Name = "Fling Arms",
		R15 = { { id = "rbxassetid://754656200", mode = "loop" } },
		R6  = { { id = "rbxassetid://259438880", mode = "loop" } }
	},
	{
		Name = "Spinner",
		R15 = { { id = "rbxassetid://754658275", mode = "loop" } },
		R6  = { { id = "rbxassetid://188632011", mode = "loop" } }
	},
	{
		Name = "Levitar",
		R15 = { { id = "rbxassetid://616006778", mode = "loop" } },
		R6  = { { id = "rbxassetid://313762630", mode = "loop" } }
	},
	{
		Name = "Zumbi",
		R15 = { { id = "rbxassetid://616158929", mode = "loop" } },
		R6  = { { id = "rbxassetid://183294396", mode = "loop" } }
	},
	{
		Name = "Sentar no Ar",
		R15 = { { id = "rbxassetid://12520993168", mode = "loop" } },
		R6  = { { id = "rbxassetid://179224234",   mode = "loop" } }
	},
	{
		Name = "Clone / Bugado",
		R15 = { { id = "rbxassetid://746398327", mode = "loop" } },
		R6  = { { id = "rbxassetid://215384594", mode = "loop" } }
	},
	{
		Name = "Cabeça Solta",
		R15 = { { id = "rbxassetid://675025570", mode = "loop" } },
		R6  = { { id = "rbxassetid://35154961",  mode = "loop" } }
	},
	{
		Name = "Dança 1 (Floss)",
		R15 = { { id = "rbxassetid://5917459365", mode = "loop" } },
		R6  = { { id = "rbxassetid://182435998",  mode = "loop" } }
	},
	{
		Name = "Dança 2 (Hype)",
		R15 = { { id = "rbxassetid://10714369624", mode = "loop" } },
		R6  = { { id = "rbxassetid://429703734",   mode = "loop" } }
	}
}

local function stopFEAnim()
	State.CurrentAnim = nil
	if State.AnimLoopConn then State.AnimLoopConn:Disconnect() State.AnimLoopConn = nil end
	for _, tr in ipairs(State.ActiveTracks) do
		pcall(function() tr:Stop(0.1) tr:Destroy() end)
	end
	State.ActiveTracks = {}
	if State.SavedHipHeight ~= nil then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.HipHeight = State.SavedHipHeight end
		State.SavedHipHeight = nil
	end
end

local function playFEAnim(entry)
	stopFEAnim()
	if not entry then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)

	local rig = getRigType()
	local specs = (rig == "R15") and entry.R15 or entry.R6
	if not specs then return end

	local hipOff = (rig == "R15") and entry.HipOffsetR15 or entry.HipOffsetR6
	if hipOff then
		State.SavedHipHeight = hum.HipHeight
		hum.HipHeight = State.SavedHipHeight + hipOff
	end

	for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
		if tr.Priority == Enum.AnimationPriority.Core then
			pcall(function() tr:Stop(0.05) end)
		end
	end

	local loaded = {}
	for _, cfg in ipairs(specs) do
		local anim = Instance.new("Animation")
		anim.AnimationId = cfg.id
		local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
		if ok and tr then
			tr.Priority = cfg.priority or Enum.AnimationPriority.Action4
			if cfg.mode == "freeze" then
				tr.Looped = true
				tr:Play(0, 1, 0)
			elseif cfg.mode == "loop" then
				tr.Looped = true
				local s = State.AnimSpeed * (cfg.spdScale or 1)
				tr:Play(0.05, 1, s)
			elseif cfg.mode == "pingpong" then
				tr.Looped = true
				local s = State.AnimSpeed * (cfg.spdScale or 1)
				tr:Play(0, 1, s)
			else
				tr.Looped = false
				local s = State.AnimSpeed * (cfg.spdScale or 1)
				tr:Play(0, 1, s)
			end
			tr:AdjustWeight(1, 0)
			table.insert(State.ActiveTracks, tr)
			table.insert(loaded, { track = tr, cfg = cfg, ppDir = 1 })
		end
	end

	State.CurrentAnim = entry
	State.AnimLoopConn = RunService.RenderStepped:Connect(function()
		if not State.CurrentAnim then return end
		for _, item in ipairs(loaded) do
			local tr, cfg = item.track, item.cfg
			local len = tr.Length
			local spd = State.AnimSpeed * (cfg.spdScale or 1)

			if cfg.mode == "freeze" then
				if not tr.IsPlaying then tr:Play(0, 1, 0) end
				if len > 0 then
					tr.TimePosition = math.clamp(cfg.time or 0, 0, math.max(0, len - 0.04))
				end
				tr:AdjustSpeed(0)
			elseif cfg.mode == "window" then
				if len == 0 or len > cfg.min then
					if (not tr.IsPlaying) or tr.TimePosition >= cfg.max or tr.TimePosition < (cfg.min - 0.04) then
						tr:Play(0, 1, spd)
						tr.TimePosition = cfg.min
					end
				elseif not tr.IsPlaying then
					tr:Play(0, 1, spd)
				end
				tr:AdjustSpeed(spd)
			elseif cfg.mode == "ratio" then
				if len > 0.1 then
					local tMin, tMax = len * cfg.min, len * cfg.max
					if (not tr.IsPlaying) or tr.TimePosition >= tMax or tr.TimePosition < (tMin - 0.04) then
						tr:Play(0, 1, spd)
						tr.TimePosition = tMin
					end
				elseif not tr.IsPlaying then
					tr:Play(0, 1, spd)
				end
				tr:AdjustSpeed(spd)
			elseif cfg.mode == "pingpong" then
				if not tr.IsPlaying then tr:Play(0, 1, spd * item.ppDir) end
				if len > 0.1 then
					local tMin = len * (cfg.minR or 0.15)
					local tMax = len * (cfg.maxR or 0.85)
					if tr.TimePosition >= tMax then
						item.ppDir = -1
						tr.TimePosition = tMax - 0.01
					elseif tr.TimePosition <= tMin then
						item.ppDir = 1
						tr.TimePosition = tMin + 0.01
					end
				end
				tr:AdjustSpeed(spd * item.ppDir)
			else
				if not tr.IsPlaying then tr:Play(0.05, 1, spd) end
				tr:AdjustSpeed(spd)
			end
			tr:AdjustWeight(1, 0)
		end
	end)
end

-- =========================================================================
-- 2E. PACOTES R15 FE + FLY + AIR WALK + ANTI-FLING + ESP + BTOOLS + DASH
-- =========================================================================
local R15_PACKS = {
	["Levitation"] = { idle1=616006778, idle2=616008087, walk=616013216, run=616010382, jump=616008936, fall=616005863, climb=616003713, swim=616011509, swimidle=616012453 },
	["Zombie"]     = { idle1=616158929, idle2=616160636, walk=616168032, run=616163682, jump=616161997, fall=616157476, climb=616156119, swim=616165109, swimidle=616166655 },
	["Ninja"]      = { idle1=656117400, idle2=656118341, walk=656121766, run=656118852, jump=656117878, fall=656115606, climb=656114359, swim=656119721, swimidle=656121397 },
	["Vampire"]    = { idle1=1083445855,idle2=1083450166,walk=1083473930,run=1083462077,jump=1083455352,fall=1083443587,climb=1083439238,swim=1083464683,swimidle=1083467779 },
	["Superhero"]  = { idle1=616111295, idle2=616113536, walk=616122287, run=616117076, jump=616115533, fall=616108001, climb=616104706, swim=616119360, swimidle=616120861 },
	["Mage"]       = { idle1=707742142, idle2=707855907, walk=707897309, run=707861613, jump=707853694, fall=707829716, climb=707826056, swim=707876443, swimidle=707894699 },
	["Robot"]      = { idle1=616088211, idle2=616089559, walk=616095330, run=616091570, jump=616090535, fall=616087089, climb=616086039, swim=616092998, swimidle=616094091 },
	["Cartoony"]   = { idle1=742637544, idle2=742638445, walk=742640026, run=742638842, jump=742637942, fall=742637151, climb=742636889, swim=742639220, swimidle=742639812 },
	["Toy"]        = { idle1=782841498, idle2=782845736, walk=782843345, run=782842708, jump=782847020, fall=782846423, climb=782843869, swim=782844582, swimidle=782845186 }
}

local function cacheOriginalAnimate(animate)
	if State.OriginalAnimateIds or not animate then return end
	local c = {}
	pcall(function()
		c.idle1 = animate.idle.Animation1.AnimationId
		c.idle2 = animate.idle.Animation2.AnimationId
		c.walk  = animate.walk.WalkAnim.AnimationId
		c.run   = animate.run.RunAnim.AnimationId
		c.jump  = animate.jump.JumpAnim.AnimationId
		c.fall  = animate.fall.FallAnim.AnimationId
		c.climb = animate.climb.ClimbAnim.AnimationId
		c.swim  = animate.swim.Swim.AnimationId
		c.swimidle = animate.swimidle.SwimIdle.AnimationId
	end)
	State.OriginalAnimateIds = c
end

local function applyR15Pack(packData)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animate = char and char:FindFirstChild("Animate")
	if not hum or not animate or getRigType() ~= "R15" then return false end
	cacheOriginalAnimate(animate)
	local function fmt(id) return (typeof(id) == "number") and ("http://www.roblox.com/asset/?id=" .. id) or tostring(id) end
	pcall(function()
		animate.Disabled = true
		animate.idle.Animation1.AnimationId = fmt(packData.idle1)
		animate.idle.Animation2.AnimationId = fmt(packData.idle2)
		animate.walk.WalkAnim.AnimationId = fmt(packData.walk)
		animate.run.RunAnim.AnimationId = fmt(packData.run)
		animate.jump.JumpAnim.AnimationId = fmt(packData.jump)
		animate.fall.FallAnim.AnimationId = fmt(packData.fall)
		animate.climb.ClimbAnim.AnimationId = fmt(packData.climb)
		animate.swim.Swim.AnimationId = fmt(packData.swim)
		animate.swimidle.SwimIdle.AnimationId = fmt(packData.swimidle)
		for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
		animate.Disabled = false
		hum:ChangeState(Enum.HumanoidStateType.Landed)
	end)
	return true
end

local function stopFly()
	State.FlyActive = false
	State.FlyVert = 0
	if State.FlyConn then State.FlyConn:Disconnect() State.FlyConn = nil end
	if State.FlyBV then pcall(function() State.FlyBV:Destroy() end) State.FlyBV = nil end
	if State.FlyBG then pcall(function() State.FlyBG:Destroy() end) State.FlyBG = nil end
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly()
	stopFly()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	State.FlyActive = true
	hum.PlatformStand = true

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bv.Velocity = Vector3.zero
	bv.Parent = root
	State.FlyBV = bv

	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bg.P = 9000
	bg.D = 500
	bg.CFrame = root.CFrame
	bg.Parent = root
	State.FlyBG = bg

	State.FlyConn = RunService.RenderStepped:Connect(function()
		if not State.FlyActive then return end
		local c = LocalPlayer.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local cam = Workspace.CurrentCamera
		if not h or not r or not cam or not State.FlyBV or not State.FlyBG then return end
		h.PlatformStand = true
		local moveDir = h.MoveDirection
		local vel = Vector3.zero
		if moveDir.Magnitude > 0.05 then
			local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
			local flatRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
			if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit end
			if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end
			vel = (cam.CFrame.LookVector * moveDir:Dot(flatLook)) + (cam.CFrame.RightVector * moveDir:Dot(flatRight))
		end
		vel = vel + Vector3.new(0, State.FlyVert, 0)
		if vel.Magnitude > 1 then vel = vel.Unit end
		State.FlyBV.Velocity = vel * State.FlySpeed
		State.FlyBG.CFrame = cam.CFrame
	end)
end

local function triggerDash()
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local cam = Workspace.CurrentCamera
	if not root or not cam then return end
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bv.Velocity = cam.CFrame.LookVector * 88
	bv.Parent = root
	task.delay(0.16, function() pcall(function() bv:Destroy() end) end)
end

local function giveBTools()
	local bp = LocalPlayer:FindFirstChild("Backpack")
	if not bp then return end
	for _, bType in ipairs({ {Name="Apagar (Local)", BinType=Enum.BinType.Hammer}, {Name="Copiar (Local)", BinType=Enum.BinType.Clone}, {Name="Mover (Local)", BinType=Enum.BinType.Grab} }) do
		if not bp:FindFirstChild(bType.Name) then
			local hb = Instance.new("HopperBin")
			hb.Name = bType.Name
			hb.BinType = bType.BinType
			hb.Parent = bp
		end
	end
end

local function setAirWalk(enabled)
	State.AirWalkActive = enabled
	if State.AirWalkConn then State.AirWalkConn:Disconnect() State.AirWalkConn = nil end
	if State.AirWalkPart then pcall(function() State.AirWalkPart:Destroy() end) State.AirWalkPart = nil end
	if enabled then
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end
		local p = Instance.new("Part")
		p.Name = "GdotAirWalk"
		p.Size = Vector3.new(7, 0.5, 7)
		p.Anchored = true
		p.CanCollide = true
		p.Transparency = 0.72
		p.Color = T.Accent
		p.Material = Enum.Material.ForceField
		p.Parent = Workspace
		State.AirWalkPart = p

		local lockY = root.Position.Y - (hum.HipHeight + 1.4)
		State.AirWalkConn = RunService.RenderStepped:Connect(function()
			if not State.AirWalkActive or not State.AirWalkPart then return end
			local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if not r or not h then return end
			if h.Jump or r.Position.Y - (h.HipHeight + 1.4) > lockY + 0.5 then
				lockY = r.Position.Y - (h.HipHeight + 1.4)
			end
			State.AirWalkPart.CFrame = CFrame.new(r.Position.X, lockY, r.Position.Z)
		end)
	end
end

local function setAntiFling(enabled)
	State.AntiFlingActive = enabled
	if State.AntiFlingConn then State.AntiFlingConn:Disconnect() State.AntiFlingConn = nil end
	if enabled then
		State.AntiFlingConn = RunService.Stepped:Connect(function()
			if not State.AntiFlingActive then return end
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					for _, part in ipairs(plr.Character:GetDescendants()) do
						if part:IsA("BasePart") then part.CanCollide = false end
					end
				end
			end
			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and not State.FlyActive then
				if myRoot.AssemblyAngularVelocity.Magnitude > 50 then myRoot.AssemblyAngularVelocity = Vector3.zero end
				if myRoot.AssemblyLinearVelocity.Magnitude > 140 then myRoot.AssemblyLinearVelocity = Vector3.zero end
			end
		end)
	end
end

local function setNoclip(enabled)
	State.NoclipActive = enabled
	if State.NoclipConn then State.NoclipConn:Disconnect() State.NoclipConn = nil end
	if enabled then
		State.NoclipConn = RunService.Stepped:Connect(function()
			if not State.NoclipActive then return end
			local char = LocalPlayer.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then part.CanCollide = false end
				end
			end
		end)
	else
		local char = LocalPlayer.Character
		if char then
			for _, name in ipairs({"Torso", "UpperTorso", "LowerTorso", "Head", "HumanoidRootPart"}) do
				local p = char:FindFirstChild(name)
				if p and p:IsA("BasePart") then p.CanCollide = true end
			end
		end
	end
end

local function setFullBright(enabled)
	State.FullBrightActive = enabled
	if enabled then
		Lighting.Brightness = 2
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
	else
		Lighting.Brightness = State.OrigLighting.Brightness
		Lighting.Ambient = State.OrigLighting.Ambient
		Lighting.OutdoorAmbient = State.OrigLighting.OutdoorAmbient
		Lighting.FogEnd = State.OrigLighting.FogEnd
		Lighting.GlobalShadows = State.OrigLighting.GlobalShadows
	end
end

local function clearESP()
	for _, obj in ipairs(State.EspObjects) do pcall(function() obj:Destroy() end) end
	State.EspObjects = {}
end

local function attachESPToPlayer(plr)
	if plr == LocalPlayer or not State.EspActive then return end
	local function onChar(char)
		if not State.EspActive or not char then return end
		task.wait(0.25)
		if not State.EspActive then return end
		local head = char:FindFirstChild("Head") or char:WaitForChild("HumanoidRootPart", 4)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not head then return end

		local hl = Instance.new("Highlight")
		hl.Name = "GdotESP_HL"
		hl.FillColor = T.Accent
		hl.OutlineColor = T.Moon
		hl.FillTransparency = 0.65
		hl.OutlineTransparency = 0.1
		hl.Adornee = char
		hl.Parent = char
		table.insert(State.EspObjects, hl)

		local bb = Instance.new("BillboardGui")
		bb.Name = "GdotESP_Tag"
		bb.Adornee = head
		bb.Size = UDim2.new(0, 150, 0, 34)
		bb.StudsOffset = Vector3.new(0, 2.7, 0)
		bb.AlwaysOnTop = true
		bb.Parent = head

		local lbl = Instance.new("TextLabel", bb)
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = T.Moon
		lbl.TextStrokeTransparency = 0.35
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10
		lbl.Text = plr.DisplayName
		table.insert(State.EspObjects, bb)

		local upd
		upd = RunService.Heartbeat:Connect(function()
			if not State.EspActive or not bb.Parent or not head.Parent then upd:Disconnect() return end
			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local dStr = myRoot and string.format("%.0fm", (myRoot.Position - head.Position).Magnitude) or "?"
			local hpStr = hum and string.format("%.0fHP", hum.Health) or ""
			lbl.Text = string.format("%s\n[%s | %s]", plr.DisplayName, hpStr, dStr)
		end)
		table.insert(Connections, upd)
	end
	if plr.Character then task.spawn(onChar, plr.Character) end
	track(plr.CharacterAdded:Connect(onChar))
end

local function setESP(enabled)
	State.EspActive = enabled
	clearESP()
	if enabled then
		for _, p in ipairs(Players:GetPlayers()) do attachESPToPlayer(p) end
	end
end

track(Players.PlayerAdded:Connect(function(p) if State.EspActive then attachESPToPlayer(p) end end))
track(UserInputService.JumpRequest:Connect(function()
	if State.InfJumpActive then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))
track(LocalPlayer.Idled:Connect(function()
	if State.AntiAfkActive then
		pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
	end
end))

track(RunService.Heartbeat:Connect(function(dt)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum then
		if State.CustomWalkSpeed ~= 16 then hum.WalkSpeed = State.CustomWalkSpeed end
		if State.CustomJumpPower ~= 50 then
			if hum.UseJumpPower then hum.JumpPower = State.CustomJumpPower else hum.JumpHeight = State.CustomJumpPower * 0.144 end
		end
		if State.TpWalkActive and root and hum.MoveDirection.Magnitude > 0.05 then
			root.CFrame = root.CFrame + (hum.MoveDirection * State.TpWalkSpeed * dt)
		end
		if State.BhopActive and hum.FloorMaterial ~= Enum.Material.Air and hum.MoveDirection.Magnitude > 0.1 then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
		if State.CrazyWalkActive then
			for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
				if tr.Name == "WalkAnim" or tr.Name == "RunAnim" then tr:AdjustSpeed(5.0) end
			end
		end
	end
	if Workspace.CurrentCamera and State.CameraFOV ~= 70 then
		Workspace.CurrentCamera.FieldOfView = State.CameraFOV
	end
end))

-- =========================================================================
-- 3. CONSTRUÇÃO DA INTERFACE & SUB-UIs (100% MÓVEL)
-- =========================================================================
local hubGui = Instance.new("ScreenGui")
hubGui.Name = UI_NAME
hubGui.ResetOnSpawn = false
hubGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local okP = pcall(function() hubGui.Parent = CoreGui end)
if not okP or not hubGui.Parent then hubGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local uiScale = Instance.new("UIScale", hubGui)
local manualScale = nil
local function updateAutoScale()
	if manualScale then uiScale.Scale = manualScale return end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	uiScale.Scale = math.clamp(math.min((vp.X * 0.93) / 515, (vp.Y * 0.90) / 315), 0.56, 1.15)
end
updateAutoScale()
if Workspace.CurrentCamera then
	track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAutoScale))
end

local blockDragUntil = 0
local function blockDragOn(obj)
	track(obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			blockDragUntil = os.clock() + 0.12
		end
	end))
end

local function makeMovable(surface, target, useBlocker)
	local tracking, moving = false, false
	local dragStart, startPos
	track(surface.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if useBlocker and os.clock() < blockDragUntil then return end
			tracking = true
			moving = false
			dragStart = input.Position
			startPos = target.Position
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
	track(UserInputService.InputChanged:Connect(function(input)
		if tracking and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if not moving and delta.Magnitude > 6 then moving = true end
			if moving then
				target.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end
	end))
end

local miniPill = Instance.new("TextButton", hubGui)
miniPill.Size = UDim2.new(0, 96, 0, 34)
miniPill.Position = UDim2.new(0, 16, 0, 16)
miniPill.BackgroundColor3 = T.Bg
miniPill.TextColor3 = T.Moon
miniPill.Font = Enum.Font.GothamBold
miniPill.TextSize = 12
miniPill.Text = "🌙 gdot"
miniPill.Visible = false
addCorner(miniPill, 17)
addStroke(miniPill, T.Accent, 1.4, 0.2)
makeMovable(miniPill, miniPill, false)

local dashFloatBtn = Instance.new("TextButton", hubGui)
dashFloatBtn.Size = UDim2.new(0, 84, 0, 36)
dashFloatBtn.Position = UDim2.new(0.84, 0, 0.62, 0)
dashFloatBtn.BackgroundColor3 = T.Sidebar
dashFloatBtn.TextColor3 = T.Cyan
dashFloatBtn.Font = Enum.Font.GothamBold
dashFloatBtn.TextSize = 12
dashFloatBtn.Text = "⚡ DASH"
dashFloatBtn.Visible = false
addCorner(dashFloatBtn, 18)
addStroke(dashFloatBtn, T.Cyan, 1.4, 0.2)
makeMovable(dashFloatBtn, dashFloatBtn, false)
dashFloatBtn.MouseButton1Click:Connect(triggerDash)

local SubUIs = { dashFloatBtn }
local function createSubWindow(titleTxt, w, h, defaultPos)
	local win = Instance.new("Frame", hubGui)
	win.Size = UDim2.new(0, w, 0, h)
	win.Position = defaultPos
	win.BackgroundColor3 = T.Bg
	win.BorderSizePixel = 0
	win.Visible = false
	win.ZIndex = 10
	addCorner(win, 12)
	addStroke(win, T.Accent, 1.2, 0.25)
	makeMovable(win, win, true)

	local bar = Instance.new("Frame", win)
	bar.Size = UDim2.new(1, 0, 0, 32)
	bar.BackgroundColor3 = T.Sidebar
	bar.BorderSizePixel = 0
	bar.ZIndex = 11
	addCorner(bar, 12)

	local ttl = Instance.new("TextLabel", bar)
	ttl.Size = UDim2.new(1, -36, 1, 0)
	ttl.Position = UDim2.new(0, 10, 0, 0)
	ttl.BackgroundTransparency = 1
	ttl.TextColor3 = T.Text
	ttl.Font = Enum.Font.GothamBold
	ttl.TextSize = 11
	ttl.TextXAlignment = Enum.TextXAlignment.Left
	ttl.Text = titleTxt
	ttl.ZIndex = 11

	local xBtn = Instance.new("TextButton", bar)
	xBtn.Size = UDim2.new(0, 22, 0, 22)
	xBtn.Position = UDim2.new(1, -27, 0, 5)
	xBtn.BackgroundColor3 = T.SurfaceUp
	xBtn.TextColor3 = T.Muted
	xBtn.Font = Enum.Font.GothamBold
	xBtn.TextSize = 10
	xBtn.Text = "✕"
	xBtn.ZIndex = 12
	addCorner(xBtn, 5)
	xBtn.MouseButton1Click:Connect(function() win.Visible = false end)

	table.insert(SubUIs, win)
	return win
end

local function makeSubToggle(parent, y, txt, onToggle)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(1, -20, 0, 32)
	b.Position = UDim2.new(0, 10, 0, y)
	b.BackgroundColor3 = T.Surface
	b.TextColor3 = T.Text
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 11
	b.Text = txt .. ": OFF"
	b.ZIndex = 11
	addCorner(b, 7)
	addStroke(b, T.Border, 1, 0.4)
	local active = false
	b.MouseButton1Click:Connect(function()
		active = not active
		onToggle(active)
	end)
	return b, function(val)
		active = val
		b.BackgroundColor3 = val and T.Accent or T.Surface
		b.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Text
		b.Text = txt .. (val and ": ON" or ": OFF")
	end
end

-- SUB-UI 1: TARGET HUB
local targetWin = createSubWindow("🎯 gdot // Target Hub", 248, 272, UDim2.new(0.03, 0, 0.16, 0))
local targetNameLbl = Instance.new("TextLabel", targetWin)
targetNameLbl.Size = UDim2.new(1, -76, 0, 28)
targetNameLbl.Position = UDim2.new(0, 38, 0, 40)
targetNameLbl.BackgroundColor3 = T.Surface
targetNameLbl.TextColor3 = T.Moon
targetNameLbl.Font = Enum.Font.GothamBold
targetNameLbl.TextSize = 11
targetNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
targetNameLbl.Text = "Mais Próximo"
targetNameLbl.ZIndex = 11
addCorner(targetNameLbl, 6)

local prevTargetBtn = Instance.new("TextButton", targetWin)
prevTargetBtn.Size = UDim2.new(0, 26, 0, 28)
prevTargetBtn.Position = UDim2.new(0, 8, 0, 40)
prevTargetBtn.BackgroundColor3 = T.SurfaceUp
prevTargetBtn.TextColor3 = T.Text
prevTargetBtn.Font = Enum.Font.GothamBold
prevTargetBtn.TextSize = 12
prevTargetBtn.Text = "<"
prevTargetBtn.ZIndex = 11
addCorner(prevTargetBtn, 6)

local nextTargetBtn = Instance.new("TextButton", targetWin)
nextTargetBtn.Size = UDim2.new(0, 26, 0, 28)
nextTargetBtn.Position = UDim2.new(1, -34, 0, 40)
nextTargetBtn.BackgroundColor3 = T.SurfaceUp
nextTargetBtn.TextColor3 = T.Text
nextTargetBtn.Font = Enum.Font.GothamBold
nextTargetBtn.TextSize = 12
nextTargetBtn.Text = ">"
nextTargetBtn.ZIndex = 11
addCorner(nextTargetBtn, 6)

local targetIdx = 0
local function cycleTarget(step)
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(list, p) end
	end
	targetIdx = targetIdx + step
	if targetIdx < 0 then targetIdx = #list end
	if targetIdx > #list then targetIdx = 0 end
	if targetIdx == 0 or not list[targetIdx] then
		State.SelectedPlayer = nil
		targetNameLbl.Text = "Mais Próximo"
	else
		State.SelectedPlayer = list[targetIdx]
		targetNameLbl.Text = list[targetIdx].DisplayName or list[targetIdx].Name
	end
	if State.SpectateActive then setSpectate(true) end
end
prevTargetBtn.MouseButton1Click:Connect(function() cycleTarget(-1) end)
nextTargetBtn.MouseButton1Click:Connect(function() cycleTarget(1) end)

local _, setTFollowVisual
local _, setTOrbitVisual
_, setTFollowVisual = makeSubToggle(targetWin, 76, "🔥 Sarrar (Andando)", function(on)
	if on then State.OrbitActive = false setTOrbitVisual(false) end
	State.FollowActive = on
	setTFollowVisual(on)
	if on then startFollowLoop() else stopFollowOrbit() end
end)

local bangSpdBtn = Instance.new("TextButton", targetWin)
bangSpdBtn.Size = UDim2.new(1, -20, 0, 26)
bangSpdBtn.Position = UDim2.new(0, 10, 0, 112)
bangSpdBtn.BackgroundColor3 = T.SurfaceUp
bangSpdBtn.TextColor3 = T.Accent
bangSpdBtn.Font = Enum.Font.Code
bangSpdBtn.TextSize = 10
bangSpdBtn.Text = "Ritmo Passos: Rápido (26)"
bangSpdBtn.ZIndex = 11
addCorner(bangSpdBtn, 6)
local bangPresets = { {lbl="Suave (18)", ws=18, tm=0.45}, {lbl="Rápido (26)", ws=26, tm=0.35}, {lbl="Turbo (36)", ws=36, tm=0.22} }
local bangIdx = 2
bangSpdBtn.MouseButton1Click:Connect(function()
	bangIdx = (bangIdx % #bangPresets) + 1
	State.BangWalkSpeed = bangPresets[bangIdx].ws
	State.BangMaxPhaseTime = bangPresets[bangIdx].tm
	bangSpdBtn.Text = "Ritmo Passos: " .. bangPresets[bangIdx].lbl
end)

_, setTOrbitVisual = makeSubToggle(targetWin, 144, "🪐 Orbitar Andando", function(on)
	if on then State.FollowActive = false setTFollowVisual(false) end
	State.OrbitActive = on
	setTOrbitVisual(on)
	if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setTSpecVisual = makeSubToggle(targetWin, 182, "👁 Espionar (Spectate)", function(on) setSpectate(on) end)

local tpOnceBtn = Instance.new("TextButton", targetWin)
tpOnceBtn.Size = UDim2.new(1, -20, 0, 32)
tpOnceBtn.Position = UDim2.new(0, 10, 0, 224)
tpOnceBtn.BackgroundColor3 = T.SurfaceUp
tpOnceBtn.TextColor3 = T.Moon
tpOnceBtn.Font = Enum.Font.GothamBold
tpOnceBtn.TextSize = 11
tpOnceBtn.Text = "⚡ Ir Até (1x)"
tpOnceBtn.ZIndex = 11
addCorner(tpOnceBtn, 7)
tpOnceBtn.MouseButton1Click:Connect(function()
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local tChar = getTargetCharacter()
	local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
	if root and tRoot then root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3) end
end)

-- SUB-UI 2: FE FÍSICAS
local physWin = createSubWindow("🌀 gdot // FE Físicas", 224, 240, UDim2.new(0.66, 0, 0.16, 0))
local _, setSpinVisual = makeSubToggle(physWin, 40, "🌀 Pião FE", function(on) setSpin(on) end)
local spinSpdBtn = Instance.new("TextButton", physWin)
spinSpdBtn.Size = UDim2.new(1, -20, 0, 26)
spinSpdBtn.Position = UDim2.new(0, 10, 0, 76)
spinSpdBtn.BackgroundColor3 = T.SurfaceUp
spinSpdBtn.TextColor3 = T.Accent
spinSpdBtn.Font = Enum.Font.Code
spinSpdBtn.TextSize = 10
spinSpdBtn.Text = "Força Pião: 35"
spinSpdBtn.ZIndex = 11
addCorner(spinSpdBtn, 6)
local spinSpeeds = {15, 35, 70, 120}
local spinIdx = 2
spinSpdBtn.MouseButton1Click:Connect(function()
	spinIdx = (spinIdx % #spinSpeeds) + 1
	State.SpinSpeed = spinSpeeds[spinIdx]
	spinSpdBtn.Text = "Força Pião: " .. State.SpinSpeed
	if State.SpinObj then State.SpinObj.AngularVelocity = Vector3.new(0, State.SpinSpeed, 0) end
end)
local _, setJitterVisual = makeSubToggle(physWin, 108, "⚡ FE Jitter / Tremer", function(on) setJitter(on) end)
local _, setFreezeVisual = makeSubToggle(physWin, 146, "🧊 Estátua (Freeze)", function(on) setFreeze(on) end)
local _, setLowGravVisual = makeSubToggle(physWin, 184, "🌙 Gravidade Lunar", function(on)
	State.LowGravActive = on
	Workspace.Gravity = on and 55 or State.OriginalGravity
end)

-- SUB-UI 3: MOBILE FLY
local flyWin = createSubWindow("🕊 gdot // Mobile Fly", 224, 180, UDim2.new(0.66, 0, 0.50, 0))
local _, setFlyVisual = makeSubToggle(flyWin, 40, "🕊 Voar (Analógico)", function(on)
	if on then startFly() else stopFly() end
end)
local flySpdBtn = Instance.new("TextButton", flyWin)
flySpdBtn.Size = UDim2.new(1, -20, 0, 28)
flySpdBtn.Position = UDim2.new(0, 10, 0, 78)
flySpdBtn.BackgroundColor3 = T.SurfaceUp
flySpdBtn.TextColor3 = T.Moon
flySpdBtn.Font = Enum.Font.Code
flySpdBtn.TextSize = 10
flySpdBtn.Text = "Velocidade Fly: 55"
flySpdBtn.ZIndex = 11
addCorner(flySpdBtn, 6)
local flySpeeds = {30, 55, 95, 150}
local flyIdx = 2
flySpdBtn.MouseButton1Click:Connect(function()
	flyIdx = (flyIdx % #flySpeeds) + 1
	State.FlySpeed = flySpeeds[flyIdx]
	flySpdBtn.Text = "Velocidade Fly: " .. State.FlySpeed
end)

local upBtn = Instance.new("TextButton", flyWin)
upBtn.Size = UDim2.new(0.5, -14, 0, 44)
upBtn.Position = UDim2.new(0, 10, 0, 116)
upBtn.BackgroundColor3 = T.Surface
upBtn.TextColor3 = T.Green
upBtn.Font = Enum.Font.GothamBold
upBtn.TextSize = 12
upBtn.Text = "▲ Subir"
upBtn.ZIndex = 11
addCorner(upBtn, 8)
addStroke(upBtn, T.Border, 1, 0.3)
blockDragOn(upBtn)

local downBtn = Instance.new("TextButton", flyWin)
downBtn.Size = UDim2.new(0.5, -14, 0, 44)
downBtn.Position = UDim2.new(0.5, 4, 0, 116)
downBtn.BackgroundColor3 = T.Surface
downBtn.TextColor3 = T.Red
downBtn.Font = Enum.Font.GothamBold
downBtn.TextSize = 12
downBtn.Text = "▼ Descer"
downBtn.ZIndex = 11
addCorner(downBtn, 8)
addStroke(downBtn, T.Border, 1, 0.3)
blockDragOn(downBtn)

upBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then State.FlyVert = 1 end
end)
upBtn.InputEnded:Connect(function() if State.FlyVert == 1 then State.FlyVert = 0 end end)
downBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then State.FlyVert = -1 end
end)
downBtn.InputEnded:Connect(function() if State.FlyVert == -1 then State.FlyVert = 0 end end)

-- SUB-UI 4: BARRA RÁPIDA FE
local animBarWin = createSubWindow("⚡ Barra Rápida FE", 248, 128, UDim2.new(0.03, 0, 0.65, 0))
local quickGrid = Instance.new("Frame", animBarWin)
quickGrid.Size = UDim2.new(1, -16, 1, -40)
quickGrid.Position = UDim2.new(0, 8, 0, 36)
quickGrid.BackgroundTransparency = 1
quickGrid.ZIndex = 11
local qLayout = Instance.new("UIGridLayout", quickGrid)
qLayout.CellSize = UDim2.new(0.5, -4, 0, 36)
qLayout.CellPadding = UDim2.new(0, 6, 0, 6)

for _, qIdx in ipairs({1, 2, 3}) do
	local entry = FE_ANIMS[qIdx]
	local qb = Instance.new("TextButton", quickGrid)
	qb.BackgroundColor3 = T.Surface
	qb.TextColor3 = T.Text
	qb.Font = Enum.Font.GothamSemibold
	qb.TextSize = 10
	qb.TextTruncate = Enum.TextTruncate.AtEnd
	qb.Text = entry.Name
	qb.ZIndex = 11
	addCorner(qb, 6)
	qb.MouseButton1Click:Connect(function()
		if State.CurrentAnim == entry then stopFEAnim() else playFEAnim(entry) end
	end)
end
local qStop = Instance.new("TextButton", quickGrid)
qStop.BackgroundColor3 = Color3.fromRGB(70, 28, 32)
qStop.TextColor3 = T.Red
qStop.Font = Enum.Font.GothamBold
qStop.TextSize = 10
qStop.Text = "■ Parar"
qStop.ZIndex = 11
addCorner(qStop, 6)
qStop.MouseButton1Click:Connect(stopFEAnim)

-- SUB-UI 5: PACOTES R15 FE
local packWin = createSubWindow("🎭 Pacotes FE (R15)", 246, 232, UDim2.new(0.36, 0, 0.25, 0))
local packScroll = Instance.new("ScrollingFrame", packWin)
packScroll.Size = UDim2.new(1, -14, 1, -42)
packScroll.Position = UDim2.new(0, 7, 0, 36)
packScroll.BackgroundTransparency = 1
packScroll.BorderSizePixel = 0
packScroll.ScrollBarThickness = 3
packScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
packScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
packScroll.ZIndex = 11
blockDragOn(packScroll)
local pkGrid = Instance.new("UIGridLayout", packScroll)
pkGrid.CellSize = UDim2.new(0.5, -4, 0, 32)
pkGrid.CellPadding = UDim2.new(0, 6, 0, 6)

for pName, pData in pairs(R15_PACKS) do
	local pb = Instance.new("TextButton", packScroll)
	pb.BackgroundColor3 = T.Surface
	pb.TextColor3 = T.Text
	pb.Font = Enum.Font.GothamSemibold
	pb.TextSize = 11
	pb.Text = pName
	pb.ZIndex = 12
	addCorner(pb, 6)
	pb.MouseButton1Click:Connect(function()
		local ok = applyR15Pack(pData)
		pb.Text = ok and ("✓ " .. pName) or "Requer R15"
		task.wait(1.2)
		pb.Text = pName
	end)
end
local resetPackBtn = Instance.new("TextButton", packScroll)
resetPackBtn.BackgroundColor3 = Color3.fromRGB(58, 30, 38)
resetPackBtn.TextColor3 = T.Red
resetPackBtn.Font = Enum.Font.GothamBold
resetPackBtn.TextSize = 11
resetPackBtn.Text = "Restaurar Padrão"
resetPackBtn.ZIndex = 12
addCorner(resetPackBtn, 6)
resetPackBtn.MouseButton1Click:Connect(function()
	if State.OriginalAnimateIds then applyR15Pack(State.OriginalAnimateIds) end
end)

-- SUB-UI 6: VISUAL DO AVATAR
local visWin = createSubWindow("🎨 Visual Avatar", 234, 268, UDim2.new(0.35, 0, 0.14, 0))
local _, setGhostVisual = makeSubToggle(visWin, 40, "👻 Corpo Fantasma", function(on)
	State.GhostActive = on
	local char = LocalPlayer.Character
	if char then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				p.Transparency = on and 0.65 or 0
			end
		end
	end
end)

local _, setGlowVisual = makeSubToggle(visWin, 78, "💡 Aura / Luz Pessoal", function(on)
	if State.LightObj then pcall(function() State.LightObj:Destroy() end) State.LightObj = nil end
	if on then
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local pl = Instance.new("PointLight")
			pl.Range = 28
			pl.Brightness = 2.5
			pl.Color = T.Moon
			pl.Parent = root
			State.LightObj = pl
		end
	end
end)

local headlessBtn = Instance.new("TextButton", visWin)
headlessBtn.Size = UDim2.new(1, -20, 0, 32)
headlessBtn.Position = UDim2.new(0, 10, 0, 116)
headlessBtn.BackgroundColor3 = T.Surface
headlessBtn.TextColor3 = T.Text
headlessBtn.Font = Enum.Font.GothamSemibold
headlessBtn.TextSize = 11
headlessBtn.Text = "🎃 Headless: OFF"
headlessBtn.ZIndex = 11
addCorner(headlessBtn, 7)

local korbloxBtn = Instance.new("TextButton", visWin)
korbloxBtn.Size = UDim2.new(1, -20, 0, 32)
korbloxBtn.Position = UDim2.new(0, 10, 0, 154)
korbloxBtn.BackgroundColor3 = T.Surface
korbloxBtn.TextColor3 = T.Text
korbloxBtn.Font = Enum.Font.GothamSemibold
korbloxBtn.TextSize = 11
korbloxBtn.Text = "🦵 Korblox: OFF"
korbloxBtn.ZIndex = 11
addCorner(korbloxBtn, 7)

local function syncHeadlessBtn(val)
	headlessBtn.BackgroundColor3 = val and T.Accent or T.Surface
	headlessBtn.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Text
	headlessBtn.Text = val and "🎃 Headless: ON" or "🎃 Headless: OFF"
end

local function syncKorbloxBtn(val)
	korbloxBtn.BackgroundColor3 = val and T.Accent or T.Surface
	korbloxBtn.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Text
	korbloxBtn.Text = val and "🦵 Korblox: ON" or "🦵 Korblox: OFF"
end

headlessBtn.MouseButton1Click:Connect(function()
	applyHeadlessState(not State.HeadlessActive)
	syncHeadlessBtn(State.HeadlessActive)
end)

korbloxBtn.MouseButton1Click:Connect(function()
	applyKorbloxState(not State.KorbloxActive)
	syncKorbloxBtn(State.KorbloxActive)
end)

local noAccBtn = Instance.new("TextButton", visWin)
noAccBtn.Size = UDim2.new(1, -20, 0, 32)
noAccBtn.Position = UDim2.new(0, 10, 0, 192)
noAccBtn.BackgroundColor3 = T.SurfaceUp
noAccBtn.TextColor3 = T.Text
noAccBtn.Font = Enum.Font.GothamSemibold
noAccBtn.TextSize = 11
noAccBtn.Text = "🎩 Ocultar Acessórios"
noAccBtn.ZIndex = 11
addCorner(noAccBtn, 7)
noAccBtn.MouseButton1Click:Connect(function()
	applyAccessoriesHiddenState(not State.AccHiddenActive)
	noAccBtn.Text = State.AccHiddenActive and "🎩 Acessórios Ocultos" or "🎩 Ocultar Acessórios"
end)

local resetVisBtn = Instance.new("TextButton", visWin)
resetVisBtn.Size = UDim2.new(1, -20, 0, 28)
resetVisBtn.Position = UDim2.new(0, 10, 0, 230)
resetVisBtn.BackgroundColor3 = Color3.fromRGB(58, 30, 38)
resetVisBtn.TextColor3 = T.Red
resetVisBtn.Font = Enum.Font.GothamBold
resetVisBtn.TextSize = 10
resetVisBtn.Text = "Restaurar Visual"
resetVisBtn.ZIndex = 11
addCorner(resetVisBtn, 6)
resetVisBtn.MouseButton1Click:Connect(function()
	applyHeadlessState(false)
	applyKorbloxState(false)
	applyAccessoriesHiddenState(false)
	State.GhostActive = false
	setGhostVisual(false)
	if State.LightObj then pcall(function() State.LightObj:Destroy() end) State.LightObj = nil end
	setGlowVisual(false)
	syncHeadlessBtn(false)
	syncKorbloxBtn(false)
	noAccBtn.Text = "🎩 Ocultar Acessórios"
	local char = LocalPlayer.Character
	if char then
		for _, p in ipairs(char:GetDescendants()) do
			if (p:IsA("BasePart") and p.Name ~= "HumanoidRootPart") or p:IsA("Decal") then p.Transparency = 0 end
		end
	end
end)

-- SUB-UI 7: RADAR DE JOGADORES
local radarWin = createSubWindow("📡 Radar & Teleporte", 254, 240, UDim2.new(0.35, 0, 0.45, 0))
local radarRefresh = Instance.new("TextButton", radarWin)
radarRefresh.Size = UDim2.new(1, -20, 0, 26)
radarRefresh.Position = UDim2.new(0, 10, 0, 38)
radarRefresh.BackgroundColor3 = T.SurfaceUp
radarRefresh.TextColor3 = T.Cyan
radarRefresh.Font = Enum.Font.GothamBold
radarRefresh.TextSize = 10
radarRefresh.Text = "↻ Atualizar Lista de Jogadores"
radarRefresh.ZIndex = 11
addCorner(radarRefresh, 6)

local radarScroll = Instance.new("ScrollingFrame", radarWin)
radarScroll.Size = UDim2.new(1, -16, 1, -76)
radarScroll.Position = UDim2.new(0, 8, 0, 68)
radarScroll.BackgroundTransparency = 1
radarScroll.BorderSizePixel = 0
radarScroll.ScrollBarThickness = 3
radarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
radarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
radarScroll.ZIndex = 11
blockDragOn(radarScroll)
local rLayout = Instance.new("UIListLayout", radarScroll)
rLayout.SortOrder = Enum.SortOrder.LayoutOrder
rLayout.Padding = UDim.new(0, 4)

local function refreshRadar()
	for _, c in ipairs(radarScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local row = Instance.new("Frame", radarScroll)
			row.Size = UDim2.new(1, -4, 0, 28)
			row.BackgroundColor3 = T.Surface
			row.ZIndex = 12
			addCorner(row, 6)

			local tRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			local dStr = (myRoot and tRoot) and string.format("%.0fm", (myRoot.Position - tRoot.Position).Magnitude) or "--"

			local nl = Instance.new("TextLabel", row)
			nl.Size = UDim2.new(1, -86, 1, 0)
			nl.Position = UDim2.new(0, 8, 0, 0)
			nl.BackgroundTransparency = 1
			nl.TextColor3 = T.Text
			nl.Font = Enum.Font.Gotham
			nl.TextSize = 10
			nl.TextXAlignment = Enum.TextXAlignment.Left
			nl.TextTruncate = Enum.TextTruncate.AtEnd
			nl.Text = string.format("%s (%s)", plr.DisplayName, dStr)
			nl.ZIndex = 12

			local tpB = Instance.new("TextButton", row)
			tpB.Size = UDim2.new(0, 34, 0, 20)
			tpB.Position = UDim2.new(1, -76, 0, 4)
			tpB.BackgroundColor3 = T.Accent
			tpB.TextColor3 = Color3.fromRGB(10, 12, 20)
			tpB.Font = Enum.Font.GothamBold
			tpB.TextSize = 9
			tpB.Text = "Ir"
			tpB.ZIndex = 12
			addCorner(tpB, 4)
			tpB.MouseButton1Click:Connect(function()
				local mr = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				local tr = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if mr and tr then mr.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
			end)

			local spB = Instance.new("TextButton", row)
			spB.Size = UDim2.new(0, 36, 0, 20)
			spB.Position = UDim2.new(1, -39, 0, 4)
			spB.BackgroundColor3 = T.SurfaceUp
			spB.TextColor3 = T.Text
			spB.Font = Enum.Font.GothamBold
			spB.TextSize = 9
			spB.Text = "Ver"
			spB.ZIndex = 12
			addCorner(spB, 4)
			spB.MouseButton1Click:Connect(function()
				State.SelectedPlayer = plr
				targetNameLbl.Text = plr.DisplayName
				setSpectate(true)
				setTSpecVisual(true)
			end)
		end
	end
end
radarRefresh.MouseButton1Click:Connect(refreshRadar)

-- =========================================================================
-- JANELA PRINCIPAL DO GDOT HUB
-- =========================================================================
local mainFrame = Instance.new("Frame", hubGui)
mainFrame.Size = UDim2.new(0, 515, 0, 314)
mainFrame.Position = UDim2.new(0.5, -257, 0.5, -157)
mainFrame.BackgroundColor3 = T.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
addCorner(mainFrame, 14)
addStroke(mainFrame, T.Border, 1.3, 0.2)
makeMovable(mainFrame, mainFrame, true)

local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, 124, 1, 0)
sidebar.BackgroundColor3 = T.Sidebar
sidebar.BorderSizePixel = 0
addGradient(sidebar, Color3.fromRGB(18, 22, 34), Color3.fromRGB(11, 13, 20), 180)

local sbLine = Instance.new("Frame", sidebar)
sbLine.Size = UDim2.new(0, 1, 1, 0)
sbLine.Position = UDim2.new(1, -1, 0, 0)
sbLine.BackgroundColor3 = T.Border
sbLine.BackgroundTransparency = 0.45
sbLine.BorderSizePixel = 0

local brandLbl = Instance.new("TextLabel", sidebar)
brandLbl.Size = UDim2.new(1, -16, 0, 26)
brandLbl.Position = UDim2.new(0, 12, 0, 10)
brandLbl.BackgroundTransparency = 1
brandLbl.TextColor3 = T.Moon
brandLbl.Font = Enum.Font.GothamBold
brandLbl.TextSize = 17
brandLbl.TextXAlignment = Enum.TextXAlignment.Left
brandLbl.Text = "🌙 gdot"

local verLbl = Instance.new("TextLabel", sidebar)
verLbl.Size = UDim2.new(1, -16, 0, 14)
verLbl.Position = UDim2.new(0, 14, 0, 34)
verLbl.BackgroundTransparency = 1
verLbl.TextColor3 = T.Cyan
verLbl.Font = Enum.Font.Code
verLbl.TextSize = 9
verLbl.TextXAlignment = Enum.TextXAlignment.Left
verLbl.Text = "v4.5 • " .. getRigType()

local tabList = Instance.new("Frame", sidebar)
tabList.Size = UDim2.new(1, -14, 1, -60)
tabList.Position = UDim2.new(0, 7, 0, 54)
tabList.BackgroundTransparency = 1
local tlLayout = Instance.new("UIListLayout", tabList)
tlLayout.SortOrder = Enum.SortOrder.LayoutOrder
tlLayout.Padding = UDim.new(0, 4)

local rightArea = Instance.new("Frame", mainFrame)
rightArea.Size = UDim2.new(1, -124, 1, 0)
rightArea.Position = UDim2.new(0, 124, 0, 0)
rightArea.BackgroundTransparency = 1

local topBar = Instance.new("Frame", rightArea)
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundTransparency = 1

local tabTitleLbl = Instance.new("TextLabel", topBar)
tabTitleLbl.Size = UDim2.new(1, -80, 1, 0)
tabTitleLbl.Position = UDim2.new(0, 12, 0, 0)
tabTitleLbl.BackgroundTransparency = 1
tabTitleLbl.TextColor3 = T.Text
tabTitleLbl.Font = Enum.Font.GothamBold
tabTitleLbl.TextSize = 12
tabTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
tabTitleLbl.Text = "🏠 Início"

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 26, 0, 24)
minBtn.Position = UDim2.new(1, -60, 0, 7)
minBtn.BackgroundColor3 = T.Surface
minBtn.TextColor3 = T.Text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.Text = "—"
addCorner(minBtn, 6)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 26, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 7)
closeBtn.BackgroundColor3 = Color3.fromRGB(68, 26, 30)
closeBtn.TextColor3 = T.Red
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
closeBtn.Text = "✕"
addCorner(closeBtn, 6)

local tbLine = Instance.new("Frame", rightArea)
tbLine.Size = UDim2.new(1, -20, 0, 1)
tbLine.Position = UDim2.new(0, 10, 0, 38)
tbLine.BackgroundColor3 = T.Border
tbLine.BackgroundTransparency = 0.5
tbLine.BorderSizePixel = 0

local contentHolder = Instance.new("Frame", rightArea)
contentHolder.Size = UDim2.new(1, -16, 1, -70)
contentHolder.Position = UDim2.new(0, 8, 0, 42)
contentHolder.BackgroundTransparency = 1

local footerLbl = Instance.new("TextLabel", rightArea)
footerLbl.Size = UDim2.new(1, -20, 0, 20)
footerLbl.Position = UDim2.new(0, 10, 1, -24)
footerLbl.BackgroundTransparency = 1
footerLbl.TextColor3 = T.Muted
footerLbl.Font = Enum.Font.Code
footerLbl.TextSize = 10
footerLbl.TextXAlignment = Enum.TextXAlignment.Left
footerLbl.TextTruncate = Enum.TextTruncate.AtEnd
footerLbl.Text = "Alvo próximo: Calculando..."

-- =========================================================================
-- ABAS & CONSTRUTORES
-- =========================================================================
local Tabs, TabButtons = {}, {}

local function createTabPage(id, label)
	local btn = Instance.new("TextButton", tabList)
	btn.Size = UDim2.new(1, 0, 0, 31)
	btn.BackgroundColor3 = T.Surface
	btn.BackgroundTransparency = 1
	btn.TextColor3 = T.Muted
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Text = "   " .. label
	addCorner(btn, 7)

	local ind = Instance.new("Frame", btn)
	ind.Size = UDim2.new(0, 3, 0, 16)
	ind.Position = UDim2.new(0, 2, 0.5, -8)
	ind.BackgroundColor3 = T.Accent
	ind.Visible = false
	addCorner(ind, 9)

	local page = Instance.new("ScrollingFrame", contentHolder)
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = T.Border
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Visible = false
	blockDragOn(page)

	local layout = Instance.new("UIListLayout", page)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 7)

	Tabs[id] = page
	TabButtons[id] = { btn = btn, ind = ind, label = label }

	btn.MouseButton1Click:Connect(function()
		for k, p in pairs(Tabs) do
			local act = (k == id)
			p.Visible = act
			TabButtons[k].btn.BackgroundTransparency = act and 0 or 1
			TabButtons[k].btn.TextColor3 = act and T.Moon or T.Muted
			TabButtons[k].ind.Visible = act
		end
		tabTitleLbl.Text = label
	end)
	return page
end

local function addActionBtn(parent, title, sub, badgeTxt, onClick)
	local card = Instance.new("TextButton", parent)
	card.Size = UDim2.new(1, -6, 0, sub and 48 or 38)
	card.BackgroundColor3 = T.Surface
	card.Text = ""
	addCorner(card, 8)
	addStroke(card, T.Border, 1, 0.45)

	local tLbl = Instance.new("TextLabel", card)
	tLbl.Size = UDim2.new(1, -94, 0, 18)
	tLbl.Position = UDim2.new(0, 12, 0, sub and 6 or 10)
	tLbl.BackgroundTransparency = 1
	tLbl.TextColor3 = T.Text
	tLbl.Font = Enum.Font.GothamSemibold
	tLbl.TextSize = 12
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Text = title

	if sub then
		local sLbl = Instance.new("TextLabel", card)
		sLbl.Size = UDim2.new(1, -94, 0, 14)
		sLbl.Position = UDim2.new(0, 12, 0, 26)
		sLbl.BackgroundTransparency = 1
		sLbl.TextColor3 = T.Muted
		sLbl.Font = Enum.Font.Gotham
		sLbl.TextSize = 10
		sLbl.TextXAlignment = Enum.TextXAlignment.Left
		sLbl.Text = sub
	end

	local badge = Instance.new("TextLabel", card)
	badge.Size = UDim2.new(0, 74, 0, 24)
	badge.Position = UDim2.new(1, -84, 0.5, -12)
	badge.BackgroundColor3 = T.SurfaceUp
	badge.TextColor3 = T.Accent
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 10
	badge.Text = badgeTxt or "Abrir"
	addCorner(badge, 6)

	card.MouseButton1Click:Connect(function() onClick(card, badge) end)
	return card, badge
end

local function addToggleCard(parent, title, sub, onChange)
	local active = false
	local card, badge = addActionBtn(parent, title, sub, "OFF", function(_, b)
		active = not active
		b.BackgroundColor3 = active and T.Accent or T.SurfaceUp
		b.TextColor3 = active and Color3.fromRGB(10, 12, 20) or T.Muted
		b.Text = active and "ON" or "OFF"
		onChange(active)
	end)
	badge.TextColor3 = T.Muted
	return card, function(val)
		active = val
		badge.BackgroundColor3 = val and T.Accent or T.SurfaceUp
		badge.TextColor3 = val and Color3.fromRGB(10, 12, 20) or T.Muted
		badge.Text = val and "ON" or "OFF"
	end
end

local pHome   = createTabPage("home",   "🏠 Início")
local pAvatar = createTabPage("avatar", "🎭 Avatar")
local pFun    = createTabPage("fun",    "🎉 Fun")
local pAnims  = createTabPage("anims",  "🕺 FE Anims")
local pSua    = createTabPage("sua",    "👤 Sua")
local pCfg    = createTabPage("cfg",    "⚙ Ajustes")

-- --- ABA 1: INÍCIO ---
local infoBox = Instance.new("Frame", pHome)
infoBox.Size = UDim2.new(1, -6, 0, 74)
infoBox.BackgroundColor3 = T.Surface
addCorner(infoBox, 8)
addStroke(infoBox, T.Border, 1, 0.4)

local infoTxt = Instance.new("TextLabel", infoBox)
infoTxt.Size = UDim2.new(1, -20, 1, -12)
infoTxt.Position = UDim2.new(0, 10, 0, 6)
infoTxt.BackgroundTransparency = 1
infoTxt.TextColor3 = T.Text
infoTxt.Font = Enum.Font.Gotham
infoTxt.TextSize = 11
infoTxt.TextXAlignment = Enum.TextXAlignment.Left
infoTxt.TextYAlignment = Enum.TextYAlignment.Top
infoTxt.TextWrapped = true
infoTxt.Text = string.format(
	"Jogo: %s\nExecutor: %s  |  Rig Detectado: %s\nMotor: Avatar Multi-Camada FE + 24 Anims + Sarrar Walk",
	GameName, detectExecutor(), getRigType()
)

local panicStopAll
addActionBtn(pHome, "🛑 Parar Tudo (Reset Geral)", "Desliga Sarrar, Anims, Fly, Spin, Noclip e Câmera", "Parar", function(_, b)
	panicStopAll()
	b.Text = "✓ Limpo"
	task.wait(1)
	b.Text = "Parar"
end)

addActionBtn(pHome, "📷 Restaurar Câmera", "Volta a visão para o seu próprio personagem", "Resetar", function()
	setSpectate(false)
	setTSpecVisual(false)
end)

-- --- ABA 2: AVATAR (MULTI-CAMADA FE + REMOTES + PHYSICS + VISUAL) ---
local avatarStatusLbl = Instance.new("TextLabel", pAvatar)
avatarStatusLbl.Size = UDim2.new(1, -6, 0, 34)
avatarStatusLbl.BackgroundColor3 = T.Surface
avatarStatusLbl.TextColor3 = T.Cyan
avatarStatusLbl.Font = Enum.Font.Code
avatarStatusLbl.TextSize = 10
avatarStatusLbl.TextWrapped = true
avatarStatusLbl.Text = "Pronto: Scanner de Remotes + Description + Network FE"
addCorner(avatarStatusLbl, 7)
addStroke(avatarStatusLbl, T.Border, 1, 0.45)

-- Bloco 1: Copiar Avatar (Nome, UserId ou Alvo)
local copyBox = Instance.new("Frame", pAvatar)
copyBox.Size = UDim2.new(1, -6, 0, 74)
copyBox.BackgroundColor3 = T.Surface
addCorner(copyBox, 8)
addStroke(copyBox, T.Border, 1, 0.45)

local copyInput = Instance.new("TextBox", copyBox)
copyInput.Size = UDim2.new(1, -116, 0, 28)
copyInput.Position = UDim2.new(0, 10, 0, 8)
copyInput.BackgroundColor3 = T.Bg
copyInput.TextColor3 = T.Text
copyInput.PlaceholderText = "Nome ou UserId (vazio = Alvo)"
copyInput.PlaceholderColor3 = T.Muted
copyInput.Font = Enum.Font.Code
copyInput.TextSize = 10
copyInput.Text = ""
copyInput.ClearTextOnFocus = false
addCorner(copyInput, 6)
addStroke(copyInput, T.Border, 1, 0.5)
blockDragOn(copyInput)

local copyApplyBtn = Instance.new("TextButton", copyBox)
copyApplyBtn.Size = UDim2.new(0, 92, 0, 28)
copyApplyBtn.Position = UDim2.new(1, -102, 0, 8)
copyApplyBtn.BackgroundColor3 = T.Accent
copyApplyBtn.TextColor3 = Color3.fromRGB(10, 12, 20)
copyApplyBtn.Font = Enum.Font.GothamBold
copyApplyBtn.TextSize = 10
copyApplyBtn.Text = "Copiar Avatar"
addCorner(copyApplyBtn, 6)

local copyTargetQuickBtn = Instance.new("TextButton", copyBox)
copyTargetQuickBtn.Size = UDim2.new(0.5, -14, 0, 24)
copyTargetQuickBtn.Position = UDim2.new(0, 10, 0, 42)
copyTargetQuickBtn.BackgroundColor3 = T.SurfaceUp
copyTargetQuickBtn.TextColor3 = T.Moon
copyTargetQuickBtn.Font = Enum.Font.GothamSemibold
copyTargetQuickBtn.TextSize = 10
copyTargetQuickBtn.Text = "🎯 Copiar Alvo"
addCorner(copyTargetQuickBtn, 6)

local spawnDummyCheck = true
local dummyToggleBtn = Instance.new("TextButton", copyBox)
dummyToggleBtn.Size = UDim2.new(0.5, -14, 0, 24)
dummyToggleBtn.Position = UDim2.new(0.5, 4, 0, 42)
dummyToggleBtn.BackgroundColor3 = T.SurfaceUp
dummyToggleBtn.TextColor3 = T.Green
dummyToggleBtn.Font = Enum.Font.GothamSemibold
dummyToggleBtn.TextSize = 10
dummyToggleBtn.Text = "Clone 3D Fallback: ON"
addCorner(dummyToggleBtn, 6)
dummyToggleBtn.MouseButton1Click:Connect(function()
	spawnDummyCheck = not spawnDummyCheck
	dummyToggleBtn.TextColor3 = spawnDummyCheck and T.Green or T.Muted
	dummyToggleBtn.Text = "Clone 3D Fallback: " .. (spawnDummyCheck and "ON" or "OFF")
end)

copyApplyBtn.MouseButton1Click:Connect(function()
	avatarStatusLbl.TextColor3 = T.Yellow
	avatarStatusLbl.Text = "Buscando avatar & disparando remotes..."
	task.spawn(function()
		local ok, msg = cloneAvatarAppearance(copyInput.Text, spawnDummyCheck)
		avatarStatusLbl.TextColor3 = ok and T.Green or T.Red
		avatarStatusLbl.Text = msg
	end)
end)

copyTargetQuickBtn.MouseButton1Click:Connect(function()
	avatarStatusLbl.TextColor3 = T.Yellow
	avatarStatusLbl.Text = "Copiando alvo selecionado/próximo..."
	task.spawn(function()
		local ok, msg = cloneAvatarAppearance("", spawnDummyCheck)
		avatarStatusLbl.TextColor3 = ok and T.Green or T.Red
		avatarStatusLbl.Text = msg
	end)
end)

-- Bloco 2: Adicionar Item por Asset ID
local itemBox = Instance.new("Frame", pAvatar)
itemBox.Size = UDim2.new(1, -6, 0, 46)
itemBox.BackgroundColor3 = T.Surface
addCorner(itemBox, 8)
addStroke(itemBox, T.Border, 1, 0.45)

local itemInput = Instance.new("TextBox", itemBox)
itemInput.Size = UDim2.new(1, -116, 0, 28)
itemInput.Position = UDim2.new(0, 10, 0.5, -14)
itemInput.BackgroundColor3 = T.Bg
itemInput.TextColor3 = T.Text
itemInput.PlaceholderText = "ID do Item (ex: 139610147)"
itemInput.PlaceholderColor3 = T.Muted
itemInput.Font = Enum.Font.Code
itemInput.TextSize = 10
itemInput.Text = ""
itemInput.ClearTextOnFocus = false
addCorner(itemInput, 6)
addStroke(itemInput, T.Border, 1, 0.5)
blockDragOn(itemInput)

local itemAddBtn = Instance.new("TextButton", itemBox)
itemAddBtn.Size = UDim2.new(0, 92, 0, 28)
itemAddBtn.Position = UDim2.new(1, -102, 0.5, -14)
itemAddBtn.BackgroundColor3 = T.Cyan
itemAddBtn.TextColor3 = Color3.fromRGB(10, 12, 20)
itemAddBtn.Font = Enum.Font.GothamBold
itemAddBtn.TextSize = 10
itemAddBtn.Text = "+ Add Item"
addCorner(itemAddBtn, 6)

itemAddBtn.MouseButton1Click:Connect(function()
	avatarStatusLbl.TextColor3 = T.Yellow
	avatarStatusLbl.Text = "Tentando equipar item (Remotes + Rig)..."
	task.spawn(function()
		local ok, msg = addItemByAssetId(itemInput.Text)
		avatarStatusLbl.TextColor3 = ok and T.Green or T.Red
		avatarStatusLbl.Text = msg
	end)
end)

-- Bloco 3: Headless & Korblox Multi-Camada
local _, setAvatarHeadlessCard = addToggleCard(pAvatar, "🎃 Headless (Multi-Camada)", "Dispara Remotes + Description (134082579) + Rig", function(on)
	applyHeadlessState(on)
	syncHeadlessBtn(on)
end)

local _, setAvatarKorbloxCard = addToggleCard(pAvatar, "🦵 Korblox (Multi-Camada)", "Dispara Remotes + Description (139607718) + Rig", function(on)
	applyKorbloxState(on)
	syncKorbloxBtn(on)
end)

-- Bloco 4: FE Real 100% visível para todos (Network Ownership dos seus acessórios equipados)
local _, setFEHatAuraCard = addToggleCard(pAvatar, "🪐 FE Aura de Acessórios (Geral Vê)", "Orbita seus chapéus/acessórios equipados via física FE", function(on)
	if on then
		startFEHatOrbitTarget("aura")
		avatarStatusLbl.TextColor3 = T.Green
		avatarStatusLbl.Text = "FE Aura ON: todos os players veem seus acessórios orbitando!"
	else
		stopFEHatMode()
		avatarStatusLbl.TextColor3 = T.Cyan
		avatarStatusLbl.Text = "FE Aura desligada"
	end
end)

local _, setFEHatTargetCard = addToggleCard(pAvatar, "🎯 FE Jogar Acessórios no Alvo", "Faz seus acessórios equipados orbitarem o alvo (Geral Vê)", function(on)
	if on then
		startFEHatOrbitTarget("target")
		avatarStatusLbl.TextColor3 = T.Green
		avatarStatusLbl.Text = "FE Target Hats ON: acessórios no alvo visíveis para todos!"
	else
		stopFEHatMode()
		avatarStatusLbl.TextColor3 = T.Cyan
		avatarStatusLbl.Text = "FE Target Hats desligado"
	end
end)

addActionBtn(pAvatar, "🔍 Escanear Remotes de Avatar no Jogo", "Detecta se este jogo possui RemoteEvent de avatar aberta", "Escanear", function(_, b)
	local rems = findAvatarRemotes()
	local total = #rems.equip + #rems.description + #rems.clone + #rems.bundle + #rems.bodyPart
	avatarStatusLbl.TextColor3 = (total > 0) and T.Green or T.Yellow
	avatarStatusLbl.Text = string.format("Scanner: %d remote(s) de avatar/catálogo encontrada(s) neste jogo", total)
	b.Text = tostring(total) .. " FE"
	task.wait(1.5)
	b.Text = "Escanear"
end)

addActionBtn(pAvatar, "🧹 Limpar Clone / Itens Adicionados", "Remove boneco clone e reseta acessórios", "Limpar", function(_, b)
	stopFEHatMode()
	setFEHatAuraCard(false)
	setFEHatTargetCard(false)
	if State.DummyCloneModel then
		pcall(function() State.DummyCloneModel:Destroy() end)
		State.DummyCloneModel = nil
	end
	State.AddedAssetIds = {}
	avatarStatusLbl.TextColor3 = T.Cyan
	avatarStatusLbl.Text = "Clone e efeitos de avatar limpos"
	b.Text = "✓ Limpo"
	task.wait(1)
	b.Text = "Limpar"
end)

-- --- ABA 3: FUN ---
addActionBtn(pFun, "🎯 Target Hub (Sub-UI)", "Escolher player, Sarrar andando, Orbitar e Espionar", "Abrir UI", function()
	targetWin.Visible = not targetWin.Visible
end)

addActionBtn(pFun, "🌀 FE Spin & Físicas (Sub-UI)", "Pião FE, Jitter, Estátua e Gravidade Lunar", "Abrir UI", function()
	physWin.Visible = not physWin.Visible
end)

local _, setSarrarQuick = addToggleCard(pFun, "🔥 Sarrar no Mais Próximo (Andando)", "Anda até atrás e vai/volta andando sem grudar", function(on)
	State.SelectedPlayer = nil
	State.OrbitActive = false
	setTOrbitVisual(false)
	State.FollowActive = on
	setTFollowVisual(on)
	if on then startFollowLoop() else stopFollowOrbit() end
end)

local _, setLookQuick = addToggleCard(pFun, "👀 Encarar Jogador Mais Próximo", "Mantém seu avatar virado para o player próximo", function(on)
	setLookNearest(on)
end)

local _, setCrazyWalkVisual = addToggleCard(pFun, "🤪 Andar Cartoon (5x Anim)", "Acelera a animação dos passos no servidor", function(on)
	State.CrazyWalkActive = on
end)

addActionBtn(pFun, "🪑 Sentar em Qualquer Lugar", "Força o estado de sentado onde você estiver", "Sentar", function()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.Sit = true end
end)

-- --- ABA 4: FE ANIMS ---
addActionBtn(pAnims, "⚡ Barra Rápida FE (Sub-UI)", "Mini painel flutuante com atalhos rápidos", "Abrir UI", function()
	animBarWin.Visible = not animBarWin.Visible
end)

local animCtrlRow = Instance.new("Frame", pAnims)
animCtrlRow.Size = UDim2.new(1, -6, 0, 34)
animCtrlRow.BackgroundTransparency = 1

local spdCycleBtn = Instance.new("TextButton", animCtrlRow)
spdCycleBtn.Size = UDim2.new(0.55, -3, 1, 0)
spdCycleBtn.BackgroundColor3 = T.SurfaceUp
spdCycleBtn.TextColor3 = T.Moon
spdCycleBtn.Font = Enum.Font.Code
spdCycleBtn.TextSize = 11
spdCycleBtn.Text = "Velocidade: 1.4x"
addCorner(spdCycleBtn, 7)

local stopAnimBtn = Instance.new("TextButton", animCtrlRow)
stopAnimBtn.Size = UDim2.new(0.45, -3, 1, 0)
stopAnimBtn.Position = UDim2.new(0.55, 3, 0, 0)
stopAnimBtn.BackgroundColor3 = Color3.fromRGB(70, 28, 32)
stopAnimBtn.TextColor3 = T.Red
stopAnimBtn.Font = Enum.Font.GothamBold
stopAnimBtn.TextSize = 11
stopAnimBtn.Text = "■ Parar Anim"
addCorner(stopAnimBtn, 7)

local animGridHolder = Instance.new("Frame", pAnims)
animGridHolder.Size = UDim2.new(1, -6, 0, 0)
animGridHolder.AutomaticSize = Enum.AutomaticSize.Y
animGridHolder.BackgroundTransparency = 1
local agLayout = Instance.new("UIGridLayout", animGridHolder)
agLayout.CellSize = UDim2.new(0.5, -4, 0, 36)
agLayout.CellPadding = UDim2.new(0, 6, 0, 6)

local animCards = {}
for _, entry in ipairs(FE_ANIMS) do
	local c = Instance.new("TextButton", animGridHolder)
	c.BackgroundColor3 = T.Surface
	c.TextColor3 = T.Text
	c.Font = Enum.Font.GothamSemibold
	c.TextSize = 10
	c.TextTruncate = Enum.TextTruncate.AtEnd
	c.Text = entry.Name
	addCorner(c, 7)
	addStroke(c, T.Border, 1, 0.45)
	animCards[entry.Name] = c

	c.MouseButton1Click:Connect(function()
		if State.CurrentAnim == entry then
			stopFEAnim()
			c.BackgroundColor3 = T.Surface
			c.TextColor3 = T.Text
		else
			playFEAnim(entry)
			for n, btn in pairs(animCards) do
				local act = (n == entry.Name)
				btn.BackgroundColor3 = act and T.Accent or T.Surface
				btn.TextColor3 = act and Color3.fromRGB(10, 12, 20) or T.Text
			end
		end
	end)
end

local animSpeeds = { 0.7, 1.0, 1.4, 2.2, 3.5 }
local animSpdIdx = 3
spdCycleBtn.MouseButton1Click:Connect(function()
	animSpdIdx = (animSpdIdx % #animSpeeds) + 1
	State.AnimSpeed = animSpeeds[animSpdIdx]
	spdCycleBtn.Text = "Velocidade: " .. State.AnimSpeed .. "x"
end)

stopAnimBtn.MouseButton1Click:Connect(function()
	stopFEAnim()
	for _, btn in pairs(animCards) do
		btn.BackgroundColor3 = T.Surface
		btn.TextColor3 = T.Text
	end
end)

-- --- ABA 5: SUA ---
addActionBtn(pSua, "🕊 Mobile Fly (Sub-UI)", "Voo pelo analógico + botões táteis Subir/Descer", "Abrir UI", function()
	flyWin.Visible = not flyWin.Visible
end)

addActionBtn(pSua, "⚡ Botão Dash Flutuante", "Mostra botão móvel ⚡ DASH na tela para impulso rápido", "Mostrar", function(_, b)
	dashFloatBtn.Visible = not dashFloatBtn.Visible
	b.Text = dashFloatBtn.Visible and "Ocultar" or "Mostrar"
end)

addActionBtn(pSua, "📡 Radar & Teleporte (Sub-UI)", "Veja distâncias e vá/assista qualquer player", "Abrir UI", function()
	radarWin.Visible = not radarWin.Visible
	if radarWin.Visible then refreshRadar() end
end)

addActionBtn(pSua, "🎭 Pacotes de Andar/Idle FE (Sub-UI)", "Levitation, Zombie, Ninja, Vampire, Robot (R15)", "Abrir UI", function()
	packWin.Visible = not packWin.Visible
end)

addActionBtn(pSua, "🎨 Visual Avatar (Sub-UI)", "Headless, Korblox, Fantasma, Luz e Acessórios", "Abrir UI", function()
	visWin.Visible = not visWin.Visible
end)

addActionBtn(pSua, "🧰 BTools Local (Inventário)", "Dá ferramentas de Apagar, Copiar e Mover (Local)", "Pegar", function(_, b)
	giveBTools()
	b.Text = "✓ Entregue"
	task.wait(1.2)
	b.Text = "Pegar"
end)

local _, setAntiFlingVisual = addToggleCard(pSua, "🛡 Anti-Fling (Proteção)", "Impede outros jogadores de arremessarem você", function(on)
	setAntiFling(on)
end)

local _, setAirWalkVisual = addToggleCard(pSua, "☁ Andar no Ar (Air Walk)", "Plataforma invisível para andar pelo céu", function(on)
	setAirWalk(on)
end)

local _, setEspVisual = addToggleCard(pSua, "👁 ESP Jogadores Completo", "Highlight + Nome + Vida + Distância em metros", function(on)
	setESP(on)
end)

local _, setTpWalkVisual = addToggleCard(pSua, "💨 TP-Walk (Bypass Speed)", "Acelera a corrida mesmo em jogos que travam WalkSpeed", function(on)
	State.TpWalkActive = on
end)

local walkSpeeds = { 16, 28, 45, 75, 110 }
local wsIdx = 1
addActionBtn(pSua, "👟 Velocidade (WalkSpeed)", "Altera a velocidade da sua corrida", "16", function(_, b)
	wsIdx = (wsIdx % #walkSpeeds) + 1
	State.CustomWalkSpeed = walkSpeeds[wsIdx]
	b.Text = tostring(State.CustomWalkSpeed)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = State.CustomWalkSpeed end
end)

local jumpPowers = { 50, 85, 130, 180 }
local jpIdx = 1
addActionBtn(pSua, "🦘 Força do Pulo (JumpPower)", "Altera a altura do seu pulo", "50", function(_, b)
	jpIdx = (jpIdx % #jumpPowers) + 1
	State.CustomJumpPower = jumpPowers[jpIdx]
	b.Text = tostring(State.CustomJumpPower)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		if hum.UseJumpPower then hum.JumpPower = State.CustomJumpPower else hum.JumpHeight = State.CustomJumpPower * 0.144 end
	end
end)

local _, setInfJumpVisual = addToggleCard(pSua, "☁ Pulo Infinito", "Pule livremente no ar", function(on) State.InfJumpActive = on end)
local _, setBhopVisual = addToggleCard(pSua, "🐇 Bunny Hop (Auto Pulo)", "Pula automaticamente ao correr", function(on) State.BhopActive = on end)
local _, setNoclipVisual = addToggleCard(pSua, "👻 Noclip", "Atravesse paredes e objetos sólidos", function(on) setNoclip(on) end)
local _, setFbVisual = addToggleCard(pSua, "☀ FullBright (Visão Noturna)", "Clareia mapas muito escuros", function(on) setFullBright(on) end)
local _, setZoomVisual = addToggleCard(pSua, "🔭 Zoom Infinito", "Destrava o zoom máximo da câmera", function(on)
	State.UnzoomActive = on
	LocalPlayer.CameraMaxZoomDistance = on and 9999 or State.OrigMaxZoom
end)

local fovs = { 70, 90, 110, 120 }
local fovIdx = 1
addActionBtn(pSua, "🎥 Campo de Visão (FOV)", "Ajusta o ângulo da câmera", "70", function(_, b)
	fovIdx = (fovIdx % #fovs) + 1
	State.CameraFOV = fovs[fovIdx]
	b.Text = tostring(State.CameraFOV)
	if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = State.CameraFOV end
end)

local _, setAntiAfkVisual = addToggleCard(pSua, "⏱ Anti-AFK", "Evita kick por inatividade", function(on) State.AntiAfkActive = on end)

-- --- ABA 6: AJUSTES ---
local scales = { {lbl = "Auto", val = nil}, {lbl = "0.80x", val = 0.80}, {lbl = "1.00x", val = 1.00}, {lbl = "1.20x", val = 1.20} }
local scIdx = 1
addActionBtn(pCfg, "📱 Escala da UI (Celular)", "Ajuste o tamanho do gdot na sua tela", "Auto", function(_, b)
	scIdx = (scIdx % #scales) + 1
	manualScale = scales[scIdx].val
	b.Text = scales[scIdx].lbl
	updateAutoScale()
end)

addActionBtn(pCfg, "🗂 Fechar Todas Sub-UIs", "Oculta as janelas auxiliares abertas", "Fechar", function()
	for _, w in ipairs(SubUIs) do w.Visible = false end
end)

addActionBtn(pCfg, "❌ Encerrar gdot Hub", "Desativa tudo e remove da tela", "Encerrar", function()
	panicStopAll()
	for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	hubGui:Destroy()
end)

-- =========================================================================
-- LOOP DE RODAPÉ AO VIVO & CONTROLES GLOBAIS
-- =========================================================================
task.spawn(function()
	while hubGui.Parent do
		local _, plr, dist = getTargetCharacter()
		if plr and dist < math.huge then
			footerLbl.Text = string.format("Alvo: %s (%.1fm) • %d players • Rig: %s", plr.DisplayName, dist, #Players:GetPlayers(), getRigType())
		else
			footerLbl.Text = string.format("Nenhum player próximo • %d players • Rig: %s", #Players:GetPlayers(), getRigType())
		end
		task.wait(0.35)
	end
end)

panicStopAll = function()
	stopFollowOrbit()
	setTFollowVisual(false)
	setTOrbitVisual(false)
	setSarrarQuick(false)
	setSpectate(false)
	setTSpecVisual(false)
	setSpin(false)
	setSpinVisual(false)
	setJitter(false)
	setJitterVisual(false)
	setFreeze(false)
	setFreezeVisual(false)
	setLookNearest(false)
	setLookQuick(false)
	State.LowGravActive = false
	setLowGravVisual(false)
	Workspace.Gravity = State.OriginalGravity
	State.CrazyWalkActive = false
	setCrazyWalkVisual(false)
	stopFEAnim()
	for _, btn in pairs(animCards) do
		btn.BackgroundColor3 = T.Surface
		btn.TextColor3 = T.Text
	end
	stopFly()
	setFlyVisual(false)
	dashFloatBtn.Visible = false
	setAirWalk(false)
	setAirWalkVisual(false)
	setAntiFling(false)
	setAntiFlingVisual(false)
	State.TpWalkActive = false
	setTpWalkVisual(false)
	State.InfJumpActive = false
	setInfJumpVisual(false)
	State.BhopActive = false
	setBhopVisual(false)
	setNoclip(false)
	setNoclipVisual(false)
	setFullBright(false)
	setFbVisual(false)
	State.UnzoomActive = false
	setZoomVisual(false)
	LocalPlayer.CameraMaxZoomDistance = State.OrigMaxZoom
	State.CameraFOV = 70
	if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = 70 end
	setESP(false)
	setEspVisual(false)
	State.AntiAfkActive = false
	setAntiAfkVisual(false)
	stopFEHatMode()
	setFEHatAuraCard(false)
	setFEHatTargetCard(false)
	applyHeadlessState(false)
	applyKorbloxState(false)
	applyAccessoriesHiddenState(false)
	setAvatarHeadlessCard(false)
	setAvatarKorbloxCard(false)
	syncHeadlessBtn(false)
	syncKorbloxBtn(false)
	if State.DummyCloneModel then
		pcall(function() State.DummyCloneModel:Destroy() end)
		State.DummyCloneModel = nil
	end
	State.CustomWalkSpeed = 16
	State.CustomJumpPower = 50
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
	end
end

minBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	miniPill.Visible = true
end)

miniPill.MouseButton1Click:Connect(function()
	miniPill.Visible = false
	mainFrame.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
	panicStopAll()
	for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	hubGui:Destroy()
end)

track(LocalPlayer.CharacterAdded:Connect(function()
	local savedAnim = State.CurrentAnim
	task.wait(0.8)
	verLbl.Text = "v4.5 • " .. getRigType()
	if savedAnim then playFEAnim(savedAnim) end
	if State.SpinActive then setSpin(true) end
	if State.FlyActive then startFly() end
	if State.AirWalkActive then setAirWalk(true) end
	if State.HeadlessActive then applyHeadlessState(true) end
	if State.KorbloxActive then applyKorbloxState(true) end
	if State.AccHiddenActive then applyAccessoriesHiddenState(true) end
end))

Tabs["home"].Visible = true
TabButtons["home"].btn.BackgroundTransparency = 0
TabButtons["home"].btn.TextColor3 = T.Moon
TabButtons["home"].ind.Visible = true

print("[gdot v4.5] Carregado! Executor:", detectExecutor(), "| Rig:", getRigType())
