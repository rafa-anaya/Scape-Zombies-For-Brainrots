-- TiendaEspecialManager.server.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Creamos los eventos si no existen
local PeticionCompraEspecial = ReplicatedStorage:FindFirstChild("PeticionCompraEspecial")
if not PeticionCompraEspecial then
	PeticionCompraEspecial = Instance.new("RemoteEvent")
	PeticionCompraEspecial.Name = "PeticionCompraEspecial"
	PeticionCompraEspecial.Parent = ReplicatedStorage
end

local Evt_SpawnSigma = ReplicatedStorage:FindFirstChild("Evt_SpawnSigma")
if not Evt_SpawnSigma then
	Evt_SpawnSigma = Instance.new("BindableEvent")
	Evt_SpawnSigma.Name = "Evt_SpawnSigma"
	Evt_SpawnSigma.Parent = ReplicatedStorage
end

local TiendaDatabase = require(ReplicatedStorage:WaitForChild("TiendaDatabase"))
local DataManager = require(game:GetService("ServerScriptService"):WaitForChild("DataManager"))
local NetworkManager = require(game:GetService("ReplicatedStorage"):WaitForChild("NetworkManager"))

PeticionCompraEspecial.OnServerEvent:Connect(function(player, idArticulo)
	local datos = TiendaDatabase[idArticulo]
	if not datos then return end -- Abortar: Petición inválida
	
	local profileData = DataManager:Get(player)
	if not profileData then return end

	local precioFinal = datos.PrecioBase
	local leaderstats = player:FindFirstChild("leaderstats")
	local dinero = leaderstats and leaderstats:FindFirstChild("Dinero")

	if dinero and dinero.Value >= precioFinal then
		-- Deducción de fondos
		dinero.Value -= precioFinal
		profileData.Dinero = dinero.Value

		-- Procesar según el tipo de artículo
		if idArticulo == "Vip" then
			player:SetAttribute("VIP_Status", true)
			NetworkManager.S2C_PlaySound:FireClient(player, "ComprarMejora")
		elseif idArticulo == "SpawnSigma" then
			-- Disparamos el evento para que los escuche SigmaZombieController
			Evt_SpawnSigma:Fire(player.Name)
			NetworkManager.S2C_PlaySound:FireClient(player, "ComprarMejora")
		end
	end
end)
