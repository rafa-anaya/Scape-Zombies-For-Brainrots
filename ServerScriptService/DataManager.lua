-- DataManager.lua
-- Importación del módulo
local ProfileStore = require(game:GetService("ServerScriptService"):WaitForChild("profileStore"))
local Players = game:GetService("Players")

local DataManager = {}

local DataTemplate = {
	Dinero = 0,
	BaseNivel = 1,
	TiendaNiveles = {}, -- Ejemplo: { ["Velocidad1"] = 1 }
	AtributosJugador = {
		CargaMaxima = 1,
		VelocidadExtra = 0,
		SaltoExtra = 0
	},
	PlataformasOcupadas = {} -- Almacenará: { ["1"] = "Brainrots_Chimpansini", ["2"] = "Cocky" }
}

local GameProfileStore = ProfileStore.New(
	"BrainrotData_v2", -- Cambio de nombre para no chocar con el DataStore defectuoso
	DataTemplate
)

local Profiles = {}

function DataManager:Get(player)
	local profile = Profiles[player]
	if profile then
		return profile.Data
	end
	return nil
end

function DataManager:LoadProfile(player, onLoadedCallback)
	local profile = GameProfileStore:StartSessionAsync("Player_" .. player.UserId)
	if profile ~= nil then
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		
		profile.OnSessionEnd:Connect(function()
			Profiles[player] = nil
			player:Kick("Tu perfil ha sido cargado remotamente. Por favor, vuelve a entrar.")
		end)
		
		if player:IsDescendantOf(Players) == true then
			Profiles[player] = profile
			if onLoadedCallback then
				onLoadedCallback(profile.Data)
			end
		else
			profile:EndSession()
		end
	else
		player:Kick("Tus datos no han podido cargar. Por favor inténtalo de nuevo.") 
	end
end

function DataManager:ReleaseProfile(player)
	local profile = Profiles[player]
	if profile ~= nil then
		profile:EndSession()
	end
end

return DataManager
