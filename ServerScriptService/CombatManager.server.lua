-- CombatManager.server.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris") 
local NetworkManager = require(game:GetService("ReplicatedStorage"):WaitForChild("NetworkManager"))

local EventoBateo = ReplicatedStorage:WaitForChild("EventoBateo")
local animacionCargar = ReplicatedStorage:WaitForChild("AnimacionCargar")

-- Control de Spam (Seguridad Anti-Hackers)
local cooldowns = {}
local TIEMPO_COOLDOWN = 0.5

-- ==========================================
-- 1. FEEDBACK VISUAL Y ANIMACIÓN
-- ==========================================
local function aplicarFeedbackVisual(characterVictima)
	-- Creamos un borde rojo brillante instantáneo
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 0, 0) -- Rojo
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 0.5
	highlight.Parent = characterVictima

	-- Debris lo destruye automáticamente tras 0.3 segundos
	Debris:AddItem(highlight, 0.3)
end

local function detenerAnimacion(character)
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		local animator = humanoid:FindFirstChild("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				if track.Animation.AnimationId == animacionCargar.AnimationId then
					track:Stop()
				end
			end
		end
	end
end

-- ==========================================
-- 2. SOLTAR EL BOTÍN (ROBO LIBRE)
-- ==========================================
local function soltarBrainrots(victimPlayer, victimCharacter)
	local cargaActual = victimPlayer:GetAttribute("CargaActual") or 0
	if cargaActual <= 0 then return end

	-- 1. Reiniciar estado del jugador
	victimPlayer:SetAttribute("CargaActual", 0)
	detenerAnimacion(victimCharacter)

	-- 2. Buscar y tirar todos los objetos que lleve
	for _, obj in ipairs(victimCharacter:GetChildren()) do
		if obj.Name == "BrainrotCargado" then

			-- Destruir la soldadura a la cabeza
			for _, child in ipairs(obj:GetDescendants()) do
				if child:IsA("WeldConstraint") then child:Destroy() end
			end
			local rootWeld = obj:FindFirstChildWhichIsA("WeldConstraint")
			if rootWeld then rootWeld:Destroy() end

			-- Quitarle el ancla para que la gravedad actúe
			for _, pieza in ipairs(obj:GetDescendants()) do
				if pieza:IsA("BasePart") 
					then pieza.Anchored = false
						pieza.canCollide = true 
					end
				end
				if obj:IsA("BasePart") 
					then 
						obj.Anchored = false 
						obj.CanCollide = true 
					end

			-- Reactivar el botón para que pueda ser robado
			local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then prompt.Enabled = true end

			-- Desvincularlo del personaje y tirarlo al mundo
			obj.Parent = Workspace

			-- ¡EFECTO FÍSICO! Darle un pequeño empujón hacia arriba para que "salte" de la cabeza
			local piezaPrincipal = obj:IsA("Model") and obj.PrimaryPart or obj
			if piezaPrincipal:IsA("BasePart") then
				-- Se empuja en el eje Y (Arriba)
				piezaPrincipal:ApplyImpulse(Vector3.new(0, 1, 0) * piezaPrincipal.AssemblyMass * 30)
			end
		end
	end
end

-- ==========================================
-- 3. EL HITBOX Y DETECCIÓN (SPATIAL QUERY)
-- ==========================================
EventoBateo.OnServerEvent:Connect(function(attackerPlayer)
	-- Seguridad 1: Revisar Cooldown
	local ultimoGolpe = cooldowns[attackerPlayer.UserId] or 0
	if tick() - ultimoGolpe < TIEMPO_COOLDOWN then return end
	cooldowns[attackerPlayer.UserId] = tick()

	-- Seguridad 2: Revisar si está cargando algo
	local cargaAtacante = attackerPlayer:GetAttribute("CargaActual") or 0
	if cargaAtacante > 0 then return end

	local attackerChar = attackerPlayer.Character
	if not attackerChar then return end

	local rootPart = attackerChar:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	-- Crear el Hitbox (Caja Matemática)
	local hitboxSize = Vector3.new(4, 5, 4) -- Ancho, Alto, Profundidad de la zona de impacto
	local hitboxCFrame = rootPart.CFrame * CFrame.new(0, 0, -3) -- La posicionamos 3 metros frente al jugador

	-- Parámetros: Ignorar al propio atacante para que no se pegue a sí mismo
	local overlapParams = OverlapParams.new()
	overlapParams.FilterDescendantsInstances = {attackerChar}
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude

	-- Ejecutar la detección
	local piezasGolpeadas = Workspace:GetPartBoundsInBox(hitboxCFrame, hitboxSize, overlapParams)
	local humanoidesGolpeados = {} -- Para no golpear a la misma persona 2 veces en un frame

	for _, pieza in ipairs(piezasGolpeadas) do
		-- Buscamos el personaje dueño de la pieza golpeada (Ej: "BrazoIzquierdo" -> "Modelo Jugador2")
		local modeloVictima = pieza:FindFirstAncestorOfClass("Model")
		if modeloVictima then
			local humanoid = modeloVictima:FindFirstChildOfClass("Humanoid")

			if humanoid and humanoid.Health > 0 and not humanoidesGolpeados[humanoid] then
				humanoidesGolpeados[humanoid] = true -- Registrar impacto

				-- Feedback visual del impacto
				aplicarFeedbackVisual(modeloVictima)

				-- ¿A quién le pegamos?
				local victimPlayer = Players:GetPlayerFromCharacter(modeloVictima)

				if victimPlayer then
					-- ESCENARIO 1: Le pegamos a un JUGADOR
					NetworkManager.S2C_PlaySound:FireClient(victimPlayer, "RecibirDano")
					soltarBrainrots(victimPlayer, modeloVictima)
					aplicarFeedbackVisual(modeloVictima)
				else
					-- ESCENARIO 2: Le pegamos a un NPC (Zombies en el futuro)
					-- Aquí bajaremos la vida del Zombie más adelante.
					-- Por ahora, el feedback rojo ya funciona para ellos también.
				end
			end
		end
	end
end)

-- ==========================================
-- 4. CONEXIÓN CON EL ZOMBIE CONTROLLER
-- ==========================================
local ServerStorage = game:GetService("ServerStorage")
local EventoAtaqueZombie = ServerStorage:WaitForChild("EventoAtaqueZombie")

local lastZombieHit = {}
local ZOMBIE_COOLDOWN = 1.5

local function handleZombieHit(victimPlayer, char)
	local now = tick()
	local lastHit = lastZombieHit[victimPlayer.UserId] or 0
	if now - lastHit < ZOMBIE_COOLDOWN then return end
	lastZombieHit[victimPlayer.UserId] = now

	-- Robo forzado
	soltarBrainrots(victimPlayer, char)

	-- Feedback instantáneo
	aplicarFeedbackVisual(char)
	NetworkManager.S2C_PlaySound:FireClient(victimPlayer, "RecibirDano")

	-- Penalización de dinero: pierde la mitad
	local leaderstats = victimPlayer:FindFirstChild("leaderstats")
	if leaderstats then
		local dinero = leaderstats:FindFirstChild("Dinero")
		if dinero then
			dinero.Value = math.floor(dinero.Value / 2)
		end
	end

	-- Delay interactivo antes del Respawn (Congelarlo)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.Anchored = true end
	
	task.delay(1.5, function()
		if victimPlayer.Parent then
			victimPlayer:LoadCharacter()
		end
	end)
end

-- Entrada Autoritaria (Cliente reporta el impacto)
NetworkManager.C2S_ZombieAttack.OnServerEvent:Connect(function(victimPlayer, zombieModel)
	local char = victimPlayer.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	if not zombieModel or not zombieModel:FindFirstChild("HumanoidRootPart") then return end
	
	-- Sanity Check para evitar exploits
	local dist = (char.HumanoidRootPart.Position - zombieModel.HumanoidRootPart.Position).Magnitude
	if dist > 15 then return end 
	
	handleZombieHit(victimPlayer, char)
end)

-- Fallback (Mantenido para casos extremos pero ya no convocado desde ZombieController)
EventoAtaqueZombie.Event:Connect(function(victimCharacter)
	local victimPlayer = Players:GetPlayerFromCharacter(victimCharacter)
	if victimPlayer then
		handleZombieHit(victimPlayer, victimCharacter)
	end
end)