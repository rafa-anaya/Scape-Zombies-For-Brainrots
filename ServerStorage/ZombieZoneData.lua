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
				MaxZombies = 3,
				Speed = { Min = 5, Max = 9 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 2,
				Speed = { Min = 6, Max = 10 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},

	ZonaCementerio1 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio1"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 3,
				Speed = { Min = 7, Max = 11 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 8, Max = 12 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},

	ZonaCementerio2 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio2"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 10, Max = 14 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 11, Max = 15 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},

	ZonaCementerio3 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio3"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 13, Max = 17 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 14, Max = 18 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},
	ZonaCementerio4 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio4"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 16, Max = 20 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 17, Max = 21 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},
	ZonaCementerio5 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio5"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 19, Max = 23 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 20, Max = 24 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},
	ZonaCementerio6 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio6"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 21, Max = 26 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 22, Max = 27 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},
	ZonaCementerio7 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio7"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 24, Max = 29 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 25, Max = 30 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},
	ZonaCementerio8 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio8"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 26, Max = 32 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 27, Max = 33 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	},
	ZonaCementerio9 = {
		-- Referencia al bloque delimitador que creamos en Workspace
		AreaPart = workspace.ZombieZones:WaitForChild("ZonaCementerio9"),

		-- Configuración de visión general para la zona
		VisionRadius = 50, -- Distancia en studs
		FOV = 90, -- Ángulo de visión en grados

		-- Lista de zombis que spawnean en esta zona
		Zombies = {
			ZombiNormal = {
				Template = game:GetService("ServerStorage"):WaitForChild("ZombieTemplate"),
				MaxZombies = 5,
				Speed = { Min = 29, Max = 36 }, -- Velocidad al caminar
				ChaseSpeedMultiplier = 1.8, -- Qué tan rápido corre al perseguir
				AnimType = "Dual"
			},
			ZombieHead = {
				Template = game:GetService("ServerStorage"):WaitForChild("zombie_head_npc"),
				MaxZombies = 3,
				Speed = { Min = 30, Max = 37 }, -- Un poco más rápido o igual
				ChaseSpeedMultiplier = 1.5,
				AnimType = "Single",
				SingleAnimName = "zombie_head_default",
				FloatHeight = 4.5 -- Altura a la que flota del suelo
			}
		}
	}
}

return ZombieZoneData