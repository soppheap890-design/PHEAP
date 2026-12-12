local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Purple = Color3.fromRGB(170, 0, 255)
local Dark = Color3.fromRGB(10, 5, 25)
local White = Color3.fromRGB(255,255,255)

local Screen = Instance.new("ScreenGui")
Screen.Name = "PHEAP_MOD"
Screen.ResetOnSpawn = false
Screen.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 540, 0, 410)
Main.Position = UDim2.new(0.5,-270,0.5,-205)
Main.BackgroundColor3 = Dark
Main.BorderSizePixel = 0
Main.Parent = Screen

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0,18)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Purple
Stroke.Thickness = 2
Stroke.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1,0,0,75)
Header.BackgroundColor3 = Color3.fromRGB(20,8,40)
Header.BorderSizePixel = 0
Header.Parent = Main

local HC = Instance.new("UICorner")
HC.CornerRadius = UDim.new(0,18)
HC.Parent = Header

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(0,65,0,55)
Logo.Position = UDim2.new(0,12,0,10)
Logo.BackgroundColor3 = Purple
Logo.Text = "♛"
Logo.TextSize = 38
Logo.TextColor3 = White
Logo.Font = Enum.Font.GothamBold
Logo.Parent = Header

local LC = Instance.new("UICorner")
LC.CornerRadius = UDim.new(1,0)
LC.Parent = Logo

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0,300,0,42)
Title.Position = UDim2.new(0,90,0,8)
Title.BackgroundTransparency = 1
Title.Text = "PHEAP MOD"
Title.TextColor3 = White
Title.TextSize = 29
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.new(0,300,0,20)
Sub.Position = UDim2.new(0,92,0,45)
Sub.BackgroundTransparency = 1
Sub.Text = "PREMIUM ROBLOX SCRIPT"
Sub.TextColor3 = Purple
Sub.TextSize = 12
Sub.Font = Enum.Font.GothamBold
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Parent = Header

-- CLOSE
local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0,38,0,38)
Close.Position = UDim2.new(1,-48,0,15)
Close.BackgroundColor3 = Purple
Close.Text = "X"
Close.TextColor3 = White
Close.TextSize = 20
Close.Font = Enum.Font.GothamBold
Close.Parent = Header

Instance.new("UICorner",Close).CornerRadius = UDim.new(0,10)

Close.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

-- MINIMIZE
local Mini = Instance.new("TextButton")
Mini.Size = UDim2.new(0,38,0,38)
Mini.Position = UDim2.new(1,-95,0,15)
Mini.BackgroundColor3 = Color3.fromRGB(40,20,60)
Mini.Text = "-"
Mini.TextColor3 = White
Mini.TextSize = 25
Mini.Parent = Header

Instance.new("UICorner",Mini).CornerRadius = UDim.new(0,10)

local minimized = false

Mini.MouseButton1Click:Connect(function()
    minimized = not minimized
    Main.Size = minimized
        and UDim2.new(0,540,0,75)
        or UDim2.new(0,540,0,410)
end)

-- DRAG WINDOW
local dragging = false
local dragStart
local startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- CONTENT
local Content = Instance.new("ScrollingFrame")
Content.Position = UDim2.new(0,12,0,88)
Content.Size = UDim2.new(1,-24,1,-130)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Purple
Content.CanvasSize = UDim2.new(0,0,0,430)
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0,7)
Layout.Parent = Content

local function CreateSwitch(title,description,callback)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1,-5,0,53)
    Row.BackgroundColor3 = Color3.fromRGB(25,13,43)
    Row.BorderSizePixel = 0
    Row.Parent = Content

    Instance.new("UICorner",Row).CornerRadius =
        UDim.new(0,10)

    local Name = Instance.new("TextLabel")
    Name.Size = UDim2.new(0.65,0,0,25)
    Name.Position = UDim2.new(0,13,0,4)
    Name.BackgroundTransparency = 1
    Name.Text = title
    Name.TextColor3 = White
    Name.Font = Enum.Font.GothamBold
    Name.TextSize = 16
    Name.TextXAlignment = Enum.TextXAlignment.Left
    Name.Parent = Row

    local Desc = Instance.new("TextLabel")
    Desc.Size = UDim2.new(0.7,0,0,18)
    Desc.Position = UDim2.new(0,13,0,29)
    Desc.BackgroundTransparency = 1
    Desc.Text = description
    Desc.TextColor3 = Color3.fromRGB(170,160,185)
    Desc.TextSize = 11
    Desc.TextXAlignment = Enum.TextXAlignment.Left
    Desc.Parent = Row

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0,52,0,27)
    Button.Position = UDim2.new(1,-65,0.5,-13)
    Button.BackgroundColor3 = Color3.fromRGB(65,55,75)
    Button.Text = ""
    Button.Parent = Row

    Instance.new("UICorner",Button).CornerRadius =
        UDim.new(1,0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0,21,0,21)
    Circle.Position = UDim2.new(0,3,0.5,-10)
    Circle.BackgroundColor3 = White
    Circle.Parent = Button

    Instance.new("UICorner",Circle).CornerRadius =
        UDim.new(1,0)

    local enabled = false

    Button.MouseButton1Click:Connect(function()
        enabled = not enabled

        Button.BackgroundColor3 = enabled
            and Purple
            or Color3.fromRGB(65,55,75)

        Circle.Position = enabled
            and UDim2.new(1,-24,0.5,-10)
            or UDim2.new(0,3,0.5,-10)

        callback(enabled)
    end)

    return Row
end

-- FEATURES
CreateSwitch("Aimbot","Aim UI preview only",function(v)
    print("Aimbot UI:",v)
end)

CreateSwitch("AimFire","AimFire UI preview only",function(v)
    print("AimFire UI:",v)
end)

-- FOV
local FovRow = Instance.new("Frame")
FovRow.Size = UDim2.new(1,-5,0,65)
FovRow.BackgroundColor3 = Color3.fromRGB(25,13,43)
FovRow.Parent = Content

Instance.new("UICorner",FovRow).CornerRadius =
    UDim.new(0,10)

local FovText = Instance.new("TextLabel")
FovText.Size = UDim2.new(0.3,0,0,25)
FovText.Position = UDim2.new(0,13,0,5)
FovText.BackgroundTransparency = 1
FovText.Text = "FOV: 90°"
FovText.TextColor3 = White
FovText.TextSize = 16
FovText.Font = Enum.Font.GothamBold
FovText.Parent = FovRow

local Slider = Instance.new("TextButton")
Slider.Size = UDim2.new(0.85,0,0,8)
Slider.Position = UDim2.new(0.08,0,0,43)
Slider.BackgroundColor3 = Color3.fromRGB(65,50,85)
Slider.Text = ""
Slider.Parent = FovRow

Instance.new("UICorner",Slider).CornerRadius =
    UDim.new(1,0)

local Fill = Instance.new("Frame")
Fill.Size = UDim2.new(0.25,0,1,0)
Fill.BackgroundColor3 = Purple
Fill.Parent = Slider

Instance.new("UICorner",Fill).CornerRadius =
    UDim.new(1,0)

local function UpdateFov(input)
    local percent = math.clamp(
        (input.Position.X-Slider.AbsolutePosition.X)
        / Slider.AbsoluteSize.X,0,1
    )

    local value = math.floor(percent*360)

    Fill.Size = UDim2.new(percent,0,1,0)
    FovText.Text = "FOV: "..value.."°"
end

Slider.MouseButton1Down:Connect(function()
    local mouse = Players.LocalPlayer:GetMouse()
    local percent = math.clamp(
        (mouse.X-Slider.AbsolutePosition.X)
        / Slider.AbsoluteSize.X,0,1
    )

    local value = math.floor(percent*360)
    Fill.Size = UDim2.new(percent,0,1,0)
    FovText.Text = "FOV: "..value.."°"
end)

CreateSwitch("ESP Line","Visual settings preview",function(v)
    print("ESP Line:",v)
end)

CreateSwitch("ESP Box","Visual settings preview",function(v)
    print("ESP Box:",v)
end)

CreateSwitch("ESP Name","Visual settings preview",function(v)
    print("ESP Name:",v)
end)

-- FPS BOOSTER
local oldEffects = {}

CreateSwitch("FPS Booster","Optimize local visual effects",function(v)
    if v then
        oldEffects = {}

        for _,obj in ipairs(Lighting:GetDescendants()) do
            if obj:IsA("PostEffect") then
                oldEffects[obj] = obj.Enabled
                obj.Enabled = false
            end
        end

        Lighting.GlobalShadows = false
        print("PHEAP FPS Booster ON")
    else
        for obj,enabled in pairs(oldEffects) do
            if obj and obj.Parent then
                obj.Enabled = enabled
            end
        end

        oldEffects = {}
        Lighting.GlobalShadows = true
        print("PHEAP FPS Booster OFF")
    end
end)

-- FOOTER
local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.new(1,-20,0,25)
Footer.Position = UDim2.new(0,10,1,-30)
Footer.BackgroundTransparency = 1
Footer.Text = "♛ PHEAP MOD  |  Status: Ready"
Footer.TextColor3 = Purple
Footer.TextSize = 13
Footer.Font = Enum.Font.GothamBold
Footer.Parent = Main

print("PHEAP MOD LOADED")
