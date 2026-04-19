-- TiendaManager.server.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local PeticionCompra = ReplicatedStorage:WaitForChild("PeticionCompra")
local TiendaDatabase = require(ReplicatedStorage:WaitForChild("TiendaDatabase"))
local DataManager = require(game:GetService("ServerScriptService"):WaitForChild("DataManager"))
local NetworkManager = require(game:GetService("ReplicatedStorage"):WaitForChild("NetworkManager"))

-- Los valores de inicialización ya no son necesarios en PlayerAdded porque GameManager carga los atributos desde Profile.Data

PeticionCompra.OnServerEvent:Connect(function(player, idMejora)
	local datos = TiendaDatabase[idMejora]
	if not datos then return end -- Abortar: Petición inválida
	
	local profileData = DataManager:Get(player)
	if not profileData then return end -- Si no ha cargado datos, no puede operar

	-- Resolución de precios e inflación
	local nivelActual = player:GetAttribute("Lvl_" .. idMejora) or 0
	local precioActual = math.floor(datos.PrecioBase * (datos.Multiplicador ^ nivelActual))

	local leaderstats = player:FindFirstChild("leaderstats")
	local dinero = leaderstats and leaderstats:FindFirstChild("Dinero")

	if dinero and dinero.Value >= precioActual then
		-- 1. Deducción de fondos (Leaderstats + ProfileData)
		dinero.Value -= precioActual
		profileData.Dinero = dinero.Value

		-- 2. Incremento de nivel de compra
		local nuevoNivel = nivelActual + 1
		player:SetAttribute("Lvl_" .. idMejora, nuevoNivel)
		profileData.TiendaNiveles[idMejora] = nuevoNivel

		-- 3. Mutación del estado del jugador (Actualización del Stat)
		local statTarget = datos.Atributo
		local valorActual = player:GetAttribute(statTarget) or 0
		local nuevoValorAtributo = valorActual + datos.Aumento

		player:SetAttribute(statTarget, nuevoValorAtributo)
		profileData.AtributosJugador[statTarget] = nuevoValorAtributo

		NetworkManager.S2C_PlaySound:FireClient(player, "ComprarMejora")

		-- El PlayerStatsManager detectará este cambio y actualizará las físicas automáticamente sin tocar la base de datos
	end
end)
