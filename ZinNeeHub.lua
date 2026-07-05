-- [[ ZIN HUB MOBILE V4.0 - OPTIMIZED BY ZIN ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Khởi tạo UI bảo mật chống quét
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZinHub_V4_Mobile"
ScreenGui.ResetOnSpawn = false
pcall(function()
    ScreenGui.Parent = (not RunService:IsStudio() and game:GetService("CoreGui")) or LocalPlayer:WaitForChild("PlayerGui")
end)

-- Các biến cấu hình trạng thái lưu trữ vĩnh viễn (Không bị reset khi chết)
local currentWalkSpeed = 16
local flySpeedMultiplier = 2.5 
local flying = false
local noclipActive = false
local holdCFrame = nil 

local flyConnection
local noclipConnection

-- Các biến lưu trữ phục vụ hệ thống Teleport
local savedCFrame = nil
local currentTween = nil

-- ==========================================
-- 1. NÚT NỔI DI ĐỘNG (Draggable Floating Button)
-- ==========================================
local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.new(0, 55, 0, 55)
FloatBtn.Position = UDim2.new(0, 20, 0, 100)
FloatBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
FloatBtn.Text = "ZIN"
FloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 14
FloatBtn.Active = true
FloatBtn.Draggable = true 
FloatBtn.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(1, 0)
FloatCorner.Parent = FloatBtn

-- ==========================================
-- 2. KHUNG MENU CHÍNH (Giao diện Zin tối gọn gàng)
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 250, 0, 530) -- Tăng chiều cao lên 530 để chứa cụm Teleport
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -265)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(25, 30, 45)
Title.Text = "⚡ ZIN HUB MOBILE V4.0"
Title.TextColor3 = Color3.fromRGB(0, 255, 200)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 14)
TitleCorner.Parent = Title

-- Xử lý bấm nút nổi để Ẩn/Hiện Menu
FloatBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- ==========================================
-- 3. HÀM ĐIỀU KHIỂN ĐỘC LẬP (CORE ENGINE CONTROLS)
-- ==========================================
local FlyBtn = Instance.new("TextButton") 
local NoclipBtn = Instance.new("TextButton")

-- Hàm cập nhật logic Bay
local function updateFlyState()
    if flyConnection then flyConnection:Disconnect() end
    local char = LocalPlayer.Character
    local hrp = char and char:WaitForChild("HumanoidRootPart", 5)
    local humanoid = char and char:WaitForChild("Humanoid", 5)

    if flying and hrp and humanoid then
        FlyBtn.BackgroundColor3 = Color3.fromRGB(40, 170, 90)
        FlyBtn.Text = "CHẾ ĐỘ BAY: ON"
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        holdCFrame = hrp.CFrame

        flyConnection = RunService.RenderStepped:Connect(function()
            local curChar = LocalPlayer.Character
            local curHrp = curChar and curChar:FindFirstChild("HumanoidRootPart")
            local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
            
            if not flying or not curHrp or not curHum then return end
            
            curHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            curHrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

            local moveDir = curHum.MoveDirection
            if moveDir.Magnitude > 0 then
                holdCFrame = nil
                local camLook = Camera.CFrame.LookVector
                local dotProduct = moveDir:Dot(Vector3.new(camLook.X, 0, camLook.Z).Unit)
                local verticalMove = camLook.Y * dotProduct
                
                local flyVector = Vector3.new(moveDir.X, verticalMove, moveDir.Z)
                if flyVector.Magnitude > 0 then
                    curHrp.CFrame = curHrp.CFrame + (flyVector.Unit * flySpeedMultiplier)
                end
            else
                if not holdCFrame then holdCFrame = curHrp.CFrame end
                curHrp.CFrame = holdCFrame
            end
        end)
    else
        FlyBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        FlyBtn.Text = "CHẾ ĐỘ BAY: OFF"
        holdCFrame = nil
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
end

-- Hàm cập nhật logic Xuyên tường
local function updateNoclipState()
    if noclipConnection then noclipConnection:Disconnect() end
    
    if noclipActive then
        NoclipBtn.BackgroundColor3 = Color3.fromRGB(40, 170, 90)
        NoclipBtn.Text = "[R] XUYÊN TƯỜNG: ON"
        
        noclipConnection = RunService.Stepped:Connect(function()
            if noclipActive and LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        NoclipBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        NoclipBtn.Text = "[R] XUYÊN TƯỜNG: OFF"
    end
end

-- ==========================================
-- 🔄 CƠ CHẾ ĐỒNG BỘ VĨNH VIỄN KHI HỒI SINH
-- ==========================================
local function onCharacterSpawn(char)
    local humanoid = char:WaitForChild("Humanoid", 5)
    
    if humanoid then
        humanoid.WalkSpeed = currentWalkSpeed
        humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if humanoid.WalkSpeed ~= currentWalkSpeed then 
                humanoid.WalkSpeed = currentWalkSpeed 
            end
        end)
    end
    
    if flying then task.defer(updateFlyState) end
    if noclipActive then task.defer(updateNoclipState) end
end

LocalPlayer.CharacterAdded:Connect(onCharacterSpawn)
if LocalPlayer.Character then task.spawn(onCharacterSpawn, LocalPlayer.Character) end

-- ==========================================
-- 4. GIAO DIỆN ĐIỀU CHỈNH TỐC ĐỘ ĐI BỘ
-- ==========================================
local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(0.9, 0, 0, 20)
SpeedLabel.Position = UDim2.new(0.05, 0, 0, 50)
SpeedLabel.Text = "Tốc độ đi bộ (Mặc định: 16)"
SpeedLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.TextSize = 11
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Parent = MainFrame

local SpeedInput = Instance.new("TextBox")
SpeedInput.Size = UDim2.new(0.5, 0, 0, 32)
SpeedInput.Position = UDim2.new(0.05, 0, 0, 75)
SpeedInput.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
SpeedInput.Text = "16"
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.Font = Enum.Font.Gotham
SpeedInput.TextSize = 13
SpeedInput.Parent = MainFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 6)
InputCorner.Parent = SpeedInput

local ApplySpeedBtn = Instance.new("TextButton")
ApplySpeedBtn.Size = UDim2.new(0.35, 0, 0, 32)
ApplySpeedBtn.Position = UDim2.new(0.6, 0, 0, 75)
ApplySpeedBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
ApplySpeedBtn.Text = "ÁP DỤNG"
ApplySpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ApplySpeedBtn.Font = Enum.Font.GothamBold
ApplySpeedBtn.TextSize = 11
ApplySpeedBtn.Parent = MainFrame

local ApplyCorner = Instance.new("UICorner")
ApplyCorner.CornerRadius = UDim.new(0, 6)
ApplyCorner.Parent = ApplySpeedBtn

ApplySpeedBtn.MouseButton1Click:Connect(function()
    local num = tonumber(SpeedInput.Text)
    if num then 
        currentWalkSpeed = num 
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = currentWalkSpeed
        end 
    end
end)

-- ==========================================
-- 5. THANH KÉO TỐC ĐỘ BAY (MAX 2000)
-- ==========================================
local SliderLabel = Instance.new("TextLabel")
SliderLabel.Size = UDim2.new(0.9, 0, 0, 20)
SliderLabel.Position = UDim2.new(0.05, 0, 0, 115)
SliderLabel.Text = "Tốc độ bay: 50"
SliderLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
SliderLabel.Font = Enum.Font.GothamSemibold
SliderLabel.TextSize = 11
SliderLabel.BackgroundTransparency = 1
SliderLabel.Parent = MainFrame

local SliderBar = Instance.new("Frame")
SliderBar.Size = UDim2.new(0.9, 0, 0, 8)
SliderBar.Position = UDim2.new(0.05, 0, 0, 140)
SliderBar.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
SliderBar.Parent = MainFrame

local BarCorner = Instance.new("UICorner")
BarCorner.CornerRadius = UDim.new(1, 0)
BarCorner.Parent = SliderBar

local SliderKnob = Instance.new("TextButton")
SliderKnob.Size = UDim2.new(0, 20, 0, 20)
SliderKnob.Position = UDim2.new(0.02, -10, 0.5, -10)
SliderKnob.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
SliderKnob.Text = ""
SliderKnob.Parent = SliderBar

local KnobCorner = Instance.new("UICorner")
KnobCorner.CornerRadius = UDim.new(1, 0)
KnobCorner.Parent = SliderKnob

local draggingSlider = false
SliderKnob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local barAbsoluteSize = SliderBar.AbsoluteSize.X
        local barAbsolutePosition = SliderBar.AbsolutePosition.X
        local mouseX = input.Position.X
        
        local percentage = math.clamp((mouseX - barAbsolutePosition) / barAbsoluteSize, 0, 1)
        SliderKnob.Position = UDim2.new(percentage, -10, 0.5, -10)
        
        local displayValue = math.floor(10 + (percentage * 1990))
        SliderLabel.Text = "Tốc độ bay: " .. displayValue
        
        flySpeedMultiplier = 0.5 + (percentage * 149.5)
    end
end)

-- ==========================================
-- 6. NÚT KÍCH HOẠT BAY & XUYÊN TƯỜNG
-- ==========================================
FlyBtn.Size = UDim2.new(0.9, 0, 0, 38)
FlyBtn.Position = UDim2.new(0.05, 0, 0, 155)
FlyBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
FlyBtn.Text = "CHẾ ĐỘ BAY: OFF"
FlyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FlyBtn.Font = Enum.Font.GothamBold
FlyBtn.TextSize = 12
FlyBtn.Parent = MainFrame

local FlyCorner = Instance.new("UICorner")
FlyCorner.CornerRadius = UDim.new(0, 8)
FlyCorner.Parent = FlyBtn

FlyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    updateFlyState()
end)

NoclipBtn.Size = UDim2.new(0.9, 0, 0, 38)
NoclipBtn.Position = UDim2.new(0.05, 0, 0, 200)
NoclipBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
NoclipBtn.Text = "[R] XUYÊN TƯỜNG: OFF"
NoclipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoclipBtn.Font = Enum.Font.GothamBold
NoclipBtn.TextSize = 12
NoclipBtn.Parent = MainFrame

local NoclipCorner = Instance.new("UICorner")
NoclipCorner.CornerRadius = UDim.new(0, 8)
NoclipCorner.Parent = NoclipBtn

NoclipBtn.MouseButton1Click:Connect(function()
    noclipActive = not noclipActive
    updateNoclipState()
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.R then 
        noclipActive = not noclipActive 
        updateNoclipState() 
    end
end)

-- ==========================================
-- 🎯 7. HỆ THỐNG DỊCH CHUYỂN TOÀN NĂNG (TELEPORT HUB)
-- ==========================================
local TPStatusLabel = Instance.new("TextLabel")
TPStatusLabel.Size = UDim2.new(0.9, 0, 0, 20)
TPStatusLabel.Position = UDim2.new(0.05, 0, 0, 245)
TPStatusLabel.Text = "Trạng thái TP: Chưa có vị trí"
TPStatusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
TPStatusLabel.Font = Enum.Font.GothamSemibold
TPStatusLabel.TextSize = 11
TPStatusLabel.BackgroundTransparency = 1
TPStatusLabel.Parent = MainFrame

local TPSpeedLabel = Instance.new("TextLabel")
TPSpeedLabel.Size = UDim2.new(0.5, 0, 0, 30)
TPSpeedLabel.Position = UDim2.new(0.05, 0, 0, 270)
TPSpeedLabel.Text = "Tốc độ Tele Fly:"
TPSpeedLabel.TextColor3 = Color3.fromRGB(0, 255, 200)
TPSpeedLabel.Font = Enum.Font.GothamBold
TPSpeedLabel.TextSize = 11
TPSpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
TPSpeedLabel.BackgroundTransparency = 1
TPSpeedLabel.Parent = MainFrame

local TPSpeedInput = Instance.new("TextBox")
TPSpeedInput.Size = UDim2.new(0.4, 0, 0, 30)
TPSpeedInput.Position = UDim2.new(0.55, 0, 0, 270)
TPSpeedInput.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
TPSpeedInput.Text = "150"
TPSpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
TPSpeedInput.Font = Enum.Font.GothamSemibold
TPSpeedInput.TextSize = 12
TPSpeedInput.Parent = MainFrame
Instance.new("UICorner", TPSpeedInput).CornerRadius = UDim.new(0, 6)

-- Nút lưu vị trí
local SaveBtn = Instance.new("TextButton")
SaveBtn.Size = UDim2.new(0.9, 0, 0, 36)
SaveBtn.Position = UDim2.new(0.05, 0, 0, 310)
SaveBtn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
SaveBtn.Text = "💾 LƯU VỊ TRÍ HIỆN TẠI"
SaveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SaveBtn.Font = Enum.Font.GothamBold
SaveBtn.TextSize = 11
SaveBtn.Parent = MainFrame
Instance.new("UICorner", SaveBtn).CornerRadius = UDim.new(0, 6)

-- Nút dịch chuyển tức thời
local TPBtn = Instance.new("TextButton")
TPBtn.Size = UDim2.new(0.9, 0, 0, 36)
TPBtn.Position = UDim2.new(0.05, 0, 0, 355)
TPBtn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
TPBtn.Text = "⚡ DỊCH CHUYỂN TỨC THỜI (INSTANT)"
TPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TPBtn.Font = Enum.Font.GothamBold
TPBtn.TextSize = 11
TPBtn.Parent = MainFrame
Instance.new("UICorner", TPBtn).CornerRadius = UDim.new(0, 6)

-- Nút tự động bay tới
local TeleFlyBtn = Instance.new("TextButton")
TeleFlyBtn.Size = UDim2.new(0.9, 0, 0, 38)
TeleFlyBtn.Position = UDim2.new(0.05, 0, 0, 400)
TeleFlyBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
TeleFlyBtn.Text = "🚀 TELE FLY (TỰ ĐỘNG BAY TỚI)"
TeleFlyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleFlyBtn.Font = Enum.Font.GothamBold
TeleFlyBtn.TextSize = 12
TeleFlyBtn.Parent = MainFrame
Instance.new("UICorner", TeleFlyBtn).CornerRadius = UDim.new(0, 8)

-- Xử lý Logic Teleport & Tele Fly
SaveBtn.MouseButton1Click:Connect(function()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        savedCFrame = hrp.CFrame
        TPStatusLabel.Text = "✅ Đã lưu vị trí thành công!"
        TPStatusLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
    end
end)

TPBtn.MouseButton1Click:Connect(function()
    if currentTween then currentTween:Cancel() end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and savedCFrame then
        hrp.CFrame = savedCFrame
        TPStatusLabel.Text = "⚡ Đã dịch chuyển tức thời!"
        TPStatusLabel.TextColor3 = Color3.fromRGB(0, 255, 200)
    else
        TPStatusLabel.Text = "❌ Lỗi: Chưa có vị trí được lưu!"
        TPStatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
end)

TeleFlyBtn.MouseButton1Click:Connect(function()
    if currentTween then currentTween:Cancel() end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and savedCFrame then
        local speed = tonumber(TPSpeedInput.Text) or 150
        local distance = (savedCFrame.Position - hrp.Position).Magnitude
        local duration = distance / speed
        
        TPStatusLabel.Text = "🚀 Đang tự bay tới mục tiêu..."
        TPStatusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
        
        hrp.Anchored = true
        currentTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = savedCFrame})
        currentTween:Play()
        
        currentTween.Completed:Connect(function(state)
            hrp.Anchored = false
            if state == Enum.PlaybackState.Completed then
                TPStatusLabel.Text = "🏁 Đã hạ cánh an toàn!"
                TPStatusLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
            end
        end)
    else
        TPStatusLabel.Text = "❌ Lỗi: Chưa có vị trí được lưu!"
        TPStatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
end)

-- ==========================================
-- 8. BẢNG HIỂN THỊ CHỈ SỐ FPS & PING NHỎ
-- ==========================================
local StatsFrame = Instance.new("Frame")
StatsFrame.Size = UDim2.new(0.9, 0, 0, 32)
StatsFrame.Position = UDim2.new(0.05, 0, 0, 485) -- Đẩy cụm hiển thị xuống đáy
StatsFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
StatsFrame.Parent = MainFrame

local StatsCorner = Instance.new("UICorner")
StatsCorner.CornerRadius = UDim.new(0, 8)
StatsCorner.Parent = StatsFrame

local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.new(0.5, 0, 1, 0)
FpsLabel.Position = UDim2.new(0, 0, 0, 0)
FpsLabel.BackgroundTransparency = 1
FpsLabel.Text = "FPS: --"
FpsLabel.TextColor3 = Color3.fromRGB(0, 255, 130)
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.TextSize = 11
FpsLabel.Parent = StatsFrame

local PingLabel = Instance.new("TextLabel")
PingLabel.Size = UDim2.new(0.5, 0, 1, 0)
PingLabel.Position = UDim2.new(0.5, 0, 0, 0)
PingLabel.BackgroundTransparency = 1
PingLabel.Text = "PING: -- ms"
PingLabel.TextColor3 = Color3.fromRGB(255, 160, 0)
PingLabel.Font = Enum.Font.GothamBold
PingLabel.TextSize = 11
PingLabel.Parent = StatsFrame

local lastUpdate = os.clock()
local frameCount = 0

RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local now = os.clock()
    if now - lastUpdate >= 0.5 then
        local fps = math.floor(frameCount / (now - lastUpdate))
        FpsLabel.Text = "🟢 FPS: " .. tostring(fps)
        
        local pingValue = 0
        pcall(function()
            pingValue = math.floor(LocalPlayer:GetNetworkPing() * 1000)
        end)
        PingLabel.Text = "⚡ PING: " .. tostring(pingValue) .. " ms"
        
        frameCount = 0
        lastUpdate = now
    end
end)

print("[ZIN HUB] Đã cập nhật phiên bản V4.0 rút gọn không Auto Clicker!")
