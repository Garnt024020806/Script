-- Roblox FPS Booster + Pre-Boost Settings UI + Force Black Screen + Hide Map (Delta Ready)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- เลือก Parent ที่ปลอดภัยสำหรับ Executor (Delta รองรับ gethui)
local function getGuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and hui then
        return hui
    end
    local okCore = pcall(function()
        return CoreGui.Name
    end)
    if okCore then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()

-- ลบ UI เก่าหากรันซ้ำ
local oldGui = guiParent:FindFirstChild("DeltaFPSBoostUI")
if oldGui then
    oldGui:Destroy()
end

-- ค่าตั้งต้นก่อน Boost
local Config = {
    DisableShadows = true,
    RemoveTextures = true,
    DisableEffects = true,
    OptimizeWater = true,
    AutoNewObjects = true,
    HideMapParts = false, -- ซ่อนแมพทั้งหมดโดยไม่ลบ Part ทิ้ง
    BlackScreen = false,
}

local isBoosted = false
local descendantConn = nil

-- สร้าง ScreenGui หลัก
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaFPSBoostUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

-- ==========================================
-- 1. ระบบจอดำบังคับลดการ Render (Black Screen)
-- ==========================================
local BlackOverlay = Instance.new("Frame")
BlackOverlay.Name = "BlackOverlay"
BlackOverlay.Size = UDim2.fromScale(1, 1)
BlackOverlay.Position = UDim2.fromScale(0, 0)
BlackOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
BlackOverlay.BorderSizePixel = 0
BlackOverlay.Visible = false
BlackOverlay.ZIndex = 9000
BlackOverlay.Parent = ScreenGui

local BlackStatusLabel = Instance.new("TextLabel")
BlackStatusLabel.Size = UDim2.new(1, 0, 0, 60)
BlackStatusLabel.Position = UDim2.new(0, 0, 0.45, -30)
BlackStatusLabel.BackgroundTransparency = 1
BlackStatusLabel.Text = "จอดำทำงานอยู่ (ปิดการ Render 3D)\nประหยัดแบต & ลดภาระเครื่อง"
BlackStatusLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
BlackStatusLabel.Font = Enum.Font.GothamBold
BlackStatusLabel.TextSize = 18
BlackStatusLabel.ZIndex = 9001
BlackStatusLabel.Parent = BlackOverlay

local ExitBlackBtn = Instance.new("TextButton")
ExitBlackBtn.Size = UDim2.new(0, 190, 0, 44)
ExitBlackBtn.Position = UDim2.new(0.5, -95, 0.55, 0)
ExitBlackBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
ExitBlackBtn.Text = "ปิดจอดำ (กลับมาแสดงผล)"
ExitBlackBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
ExitBlackBtn.Font = Enum.Font.GothamSemibold
ExitBlackBtn.TextSize = 14
ExitBlackBtn.ZIndex = 9002
ExitBlackBtn.Parent = BlackOverlay

local exitCorner = Instance.new("UICorner")
exitCorner.CornerRadius = UDim.new(0, 10)
exitCorner.Parent = ExitBlackBtn

local exitStroke = Instance.new("UIStroke")
exitStroke.Color = Color3.fromRGB(70, 70, 80)
exitStroke.Thickness = 1
exitStroke.Parent = ExitBlackBtn

local function setBlackScreen(enabled)
    Config.BlackScreen = enabled
    BlackOverlay.Visible = enabled
    pcall(function()
        RunService:Set3dRenderingEnabled(not enabled)
    end)
end

-- ==========================================
-- 2. ฟังก์ชัน Boost FPS & ซ่อนแมพ
-- ==========================================
local function isPlayerCharacter(obj)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character and obj:IsDescendantOf(player.Character) then
            return true
        end
    end
    return false
end

local function optimizeInstance(obj)
    -- ข้ามตัวละครผู้เล่น เพื่อไม่ให้ตัวละครหาย
    local inCharacter = isPlayerCharacter(obj)

    if not inCharacter then
        if Config.HideMapParts and obj:IsA("BasePart") then
            obj.Transparency = 1
            obj.CastShadow = false
        end

        if Config.RemoveTextures or Config.HideMapParts then
            if obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1
            elseif obj:IsA("SurfaceAppearance") and Config.RemoveTextures then
                obj:Destroy()
            elseif obj:IsA("BasePart") and Config.RemoveTextures then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
                if Config.DisableShadows then
                    obj.CastShadow = false
                end
            end
        elseif Config.DisableShadows and obj:IsA("BasePart") then
            obj.CastShadow = false
        end
    end

    if Config.DisableEffects then
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke")
            or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Beam") then
            obj.Enabled = false
        end
    end
end

local function applyBoost()
    -- กราฟิก & แสงเงา
    if Config.DisableShadows then
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            Lighting.ShadowSoftness = 0
        end)
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    end

    -- PostEffects ใน Lighting
    if Config.DisableEffects then
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect")
                or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") then
                v.Enabled = false
            end
        end
    end

    -- น้ำและ Terrain
    if Config.OptimizeWater then
        pcall(function()
            local terrain = workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 0
                if sethiddenproperty then
                    sethiddenproperty(terrain, "Decoration", false)
                end
            end
        end)
    end

    -- สแกน Object ทั้งหมดใน Workspace
    for _, obj in ipairs(workspace:GetDescendants()) do
        optimizeInstance(obj)
    end

    -- จัดการ Object ที่เกิดใหม่
    if descendantConn then
        descendantConn:Disconnect()
        descendantConn = nil
    end
    if Config.AutoNewObjects then
        descendantConn = workspace.DescendantAdded:Connect(function(obj)
            task.defer(function()
                if obj and obj.Parent then
                    optimizeInstance(obj)
                end
            end)
        end)
    end

    -- บังคับจอดำถ้าเปิดไว้
    setBlackScreen(Config.BlackScreen)
    isBoosted = true
end

-- ==========================================
-- 3. UI ตั้งค่าก่อน Boost
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 436)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -218)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.ZIndex = 100
MainFrame.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = MainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(55, 60, 75)
mainStroke.Thickness = 1.5
mainStroke.Parent = MainFrame

-- แถบหัวเรื่อง (ลากย้ายได้ทั้งเมาส์และทัช)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
Header.BorderSizePixel = 0
Header.ZIndex = 101
Header.Parent = MainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "FPS Booster Settings"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 102
TitleLabel.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 28)
MinBtn.Position = UDim2.new(1, -38, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.ZIndex = 102
MinBtn.Parent = Header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = MinBtn

-- ปุ่มลอยสำหรับเปิด/ปิดเมนูเมื่อย่อ
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Size = UDim2.new(0, 110, 0, 34)
FloatingBtn.Position = UDim2.new(0, 16, 0.5, -17)
FloatingBtn.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
FloatingBtn.Text = "FPS Menu"
FloatingBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.TextSize = 13
FloatingBtn.Visible = false
FloatingBtn.ZIndex = 200
FloatingBtn.Parent = ScreenGui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 8)
floatCorner.Parent = FloatingBtn

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(80, 160, 255)
floatStroke.Thickness = 1.2
floatStroke.Parent = FloatingBtn

-- ระบบลากหน้าต่าง (รองรับมือถือ Touch + PC Mouse)
local function makeDraggable(dragHandle, targetFrame)
    local dragging, dragInput, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(Header, MainFrame)
makeDraggable(FloatingBtn, FloatingBtn)

-- รายการ Toggle ตั้งค่า
local ListContainer = Instance.new("Frame")
ListContainer.Size = UDim2.new(1, -24, 1, -112)
ListContainer.Position = UDim2.new(0, 12, 0, 52)
ListContainer.BackgroundTransparency = 1
ListContainer.ZIndex = 101
ListContainer.Parent = MainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = ListContainer

local toggleUpdaters = {}

local function createToggle(labelText, configKey, order, onChanged)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, 0, 0, 38)
    Row.BackgroundColor3 = Color3.fromRGB(30, 33, 42)
    Row.LayoutOrder = order
    Row.ZIndex = 102
    Row.Parent = ListContainer

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 8)
    rowCorner.Parent = Row

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -74, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = labelText
    Label.TextColor3 = Color3.fromRGB(220, 224, 232)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.ZIndex = 103
    Label.Parent = Row

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 54, 0, 26)
    Btn.Position = UDim2.new(1, -64, 0.5, -13)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 12
    Btn.ZIndex = 103
    Btn.Parent = Row

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = Btn

    local function refresh()
        local state = Config[configKey]
        Btn.Text = state and "ON" or "OFF"
        Btn.BackgroundColor3 = state and Color3.fromRGB(46, 170, 100) or Color3.fromRGB(70, 75, 88)
        Btn.TextColor3 = Color3.new(1, 1, 1)
    end

    Btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        refresh()
        if onChanged then
            onChanged(Config[configKey])
        end
    end)

    refresh()
    toggleUpdaters[configKey] = refresh
end

createToggle("ปิดเงา & ลดกราฟิกต่ำสุด", "DisableShadows", 1)
createToggle("ลบ Texture & พื้นผิวเรียบ", "RemoveTextures", 2)
createToggle("ปิด Particle & Effect", "DisableEffects", 3)
createToggle("ลดรายละเอียดน้ำ & หญ้า", "OptimizeWater", 4)
createToggle("Auto-Boost ของที่เกิดใหม่", "AutoNewObjects", 5)
createToggle("ซ่อนแมพ (คง Part ไว้ให้หาเจอ)", "HideMapParts", 6)
createToggle("บังคับจอดำ (ปิด Render 3D)", "BlackScreen", 7, function(state)
    if isBoosted then
        setBlackScreen(state)
    end
end)

-- ปุ่มเริ่ม Boost FPS
local BoostBtn = Instance.new("TextButton")
BoostBtn.Size = UDim2.new(1, -24, 0, 42)
BoostBtn.Position = UDim2.new(0, 12, 1, -52)
BoostBtn.BackgroundColor3 = Color3.fromRGB(50, 130, 246)
BoostBtn.Text = "เริ่ม Boost FPS"
BoostBtn.TextColor3 = Color3.new(1, 1, 1)
BoostBtn.Font = Enum.Font.GothamBold
BoostBtn.TextSize = 15
BoostBtn.ZIndex = 102
BoostBtn.Parent = MainFrame

local boostCorner = Instance.new("UICorner")
boostCorner.CornerRadius = UDim.new(0, 10)
boostCorner.Parent = BoostBtn

BoostBtn.MouseButton1Click:Connect(function()
    BoostBtn.Text = "กำลังปรับแต่ง..."
    BoostBtn.BackgroundColor3 = Color3.fromRGB(230, 150, 40)
    task.wait(0.05)
    applyBoost()
    BoostBtn.Text = "Boost สำเร็จ! (กดซ้ำได้)"
    BoostBtn.BackgroundColor3 = Color3.fromRGB(46, 170, 100)
end)

-- ปุ่มปิดจอดำบนหน้าจอดำ
ExitBlackBtn.MouseButton1Click:Connect(function()
    setBlackScreen(false)
    if toggleUpdaters["BlackScreen"] then
        toggleUpdaters["BlackScreen"]()
    end
end)

-- ย่อ / ขยาย UI
MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingBtn.Visible = true
end)

FloatingBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    FloatingBtn.Visible = false
end)
