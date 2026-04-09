local ZombieZoneData = {
	ZonaCementerio = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio"),

		-- Configuración de dificultad y cantidad
		MaxZombies = 5,
		Speed = { Min = 8, Max = 14 }, -- Velocidad al caminar
		ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir

		-- Configuración de visión
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Referencia a la plantilla del zombi
		ZombieTemplate = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate")
	}
}
	-- Si en el futuro quieres otra zona, solo agregas otra tabla aquí separada por un
return ZombieZoneData