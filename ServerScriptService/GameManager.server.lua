-- GameManager.server.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local DataStoreService = game:GetService("DataStoreService")
local ServerStorage = game:GetService("ServerStorage")

local basesFolder = Workspace:WaitForChild("Bases")
local playerDatos = DataStoreService:GetDataStore("BrainrotData_v1")

local COSTO_BASE = 500
local ALTURA_POR_NIVEL = 15 

local function ExpandBase(player, base, promptMejora)
	local nivelActual = base:GetAttribute("Nivel") or 1
	local costo = nivelActual * COSTO_BASE
	local dinero = player.leaderstats.Dinero

	if dinero.Value >= costo then
		dinero.Value -= costo 

		local nuevoNivel = nivelActual + 1
		base:SetAttribute("Nivel", nuevoNivel)

		local template = ServerStorage:FindFirstChild("NivelTemplate")
		if template then
			local nuevaExpansion = template:Clone()
			nuevaExpansion.Name = "ExpansionNivel" 

			local baseCFrame = base:IsA("Model") and base:GetPivot() or base.CFrame
			nuevaExpansion:PivotTo(baseCFrame * CFrame.new(0, ALTURA_POR_NIVEL * nivelActual, 0))
			nuevaExpansion.Parent = base 

			local proximoCosto = nuevoNivel * COSTO_BASE
			promptMejora.ActionText = "Mejorar Base ($" .. proximoCosto .. ")"
		else
			warn("ERROR: No se encontró 'NivelTemplate' en ServerStorage.")
		end
	end
end

-- ===============================================
-- LÓGICA DE ASIGNACIÓN MEJORADA
-- ===============================================
local function assignBase(player)
	local miBase = nil

	-- 1. Verificamos si el jugador YA es dueño de una base (por si murió y reapareció)
	for _, base in ipairs(basesFolder:GetChildren()) do
		if base:GetAttribute("Owner") == player.Name then
			miBase = base
			break
		end
	end

	-- 2. Si no tiene base, le buscamos una vacía
	if not miBase then
		for _, base in ipairs(basesFolder:GetChildren()) do
			if base:GetAttribute("Owner") == nil or base:GetAttribute("Owner") == "" then
				miBase = base
				miBase:SetAttribute("Owner", player.Name)
				miBase:SetAttribute("Nivel", 1) 

				-- Creación de la terminal
				local terminal = miBase:FindFirstChild("TerminalMejora")
				if not terminal then
					terminal = Instance.new("Part")
					terminal.Name = "TerminalMejora"
					terminal.Size = Vector3.new(3, 4, 1)
					terminal.Color = Color3.fromRGB(0, 255, 0)
					terminal.Anchored = true

					local baseCFrame = miBase:IsA("Model") and miBase:GetPivot() or miBase.CFrame
					terminal.CFrame = baseCFrame * CFrame.new(10, 2, 0)
					terminal.Parent = miBase
				end

				local promptMejora = terminal:FindFirstChild("PromptMejora")
				if not promptMejora then
					promptMejora = Instance.new("ProximityPrompt")
					promptMejora.Name = "PromptMejora"
					promptMejora.ActionText = "Mejorar Base ($" .. COSTO_BASE .. ")"
					promptMejora.HoldDuration = 1.5
					promptMejora.KeyboardKeyCode = Enum.KeyCode.E
					promptMejora.RequiresLineOfSight = false
					promptMejora.Parent = terminal
				end

				if terminal:FindFirstChild("ConexionScript") then
					terminal.ConexionScript:Destroy()
				end
				local connectionMarker = Instance.new("BoolValue")
				connectionMarker.Name = "ConexionScript"
				connectionMarker.Parent = terminal

				promptMejora.Triggered:Connect(function(jugadorAccion)
					if jugadorAccion.Name == miBase:GetAttribute("Owner") then
						ExpandBase(jugadorAccion, miBase, promptMejora)
					end
				end)

				break -- Encontramos base, salimos del loop
			end
		end
	end

	-- 3. Teletransportamos al jugador a la base (ya sea nueva o la que ya tenía)
	if miBase then
		local character = player.Character or player.CharacterAdded:Wait()
		-- Esperamos a que el HumanoidRootPart exista físicamente para evitar el "Wait" arbitrario
		local hrp = character:WaitForChild("HumanoidRootPart")

		-- Breve pausa para asegurar que el motor físico registró al personaje (evita bugs de colisión)
		task.wait(0.1) 

		hrp.CFrame = (miBase:IsA("Model") and miBase:GetPivot() or miBase.CFrame) + Vector3.new(0, 5, 0)
	else
		warn("No hay bases disponibles para " .. player.Name)
	end
end

-- Función separada para manejar cuando un jugador entra
local function OnPlayerAdded(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats" 
	leaderstats.Parent = player

	local dinero = Instance.new("IntValue")
	dinero.Name = "Dinero"
	dinero.Parent = leaderstats

	local success, data = pcall(function()
		return playerDatos:GetAsync(player.UserId)
	end)

	if success and data then
		dinero.Value = data.Dinero or 0
	else
		dinero.Value = 0 
	end

	player.CharacterAdded:Connect(function(character)
		assignBase(player)
	end)

	-- Si el personaje ya cargó antes de que se conectara el evento
	if player.Character then
		assignBase(player)
	end
end

-- Escuchamos nuevos jugadores
Players.PlayerAdded:Connect(OnPlayerAdded)

-- ¡TRUCO MULTIJUGADOR LOCAL! 
-- Capturamos a los jugadores que cargaron antes de que este script se ejecutara
for _, player in ipairs(Players:GetPlayers()) do
	OnPlayerAdded(player)
end

local function SaveData(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats and leaderstats:FindFirstChild("Dinero") then
		local dataToSave = { Dinero = leaderstats.Dinero.Value }
		local success, errorMessage = pcall(function()
			playerDatos:SetAsync(player.UserId, dataToSave)
		end)
		if not success then
			warn("Error al guardar datos de " .. player.Name .. ": " .. errorMessage)
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	SaveData(player)

	for _, base in ipairs(basesFolder:GetChildren()) do
		if base:GetAttribute("Owner") == player.Name then
			base:SetAttribute("Owner", "") 
			base:SetAttribute("Nivel", 1) 

			for _, child in ipairs(base:GetChildren()) do
				if child.Name == "ExpansionNivel" then
					child:Destroy()
				end
			end

			local terminal = base:FindFirstChild("TerminalMejora")
			if terminal and terminal:FindFirstChild("PromptMejora") then
				terminal.PromptMejora.ActionText = "Mejorar Base ($" .. COSTO_BASE .. ")"
			end
			break
		end
	end
end)

-- ¡SOLUCIÓN PARA STUDIO!
-- Retrasamos el cierre del servidor para darle tiempo al DataStore de guardar
game:BindToClose(function()
	task.wait(2) 
end)
