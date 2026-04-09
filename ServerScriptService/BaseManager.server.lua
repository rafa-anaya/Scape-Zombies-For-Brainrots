-- BaseManager.server.lua
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local basesFolder = Workspace:WaitForChild("Bases")
local animacionCargar = ReplicatedStorage:WaitForChild("AnimacionCargar")
local BrainrotDatabase = require(ReplicatedStorage:WaitForChild("BrainrotDatabase"))

local TIEMPO_PASIVO = 3 
local MARGEN_ALTURA = 1 
local MULTIPLICADOR_ROBO = 2 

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

local function reproducirAnimacion(character)
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		local animator = humanoid:FindFirstChild("Animator")
		if animator then
			local track = animator:LoadAnimation(animacionCargar)
			track:Play()
		end
	end
end

-- ==========================================
-- LÓGICA DE MECÁNICAS PRINCIPALES
-- ==========================================
local function dejarBrainrot(player, plataforma, base)
	if base:GetAttribute("Owner") ~= player.Name then return end

	local cargaActual = player:GetAttribute("CargaActual") or 0
	if cargaActual > 0 and not plataforma:GetAttribute("Ocupado") then
		local character = player.Character
		local brainrot = character:FindFirstChild("BrainrotCargado")

		if brainrot then
			local weld = brainrot:FindFirstChildWhichIsA("WeldConstraint")
			if weld then weld:Destroy() end

			local alturaObjeto = 2
			if brainrot:IsA("Model") and brainrot.PrimaryPart then
				alturaObjeto = brainrot.PrimaryPart.Size.Y
			elseif brainrot:IsA("BasePart") then
				alturaObjeto = brainrot.Size.Y
			end

			local alturaExtra = (plataforma.Size.Y / 2) + (alturaObjeto / 2) + MARGEN_ALTURA

			-- SOLUCIÓN ROTACIÓN: Eliminamos el factor de rotación de la plataforma.
			-- CFrame.new(Vector3) usa por defecto World Space puro (Alineado al mundo, rotación 0,0,0)
			local targetCFrame = CFrame.new(plataforma.Position + Vector3.new(0, alturaExtra, 0))
			brainrot:PivotTo(targetCFrame)

			for _, pieza in ipairs(brainrot:GetDescendants()) do
				if pieza:IsA("BasePart") then pieza.Anchored = true end
			end
			if brainrot:IsA("BasePart") then brainrot.Anchored = true end

			brainrot.Parent = plataforma 
			plataforma:SetAttribute("Ocupado", true)
			player:SetAttribute("CargaActual", cargaActual - 1)

			local idOriginal = brainrot:GetAttribute("ID_Original")
			local datos = BrainrotDatabase[idOriginal]
			if datos then
				local pVender = plataforma:FindFirstChild("PromptVender")
				local pComprar = plataforma:FindFirstChild("PromptComprar")
				if pVender then pVender.ActionText = "Vender ($" .. datos.ValorVenta .. ")" end
				if pComprar then pComprar.ActionText = "Comprar ($" .. (datos.ValorVenta * MULTIPLICADOR_ROBO) .. ")" end
			end

			if player:GetAttribute("CargaActual") <= 0 then
				detenerAnimacion(character)
			end
		end
	end
end

local function recogerBrainrot(player, plataforma, base)
	if base:GetAttribute("Owner") ~= player.Name then return end

	local cargaActual = player:GetAttribute("CargaActual") or 0
	local cargaMaxima = player:GetAttribute("CargaMaxima") or 1

	if cargaActual < cargaMaxima and plataforma:GetAttribute("Ocupado") then
		local brainrot = plataforma:FindFirstChild("BrainrotCargado")
		if brainrot then
			local character = player.Character
			local head = character:FindFirstChild("Head")

			for _, pieza in ipairs(brainrot:GetDescendants()) do
				if pieza:IsA("BasePart") then pieza.Anchored = false end
			end
			if brainrot:IsA("BasePart") then brainrot.Anchored = false end

			local alturaObjeto = 2
			if brainrot:IsA("Model") and brainrot.PrimaryPart then
				alturaObjeto = brainrot.PrimaryPart.Size.Y
			elseif brainrot:IsA("BasePart") then
				alturaObjeto = brainrot.Size.Y
			end

			local alturaExtra = (head.Size.Y / 2) + (alturaObjeto / 2) + 0.5 
			brainrot:PivotTo(head.CFrame * CFrame.new(0, alturaExtra, 0))

			local piezaFisica = brainrot:IsA("Model") and (brainrot.PrimaryPart or brainrot:FindFirstChildWhichIsA("BasePart")) or brainrot

			local weld = Instance.new("WeldConstraint")
			weld.Part0 = head
			weld.Part1 = piezaFisica
			weld.Parent = piezaFisica
			brainrot.Parent = character 

			plataforma:SetAttribute("Ocupado", false)
			player:SetAttribute("CargaActual", cargaActual + 1)

			-- SOLUCIÓN ANIMACIÓN: Comparamos con 0, que era el valor inicial
			if cargaActual == 0 then 
				reproducirAnimacion(character)
			end
		end
	end
end

local function venderBrainrot(player, plataforma, base)
	if base:GetAttribute("Owner") ~= player.Name then return end

	if plataforma:GetAttribute("Ocupado") then
		local brainrot = plataforma:FindFirstChild("BrainrotCargado")
		if brainrot then
			local idOriginal = brainrot:GetAttribute("ID_Original")
			local datos = BrainrotDatabase[idOriginal]
			local ganancia = datos and datos.ValorVenta or 50 

			brainrot:Destroy()
			player.leaderstats.Dinero.Value += ganancia
			plataforma:SetAttribute("Ocupado", false)
		end
	end
end

local function comprarBrainrot(player, plataforma, base)
	local ownerName = base:GetAttribute("Owner")
	if ownerName == player.Name or ownerName == "" then return end 

	if plataforma:GetAttribute("Ocupado") then
		local cargaActual = player:GetAttribute("CargaActual") or 0
		local cargaMaxima = player:GetAttribute("CargaMaxima") or 1
		if cargaActual >= cargaMaxima then return end 

		local brainrot = plataforma:FindFirstChild("BrainrotCargado")
		if not brainrot then return end

		local idOriginal = brainrot:GetAttribute("ID_Original")
		local datos = BrainrotDatabase[idOriginal]
		local precioRobo = datos and (datos.ValorVenta * MULTIPLICADOR_ROBO) or 100

		local dinero = player.leaderstats.Dinero
		if dinero.Value < precioRobo then return end 

		dinero.Value -= precioRobo
		local ownerPlayer = Players:FindFirstChild(ownerName)
		if ownerPlayer then
			ownerPlayer.leaderstats.Dinero.Value += precioRobo
		end

		local character = player.Character
		local head = character:FindFirstChild("Head")

		for _, pieza in ipairs(brainrot:GetDescendants()) do
			if pieza:IsA("BasePart") then pieza.Anchored = false end
		end
		if brainrot:IsA("BasePart") then brainrot.Anchored = false end

		local alturaObjeto = 2
		if brainrot:IsA("Model") and brainrot.PrimaryPart then
			alturaObjeto = brainrot.PrimaryPart.Size.Y
		elseif brainrot:IsA("BasePart") then
			alturaObjeto = brainrot.Size.Y
		end

		local alturaExtra = (head.Size.Y / 2) + (alturaObjeto / 2) + 0.5 
		brainrot:PivotTo(head.CFrame * CFrame.new(0, alturaExtra, 0))

		local piezaFisica = brainrot:IsA("Model") and (brainrot.PrimaryPart or brainrot:FindFirstChildWhichIsA("BasePart")) or brainrot

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = head
		weld.Part1 = piezaFisica
		weld.Parent = piezaFisica
		brainrot.Parent = character 

		plataforma:SetAttribute("Ocupado", false)
		player:SetAttribute("CargaActual", cargaActual + 1)

		-- SOLUCIÓN ANIMACIÓN
		if cargaActual == 0 then
			reproducirAnimacion(character)
		end
	end
end

local function configurarPlataforma(plataforma, base)
	plataforma:SetAttribute("Ocupado", false)

	local promptDejar = Instance.new("ProximityPrompt")
	promptDejar.Name = "PromptDejar"
	promptDejar.ActionText = "Dejar Brainrot"
	promptDejar.HoldDuration = 1
	promptDejar.RequiresLineOfSight = false 
	promptDejar.Enabled = false 
	promptDejar.Parent = plataforma

	local promptRecoger = Instance.new("ProximityPrompt")
	promptRecoger.Name = "PromptRecoger"
	promptRecoger.ActionText = "Recoger"
	promptRecoger.HoldDuration = 1
	promptRecoger.RequiresLineOfSight = false 
	promptRecoger.Enabled = false 
	promptRecoger.Parent = plataforma

	local promptVender = Instance.new("ProximityPrompt")
	promptVender.Name = "PromptVender"
	promptVender.ActionText = "Vender"
	promptVender.HoldDuration = 1.5
	promptVender.KeyboardKeyCode = Enum.KeyCode.R
	promptVender.RequiresLineOfSight = false 
	promptVender.Enabled = false 
	promptVender.UIOffset = Vector2.new(0, 45) 
	promptVender.Parent = plataforma

	local promptComprar = Instance.new("ProximityPrompt")
	promptComprar.Name = "PromptComprar"
	promptComprar.ActionText = "Comprar"
	promptComprar.HoldDuration = 1.5
	promptComprar.RequiresLineOfSight = false 
	promptComprar.Enabled = false 
	promptComprar.Parent = plataforma

	promptDejar.Triggered:Connect(function(player) dejarBrainrot(player, plataforma, base) end)
	promptRecoger.Triggered:Connect(function(player) recogerBrainrot(player, plataforma, base) end)
	promptVender.Triggered:Connect(function(player) venderBrainrot(player, plataforma, base) end)
	promptComprar.Triggered:Connect(function(player) comprarBrainrot(player, plataforma, base) end)
end

for _, base in ipairs(basesFolder:GetChildren()) do
	for _, obj in ipairs(base:GetDescendants()) do
		if obj.Name == "Plataforma" and obj:IsA("BasePart") then
			configurarPlataforma(obj, base)
		end
	end
	-- Escuchamos cuando la base reciba nuevos objetos (como las expansiones)
	base.DescendantAdded:Connect(function(obj)
		if obj.Name == "Plataforma" and obj:IsA("BasePart") then
			-- Si se añade una nueva plataforma, le inyectamos la lógica automáticamente
			configurarPlataforma(obj, base)
		end
	end)
end



task.spawn(function()
	while true do
		task.wait(TIEMPO_PASIVO)
		for _, base in ipairs(basesFolder:GetChildren()) do
			local ownerName = base:GetAttribute("Owner")
			if ownerName and ownerName ~= "" then
				local ownerPlayer = Players:FindFirstChild(ownerName)
				if ownerPlayer then
					local gananciasCiclo = 0

					for _, obj in ipairs(base:GetDescendants()) do
						if obj.Name == "Plataforma" and obj:GetAttribute("Ocupado") == true then
							local brainrotAlmacenado = obj:FindFirstChild("BrainrotCargado")
							if brainrotAlmacenado then
								local idOriginal = brainrotAlmacenado:GetAttribute("ID_Original")
								local datos = BrainrotDatabase[idOriginal]
								local ingreso = datos and datos.IngresoPasivo or 5
								gananciasCiclo += ingreso
							end
						end
					end

					if gananciasCiclo > 0 then
						ownerPlayer.leaderstats.Dinero.Value += gananciasCiclo
					end
				end
			end
		end
	end
end)