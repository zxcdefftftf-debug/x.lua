local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local Vim = game:GetService("VirtualInputManager")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ================= СИСТЕМА СРОКА ДЕЙСТВИЯ =================
-- Время окончания: 11 Июля 2026 года, 22:00 по КЗ (UTC+5)
local ExpirationTimestamp = 1783789200

local function CheckLicenseBypass()
    if os.time() > ExpirationTimestamp then
        return false
    end
    return true
end

if not CheckLicenseBypass() then
    local FailGui = Instance.new("ScreenGui", CoreGui)
    local FailFrame = Instance.new("Frame", FailGui)
    FailFrame.Size = UDim2.new(1, 0, 1, 0)
    FailFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    
    local FailText = Instance.new("TextLabel", FailFrame)
    FailText.Size = UDim2.new(1, 0, 1, 0)
    FailText.Text = "Брат, время действия скрипта истекло!\nСрок вышел 11.07.2026 в 22:00 по КЗ."
    FailText.TextColor3 = Color3.fromRGB(255, 70, 70)
    FailText.Font = Enum.Font.GothamBold
    FailText.TextSize = 20
    error("ZeninInternal: Срок действия лицензии истек.")
    return
end

-- ================= ГЛАВНАЯ ФУНКЦИЯ ЧИТА =================
local function LoadMainScript()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ZeninInternal_Ultimate"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = CoreGui

    for _, gui in pairs(CoreGui:GetChildren()) do
        if (gui.Name == "ZeninInternal_UI" or gui.Name == "ZeninInternal_Ultimate") and gui ~= ScreenGui then
            gui:Destroy()
        end
    end

    local Settings = {
        Aim = { Enabled = false, WallCheck = false, FOV = 100 },
        Visual = { Chams = false, Boxes = false, CurrentColor = Color3.fromRGB(145, 60, 255) },
        Misc = { 
            Speed = 16, Jump = 50, Spinbot = 0, SpinEnabled = false, 
            ThirdPerson = false, InfJump = false, AutoJump = false, 
            TriggerBot = false, BulletTracers = false
        }
    }

    -- FOV Круг
    local FOVCircleUI = Instance.new("Frame", ScreenGui)
    FOVCircleUI.AnchorPoint = Vector2.new(0.5, 0.5)
    FOVCircleUI.Position = UDim2.new(0.5, 0, 0.5, 0)
    FOVCircleUI.Size = UDim2.new(0, Settings.Aim.FOV * 2, 0, Settings.Aim.FOV * 2)
    FOVCircleUI.BackgroundTransparency = 1
    FOVCircleUI.Visible = false

    local FOVStroke = Instance.new("UIStroke", FOVCircleUI)
    FOVStroke.Thickness = 1.5
    FOVStroke.Color = Color3.fromRGB(145, 60, 255)
    Instance.new("UICorner", FOVCircleUI).CornerRadius = UDim.new(1, 0)

    -- КЛАВИАТУРА WASD СЛЕВА
    local WASDFrame = Instance.new("Frame", ScreenGui)
    WASDFrame.Name = "Zenin_WASD_Keypad"
    WASDFrame.Size = UDim2.new(0, 135, 0, 90)
    WASDFrame.Position = UDim2.new(0, 30, 1, -135)
    WASDFrame.BackgroundTransparency = 1

    local function CreateInputButton(name, text, pos, key)
        local btn = Instance.new("TextButton", WASDFrame)
        btn.Name = name
        btn.Size = UDim2.new(0, 40, 0, 40)
        btn.Position = pos
        btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        btn.BackgroundTransparency = 0.3
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 14
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local stroke = Instance.new("UIStroke", btn)
        stroke.Color = Color3.fromRGB(145, 60, 255)
        stroke.Thickness = 1.2

        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                btn.BackgroundColor3 = Color3.fromRGB(145, 60, 255)
                Vim:SendKeyEvent(true, key, false, game)
            end
        end)
        btn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
                Vim:SendKeyEvent(false, key, false, game)
            end
        end)
    end

    CreateInputButton("W_Btn", "W", UDim2.new(0, 47, 0, 0), Enum.KeyCode.W)
    CreateInputButton("A_Btn", "A", UDim2.new(0, 2, 0, 45), Enum.KeyCode.A)
    CreateInputButton("S_Btn", "S", UDim2.new(0, 47, 0, 45), Enum.KeyCode.S)
    CreateInputButton("D_Btn", "D", UDim2.new(0, 92, 0, 45), Enum.KeyCode.D)

    -- КНОПКА ПРЫЖКА СПРАВА
    local JumpBtn = Instance.new("TextButton", ScreenGui)
    JumpBtn.Name = "Zenin_Jump_Button"
    JumpBtn.Size = UDim2.new(0, 65, 0, 65)
    JumpBtn.Position = UDim2.new(1, -95, 1, -125)
    JumpBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    JumpBtn.BackgroundTransparency = 0.3
    JumpBtn.Text = "JUMP"
    JumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    JumpBtn.Font = Enum.Font.GothamBold
    JumpBtn.TextSize = 14
    Instance.new("UICorner", JumpBtn).CornerRadius = UDim.new(1, 0)
    local JumpStroke = Instance.new("UIStroke", JumpBtn)
    JumpStroke.Color = Color3.fromRGB(145, 60, 255)
    JumpStroke.Thickness = 1.5

    JumpBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            JumpBtn.BackgroundColor3 = Color3.fromRGB(145, 60, 255)
            Vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        end
    end)
    JumpBtn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            JumpBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
            Vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end
    end)

    local function MakeDraggable(topbar, object)
        local dragging, dragInput, dragStart, startPos
        topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = object.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        topbar.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
    end

    -- Ватермарка
    local Watermark = Instance.new("TextButton", ScreenGui)
    Watermark.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    Watermark.Position = UDim2.new(0.1, 0, 0.05, 0)
    Watermark.Size = UDim2.new(0, 260, 0, 32)
    Watermark.Font = Enum.Font.Code
    Watermark.Text = "Z | 📱 zeninInternal55 | Открыть Меню"
    Watermark.TextColor3 = Color3.fromRGB(255, 255, 255)
    Watermark.TextSize = 12
    Instance.new("UICorner", Watermark).CornerRadius = UDim.new(0, 6)
    local WStroke = Instance.new("UIStroke", Watermark)
    WStroke.Color = Color3.fromRGB(145, 60, 255)
    WStroke.Thickness = 1.2

    -- Главное меню
    local MainFrame = Instance.new("Frame", ScreenGui)
    MainFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    MainFrame.Position = UDim2.new(0.5, -220, 0.5, -160)
    MainFrame.Size = UDim2.new(0, 440, 0, 320)
    MainFrame.Visible = false
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
    local MStroke = Instance.new("UIStroke", MainFrame)
    MStroke.Color = Color3.fromRGB(45, 45, 55)

    local TopBar = Instance.new("Frame", MainFrame)
    TopBar.Size = UDim2.new(1, 0, 0, 35)
    TopBar.BackgroundTransparency = 1

    local Title = Instance.new("TextLabel", TopBar)
    Title.Size = UDim2.new(1, -10, 1, 0)
    Title.Position = UDim2.new(0, 12, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "ZeninInternal Premium V55 [Лицензия]"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 13
    Title.TextXAlignment = Enum.TextXAlignment.Left

    MakeDraggable(Watermark, Watermark)
    MakeDraggable(TopBar, MainFrame)

    Watermark.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

    local TabContainer = Instance.new("Frame", MainFrame)
    TabContainer.Size = UDim2.new(0, 110, 1, -35)
    TabContainer.Position = UDim2.new(0, 0, 0, 35)
    TabContainer.BackgroundTransparency = 1

    local ContentContainer = Instance.new("Frame", MainFrame)
    ContentContainer.Size = UDim2.new(1, -115, 1, -45)
    ContentContainer.Position = UDim2.new(0, 110, 0, 40)
    ContentContainer.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    Instance.new("UICorner", ContentContainer).CornerRadius = UDim.new(0, 6)

    Instance.new("UIListLayout", TabContainer).Padding = UDim.new(0, 2)

    local function CreateTab(name)
        local TabBtn = Instance.new("TextButton", TabContainer)
        TabBtn.Size = UDim2.new(1, -10, 0, 32)
        TabBtn.Position = UDim2.new(0, 5, 0, 0)
        TabBtn.BackgroundTransparency = 1
        TabBtn.Text = name
        TabBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
        TabBtn.Font = Enum.Font.GothamSemibold
        TabBtn.TextSize = 13
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 4)

        local Page = Instance.new("ScrollingFrame", ContentContainer)
        Page.Size = UDim2.new(1, -10, 1, -10)
        Page.Position = UDim2.new(0, 5, 0, 5)
        Page.BackgroundTransparency = 1
        Page.ScrollBarThickness = 2
        Page.Visible = false
        Instance.new("UIListLayout", Page).Padding = UDim.new(0, 6)

        TabBtn.MouseButton1Click:Connect(function()
            for _, child in pairs(ContentContainer:GetChildren()) do if child:IsA("ScrollingFrame") then child.Visible = false end end
            for _, child in pairs(TabContainer:GetChildren()) do if child:IsA("TextButton") then child.TextColor3 = Color3.fromRGB(150, 150, 160) child.BackgroundTransparency = 1 end end
            Page.Visible = true
            TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            TabBtn.BackgroundColor3 = Color3.fromRGB(145, 60, 255)
            TabBtn.BackgroundTransparency = 0.8
        end)
        return Page
    end

    local function CreateToggle(page, text, callback)
        local ToggleBtn = Instance.new("TextButton", page)
        ToggleBtn.Size = UDim2.new(1, -6, 0, 32)
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
        ToggleBtn.Text = "  " .. text
        ToggleBtn.TextColor3 = Color3.fromRGB(230, 230, 235)
        ToggleBtn.Font = Enum.Font.Gotham
        ToggleBtn.TextSize = 12
        ToggleBtn.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 5)
        
        local Status = Instance.new("Frame", ToggleBtn)
        Status.Size = UDim2.new(0, 22, 0, 12)
        Status.Position = UDim2.new(1, -32, 0.5, -6)
        Status.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
        Instance.new("UICorner", Status).CornerRadius = UDim.new(1, 0)

        local Dot = Instance.new("Frame", Status)
        Dot.Size = UDim2.new(0, 8, 0, 8)
        Dot.Position = UDim2.new(0, 2, 0.5, -4)
        Dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

        local state = false
        ToggleBtn.MouseButton1Click:Connect(function()
            state = not state
            Status.BackgroundColor3 = state and Color3.fromRGB(145, 60, 255) or Color3.fromRGB(55, 55, 65)
            Dot.Position = state and UDim2.new(1, -10, 0.5, -4) or UDim2.new(0, 2, 0.5, -4)
            callback(state)
        end)
    end

    local function CreateSlider(page, text, min, max, callback)
        local Frame = Instance.new("Frame", page)
        Frame.Size = UDim2.new(1, -6, 0, 42)
        Frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
        Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 5)

        local Label = Instance.new("TextLabel", Frame)
        Label.Size = UDim2.new(1, -10, 0.5, 0)
        Label.Position = UDim2.new(0, 10, 0, 2)
        Label.BackgroundTransparency = 1
        Label.Text = text .. ": " .. min
        Label.TextColor3 = Color3.fromRGB(220, 220, 225)
        Label.Font = Enum.Font.Gotham
        Label.TextSize = 11
        Label.TextXAlignment = Enum.TextXAlignment.Left

        local SliderBack = Instance.new("TextButton", Frame)
        SliderBack.Size = UDim2.new(1, -20, 0, 4)
        SliderBack.Position = UDim2.new(0, 10, 0.7, 0)
        SliderBack.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
        SliderBack.Text = ""
        Instance.new("UICorner", SliderBack).CornerRadius = UDim.new(1, 0)

        local SliderFill = Instance.new("Frame", SliderBack)
        SliderFill.Size = UDim2.new(0, 0, 1, 0)
        SliderFill.BackgroundColor3 = Color3.fromRGB(145, 60, 255)
        Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

        local dragging = false
        local function updateSlider(input)
            local pct = math.clamp((input.Position.X - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X, 0, 1)
            SliderFill.Size = UDim2.new(pct, 0, 1, 0)
            local val = math.floor(min + ((max - min) * pct))
            Label.Text = text .. ": " .. val
            callback(val)
        end

        SliderBack.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true updateSlider(input) end end)
        UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
        UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then updateSlider(input) end end)
    end

    local function CreateDropdown(page, text, options, callback)
        local Frame = Instance.new("Frame", page)
        Frame.Size = UDim2.new(1, -6, 0, 32)
        Frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
        Frame.ClipsDescendants = true
        Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 5)

        local Label = Instance.new("TextButton", Frame)
        Label.Size = UDim2.new(1, 0, 0, 32)
        Label.BackgroundTransparency = 1
        Label.Text = "  " .. text .. " [ Выбрать ]"
        Label.TextColor3 = Color3.fromRGB(220, 220, 225)
        Label.Font = Enum.Font.Gotham
        Label.TextSize = 12
        Label.TextXAlignment = Enum.TextXAlignment.Left

        local Container = Instance.new("Frame", Frame)
        Container.Position = UDim2.new(0, 5, 0, 32)
        Container.Size = UDim2.new(1, -10, 0, #options * 26)
        Container.BackgroundTransparency = 1
        Instance.new("UIListLayout", Container).Padding = UDim.new(0, 2)

        for _, opt in pairs(options) do
            local OBtn = Instance.new("TextButton", Container)
            OBtn.Size = UDim2.new(1, 0, 0, 24)
            OBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            OBtn.Text = opt
            OBtn.TextColor3 = Color3.fromRGB(200, 200, 205)
            OBtn.Font = Enum.Font.Gotham
            OBtn.TextSize = 11
            Instance.new("UICorner", OBtn).CornerRadius = UDim.new(0, 4)

            OBtn.MouseButton1Click:Connect(function()
                Label.Text = "  " .. text .. ": " .. opt
                Frame.Size = UDim2.new(1, -6, 0, 32)
                callback(opt)
            end)
        end

        local open = false
        Label.MouseButton1Click:Connect(function() open = not open Frame.Size = open and UDim2.new(1, -6, 0, 36 + (#options * 26)) or UDim2.new(1, -6, 0, 32) end)
    end

    local AimTab = CreateTab("Aim")
    local VisualTab = CreateTab("Visuals")
    local MiscTab = CreateTab("Misc")

    TabContainer:GetChildren()[2].TextColor3 = Color3.fromRGB(255, 255, 255)
    ContentContainer:GetChildren()[2].Visible = true

    CreateToggle(AimTab, "Aimbot Enabled", function(state) Settings.Aim.Enabled = state FOVCircleUI.Visible = state end)
    CreateToggle(AimTab, "Wall Check (Raycast)", function(state) Settings.Aim.WallCheck = state end)
    CreateSlider(AimTab, "FOV Limits", 1, 400, function(val) Settings.Aim.FOV = val FOVCircleUI.Size = UDim2.new(0, val * 2, 0, val * 2) end)

    CreateToggle(VisualTab, "Chams Render", function(state) Settings.Visual.Chams = state end)
    CreateToggle(VisualTab, "ESP Box (Fixed)", function(state) Settings.Visual.Boxes = state end)
    CreateDropdown(VisualTab, "Visuals Color", {"Purple", "Green", "Blue", "Red", "Yellow", "White"}, function(colorStr)
        local clrMap = {Purple = Color3.fromRGB(145,60,255), Green = Color3.fromRGB(0,255,0), Blue = Color3.fromRGB(0,100,255), Red = Color3.fromRGB(255,0,0), Yellow = Color3.fromRGB(255,255,0), White = Color3.fromRGB(255,255,255)}
        Settings.Visual.CurrentColor = clrMap[colorStr] or Color3.fromRGB(145,60,255)
    end)

    CreateSlider(MiscTab, "Walk Speed", 16, 500, function(val) Settings.Misc.Speed = val end)
    CreateSlider(MiscTab, "Jump Power", 50, 500, function(val) Settings.Misc.Jump = val end)
    CreateToggle(MiscTab, "Infinite Jump", function(state) Settings.Misc.InfJump = state end)
    CreateToggle(MiscTab, "Auto Jump", function(state) Settings.Misc.AutoJump = state end)
    CreateToggle(MiscTab, "Trigger Bot", function(state) Settings.Misc.TriggerBot = state end)
    CreateToggle(MiscTab, "Bullet Tracers", function(state) Settings.Misc.BulletTracers = state end)
    CreateToggle(MiscTab, "Spinbot", function(state) Settings.Misc.SpinEnabled = state end)
    CreateSlider(MiscTab, "Spinbot Speed", 1, 500, function(val) Settings.Misc.Spinbot = val end)
    CreateToggle(MiscTab, "Third Person", function(state) Settings.Misc.ThirdPerson = state end)

    -- Валлчек
    local function IsPlayerVisible(targetChar)
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") or not targetChar:FindFirstChild("Head") then return false end
        local origin = Camera.CFrame.Position
        local dest = targetChar.Head.Position
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
        local result = Workspace:Raycast(origin, (dest - origin), raycastParams)
        return not result or result.Instance:IsDescendantOf(targetChar)
    end

    -- Аимбот
    local function GetClosestPlayer360()
        local closestPlayer = nil
        local shortestDistance = math.huge
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 and v.Character:FindFirstChild("Head") then
                local pos, onScreen = Camera:WorldToViewportPoint(v.Character.Head.Position)
                if onScreen then
                    local currentFovDistance = (Vector2.new(pos.X, pos.Y) - (Camera.ViewportSize / 2)).Magnitude
                    if currentFovDistance <= Settings.Aim.FOV and currentFovDistance < shortestDistance then
                        if not Settings.Aim.WallCheck or IsPlayerVisible(v.Character) then
                            closestPlayer = v
                            shortestDistance = currentFovDistance
                        end
                    end
                end
            end
        end
        return closestPlayer
    end

    -- Триггербот
    local lastShot = 0
    local function RunTriggerBotEngine()
        if not Settings.Misc.TriggerBot or os.clock() - lastShot < 0.12 then return end
        local ray = Camera:ViewportPointToRay(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
        local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
        if result and result.Instance and result.Instance.Parent then
            local model = result.Instance.Parent
            if model:IsA("Accessory") then model = model.Parent end
            local hum = model:FindFirstChildOfClass("Humanoid")
            local p = Players:GetPlayerFromCharacter(model)
            if hum and hum.Health > 0 and p and p ~= LocalPlayer then
                lastShot = os.clock()
                Vim:SendKeyEvent(true, Enum.KeyCode.ButtonR2, false, game)
                task.wait(0.02)
                Vim:SendKeyEvent(false, Enum.KeyCode.ButtonR2, false, game)
            end
        end
    end

    -- ================= ИСПРАВЛЕННЫЙ ESP BOX =================
    local function UpdateESPEngine()
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local char = p.Character
                local box = ScreenGui:FindFirstChild("Box_" .. p.Name)
                local hum = char:FindFirstChildOfClass("Humanoid")
                local head = char:FindFirstChild("Head")
                local hrp = char:FindFirstChild("HumanoidRootPart")

                if not Settings.Visual.Boxes or not hum or hum.Health <= 0 or not head or not hrp then
                    if box then box:Destroy() end
                    continue
                end

                -- Считаем координаты от головы (чуть выше макушки) до ног (чуть ниже хуманоид рут парта)
                local headPos, onScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

                if onScreen then
                    local height = math.abs(headPos.Y - legPos.Y)
                    local width = height / 1.8 -- Оптимальная ширина коробки

                    if not box then
                        box = Instance.new("Frame", ScreenGui)
                        box.Name = "Box_" .. p.Name
                        box.BackgroundTransparency = 1
                        local stroke = Instance.new("UIStroke", box)
                        stroke.Thickness = 1.5
                        stroke.Color = Settings.Visual.CurrentColor
                    end
                    box.Size = UDim2.new(0, width, 0, height)
                    -- Центрируем коробку относительно головы по горизонтали
                    box.Position = UDim2.new(0, headPos.X - width / 2, 0, headPos.Y)
                    box.Visible = true
                    box.UIStroke.Color = Settings.Visual.CurrentColor
                else
                    if box then box.Visible = false end
                end
            end
        end
    end

    -- Чамсы
    local function UpdateChamsEngine()
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local char = p.Character
                local hl = char:FindFirstChild("Z_ChamsObject")
                if not Settings.Visual.Chams or not char:FindFirstChildOfClass("Humanoid") or char.Humanoid.Health <= 0 then
                    if hl then hl:Destroy() end
                    continue
                end
                if not hl then hl = Instance.new("Highlight", char) hl.Name = "Z_ChamsObject" end
                hl.FillColor = Settings.Visual.CurrentColor
                hl.FillTransparency = 0.4
                hl.OutlineTransparency = 1
            end
        end
    end

    -- Бесконечный прыжок
    UserInputService.JumpRequest:Connect(function()
        if Settings.Misc.InfJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)

    -- Трассеры
    UserInputService.InputBegan:Connect(function(input, proc)
        if not proc and Settings.Misc.BulletTracers and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local ray = Camera:ScreenPointToRay(input.Position.X, input.Position.Y)
            local res = Workspace:Raycast(ray.Origin, ray.Direction * 1000)
            if res and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local att0 = Instance.new("Attachment", Workspace.Terrain) att0.Position = LocalPlayer.Character.HumanoidRootPart.Position
                local att1 = Instance.new("Attachment", Workspace.Terrain) att1.Position = res.Position
                local beam = Instance.new("Beam", Workspace.Terrain) beam.Attachment0 = att0 beam.Attachment1 = att1
                beam.Color = ColorSequence.new(Settings.Visual.CurrentColor) beam.Width0 = 0.08 beam.Width1 = 0.08
                task.spawn(function() task.wait(0.8) beam:Destroy() att0:Destroy() att1:Destroy() end)
            end
        end
    end)

    local isAimTargetLocked = false

    RunService.RenderStepped:Connect(function()
        FOVCircleUI.Position = UDim2.new(0.5, 0, 0.5, 0)

        if Settings.Aim.Enabled then
            local target = GetClosestPlayer360()
            if target and target.Character and target.Character:FindFirstChild("Head") then
                isAimTargetLocked = true
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
            else isAimTargetLocked = false end
        else isAimTargetLocked = false end

        if Settings.Misc.ThirdPerson and not isAimTargetLocked then
            Camera.CFrame = Camera.CFrame * CFrame.new(0, 2, 12)
        end

        if Settings.Misc.SpinEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Settings.Misc.Spinbot), 0)
        end

        RunTriggerBotEngine()
    end)

    task.spawn(function()
        while task.wait(0.04) do
            pcall(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    if Settings.Misc.Speed ~= 16 then hum.WalkSpeed = Settings.Misc.Speed end
                    if Settings.Misc.Jump ~= 50 then hum.UseJumpPower = true hum.JumpPower = Settings.Misc.Jump end
                    if Settings.Misc.AutoJump and hum.FloorMaterial ~= Enum.Material.Air then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end
                UpdateChamsEngine()
                UpdateESPEngine()
            end)
        end
    end)

    Players.PlayerRemoving:Connect(function(p)
        local b = ScreenGui:FindFirstChild("Box_" .. p.Name)
        if b then b:Destroy() end
    end)

    print("ZeninInternal V55 загружен.")
end

-- ================= ИНТЕРФЕЙС ВВОДА КЛЮЧА =================
local KeyGui = Instance.new("ScreenGui", CoreGui)
KeyGui.Name = "Zenin_KeySystem"

local KeyFrame = Instance.new("Frame", KeyGui)
KeyFrame.Size = UDim2.new(0, 300, 0, 150)
KeyFrame.Position = UDim2.new(0.5, -150, 0.5, -75)
KeyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Instance.new("UICorner", KeyFrame).CornerRadius = UDim.new(0, 8)
local KStroke = Instance.new("UIStroke", KeyFrame)
KStroke.Color = Color3.fromRGB(145, 60, 255)
KStroke.Thickness = 1.5

local KeyTitle = Instance.new("TextLabel", KeyFrame)
KeyTitle.Size = UDim2.new(1, 0, 0, 30)
KeyTitle.Position = UDim2.new(0, 0, 0, 5)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "Введите ключ доступа:"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.TextSize = 14

local KeyInput = Instance.new("TextBox", KeyFrame)
KeyInput.Size = UDim2.new(0, 260, 0, 35)
KeyInput.Position = UDim2.new(0, 20, 0, 45)
KeyInput.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.PlaceholderText = "Ключ сюда..."
KeyInput.Font = Enum.Font.Gotham
KeyInput.TextSize = 14
Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 5)

local EnterBtn = Instance.new("TextButton", KeyFrame)
EnterBtn.Size = UDim2.new(0, 260, 0, 35)
EnterBtn.Position = UDim2.new(0, 20, 0, 95)
EnterBtn.BackgroundColor3 = Color3.fromRGB(145, 60, 255)
EnterBtn.Text = "Войти"
EnterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EnterBtn.Font = Enum.Font.GothamBold
EnterBtn.TextSize = 14
Instance.new("UICorner", EnterBtn).CornerRadius = UDim.new(0, 5)

EnterBtn.MouseButton1Click:Connect(function()
    if KeyInput.Text == "ZeninFree" then
        KeyGui:Destroy()
        LoadMainScript()
    else
        KeyInput.Text = "НЕВЕРНЫЙ КЛЮЧ!"
        task.wait(1)
        KeyInput.Text = ""
    end
end)
