-- ZombieController.server.lua
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local EventoAtaqueZombie = ServerStorage:WaitForChild("EventoAtaqueZombie")

-- Configuración de Combate Zombie
local DISTANCIA_ATAQUE = 3.5 -- A cuántos studs de distancia el zombi puede golpear
local COOLDOWN_ATAQUE = 1.5 -- Segundos que tarda el zombi entre cada golpe
local DISTANCIA_ATAQUE_INDIRECTO = 2.5
local DISTANCIA_ATAQUE_INDIRECTO_SQ = DISTANCIA_ATAQUE_INDIRECTO * DISTANCIA_ATAQUE_INDIRECTO


-- Importar los datos de las zonas
local ZoneData = require(ServerStorage:WaitForChild("ZombieZoneData"))

-- Tabla maestra para guardar la información de todos los zombis activos
local activeZombies = {}
local REFERENCE_WALK_SPEED = 3

-- RaycastParams compartido (se crea UNA sola vez, se reutiliza)
local sharedRaycastParams = RaycastParams.new()
sharedRaycastParams.FilterType = Enum.RaycastFilterType.Exclude

------------------------------------------------------
-- FUNCIONES AUXILIARES
------------------------------------------------------

-- Verifica si un punto en el espacio está dentro de los límites de un Part (Rectángulo)
local function IsPointInZone(point, zonePart)
	local offset = zonePart.CFrame:PointToObjectSpace(point)
	local size = zonePart.Size
	-- Verificamos si el punto está dentro de los límites X y Z del bloque
	return math.abs(offset.X) <= size.X/2 and math.abs(offset.Z) <= size.Z/2
end

-- Calcula un punto aleatorio dentro del rectángulo de la zona
local function GetRandomPointInZone(zonePart)
	local size = zonePart.Size
	-- Genera números aleatorios entre -0.5 y 0.5 multiplicados por el tamaño
	local randomX = (math.random() - 0.5) * size.X
	local randomZ = (math.random() - 0.5) * size.Z

	-- Usa CFrame para considerar la rotación de la zona en el mundo
	local randomPointCFrame = zonePart.CFrame * CFrame.new(randomX, 0, randomZ)
	return randomPointCFrame.Position
end

-- Lógica de visión (Producto Punto + Distancia + Raycast)
local function CanSeePlayer(zombieData, character)
	local playerRoot = character:FindFirstChild("HumanoidRootPart")
	if not playerRoot then return false end

	local zombieRoot = zombieData.RootPart
	local vectorToPlayer = playerRoot.Position - zombieRoot.Position
	local distance = vectorToPlayer.Magnitude

	-- 1. Chequeo de Distancia
	if distance > zombieData.Config.VisionRadius then return false end

	-- 2. Chequeo de Ángulo (Campo de Visión)
	local directionToPlayer = vectorToPlayer.Unit
	local zombieLookVector = zombieRoot.CFrame.LookVector
	local dotProduct = zombieLookVector:Dot(directionToPlayer)

	if dotProduct < math.cos(math.rad(zombieData.Config.FOV / 2)) then
		return false -- El jugador está fuera del cono visual
	end

	-- 3. Raycast (Para que no vean a través de paredes)
	sharedRaycastParams.FilterDescendantsInstances = {zombieData.Model}

	local result = workspace:Raycast(zombieRoot.Position, directionToPlayer * distance, sharedRaycastParams)

	-- Si el rayo golpea algo que pertenece al jugador, lo está viendo
	if result and result.Instance:IsDescendantOf(character) then
		return true
	end

	return false
end

-- Busca al jugador más cercano que esté dentro de la visión
local function FindVisibleTarget(zombieData, cachedPlayers)
	local closestPlayer = nil
	local shortestDistance = math.huge

	for _, player in ipairs(cachedPlayers) do
		local character = player.Character
		if character and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0 then
			if CanSeePlayer(zombieData, character) then
				local distance = (character.HumanoidRootPart.Position - zombieData.RootPart.Position).Magnitude
				if distance < shortestDistance then
					shortestDistance = distance
					closestPlayer = character
				end
			end
		end
	end
	return closestPlayer
end

------------------------------------------------------
-- LÓGICA DE SPAWN Y ANIMACIONES
------------------------------------------------------

local function SpawnZombie(zoneName, zoneConfig, mobConfig)
	local zombieModel = mobConfig.Template:Clone()
	local humanoid = zombieModel:WaitForChild("Humanoid")
	local rootPart = zombieModel:WaitForChild("HumanoidRootPart")
	local animator = humanoid:WaitForChild("Animator")

	

	-- Optimización: Deshabilitar estados de natación, vuelo, etc.
	local statesToDisable = {
		Enum.HumanoidStateType.Climbing,
		Enum.HumanoidStateType.FallingDown,
		Enum.HumanoidStateType.Flying,
		Enum.HumanoidStateType.Swimming,
		Enum.HumanoidStateType.GettingUp
	}
	for _, state in ipairs(statesToDisable) do
		humanoid:SetStateEnabled(state, false)
	end

	if mobConfig.FloatHeight then
		humanoid.HipHeight = mobConfig.FloatHeight
	end

	-- Posicionar el zombi aleatoriamente en la zona
	local spawnPos = GetRandomPointInZone(zoneConfig.AreaPart)
	-- Se añade un poco a la Y según el HipHeight para que no se atore ni salga volando
	local yOffset = 3
	if mobConfig.FloatHeight then
		yOffset = mobConfig.FloatHeight + 2
	end
	zombieModel:SetPrimaryPartCFrame(CFrame.new(spawnPos + Vector3.new(0, yOffset, 0))) 
	zombieModel.Parent = workspace
	
	-- FIX DE LAG: El servidor toma control total de las físicas
	rootPart:SetNetworkOwner(nil) 

	-- Cargar animaciones
	local idleTrack, walkTrack, mainTrack
	
	if mobConfig.AnimType == "Dual" then
		idleTrack = animator:LoadAnimation(zombieModel:WaitForChild("IdleAnim"))
		walkTrack = animator:LoadAnimation(zombieModel:WaitForChild("WalkAnim"))
		idleTrack:Play() -- Inicia en Idle
	elseif mobConfig.AnimType == "Single" then
		mainTrack = animator:LoadAnimation(zombieModel:WaitForChild(mobConfig.SingleAnimName))
		mainTrack:Play()
	end

	-- Determinar velocidad base aleatoria para este zombi específico
	local baseSpeed = math.random(mobConfig.Speed.Min, mobConfig.Speed.Max)
	humanoid.WalkSpeed = baseSpeed

	-- Registrar en la tabla maestra
	table.insert(activeZombies, {
		Model = zombieModel,
		Humanoid = humanoid,
		RootPart = rootPart,
		IdleTrack = idleTrack,
		WalkTrack = walkTrack,
		MainTrack = mainTrack,
		State = "Idle", -- Estados: Idle, Walk, Chase
		Config = zoneConfig,
		MobConfig = mobConfig,
		BaseSpeed = baseSpeed,
		WalkTarget = nil,
		StateTimer = tick(),
		TargetCharacter = nil,
		UltimoAtaque = 0 -- <--- NUEVA LÍNEA AÑADIDA
	})
end

------------------------------------------------------
-- (MÁQUINA DE ESTADOS)
------------------------------------------------------

-- Esta función evalúa a un zombi y decide qué debe hacer
local function UpdateZombieLogic(zombieData, currentTime, cachedPlayers)
	if not zombieData.Model.Parent or zombieData.Humanoid.Health <= 0 then return end
	
	-- =========================================================================
	-- LÓGICA UNIVERSAL DE ATAQUE (Ignora el estado y el campo de visión)
	-- =========================================================================
	if currentTime - zombieData.UltimoAtaque >= COOLDOWN_ATAQUE then
		-- Revisamos a todos los jugadores del servidor (lista cacheada)
		for _, player in ipairs(cachedPlayers) do
			local character = player.Character
			if character and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0 then
				local playerRoot = character:FindFirstChild("HumanoidRootPart")
				if playerRoot then
					local posZombie = zombieData.RootPart.Position
					local posJugador = playerRoot.Position

					-- Distancia XZ con aritmética pura (sin crear Vector3, sin raíz cuadrada)
					local dx = posZombie.X - posJugador.X
					local dz = posZombie.Z - posJugador.Z
					local distSq = dx * dx + dz * dz

					-- Comparamos contra el cuadrado de la distancia (evitamos sqrt)
					if distSq <= DISTANCIA_ATAQUE_INDIRECTO_SQ then
						zombieData.UltimoAtaque = currentTime
						-- Disparamos el evento pasando el character del jugador
						EventoAtaqueZombie:Fire(character)
						break -- Evita golpear a varios jugadores en el mismo milisegundo
					end
				end
			end
		end
	end
	-- =========================================================================

	local targetPlayer = FindVisibleTarget(zombieData, cachedPlayers)

	local isTargetInArea = false
	if targetPlayer then
		isTargetInArea = IsPointInZone(targetPlayer.PrimaryPart.Position, zombieData.Config.AreaPart)
	end

	if targetPlayer and isTargetInArea then
		-- ESTADO: CHASE (Persecución)
		if zombieData.State ~= "Chase" then
			zombieData.State = "Chase"
			if zombieData.MobConfig.AnimType == "Dual" then
				zombieData.IdleTrack:Stop()
				if not zombieData.WalkTrack.IsPlaying then zombieData.WalkTrack:Play() end
			end
			
			-- 1. Actualizamos la velocidad de movimiento físico
			zombieData.Humanoid.WalkSpeed = zombieData.BaseSpeed * zombieData.MobConfig.ChaseSpeedMultiplier

			-- 2. SINCRONIZAMOS LA ANIMACIÓN (La magia ocurre aquí)
			local animSpeedRatio = zombieData.Humanoid.WalkSpeed / REFERENCE_WALK_SPEED
			if zombieData.MobConfig.AnimType == "Dual" then
				zombieData.WalkTrack:AdjustSpeed(animSpeedRatio)
			elseif zombieData.MobConfig.AnimType == "Single" then
				zombieData.MainTrack:AdjustSpeed(animSpeedRatio)
			end
		end

		zombieData.TargetCharacter = targetPlayer
		zombieData.Humanoid:MoveTo(targetPlayer.PrimaryPart.Position)

	else
		-- No hay jugador a la vista, o salió del área.
		if zombieData.State == "Chase" then
			zombieData.State = "Idle"
			if zombieData.MobConfig.AnimType == "Dual" then
				zombieData.WalkTrack:Stop()
				zombieData.IdleTrack:Play()
			elseif zombieData.MobConfig.AnimType == "Single" then
				zombieData.MainTrack:AdjustSpeed(zombieData.BaseSpeed / REFERENCE_WALK_SPEED)
			end
			zombieData.Humanoid.WalkSpeed = zombieData.BaseSpeed
			zombieData.StateTimer = currentTime
			zombieData.TargetCharacter = nil
			zombieData.Humanoid:MoveTo(zombieData.RootPart.Position) 
		end

		if zombieData.State == "Idle" then
			if currentTime - zombieData.StateTimer > math.random(2, 4) then
				zombieData.State = "Walk"
				
				if zombieData.MobConfig.AnimType == "Dual" then
					zombieData.IdleTrack:Stop()
					zombieData.WalkTrack:Play()
					-- SINCRONIZAMOS LA ANIMACIÓN PARA CAMINAR NORMAL
					local animSpeedRatio = zombieData.BaseSpeed / REFERENCE_WALK_SPEED
					zombieData.WalkTrack:AdjustSpeed(animSpeedRatio)
				elseif zombieData.MobConfig.AnimType == "Single" then
					local animSpeedRatio = zombieData.BaseSpeed / REFERENCE_WALK_SPEED
					zombieData.MainTrack:AdjustSpeed(animSpeedRatio)
				end

				zombieData.WalkTarget = GetRandomPointInZone(zombieData.Config.AreaPart)
				zombieData.Humanoid:MoveTo(zombieData.WalkTarget)
			end

		elseif zombieData.State == "Walk" then
			local distanceToTarget = (zombieData.RootPart.Position - zombieData.WalkTarget).Magnitude

			if distanceToTarget < 3 or (currentTime - zombieData.StateTimer > 10) then
				zombieData.State = "Idle"
				if zombieData.MobConfig.AnimType == "Dual" then
					zombieData.WalkTrack:Stop()
					zombieData.IdleTrack:Play()
				elseif zombieData.MobConfig.AnimType == "Single" then
					zombieData.MainTrack:AdjustSpeed(zombieData.BaseSpeed / REFERENCE_WALK_SPEED)
				end
				zombieData.StateTimer = currentTime
			end
		end
	end
end

------------------------------------------------------
-- INICIALIZACIÓN Y BUCLE PRINCIPAL
------------------------------------------------------

-- 1. Spawnear a los zombis según la configuración
for zoneName, config in pairs(ZoneData) do
	if config.Zombies then
		for zombieKey, mobConfig in pairs(config.Zombies) do
			for i = 1, mobConfig.MaxZombies do
				SpawnZombie(zoneName, config, mobConfig)
				task.wait(0.1) -- Pequeña pausa para no saturar el servidor al crear muchos a la vez
			end
		end
	end
end

-- 2. Bucle infinito del "Cerebro" (Se ejecuta 10 veces por segundo)
task.spawn(function()
	while task.wait(0.1) do
		-- Cachear valores que no cambian durante este ciclo
		local currentTime = tick()
		local cachedPlayers = Players:GetPlayers()

		local n = #activeZombies
		local i = 1
		while i <= n do
			local zombieData = activeZombies[i]

			if zombieData.Model.Parent and zombieData.Humanoid.Health > 0 then
				UpdateZombieLogic(zombieData, currentTime, cachedPlayers)
				i = i + 1
			else
				-- Swap-and-pop: O(1) en lugar de O(n)
				activeZombies[i] = activeZombies[n]
				activeZombies[n] = nil
				n = n - 1
			end
		end
	end
end)