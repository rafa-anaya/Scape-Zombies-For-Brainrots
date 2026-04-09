-- TiendaManager.server.lua
-- TiendaManager (Server)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local PeticionCompra = ReplicatedStorage:WaitForChild("PeticionCompra")
local TiendaDatabase = require(ReplicatedStorage:WaitForChild("TiendaDatabase"))

-- Inicializar variables de progresión de la tienda
Players.PlayerAdded:Connect(function(player)
	for id, _ in pairs(TiendaDatabase) do
		if not player:GetAttribute("Lvl_" .. id) then
			player:SetAttribute("Lvl_" .. id, 0)
		end
	end
end)

-- Endpoint del servidor para procesar transacciones
PeticionCompra.OnServerEvent:Connect(function(player, idMejora)
	local datos = TiendaDatabase[idMejora]
	if not datos then return end -- Abortar: Petición inválida

	-- Resolución de precios e inflación
	local nivelActual = player:GetAttribute("Lvl_" .. idMejora) or 0
	local precioActual = math.floor(datos.PrecioBase * (datos.Multiplicador ^ nivelActual))

	local leaderstats = player:FindFirstChild("leaderstats")
	local dinero = leaderstats and leaderstats:FindFirstChild("Dinero")

	if dinero and dinero.Value >= precioActual then
		-- 1. Deducción de fondos
		dinero.Value -= precioActual

		-- 2. Incremento de nivel de compra
		player:SetAttribute("Lvl_" .. idMejora, nivelActual + 1)

		-- 3. Mutación del estado del jugador (Actualización del Stat)
		local statTarget = datos.Atributo
		local valorActual = player:GetAttribute(statTarget) or 0

		player:SetAttribute(statTarget, valorActual + datos.Aumento)

		-- El PlayerStatsManager detectará este cambio y actualizará las físicas automáticamente
	end
end)
