local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetworkManager = require(ReplicatedStorage:WaitForChild("NetworkManager"))
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")

print("[Client] SoundManager Inicializado con éxito. Escuchando eventos...")

local Sounds = {
	RecogerBrainrot = "rbxassetid://89039284652268",
	ComprarBrainrot = "rbxassetid://79179216815955",
	DejarBrainrot   = "rbxassetid://117232405554833",
	RecibirDano     = "rbxassetid://94645092541911",
	ComprarMejora   = "rbxassetid://79179216815955",
}

NetworkManager.S2C_PlaySound.OnClientEvent:Connect(function(soundName)
	print("[Client] Orden de sonido recibida desde el servidor:", soundName)
	local soundId = Sounds[soundName]
	if not soundId then 
		warn("[Client] No se encontró el ID para el sonido:", soundName)
		return 
	end
	
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = 1
	-- SoundService es el alojamiento nativo por excelencia para audios 2D
	sound.Parent = SoundService
	
	sound:Play()
	
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
	
	-- Salvavidas para evitar fugas de memoria por si el audio no logra cargar
	Debris:AddItem(sound, 10)
end)
