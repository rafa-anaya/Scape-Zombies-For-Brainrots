-- VIPCollisionManager.client.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer

-- Buscar puertas o barreras designadas como "VIPDoor"
local function updateDoors()
	local isVip = localPlayer:GetAttribute("VIP_Status") == true
	
	for _, obj in pairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == "VIPDoor" then
			if isVip then
				-- Si es VIP, desactiva colisión local para que pueda traspasarla
				obj.CanCollide = false
				-- Opcional: Hacerla semi transparente para el VIP
				obj.Transparency = 0.5
			else
				-- Si no es VIP, solidez normal
				obj.CanCollide = true
				obj.Transparency = 0
			end
		end
	end
end

-- Escuchamos cambios en el atributo VIP
localPlayer:GetAttributeChangedSignal("VIP_Status"):Connect(updateDoors)

-- Escuchamos objetos nuevos que se añadan (por si cargan tarde)
Workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("BasePart") and obj.Name == "VIPDoor" then
		local isVip = localPlayer:GetAttribute("VIP_Status") == true
		if isVip then
			obj.CanCollide = false
			obj.Transparency = 0.5
		end
	end
end)

-- Inicializar estado actual
updateDoors()
