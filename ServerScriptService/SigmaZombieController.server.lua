-- SigmaZombieController.server.lua
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local NetworkManager = require(ReplicatedStorage:WaitForChild("NetworkManager"))
local ZoneData = require(ServerStorage:WaitForChild("ZombieZoneData"))
local Evt_SpawnSigma = ReplicatedStorage:WaitForChild("Evt_SpawnSigma")

local ACTIVE_SIGMA_ZOMBIES = {}

-- Obtener el Template del zombie: 
-- Asumimos que se crea un "SigmaZombieTemplate" en ServerStorage, 
-- si no existe, usaremos el "ZombieTemplate" genérico.
local template = ServerStorage:FindFirstChild("SigmaZombieTemplate") or ServerStorage:WaitForChild("ZombieTemplate")

local SIGMA_BASE_SPEED = 24
local SIGMA_LIFETIME = 600 -- 10 minutos
local REQUIRED_HITS_TO_DESPAWN = 3

------------------------------------------------------
-- FUNCIONES AUXILIARES DE ZONAS
------------------------------------------------------
local function IsPointInZone(point, zonePart)
	local offset = zonePart.CFrame:PointToObjectSpace(point)
	local size = zonePart.Size
	return math.abs(offset.X) <= size.X/2 and math.abs(offset.Z) <= size.Z/2
end

local function GetRandomPointInZone(zonePart)
	local size = zonePart.Size
	local randomX = (math.random() - 0.5) * size.X
	local randomZ = (math.random() - 0.5) * size.Z
	local randomPointCFrame = zonePart.CFrame * CFrame.new(randomX, 0, randomZ)
	return randomPointCFrame.Position
end

local function IsValidTarget(player, zonePart)
	local character = player.Character
	if not character then return false end
	local root = character:FindFirstChild("HumanoidRootPart")
	local hum = character:FindFirstChild("Humanoid")
	if not root or not hum or hum.Health <= 0 then return false end
	if zonePart and not IsPointInZone(root.Position, zonePart) then return false end
	return true
end

local function getPopulatedZones()
	local activePlayers = Players:GetPlayers()
	local zoneCounts = {}

	for zoneName, config in pairs(ZoneData) do
		local count = 0
		for _, player in ipairs(activePlayers) do
			if IsValidTarget(player, config.AreaPart) then
				count = count + 1
			end
		end
		-- Se añade RandomSort para desempatar aleatoriamente si tienen la misma cantidad (ej. 0 == 0)
		table.insert(zoneCounts, {Name = zoneName, Part = config.AreaPart, Count = count, RandomSort = math.random()})
	end

	table.sort(zoneCounts, function(a, b) 
		if a.Count == b.Count then
			return a.RandomSort > b.RandomSort
		end
		return a.Count > b.Count 
	end)
	return zoneCounts
end

local function getTargetInZone(zonePart)
	local activePlayers = Players:GetPlayers()
	local closestPlayer = nil
	local closestDist = math.huge

	for _, player in ipairs(activePlayers) do
		if IsValidTarget(player, zonePart) then
			local root = player.Character.HumanoidRootPart
			-- Usamos distancia sin raycast (ve todo en su zona territorial)
			local dist = (root.Position - zonePart.Position).Magnitude
			if dist < closestDist then
				closestDist = dist
				closestPlayer = player.Character
			end
		end
	end
	return closestPlayer
end

------------------------------------------------------
-- LÓGICA DE SPAWN Y DESTRUCCIÓN
------------------------------------------------------
local function DespawnSigma(zombieData)
	zombieData.Model:Destroy()
	zombieData.IsActive = false
end

local function TeleportSigmaToBestZone(zombieData)
	local populatedZones = getPopulatedZones()
	local bestZone = populatedZones[1]
	
	if bestZone and bestZone.Count > 0 then
		zombieData.CurrentZonePart = bestZone.Part
		local spawnPos = GetRandomPointInZone(bestZone.Part)
		zombieData.Model:SetPrimaryPartCFrame(CFrame.new(spawnPos + Vector3.new(0, 4, 0)))
	end
end

local function SpawnSigmaZombie(zonePart)
	local zombieModel = template:Clone()
	zombieModel.Name = "SigmaZombie_" .. math.random(1000, 9999)
	
	-- Se usa FindFirstChild evitando Infinite Yield en clones (ya que si no está al clonar, nunca estará)
	local humanoid = zombieModel:FindFirstChildOfClass("Humanoid") or zombieModel:WaitForChild("Humanoid", 3)
	local rootPart = zombieModel.PrimaryPart or zombieModel:FindFirstChild("HumanoidRootPart") or zombieModel:FindFirstChild("Torso") or zombieModel:FindFirstChild("UpperTorso") or zombieModel:FindFirstChild("Head")

	if not humanoid or not rootPart then
		warn("ERROR EN SIGMA ZOMBIE: El modelo " .. template.Name .. " no tiene Humanoid o RootPart válido.")
		zombieModel:Destroy()
		return
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	-- Forzar que la pieza encontrada sea el PrimaryPart para evitar crasheos con SetPrimaryPartCFrame
	zombieModel.PrimaryPart = rootPart

	humanoid.WalkSpeed = SIGMA_BASE_SPEED

	-- Optimización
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

	local spawnPos = GetRandomPointInZone(zonePart)
	zombieModel:SetPrimaryPartCFrame(CFrame.new(spawnPos + Vector3.new(0, 4, 0))) 
	zombieModel.Parent = workspace
	
	rootPart:SetNetworkOwner(nil)

	-- Animaciones Duel
	local idleTrack, walkTrack
	local hasAnim = false
	if zombieModel:FindFirstChild("Sigma_Idle") and zombieModel:FindFirstChild("Sigma_Walk") then
		idleTrack = animator:LoadAnimation(zombieModel["Sigma_Idle"])
		walkTrack = animator:LoadAnimation(zombieModel["Sigma_Walk"])
		idleTrack:Play()
		hasAnim = true
	elseif zombieModel:FindFirstChild("IdleAnim") and zombieModel:FindFirstChild("WalkAnim") then
		idleTrack = animator:LoadAnimation(zombieModel["IdleAnim"])
		walkTrack = animator:LoadAnimation(zombieModel["WalkAnim"])
		idleTrack:Play()
		hasAnim = true
	end
	
	local newSigma = {
		Model = zombieModel,
		Humanoid = humanoid,
		RootPart = rootPart,
		IdleTrack = idleTrack,
		WalkTrack = walkTrack,
		HasAnim = hasAnim,
		SpawnTime = tick(),
		Hits = 0,
		Target = nil,
		CurrentZonePart = zonePart,
		IsActive = true
	}
	
	table.insert(ACTIVE_SIGMA_ZOMBIES, newSigma)
end

Evt_SpawnSigma.Event:Connect(function(buyerName)
	-- Al comprar, se spawnean 3 zombis
	local populatedZones = getPopulatedZones()
	
	for i = 1, 3 do
		-- Intentamos distribuirlos en las zonas.
		-- Si solo hay 1 zona activa, se usarán los 3 en la misma.
		local zoneData = populatedZones[((i - 1) % #populatedZones) + 1]
		if zoneData then
			SpawnSigmaZombie(zoneData.Part)
		end
	end
end)

------------------------------------------------------
-- CONTEO DE ATAQUES (HIT DETECTOR)
------------------------------------------------------
NetworkManager.C2S_ZombieAttack.OnServerEvent:Connect(function(victimPlayer, zombieModel)
	if not zombieModel then return end
	
	for _, sigma in ipairs(ACTIVE_SIGMA_ZOMBIES) do
		if sigma.IsActive and sigma.Model == zombieModel then
			sigma.Hits = sigma.Hits + 1
			-- Si superan los hitos, se destruyen
			if sigma.Hits >= REQUIRED_HITS_TO_DESPAWN then
				DespawnSigma(sigma)
			end
			-- Soltó al target, hay que buscar otro inmediatamente
			sigma.Target = nil
			break
		end
	end
end)

------------------------------------------------------
-- LOOP IA FOCALIZADA
------------------------------------------------------
task.spawn(function()
	while task.wait(0.1) do
		local currentTime = tick()
		local i = 1
		local n = #ACTIVE_SIGMA_ZOMBIES
		
		while i <= n do
			local sigma = ACTIVE_SIGMA_ZOMBIES[i]
			
			if not sigma.IsActive or not sigma.Model.Parent or sigma.Humanoid.Health <= 0 then
				if sigma.Model.Parent then sigma.Model:Destroy() end
				ACTIVE_SIGMA_ZOMBIES[i] = ACTIVE_SIGMA_ZOMBIES[n]
				ACTIVE_SIGMA_ZOMBIES[n] = nil
				n = n - 1
				continue
			end
			
			-- Chequeo de tiempo de vida (10 minutos max)
			if currentTime - sigma.SpawnTime > SIGMA_LIFETIME then
				DespawnSigma(sigma)
				continue
			end
			
			-- Evaluar Target
			local currentTargetValid = false
			if sigma.Target and sigma.Target.Parent and sigma.Target:FindFirstChild("Humanoid") and sigma.Target.Humanoid.Health > 0 then
				if IsPointInZone(sigma.Target.HumanoidRootPart.Position, sigma.CurrentZonePart) then
					currentTargetValid = true
				end
			end
			
			-- Si el target no es válido o escapó de la zona, buscar otro.
			if not currentTargetValid then
				sigma.Target = getTargetInZone(sigma.CurrentZonePart)
			end
			
			-- Si todavía no hay target (zona limpia)
			if not sigma.Target then
				-- Ir a la zona con más jugadores (vía TeleportSigmaToBestZone)
				TeleportSigmaToBestZone(sigma)
				
				-- Set Idle
				if sigma.HasAnim then
					sigma.WalkTrack:Stop()
					if not sigma.IdleTrack.IsPlaying then sigma.IdleTrack:Play() end
				end
				sigma.Humanoid:MoveTo(sigma.RootPart.Position)
			else
				-- Tiene Target válido en su zona, perseguirlo ferozmente.
				if sigma.HasAnim then
					sigma.IdleTrack:Stop()
					if not sigma.WalkTrack.IsPlaying then sigma.WalkTrack:Play() end
					sigma.WalkTrack:AdjustSpeed(sigma.Humanoid.WalkSpeed / 16)
				end
				
				sigma.Humanoid:MoveTo(sigma.Target.HumanoidRootPart.Position)
			end
			
			i = i + 1
		end
	end
end)
