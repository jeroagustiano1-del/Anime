local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local remote = RS:FindFirstChild("AksiPohon") or Instance.new("RemoteEvent")
remote.Name = "AksiPohon"
remote.Parent = RS

local folderPohon = workspace:FindFirstChild("Pohon") or Instance.new("Folder")
folderPohon.Name = "Pohon"
folderPohon.Parent = workspace

local folderBuah = workspace:FindFirstChild("Buah") or Instance.new("Folder")
folderBuah.Name = "Buah"
folderBuah.Parent = workspace

local HP_MAX, HARGA_BUAH, JARAK = 5, 10, 14
local cooldown = {}

local function bolehInstant(player)
	return true
end

local function part(nama, ukuran, posisi, warna, induk)
	local p = Instance.new("Part")
	p.Name = nama
	p.Size = ukuran
	p.Position = posisi
	p.Color = warna
	p.Anchored = true
	p.Parent = induk
	return p
end

if #folderPohon:GetChildren() == 0 then
	for i = 1, 6 do
		local m = Instance.new("Model")
		m.Name = "Pohon" .. i

		local x = -50 + i * 15

		local batang = part("Batang", Vector3.new(3,10,3),
			Vector3.new(x,5,-30), Color3.fromRGB(110,75,45), m)

		local daun = part("Daun", Vector3.new(9,7,9),
			Vector3.new(x,13,-30), Color3.fromRGB(60,140,60), m)

		daun.CanCollide = false
		m.PrimaryPart = batang
		m:SetAttribute("HP", HP_MAX)
		m:SetAttribute("Aktif", true)
		m.Parent = folderPohon
	end
end

local function setPohon(m, aktif)
	m:SetAttribute("Aktif", aktif)
	m.Batang.Transparency = aktif and 0 or 1
	m.Daun.Transparency = aktif and 0 or 1
	m.Batang.CanCollide = aktif
end

Players.PlayerAdded:Connect(function(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player

	for _, nama in ipairs({"Coins","Buah"}) do
		local v = Instance.new("IntValue")
		v.Name = nama
		v.Parent = ls
	end
end)

Players.PlayerRemoving:Connect(function(player)
	cooldown[player] = nil
end)

remote.OnServerEvent:Connect(function(player, aksi, target, instant)
	local ls = player:FindFirstChild("leaderstats")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

	if not ls or not root then return end

	if aksi == "Jual" then
		if ls.Buah.Value <= 0 then return end
		ls.Coins.Value += ls.Buah.Value * HARGA_BUAH
		ls.Buah.Value = 0
		return
	end

	if typeof(target) ~= "Instance" then return end

	if aksi == "Ambil" and target.Parent == folderBuah then
		if target:IsA("BasePart") and
			(root.Position-target.Position).Magnitude <= JARAK then
			target:Destroy()
			ls.Buah.Value += 1
		end

	elseif aksi == "Tebang" and target.Parent == folderPohon then
		if not target:GetAttribute("Aktif") then return end

		local batang = target:FindFirstChild("Batang")
		if not batang then return end

		local selisih = root.Position - batang.Position

		if Vector3.new(selisih.X,0,selisih.Z).Magnitude > JARAK then return end

		if os.clock() - (cooldown[player] or 0) < 0.4 then return end
		cooldown[player] = os.clock()

		local damage = instant == true and bolehInstant(player) and HP_MAX or 1

		target:SetAttribute("HP", target:GetAttribute("HP") - damage)

		if target:GetAttribute("HP") > 0 then return end

		setPohon(target, false)

		for i = 1, 3 do
			local buah = part("Apel", Vector3.new(1.5,1.5,1.5),
				Vector3.new(batang.Position.X-6+i*3,1,batang.Position.Z+5),
				Color3.fromRGB(220,50,50),folderBuah)

			buah.Shape = Enum.PartType.Ball
			buah.CanCollide = false
		end

		task.delay(10,function()
			if target.Parent then
				target:SetAttribute("HP",HP_MAX)
				setPohon(target,true)
			end
		end)
	end
end)
