-- PlayerStatsManager.server.lua
-- PlayerStatsManager (Server)
local Players = game:GetService("Players")

local VELOCIDAD_BASE = 16
local SALTO_BASE = 7.2

-- Función pura para inyectar físicas
local function sincronizarFisicas(player, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.UseJumpPower = false -- Forzamos el uso de JumpHeight (estándar moderno)

		local velExtra = player:GetAttribute("VelocidadExtra") or 0
		local saltoExtra = player:GetAttribute("SaltoExtra") or 0

		humanoid.WalkSpeed = VELOCIDAD_BASE + velExtra
		humanoid.JumpHeight = SALTO_BASE + saltoExtra
	end
end

-- Gestión del ciclo de vida
Players.PlayerAdded:Connect(function(player)
	-- 1. Inicialización de Estado Base (Fallback si no hay datos guardados)
	if not player:GetAttribute("VelocidadExtra") then player:SetAttribute("VelocidadExtra", 0) end
	if not player:GetAttribute("SaltoExtra") then player:SetAttribute("SaltoExtra", 0) end
	if not player:GetAttribute("CargaMaxima") then player:SetAttribute("CargaMaxima", 1) end

	-- 2. Observer: Escuchar mutaciones de estado en tiempo real
	player.AttributeChanged:Connect(function(nombreAtributo)
		if nombreAtributo == "VelocidadExtra" or nombreAtributo == "SaltoExtra" then
			if player.Character then
				sincronizarFisicas(player, player.Character)
			end
		end
	end)

	-- 3. Respawn Handler: Reaplicar stats cuando el avatar se regenera
	player.CharacterAdded:Connect(function(character)
		-- Yield de 1 frame para asegurar que el Humanoid está instanciado en el DataModel
		task.wait() 
		sincronizarFisicas(player, character)
	end)
end)
