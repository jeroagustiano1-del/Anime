-- TREE HUB CLIENT
-- GUI + AUTO CHOP + AUTO BUAH + AUTO JUAL + TREE ESP

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remote = RS:WaitForChild("AksiPohon")
local folderPohon = workspace:WaitForChild("Pohon")
local folderBuah = workspace:WaitForChild("Buah")

local aktif = {}
local putih = Color3.new(1,1,1)
local hitam = Color3.fromRGB(15,15,15)

local gui = Instance.new("ScreenGui")
gui.Name = "HubPohon"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function buat(kelas, props, induk)
	local o = Instance.new(kelas)
	for k,v in pairs(props) do
		o[k] = v
	end
	o.Parent = induk
	return o
end

local function tombol(teks, ukuran, posisi, induk)
	local b = buat("TextButton", {
		Text = teks,
		Size = ukuran,
		Position = posisi,
		BackgroundColor3 = hitam,
		TextColor3 = putih,
		Font = Enum.Font.GothamBold,
		TextSize = 14
	}, induk)

	buat("UICorner", {}, b)
	return b
end

local frame = buat("Frame", {
	Size = UDim2.fromOffset(220,300),
	Position = UDim2.new(0,20,0.5,-150),
	BackgroundColor3 = hitam,
	ClipsDescendants = true
},gui)

buat("UICorner",{},frame)

local garis = buat("UIStroke", {
	Thickness = 2,
	Color = putih
},frame)

local gradasi = buat("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,putih),
		ColorSequenceKeypoint.new(0.5,hitam),
		ColorSequenceKeypoint.new(1,putih)
	})
},garis)

RunService.RenderStepped:Connect(function(dt)
	gradasi.Rotation = (gradasi.Rotation + dt*90)%360
end)

local header = buat("TextLabel", {
	Size = UDim2.new(1,0,0,36),
	BackgroundTransparency = 1,
	Text = "  TREE HUB",
	TextColor3 = putih,
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	Active = true
},frame)

local btnMin = tombol("-",UDim2.fromOffset(30,28),
	UDim2.new(1,-68,0,4),frame)

local btnTutup = tombol("X",UDim2.fromOffset(30,28),
	UDim2.new(1,-34,0,4),frame)

local btnBuka = tombol("HUB",UDim2.fromOffset(56,40),
	UDim2.new(0,10,0.4,0),gui)

btnBuka.Visible = false

local kecil = false

btnMin.Activated:Connect(function()
	kecil = not kecil
	TweenService:Create(frame,TweenInfo.new(0.25),{
		Size = UDim2.fromOffset(220,kecil and 36 or 300)
	}):Play()
end)

btnTutup.Activated:Connect(function()
	frame.Visible = false
	btnBuka.Visible = true
end)

btnBuka.Activated:Connect(function()
	frame.Visible = true
	btnBuka.Visible = false
end)

-- DRAG GUI

local geser,awal,posAwal

header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch
	or i.UserInputType == Enum.UserInputType.MouseButton1 then
		geser = i
		awal = i.Position
		posAwal = frame.Position
	end
end)

UIS.InputChanged:Connect(function(i)
	if geser and (i == geser or
		i.UserInputType == Enum.UserInputType.MouseMovement) then

		local d = i.Position-awal

		frame.Position = UDim2.new(
			posAwal.X.Scale,posAwal.X.Offset+d.X,
			posAwal.Y.Scale,posAwal.Y.Offset+d.Y
		)
	end
end)

UIS.InputEnded:Connect(function(i)
	if i == geser or i.UserInputType == Enum.UserInputType.MouseButton1 then
		geser = nil
	end
end)

-- TOMBOL FITUR

local daftar = {
	"Auto Chop",
	"Instant Chop",
	"Auto Buah",
	"Auto Jual",
	"Tree ESP"
}

for n,nama in ipairs(daftar) do
	local b = tombol(
		nama..": OFF",
		UDim2.new(1,-20,0,32),
		UDim2.fromOffset(10,6+n*36),
		frame
	)

	b.Activated:Connect(function()
		aktif[nama] = not aktif[nama]

		b.Text = nama..(aktif[nama] and ": ON" or ": OFF")
		b.BackgroundColor3 = aktif[nama] and putih or hitam
		b.TextColor3 = aktif[nama] and hitam or putih
	end)
end

local btnCari = tombol(
	"Cari Pohon",
	UDim2.new(1,-20,0,32),
	UDim2.fromOffset(10,222),
	frame
)

local status = buat("TextLabel",{
	Size = UDim2.new(1,-20,0,36),
	Position = UDim2.fromOffset(10,258),
	BackgroundTransparency = 1,
	TextColor3 = putih,
	Font = Enum.Font.Gotham,
	TextSize = 13
},frame)

local function karakter()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid"),
		c and c:FindFirstChild("HumanoidRootPart")
end

local function pohonAktif(m)
	return m:GetAttribute("Aktif")
		and m:FindFirstChild("Batang")
end

local function terdekat(daftar,ambilPart)
	local _,root = karakter()
	local hasil,jarak,jumlah = nil,math.huge,0

	if not root then
		return nil,jarak,jumlah
	end

	for _,o in ipairs(daftar) do
		local p = ambilPart(o)

		if p then
			jumlah += 1
			local d = (root.Position-p.Position).Magnitude

			if d < jarak then
				hasil = o
				jarak = d
			end
		end
	end

	return hasil,jarak,jumlah
end

btnCari.Activated:Connect(function()
	local m = terdekat(folderPohon:GetChildren(),pohonAktif)
	local hum = karakter()

	if m and hum then
		hum:MoveTo(m.Batang.Position)
	end
end)

-- TREE ESP + AUTO SYSTEM

while task.wait(0.3) do

	for _,m in ipairs(folderPohon:GetChildren()) do
		local h = m:FindFirstChildOfClass("Highlight")

		if aktif["Tree ESP"] and m:GetAttribute("Aktif") then
			if not h then
				buat("Highlight",{
					FillColor = putih,
					OutlineColor = putih,
					FillTransparency = 0.7
				},m)
			end
		elseif h then
			h:Destroy()
		end
	end

	local pohon,jarak,jumlah =
		terdekat(folderPohon:GetChildren(),pohonAktif)

	status.Text = pohon
		and "Pohon: "..jumlah.." | Terdekat "..math.floor(jarak).." stud"
		or "Tidak ada pohon"

	local hum,root = karakter()

	if hum and root then

		local buah = terdekat(
			folderBuah:GetChildren(),
			function(o)
				return o:IsA("BasePart") and o
			end
		)

		if aktif["Auto Buah"] and buah then
			hum:MoveTo(buah.Position)

			if (root.Position-buah.Position).Magnitude <= 12 then
				remote:FireServer("Ambil",buah)
			end

		elseif aktif["Auto Chop"] and pohon then

			local p = pohon.Batang.Position

			if (Vector3.new(p.X,root.Position.Y,p.Z)-root.Position).Magnitude > 8 then
				hum:MoveTo(p)
			else
				remote:FireServer(
					"Tebang",
					pohon,
					aktif["Instant Chop"]
				)
			end
		end

		if aktif["Auto Jual"] then
			remote:FireServer("Jual")
		end
	end
end
