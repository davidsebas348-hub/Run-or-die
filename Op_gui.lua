if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DoubleSideMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local backgroundColor = Color3.fromRGB(0,0,0)
local buttonColor = Color3.fromRGB(20,20,20)
local buttonHoverColor = Color3.fromRGB(40,40,40)
local textColor = Color3.fromRGB(255,255,255)
local lineColor = Color3.fromRGB(255,255,255)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0,520,0,360)
mainFrame.Position = UDim2.new(0.5,-260,0.5,-180)
mainFrame.BackgroundColor3 = backgroundColor
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local border = Instance.new("UIStroke")
border.Parent = mainFrame
border.Color = lineColor
border.Thickness = 2

local dragging, dragInput, dragStart, startPos
local function update(input)
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                   startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then dragging=false end
        end)
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input==dragInput and dragging then update(input) end
end)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1,0,0,40)
titleLabel.Position = UDim2.new(0,0,0,0)
titleLabel.BackgroundColor3 = backgroundColor
titleLabel.TextColor3 = textColor
titleLabel.Text = "SBS HUB | RUN OR DIE"
titleLabel.TextSize = 20
titleLabel.TextScaled = true
titleLabel.TextWrapped = true
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.TextYAlignment = Enum.TextYAlignment.Center
titleLabel.Parent = mainFrame

local lineTitle = Instance.new("Frame")
lineTitle.Size = UDim2.new(1,0,0,2)
lineTitle.Position = UDim2.new(0,0,0,40)
lineTitle.BackgroundColor3 = lineColor
lineTitle.BorderSizePixel = 0
lineTitle.Parent = mainFrame

local leftFrame = Instance.new("Frame")
leftFrame.Size = UDim2.new(0,150,1,-42)
leftFrame.Position = UDim2.new(0,0,0,42)
leftFrame.BackgroundColor3 = backgroundColor
leftFrame.BorderSizePixel = 0
leftFrame.Parent = mainFrame

local rightFrame = Instance.new("Frame")
rightFrame.Size = UDim2.new(1,-150,1,-42)
rightFrame.Position = UDim2.new(0,150,0,42)
rightFrame.BackgroundColor3 = backgroundColor
rightFrame.BorderSizePixel = 0
rightFrame.Parent = mainFrame

local lineMiddle = Instance.new("Frame")
lineMiddle.Size = UDim2.new(0,2,1,-42)
lineMiddle.Position = UDim2.new(0,150,0,42)
lineMiddle.BackgroundColor3 = lineColor
lineMiddle.BorderSizePixel = 0
lineMiddle.Parent = mainFrame

local menuOrder = {"LocalPlayer","Troll","Inocente","TP","Creditos"}
local menuData = {
    ["LocalPlayer"] = {"Noclip","Fly","Velocidad","Salto Infinito"},
    ["Troll"] = {"Auto win (Troll)","Menu troll"},
    ["Inocente"] = {"Invisible","Anti caída"},
    ["TP"] = {"TP GUI"},
    ["Creditos"] = {"YOUTUBE:SEBAS SCRIPT","Version: 1.0"}
}

local function createButton(parent,text,size,position,callback)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = position
    btn.BackgroundColor3 = buttonColor
    btn.TextColor3 = textColor
    btn.Text = text
    btn.BorderSizePixel = 0
    btn.Parent = parent
    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = buttonHoverColor end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = buttonColor end)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function createLabel(parent,text,size,position)
    local lbl = Instance.new("TextLabel")
    lbl.Size = size
    lbl.Position = position
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = textColor
    lbl.Text = text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent
    return lbl
end

local function createBox(parent,placeholder,size,position)
    local box = Instance.new("TextBox")
    box.Size = size
    box.Position = position
    box.BackgroundColor3 = Color3.fromRGB(55,55,55)
    box.TextColor3 = textColor
    box.PlaceholderText = placeholder
    box.ClearTextOnFocus = false
    box.Text = ""
    box.Parent = parent
    return box
end

local noclipActive = false
local velocidadDeseada = 16
local saltoInfinito = false
local jumpPower = 50
local flyActivo = false
local flySpeed = 50
local flyConn
local noclipConn
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

local function enableNoclip(char)
    if noclipConn then noclipConn:Disconnect() noclipConn=nil end
    noclipConn = RunService.Stepped:Connect(function()
        if noclipActive and char and char.Parent then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide=false end
            end
        end
    end)
end

local function disableNoclip(char)
    if noclipConn then noclipConn:Disconnect() noclipConn=nil end
    if char and char.Parent then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then pcall(function() part.CanCollide=true end) end
        end
    end
end

local function aplicarVelocidad(char)
    local hum = char:WaitForChild("Humanoid")
    hum.WalkSpeed = velocidadDeseada
    hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if hum.WalkSpeed ~= velocidadDeseada then
            hum.WalkSpeed = velocidadDeseada
        end
    end)
end

if player.Character then aplicarVelocidad(player.Character) end

player.CharacterAdded:Connect(function(char)
    character = char
    hrp = char:WaitForChild("HumanoidRootPart")
    humanoid = char:WaitForChild("Humanoid")
    aplicarVelocidad(char)
    if noclipActive then enableNoclip(char) end
end)

UserInputService.JumpRequest:Connect(function()
    if saltoInfinito and humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

local function aplicarJumpPower()
    if humanoid then humanoid.JumpPower = jumpPower end
end
aplicarJumpPower()

local function startFly()
    if flyActivo then return end
    flyActivo=true
    local bg=Instance.new("BodyGyro",hrp)
    bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
    bg.P=9e4
    local bv=Instance.new("BodyVelocity",hrp)
    bv.MaxForce=Vector3.new(9e9,9e9,9e9)
    humanoid.PlatformStand=true
    flyConn=RunService.RenderStepped:Connect(function()
        if not flyActivo then return end
        bg.CFrame=Workspace.CurrentCamera.CFrame
        local move=humanoid.MoveDirection
        local vertical=Workspace.CurrentCamera.CFrame.LookVector.Y
        bv.Velocity=Vector3.new(move.X*flySpeed,vertical*flySpeed,move.Z*flySpeed)
    end)
end

local function stopFly()
    flyActivo=false
    humanoid.PlatformStand=false
    for _,v in pairs(hrp:GetChildren()) do if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then v:Destroy() end end
    if flyConn then flyConn:Disconnect() flyConn=nil end
end

local antiCaidaActive = false
local lastSafePositions = {}
local fallCount = 0
local VOID_Y = 11
local TARGET_X = 6996
local MIN_X = 1000
local MAX_DISTANCE = 500
local MAX_HISTORY = 100
local GRAVITY_REDUCE_TIME = 0.3
local GRAVITY_FACTOR = 0.2
local FLOOR_CHECK_DISTANCE = 5
local workspaceGravity = workspace.Gravity

local function isNearTarget(pos)
    return pos.X >= MIN_X and math.abs(pos.X-TARGET_X) <= MAX_DISTANCE
end

local function isFloorBelow()
    local rayOrigin = hrp.Position
    local rayDirection = Vector3.new(0,-FLOOR_CHECK_DISTANCE,0)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {character}
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    local result = workspace:Raycast(rayOrigin,rayDirection,raycastParams)
    return result~=nil
end

local function updateSafePosition()
    if humanoid then
        local pos=hrp.Position
        if pos.X<MIN_X then
            lastSafePositions={}
            fallCount=0
            return
        end
        if isNearTarget(pos) and isFloorBelow() then
            if #lastSafePositions==0 or (lastSafePositions[#lastSafePositions]-pos).Magnitude>0.5 then
                table.insert(lastSafePositions,pos)
                if #lastSafePositions>MAX_HISTORY then table.remove(lastSafePositions,1) end
            end
        end
    end
end

local function reduceGravityTemporarily()
    workspace.Gravity = workspaceGravity*GRAVITY_FACTOR
    task.delay(GRAVITY_REDUCE_TIME,function()
        workspace.Gravity = workspaceGravity
    end)
end

local function teleportToLastSafe()
    if #lastSafePositions==0 then return end
    local pos=lastSafePositions[#lastSafePositions]
    if isNearTarget(pos) then
        hrp.CFrame = CFrame.new(pos)
        hrp.Velocity = Vector3.new(0,0,0)
        table.remove(lastSafePositions)
        fallCount = fallCount+1
        if fallCount>=2 then reduceGravityTemporarily() end
    end
end

RunService.RenderStepped:Connect(function()
    if antiCaidaActive then
        if not character or not hrp then return end
        updateSafePosition()
        if hrp.Position.Y <= VOID_Y and hrp.Position.X >= MIN_X then
            teleportToLastSafe()
        elseif hrp.Position.Y > VOID_Y then
            fallCount=0
        end
    end
end)

player.CharacterAdded:Connect(function(char)
    character=char
    hrp=char:WaitForChild("HumanoidRootPart")
    humanoid=char:WaitForChild("Humanoid")
    lastSafePositions={}
    fallCount=0
    aplicarVelocidad(char)
    aplicarJumpPower()
end)

local yPos=10
for _, submenu in ipairs(menuOrder) do
    createButton(leftFrame,submenu,UDim2.new(1,-20,0,30),UDim2.new(0,10,0,yPos),function()
        for _, child in pairs(rightFrame:GetChildren()) do child:Destroy() end
        local optionY=10
        for _, option in ipairs(menuData[submenu]) do
            if submenu=="LocalPlayer" then
                if option=="Noclip" then
                    createButton(rightFrame,"Noclip",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,optionY),function()
                        noclipActive = not noclipActive
                        if noclipActive then enableNoclip(character) else disableNoclip(character) end
                    end)
                elseif option=="Fly" then
                    createLabel(rightFrame,"Fly Speed:",UDim2.new(0,80,0,28),UDim2.new(0,10,0,optionY))
                    local flyBox = createBox(rightFrame,tostring(flySpeed),UDim2.new(0,80,0,28),UDim2.new(0,100,0,optionY))
                    createButton(rightFrame,"Aplicar",UDim2.new(0,60,0,28),UDim2.new(0,190,0,optionY),function()
                        local val = tonumber(flyBox.Text)
                        if val and val>0 then flySpeed = val end
                    end)
                    createButton(rightFrame,"Fly",UDim2.new(1,-20,0,28),UDim2.new(0,10,0,optionY+32),function()
                        if flyActivo then stopFly() else startFly() end
                    end)
                    optionY = optionY + 32
                elseif option=="Velocidad" then
                    createLabel(rightFrame,"Velocidad:",UDim2.new(0,80,0,28),UDim2.new(0,10,0,optionY))
                    local speedBox = createBox(rightFrame,tostring(velocidadDeseada),UDim2.new(0,80,0,28),UDim2.new(0,100,0,optionY))
                    createButton(rightFrame,"Aplicar",UDim2.new(0,60,0,28),UDim2.new(0,190,0,optionY),function()
                        local val = tonumber(speedBox.Text)
                        if val and val>0 then
                            velocidadDeseada = val
                            if humanoid then humanoid.WalkSpeed = velocidadDeseada end
                        end
                    end)
                elseif option=="Salto Infinito" then
                    createLabel(rightFrame,"JumpPower:",UDim2.new(0,80,0,28),UDim2.new(0,10,0,optionY))
                    local jumpBox = createBox(rightFrame,tostring(jumpPower),UDim2.new(0,80,0,28),UDim2.new(0,100,0,optionY))
                    createButton(rightFrame,"Aplicar",UDim2.new(0,60,0,28),UDim2.new(0,190,0,optionY),function()
                        local val = tonumber(jumpBox.Text)
                        if val and val>0 then
                            jumpPower = val
                            aplicarJumpPower()
                        end
                    end)
                    createButton(rightFrame,"Activar",UDim2.new(1,-20,0,28),UDim2.new(0,10,0,optionY+32),function()
                        saltoInfinito = not saltoInfinito
                    end)
                    optionY = optionY + 32
                end
            elseif submenu=="Troll" then
                createButton(rightFrame,option,UDim2.new(1,-20,0,30),UDim2.new(0,10,0,optionY),function()
                    if option=="Auto win (Troll)" then
                        local DeathEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("ModuleScript"):WaitForChild("Death")
                        for _, plr in pairs(Players:GetPlayers()) do
                            if plr~=player then DeathEvent:FireServer(plr.Name) end
                        end
                    elseif option=="Menu troll" then
                        loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptcreations-sbs/DEATH-CONTROL-/refs/heads/main/AUTO_WIN_TROLL.lua",true))()
                    end
                end)
            elseif submenu=="Inocente" then
                createButton(rightFrame,option,UDim2.new(1,-20,0,30),UDim2.new(0,10,0,optionY),function()
                    if option=="Invisible" then
                        loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptcreations-sbs/Invisible-to-the-innocent/refs/heads/main/Inocente.lua",true))()
                    elseif option=="Anti caída" then
                        antiCaidaActive = not antiCaidaActive
                    end
                end)
            elseif submenu=="TP" then
                createButton(rightFrame,"TP GUI",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,optionY),function()
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptcreations-sbs/TP-GUI-/refs/heads/main/Run_or_die.lua", true))()
                end)
            else
                createButton(rightFrame,option,UDim2.new(1,-20,0,30),UDim2.new(0,10,0,optionY),function()
                    print("Opción seleccionada:", option)
                end)
            end
            optionY = optionY + 40
        end
    end)
    yPos = yPos+40
end

print("GUI cargada completamente con todos los submenús funcionales y JumpPower/Fly/Velocidad modificables, TP corregido")
