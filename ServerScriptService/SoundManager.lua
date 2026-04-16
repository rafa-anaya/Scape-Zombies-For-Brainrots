local SoundManager = {}
local Debris = game:GetService("Debris")

-- ¡Aquí es donde administrarás todos los IDs en el futuro!
SoundManager.Sounds = {
	RecogerBrainrot = "rbxassetid://000000000",
	ComprarBrainrot = "rbxassetid://000000000",
	DejarBrainrot   = "rbxassetid://000000000",
	RecibirDano     = "rbxassetid://000000000",
	ComprarMejora   = "rbxassetid://000000000",
}

-- Función global para reproducir sonido a un SOLO jugador de forma local (2D)
function SoundManager:PlayLocalSound(soundName, player)
	local soundId = self.Sounds[soundName]
	
	-- Validamos que el ID exista y que el jugador siga conectado y tenga GUI
	if not soundId or not player or not player:FindFirstChild("PlayerGui") then return end
	
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	
	-- Al colocarlo en PlayerGui, el servidor fuerza que solo ese cliente lo escuche
	sound.Parent = player.PlayerGui 
	sound:Play()
	
	Debris:AddItem(sound, sound.TimeLength > 0 and sound.TimeLength + 1 or 5)
end

return SoundManager
