-- ControladorVisibilidad.client.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local basesFolder = Workspace:WaitForChild("Bases")

-- Le damos 1 segundo al juego para cargar todo antes de empezar
task.wait(1) 

task.spawn(function()
	while task.wait(0.1) do
		local miCarga = localPlayer:GetAttribute("CargaActual") or 0
		local miCargaMaxima = localPlayer:GetAttribute("CargaMaxima") or 1

		for _, base in ipairs(basesFolder:GetChildren()) do
			local owner = base:GetAttribute("Owner") or ""
			local isMiBase = (owner == localPlayer.Name)
			local baseTieneDueno = (owner ~= "")

			for _, obj in ipairs(base:GetDescendants()) do
				if obj.Name == "Plataforma" and obj:IsA("BasePart") then
					local isOcupado = obj:GetAttribute("Ocupado") or false

					local pDejar = obj:FindFirstChild("PromptDejar")
					local pRecoger = obj:FindFirstChild("PromptRecoger")
					local pVender = obj:FindFirstChild("PromptVender")
					local pComprar = obj:FindFirstChild("PromptComprar")

					-- Reglas de visibilidad absolutas
					if pDejar then pDejar.Enabled = (isMiBase and not isOcupado and miCarga > 0) end
					if pRecoger then pRecoger.Enabled = (isMiBase and isOcupado and miCarga < miCargaMaxima) end
					if pVender then pVender.Enabled = (isMiBase and isOcupado) end
					if pComprar then pComprar.Enabled = (not isMiBase and baseTieneDueno and isOcupado and miCarga < miCargaMaxima) end
				end
			end
		end
	end
end)