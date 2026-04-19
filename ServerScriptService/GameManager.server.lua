-- GameManager.server.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")

local basesFolder = Workspace:WaitForChild("Bases")
local DataManager = require(game:GetService("ServerScriptService"):WaitForChild("DataManager"))
local NetworkManager = require(game:GetService("ReplicatedStorage"):WaitForChild("NetworkManager"))

local COSTO_BASE = 500
local ALTURA_POR_NIVEL = 15 

local function ExpandBase(player, base, promptMejora, fromSave)
	local nivelActual = base:GetAttribute("Nivel") or 1
	local costo = fromSave and 0 or (nivelActual * COSTO_BASE)
	local dinero = player.leaderstats.Dinero

	if fromSave or dinero.Value >= costo then
		if not fromSave then
			dinero.Value -= costo 
			if DataManager:Get(player) then
				DataManager:Get(player).Dinero = dinero.Value
			end
		end

		local nuevoNivel = nivelActual + 1
		base:SetAttribute("Nivel", nuevoNivel)
		
		if not fromSave then
			NetworkManager.S2C_PlaySound:FireClient(player, "ComprarMejora")
		end
		
		if not fromSave and DataManager:Get(player) then
			DataManager:Get(player).BaseNivel = nuevoNivel
		end

		local template = ServerStorage:FindFirstChild("NivelTemplate")
		if template then
			local nuevaExpansion = template:Clone()
			nuevaExpansion.Name = "ExpansionNivel" 

			local baseCFrame = base:IsA("Model") and base:GetPivot() or base.CFrame
			
			local rotacionY = (nivelActual % 2 == 0) and math.pi or 0
			local offsetCFrame = CFrame.new(0, ALTURA_POR_NIVEL * nivelActual, 0) * CFrame.Angles(0, rotacionY, 0)
			
			nuevaExpansion:PivotTo(baseCFrame * offsetCFrame)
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
local function assignBase(player, profileData)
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
						ExpandBase(jugadorAccion, miBase, promptMejora, false)
					end
				end)
				
				-- ===============================================
				-- CARGA DE DATOS EXISTENTES EN LA BASE (RECONSTRUCCIÓN)
				-- ===============================================
				if profileData then
					-- Reconstruir expansiones
					local metaNivel = profileData.BaseNivel or 1
					while (miBase:GetAttribute("Nivel") or 1) < metaNivel do
						ExpandBase(player, miBase, promptMejora, true)
					end
					
					-- Mantenemos un identificador indexable para las plataformas de la base, esto se usará en BaseManager.
					local count = 1
					for _, obj in ipairs(miBase:GetDescendants()) do
						if obj.Name == "Plataforma" and obj:IsA("BasePart") then
							obj:SetAttribute("GlobalID", tostring(count))
							count += 1
						end
					end
					
					-- No instanciamos los brainrots físicamente aquí porque requerimos los prefabs de ReplicatedStorage.
					-- BaseManager se encargará de re-renderizarlos instantes después escuchando cuando reciban dueño.
				end

				break -- Encontramos base, salimos del loop
			end
		end
	end

	-- 3. Teletransportamos al jugador a la base (ya sea nueva o la que ya tenía)
	if miBase then
		local character = player.Character or player.CharacterAdded:Wait()
		local hrp = character:WaitForChild("HumanoidRootPart")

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

	DataManager:LoadProfile(player, function(data)
		-- 1. Sincronizar dinero
		dinero.Value = data.Dinero or 0
		
		-- 2. Sincronizar atributos de física
		for nombreAtributo, valor in pairs(data.AtributosJugador) do
			player:SetAttribute(nombreAtributo, valor)
		end
		
		-- 3. Sincronizar niveles de tienda
		for idMejora, nivel in pairs(data.TiendaNiveles) do
			player:SetAttribute("Lvl_" .. idMejora, nivel)
		end

		player.CharacterAdded:Connect(function(character)
			assignBase(player, data)
		end)

		if player.Character then
			assignBase(player, data)
		end
	end)
	
	-- Actualizar en tiempo real el dinero en el perfil por si acaso (Ej. cuando vende un item)
	dinero.Changed:Connect(function(newVal)
		local profileData = DataManager:Get(player)
		if profileData then
			profileData.Dinero = newVal
		end
	end)
end

Players.PlayerAdded:Connect(OnPlayerAdded)

for _, player in ipairs(Players:GetPlayers()) do
	OnPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
	for _, base in ipairs(basesFolder:GetChildren()) do
		if base:GetAttribute("Owner") == player.Name then
			base:SetAttribute("Owner", "") 
			base:SetAttribute("Nivel", 1) 

			for _, child in ipairs(base:GetChildren()) do
				if child.Name == "ExpansionNivel" then
					child:Destroy()
				end
			end
			
			-- Destruye visualmente los brainrots pero los datos ya se conservan en DataManager
			for _, child in ipairs(base:GetDescendants()) do
				if child.Name == "BrainrotCargado" then 
					child:Destroy()
				elseif child.Name == "Plataforma" then
					child:SetAttribute("Ocupado", false)
					child:SetAttribute("GlobalID", nil)
				end
			end

			local terminal = base:FindFirstChild("TerminalMejora")
			if terminal and terminal:FindFirstChild("PromptMejora") then
				terminal.PromptMejora.ActionText = "Mejorar Base ($" .. COSTO_BASE .. ")"
			end
			break
		end
	end
	
	DataManager:ReleaseProfile(player)
end)
