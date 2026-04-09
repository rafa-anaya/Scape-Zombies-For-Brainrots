-- ControladorBate.client.lua
local tool = script.Parent
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local jugadorLocal = Players.LocalPlayer
local EventoBateo = ReplicatedStorage:WaitForChild("EventoBateo")
local animacionBateo = ReplicatedStorage:WaitForChild("AnimBateo")

local trackAnimacion = nil
local puedeGolpear = true
local COOLDOWN = 0.5 -- Tiempo de recarga entre cada golpe

-- Al equipar el bate, preparamos la animación
tool.Equipped:Connect(function()
	local character = jugadorLocal.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			local animator = humanoid:FindFirstChild("Animator")
			if animator then
				trackAnimacion = animator:LoadAnimation(animacionBateo)
			end
		end
	end
end)

-- Al desequipar, limpiamos memoria
tool.Unequipped:Connect(function()
	if trackAnimacion then
		trackAnimacion:Stop()
	end
end)

-- Cuando el jugador hace clic izquierdo
tool.Activated:Connect(function()
	if not puedeGolpear then return end

	-- 1. Regla de Diseño: ¿Lleva un Brainrot cargado? No puede atacar.
	local cargaActual = jugadorLocal:GetAttribute("CargaActual") or 0
	if cargaActual > 0 then return end

	puedeGolpear = false

	-- 2. Reproducimos el golpe visualmente al instante (Zero lag)
	if trackAnimacion then
		trackAnimacion:Play()
	end

	-- 3. Le avisamos al Servidor que genere la "Caja de Daño" (Hitbox)
	EventoBateo:FireServer()

	-- 4. Esperamos el tiempo de recarga
	task.wait(COOLDOWN)
	puedeGolpear = true
end)
