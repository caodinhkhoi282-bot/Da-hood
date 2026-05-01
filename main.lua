--// PTD HUB V6 - BY PTD (FINAL)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")

-- SETTINGS
local FOV = 120
local Smoothness = 0.15

-- GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "PTD_HUB"

-- TOGGLE BUTTON (TOP)
local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0,120,0,30)
ToggleBtn.Position = UDim2.new(0.5,-60,0,0)
ToggleBtn.Text = "PTD HUB ↓"
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0,0,0)
ToggleBtn.TextColor3 = Color3.fromRGB(0,170,255)

-- MAIN FRAME
local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0,260,0,200)
Frame.Position = UDim2.new(0.5,-130,0,35)
Frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
Frame.Visible = false
Frame.Active = true
Frame.Draggable = true

local UIStroke = Instance.new("UIStroke", Frame)
UIStroke.Color = Color3.fromRGB(0,170,255)

-- TITLE
local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1,0,0,30)
Title.Text = "PTD HUB"
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(0,170,255)

-- TABS
local SpeedTab = Instance.new("TextButton", Frame)
SpeedTab.Size = UDim2.new(0.5,0,0,30)
SpeedTab.Position = UDim2.new(0,0,0,30)
SpeedTab.Text = "Speed"
SpeedTab.BackgroundColor3 = Color3.fromRGB(20,20,20)
SpeedTab.TextColor3 = Color3.fromRGB(0,170,255)

local AimTab = Instance.new("TextButton", Frame)
AimTab.Size = UDim2.new(0.5,0,0,30)
AimTab.Position = UDim2.new(0.5,0,0,30)
AimTab.Text = "Aim"
AimTab.BackgroundColor3 = Color3.fromRGB(20,20,20)
AimTab.TextColor3 = Color3.fromRGB(0,170,255)

-- PAGES
local SpeedPage = Instance.new("Frame", Frame)
SpeedPage.Size = UDim2.new(1,0,1,-60)
SpeedPage.Position = UDim2.new(0,0,0,60)
SpeedPage.BackgroundTransparency = 1

local AimPage = Instance.new("Frame", Frame)
AimPage.Size = UDim2.new(1,0,1,-60)
AimPage.Position = UDim2.new(0,0,0,60)
AimPage.BackgroundTransparency = 1
AimPage.Visible = false

-- TOGGLE GUI
ToggleBtn.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
    ToggleBtn.Text = Frame.Visible and "PTD HUB ↑" or "PTD HUB ↓"
end)

-- TAB SWITCH
SpeedTab.MouseButton1Click:Connect(function()
    SpeedPage.Visible = true
    AimPage.Visible = false
end)

AimTab.MouseButton1Click:Connect(function()
    SpeedPage.Visible = false
    AimPage.Visible = true
end)

-- SPEED SYSTEM (FIX RESET)
local speedOn = false
local speedValue = 50

local SpeedBtn = Instance.new("TextButton", SpeedPage)
SpeedBtn.Size = UDim2.new(1,-10,0,30)
SpeedBtn.Position = UDim2.new(0,5,0,10)
SpeedBtn.Text = "Speed: OFF"
SpeedBtn.BackgroundColor3 = Color3.fromRGB(20,20,20)
SpeedBtn.TextColor3 = Color3.fromRGB(0,170,255)

local SpeedBox = Instance.new("TextBox", SpeedPage)
SpeedBox.Size = UDim2.new(1,-10,0,30)
SpeedBox.Position = UDim2.new(0,5,0,50)
SpeedBox.PlaceholderText = "Set Speed (max 200)"
SpeedBox.BackgroundColor3 = Color3.fromRGB(20,20,20)
SpeedBox.TextColor3 = Color3.fromRGB(0,170,255)

-- APPLY SPEED LIÊN TỤC
RunService.RenderStepped:Connect(function()
    if speedOn and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = speedValue
    end
end)

SpeedBtn.MouseButton1Click:Connect(function()
    speedOn = not speedOn
    SpeedBtn.Text = "Speed: "..(speedOn and "ON" or "OFF")
end)

SpeedBox.FocusLost:Connect(function()
    local num = tonumber(SpeedBox.Text)
    if num then
        speedValue = math.clamp(num, 16, 200)
        SpeedBox.Text = tostring(speedValue)
    else
        SpeedBox.Text = ""
    end
end)

-- AIM SYSTEM
local aimOn = false

local AimBtn = Instance.new("TextButton", AimPage)
AimBtn.Size = UDim2.new(1,-10,0,30)
AimBtn.Position = UDim2.new(0,5,0,10)
AimBtn.Text = "Aim: OFF"
AimBtn.BackgroundColor3 = Color3.fromRGB(20,20,20)
AimBtn.TextColor3 = Color3.fromRGB(0,170,255)

-- FOV CIRCLE
local Circle = Drawing.new("Circle")
Circle.Color = Color3.fromRGB(0,170,255)
Circle.Thickness = 1
Circle.Radius = FOV
Circle.Filled = false
Circle.Visible = false -- FIX

RunService.RenderStepped:Connect(function()
    Circle.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
end)

AimBtn.MouseButton1Click:Connect(function()
    aimOn = not aimOn
    AimBtn.Text = "Aim: "..(aimOn and "ON" or "OFF")
    Circle.Visible = aimOn -- FIX
end)

-- AIM LOGIC
RunService.RenderStepped:Connect(function()
    if aimOn then
        local target = nil
        local shortest = math.huge

        for _,v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
                local pos, visible = workspace.CurrentCamera:WorldToViewportPoint(v.Character.Head.Position)
                if visible then
                    local dist = (Vector2.new(pos.X,pos.Y) - Vector2.new(Mouse.X,Mouse.Y)).Magnitude
                    if dist < shortest and dist < FOV then
                        shortest = dist
                        target = v
                    end
                end
            end
        end

        if target and target.Character then
            local cam = workspace.CurrentCamera
            cam.CFrame = cam.CFrame:Lerp(
                CFrame.new(cam.CFrame.Position, target.Character.Head.Position),
                Smoothness
            )
        end
    end
end)
