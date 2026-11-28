--[[
    SBR Hub - UI própria (sem Kavo, sem HttpGet)
    - Arrastável pela barra de cima ou pela lateral (mouse ou toque)
    - Botão "–" minimiza para uma bolinha; botão "X" fecha e desliga tudo
    - RightShift (ou a bolinha) mostra/esconde
]]

print("[SBR Hub] iniciando...")
local __ok, __err = xpcall(function()

local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local function Notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "SBR Hub", Text = text, Duration = 4})
    end)
end

Notify("Este roteiro é para Steel Ball Run")

if workspace:FindFirstChild("BarrierRoofKicks") then
    workspace.BarrierRoofKicks:Destroy()
end

--// Variáveis
local Character = Player.Character or Player.CharacterAdded:Wait()
local PrimaryPart = Character:FindFirstChild("HumanoidRootPart") or Character:WaitForChild("HumanoidRootPart", 15)
local Humanoid = Character:FindFirstChild("Humanoid") or Character:WaitForChild("Humanoid", 15)
-- remotes são procurados na hora de usar (não travam o carregamento fora do SBR/YBA)
local function GetRE() return Character and Character:FindFirstChild("RemoteEvent") end
local function GetRF() return Character and Character:FindFirstChild("RemoteFunction") end
local OldPos = PrimaryPart.CFrame
local InfDash
local InfTick = tick()
local DefaultSpeed = Humanoid.WalkSpeed
local DefaultJump = Humanoid.JumpPower
local Horse = workspace:FindFirstChild(Player.Name .. "'s Horse")
local CameraValue = Instance.new("ObjectValue", Character)
CameraValue.Name = "FocusCam"

getgenv().ScriptSettings = {
    ["HookedSpeed"] = 22,
    ["WalkSpeed"] = 22,
    ["ToggleWalk"] = false,
    ["FlySpeed"] = 1,
    ["InfDelay"] = 0.5,
    ["DP"] = 50,
    ["AntiTS"] = nil,
    ["AntiTSDelay"] = 0.8,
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

ScriptSettings.teleports = {}

pcall(function()
    ScriptSettings.teleports = {
        ["Stage 1 Barrier"] = workspace.Barriers:FindFirstChild("1").CFrame,
        ["Stage 2 Barrier"] = workspace.Barriers:FindFirstChild("2").CFrame,
        ["Stage 3 Barrier"] = workspace.Barriers:FindFirstChild("3").CFrame,
        ["Stage 4 Barrier"] = workspace.Map["NYC Bridge"].Start.CFrame,
        ["Normal Hide"] = workspace.Map["NYC Bridge"].NYCBridge.Bridge.Bridge.MeshPart.CFrame,
        ["Finish Hide"] = workspace.Map["NYC Bridge"].Start.CFrame - Vector3.new(0, 30, 0),
        ["Finish Line Barrier"] = workspace.Map["NYC Bridge"]["Finish_Line"].CFrame + Vector3.new(0, 100, 0)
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
    ["HideUnder"] = true,
    ["AllPlayers"] = {},
    ["AllNPC"] = {}
}

--// Funções
local function SummonStand(args)
    local summoned = Character:FindFirstChild("SummonedStand")
    if not summoned then return end
    if (not summoned.Value and args == true) or (summoned.Value and args == false) then
        repeat task.wait() until Character:FindFirstChild("RemoteFunction")
        Character.RemoteFunction:InvokeServer("ToggleStand", "Toggle")
    end
end

local function UpdateList()
    table.clear(ScriptSettings.stands["AllPlayers"])
    for _, plr in pairs(Players:GetChildren()) do
        table.insert(ScriptSettings.stands["AllPlayers"], plr.Name)
    end
    return true
end

local function UseMove(Move)
    if Move == "m1" or Move == "m2" then
        local rf = GetRF()
        if rf then
            rf:InvokeServer("Attack", Move)
        end
    elseif typeof(Move) == "EnumItem" then
        local re = GetRE()
        if re then
            re:FireServer("InputBegan", {
                ["Input"] = Move
            })
        end
    end
end

local function Get_Stroke()
    local StrokeDir = 180
    local Anim = "6926086304"

    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        StrokeDir = 90
        Anim = "6926086567"
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.D) and StrokeDir == 180 then
        StrokeDir = -90
        Anim = "6926086883"
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.W) and StrokeDir == 180 then
        StrokeDir = 0
        Anim = "6926086032"
    end

    return StrokeDir, Anim
end

local function GetTarget()
    local name = ScriptSettings.stands["TargetPlayer"]
    if not name then return nil end
    return workspace.Living:FindFirstChild(name)
end

local function InstallHooks()
--// Bypass
if not _G.BypassExecuted then
    _G.BypassExecuted = true

    pcall(function()
        hookfunction(workspace.Raycast, function()
            return
        end)

        local old_method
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

        local old_method2
        old_method2 = hookmetamethod(game, "__index", newcclosure(function(self, key, ...)
            if key == "WalkSpeed" then
                return ScriptSettings["WalkSpeed"]
            end

            return old_method2(self, key, ...)
        end))

        local OldNamecallTP
        OldNamecallTP = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local Args = {...}
            local Method = getnamecallmethod()

            if Method == "InvokeServer" and Args[1] == "idklolbrah2de" then
                return " ___XP DE KEY"
            end

            return OldNamecallTP(self, ...)
        end))
    end)
end

--// Corrigir chat SBR
pcall(function()
    Player.PlayerGui.Chat.Frame.ChatChannelParentFrame.Visible = true
    Player.PlayerGui.Chat.Frame.ChatChannelParentFrame.Position = UDim2.new(0, 0, 0, -156)
    Player.PlayerGui.Chat.Frame.Position = UDim2.new(0, 0, 1, 95)
end)

end

--==================================================================
--  BIBLIOTECA DE UI (própria)
--==================================================================
local Theme = {
    Bg = Color3.fromRGB(22, 22, 30),
    Top = Color3.fromRGB(32, 32, 44),
    Side = Color3.fromRGB(27, 27, 37),
    Elem = Color3.fromRGB(40, 40, 54),
    Dark = Color3.fromRGB(26, 26, 36),
    Accent = Color3.fromRGB(114, 105, 255),
    Text = Color3.fromRGB(235, 235, 245),
    Sub = Color3.fromRGB(150, 150, 172),
    Red = Color3.fromRGB(220, 70, 80),
}

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function Round(o, r)
    New("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o)
end

local function Safe(cb, ...)
    if not cb then return end
    local ok, err = pcall(cb, ...)
    if not ok then warn("[SBR Hub] " .. tostring(err)) end
end

local function IsPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

-- Arrasto genérico: arrastar `handle` move `target`
local function MakeDraggable(handle, target, conns)
    local state = {moved = 0}
    local dragging, dragStart, startPos = false, nil, nil

    handle.InputBegan:Connect(function(input)
        if IsPointer(input) then
            dragging = true
            state.moved = 0
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    table.insert(conns, UserInputService.InputChanged:Connect(function(input)
        if dragging and IsMove(input) then
            local d = input.Position - dragStart
            state.moved = math.max(state.moved, math.abs(d.X) + math.abs(d.Y))
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end))

    return state
end

local function CreateWindow(title)
    local Window = {Toggles = {}, Conns = {}, Tabs = {}}

    local guiParent
    pcall(function() guiParent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not guiParent then guiParent = Player:WaitForChild("PlayerGui") end

    pcall(function()
        local old = guiParent:FindFirstChild("SBRHub")
        if old then old:Destroy() end
    end)

    local Gui = New("ScreenGui", {
        Name = "SBRHub",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999,
    })
    if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end
    local okParent = pcall(function() Gui.Parent = guiParent end)
    if not okParent then Gui.Parent = Player:WaitForChild("PlayerGui") end
    Window.Gui = Gui

    -- tamanho que cabe na tela (celular incluso)
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(900, 500)
    local W = math.min(520, vp.X - 30)
    local H = math.min(330, vp.Y - 60)

    local Main = New("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(W, H),
        Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, Gui)
    Round(Main, 10)
    Window.Main = Main

    -- Barra superior
    local Top = New("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Top,
        BorderSizePixel = 0,
    }, Main)

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -90, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, Top)

    local CloseBtn = New("TextButton", {
        Size = UDim2.fromOffset(28, 22),
        Position = UDim2.new(1, -34, 0.5, -11),
        BackgroundColor3 = Theme.Red,
        Text = "X",
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1),
        AutoButtonColor = true,
    }, Top)
    Round(CloseBtn, 5)

    local MinBtn = New("TextButton", {
        Size = UDim2.fromOffset(28, 22),
        Position = UDim2.new(1, -68, 0.5, -11),
        BackgroundColor3 = Theme.Elem,
        Text = "–",
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextColor3 = Theme.Text,
        AutoButtonColor = true,
    }, Top)
    Round(MinBtn, 5)

    -- Lateral (abas)
    local Side = New("Frame", {
        Position = UDim2.new(0, 0, 0, 34),
        Size = UDim2.new(0, 112, 1, -34),
        BackgroundColor3 = Theme.Side,
        BorderSizePixel = 0,
    }, Main)

    local TabList = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, Side)
    New("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, TabList)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8),
    }, TabList)

    local Pages = New("Frame", {
        Position = UDim2.new(0, 112, 0, 34),
        Size = UDim2.new(1, -112, 1, -34),
        BackgroundTransparency = 1,
    }, Main)

    -- Bolinha (quando minimizado)
    local Bubble = New("TextButton", {
        Size = UDim2.fromOffset(46, 46),
        Position = UDim2.new(0, 16, 0.5, -23),
        BackgroundColor3 = Theme.Accent,
        Text = "SBR",
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1),
        Visible = false,
        AutoButtonColor = true,
    }, Gui)
    Round(Bubble, 23)

    -- Arrastar: barra de cima + lateral (janela) e a bolinha
    MakeDraggable(Top, Main, Window.Conns)
    MakeDraggable(Side, Main, Window.Conns)
    local bubbleState = MakeDraggable(Bubble, Bubble, Window.Conns)

    function Window:SetVisible(v)
        Main.Visible = v
        Bubble.Visible = not v
    end

    function Window:ToggleUI()
        Window:SetVisible(not Main.Visible)
    end

    function Window:Destroy()
        -- desliga tudo o que estiver ligado
        for _, t in ipairs(Window.Toggles) do
            if t.State then
                t.State = false
                Safe(t.Callback, false)
            end
        end
        for _, c in ipairs(Window.Conns) do
            pcall(function() c:Disconnect() end)
        end
        Gui:Destroy()
    end

    MinBtn.MouseButton1Click:Connect(function() Window:SetVisible(false) end)
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)
    Bubble.MouseButton1Click:Connect(function()
        if bubbleState.moved < 6 then Window:SetVisible(true) end
    end)

    -- Abas
    local currentTab
    local tabCount = 0

    local function SelectTab(tab)
        if currentTab then
            currentTab.Page.Visible = false
            currentTab.TabButton.BackgroundColor3 = Theme.Side
            currentTab.TabButton.TextColor3 = Theme.Sub
        end
        currentTab = tab
        tab.Page.Visible = true
        tab.TabButton.BackgroundColor3 = Theme.Accent
        tab.TabButton.TextColor3 = Color3.new(1, 1, 1)
    end

    function Window:Tab(name)
        tabCount = tabCount + 1
        local Tab = {}

        local Button = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = Theme.Side,
            Text = name,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = Theme.Sub,
            AutoButtonColor = false,
            LayoutOrder = tabCount,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, TabList)
        Round(Button, 6)

        local Page = New("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        }, Pages)
        New("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, Page)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8),
        }, Page)

        Tab.Page = Page
        Tab.TabButton = Button
        local order = 0
        local function nextOrder()
            order = order + 1
            return order
        end

        Button.MouseButton1Click:Connect(function() SelectTab(Tab) end)
        if not currentTab then SelectTab(Tab) end

        local function Row(name, desc, height)
            local h = height or ((desc and desc ~= "") and 46 or 34)
            local f = New("Frame", {
                Size = UDim2.new(1, 0, 0, h),
                BackgroundColor3 = Theme.Elem,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
            }, Page)
            Round(f)
            local hasDesc = desc and desc ~= ""
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 10, 0, hasDesc and 5 or 0),
                Size = UDim2.new(1, -70, 0, hasDesc and 20 or h),
                Font = Enum.Font.GothamMedium,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, f)
            if hasDesc then
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0, 25),
                    Size = UDim2.new(1, -70, 0, 15),
                    Font = Enum.Font.Gotham,
                    Text = desc,
                    TextColor3 = Theme.Sub,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, f)
            end
            return f
        end

        function Tab:Section(text)
            New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = string.upper(text),
                TextColor3 = Theme.Accent,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = nextOrder(),
            }, Page)
        end

        function Tab:Label(text)
            New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = text,
                TextColor3 = Theme.Sub,
                TextSize = 12,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = nextOrder(),
            }, Page)
        end

        function Tab:Button(name, desc, cb)
            local f = Row(name, desc)
            local b = New("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 2,
            }, f)
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -58, 0, 0),
                Size = UDim2.new(0, 48, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = "▶",
                TextColor3 = Theme.Accent,
                TextSize = 14,
            }, f)
            b.MouseButton1Click:Connect(function()
                f.BackgroundColor3 = Theme.Accent
                TweenService:Create(f, TweenInfo.new(0.25), {BackgroundColor3 = Theme.Elem}):Play()
                Safe(cb)
            end)
        end

        function Tab:Toggle(name, desc, cb)
            local f = Row(name, desc)
            local obj = {State = false, Callback = cb}
            table.insert(Window.Toggles, obj)

            local Track = New("Frame", {
                Size = UDim2.fromOffset(40, 20),
                Position = UDim2.new(1, -50, 0.5, -10),
                BackgroundColor3 = Theme.Dark,
                BorderSizePixel = 0,
            }, f)
            Round(Track, 10)
            local Knob = New("Frame", {
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.new(0, 2, 0.5, -8),
                BackgroundColor3 = Theme.Sub,
                BorderSizePixel = 0,
            }, Track)
            Round(Knob, 8)

            local function Render()
                local goal = obj.State
                    and {Position = UDim2.new(1, -18, 0.5, -8), BackgroundColor3 = Color3.new(1, 1, 1)}
                    or {Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Theme.Sub}
                TweenService:Create(Knob, TweenInfo.new(0.15), goal):Play()
                TweenService:Create(Track, TweenInfo.new(0.15), {
                    BackgroundColor3 = obj.State and Theme.Accent or Theme.Dark
                }):Play()
            end

            function obj:Set(v, silent)
                obj.State = v
                Render()
                if not silent then Safe(cb, v) end
            end

            New("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 2,
            }, f).MouseButton1Click:Connect(function()
                obj:Set(not obj.State)
            end)

            return obj
        end

        function Tab:Slider(name, min, max, default, cb, decimals)
            decimals = decimals or 0
            local mult = 10 ^ decimals
            local value = default or min

            local f = New("Frame", {
                Size = UDim2.new(1, 0, 0, 50),
                BackgroundColor3 = Theme.Elem,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
            }, Page)
            Round(f)

            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 10, 0, 4),
                Size = UDim2.new(1, -80, 0, 20),
                Font = Enum.Font.GothamMedium,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, f)
            local ValLbl = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -70, 0, 4),
                Size = UDim2.new(0, 60, 0, 20),
                Font = Enum.Font.GothamBold,
                Text = tostring(value),
                TextColor3 = Theme.Accent,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Right,
            }, f)

            local Bar = New("Frame", {
                Position = UDim2.new(0, 10, 0, 33),
                Size = UDim2.new(1, -20, 0, 8),
                BackgroundColor3 = Theme.Dark,
                BorderSizePixel = 0,
            }, f)
            Round(Bar, 4)
            local Fill = New("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
            }, Bar)
            Round(Fill, 4)

            local function Set(v, fire)
                v = math.clamp(v, min, max)
                v = math.floor(v * mult + 0.5) / mult
                value = v
                Fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
                ValLbl.Text = tostring(v)
                if fire then Safe(cb, v) end
            end

            local dragging = false
            local function FromInput(input)
                local rel = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
                Set(min + (max - min) * rel, true)
            end

            local Hit = New("TextButton", {
                Position = UDim2.new(0, 0, 0, 22),
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 2,
            }, f)
            Hit.InputBegan:Connect(function(input)
                if IsPointer(input) then
                    dragging = true
                    Page.ScrollingEnabled = false
                    FromInput(input)
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            dragging = false
                            Page.ScrollingEnabled = true
                        end
                    end)
                end
            end)
            table.insert(Window.Conns, UserInputService.InputChanged:Connect(function(input)
                if dragging and IsMove(input) then FromInput(input) end
            end))

            Set(value, false)
            return {Set = function(_, v) Set(v, true) end}
        end

        function Tab:Dropdown(name, options, cb)
            local obj = {}
            local holder = New("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = nextOrder(),
            }, Page)
            New("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, holder)

            local Head = New("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Theme.Elem,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = 1,
            }, holder)
            Round(Head)
            local Lbl = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 10, 0, 0),
                Size = UDim2.new(1, -40, 1, 0),
                Font = Enum.Font.GothamMedium,
                Text = name .. ": (nenhum)",
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, Head)
            local Arrow = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -30, 0, 0),
                Size = UDim2.new(0, 20, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = "v",
                TextColor3 = Theme.Accent,
                TextSize = 13,
            }, Head)

            local List = New("ScrollingFrame", {
                Size = UDim2.new(1, 0, 0, 120),
                BackgroundColor3 = Theme.Elem,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Visible = false,
                LayoutOrder = 2,
            }, holder)
            Round(List)
            New("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, List)
            New("UIPadding", {
                PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
            }, List)

            function obj:Refresh(list)
                for _, c in ipairs(List:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                for i, opt in ipairs(list) do
                    local b = New("TextButton", {
                        Size = UDim2.new(1, 0, 0, 26),
                        BackgroundColor3 = Theme.Dark,
                        Text = tostring(opt),
                        Font = Enum.Font.Gotham,
                        TextSize = 12,
                        TextColor3 = Theme.Text,
                        LayoutOrder = i,
                        AutoButtonColor = true,
                    }, List)
                    Round(b, 4)
                    b.MouseButton1Click:Connect(function()
                        Lbl.Text = name .. ": " .. tostring(opt)
                        List.Visible = false
                        Arrow.Text = "v"
                        Safe(cb, opt)
                    end)
                end
            end

            Head.MouseButton1Click:Connect(function()
                List.Visible = not List.Visible
                Arrow.Text = List.Visible and "^" or "v"
            end)

            obj:Refresh(options)
            return obj
        end

        function Tab:Keybind(name, desc, default, cb)
            local f = Row(name, desc)
            local key = default
            local listening = false

            local Btn = New("TextButton", {
                Size = UDim2.fromOffset(90, 24),
                Position = UDim2.new(1, -100, 0.5, -12),
                BackgroundColor3 = Theme.Dark,
                Text = key.Name,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = Theme.Accent,
                ZIndex = 2,
            }, f)
            Round(Btn, 5)

            Btn.MouseButton1Click:Connect(function()
                listening = true
                Btn.Text = "..."
            end)

            table.insert(Window.Conns, UserInputService.InputBegan:Connect(function(input, gp)
                if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                    key = input.KeyCode
                    Btn.Text = key.Name
                    listening = false
                    return
                end
                if not gp and not listening and input.KeyCode == key then
                    Safe(cb)
                end
            end))
        end

        Window.Tabs[name] = Tab
        return Tab
    end

    return Window
end

--==================================================================
--  O HUB
--==================================================================
local Window = CreateWindow("SBR Hub  •  V4  •  discord.gg/2DzNtgGP9K")

local MainTab = Window:Tab("Principal")
local SBRTab = Window:Tab("Auto SBR")
local TeleportsTab = Window:Tab("Teleportes")
local HorseTab = Window:Tab("Cavalo")
local StandsTab = Window:Tab("Stand")
local OtherTab = Window:Tab("Outro")
local KeybindTab = Window:Tab("Keybinds")
local CreditsTab = Window:Tab("Créditos")

--// PRINCIPAL
MainTab:Section("Jogador")

MainTab:Toggle("Alternar Velocidade", "Alterna a velocidade personalizada", function(State)
    ScriptSettings["ToggleWalk"] = State
end)

MainTab:Slider("Velocidade", 22, 100, 22, function(Value)
    ScriptSettings["HookedSpeed"] = Value
end)

-- Voo (funciona com WASD e com o joystick do celular)
local FlyLoop
MainTab:Toggle("Jogador Voar", "Movimento = WASD / joystick", function(State)
    if State then
        local function GetMass(Model)
            local Mass = 0
            for _, v in pairs(Model:GetDescendants()) do
                if v:IsA("BasePart") then Mass = Mass + v:GetMass() end
            end
            return Mass
        end

        FlyLoop = RunService.RenderStepped:Connect(function()
            local char = Player.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChild("Humanoid")
            if not (root and hum) then return end

            hum.WalkSpeed = 0
            hum.JumpPower = 0

            local cam = workspace.CurrentCamera
            root.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)

            local mass = GetMass(char)
            local velocity = Vector3.new(0, mass / workspace.Gravity, 0) -- tenta não descer

            local move = cam.CFrame:VectorToObjectSpace(hum.MoveDirection)
            if move.Magnitude > 0 then
                local dir = cam.CFrame.LookVector * (-move.Z) + cam.CFrame.RightVector * move.X
                velocity = velocity + dir * ScriptSettings["FlySpeed"] * mass
            end

            root.Velocity = velocity
        end)
    else
        if FlyLoop then
            FlyLoop:Disconnect()
            FlyLoop = nil
        end
        local hum = Player.Character and Player.Character:FindFirstChild("Humanoid")
        if hum then
            hum.WalkSpeed = 22
            hum.JumpPower = DefaultJump
        end
    end
end)

MainTab:Slider("Velocidade de Voo", 1, 35, 1, function(Value)
    ScriptSettings["FlySpeed"] = Value
end)

local VampLoop
MainTab:Toggle("Anti Queimadura Vampírica", "", function(State)
    if State then
        workspace.Weather.Value = nil
        VampLoop = workspace.Weather:GetPropertyChangedSignal("Value"):Connect(function()
            workspace.Weather.Value = nil
        end)
    else
        if VampLoop then
            VampLoop:Disconnect()
            VampLoop = nil
        end
    end
end)

MainTab:Toggle("Anti-Parada Temporal", "Ignora a parada temporal", function(State)
    if State then
        ScriptSettings["AntiTS"] = workspace.Living.DescendantAdded:Connect(function(a)
            if a.Name == "TimeStopping" then
                local src = workspace.Living:FindFirstChild(tostring(a.Parent))
                if src and src:FindFirstChild("HumanoidRootPart")
                    and Player:DistanceFromCharacter(src.HumanoidRootPart.Position) < 25 then
                    OldPos = PrimaryPart.CFrame
                    task.wait(0.1)
                    PrimaryPart.CFrame = PrimaryPart.CFrame + Vector3.new(1500, 1500, 1500)
                    task.wait(ScriptSettings["AntiTSDelay"])
                    PrimaryPart.CFrame = OldPos
                end
            end
        end)
    else
        if ScriptSettings["AntiTS"] then
            ScriptSettings["AntiTS"]:Disconnect()
            ScriptSettings["AntiTS"] = nil
        end
    end
end)

MainTab:Slider("Atraso Anti-Parada (valor/10)", 8, 20, 8, function(Value)
    ScriptSettings["AntiTSDelay"] = Value / 10
end)

--// AUTO SBR
SBRTab:Section("Configurações automáticas de SBR")

SBRTab:Slider("Atraso do Estágio 1 (s)", 0, 35, 1, function(v) ScriptSettings.sbr["Stage1TPDelay"] = v end)
SBRTab:Slider("Atraso do Estágio 2 (s)", 0, 35, 1, function(v) ScriptSettings.sbr["Stage2TPDelay"] = v end)
SBRTab:Slider("Atraso do Estágio 3 (s)", 0, 35, 1, function(v) ScriptSettings.sbr["Stage3TPDelay"] = v end)
SBRTab:Slider("Atraso do Estágio 4 (s)", 0, 35, 1, function(v) ScriptSettings.sbr["Stage4TPDelay"] = v end)
SBRTab:Slider("Atraso de Término (s)", 0, 35, 1, function(v) ScriptSettings.sbr["LastStageTPDelay"] = v end)
SBRTab:Slider("Atraso para Esconder (s)", 0, 35, 0, function(v) ScriptSettings.sbr["AllStageHideDelay"] = v end)
SBRTab:Slider("Atraso Esconder na Vitória (s)", 0, 35, 3, function(v) ScriptSettings.sbr["WinHideDelay"] = v end)

SBRTab:Section("Auto SBR")

SBRTab:Button("Auto SBR V1 (Jogador)", "Conclui SBR automaticamente", function()
    task.spawn(function()
        local T = ScriptSettings.teleports
        local S = ScriptSettings.sbr
        local function Root()
            return Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        end

        if not (Root() and T["Normal Hide"]) then
            Notify("Teleportes indisponíveis neste mapa")
            return
        end

        local function Barrier(n)
            return workspace.Barriers:FindFirstChild(n)
        end

        Root().CFrame = T["Normal Hide"]

        repeat task.wait() until not (workspace:FindFirstChild("Barrier") and workspace.Barrier:FindFirstChild("StartBarrier"))
        task.wait(S["Stage1TPDelay"])
        Root().CFrame = T["Stage 1 Barrier"]
        task.wait(S["AllStageHideDelay"])
        Root().CFrame = T["Normal Hide"]

        repeat task.wait() until Barrier("1") == nil
        task.wait(S["Stage2TPDelay"])
        Root().CFrame = T["Stage 2 Barrier"]
        task.wait(S["AllStageHideDelay"])
        Root().CFrame = T["Normal Hide"]

        repeat task.wait() until Barrier("2") == nil
        task.wait(S["Stage3TPDelay"])
        Root().CFrame = T["Stage 3 Barrier"]
        task.wait(S["AllStageHideDelay"])
        Root().CFrame = T["Normal Hide"]

        repeat task.wait() until Barrier("3") == nil
        task.wait(S["Stage4TPDelay"])
        Root().CFrame = T["Stage 4 Barrier"]
        task.wait(S["AllStageHideDelay"])
        repeat
            task.wait()
            Root().CFrame = T["Finish Hide"]
        until Barrier("4") == nil

        -- RECONSTRUÍDO (essa parte final estava cortada no arquivo original)
        task.wait(S["LastStageTPDelay"])
        if T["Finish Line Barrier"] then Root().CFrame = T["Finish Line Barrier"] end
        task.wait(S["WinHideDelay"])
        Root().CFrame = T["Normal Hide"]
    end)
end)

--// TELEPORTES
TeleportsTab:Section("Teleportes do mapa")
local hasTP = false
for _, name in ipairs({"Stage 1 Barrier", "Stage 2 Barrier", "Stage 3 Barrier", "Stage 4 Barrier",
    "Normal Hide", "Finish Hide", "Finish Line Barrier"}) do
    if ScriptSettings.teleports[name] then
        hasTP = true
        TeleportsTab:Button(name, "", function()
            PrimaryPart.CFrame = ScriptSettings.teleports[name]
            PrimaryPart.Velocity = Vector3.new(0, 0, 0)
        end)
    end
end
if not hasTP then
    TeleportsTab:Label("Nenhum teleporte encontrado neste mapa (eles só existem em Steel Ball Run).")
end

--// CAVALO
HorseTab:Section("Cavalo")
HorseTab:Button("Teleportar até o cavalo", "TP para o seu cavalo", function()
    local h = workspace:FindFirstChild(Player.Name .. "'s Horse")
    if h and h.PrimaryPart then
        PrimaryPart.CFrame = h.PrimaryPart.CFrame + Vector3.new(0, 3, 0)
    else
        Notify("Cavalo não encontrado")
    end
end)

--// STAND
local AttachLoop
local AttachToggle

StandsTab:Section("Fixação do Stand")

AttachToggle = StandsTab:Toggle("Anexar ao Jogador", "Anexa seu stand ao alvo selecionado", function(State)
    if State then
        local Target = GetTarget()
        if not (Target and Target.PrimaryPart) then
            Notify("Selecione um alvo válido primeiro")
            AttachToggle:Set(false, true)
            return
        end

        OldPos = PrimaryPart.CFrame
        SummonStand(true)

        AttachLoop = RunService.Heartbeat:Connect(function()
            local EnemyChar = GetTarget()
            local StandMorph = Character:FindFirstChild("StandMorph")
            if not (EnemyChar and EnemyChar.PrimaryPart and StandMorph and StandMorph:FindFirstChild("HumanoidRootPart")) then
                return
            end

            local EnemyRoot = EnemyChar.PrimaryPart
            local StandRoot = StandMorph.HumanoidRootPart
            local Prediction = EnemyRoot.Velocity * (ScriptSettings.stands["PredictionStrength"] / 10)

            pcall(function()
                if not ScriptSettings.stands["HideUnder"] then
                    StandRoot.CFrame = EnemyRoot.CFrame - EnemyRoot.CFrame.LookVector * ScriptSettings.stands["StandAttachDistance"]
                    StandRoot.CFrame = CFrame.lookAt(StandRoot.Position, EnemyRoot.Position)
                else
                    PrimaryPart.Velocity = Vector3.new(0, 0, 0)
                    PrimaryPart.CFrame = EnemyRoot.CFrame - Vector3.new(0, 35, 0)
                    StandRoot.StandAttach.AlignPosition.MaxForce = 9e9
                    StandRoot.CFrame = EnemyRoot.CFrame + Prediction
                    StandRoot.CFrame = CFrame.lookAt(StandRoot.Position, EnemyRoot.Position)
                end
            end)

            local Block = EnemyChar:FindFirstChild("Blocking_Capacity")
            if not Block or Block.Value == 0 then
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
            AttachLoop = nil
        end

        SummonStand(false)
        pcall(function() GetRE():FireServer("StopPoison") end)

        if ScriptSettings.teleports["Normal Hide"] then
            PrimaryPart.CFrame = ScriptSettings.teleports["Normal Hide"]
        else
            PrimaryPart.CFrame = OldPos
        end
        PrimaryPart.Velocity = Vector3.new(0, 0, 0)
        if CameraValue then CameraValue.Value = nil end
    end
end)

StandsTab:Toggle("Esconder embaixo do alvo", "Fica 35 studs abaixo enquanto o stand ataca", function(State)
    ScriptSettings.stands["HideUnder"] = State
end):Set(true, true)

StandsTab:Section("Teletransporte e Espectador")

StandsTab:Button("Teletransportar para o Jogador", "TP para o jogador", function()
    local Target = GetTarget()
    if Target and Target.PrimaryPart then
        PrimaryPart.CFrame = Target.PrimaryPart.CFrame
        PrimaryPart.Velocity = Vector3.new(0, 0, 0)
    else
        Notify("Selecione um alvo válido primeiro")
    end
end)

StandsTab:Toggle("Assistir jogador", "Assiste o jogador selecionado", function(State)
    local Target = GetTarget()
    if State then
        if Target and Target:FindFirstChild("Head") then
            CameraValue.Value = Target.Head
        end
    else
        CameraValue.Value = nil
    end
end)

StandsTab:Section("Configurações")

UpdateList()

local PlayerSelection = StandsTab:Dropdown("Selecionar Alvo", ScriptSettings.stands["AllPlayers"], function(Select)
    ScriptSettings.stands["TargetPlayer"] = Select
end)

if game.PlaceId == 2809202155 then
    for _, NPC in pairs(workspace.Living:GetChildren()) do
        if not Players:FindFirstChild(NPC.Name) then
            table.insert(ScriptSettings.stands["AllNPC"], NPC.Name)
        end
    end

    StandsTab:Dropdown("Selecionar NPC", ScriptSettings.stands["AllNPC"], function(Select)
        ScriptSettings.stands["TargetPlayer"] = Select
    end)
end

StandsTab:Toggle("Auto Barrage", "", function(State) ScriptSettings.stands["Barrage"] = State end)
StandsTab:Toggle("Auto Finalizador", "", function(State) ScriptSettings.stands["Finisher"] = State end)
StandsTab:Toggle("Soco Automático", "", function(State) ScriptSettings.stands["Punch"] = State end)
StandsTab:Toggle("Soco Pesado Automático", "", function(State) ScriptSettings.stands["HeavyPunch"] = State end)

StandsTab:Slider("Distância do Stand", 0, 10, 3, function(Value)
    ScriptSettings.stands["StandAttachDistance"] = Value
end)

StandsTab:Slider("Força de Previsão", 0, 6, 4, function(Value)
    ScriptSettings.stands["PredictionStrength"] = Value
end)

table.insert(Window.Conns, Players.PlayerAdded:Connect(function(plr)
    repeat task.wait() until workspace.Living:FindFirstChild(plr.Name)
    UpdateList()
    task.wait(1)
    PlayerSelection:Refresh(ScriptSettings.stands["AllPlayers"])
end))

table.insert(Window.Conns, Players.PlayerRemoving:Connect(function()
    UpdateList()
    task.wait(1)
    PlayerSelection:Refresh(ScriptSettings.stands["AllPlayers"])
end))

--// OUTRO
OtherTab:Section("Outros")

OtherTab:Button("Excluir Barreiras de Estágio", "você não pode usar o Auto SBR com isso", function()
    for i = 1, 4 do
        local b = workspace.Barriers:FindFirstChild(tostring(i))
        if b then b:Destroy() end
    end
end)

OtherTab:Toggle("Infinite Dash", "Dash com tecla LeftAlt (alterar força/atraso abaixo)", function(State)
    if State then
        InfDash = UserInputService.InputBegan:Connect(function(Input, GameProcessed)
            if GameProcessed then return end

            if Input.KeyCode == Enum.KeyCode.LeftAlt and (tick() - InfTick) >= ScriptSettings["InfDelay"] then
                InfTick = tick()
                if not Character then return end
                local Dir, Anim_ = Get_Stroke()
                local Anim = Instance.new("Animation", workspace)
                Anim.Name = "Dash_Xenon"
                Anim.AnimationId = "rbxassetid://" .. Anim_
                local Anim2 = Character.Humanoid:LoadAnimation(Anim)
                Anim2:Play()
                local DashBV = Instance.new("BodyVelocity", Character.HumanoidRootPart)
                DashBV.Name = "DashVelocity"
                DashBV.Velocity = (Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Dir), 0)).LookVector * ScriptSettings["DP"]
                DashBV.MaxForce = Vector3.new(55555, 1000, 55555)
                game:GetService("Debris"):AddItem(DashBV, 0.25)
            end
        end)
    else
        if InfDash then
            InfDash:Disconnect()
            InfDash = nil
        end
    end
end)

OtherTab:Slider("Dash Power", 50, 1000, 50, function(Value)
    ScriptSettings["DP"] = Value
end)

OtherTab:Slider("Atraso do Dash", 0.1, 2, 0.5, function(Value)
    ScriptSettings["InfDelay"] = Value
end, 1)

--// KEYBINDS
KeybindTab:Section("Atalhos")
KeybindTab:Keybind("Alternar UI", "Mostra / esconde o hub", Enum.KeyCode.RightShift, function()
    Window:ToggleUI()
end)
KeybindTab:Label("No celular: use o botão – para minimizar e toque na bolinha SBR para abrir de novo.")

--// CRÉDITOS
CreditsTab:Section("Créditos")
CreditsTab:Label("Proprietário e desenvolvedor: _vez0")
CreditsTab:Label("Fly & Bypasses: enxquity")
CreditsTab:Label("Godmode: crtrz")
CreditsTab:Label("Servidor do Discord: discord.gg/2DzNtgGP9K")

--// Respawn: atualiza as referências do personagem
Player.CharacterAdded:Connect(function(char)
    Character = char
    PrimaryPart = char:WaitForChild("HumanoidRootPart", 15)
    Humanoid = char:WaitForChild("Humanoid", 15)
    CameraValue = Instance.new("ObjectValue", char)
    CameraValue.Name = "FocusCam"

    char.ChildAdded:Connect(function(Child)
        if Child:IsA("BodyPosition") or Child:IsA("BodyVelocity") then
            Child:Destroy()
        end
    end)
end)

Character.ChildAdded:Connect(function(Child)
    if Child:IsA("BodyPosition") or Child:IsA("BodyVelocity") then
        Child:Destroy()
    end
end)

Notify("Hub carregado! Arraste pela barra de cima.")

-- hooks por último: se algum falhar, o hub já está na tela
task.spawn(function()
    local ok, err = pcall(InstallHooks)
    if not ok then warn("[SBR Hub] hooks falharam: " .. tostring(err)) end
end)

end, function(e) return tostring(e) .. "\n" .. tostring(debug.traceback()) end)

if not __ok then
    warn("[SBR Hub] ERRO: " .. tostring(__err))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "SBR Hub - erro",
            Text = string.sub(tostring(__err), 1, 180),
            Duration = 15,
        })
    end)
end
