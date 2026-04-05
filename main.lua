local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

local running = false
local shopOpened = false
local shopPos = CFrame.new(-71, 15, 74) 
local safeZone = CFrame.new(-70, 700, 56) 
local targets = {["Shotgun"]=true, ["Money"]=true, ["Medkit"]=true, ["GPS"]=true, ["Cash"]=true, ["Bat"]=true, ["Hammer"]=true, ["Crowbar"]=true, ["Food"]=true}

local REL_SELL_TAB = {x = 0.4687, y = 0.4762}
local REL_SELL_ITEM = {x = 0.3515, y = 0.2500}

-- [ФУНКЦИЯ НАЖАТИЯ НА КНОПКУ РЕСПАВНА]
local function checkAndRespawn()
    pcall(function()
        local gui = player.PlayerGui
        for _, v in pairs(gui:GetDescendants()) do
            -- Ищем кнопку респавна по тексту
            if v:IsA("TextButton") and v.Visible and (v.Text:lower():find("respawn") or v.Name:lower():find("respawn")) then
                local x = v.AbsolutePosition.X + (v.AbsoluteSize.X / 2)
                local y = v.AbsolutePosition.Y + (v.AbsoluteSize.Y / 2)
                VIM:SendMouseButtonEvent(x, y + 36, 0, true, game, 1)
                task.wait(0.05)
                VIM:SendMouseButtonEvent(x, y + 36, 0, false, game, 1)
                print("Нажата кнопка Respawn")
            end
        end
    end)
end

local function forceFixCamera()
    pcall(function()
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
    end)
end

local function setAnchor(state)
    pcall(function()
        local root = player.Character.HumanoidRootPart
        root.Anchored = state
        if state then 
            root.Velocity = Vector3.new(0,0,0) 
            root.RotVelocity = Vector3.new(0,0,0)
        end
    end)
end

local function adaptiveClick(relX, relY)
    local sz = camera.ViewportSize
    local x, y = sz.X * relX, sz.Y * relY
    VIM:SendMouseButtonEvent(x, y + 36, 0, true, game, 1)
    task.wait(0.02)
    VIM:SendMouseButtonEvent(x, y + 36, 0, false, game, 1)
end

local function openShopOnce()
    if not shopOpened and running then
        local char = player.Character or player.CharacterAdded:Wait()
        local root = char:WaitForChild("HumanoidRootPart", 5)
        if root then
            setAnchor(false)
            root.CFrame = shopPos
            task.wait(0.6)
            setAnchor(true)
            VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
            task.wait(0.3)
            forceFixCamera()
            task.wait(0.5)
            shopOpened = true
            root.CFrame = safeZone
            task.wait(0.3)
        end
    end
end

local function autoSell()
    adaptiveClick(REL_SELL_TAB.x, REL_SELL_TAB.y)
    task.wait(0.3)
    for i = 1, 12 do
        adaptiveClick(REL_SELL_ITEM.x, REL_SELL_ITEM.y)
        task.wait(0.05)
    end
end

local function startLooting()
    while running do
        pcall(function()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            
            -- Если мертв - жмем респавн
            if not hum or hum.Health <= 0 then
                checkAndRespawn()
                task.wait(1)
                return
            end

            if not shopOpened then openShopOnce() end
            forceFixCamera()
            
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end

            local targetPart, targetPrompt
            for _, v in pairs(workspace:GetDescendants()) do
                if targets[v.Name] and v:IsA("BasePart") then
                    if (v.Position - shopPos.Position).Magnitude > 25 then
                        local p = v:FindFirstChildWhichIsA("ProximityPrompt") or v.Parent:FindFirstChildWhichIsA("ProximityPrompt")
                        if p then targetPart, targetPrompt = v, p break end
                    end
                end
            end

            if targetPart then
                setAnchor(false)
                root.CFrame = targetPart.CFrame
                task.wait(0.12)
                setAnchor(true)
                
                targetPrompt.RequiresLineOfSight = false
                if fireproximityprompt then fireproximityprompt(targetPrompt)
                else 
                    targetPrompt:InputHoldBegin() 
                    task.wait(targetPrompt.HoldDuration + 0.05) 
                    targetPrompt:InputHoldEnd() 
                end
                
                task.wait(0.3)
                root.CFrame = safeZone
                task.wait(0.2)
                autoSell()
            else
                root.CFrame = safeZone
                task.wait(1)
            end
        end)
        task.wait(0.1)
    end
    setAnchor(false)
end

-- [GUI]
local sg = Instance.new("ScreenGui", player.PlayerGui)
sg.Name = "GEF_ULTRA_AUTO"
sg.ResetOnSpawn = false

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 180, 0, 180)
main.Position = UDim2.new(0.5, -90, 0.5, -90)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 15)

local function makeDrag(gui)
    local dragging, dragStart, startPos
    gui.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true dragStart = input.Position startPos = gui.Position end end)
    gui.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    UIS.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then local delta = input.Position - dragStart gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)
end
makeDrag(main)

local openBtn = Instance.new("TextButton", sg)
openBtn.Size = UDim2.new(0, 50, 0, 50)
openBtn.Position = UDim2.new(0, 20, 0, 20)
openBtn.Text = "G"
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 24
openBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)
local bGrad = Instance.new("UIGradient", openBtn)
makeDrag(openBtn)

task.spawn(function()
    while true do
        for i = 0, 1, 0.01 do
            bGrad.Color = ColorSequence.new(Color3.fromHSV(i, 0.7, 1), Color3.fromHSV((i + 0.15) % 1, 0.7, 1))
            task.wait(0.04)
        end
    end
end)

local function btn(txt, y, color, func)
    local b = Instance.new("TextButton", main)
    b.Size = UDim2.new(0.85, 0, 0, 35)
    b.Position = UDim2.new(0.075, 0, 0, y)
    b.Text = txt
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.MouseButton1Click:Connect(func)
end

btn("LOOT (R)", 20, Color3.fromRGB(34, 139, 34), function() running = not running if running then task.spawn(startLooting) end end)
btn("STOP (T)", 65, Color3.fromRGB(178, 34, 34), function() running = false setAnchor(false) end)
btn("FPS BOOST (Y)", 110, Color3.fromRGB(70, 130, 180), function() settings().Rendering.QualityLevel = 1 end)

UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightControl then main.Visible = not main.Visible end
    if input.KeyCode == Enum.KeyCode.R then running = not running if running then task.spawn(startLooting) end end
    if input.KeyCode == Enum.KeyCode.T then running = false setAnchor(false) pcall(function() player.Character.HumanoidRootPart.CFrame = basePos end) end
end)

openBtn.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

-- Перезапуск при респавне
player.CharacterAdded:Connect(function()
    shopOpened = false
    task.wait(3)
    if running then print("Персонаж готов, продолжаем...") end
end)

RunService.Heartbeat:Connect(function() 
    pcall(function() 
        player.Character.HumanoidRootPart.RotVelocity = Vector3.new(0,0,0) 
        if shopOpened and running then forceFixCamera() end
    end) 
end)
