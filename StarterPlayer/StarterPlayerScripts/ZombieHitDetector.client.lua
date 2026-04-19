local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NetworkManager = require(ReplicatedStorage:WaitForChild("NetworkManager"))
local localPlayer = Players.LocalPlayer

local PLAYER_RADIUS = 3.5
local CHECK_INTERVAL = 0.1 -- Se evalúa 10 veces por segundo
local lastCheck = 0

RunService.Heartbeat:Connect(function(dt)
	lastCheck += dt
	if lastCheck >= CHECK_INTERVAL then
		lastCheck = 0
		
		local character = localPlayer.Character
		if not character or not character:FindFirstChild("HumanoidRootPart") or character.Humanoid.Health <= 0 then return end
		
		local hrp = character.HumanoidRootPart
		
		-- Escaneo espacial para verificar contacto íntimo con NPCs
		local overlap = workspace:GetPartBoundsInRadius(hrp.Position, PLAYER_RADIUS)
		
		for _, part in ipairs(overlap) do
			local model = part:FindFirstAncestorOfClass("Model")
			if model and model ~= character and model:FindFirstChild("Humanoid") then
				-- Confirmar que no sea un jugador, asumiendo que es un NPC Zombie
				if not Players:GetPlayerFromCharacter(model) then
					-- Detectado colisión con Zombie NPC en el cliente. Notificamos al servidor:
					NetworkManager.C2S_ZombieAttack:FireServer(model)
				end
			end
		end
	end
end)
