-- Steal a Brainrot | TP Forward + Instant Steal Script
-- Mobil (Tablet) & PC Uyumlu | Türkçe Arayüz

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local oyuncu = Players.LocalPlayer
local karakter = oyuncu.Character or oyuncu.CharacterAdded:Wait()
local insanIkisi = karakter:WaitForChild("HumanoidRootPart")
local humanoid = karakter:WaitForChild("Humanoid")

-- ======== AYARLAR ========
local TP_MESAFE = 20          -- İleriye ışınlanma mesafesi (studs)
local STEAL_MENZIL = 10       -- Otomatik çalma menzili (studs)
local STEAL_AKTIF = false
local TP_BEKLEME = 0.5        -- TP cooldown (saniye)
local sonTPZamani = 0

-- ======== GUI OLUŞTURMA ========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BrainrotGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = oyuncu.PlayerGui

-- Ana çerçeve
local anaFrame = Instance.new("Frame")
anaFrame.Size = UDim2.new(0, 220, 0, 160)
anaFrame.Position = UDim2.new(0.5, -110, 1, -180)
anaFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
anaFrame.BorderSizePixel = 0
anaFrame.Active = true
anaFrame.Draggable = true -- Sürüklenebilir
anaFrame.Parent = screenGui

-- Köşe yuvarlama
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 12)
uiCorner.Parent = anaFrame

-- Başlık
local baslik = Instance.new("TextLabel")
baslik.Size = UDim2.new(1, 0, 0, 35)
baslik.Position = UDim2.new(0, 0, 0, 0)
baslik.BackgroundColor3 = Color3.fromRGB(100, 50, 200)
baslik.BorderSizePixel = 0
baslik.Text = "🧠 Brainrot Hırsız"
baslik.TextColor3 = Color3.new(1, 1, 1)
baslik.TextScaled = true
baslik.Font = Enum.Font.GothamBold
baslik.Parent = anaFrame

local baslikKose = Instance.new("UICorner")
baslikKose.CornerRadius = UDim.new(0, 12)
baslikKose.Parent = baslik

-- ======== TP FORWARD BUTONU ========
local tpButon = Instance.new("TextButton")
tpButon.Size = UDim2.new(0.85, 0, 0, 45)
tpButon.Position = UDim2.new(0.075, 0, 0, 45)
tpButon.BackgroundColor3 = Color3.fromRGB(60, 120, 255)
tpButon.BorderSizePixel = 0
tpButon.Text = "⚡ İleri Işınlan (TP)"
tpButon.TextColor3 = Color3.new(1, 1, 1)
tpButon.TextScaled = true
tpButon.Font = Enum.Font.GothamBold
tpButon.Parent = anaFrame

local tpKose = Instance.new("UICorner")
tpKose.CornerRadius = UDim.new(0, 8)
tpKose.Parent = tpButon

-- ======== INSTANT STEAL BUTONU ========
local stealButon = Instance.new("TextButton")
stealButon.Size = UDim2.new(0.85, 0, 0, 45)
stealButon.Position = UDim2.new(0.075, 0, 0, 100)
stealButon.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
stealButon.BorderSizePixel = 0
stealButon.Text = "🫳 Anında Çal: KAPALI"
stealButon.TextColor3 = Color3.new(1, 1, 1)
stealButon.TextScaled = true
stealButon.Font = Enum.Font.GothamBold
stealButon.Parent = anaFrame

local stealKose = Instance.new("UICorner")
stealKose.CornerRadius = UDim.new(0, 8)
stealKose.Parent = stealButon

-- ======== TP FORWARD FONKSİYONU ========
local function tpIleri()
    local simdi = tick()
    if simdi - sonTPZamani < TP_BEKLEME then return end
    sonTPZamani = simdi

    karakter = oyuncu.Character
    if not karakter then return end
    insanIkisi = karakter:FindFirstChild("HumanoidRootPart")
    if not insanIkisi then return end

    -- Karakterin baktığı yönde ileriye ışınla
    local bakisYonu = insanIkisi.CFrame.LookVector
    local yeniKonum = insanIkisi.CFrame.Position + (bakisYonu * TP_MESAFE)

    -- Animasyonlu ışınlanma efekti
    local tweenBilgi = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(insanIkisi, tweenBilgi, {
        CFrame = CFrame.new(yeniKonum) * (insanIkisi.CFrame - insanIkisi.CFrame.Position)
    })
    tween:Play()

    -- Buton animasyonu
    tpButon.BackgroundColor3 = Color3.fromRGB(30, 80, 200)
    task.delay(0.3, function()
        tpButon.BackgroundColor3 = Color3.fromRGB(60, 120, 255)
    end)
end

-- ======== INSTANT STEAL FONKSİYONU ========
local function esyalariTara()
    karakter = oyuncu.Character
    if not karakter then return end
    insanIkisi = karakter:FindFirstChild("HumanoidRootPart")
    if not insanIkisi then return end

    local karakterKonumu = insanIkisi.Position

    -- Workspace içindeki tüm nesneleri tara
    for _, nesne in ipairs(workspace:GetDescendants()) do
        if nesne:IsA("BasePart") or nesne:IsA("Model") then
            local nesneKonumu

            if nesne:IsA("BasePart") then
                nesneKonumu = nesne.Position
            elseif nesne:IsA("Model") then
                local kokParca = nesne.PrimaryPart or nesne:FindFirstChildWhichIsA("BasePart")
                if kokParca then
                    nesneKonumu = kokParca.Position
                end
            end

            if nesneKonumu then
                local mesafe = (karakterKonumu - nesneKonumu).Magnitude

                -- Menzil içindeyse ve çalınabilir eşyaysa al
                if mesafe <= STEAL_MENZIL then
                    -- Oyunun kendi "collect" veya "steal" remote'unu tetikle
                    -- Steal a Brainrot'a özel RemoteEvent araması
                    local remotelar = {
                        game:GetService("ReplicatedStorage"):FindFirstChild("StealItem"),
                        game:GetService("ReplicatedStorage"):FindFirstChild("CollectItem"),
                        game:GetService("ReplicatedStorage"):FindFirstChild("PickupItem"),
                        game:GetService("ReplicatedStorage"):FindFirstChild("Steal"),
                    }

                    for _, remote in ipairs(remotelar) do
                        if remote and remote:IsA("RemoteEvent") then
                            pcall(function()
                                remote:FireServer(nesne)
                            end)
                        end
                    end

                    -- Alternatif: Touch tetikleyici
                    pcall(function()
                        local parca = nesne:IsA("BasePart") and nesne or nesne:FindFirstChildWhichIsA("BasePart")
                        if parca then
                            parca.Touched:Fire(insanIkisi)
                        end
                    end)
                end
            end
        end
    end
end

-- ======== BUTON OLAYLARI ========
tpButon.MouseButton1Click:Connect(tpIleri)
tpButon.TouchTap:Connect(tpIleri) -- Tablet desteği

stealButon.MouseButton1Click:Connect(function()
    STEAL_AKTIF = not STEAL_AKTIF
    if STEAL_AKTIF then
        stealButon.Text = "🫳 Anında Çal: AÇIK"
