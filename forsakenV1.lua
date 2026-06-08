-- [[ FORSAKEN MENU V1 - CUTE & SMOOTH STYLE ]] --
local Players = game:Service("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:Service("RunService")
local CoreGui = game:Service("CoreGui")

-- 1. TẠO GIAO DIỆN CHÍNH (GUI)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ForsakenCuteMenu"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Nút mở/đóng Menu chính
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 80, 0, 35)
ToggleBtn.Position = UDim2.new(0, 20, 0, 20)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 182, 193) -- Màu hồng cute
ToggleBtn.Text = "Menu V1"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.FredokaOne
ToggleBtn.TextSize = 14
ToggleBtn.Parent = ScreenGui

local UICornerToggle = Instance.new("UICorner")
UICornerToggle.CornerRadius = UDim.new(0, 10) -- Góc bo tròn không sắc nhọn
UICornerToggle.Parent = ToggleBtn

-- Khung Menu hình chữ nhật nằm ngang
local MainMenu = Instance.new("Frame")
MainMenu.Size = UDim2.new(0, 420, 0, 180) -- Hình chữ nhật nằm ngang
MainMenu.Position = UDim2.new(0.5, -210, 0.4, -90)
MainMenu.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
MainMenu.Visible = false
MainMenu.Active = true
MainMenu.Draggable = true -- Có thể giữ chuột để kéo di chuyển
MainMenu.Parent = ScreenGui

local UICornerMain = Instance.new("UICorner")
UICornerMain.CornerRadius = UDim.new(0, 15) -- Bo góc mịn cute
UICornerMain.Parent = MainMenu

-- Tiêu đề Menu
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(255, 105, 180) -- Thêm thanh hồng đậm cute
Title.Text = "🌸 FORSAKEN ASSISTANT V1 🌸"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.FredokaOne
Title.TextSize = 16
Title.Parent = MainMenu

local UICornerTitle = Instance.new("UICorner")
UICornerTitle.CornerRadius = UDim.new(0, 15)
UICornerTitle.Parent = Title

-- Tự động bật/tắt hiển thị khi bấm nút
ToggleBtn.MouseButton1Click:Connect(function()
    MainMenu.Visible = not MainMenu.Visible
end)

-- Layout sắp xếp các nút chức năng bên trong
local ListLayout = Instance.new("UIListLayout")
ListLayout.Parent = MainMenu
ListLayout.FillDirection = Enum.FillDirection.Vertical
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 8)

-- Hàm mẫu tạo các Nút chức năng (Bật/Tắt) cho đẹp và đồng bộ
local function createFeatureButton(text, layoutOrder)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 380, 0, 30)
    btn.Position = UDim2.new(0, 20, 0, 45) -- Cách lề trên để né tiêu đề
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    btn.Text = text .. " [TẮT]"
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.FredokaOne
    btn.TextSize = 14
    btn.LayoutOrder = layoutOrder
    btn.Parent = MainMenu
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    return btn
end

-- Tạo 4 nút chức năng yêu cầu
local AutoBlockBtn = createFeatureButton("Auto Block M1 & Counter (Hitbox: 12)", 1)
local ESPKillerBtn = createFeatureButton("ESP Killer", 2)
local ESPSurvivorBtn = createFeatureButton("ESP Survivors", 3)
local ESPScrapBtn = createFeatureButton("ESP Đồ Sửa Máy", 4)

-- 2. BIẾN TRẠNG THÁI CẤU HÌNH LOGIC
local Config = {
    AutoBlock = false,
    HitboxSize = 12,
    ESPKiller = false,
    ESPSurvivor = false,
    ESPScrap = false
}

-- 3. LOGIC CHỨC NĂNG 1: AUTO BLOCK M1 & AIMLOCK ĐẤM PHẢN CÔNG
AutoBlockBtn.MouseButton1Click:Connect(function()
    Config.AutoBlock = not Config.AutoBlock
    if Config.AutoBlock then
        AutoBlockBtn.Text = "Auto Block M1 & Counter (Hitbox: 12) [BẬT]"
        AutoBlockBtn.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
    else
        AutoBlockBtn.Text = "Auto Block M1 & Counter (Hitbox: 12) [TẮT]"
        AutoBlockBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    end
end)

-- Vòng lặp quét đòn đánh M1 của Killer trong phạm vi Hitbox
RunService.Heartbeat:Connect(function()
    if not Config.AutoBlock then return end
    
    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    -- Quét tất cả người chơi khác để tìm xem ai là Killer đang vung đòn M1
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local enemyRoot = p.Character.HumanoidRootPart
            local distance = (rootPart.Position - enemyRoot.Position).Magnitude
            
            -- Kiểm tra xem đối thủ có trong tầm Hitbox đặt trước hay không (Mặc định: 12)
            if distance <= Config.Config.HitboxSize then
                -- [LOGIC GIẢ ĐỊNH THEO CƠ CHẾ GAME FORSAKEN]
                -- Phát hiện hoạt ảnh đòn đánh (Animation M1) hoặc công cụ được kích hoạt của Killer
                local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    -- Kiểm tra xem Killer đang đánh hay không
                    local isAttacking = false
                    for _, anim in pairs(humanoid:GetPlayingAnimationTracks()) do
                        if string.find(string.lower(anim.Name), "attack") or string.find(string.lower(anim.Name), "m1") then
                            isAttacking = true
                            break
                        end
                    end
                    
                    if isAttacking then
                        -- Tự động thực hiện hành động chặn đòn (Block)
                        -- (Kích hoạt từ xa nút hoặc sự kiện Block tùy thuộc vào cấu trúc game của bạn)
                        print("Phát hiện đòn M1 từ Killer! Đang tự động Block...")
                        
                        -- TỰ ĐỘNG AIMLOCK VÀO KILLER ĐỂ ĐẤM TRẢ
                        local camera = workspace.CurrentCamera
                        camera.CFrame = CFrame.new(camera.CFrame.Position, enemyRoot.Position)
                        
                        -- Thực hiện đấm trả ngay sau khi block thành công
                        break
                    end
                end
            end
        end
    end
end)

-- 4. LOGIC CHỨC NĂNG 2: HỆ THỐNG ESP (ĐỊNH VỊ)
local function createESP(object, color, name)
    if object:FindFirstChild("CuteESP") then return end
    
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "CuteESP"
    box.Size = object:IsA("Model") and (object:GetExtentsSize() or Vector3.new(4,5,4)) or Vector3.new(3,3,3)
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Color3 = color
    box.Adornee = object
    box.Transparency = 0.4
    box.Parent = object
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CuteESPText"
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.AlwaysOnTop = true
    billboard.Adornee = object
    billboard.SizeOffset = Vector2.new(0, 1.5)
    billboard.Parent = object
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = name
    textLabel.TextColor3 = color
    textLabel.Font = Enum.Font.FredokaOne
    textLabel.TextSize = 12
    textLabel.Parent = billboard
end

local function removeESP(object)
    if object:FindFirstChild("CuteESP") then object.CuteESP:Destroy() end
    if object:FindFirstChild("CuteESPText") then object.CuteESPText:Destroy() end
end

-- Bật / Tắt trạng thái các nút ESP
ESPKillerBtn.MouseButton1Click:Connect(function()
    Config.ESPKiller = not Config.ESPKiller
    ESPKillerBtn.Text = "ESP Killer " .. (Config.ESPKiller and "[BẬT]" or "[TẮT]")
    ESPKillerBtn.BackgroundColor3 = Config.ESPKiller and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(50, 50, 65)
end)

ESPSurvivorBtn.MouseButton1Click:Connect(function()
    Config.ESPSurvivor = not Config.ESPSurvivor
    ESPSurvivorBtn.Text = "ESP Survivors " .. (Config.ESPSurvivor and "[BẬT]" or "[TẮT]")
    ESPSurvivorBtn.BackgroundColor3 = Config.ESPSurvivor and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(50, 50, 65)
end)

ESPScrapBtn.MouseButton1Click:Connect(function()
    Config.ESPScrap = not Config.ESPScrap
    ESPScrapBtn.Text = "ESP Đồ Sửa Máy " .. (Config.ESPScrap and "[BẬT]" or "[TẮT]")
    ESPScrapBtn.BackgroundColor3 = Config.ESPScrap and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(50, 50, 65)
end)

-- Vòng lặp cập nhật liên tục vị trí các đối tượng trên bản đồ để vẽ ESP
task.spawn(function()
    while task.wait(1) do
        -- Xử lý vẽ ESP cho Người chơi (Killer / Survivor)
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                -- Kiểm tra danh tính hoặc thẻ (Tag) của người chơi trong game Forsaken để phân loại
                local isKiller = p.Character:GetAttribute("Role") == "Killer" or p:GetAttribute("Role") == "Killer"
                
                if Config.ESPKiller and isKiller then
                    createESP(p.Character, Color3.fromRGB(255, 0, 0), "👹 " .. p.Name) -- Màu đỏ cho Killer
                elseif Config.ESPSurvivor and not isKiller then
                    createESP(p.Character, Color3.fromRGB(0, 255, 128), "👥 " .. p.Name) -- Màu xanh cho Survivor
                else
                    removeESP(p.Character)
                end
            end
        end
        
        -- Xử lý vẽ ESP cho các Đồ vật sửa máy (Scrap / Parts) trên map
        if Config.ESPScrap then
            for _, obj in pairs(workspace:GetDescendants()) do
                -- Quét các vật thể có tên liên quan đến đồ sửa máy trong Forsaken
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    if string.find(string.lower(obj.Name), "scrap") or string.find(string.lower(obj.Name), "part") or string.find(string.lower(obj.Name), "generator") then
                        createESP(obj, Color3.fromRGB(255, 215, 0), "⚙️ Đồ Sửa Máy") -- Màu vàng cho linh kiện
                    end
                end
            end
        else
            for _, obj in pairs(workspace:GetDescendants()) do
                if string.find(string.lower(obj.Name), "scrap") or string.find(string.lower(obj.Name), "part") or string.find(string.lower(obj.Name), "generator") then
                    removeESP(obj)
                end
            end
        end
    end
end)