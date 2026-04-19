local ZonasDatabase = {
	-- El nombre entre corchetes DEBE coincidir con el nombre del Part invisible en Workspace > SpawnZones
	["Zona_Tier1"] = {
		FrecuenciaSpawn = 3, -- Aparece uno cada 3 segundos
		MaxActivos = 10     -- Máximo 10 objetos tirados a la vez en este rectángulo
	},

	["Zona_Tier2"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},
	
	["Zona_Tier3"] = {
		FrecuenciaSpawn = 3, -- Aparece uno cada 3 segundos
		MaxActivos = 10     -- Máximo 10 objetos tirados a la vez en este rectángulo
	},

	["Zona_Tier4"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},
	
	["Zona_Tier5"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},

	["Zona_Tier6"] = {
		FrecuenciaSpawn = 3, -- Aparece uno cada 3 segundos
		MaxActivos = 10     -- Máximo 10 objetos tirados a la vez en este rectángulo
	},

	["Zona_Tier7"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},
	
	["Zona_Tier8"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},

	["Zona_Tier9"] = {
		FrecuenciaSpawn = 3, -- Aparece uno cada 3 segundos
		MaxActivos = 10     -- Máximo 10 objetos tirados a la vez en este rectángulo
	},

	["Zona_Tier10"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},

	["Zona_Tier11"] = {
		FrecuenciaSpawn = 5, 
		MaxActivos = 8     
	},

	["Zona_Tier12"] = {
		FrecuenciaSpawn = 3, -- Aparece uno cada 3 segundos
		MaxActivos = 10     -- Máximo 10 objetos tirados a la vez en este rectángulo
	},

}

-- Fallback dinámico genérico para zonas de Tier altas que no se configuren explícitamente
setmetatable(ZonasDatabase, {
	__index = function(table, key)
		return {
			FrecuenciaSpawn = 5,
			MaxActivos = 8
		}
	end
})

return ZonasDatabase