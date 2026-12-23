-- TREE HUB LOADER
-- Game milik sendiri

local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local function cariScript(parent, nama)
	return parent:FindFirstChild(nama)
end

local server = cariScript(
	ServerScriptService,
	"TreeSystem"
)

local clientFolder = StarterPlayer:WaitForChild("StarterPlayerScripts")

local client = cariScript(
	clientFolder,
	"TreeHub"
)

if not server then
	warn("[TREE HUB] TreeSystem belum dipasang!")
	return
end

if not client then
	warn("[TREE HUB] TreeHub belum dipasang!")
	return
end

print("[TREE HUB] Sistem berhasil ditemukan!")
