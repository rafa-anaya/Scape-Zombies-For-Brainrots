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

local function obtenerPartesFisicas(instancia)
	local partes = {}
	if instancia:IsA("BasePart") then
		table.insert(partes, instancia)
	end

	for _, descendiente in ipairs(instancia:GetDescendants()) do
		if descendiente:IsA("BasePart") then
			table.insert(partes, descendiente)
		end
	end

	return partes
end

local function obtenerPiezaPrincipal(brainrotFisico)
	if brainrotFisico:IsA("BasePart") then
		return brainrotFisico
	end

	if brainrotFisico:IsA("Model") then
		local piezaPrincipal = brainrotFisico.PrimaryPart or brainrotFisico:FindFirstChildWhichIsA("BasePart", true)
		if piezaPrincipal and not brainrotFisico.PrimaryPart then
			brainrotFisico.PrimaryPart = piezaPrincipal
		end
		return piezaPrincipal
	end
end

local function configurarFisicasBrainrot(brainrotFisico, anchored, massless)
	for _, pieza in ipairs(obtenerPartesFisicas(brainrotFisico)) do
		pieza.Anchored = anchored
		pieza.CanCollide = false
		pieza.Massless = massless
		pieza.CollisionGroup = "Brainrots"
	end
end

local function soldarGeometriaAlPrincipal(brainrotFisico)
	local piezaPrincipal = obtenerPiezaPrincipal(brainrotFisico)
	if not piezaPrincipal then return end

	local partes = obtenerPartesFisicas(brainrotFisico)
	if #partes <= 1 then return end

	for _, pieza in ipairs(partes) do
		if pieza ~= piezaPrincipal then
			local weldExistente = pieza:FindFirstChild("BrainrotGeometryWeld")
			if not weldExistente then
				local weld = Instance.new("WeldConstraint")
				weld.Name = "BrainrotGeometryWeld"
				weld.Part0 = piezaPrincipal
				weld.Part1 = pieza
				weld.Parent = pieza
			end
		end
	end
end

-- ==========================================
-- 2. MATEMÁTICAS (RULETA Y POSICIÓN)
-- ==========================================
local function posicionarBrainrot(brainrotFisico, targetCFrame)
	if brainrotFisico:IsA("Model") then
		brainrotFisico:PivotTo(targetCFrame)
		return
	end

	local piezaPrincipal = obtenerPiezaPrincipal(brainrotFisico)
	if not piezaPrincipal then return end

	local cframeOriginal = piezaPrincipal.CFrame
	for _, pieza in ipairs(obtenerPartesFisicas(brainrotFisico)) do
		local offsetRelativo = cframeOriginal:ToObjectSpace(pieza.CFrame)
		pieza.CFrame = targetCFrame * offsetRelativo
	end
end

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

local function generarLootTableParaZona(tierZona)
	local lootTable = {}
	for idModelo, config in pairs(BrainrotDatabase) do
		local rareza = config.Rareza or 1
		local diferencia = rareza - tierZona

		local peso = 0
		if diferencia > 5 then
			peso = 0 -- Imposible o muy raro
		elseif diferencia > 0 then
			-- Es más raro que la zona
			peso = math.max(1, 20 / (diferencia * 2))
		elseif diferencia == 0 then
			-- Tier perfecto
			peso = 100
		else
			-- El brainrot es de menor tier que la zona.
			peso = math.max(10, 50 - math.abs(diferencia) * 5)
		end

		if peso > 0 then
			lootTable[idModelo] = peso
		end
	end
	
	-- Fallback de seguridad por si acaso
	if next(lootTable) == nil then
		lootTable["Brainrots_Chimpansini_Bananini"] = 100
	end

	return lootTable
end

local function crearUIBrainrot(brainrotFisico, configBrainrot)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "BrainrotUI"
	billboard.Size = UDim2.new(4, 0, 3, 0)
	billboard.StudsOffset = Vector3.new(0, 3, 0) 
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 150

	local valorLabel = Instance.new("TextLabel")
	valorLabel.Name = "Valor"
	valorLabel.Size = UDim2.new(1, 0, 0.6, 0)
	valorLabel.Position = UDim2.new(0, 0, 0, 0)
	valorLabel.BackgroundTransparency = 1
	valorLabel.Text = "$" .. tostring(configBrainrot.ValorVenta)
	valorLabel.TextColor3 = Color3.fromRGB(85, 255, 127) 
	valorLabel.TextScaled = true
	valorLabel.Font = Enum.Font.FredokaOne
	valorLabel.Parent = billboard

	local tiempoLabel = Instance.new("TextLabel")
	tiempoLabel.Name = "Tiempo"
	tiempoLabel.Size = UDim2.new(1, 0, 0.4, 0)
	tiempoLabel.Position = UDim2.new(0, 0, 0.6, 0)
	tiempoLabel.BackgroundTransparency = 1
	tiempoLabel.Text = (configBrainrot.TiempoVida or 30) .. "s"
	tiempoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	tiempoLabel.TextScaled = true
	tiempoLabel.Font = Enum.Font.SourceSansBold
	tiempoLabel.Parent = billboard

	local part = obtenerPiezaPrincipal(brainrotFisico)
	if part then
		billboard.Parent = part
	end

	return tiempoLabel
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

	local piezaFisica = obtenerPiezaPrincipal(brainrotFisico)
	if not piezaFisica then return end

	player:SetAttribute("CargaActual", cargaActual + 1)

	local prompt = brainrotFisico:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then prompt.Enabled = false end 

	-- Preparamos y movemos el objeto completo antes de desanclarlo.
	configurarFisicasBrainrot(brainrotFisico, true, true)
	soldarGeometriaAlPrincipal(brainrotFisico)

	-- LÓGICA SEGURA PARA MODELS Y MESHPARTS
	local alturaObjeto = piezaFisica.Size.Y

	-- Posicionamos sobre la cabeza usando la pieza segura
	local alturaExtra = (head.Size.Y / 2) + (alturaObjeto / 2) + 0.5 

	-- Movemos el objeto entero (sea Model, Part o MeshPart con piezas hijas)
	posicionarBrainrot(brainrotFisico, head.CFrame * CFrame.new(0, alturaExtra, 0))
	configurarFisicasBrainrot(brainrotFisico, false, true)

	local weld = Instance.new("WeldConstraint")
	weld.Name = "BrainrotCarryWeld"
	weld.Part0 = head
	weld.Part1 = piezaFisica
	weld.Parent = brainrotFisico:IsA("Model") and brainrotFisico or piezaFisica

	local ui = piezaFisica:FindFirstChild("BrainrotUI")
	if ui then ui:Destroy() end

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
local function spawnBrainrotEnZona(zonaPart, configZona, tierZona)
	if activosPorZona[zonaPart] >= configZona.MaxActivos then return end

	local lootTable = generarLootTableParaZona(tierZona)
	local idGanador = girarRuletaDeProbabilidad(lootTable)
	if not idGanador then return end

	local configBrainrot = BrainrotDatabase[idGanador]
	if not configBrainrot then return end

	local prefab = prefabsFolder:FindFirstChild(idGanador)
	if not prefab then return end

	local nuevoBrainrot = prefab:Clone()
	nuevoBrainrot:SetAttribute("ID_Original", idGanador) 

	-- Asegurar físicas para todas las partes
	configurarFisicasBrainrot(nuevoBrainrot, true, false)
	soldarGeometriaAlPrincipal(nuevoBrainrot)

	local posicionExacta = obtenerPosicionAleatoria(zonaPart)

	-- Posicionamiento seguro
	if nuevoBrainrot:IsA("Model") then
		local piezaPrincipal = obtenerPiezaPrincipal(nuevoBrainrot)
		local rotacion = piezaPrincipal and piezaPrincipal.CFrame.Rotation or CFrame.new()
		posicionarBrainrot(nuevoBrainrot, CFrame.new(posicionExacta.Position) * rotacion)
	elseif nuevoBrainrot:IsA("BasePart") then
		posicionarBrainrot(nuevoBrainrot, CFrame.new(posicionExacta.Position) * nuevoBrainrot.CFrame.Rotation)
	end

	nuevoBrainrot.Parent = Workspace
	activosPorZona[zonaPart] += 1

	local tiempoLabel = crearUIBrainrot(nuevoBrainrot, configBrainrot)

	task.spawn(function()
		local tiempoRestante = configBrainrot.TiempoVida or 30
		while tiempoRestante > 0 do
			if nuevoBrainrot.Name == "BrainrotCargado" or not nuevoBrainrot.Parent then
				return -- Cancelar si se recogió o se eliminó de otra forma
			end

			if tiempoLabel and tiempoLabel.Parent then
				tiempoLabel.Text = tiempoRestante .. "s"
				if tiempoRestante <= 5 then
					tiempoLabel.TextColor3 = Color3.fromRGB(255, 85, 85) -- Rojo cuando expira
				end
			end

			task.wait(1)
			tiempoRestante -= 1
		end

		if nuevoBrainrot.Name ~= "BrainrotCargado" and nuevoBrainrot.Parent then
			nuevoBrainrot:Destroy()
			activosPorZona[zonaPart] -= 1
		end
	end)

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

	local tierZona = tonumber(string.match(zonaPart.Name, "%d+")) or 1

	activosPorZona[zonaPart] = 0
	task.spawn(function()
		while true do
			task.wait(configZona.FrecuenciaSpawn)
			spawnBrainrotEnZona(zonaPart, configZona, tierZona)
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
