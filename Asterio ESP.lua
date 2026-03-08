-- Asterios ESP GUI para Steal a Brainrot (2026 - Player ESP con Highlight + Name + Distance)
-- LocalScript - Ejecuta con Delta, Fluxus, KRNL, etc.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AsteriosESPGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Frame principal negro con bordes redondeados
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 240, 0, 200)
mainFrame.Position = UDim2.new(0.5, -120, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(170, 170, 190)  -- blanco fusionado con gris
stroke.Thickness = 2.2
stroke.Transparency = 0.35
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = mainFrame

-- Barra de título (arrastrable)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 42)
titleBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Asterios ESP"
titleLabel.TextColor3 = Color3.fromRGB(210, 210, 255)
titleLabel.TextSize = 19
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Botón minimizar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 36, 0, 36)
minimizeBtn.Position = UDim2.new(1, -44, 0, 3)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(190, 190, 230)
minimizeBtn.TextSize = 26
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = titleBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 9)
minCorner.Parent = minimizeBtn

-- Contenedor contenido
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -52)
contentFrame.Position = UDim2.new(0, 0, 0, 52)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- Botón Toggle ESP
local espButton = Instance.new("TextButton")
espButton.Size = UDim2.new(0.88, 0, 0, 60)
espButton.Position = UDim2.new(0.06, 0, 0.2, 0)
espButton.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
espButton.Text = "ESP: OFF"
espButton.TextColor3 = Color3.fromRGB(200, 200, 220)
espButton.TextSize = 20
espButton.Font = Enum.Font.GothamSemibold
espButton.Parent = contentFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 12)
btnCorner.Parent = espButton

local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(100, 100, 255)
btnStroke.Thickness = 1.8
btnStroke.Transparency = 0.4
btnStroke.Parent = espButton

-- Variables ESP
local espEnabled = false
local highlights = {}
local billboards = {}
local playerConnections = {}
local updateConnection = nil

-- Función crear ESP para un jugador
local function createESP(plr)
    if plr == player or not plr.Character then return end
    
    local char = plr.Character
    local humanoidRootPart = char:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    -- Highlight (trazo/outiline)
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 50, 50)
    highlight.OutlineColor = Color3.fromRGB(0, 255, 255)
    highlight.FillTransparency = 0.9
    highlight.OutlineTransparency = 0
    highlight.Parent = char
    highlights[plr] = highlight
    
    -- BillboardGui para nombre y distancia
    local head = char:FindFirstChild("Head")
    if head then
        local bb = Instance.new("BillboardGui")
        bb.Name = "ESPBBoard"
        bb.Adornee = head
        bb.Size = UDim2.new(0, 250, 0, 60)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.LightInfluence = 0
        bb.Parent = head
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "NameLabel"
        nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = plr.Name
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextStrokeTransparency = 0
        nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 18
        nameLabel.TextScaled = false
        nameLabel.Parent = bb
        
        local distLabel = Instance.new("TextLabel")
        distLabel.Name = "DistanceLabel"
        distLabel.Size = UDim2.new(1, 0, 0.5, 0)
        distLabel.Position = UDim2.new(0, 0, 0.5, 0)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0 studs"
        distLabel.TextColor3 = Color3.new(1, 1, 1)
        distLabel.TextStrokeTransparency = 0
        distLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        distLabel.Font = Enum.Font.Gotham
        distLabel.TextSize = 16
        distLabel.TextScaled = false
        distLabel.Parent = bb
        
        billboards[plr] = bb
    end
end

-- Función remover ESP
local function removeESP(plr)
    if highlights[plr] then
        highlights[plr]:Destroy()
        highlights[plr] = nil
    end
    if billboards[plr] then
        billboards[plr]:Destroy()
        billboards[plr] = nil
    end
end

-- Función actualizar distancias
local function updateDistances()
    if not espEnabled then return end
    
    local myChar = player.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end
    local myPos = myChar.HumanoidRootPart.Position
    
    for plr, bb in pairs(billboards) do
        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local dist = math.floor((myPos - plr.Character.HumanoidRootPart.Position).Magnitude)
            local distLabel = bb:FindFirstChild("DistanceLabel")
            if distLabel then
                distLabel.Text = tostring(dist) .. " studs"
            end
        end
    end
end

-- Toggle ESP
espButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    
    if espEnabled then
        espButton.Text = "ESP: ON"
        espButton.BackgroundColor3 = Color3.fromRGB(45, 70, 170)
        btnStroke.Color = Color3.fromRGB(120, 180, 255)
        btnStroke.Transparency = 0.2
        
        -- Crear para jugadores existentes
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then
                createESP(plr)
                
                -- Conectar CharacterAdded para este jugador
                local charConn = plr.CharacterAdded:Connect(function()
                    task.wait(0.5)
                    removeESP(plr)
                    createESP(plr)
                end)
                playerConnections[plr] = charConn
            end
        end
        
        -- Conectar nuevos jugadores
        local playerAddedConn = Players.PlayerAdded:Connect(function(newPlr)
            if newPlr == player then return end
            createESP(newPlr)
            local charConn = newPlr.CharacterAdded:Connect(function()
                task.wait(0.5)
                removeESP(newPlr)
                createESP(newPlr)
            end)
            playerConnections[newPlr] = charConn
        end)
        playerConnections["PlayerAdded"] = playerAddedConn
        
        -- Loop de actualización de distancias
        updateConnection = RunService.Heartbeat:Connect(updateDistances)
        
    else
        espButton.Text = "ESP: OFF"
        espButton.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        btnStroke.Color = Color3.fromRGB(100, 100, 255)
        btnStroke.Transparency = 0.4
        
        -- Desconectar update
        if updateConnection then
            updateConnection:Disconnect()
            updateConnection = nil
        end
        
        -- Desconectar conexiones de jugadores
        for plr, conn in pairs(playerConnections) do
            if conn then conn:Disconnect() end
        end
        playerConnections = {}
        
        -- Remover todos ESP
        for plr, _ in pairs(highlights) do
            removeESP(plr)
        end
    end
end)

-- Limpiar al remover jugador
Players.PlayerRemoving:Connect(function(plr)
    removeESP(plr)
    if playerConnections[plr] then
        playerConnections[plr]:Disconnect()
        playerConnections[plr] = nil
    end
end)

-- Minimizar
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        minimizeBtn.Text = "+"
        TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 240, 0, 42)}):Play()
    else
        minimizeBtn.Text = "-"
        TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 240, 0, 200)}):Play()
    end
end)

-- Dragging
local dragging, dragInput, dragStart, startPos
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

print("Asterios ESP cargado para Steal a Brainrot ✓ - Activa para ver outlines, nombres y distancias!")
