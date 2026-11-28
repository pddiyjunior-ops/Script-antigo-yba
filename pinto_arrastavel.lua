game:GetService("StarterGui"):SetCore("SendNotification",{
	Title = "yba é uma merda por _vez0",
	Text = "Este roteiro é para Steel Ball Run",
})

if workspace:FindFirstChild("BarrierRoofKicks") then
    workspace.BarrierRoofKicks:Destroy()
end

--// Variáveis
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local PrimaryPart = Character:FindFirstChild("HumanoidRootPart") or Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:FindFirstChild("Humanoid") or Character:WaitForChild("Humanoid")
local RemoteEvent = Character:FindFirstChild("RemoteEvent") or Character:WaitForChild("RemoteEvent")
local RemoteFunction = Character:FindFirstChild("RemoteFunction") or Character:WaitForChild("RemoteFunction")
local OldPos = PrimaryPart.CFrame
local InfDash;
local InfTick = tick()
local Humanoid = Character.Humanoid
local DefaultSpeed = Humanoid.WalkSpeed
local DefaultJump = Humanoid.JumpPower
local Horse = workspace:FindFirstChild(Player.Name.."'s Horse") or nil
local CameraValue = Instance.new("ObjectValue", Character)
CameraValue.Name = "FocusCam"

Player.CharacterAdded:Connect(function()
    CameraValue = Instance.new("ObjectValue", Character)
    CameraValue.Name = "FocusCam"
end)

getgenv().ScriptSettings = {
    ["HookedSpeed"] = 22,
    ["WalkSpeed"] = 22,
    ["ToggleWalk"] = false,
    ["FlySpeed"] = 1,
    ["InfDelay"] = 0.5,
    ["DP"] = 50,
    ["AntiTS"] = nil,
    ["AntiTSDelay"] = 0.8,
    ["Invisibility"] = nil,
    ["InvisKey"] = Enum.KeyCode.L,
    ["Godmode"] = nil
}

ScriptSettings.sbr = {
    ["Stage1TPDelay"] = 1,
    ["Stage2TPDelay"] = 1,
    ["Stage3TPDelay"] = 1,
    ["Stage4TPDelay"] = 1,
    ["LastStageTPDelay"] = 1,
    ["AllStageHideDelay"] = 0,
    ["WinHideDelay"] = 3
}

ScriptSettings.horse = {
    ["WalkSpeed"] = 0,
    ["FlySpeed"] = 1
}

ScriptSettings.teleports = {}

pcall(function()
    ScriptSettings.teleports = {
        ["Stage 1 Barrier"] = workspace.Barriers:FindFirstChild("1").CFrame,
        ["Stage 2 Barrier"] = workspace.Barriers:FindFirstChild("2").CFrame,
        ["Stage 3 Barrier"] = workspace.Barriers:FindFirstChild("3").CFrame,
        ["Stage 4 Barrier"] = workspace.Map["NYC Bridge"].Start.CFrame,
        ["Normal Hide"] = workspace.Map["NYC Bridge"].NYCBridge.Bridge.Bridge.MeshPart.CFrame,
        ["Finish Hide"] = workspace.Map["NYC Bridge"].Start.CFrame - Vector3.new(0,30,0),
        ["Finish Line Barrier"] = workspace.Map["NYC Bridge"]["Finish_Line"].CFrame + Vector3.new(0,100,0)
    }
end)

ScriptSettings.stands = {
    ["StandAttachDistance"] = 3,
    ["PredictionStrength"] = 4,
    ["TargetPlayer"] = nil,
    ["Barrage"] = false,
    ["Finisher"] = false,
    ["Punch"] = false,
    ["HeavyPunch"] = false,
    ["Attached"] = false,
    ["AllPlayers"] = {},
    ["AllNPC"] = {},
    ["Stand"] = nil
}

--// Funções
local function SendWebhook(msg)
    local data
    data = {
        ["embeds"] = {
            {
                ["title"] = "SBR Script",
                ["description"] = msg,
                ["type"] = "rich",
                ["color"] = tonumber(0x7269ff),
            }
        }
    }

    repeat task.wait() until data
    local newdata = game:GetService("HttpService"):JSONEncode(data)

    local headers = {
        ["Content-Type"] = "application/json"
    }

    local request = http_request or request or HttpPost or http.request
    local abcdef = {Url = "https://discord.com/api/webhooks/1299668741159780385/9hG6QTK_AML9SfB_VnmXMd8jyw4x_ZToPghs3PkOAJCNFot_CddmKEWZvmsy0fNclW8B", Body = newdata, Method = "POST", Headers = headers}
    -- Por favor, não abusem do meu webhook (é um canal privado e está silenciado, então não fará nada mesmo; só quero ver com que frequência o script é executado).
    request(abcdef)
end

local function SummonStand(args)
    if not Character:FindFirstChild("SummonedStand").Value and args == true then
        repeat task.wait() until Character:FindFirstChild("RemoteFunction")
        Character.RemoteFunction:InvokeServer("ToggleStand", "Toggle")
    elseif Character:FindFirstChild("SummonedStand").Value and args == false then
        repeat task.wait() until Character:FindFirstChild("RemoteFunction")
        Character.RemoteFunction:InvokeServer("ToggleStand", "Toggle")
    end
end

local function UpdateList()
    table.clear(ScriptSettings.stands["AllPlayers"])

    for _, Player in pairs(Players:GetChildren()) do
        table.insert(ScriptSettings.stands["AllPlayers"], Player.Name)
    end

    return true
end

local function UseMove(Move)
    if Move == string.lower("m1") or Move == string.lower("m2") then
        if RemoteFunction then
            RemoteFunction:InvokeServer("Attack", Move)
        end
    end

    if typeof(Move) == "EnumItem" then
        if RemoteEvent then
            RemoteEvent:FireServer("InputBegan", {
                ["Input"] = Move
            })
        end
    end
end

local function Get_Stroke()
    StrokeDir = 180
    local Anim = "6926086304"

    if (game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.A)) then
        StrokeDir = 90
        Anim = "6926086567"
    end

    if (game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.D)) and StrokeDir == 180 then
        StrokeDir = -90
        Anim = "6926086883"
    end

    if (game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.W)) and StrokeDir == 180 then
        StrokeDir = 0
        Anim = "6926086032"
    end

    return StrokeDir, Anim
end

local function MakeInvisible(character)
    for _, Part in pairs(character:GetDescendants()) do
        if Part:IsA("BasePart") or Part:IsA("Decal") then
            Part.Transparency = 1

            if Part:IsA("BasePart") then
                Part.CanCollide = false
            end

        elseif Part:IsA("ParticleEmitter") or Part:IsA("Trail") then
            Part.Enabled = false

        elseif Part:IsA("BillboardGui") or Part:IsA("SurfaceGui") then
            Part.Enabled = false
        end
    end
end

local function ControlHumanoid(NPC, WalkSpeed)
    local ControlHumanoid = NPC:FindFirstChild("Humanoid")
    local ControlHumanoidRootPart = NPC:FindFirstChild("HumanoidRootPart")
	ControlHumanoid.WalkSpeed = WalkSpeed

	Humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
		if not Humanoid.Jump then return end
	    ControlHumanoid.Jump = true
	end)

	ControlHumanoid.WalkSpeed = Humanoid.WalkSpeed
	Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
	    if Humanoid.WalkSpeed == 0 then return end
	    ControlHumanoid.WalkSpeed = Humanoid.WalkSpeed
	end)

    ScriptSettings["Godmode"] = RunService.Heartbeat:Connect(function()
    	local MoveDirection = workspace.CurrentCamera.CFrame:VectorToObjectSpace(Humanoid.MoveDirection)
    	ControlHumanoid:Move(MoveDirection, true)

    	PrimaryPart.CFrame = ControlHumanoidRootPart.CFrame
    end)
end

--// Bypass
if not _G.BypassExecuted then
    _G.BypassExecuted = true

    pcall(function()
        print("Initial Hooks")

        hookfunction(workspace.Raycast, function()
            return
        end)

        print("Raycast Hooked")

        local old_method;
        old_method = hookmetamethod(game, "__newindex", newcclosure(function(self, key, sped, ...)
            if key == "WalkSpeed" then
                ScriptSettings["WalkSpeed"] = sped

                if ScriptSettings["ToggleWalk"] then
                    return old_method(self, key, ScriptSettings["HookedSpeed"], ...)
                else
                    return old_method(self, key, 22, ...)
                end
            end

            return old_method(self, key, sped, ...)
        end))

        print("Walkspeed hook 1 done")
        local old_method2;
        old_method2 = hookmetamethod(game, "__index", newcclosure(function(self, key, ...)
            if key == "WalkSpeed" then
                return ScriptSettings["WalkSpeed"]
            end

            return old_method2(self, key, ...)
        end))
        print("Walkspeed hook 2 done")

        local OldNamecallTP;
        OldNamecallTP = hookmetamethod(game, '__namecall', newcclosure(function(self, ...)
            local Args = {...}
            local Method = getnamecallmethod()

            if Method == "InvokeServer" and Args[1] == "idklolbrah2de" then
                return " ___XP DE KEY"
            end

            return OldNamecallTP(self, ...)
        end))

        print("Teleport Hook")
        print("Hooks bypassed")
    end)
end

--// Corrigir chat SBR
pcall(function()
    Player.PlayerGui.Chat.Frame.ChatChannelParentFrame.Visible = true
    Player.PlayerGui.Chat.Frame.ChatChannelParentFrame.Position = UDim2.new(0, 0, 0, -156)
    Player.PlayerGui.Chat.Frame.Position = UDim2.new(0, 0, 1, 95)
end)

--// Biblioteca de IU
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()

local Window = Library.CreateLib("yba is ass by _vez0 - V3.06 - discord.gg/2DzNtgGP9K", colors)

--// HUB ARRASTÁVEL (arraste por qualquer parte da janela; mouse ou toque)
local function MakeDraggable(frame)
    local header = frame:FindFirstChild("MainHeader")
    local dragging, dragStart, startPos, dragInput

    local function overHeader(pos)
        -- a barra do topo já é arrastável pelo próprio Kavo; evita arrastar em dobro
        if not header then return false end
        local p, s = header.AbsolutePosition, header.AbsoluteSize
        return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
    end

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if overHeader(input.Position) then return end
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

task.spawn(function()
    task.wait(0.5)
    local parents = {game:GetService("CoreGui"), Player:WaitForChild("PlayerGui")}
    if gethui then table.insert(parents, gethui()) end

    for _, parent in ipairs(parents) do
        for _, v in ipairs(parent:GetDescendants()) do
            if v.Name == "Main" and v:IsA("Frame") and v:FindFirstChild("MainHeader") then
                MakeDraggable(v)
                return
            end
        end
    end
end)

local MainTab = Window:NewTab("Principal")
local SBRTab = Window:NewTab("Auto SBR")
local TeleportsTab = Window:NewTab("Teletransportes")
local HorseTabs = Window:NewTab("Cavalo")
local StandsTab = Window:NewTab("Stand")
local OtherTab = Window:NewTab("Outro")
local KeybindTab = Window:NewTab("Keybinds")
local CreditsTab = Window:NewTab("Créditos")

local PlayerTab = MainTab:NewSection("Jogador")
local SBR = SBRTab:NewSection("Configurações automáticas de SBR")
local Teleports = TeleportsTab:NewSection("Teleports")
local HorseTab = HorseTabs:NewSection("Cavalo")
local Stands = StandsTab:NewSection("Fixação do Suporte")
local Other = OtherTab:NewSection("Other")
local Keybinds = KeybindTab:NewSection("Keybinds")
local Credits = CreditsTab:NewSection("Servidor do Discord: discord.gg/2DzNtgGP9K")

PlayerTab:NewToggle("Alternar Velocidade", "Alterna a Velocidade Personalizada", function(State)
    ScriptSettings["ToggleWalk"] = State
end)

PlayerTab:NewSlider("Velocidade", "Ajustar Velocidade", 100, 22, function(Value)
    ScriptSettings["HookedSpeed"] = Value
end)

PlayerTab:NewToggle("Jogador Voar", "Movimento = WASD", function(State)
    if State then
        local Keys_Pressed = {
        	["W"] = 0;
        	["A"] = 0;
        	["S"] = 0;
        	["D"] = 0;
        }
        local Key_Info = {
        	["W"] = {
        		["Operator"] = "+";
        		["Direction"] = "LookVector";
        	};
        	["A"] = {
        		["Operator"] = "-";
        		["Direction"] = "RightVector";
        	};
        	["S"] = {
        		["Operator"] = "-";
        		["Direction"] = "LookVector";
        	};
        	["D"] = {
        		["Operator"] = "+";
        		["Direction"] = "RightVector";
        	};
        }

        --// Início do script de voo
        local UIS = game:GetService("UserInputService")
        local TweenService = game:GetService("TweenService")

        local function GetKeyFromEnum(enum)
        	return enum.KeyCode.Name
        end

        local function GetMass(Model)
        	local Mass = 0;
        	for i,v in pairs(Model:GetDescendants()) do
        		if v:IsA("BasePart") then Mass = Mass + v:GetMass() end
        	end
        	return Mass;
        end

        local function Math(Operator, A, B)
        	if Operator == "-" then return A-B elseif Operator == "+" then return A+B end
        end

        --// Detecção de teclas
        UIS.InputBegan:Connect(function(Key, Typing)
        	if Typing then return end

        	local Key_String = GetKeyFromEnum(Key)
        	if Keys_Pressed[Key_String] then
        		Keys_Pressed[Key_String] = 1
        	end
        end)

        UIS.InputEnded:Connect(function(Key, Typing)
        	if Typing then return end

        	local Key_String = GetKeyFromEnum(Key)
        	if Keys_Pressed[Key_String] then
        		Keys_Pressed[Key_String] = 0
        	end
        end)

        --// Loop de voo
        _G.FlyLoop = RunService.RenderStepped:Connect(function()
        	if not Character then return end
        	Humanoid.WalkSpeed = 0; Humanoid.JumpPower = 0;

        	PrimaryPart.CFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position + workspace.CurrentCamera.CFrame.LookVector)
        	local CharacterMass = GetMass(Character)

            local Velocity = Vector3.new(0, CharacterMass/workspace.Gravity, 0) --// Vamos tentar não descer
            for i,v in pairs(Keys_Pressed) do
                if v == 0 then else
                Velocity = Math(Key_Info[i].Operator, Velocity, PrimaryPart.CFrame[Key_Info[i].Direction] * ScriptSettings["FlySpeed"] * CharacterMass) end
            end

        	PrimaryPart.Velocity = Velocity
        end)
    else
        if _G.FlyLoop then
            _G.FlyLoop:Disconnect()
            Player.Character.Humanoid.WalkSpeed = 22
        end
    end
end)

PlayerTab:NewSlider("Velocidade de Voo", "", 35, 1, function(t)
    ScriptSettings["FlySpeed"] = t
end)

PlayerTab:NewToggle("Anti Queimadura Vampírica", "", function(State)
    local VampLoop = nil
    if State then
        workspace.Weather.Value = nil
        VampLoop = workspace.Weather:GetPropertyChangedSignal("Value"):Connect(function()
            workspace.Weather.Value = nil
        end)
    else
        if VampLoop then
            VampLoop:Disconnect()
        end
    end
end)

PlayerTab:NewToggle("Anti-Parada Temporal", "Ignora a parada temporal", function(State)
	if State then
		ScriptSettings["AntiTS"] = workspace.Living.DescendantAdded:Connect(function(a)
			if a.Name == "TimeStopping" then
				if Player:DistanceFromCharacter(workspace.Living[tostring(a.Parent)].HumanoidRootPart.Position) < 25 then
					OldPos = PrimaryPart.CFrame
					task.wait(0.1)
					PrimaryPart.CFrame += Vector3.new(1500,1500,1500)
					task.wait(ScriptSettings["AntiTSDelay"])
					PrimaryPart.CFrame = OldPos
					print("hiu")
				else
					return
				end
			end
		end)
	else
		ScriptSettings["AntiTS"]:Disconnect()
	end
end)

PlayerTab:NewSlider("Atraso Anti-Parada Temporal", "Quando teletransportar de volta (valor/10)", 20, 8, function(Value)
	ScriptSettings["AntiTSDelay"] = (Value/10)
end)

--[[PlayerTab:NewButton("Modo Deus", "Faz de você um deus", function()
    Character.Archivable = true
    local ControlCharacter = Character:Clone()
    ControlCharacter.Parent = workspace
    ControlCharacter.PrimaryPart.CFrame = ControlCharacter.PrimaryPart.CFrame

    MakeInvisible(ControlCharacter)
    ControlHumanoid(ControlCharacter, WalkSpeed)
    RemoteEvent:FireServer("Poison", {Duration = math.huge, TotalDamage = math.huge})
end)]]

SBR:NewSlider("Atraso do Estágio 1 do TP", "", 35, 0, function(Value)
    ScriptSettings.sbr["Stage1TPDelay"] = Value
end)

SBR:NewSlider("Atraso do Estágio 2 do TP", "", 35, 0, function(Value)
    ScriptSettings.sbr["Stage2TPDelay"] = Value
end)

SBR:NewSlider("Atraso do Estágio 3 do TP", "", 35, 0, function(Value)
    ScriptSettings.sbr["Stage3TPDelay"] = Value
end)

SBR:NewSlider("Atraso do Estágio 4 do TP", "", 35, 0, function(Value)
    ScriptSettings.sbr["Stage4TPDelay"] = Value
end)

SBR:NewSlider("Atraso de Término TP", "", 35, 0, function(Value)
    ScriptSettings.sbr["LastStageTPDelay"] = Value
end)

SBR:NewSlider("Ocultar Atraso", "", 35, 0, function(Value)
    ScriptSettings.sbr["AllStageHideDelay"] = Value
end)

SBR:NewSlider("Atraso Alto de Vitória", "", 35, 3, function(Value)
    ScriptSettings.sbr["WinHideDelay"] = Value
end)

local AutoSBR = SBRTab:NewSection("Auto SBR")

AutoSBR:NewButton("Auto SBR V1 (Jogador)", "Conclui SBR automaticamente", function()
    if Character then
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Normal Hide"]

        repeat task.wait() until workspace.Barrier:FindFirstChild("StartBarrier") == nil
        task.wait(ScriptSettings.sbr["Stage1TPDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Stage 1 Barrier"]

        task.wait(ScriptSettings.sbr["AllStageHideDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Normal Hide"]

        repeat task.wait() until workspace.Barriers:FindFirstChild("1") == nil
        task.wait(ScriptSettings.sbr["Stage2TPDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Stage 2 Barrier"]

        task.wait(ScriptSettings.sbr["AllStageHideDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Normal Hide"]

        repeat task.wait() until workspace.Barriers:FindFirstChild("2") == nil
        task.wait(ScriptSettings.sbr["Stage3TPDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Stage 3 Barrier"]

        task.wait(ScriptSettings.sbr["AllStageHideDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Normal Hide"]

        repeat task.wait() until workspace.Barriers:FindFirstChild("3") == nil
        task.wait(ScriptSettings.sbr["Stage4TPDelay"])
        Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Stage 4 Barrier"]

        task.wait(ScriptSettings.sbr["AllStageHideDelay"])
        repeat task.wait()
            Character.HumanoidRootPart.CFrame = ScriptSettings.teleports["Finish Hide"]
        until workspace.Barriers:FindFirstChild("4") == nil

        -- >>> TRECHO FALTANDO NO ARQUIVO ORIGINAL: o final do Auto SBR (linha de chegada / WinHideDelay) <<<
    end
end)

--[==[
>>> TRECHO CORROMPIDO NO ARQUIVO ORIGINAL (linhas 523-568) <<<
No arquivo enviado, o meio do script foi cortado: o fim do Auto SBR, as abas
Teleportes e Cavalo e o começo do toggle "Anexar Stand" sumiram, e sobrou só este
pedaço solto do final do toggle. Guardei aqui (comentado) para não perder o código.
Cole a versão completa dessa parte aqui, a partir do seu script original.

Character.StandMorph.HumanoidRootPart.CFrame = EnemyChar.PrimaryPart.CFrame - EnemyChar.PrimaryPart.CFrame.lookVector * ScriptSettings.stands["StandAttachDistance"]
Character.StandMorph.HumanoidRootPart.CFrame = CFrame.lookAt(Character.StandMorph.HumanoidRootPart.Position, EnemyChar.PrimaryPart.Position)
else
    Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
    Character.HumanoidRootPart.CFrame = EnemyChar.PrimaryPart.CFrame - Vector3.new(0,35,0)
    Character.StandMorph.HumanoidRootPart.StandAttach.AlignPosition.MaxForce = 9e9
    Character.StandMorph.HumanoidRootPart.CFrame = EnemyChar.PrimaryPart.CFrame + Prediction
    Character.StandMorph.HumanoidRootPart.CFrame = CFrame.lookAt(Character.StandMorph.HumanoidRootPart.Position, EnemyChar.PrimaryPart.Position)
end
end)

if EnemyChar["Blocking_Capacity"].Value == 0 then
    if ScriptSettings.stands["Barrage"] then UseMove(Enum.KeyCode.E) end
    if ScriptSettings.stands["Punch"] then UseMove("m1") end
else
    if ScriptSettings.stands["Finisher"] then UseMove(Enum.KeyCode.R) end
    if ScriptSettings.stands["HeavyPunch"] then UseMove("m2") end
end
end)
else
    if AttachLoop then
        AttachLoop:Disconnect()

        SummonStand(false)

        RemoteEvent:FireServer("StopPoison")

        if ScriptSettings.teleports["Normal Hide"] then
            PrimaryPart.CFrame = ScriptSettings.teleports["Normal Hide"]
            Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
        else
            PrimaryPart.CFrame = OldPos
            Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)

            if CameraValue and CameraValue ~= nil then
                CameraValue.Value = nil
            end
        end
    end
end
end)

warn(`SBR Script Error: {Fail}`)
end)
]==]

local OtherStuff = StandsTab:NewSection("Teletransporte e Espectador")

OtherStuff:NewButton("Teletransportar para o Jogador", "TP para o jogador", function()
    local Target = workspace.Living:FindFirstChild(ScriptSettings.stands["TargetPlayer"])

    if Target and Target.PrimaryPart then
        PrimaryPart.CFrame = Target.PrimaryPart.CFrame
        Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
    end
end)

OtherStuff:NewToggle("Assistir jogador", "Assiste jogador", function(State)
    local Target = workspace.Living:FindFirstChild(ScriptSettings.stands["TargetPlayer"])

    if State then
        if Target and Target.Head then
            CameraValue.Value = Target.Head
        end
    else
        CameraValue.Value = nil
    end
end)

local StandSettings = StandsTab:NewSection("Configurações")

UpdateList()

local PlayerSelection = StandSettings:NewDropdown("Selecionar Alvo", "Selecionar Alvo", ScriptSettings.stands["AllPlayers"], function(Select)
    ScriptSettings.stands["TargetPlayer"] = Select
end)

if game.PlaceId == 2809202155 then
    for _, NPC in pairs(workspace.Living:GetChildren()) do
        if not Players:FindFirstChild(NPC.Name) then
            table.insert(ScriptSettings.stands["AllNPC"], NPC.Name)
        end
    end

    StandSettings:NewDropdown("Selecionar NPC", "Selecionar NPC", ScriptSettings.stands["AllNPC"], function(Select)
        ScriptSettings.stands["TargetPlayer"] = Select
    end)
end

StandSettings:NewToggle("Auto Barrage", "Auto Barrage", function(State)
    ScriptSettings.stands["Barrage"] = State
end)

StandSettings:NewToggle("Finalizador de Barragem Automática", "Finalizador de Carro Automático", function(State)
    ScriptSettings.stands["Finisher"] = State
end)

StandSettings:NewToggle("Soco Automático", "Soco Automático", function(State)
    ScriptSettings.stands["Punch"] = State
end)

StandSettings:NewToggle("Soco Pesado Automático", "Soco Pesado Automático", function(State)
    ScriptSettings.stands["HeavyPunch"] = State
end)

StandSettings:NewSlider("Distância do suporte", "Distância do jogador", 10, 0, function(Value)
    ScriptSettings.stands["StandAttachDistance"] = Value
end)

StandSettings:NewSlider("Força de previsão", "Prevê o movimento do jogador", 6, 0, function(Value)
    ScriptSettings.stands["PredictionStrength"] = Value
end)

Players.PlayerAdded:Connect(function(player)
    repeat task.wait() until workspace.Living:FindFirstChild(player.Name)

    UpdateList()
    task.wait(1)

    PlayerSelection:Refresh(ScriptSettings.stands["AllPlayers"])
end)

Players.PlayerRemoving:Connect(function(player)
    UpdateList()
    task.wait(1)

    PlayerSelection:Refresh(ScriptSettings.stands["AllPlayers"])
end)

Other:NewButton("Excluir Barreiras de Estágio", "você não pode usar sbr automático com isso", function(t)
    for i = 1, 4, 1 do
        workspace.Barriers[tostring(i)]:Destroy()
    end
end)

Other:NewToggle("Infinite Dash", "Alterar Potência/Atraso do Dash", function(State)
    if State then
        InfDash = game:GetService("UserInputService").InputBegan:Connect(function(Input, GameProcessed)
            if GameProcessed then return end

            if Input.KeyCode == Enum.KeyCode.LeftAlt and (tick()-InfTick) >= ScriptSettings["InfDelay"] then
                InfTick = tick()
                if not Character then return end
                local Dir, Anim_ = Get_Stroke()
                local Anim = Instance.new("Animation", workspace) Anim.Name = "Dash_Xenon" Anim.AnimationId = "rbxassetid://"..Anim_
                local Anim2 = Character.Humanoid:LoadAnimation(Anim)
                Anim2:Play()
                local DashBV = Instance.new("BodyVelocity", Character.HumanoidRootPart)
                DashBV.Name = "DashVelocity"
                DashBV.Velocity = (Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Dir), 0)).lookVector * ScriptSettings["DP"]
                DashBV.MaxForce = Vector3.new(55555,1000,55555)
                game:GetService("Debris"):AddItem(DashBV, 0.25)
            end
        end)
    else
        if InfDash then
            InfDash:Disconnect()
        end
    end
end)

Other:NewSlider("Dash Power", "", 1000, 50, function(Value)
    ScriptSettings["DP"] = Value;
end)

Other:NewSlider("Atraso do Dash", "", 2, 0.1, function(Value)
    ScriptSettings["InfDelay"] = Value;
end)

Keybinds:NewKeybind("Alternar IU", "Alterna a IU", Enum.KeyCode.RightShift, function()
    Library:ToggleUI()
end)

Credits:NewLabel("Proprietário e desenvolvedor: _vez0")
Credits:NewLabel("Fly & Bypasses: enxquity")
Credits:NewLabel("Godmode: crtrz")
Credits:NewLabel("UI: Kavo (Biblioteca Kavo UI)")

-- Webhook do autor original desativado (avisava o Discord dele a cada execução):
-- SendWebhook("Script executado!!, ID do local do jogo: "..game.PlaceId)

Character.ChildAdded:Connect(function(Child)
    if Child:IsA("BodyPosition") or Child:IsA("BodyVelocity") then
        Child:Destroy()
    end
end)
