local ZombieZoneData = {
	ZonaCementerio = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 8, Max = 14 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 10, Max = 16 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	}
}

return ZombieZoneData