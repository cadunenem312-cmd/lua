local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")
local RunService = game:GetService("RunService")

local flying = false
local speed = 50
local bv, bg, connection

-- Interface (Mantendo o seu design)
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 220, 0, 200)
Frame.Position = UDim2.new(0, 20, 0.5, -100)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(60, 60, 60)
Stroke.Thickness = 2

local Title = Instance.new("TextLabel", Frame)
Title.Text = "FLY SYSTEM"
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16

local CloseBtn = Instance.new("TextButton", Frame)
CloseBtn.Text = "×"
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -30, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
CloseBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local FlyBtn = Instance.new("TextButton", Frame)
FlyBtn.Text = "ATIVAR VOO"
FlyBtn.Size = UDim2.new(0, 190, 0, 45)
FlyBtn.Position = UDim2.new(0, 15, 0, 55)
FlyBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FlyBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
FlyBtn.Font = Enum.Font.GothamSemibold
Instance.new("UICorner", FlyBtn).CornerRadius = UDim.new(0, 8)

local SpeedInput = Instance.new("TextBox", Frame)
SpeedInput.PlaceholderText = "Velocidade..."
SpeedInput.Text = "50"
SpeedInput.Size = UDim2.new(0, 190, 0, 40)
SpeedInput.Position = UDim2.new(0, 15, 0, 110)
SpeedInput.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.Font = Enum.Font.Gotham
Instance.new("UICorner", SpeedInput).CornerRadius = UDim.new(0, 8)

local Credits = Instance.new("TextLabel", Frame)
Credits.Text = "by Manteiga10005 & Emanuelscania"
Credits.Size = UDim2.new(1, 0, 0, 20)
Credits.Position = UDim2.new(0, 0, 1, -25)
Credits.BackgroundTransparency = 1
Credits.TextColor3 = Color3.fromRGB(100, 100, 100)
Credits.Font = Enum.Font.Gotham
Credits.TextSize = 10

-- Lógica Anti-Tremedeira
SpeedInput.FocusLost:Connect(function() speed = tonumber(SpeedInput.Text) or 50 end)

FlyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    if flying then
        FlyBtn.Text = "VOO ATIVO"
        FlyBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
        FlyBtn.TextColor3 = Color3.new(1,1,1)

        -- 1. Desligar rotação automática para evitar conflito
        Humanoid.AutoRotate = false
        Humanoid.PlatformStand = true

        -- 2. Criar forças com Damping (Amortecimento) alto
        bg = Instance.new("BodyGyro", HumanoidRootPart)
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.P = 12000 
        bg.D = 750 -- Quanto maior, menos treme
        
        bv = Instance.new("BodyVelocity", HumanoidRootPart)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.velocity = Vector3.new(0, 0, 0)

        -- 3. Conectar ao Stepped (Física limpa)
        connection = RunService.Stepped:Connect(function()
            if not flying then return end
            local cam = workspace.CurrentCamera
            
            if Humanoid.MoveDirection.Magnitude > 0 then
                bv.velocity = cam.CFrame.LookVector * speed
            else
                bv.velocity = Vector3.new(0, 0, 0)
            end
            
            bg.cframe = cam.CFrame
        end)
    else
        FlyBtn.Text = "ATIVAR VOO"
        FlyBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        FlyBtn.TextColor3 = Color3.fromRGB(200, 200, 200)

        -- Restaurar estado original
        if connection then connection:Disconnect() end
        Humanoid.AutoRotate = true
        Humanoid.PlatformStand = false
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end)
