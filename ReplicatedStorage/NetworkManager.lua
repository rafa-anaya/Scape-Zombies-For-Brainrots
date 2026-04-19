local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NetworkManager = {}

local function getOrCreateRemoteEvent(name)
	local re = ReplicatedStorage:FindFirstChild(name)
	if not re then
		if RunService:IsServer() then
			-- El servidor es quien tiene permisos transparentes para crear instancias globales
			re = Instance.new("RemoteEvent")
			re.Name = name
			re.Parent = ReplicatedStorage
		else
			-- El cliente debe esperar a que el servidor lo haya creado
			re = ReplicatedStorage:WaitForChild(name)
		end
	end
	return re
end

NetworkManager.S2C_PlaySound = getOrCreateRemoteEvent("S2C_PlaySound")
NetworkManager.C2S_ZombieAttack = getOrCreateRemoteEvent("C2S_ZombieAttack")

return NetworkManager
