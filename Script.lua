-- Steal a Brainrot | Tablet Uyumlu Büyük Butonlar

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local oyuncu = Players.LocalPlayer
local karakter = oyuncu.Character or oyuncu.CharacterAdded:Wait()

-- ======== AYARLAR ========
local TP_MESAFE = 20
local STEAL_MENZIL = 10
local STEAL_AKTIF = false
local TP_BEKLEME = 0.5
local sonTPZamani = 0

-- ======== GUI ========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BrainrotGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = oyuncu.PlayerGui

-- TP BUTONU (Sol alt köşe, büyük)
local tpButon = Instance.new("TextButton")
tpButon.Size = UDim2.new(0, 160, 0, 80)
tpButon.Position = UDim2.new(0, 20, 1, -110)
tpButon.BackgroundColor3 = Color3.fromRGB(50, 100, 255)
tpButon.BorderSizePixel = 0
tpButon.Text = "⚡ TP İLERİ"
tpButon.TextColor3 = Color3.new(1, 1, 1)
tpButon.TextScaled = true
tpButon.Font = Enum.Font.GothamBold
tpButon.Parent = screenGui

Instance.new("UICorner", tpButon).CornerRadius = UDim.new(0, 16)

-- STEAL BUTONU (Sağ alt köşe, büyük)
local stealButon = Instance.new("TextButton")
stealButon.Size = UDim2.new(0, 160, 0, 80)
stealButon.Position = UDim2.new(1, -180, 1, -110)
stealButon.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
stealButon.BorderSizePixel = 0
stealButon.Text = "🫳 STEAL\nKAPALI"
stealButon.TextColor3 = Color3.new(1, 1, 1)
stealButon.TextScaled = true
stealButon.Font = Enum.Font.GothamBold
stealButon.Parent = screenGui

Instance.new("UICorner", stealButon).CornerRadius = UDim.new(0, 16)

-- ======== TP FONKSİYONU ========
local function tpIleri()
    local simdi = tick()
    if simdi - sonTPZamani < TP_BEKLEME then return end
    sonTPZamani = simdi

    karakter = oyuncu.Character
    if not karakter then return end
    local hrp = karakter:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local yeniKonum = hrp.CFrame.Position + (hrp.CFrame.LookVector * TP_MESAFE)
    TweenService:Create(hrp, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
        CFrame = CFrame.new(yeniKonum) * (hrp.CFrame - hrp.CFrame.Position)
    }):Play()

    -- Buton efekti
    tpButon.BackgroundColor3 = Color3.fromRGB(20, 60, 180)
    task.delay(0.2, function()
        tpButon.BackgroundColor3 = Color3.fromRGB(50, 100, 255)
    end)
end

-- ======== STEAL FONKSİYONU ========
local function esyalariTara()
    karakter = oyuncu.Character
    if not karakter then return end
    local hrp = karakter:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    for _, nesne in ipairs(workspace:GetDescendants()) do
        local konum
        if nesne:IsA("BasePart") then
            konum = nesne.Position
        elseif nesne:IsA("Model") then
            local p = nesne.PrimaryPart or nesne:FindFirstChildWhichIsA("BasePart")
            if p then konum = p.Position end
        end

        if konum and (hrp.Position - konum).Magnitude <= STEAL_MENZIL then
            local rs = game:GetService("ReplicatedStorage")
            for _, isim in ipairs({"StealItem","CollectItem","PickupItem","Steal","Collect"}) do
                local remote = rs:FindFirstChild(isim)
                if remote and remote:IsA("RemoteEvent") then
                    pcall(function() remote:FireServer(nesne) end)
                end
            end
            pcall(function()
                local p = nesne:IsA("BasePart") and nesne or nesne:FindFirstChildWhichIsA("BasePart")
                if p then p.Touched:Fire(hrp) end
            end)
        end
    end
end

-- ======== BUTON OLAYLARI ========
tpButon.MouseButton1Click:Connect(tpIleri)

stealButon.MouseButton1Click:Connect(function()
    STEAL_AKTIF = not STEAL_AKTIF
    if STEAL_AKTIF then
        stealButon.Text = "🫳 STEAL\nACIK"
        stealButon.BackgroundColor3 = Color3.fromRGB(40, 180, 70)
    else
        stealButon.Text = "🫳 STEAL\nKAPALI"
        stealButon.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
    end
end)

-- Klavye (PC için)
UserInputService.InputBegan:Connect(function(girdi, islendi)
    if islendi then return end
    if girdi.KeyCode == Enum.KeyCode.F then tpIleri() end
    if girdi.KeyCode == Enum.KeyCode.G then stealButon.MouseButton1Click:Fire() end
end)

-- ======== ANA DÖNGÜ ========
RunService.Heartbeat:Connect(function()
    if STEAL_AKTIF then esyalariTara() end
end)

oyuncu.CharacterAdded:Connect(function(yeni)
    karakter = yeni
end)

print("✅ Yüklendi! | Sol alt = TP | Sağ alt = Steal")
