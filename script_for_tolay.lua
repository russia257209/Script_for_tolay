‎--[[
‎    Metaforce (VaisHub Complete) v1.3 + Auto Prep + Auto Farm + Auto Attack
‎    Edited for Tolia: blue/orange theme, name "script_for_tolia",
‎    auto-farm picks mob with highest MaxHealth (original HP).
‎]]
‎
‎-- [SESSION ISOLATION]
‎local env = (type(getgenv) == "function" and getgenv()) or _G
‎env.MetaforceResetToken = (tonumber(env.MetaforceResetToken) or 0) + 1
‎local currentSessionToken = env.MetaforceResetToken
‎
‎if type(env.MetaforceSessionCleanup) == "function" then
‎    pcall(env.MetaforceSessionCleanup)
‎end
‎
‎local sessionConnections = {}
‎local function trackConnection(conn)
‎    if conn then
‎        table.insert(sessionConnections, conn)
‎    end
‎    return conn
‎end
‎
‎env.AutoFarmTurn = false
‎env.AutoAttackTurn = false
‎env.AutoReadyTurn = false
‎env.AutoKeysMasterTurn = false
‎env.AutoVoteTurn = false
‎env.OthersEspActive = false
‎env.MobEspActive = false
‎env.MeEspActive = false
‎env.AutoResetEnabled = false
‎env.NoClipEnabled = false
‎env.FlightEnabled = false
‎
‎if env.VaisAntiAfkConnection then
‎    pcall(function() env.VaisAntiAfkConnection:Disconnect() end)
‎    env.VaisAntiAfkConnection = nil
‎end
‎
‎env.MetaforceSessionCleanup = function()
‎    for _, conn in ipairs(sessionConnections) do
‎        pcall(function()
‎            if conn and conn.Connected then
‎                conn:Disconnect()
‎            end
‎        end)
‎    end
‎    table.clear(sessionConnections)
‎end
‎
‎-- [Services]
‎local Players = game:GetService("Players")
‎local CoreGui = game:GetService("CoreGui")
‎local TweenService = game:GetService("TweenService")
‎local UserInputService = game:GetService("UserInputService")
‎local TeleportService = game:GetService("TeleportService")
‎local HttpService = game:GetService("HttpService")
‎local RunService = game:GetService("RunService")
‎local ContentProvider = game:GetService("ContentProvider")
‎local ReplicatedStorage = game:GetService("ReplicatedStorage")
‎local VIM = game:GetService("VirtualInputManager")
‎
‎local player = Players.LocalPlayer
‎local guiName = "script_for_tolia"
‎
‎-- [Cleanup old GUIs]
‎for _, oldGui in ipairs(CoreGui:GetChildren()) do
‎    if oldGui.Name == guiName or oldGui.Name == "VaisHubComplete" or oldGui.Name == "ExactCenteredBar" or oldGui.Name == "CleanMiniBar" or oldGui.Name == "ExactBottomBar" or oldGui.Name == "VaisLoadingScreenTransparent" then
‎        oldGui:Destroy()
‎    end
‎end
‎
‎-- ==========================================
‎-- [LOADING SCREEN]
‎-- ==========================================
‎local LoadingGui = Instance.new("ScreenGui")
‎LoadingGui.Name = "VaisLoadingScreenTransparent"
‎LoadingGui.Parent = CoreGui
‎LoadingGui.ResetOnSpawn = false
‎LoadingGui.IgnoreGuiInset = true
‎LoadingGui.DisplayOrder = 9999
‎
‎local LoadBackground = Instance.new("Frame")
‎LoadBackground.Size = UDim2.new(1, 0, 1, 0)
‎LoadBackground.BackgroundTransparency = 1
‎LoadBackground.BorderSizePixel = 0
‎LoadBackground.Parent = LoadingGui
‎
‎local LoadCard = Instance.new("Frame")
‎LoadCard.Size = UDim2.new(0, 360, 0, 130)
‎LoadCard.AnchorPoint = Vector2.new(0.5, 0.5)
‎LoadCard.Position = UDim2.new(0.5, 0, 0.5, 0)
‎LoadCard.BackgroundColor3 = Color3.fromRGB(12, 22, 48)
‎LoadCard.BackgroundTransparency = 0.15
‎LoadCard.BorderSizePixel = 0
‎LoadCard.Parent = LoadBackground
‎
‎local loadCardCorner = Instance.new("UICorner")
‎loadCardCorner.CornerRadius = UDim.new(0, 12)
‎loadCardCorner.Parent = LoadCard
‎
‎local loadCardStroke = Instance.new("UIStroke")
‎loadCardStroke.Color = Color3.fromRGB(255, 140, 30)
‎loadCardStroke.Thickness = 1.2
‎loadCardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
‎loadCardStroke.Parent = LoadCard
‎
‎local LoadTitleLabel = Instance.new("TextLabel")
‎LoadTitleLabel.Size = UDim2.new(1, -32, 0, 24)
‎LoadTitleLabel.Position = UDim2.new(0, 16, 0, 16)
‎LoadTitleLabel.BackgroundTransparency = 1
‎LoadTitleLabel.Text = "SCRIPT_FOR_TOLIA"
‎LoadTitleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
‎LoadTitleLabel.TextSize = 14
‎LoadTitleLabel.Font = Enum.Font.GothamBold
‎LoadTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
‎LoadTitleLabel.Parent = LoadCard
‎
‎local StatusLabel = Instance.new("TextLabel")
‎StatusLabel.Size = UDim2.new(1, -32, 0, 18)
‎StatusLabel.Position = UDim2.new(0, 16, 0, 42)
‎StatusLabel.BackgroundTransparency = 1
‎StatusLabel.Text = "Connecting..."
‎StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
‎StatusLabel.TextSize = 12
‎StatusLabel.Font = Enum.Font.Gotham
‎StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
‎StatusLabel.Parent = LoadCard
‎
‎local BarBg = Instance.new("Frame")
‎BarBg.Size = UDim2.new(1, -32, 0, 6)
‎BarBg.Position = UDim2.new(0, 16, 1, -26)
‎BarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
‎BarBg.BorderSizePixel = 0
‎BarBg.Parent = LoadCard
‎
‎local barBgCorner = Instance.new("UICorner")
‎barBgCorner.CornerRadius = UDim.new(1, 0)
‎barBgCorner.Parent = BarBg
‎
‎local BarFill = Instance.new("Frame")
‎BarFill.Size = UDim2.new(0, 0, 1, 0)
‎BarFill.Position = UDim2.new(0, 0, 0, 0)
‎BarFill.BackgroundColor3 = Color3.fromRGB(255, 140, 30)
‎BarFill.BorderSizePixel = 0
‎BarFill.Parent = BarBg
‎
‎local barFillCorner = Instance.new("UICorner")
‎barFillCorner.CornerRadius = UDim.new(1, 0)
‎barFillCorner.Parent = BarFill
‎
‎local function setStage(progressVal, statusText)
‎    StatusLabel.Text = statusText
‎    TweenService:Create(BarFill, TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
‎        Size = UDim2.new(progressVal, 0, 1, 0)
‎    }):Play()
‎end
‎
‎setStage(0.15, "Checking services...")
‎pcall(function() local _ = Players.LocalPlayer end)
‎task.wait(0.25)
‎
‎setStage(0.40, "Waiting for character...")
‎local char = player.Character or player.CharacterAdded:Wait()
‎local _ = char:WaitForChild("Humanoid", 5)
‎task.wait(0.25)
‎
‎setStage(0.70, "Preloading assets...")
‎pcall(function()
‎    local assets = workspace:GetChildren()
‎    if #assets > 0 then
‎        ContentProvider:PreloadAsync({assets[1]})
‎    end
‎end)
‎task.wait(0.3)
‎
‎setStage(0.90, "Initializing script_for_tolia...")
‎task.wait(0.3)
‎
‎setStage(1.00, "Loaded successfully!")
‎task.wait(0.4)
‎
‎local fadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
‎TweenService:Create(LoadCard, fadeInfo, {BackgroundTransparency = 1}):Play()
‎TweenService:Create(loadCardStroke, fadeInfo, {Transparency = 1}):Play()
‎TweenService:Create(LoadTitleLabel, fadeInfo, {TextTransparency = 1}):Play()
‎TweenService:Create(StatusLabel, fadeInfo, {TextTransparency = 1}):Play()
‎TweenService:Create(BarBg, fadeInfo, {BackgroundTransparency = 1}):Play()
‎TweenService:Create(BarFill, fadeInfo, {BackgroundTransparency = 1}):Play()
‎task.wait(0.5)
‎LoadingGui:Destroy()
‎
‎-- ==========================================
‎-- [MAIN GUI CONTAINER]
‎-- ==========================================
‎local ScreenGui = Instance.new("ScreenGui")
‎ScreenGui.Name = guiName
‎ScreenGui.Parent = CoreGui
‎ScreenGui.ResetOnSpawn = false
‎ScreenGui.IgnoreGuiInset = true
‎
‎local function isSessionActive()
‎    return env.MetaforceResetToken == currentSessionToken and ScreenGui.Parent ~= nil
‎end
‎
‎local flying = false
‎local flightSpeed = 100
‎local currentWalkSpeed = 16
‎local currentJumpPower = 50
‎local currentFOV = 70
‎local keys = {W = false, S = false, A = false, D = false, Space = false, LeftControl = false}
‎local bv, bg
‎local sliderDraggingActive = false
‎
‎_G.NoClipEnabled = false
‎_G.FlightEnabled = false
‎
‎local noclipConnection
‎local flightStrokeRef, noclipStrokeRef
‎
‎-- [AUTO RESET / LOW HP]
‎local autoResetEnabled = false
‎local lowHpThreshold = 3
‎local spawnGraceUntil = 0
‎local resetDebounce = false
‎local healthConn = nil
‎
‎local function armSpawnGrace(duration)
‎    spawnGraceUntil = os.clock() + (duration or 1.2)
‎end
‎
‎local function isLowHealth(hum)
‎    if not hum or hum.Health <= 0 then return false end
‎    local effectiveThreshold = lowHpThreshold
‎    if hum.MaxHealth > 0 then
‎        effectiveThreshold = math.max(lowHpThreshold, math.floor(hum.MaxHealth * 0.03))
‎    end
‎    return hum.Health <= effectiveThreshold
‎end
‎
‎local function triggerCharacterReset(hum)
‎    if resetDebounce or not hum or hum.Health <= 0 then return end
‎    resetDebounce = true
‎    pcall(function()
‎        hum.Health = 0
‎    end)
‎    task.delay(1.5, function()
‎        resetDebounce = false
‎    end)
‎end
‎
‎local function bindHumanoidHealthWatch(character)
‎    if healthConn then
‎        healthConn:Disconnect()
‎        healthConn = nil
‎    end
‎    armSpawnGrace(1.2)
‎
‎    local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
‎    if not hum then return end
‎
‎    healthConn = trackConnection(hum.HealthChanged:Connect(function(_)
‎        if not isSessionActive() or not autoResetEnabled then return end
‎        if os.clock() < spawnGraceUntil then return end
‎        if isLowHealth(hum) then
‎            triggerCharacterReset(hum)
‎        end
‎    end))
‎end
‎
‎if player.Character then
‎    bindHumanoidHealthWatch(player.Character)
‎end
‎
‎-- [AUTO VOTE STATE]
‎local autoVoteTurn = false
‎local selectedVoteMode = "Normal"
‎local voteModesList = {
‎    "Normal", "Hard", "Extreme", "Insane", "Nightmare",
‎    "BossRush", "ThunderStorm", "Zombie", "ZombieV2", "Christmas",
‎    "Hell", "DarkDimension", "Astro", "AstroV2", "BattleArmorAct1",
‎    "Soundwave", "Halloween"
‎}
‎
‎task.spawn(function()
‎    while isSessionActive() do
‎        task.wait(0.01)
‎        if autoVoteTurn and selectedVoteMode ~= "" then
‎            pcall(function()
‎                local play = player.PlayerGui:FindFirstChild("Play")
‎                if play then
‎                    local voteScreen = play:FindFirstChild("VoteScreen")
‎                    if voteScreen and voteScreen.Visible then
‎                        local event = ReplicatedStorage:FindFirstChild("Vote")
‎                        if event then
‎                            event:FireServer(selectedVoteMode)
‎                        end
‎                    end
‎                end
‎            end)
‎        end
‎    end
‎end)
‎
‎-- [AUTO-FARM / AUTO-ATTACK / AUTO-READY / AUTO-KEYS]
‎local autoFarmTurn = false
‎local autoAttackTurn = false
‎local autoReadyTurn = false
‎local cachedReadyZone = nil
‎local farmDelay = 0.2
‎local enemyDetectedTime = 0
‎local waitingForFarm = false
‎local isAggroed = false
‎local attackDebounce = false
‎local attackCooldown = 0.22
‎local readyGoalPos = nil
‎local lastMoveIssueTime = 0
‎
‎local autoKeysMasterTurn = false
‎local keyOrder = {"Q", "R", "T", "Y", "U", "F", "G", "H", "Z", "X", "C", "V", "B"}
‎local keyConfigs = {
‎    Q = { keyCode = Enum.KeyCode.Q, enabled = false, delay = 1.0, lastPress = 0 },
‎    R = { keyCode = Enum.KeyCode.R, enabled = false, delay = 1.0, lastPress = 0 },
‎    T = { keyCode = Enum.KeyCode.T, enabled = false, delay = 1.0, lastPress = 0 },
‎    Y = { keyCode = Enum.KeyCode.Y, enabled = false, delay = 1.0, lastPress = 0 },
‎    U = { keyCode = Enum.KeyCode.U, enabled = false, delay = 1.0, lastPress = 0 },
‎    F = { keyCode = Enum.KeyCode.F, enabled = false, delay = 1.0, lastPress = 0 },
‎    G = { keyCode = Enum.KeyCode.G, enabled = false, delay = 1.0, lastPress = 0 },
‎    H = { keyCode = Enum.KeyCode.H, enabled = false, delay = 1.0, lastPress = 0 },
‎    Z = { keyCode = Enum.KeyCode.Z, enabled = false, delay = 1.0, lastPress = 0 },
‎    X = { keyCode = Enum.KeyCode.X, enabled = false, delay = 1.0, lastPress = 0 },
‎    C = { keyCode = Enum.KeyCode.C, enabled = false, delay = 1.0, lastPress = 0 },
‎    V = { keyCode = Enum.KeyCode.V, enabled = false, delay = 1.0, lastPress = 0 },
‎    B = { keyCode = Enum.KeyCode.B, enabled = false, delay = 1.0, lastPress = 0 },
‎}
‎
‎local function pressKeyCode(keyCode)
‎    pcall(function()
‎        VIM:SendKeyEvent(true, keyCode, false, game)
‎        task.wait(0.03)
‎        VIM:SendKeyEvent(false, keyCode, false, game)
‎    end)
‎end
‎
‎task.spawn(function()
‎    while isSessionActive() do
‎        task.wait(0.05)
‎        if autoKeysMasterTurn then
‎            local now = os.clock()
‎            for _, kName in ipairs(keyOrder) do
‎                local cfg = keyConfigs[kName]
‎                if cfg and cfg.enabled and (now - cfg.lastPress) >= cfg.delay then
‎                    cfg.lastPress = now
‎                    pressKeyCode(cfg.keyCode)
‎                end
‎            end
‎        end
‎    end
‎end)
‎
‎local function findReadyZone()
‎    local maps = workspace:FindFirstChild("Maps") or workspace:FindFirstChild("Map")
‎    local targetFolder = maps or workspace
‎    for _, v in ipairs(targetFolder:GetChildren()) do
‎        if v:IsA("BasePart") and (v.Name:lower():find("ready") or v.Name:lower():find("zone")) then
‎            return v
‎        end
‎    end
‎    for _, v in ipairs(workspace:GetDescendants()) do
‎        if v:IsA("BasePart") and (v.Name:lower():find("ready") or v.Name:lower():find("zone")) then
‎            return v
‎        end
‎    end
‎    return nil
‎end
‎
‎local function pickReadyGoal(zonePart)
‎    if not zonePart then return nil end
‎    local angle = math.random() * math.pi * 2
‎    local offset = math.random() * 2.5
‎    return zonePart.Position + Vector3.new(math.cos(angle) * offset, 0, math.sin(angle) * offset)
‎end
‎
‎local function stepAutoReadyWalk()
‎    if not autoReadyTurn then
‎        readyGoalPos = nil
‎        return
‎    end
‎    if not cachedReadyZone or not cachedReadyZone:IsDescendantOf(workspace) then
‎        cachedReadyZone = findReadyZone()
‎        readyGoalPos = nil
‎    end
‎    if not cachedReadyZone or not cachedReadyZone:IsDescendantOf(workspace) then return end
‎
‎    local char = player.Character
‎    local hum = char and char:FindFirstChildOfClass("Humanoid")
‎    local hrp = char and char:FindFirstChild("HumanoidRootPart")
‎    if not hum or not hrp or hum.Health <= 0 then return end
‎
‎    local zoneDist = (cachedReadyZone.Position - hrp.Position).Magnitude
‎    if zoneDist > 250 then return end
‎
‎    if not readyGoalPos or (readyGoalPos - cachedReadyZone.Position).Magnitude > 12 then
‎        readyGoalPos = pickReadyGoal(cachedReadyZone)
‎    end
‎
‎    if readyGoalPos and (readyGoalPos - hrp.Position).Magnitude > 2.5 then
‎        local now = os.clock()
‎        if now - lastMoveIssueTime >= 0.25 then
‎            lastMoveIssueTime = now
‎            hum:MoveTo(readyGoalPos)
‎        end
‎    end
‎end
‎
‎-- [HEARTBEAT: AUTO FARM + AUTO ATTACK + AUTO READY]
‎trackConnection(RunService.Heartbeat:Connect(function()
‎    if not isSessionActive() then return end
‎    isAggroed = false
‎
‎    if autoFarmTurn and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") and player.Character.Humanoid.Health > 0 then
‎        local t = nil
‎        local bestMaxHealth = -1
‎        local liv = workspace:FindFirstChild("Living")
‎        if liv then
‎            for _, m in pairs(liv:GetChildren()) do
‎                local hum = m:FindFirstChildOfClass("Humanoid")
‎                if hum and hum.Health > 0 and m:FindFirstChild("AI") and m:FindFirstChild("HumanoidRootPart") then
‎                    -- ✅ pick mob with highest MaxHealth (base/original HP)
‎                    if hum.MaxHealth > bestMaxHealth then
‎                        bestMaxHealth = hum.MaxHealth
‎                        t = m
‎                    end
‎                end
‎            end
‎        end
‎
‎        if t and t:FindFirstChild("HumanoidRootPart") then
‎            isAggroed = true
‎            if not waitingForFarm then
‎                waitingForFarm = true
‎                enemyDetectedTime = tick()
‎            end
‎            if tick() - enemyDetectedTime >= farmDelay then
‎                player.Character.HumanoidRootPart.CFrame = t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4)
‎            end
‎        else
‎            waitingForFarm = false
‎        end
‎    else
‎        waitingForFarm = false
‎    end
‎
‎    if autoAttackTurn and autoFarmTurn and isAggroed and not attackDebounce then
‎        attackDebounce = true
‎        pcall(function()
‎            VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
‎            task.wait(0.03)
‎            VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
‎        end)
‎        task.delay(attackCooldown, function()
‎            attackDebounce = false
‎        end)
‎    end
‎
‎    if autoReadyTurn then
‎        stepAutoReadyWalk()
‎    end
‎end))
‎
‎task.spawn(function()
‎    while isSessionActive() do
‎        task.wait(2)
‎        if autoReadyTurn and (not cachedReadyZone or not cachedReadyZone:IsDescendantOf(workspace)) then
‎            cachedReadyZone = findReadyZone()
‎        end
‎    end
‎end)
‎
‎-- [ESP]
‎local othersEspActive = false
‎local meEspActive = false
‎local mobEspActive = false
‎local otherHighlights = {}
‎local otherConnections = {}
‎local mobHighlights = {}
‎local myHighlight = nil
‎
‎local function applyHighlight(target, outlineColor, fillColor, fillTransparency)
‎    if not target or not target.Parent then return nil end
‎    local existing = target:FindFirstChild("MetaforceCustomHighlight")
‎    if existing and existing:IsA("Highlight") then
‎        existing.Adornee = target
‎        existing.OutlineColor = outlineColor
‎        existing.FillColor = fillColor or outlineColor
‎        existing.FillTransparency = fillTransparency or 1
‎        existing.OutlineTransparency = 0
‎        existing.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
‎        return existing
‎    end
‎
‎    local hl = Instance.new("Highlight")
‎    hl.Name = "MetaforceCustomHighlight"
‎    hl.Adornee = target
‎    hl.OutlineColor = outlineColor
‎    hl.FillColor = fillColor or outlineColor
‎    hl.FillTransparency = fillTransparency or 1
‎    hl.OutlineTransparency = 0
‎    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
‎    hl.Parent = target
‎    return hl
‎end
‎
‎local function clearMobEsp()
‎    for model, hl in pairs(mobHighlights) do
‎        if hl and hl.Parent then
‎            hl:Destroy()
‎        elseif model and model.Parent then
‎            local extra = model:FindFirstChild("MetaforceCustomHighlight")
‎            if extra then extra:Destroy() end
‎        end
‎        mobHighlights[model] = nil
‎    end
‎end
‎
‎local function isMobModel(obj)
‎    if not obj:IsA("Model") or obj == player.Character or Players:GetPlayerFromCharacter(obj) then
‎        return false
‎    end
‎    local hum = obj:FindFirstChildOfClass("Humanoid")
‎    if not hum or hum.Health <= 0 then
‎        return false
‎    end
‎    if obj:FindFirstChild("AI") then
‎        return true
‎    end
‎    local lowerName = obj.Name:lower()
‎    return lowerName:find("skibidi") or lowerName:find("mob") or lowerName:find("enemy") or lowerName:find("toilet")
‎end
‎
‎local function refreshMobEsp()
‎    if not mobEspActive then
‎        clearMobEsp()
‎        return
‎    end
‎
‎    local activeModels = {}
‎    local living = workspace:FindFirstChild("Living")
‎    local scanRoots = living and {living} or {workspace}
‎
‎    for _, root in ipairs(scanRoots) do
‎        for _, obj in ipairs(root:GetDescendants()) do
‎            if isMobModel(obj) then
‎                activeModels[obj] = true
‎                if not mobHighlights[obj] or not mobHighlights[obj].Parent then
‎                    mobHighlights[obj] = applyHighlight(obj, Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 0, 0), 0.7)
‎                end
‎            end
‎        end
‎    end
‎
‎    for model, hl in pairs(mobHighlights) do
‎        if not activeModels[model] or not model.Parent then
‎            if hl and hl.Parent then hl:Destroy() end
‎            mobHighlights[model] = nil
‎        end
‎    end
‎end
‎
‎local function clearOthersEsp()
‎    for p, conn in pairs(otherConnections) do
‎        if conn then conn:Disconnect() end
‎        otherConnections[p] = nil
‎    end
‎    for p, h in pairs(otherHighlights) do
‎        if h and h.Parent then h:Destroy() end
‎        otherHighlights[p] = nil
‎    end
‎end
‎
‎local function updateOthersEsp()
‎    clearOthersEsp()
‎    if not othersEspActive then return end
‎
‎    for _, p in ipairs(Players:GetPlayers()) do
‎        if p ~= player then
‎            if p.Character then
‎                otherHighlights[p] = applyHighlight(p.Character, Color3.fromRGB(0, 255, 220))
‎            end
‎            otherConnections[p] = trackConnection(p.CharacterAdded:Connect(function(newChar)
‎                if othersEspActive and isSessionActive() then
‎                    task.wait(0.2)
‎                    if othersEspActive and isSessionActive() and p.Character == newChar then
‎                        otherHighlights[p] = applyHighlight(newChar, Color3.fromRGB(0, 255, 220))
‎                    end
‎                end
‎            end))
‎        end
‎    end
‎end
‎
‎trackConnection(Players.PlayerAdded:Connect(function(p)
‎    if p ~= player and othersEspActive and isSessionActive() then
‎        if otherConnections[p] then otherConnections[p]:Disconnect() end
‎        otherConnections[p] = trackConnection(p.CharacterAdded:Connect(function(newChar)
‎            if othersEspActive and isSessionActive() then
‎                task.wait(0.2)
‎                if othersEspActive and isSessionActive() and p.Character == newChar then
‎                    otherHighlights[p] = applyHighlight(newChar, Color3.fromRGB(0, 255, 220))
‎                end
‎            end
‎        end))
‎        if p.Character then
‎            otherHighlights[p] = applyHighlight(p.Character, Color3.fromRGB(0, 255, 220))
‎        end
‎    end
‎end))
‎
‎trackConnection(Players.PlayerRemoving:Connect(function(p)
‎    if otherConnections[p] then
‎        otherConnections[p]:Disconnect()
‎        otherConnections[p] = nil
‎    end
‎    if otherHighlights[p] then
‎        if otherHighlights[p].Parent then otherHighlights[p]:Destroy() end
‎        otherHighlights[p] = nil
‎    end
‎end))
‎
‎local function updateMeEsp(state)
‎    meEspActive = state
‎    local char = player.Character
‎    if meEspActive and char then
‎        myHighlight = applyHighlight(char, Color3.fromRGB(255, 100, 255))
‎    else
‎        if myHighlight and myHighlight.Parent then
‎            myHighlight:Destroy()
‎        end
‎        if char then
‎            local extra = char:FindFirstChild("MetaforceCustomHighlight")
‎            if extra then extra:Destroy() end
‎        end
‎        myHighlight = nil
‎    end
‎end
‎
‎task.spawn(function()
‎    while isSessionActive() do
‎        if mobEspActive then
‎            refreshMobEsp()
‎            task.wait(2)
‎        else
‎            clearMobEsp()
‎            task.wait(0.5)
‎        end
‎    end
‎end)
‎
‎local function updateFlightState(enable, strokeObj, defaultColor)
‎    flying = enable
‎    _G.FlightEnabled = enable
‎    env.FlightEnabled = enable
‎    local char = player.Character
‎    local hrp = char and char:FindFirstChild("HumanoidRootPart")
‎    local hum = char and char:FindFirstChildOfClass("Humanoid")
‎
‎    if enable then
‎        if strokeObj then
‎            TweenService:Create(strokeObj, TweenInfo.new(0.2), {Thickness = 2.5, Color = Color3.fromRGB(255, 140, 30)}):Play()
‎        end
‎        if hrp and hum then
‎            hum.PlatformStand = true
‎            bv = Instance.new("BodyVelocity")
‎            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
‎            bv.Velocity = Vector3.new(0, 0, 0)
‎            bv.Parent = hrp
‎
‎            bg = Instance.new("BodyGyro")
‎            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
‎            bg.P = 9000
‎            bg.Parent = hrp
‎        end
‎    else
‎        if strokeObj then
‎            TweenService:Create(strokeObj, TweenInfo.new(0.2), {Thickness = 1.1, Color = defaultColor}):Play()
‎        end
‎        if hum then hum.PlatformStand = false end
‎        if bv then bv:Destroy() end
‎        if bg then bg:Destroy() end
‎    end
‎end
‎
‎trackConnection(RunService.RenderStepped:Connect(function()
‎    if not isSessionActive() then return end
‎    if flying and player.Character then
‎        local char = player.Character
‎        local hrp = char:FindFirstChild("HumanoidRootPart")
‎        local cam = workspace.CurrentCamera
‎        if hrp and cam then
‎            local moveDir = Vector3.new(0, 0, 0)
‎            if keys.W then moveDir = moveDir + cam.CFrame.LookVector end
‎            if keys.S then moveDir = moveDir - cam.CFrame.LookVector end
‎            if keys.A then moveDir = moveDir - cam.CFrame.RightVector end
‎            if keys.D then moveDir = moveDir + cam.CFrame.RightVector end
‎            if keys.Space then moveDir = moveDir + Vector3.new(0, 1, 0) end
‎            if keys.LeftControl then moveDir = moveDir - Vector3.new(0, 1, 0) end
‎
‎            if moveDir.Magnitude > 0 then
‎                bv.Velocity = moveDir.Unit * flightSpeed
‎            else
‎                bv.Velocity = cam.CFrame.LookVector * (flightSpeed * 0.5) + Vector3.new(0, 0.1, 0)
‎            end
‎            bg.CFrame = cam.CFrame
‎        end
‎    end
‎end))
‎
‎trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
‎    if not isSessionActive() then return end
‎    if not gp then
‎        if input.KeyCode == Enum.KeyCode.W then keys.W = true end
‎        if input.KeyCode == Enum.KeyCode.S then keys.S = true end
‎        if input.KeyCode == Enum.KeyCode.A then keys.A = true end
‎        if input.KeyCode == Enum.KeyCode.D then keys.D = true end
‎        if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
‎        if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = true end
‎    end
‎end))
‎
‎trackConnection(UserInputService.InputEnded:Connect(function(input)
‎    if not isSessionActive() then return end
‎    if input.KeyCode == Enum.KeyCode.W then keys.W = false end
‎    if input.KeyCode == Enum.KeyCode.S then keys.S = false end
‎    if input.KeyCode == Enum.KeyCode.A then keys.A = false end
‎    if input.KeyCode == Enum.KeyCode.D then keys.D = false end
‎    if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
‎    if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = false end
‎end))
‎
‎trackConnection(Players.LocalPlayer.CharacterAdded:Connect(function(char)
‎    if not isSessionActive() then return end
‎    readyGoalPos = nil
‎    isAggroed = false
‎    bindHumanoidHealthWatch(char)
‎
‎    task.wait(0.6)
‎    local hum = char:WaitForChild("Humanoid", 5)
‎    if hum then
‎        hum.WalkSpeed = currentWalkSpeed
‎        hum.UseJumpPower = true
‎        hum.JumpPower = currentJumpPower
‎    end
‎
‎    if workspace.CurrentCamera then
‎        workspace.CurrentCamera.FieldOfView = currentFOV
‎    end
‎
‎    if _G.NoClipEnabled then
‎        if noclipConnection then noclipConnection:Disconnect() end
‎        noclipConnection = trackConnection(RunService.Stepped:Connect(function()
‎            local c = player.Character
‎            if c then
‎                for _, part in ipairs(c:GetDescendants()) do
‎                    if part:IsA("BasePart") then
‎                        part.CanCollide = false
‎                    end
‎                end
‎            end
‎        end))
‎    end
‎
‎    if _G.FlightEnabled then
‎        updateFlightState(true, flightStrokeRef, Color3.fromRGB(255, 140, 30))
‎    end
‎
‎    if meEspActive then
‎        updateMeEsp(true)
‎    end
‎end))
‎
‎trackConnection(RunService.Stepped:Connect(function()
‎    if not isSessionActive() then return end
‎    local char = player.Character
‎    if char then
‎        local hum = char:FindFirstChildOfClass("Humanoid")
‎        if hum then
‎            if currentWalkSpeed > 16 and hum.WalkSpeed < currentWalkSpeed then
‎                hum.WalkSpeed = currentWalkSpeed
‎            end
‎            if currentJumpPower > 50 then
‎                hum.UseJumpPower = true
‎                if hum.JumpPower <= currentJumpPower then
‎                    hum.JumpPower = currentJumpPower
‎                end
‎            end
‎
‎            if autoResetEnabled and os.clock() >= spawnGraceUntil and isLowHealth(hum) then
‎                triggerCharacterReset(hum)
‎            end
‎        end
‎    end
‎    if workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView ~= currentFOV then
‎        workspace.CurrentCamera.FieldOfView = currentFOV
‎    end
‎end))
‎
‎ScreenGui.Destroying:Connect(function()
‎    flying = false
‎    _G.FlightEnabled = false
‎    _G.NoClipEnabled = false
‎    if bv then bv:Destroy() end
‎    if bg then bg:Destroy() end
‎    clearMobEsp()
‎    clearOthersEsp()
‎    updateMeEsp(false)
‎end)
‎-- ==========================================
‎-- [MAIN BAR]
‎-- ==========================================
‎local MainBar = Instance.new("Frame")
‎MainBar.Name = "MainBar"
‎MainBar.AnchorPoint = Vector2.new(0.5, 1)
‎MainBar.Size = UDim2.new(0, 420, 0, 46)
‎MainBar.BackgroundColor3 = Color3.fromRGB(12, 22, 48)
‎MainBar.BorderSizePixel = 0
‎MainBar.Active = true
‎MainBar.Parent = ScreenGui
‎
‎local isPanelHidden = false
‎
‎local function updatePanelLayout()
‎    local cam = workspace.CurrentCamera
‎    local viewportSize = cam and cam.ViewportSize or Vector2.new(1920, 1080)
‎
‎    if viewportSize.X < 450 then
‎        MainBar.Size = UDim2.new(0, math.min(viewportSize.X - 20, 420), 0, 46)
‎    else
‎        MainBar.Size = UDim2.new(0, 420, 0, 46)
‎    end
‎
‎    local visPos = UDim2.new(0.5, 0, 1, -16)
‎    local hidPos = UDim2.new(0.5, 0, 1, 48)
‎
‎    return visPos, hidPos
‎end
‎
‎local visPos, hidPos = updatePanelLayout()
‎MainBar.Position = visPos
‎
‎if workspace.CurrentCamera then
‎    trackConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
‎        visPos, hidPos = updatePanelLayout()
‎        if isPanelHidden then
‎            MainBar.Position = visPos
‎        else
‎            MainBar.Position = hidPos
‎        