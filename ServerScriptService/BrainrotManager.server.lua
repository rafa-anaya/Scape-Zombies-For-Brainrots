-- BrainrotManager.server.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

-- ==========================================
-- 1. CONFIGURACIÓN DE FÍSICAS Y REFERENCIAS
-- ==========================================
-- Crear reglas de colisión
PhysicsService:RegisterCollisionGroup("Brainrots")
PhysicsService:RegisterCollisionGroup("Jugadores")
PhysicsService:CollisionGroupSetCollidable("Brainrots", "Brainrots", false)
PhysicsService:CollisionGroupSetCollidable("Brainrots", "Jugadores", false)

local prefabsFolder = ReplicatedStorage:WaitForChild("Brainrots_Prefabs")
local animacionCargar = ReplicatedStorage:WaitForChild("AnimacionCargar")
local spawnZonesFolder = Workspace:WaitForChild("SpawnZones")

local ZonasDatabase = require(ReplicatedStorage:WaitForChild("ZonasDatabase"))
local BrainrotDatabase = require(ReplicatedStorage:WaitForChild("BrainrotDatabase"))

local activosPorZona = {}   
local animacionesActivas = {} 

-- ==========================================
-- 2. MATEMÁTICAS (RULETA Y POSICIÓN)
-- ==========================================
local function obtenerPosicionAleatoria(zonaPart)
	local size = zonaPart.Size
	local cframe = zonaPart.CFrame
	local x = (math.random() - 0.5) * size.X
	local y = (math.random() - 0.5) * size.Y
	local z = (math.random() - 0.5) * size.Z
	return cframe * CFrame.new(x, y, z)
end

local function girarRuletaDeProbabilidad(lootTable)
	local pesoTotal = 0
	for _, peso in pairs(lootTable) do
		pesoTotal += peso
	end

	local numeroAleatorio = math.random(1, pesoTotal)
	local pesoAcumulado = 0

	for idModelo, peso in pairs(lootTable) do
		pesoAcumulado += peso
		if numeroAleatorio <= pesoAcumulado then
			return idModelo 
		end
	end
end

-- ==========================================
-- 3. ANIMACIÓN
-- ==========================================
local function reproducirAnimacion(player, character)
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			local track = animator:LoadAnimation(animacionCargar)
			track:Play()
			animacionesActivas[player.UserId] = track
		end
	end
end

-- ==========================================
-- 4. MECÁNICA DE RECOGER (A PRUEBA DE ERRORES)
-- ==========================================
local function cargarBrainrot(player, brainrotFisico, zonaPart)
	local character = player.Character
	if not character then return end
	local head = character:FindFirstChild("Head")
	if not head then return end

	local cargaActual = player:GetAttribute("CargaActual") or 0
	local cargaMaxima = player:GetAttribute("CargaMaxima") or 1
	if cargaActual >= cargaMaxima then return end

	player:SetAttribute("CargaActual", cargaActual + 1)

	local prompt = brainrotFisico:FindFirstChildWhichIsA("ProximityPrompt")
	if prompt then prompt.Enabled = false end 

	-- Preparamos el objeto para ser cargado
	brainrotFisico.CanCollide = false 
	brainrotFisico.Massless = true 
	brainrotFisico.Anchored = false 

	-- LÓGICA SEGURA PARA MODELS Y MESHPARTS
	local alturaObjeto = 2 
	local piezaFisica = brainrotFisico 

	if brainrotFisico:IsA("Model") then
		if brainrotFisico.PrimaryPart then
			alturaObjeto = brainrotFisico.PrimaryPart.Size.Y
			piezaFisica = brainrotFisico.PrimaryPart
		else
			-- Si es un modelo pero olvidaste ponerle PrimaryPart
			piezaFisica = brainrotFisico:FindFirstChildWhichIsA("BasePart")
			if piezaFisica then alturaObjeto = piezaFisica.Size.Y end
		end
	elseif brainrotFisico:IsA("BasePart") then
		-- Si es un MeshPart como "Cocky"
		alturaObjeto = brainrotFisico.Size.Y
		piezaFisica = brainrotFisico
	end

	-- Posicionamos sobre la cabeza usando la pieza segura
	local alturaExtra = (head.Size.Y / 2) + (alturaObjeto / 2) + 0.5 

	-- Movemos el objeto entero (sea Model o Part)
	if brainrotFisico:IsA("Model") and brainrotFisico.PrimaryPart then
		brainrotFisico:SetPrimaryPartCFrame(head.CFrame * CFrame.new(0, alturaExtra, 0))
	else
		brainrotFisico.CFrame = head.CFrame * CFrame.new(0, alturaExtra, 0)
	end

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = piezaFisica
	weld.Parent = piezaFisica

	brainrotFisico.Name = "BrainrotCargado"
	brainrotFisico.Parent = character 

	activosPorZona[zonaPart] -= 1

	if cargaActual == 0 then
		reproducirAnimacion(player, character)
	end
end

-- ==========================================
-- 5. SPAWNER POR ZONA
-- ==========================================
local function spawnBrainrotEnZona(zonaPart, configZona)
	if activosPorZona[zonaPart] >= configZona.MaxActivos then return end

	local idGanador = girarRuletaDeProbabilidad(configZona.LootTable)
	if not idGanador then return end

	local prefab = prefabsFolder:FindFirstChild(idGanador)
	if not prefab then return end

	local nuevoBrainrot = prefab:Clone()
	nuevoBrainrot:SetAttribute("ID_Original", idGanador) 

	-- Asegurar físicas para todas las partes
	for _, pieza in ipairs(nuevoBrainrot:GetDescendants()) do
		if pieza:IsA("BasePart") then
			pieza.Anchored = true
			pieza.CanCollide = false
			pieza.CollisionGroup = "Brainrots"
		end
	end
	if nuevoBrainrot:IsA("BasePart") then
		nuevoBrainrot.Anchored = true
		nuevoBrainrot.CanCollide = false
		nuevoBrainrot.CollisionGroup = "Brainrots"
	end

	local posicionExacta = obtenerPosicionAleatoria(zonaPart)

	-- Posicionamiento seguro
	if nuevoBrainrot:IsA("Model") then
		if nuevoBrainrot.PrimaryPart then
			nuevoBrainrot:SetPrimaryPartCFrame(CFrame.new(posicionExacta.Position) * nuevoBrainrot.PrimaryPart.CFrame.Rotation)
		else
			nuevoBrainrot:MoveTo(posicionExacta.Position)
		end
	elseif nuevoBrainrot:IsA("BasePart") then
		nuevoBrainrot.CFrame = CFrame.new(posicionExacta.Position) * nuevoBrainrot.CFrame.Rotation
	end

	nuevoBrainrot.Parent = Workspace
	activosPorZona[zonaPart] += 1

	local prompt = nuevoBrainrot:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Triggered:Connect(function(player)
			local miCarga = player:GetAttribute("CargaActual") or 0
			local miMaxima = player:GetAttribute("CargaMaxima") or 1
			if miCarga < miMaxima then
				cargarBrainrot(player, nuevoBrainrot, zonaPart)
			end
		end)
	end
end

local function iniciarRelojDeZona(zonaPart)
	local configZona = ZonasDatabase[zonaPart.Name]
	if not configZona then return end

	activosPorZona[zonaPart] = 0
	task.spawn(function()
		while true do
			task.wait(configZona.FrecuenciaSpawn)
			spawnBrainrotEnZona(zonaPart, configZona)
		end
	end)
end

-- ==========================================
-- INICIALIZACIÓN
-- ==========================================
for _, zonaPart in ipairs(spawnZonesFolder:GetChildren()) do
	if zonaPart:IsA("BasePart") then
		iniciarRelojDeZona(zonaPart)
	end
end

Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("CargaActual", 0)
	player:SetAttribute("CargaMaxima", 1)

	-- Asignar el jugador al grupo de colisión "Jugadores"
	player.CharacterAdded:Connect(function(character)
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CollisionGroup = "Jugadores"
			end
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	if animacionesActivas[player.UserId] then
		animacionesActivas[player.UserId]:Stop()
		animacionesActivas[player.UserId] = nil
	end
end)