local ZonasDatabase = {

	-- El nombre entre corchetes DEBE coincidir con el nombre del Part invisible en Workspace > SpawnZones
	["Zona_Tier1"] = {
		FrecuenciaSpawn = 3, -- Aparece uno cada 3 segundos
		MaxActivos = 10,     -- Máximo 10 objetos tirados a la vez en este rectángulo

		-- La Ruleta de Probabilidades (Sistema de Pesos)
		LootTable = {
			["Cocky"] = 100, -- Muy común (Peso 100)
			["Milk"] = 5  -- Muy raro en esta zona (Peso 5)
		}
	},

	-- Ejemplo de una segunda zona (Para cuando la crees en el mapa)
	["Zona_Tier2"] = {
		FrecuenciaSpawn = 8, 
		MaxActivos = 5,     

		LootTable = {
			["Brainrots_Chimpansini_Bananini"] = 30,  -- Menos común
			["Brainrots_strawberry_elephant (1)"] = 80 -- Muy común en esta zona peligrosa
		}
	}
}

return ZonasDatabase