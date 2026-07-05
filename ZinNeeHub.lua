-- [[ 🔮 ZINNEE HUB UNIVERSAL V5.0 - OFFICIAL SOURCE CODE ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Vim = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Khởi tạo UI bảo mật chống quét (Amethyst Xeon Style)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZinNee_Universal_Hub"
ScreenGui.ResetOnSpawn = false
pcall(function() 
    ScreenGui.Parent = (not RunService:IsStudio() and game:GetService("CoreGui")) or LocalPlayer:WaitForChild("PlayerGui") 
end)

-- Các biến cấu hình trạng thái hệ thống
local currentWalkSpeed = 16
local flySpeedMultiplier = 2.5 
local flying = false
local noclipActive = false
local holdCFrame = nil 
local flyConnection, noclipConnection

local clickActive = false
local clickMode = "s" 
local clickMethod = "Tool" 
local clickSpeed = 10 

local savedCFrame = nil
local currentTween = nil

-- ==========================================
-- 🟣 THIẾT KẾ GIAO DIỆN XEON MỜ TÍM (SEMI-TRANSPARENT)
-- ==========================================
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 290, 0, 420)
MainFrame.Position = UDim2.new(0.5, -145, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 12, 28)
MainFrame.BackgroundTransparency = 0.25
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 14)

local TopLine = Instance.new("Frame", MainFrame)
TopLine.Size = UDim2.new(1, 0, 0, 3)
Instance.new("UICorner", TopLine).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "🔮 ZINNEE HUB UNIVERSAL V5.0"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.BackgroundTransparency = 1

-- Khung cuộn chứa nội dung (ScrollingFrame) giúp menu gọn gàng
local Container = Instance.new("ScrollingFrame", MainFrame)
Container.Size = UDim2.new(0.94, 0, 0, 360)
Container.Position = UDim2.new(0.03, 0, 0.11, 0)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.CanvasSize = UDim2.new(0, 0, 0, 560) -- Độ dài cuộn
Container.ScrollBarThickness = 4
Container.ScrollBarImageColor3 = Color3.fromRGB(138, 43, 226)

local ListLayout = Instance.new("UIListLayout", Container)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 10)

-- Hàm tạo tiêu đề phân khu nhanh
local function createSectionTitle(text, order)
    local lbl = Instance.new("TextLabel", Container)
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.Text = "--- " .. text .. " ---"
    lbl.TextColor3 = Color3.fromRGB(160, 140, 180)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.BackgroundTransparency = 1
    lbl.LayoutOrder = order
    return lbl
end

-- ==========================================
-- 🛠️ PHÂN KHU 1: PLAYER (TỐC ĐỘ / BAY MAX 2000)
-- ==========================================
createSectionTitle("VẬN TỐC & PHI HÀNH", 1)

local SpeedFrame = Instance.new("Frame", Container)
SpeedFrame.Size = UDim2.new(1, 0, 0, 35)
SpeedFrame.BackgroundTransparency = 1
SpeedFrame.LayoutOrder = 2

local SpeedInput = Instance.new("TextBox", SpeedFrame)
SpeedInput.Size = UDim2.new(0.5, -5, 1, 0)
SpeedInput.BackgroundColor3 = Color3.fromRGB(30, 20, 45)
SpeedInput.BackgroundTransparency = 0.4
SpeedInput.Text = "16"
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.Font = Enum.Font.GothamSemibold
SpeedInput.TextSize = 13
Instance.new("UICorner", SpeedInput).CornerRadius = UDim.new(0, 6)

local ApplySpeedBtn = Instance.new("TextButton", SpeedFrame)
ApplySpeedBtn.Size = UDim2.new(0.5, -5, 1, 0)
ApplySpeedBtn.Position = UDim2.new(0.5, 5, 0, 0)
ApplySpeedBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
ApplySpeedBtn.BackgroundTransparency = 0.4
ApplySpeedBtn.Text = "ÁP DỤNG WS"
ApplySpeedBtn.Font = Enum.Font.GothamBold
ApplySpeedBtn.TextSize = 11
Instance.new("UICorner", ApplySpeedBtn).CornerRadius = UDim.new(0, 6)

local SliderLabel = Instance.new("TextLabel", Container)
SliderLabel.Size = UDim2.new(1, 0, 0, 15)
SliderLabel.Text = "Tốc độ bay: 50"
SliderLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
SliderLabel.Font = Enum.Font.GothamSemibold
SliderLabel.TextSize = 11
SliderLabel.BackgroundTransparency = 1
SliderLabel.LayoutOrder = 3

local SliderBar = Instance.new("Frame", Container)
SliderBar.Size = UDim2.new(0.95, 0, 0, 8)
SliderBar.BackgroundColor3 = Color3.fromRGB(45, 35, 65)
SliderBar.LayoutOrder = 4
Instance.new("UICorner", SliderBar).CornerRadius = UDim.new(1, 0)

local SliderKnob = Instance.new("TextButton", SliderBar)
SliderKnob.Size = UDim2.new(0, 18, 0, 18)
SliderKnob.Position = UDim2.new(0.02, -9, 0.5, -9)
SliderKnob.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
SliderKnob.Text = ""
Instance.new("UICorner", SliderKnob).CornerRadius = UDim.new(1, 0)

local FlyBtn = Instance.new("TextButton", Container)
FlyBtn.Size = UDim2.new(1, 0, 0, 36)
FlyBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
FlyBtn.BackgroundTransparency = 0.4
FlyBtn.Text = "CHẾ ĐỘ BAY: OFF"
FlyBtn.Font = Enum.Font.GothamBold
FlyBtn.TextSize = 12
FlyBtn.LayoutOrder = 5
Instance.new("UICorner", FlyBtn).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 🛡️ PHÂN KHU 2: SAFE AUTO CLICKER
-- ==========================================
createSectionTitle("SIÊU AUTO CLICKER AN TOÀN", 6)

local ClickFrame = Instance.new("Frame", Container)
ClickFrame.Size = UDim2.new(1, 0, 0, 35)
ClickFrame.BackgroundTransparency = 1
ClickFrame.LayoutOrder = 7

local ClickSpeedInput = Instance.new("TextBox", ClickFrame)
ClickSpeedInput.Size = UDim2.new(0.5, -5, 1, 0)
ClickSpeedInput.BackgroundColor3 = Color3.fromRGB(30, 20, 45)
ClickSpeedInput.BackgroundTransparency = 0.4
ClickSpeedInput.Text = "10"
ClickSpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
ClickSpeedInput.Font = Enum.Font.GothamSemibold
ClickSpeedInput.TextSize = 13
Instance.new("UICorner", ClickSpeedInput).CornerRadius = UDim.new(0, 6)

local ModeBtn = Instance.new("TextButton", ClickFrame)
ModeBtn.Size = UDim2.new(0.5, -5, 1, 0)
ModeBtn.Position = UDim2.new(0.5, 5, 0, 0)
ModeBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
ModeBtn.BackgroundTransparency = 0.4
ModeBtn.Text = "ĐƠN VỊ: /s"
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextSize = 11
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 6)

local MethodBtn = Instance.new("TextButton", Container)
MethodBtn.Size = UDim2.new(1, 0, 0, 35)
MethodBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
MethodBtn.BackgroundTransparency = 0.4
MethodBtn.Text = "CƠ CHẾ: TOOL (SIÊU AN TOÀN)"
MethodBtn.Font = Enum.Font.GothamBold
MethodBtn.TextSize = 11
MethodBtn.LayoutOrder = 8
Instance.new("UICorner", MethodBtn).CornerRadius = UDim.new(0, 6)

local ToggleClickBtn = Instance.new("TextButton", Container)
ToggleClickBtn.Size = UDim2.new(1, 0, 0, 38)
ToggleClickBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
ToggleClickBtn.BackgroundTransparency = 0.4
ToggleClickBtn.Text = "TRẠNG THÁI CLICK: OFF"
ToggleClickBtn.Font = Enum.Font.GothamBold
ToggleClickBtn.TextSize = 12
ToggleClickBtn.LayoutOrder = 9
Instance.new("UICorner", ToggleClickBtn).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 🚀 PHÂN KHU 3: TELEPORT & TELE FLY
-- ==========================================
createSectionTitle("DỊCH CHUYỂN TOÀN NĂNG", 10)

local StatusLabel = Instance.new("TextLabel", Container)
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Text = "Trạng thái TP: Chưa có vị trí"
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.BackgroundTransparency = 1
StatusLabel.LayoutOrder = 11

local TPInfoFrame = Instance.new("Frame", Container)
TPInfoFrame.Size = UDim2.new(1, 0, 0, 30)
TPInfoFrame.BackgroundTransparency = 1
TPInfoFrame.LayoutOrder = 12

local TPLabel = Instance.new("TextLabel", TPInfoFrame)
TPLabel.Size = UDim2.new(0.5, 0, 1, 0)
TPLabel.Text = "Tốc độ Tele Fly:"
TPLabel.TextColor3 = Color3.fromRGB(180, 160, 200)
TPLabel.Font = Enum.Font.GothamBold
TPLabel.TextSize = 11
TPLabel.BackgroundTransparency = 1

local TPSpeedInput = Instance.new("TextBox", TPInfoFrame)
TPSpeedInput.Size = UDim2.new(0.5, 0, 1, 0)
TPSpeedInput.Position = UDim2.new(0.5, 0, 0, 0)
TPSpeedInput.BackgroundColor3 = Color3.fromRGB(30, 20, 45)
TPSpeedInput.BackgroundTransparency = 0.4
TPSpeedInput.Text = "150"
TPSpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
TPSpeedInput.Font = Enum.Font.GothamSemibold
TPSpeedInput.TextSize = 12
Instance.new("UICorner", TPSpeedInput).CornerRadius = UDim.new(0, 6)

local SaveBtn = Instance.new("TextButton", Container)
SaveBtn.Size = UDim2.new(1, 0, 0, 35)
SaveBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
SaveBtn.BackgroundTransparency = 0.4
SaveBtn.Text = "💾 LƯU VỊ TRÍ HIỆN TẠI"
SaveBtn.Font = Enum.Font.GothamBold
SaveBtn.TextSize = 11
SaveBtn.LayoutOrder = 13
Instance.new("UICorner", SaveBtn).CornerRadius = UDim.new(0, 6)

local TPBtn = Instance.new("TextButton", Container)
TPBtn.Size = UDim2.new(1, 0, 0, 35)
TPBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
TPBtn.BackgroundTransparency = 0.4
TPBtn.Text = "⚡ DỊCH CHUYỂN TỨC THỜI"
TPBtn.Font = Enum.Font.GothamBold
TPBtn.TextSize = 11
TPBtn.LayoutOrder = 14
Instance.new("UICorner", TPBtn).CornerRadius = UDim.new(0, 6)

local TeleFlyBtn = Instance.new("TextButton", Container)
TeleFlyBtn.Size = UDim2.new(1, 0, 0, 38)
TeleFlyBtn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
TeleFlyBtn.BackgroundTransparency = 0.4
TeleFlyBtn.Text = "🚀 TELE FLY (TỰ ĐỘNG BAY TỚI)"
TeleFlyBtn.Font = Enum.Font.GothamBold
TeleFlyBtn.TextSize = 12
TeleFlyBtn.LayoutOrder = 15
Instance.new("UICorner", TeleFlyBtn).CornerRadius = UDim.new(0, 8)

-- Nút nổi thu gọn ZinNee dán góc màn hình
local MiniBtn = Instance.new("TextButton", ScreenGui)
MiniBtn.Size = UDim2.new(0, 50, 0, 50)
MiniBtn.Position = UDim2.new(0, 15, 0, 15)
MiniBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
MiniBtn.BackgroundTransparency = 0.3
MiniBtn.Text = "ZINNEE"
MiniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniBtn.Font = Enum.Font.GothamBold
MiniBtn.TextSize = 9
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(1, 0)

MiniBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

-- ==========================================
-- 🌈 ENGINE 1: HIỆU ỨNG CHỮ BẢY MÀU RAINBOW RGB 무한
-- ==========================================
local rainbowElements = {Title, ApplySpeedBtn, FlyBtn, ModeBtn, MethodBtn, ToggleClickBtn, SaveBtn, TPBtn, TeleFlyBtn, TopLine}
RunService.RenderStepped:Connect(function()
    local hue = (tick() * 0.12) % 1
    local color = Color3.fromHSV(hue, 0.75, 1)
    for _, el in ipairs(rainbowElements) do
        if el:IsA("TextLabel") or el:IsA("TextButton") then el.TextColor3 = color
        elseif el:IsA("Frame") then el.BackgroundColor3 = color end
    end
end)

-- ==========================================
-- ⚙️ ENGINE 2: LOGIC VẬN TỐC & PHI HÀNH (MAX 2000)
-- ==========================================
local function updateFlyState()
    if flyConnection then flyConnection:Disconnect() end
    local char = LocalPlayer.Character
    local hrp = char and char:WaitForChild("HumanoidRootPart", 5)
    local humanoid = char and char:WaitForChild("Humanoid", 5)
    if flying and hrp and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        holdCFrame = hrp.CFrame
        flyConnection = RunService.RenderStepped:Connect(function()
            local curChar = LocalPlayer.Character
            local curHrp = curChar and curChar:FindFirstChild("HumanoidRootPart")
            local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
            if not flying or not curHrp or not curHum then return end
            curHrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
            curHrp.AssemblyAngularVelocity = Vector3.new(0,0,0)
            local moveDir = curHum.MoveDirection
            if moveDir.Magnitude > 0 then
                holdCFrame = nil
                local camLook = Camera.CFrame.LookVector
                local flyVector = Vector3.new(moveDir.X, camLook.Y * moveDir:Dot(Vector3.new(camLook.X, 0, camLook.Z).Unit), moveDir.Z)
                if flyVector.Magnitude > 0 then curHrp.CFrame = curHrp.CFrame + (flyVector.Unit * flySpeedMultiplier) end
            else
                if not holdCFrame then holdCFrame = curHrp.CFrame end
                curHrp.CFrame = holdCFrame
            end
        end)
    else
        holdCFrame = nil
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
end

ApplySpeedBtn.MouseButton1Click:Connect(function()
    local num = tonumber(SpeedInput.Text)
    if num then currentWalkSpeed = num
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = currentWalkSpeed
        end
    end
end)

local draggingSlider = false
SliderKnob.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then draggingSlider = true end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then draggingSlider = false end end)
UserInputService.InputChanged:Connect(function(i)
    if draggingSlider and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local pct = math.clamp((i.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
        SliderKnob.Position = UDim2.new(pct, -9, 0.5, -9)
        local disp = math.floor(10 + (pct * 1990))
        SliderLabel.Text = "Tốc độ bay: " .. disp
        flySpeedMultiplier = 0.5 + (pct * 149.5)
    end
end)

FlyBtn.MouseButton1Click:Connect(function() flying = not flying FlyBtn.Text = flying and "CHẾ ĐỘ BAY: ON" or "CHẾ ĐỘ BAY: OFF" updateFlyState() end)

LocalPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then hum.WalkSpeed = currentWalkSpeed
        hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function() if hum.WalkSpeed ~= currentWalkSpeed then hum.WalkSpeed = currentWalkSpeed end end)
    end
    if flying then task.defer(updateFlyState) end
end)

-- ==========================================
-- ⚙️ ENGINE 3: LOGIC AUTO CLICKER AN TOÀN
-- ==========================================
ClickSpeedInput:GetPropertyChangedSignal("Text"):Connect(function() clickSpeed = tonumber(ClickSpeedInput.Text) or 10 end)
ModeBtn.MouseButton1Click:Connect(function() clickMode = (clickMode == "s") and "ms" or "s" ModeBtn.Text = "ĐƠN VỊ: /" .. clickMode end)
MethodBtn.MouseButton1Click:Connect(function() clickMethod = (clickMethod == "Tool") and "Center" or "Tool" MethodBtn.Text = (clickMethod == "Tool") and "CƠ CHẾ: TOOL (SIÊU AN TOÀN)" or "CƠ CHẾ: KHÓA TÂM MÀN HÌNH" end)
ToggleClickBtn.MouseButton1Click:Connect(function() clickActive = not clickActive ToggleClickBtn.Text = clickActive and "⚡ ĐANG CLICK: ON ⚡" or "TRẠNG THÁI CLICK: OFF" end)

task.spawn(function()
    while true do
        if clickActive then
            local loops = 1
            if clickMode == "ms" then loops = math.ceil(clickSpeed * 16.66)
            elseif clickSpeed > 60 then loops = math.ceil(clickSpeed / 60) end
            
            if clickMethod == "Tool" then
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then for _ = 1, loops do tool:Activate() end end
            else
                local cx, cy = Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2
                for _ = 1, loops do Vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1) Vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1) end
            end
            if clickMode == "s" and clickSpeed <= 60 then task.wait(1 / clickSpeed) else task.wait() end
        else task.wait(0.2) end
    end
end)

-- ==========================================
-- ⚙️ ENGINE 4: LOGIC DỊCH CHUYỂN TOÀN NĂNG
-- ==========================================
SaveBtn.MouseButton1Click:Connect(function()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then savedCFrame = hrp.CFrame StatusLabel.Text = "✅ Đã lưu vị trí thành công!" StatusLabel.TextColor3 = Color3.fromRGB(0,255,120) end
end)

TPBtn.MouseButton1Click:Connect(function()
    if currentTween then currentTween:Cancel() end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and savedCFrame then hrp.CFrame = savedCFrame StatusLabel.Text = "⚡ Đã TP Instant thành công!" StatusLabel.TextColor3 = Color3.fromRGB(0,255,200) end
end)

TeleFlyBtn.MouseButton1Click:Connect(function()
    if currentTween then currentTween:Cancel() end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and savedCFrame then
        local speed = tonumber(TPSpeedInput.Text) or 150
        local duration = (savedCFrame.Position - hrp.Position).Magnitude / speed
        StatusLabel.Text = "🚀 Đang tự bay tới mục tiêu..." StatusLabel.TextColor3 = Color3.fromRGB(255,200,0)
        hrp.Anchored = true
        currentTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = savedCFrame})
        currentTween:Play()
        currentTween.Completed:Connect(function(state) hrp.Anchored = false if state == Enum.PlaybackState.Completed then StatusLabel.Text = "🏁 Đã hạ cánh an toàn!" StatusLabel.TextColor3 = Color3.fromRGB(0,255,120) end end)
    end
end)
