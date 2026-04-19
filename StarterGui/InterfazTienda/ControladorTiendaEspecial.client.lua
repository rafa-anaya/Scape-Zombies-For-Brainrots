-- ControladorTiendaEspecial.client.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- REFERENCIAS SEGURAS
local jugadorLocal = Players.LocalPlayer
local guiTienda = script.Parent -- (Probablemente InterfazTienda)
local panelTiendaVip = guiTienda:WaitForChild("PanelTiendaVip")

-- Creamos / Obtenemos el evento de compra especial
local PeticionCompraEspecial = ReplicatedStorage:WaitForChild("PeticionCompraEspecial")
local TiendaDatabase = require(ReplicatedStorage:WaitForChild("TiendaDatabase"))

-- BÚSQUEDA PROFUNDA DE BOTONES DE COMPRA Y ELEMENTOS GLOBALES
local botonCerrar = panelTiendaVip:FindFirstChild("BotonCerrar", true)
local btnVip = panelTiendaVip:FindFirstChild("Btn_Vip", true)
local btnSigma = panelTiendaVip:FindFirstChild("Btn_zombieSigma", true)
local textoDineroUI = panelTiendaVip:FindFirstChild("TextoDinero", true)

if not botonCerrar then warn("Falta el BotonCerrar en la jerarquía de VIP.") return end

-- Zona donde se abrirá esta tienda
local puestoTiendaVip = Workspace:WaitForChild("ZonaTiendaVip", 10) 
if not puestoTiendaVip then warn("Falta el bloque de 'ZonaTiendaVip' en Workspace") return end

-- CONFIGURACIÓN DE ESTADOS
local DISTANCIA_APERTURA = 15 
local DISTANCIA_CIERRE = 20 
local tiendaAbierta = false
local cerradaManualmente = false 

-- TWEENS DE UI
local infoAnimacion = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tamanoOriginal = panelTiendaVip.Size
local animarAbrir = TweenService:Create(panelTiendaVip, infoAnimacion, {Size = tamanoOriginal})
local animarCerrar = TweenService:Create(panelTiendaVip, infoAnimacion, {Size = UDim2.new(0, 0, 0, 0)})

panelTiendaVip.Visible = false
panelTiendaVip.Size = UDim2.new(0, 0, 0, 0)

-- ==========================================
-- LÓGICA DE APERTURA / CIERRE
-- ==========================================
local function abrirTienda()
	if tiendaAbierta or cerradaManualmente then return end
	tiendaAbierta = true
	panelTiendaVip.Visible = true
	animarAbrir:Play()
end

local function cerrarTienda(fueManual)
	if not tiendaAbierta then return end
	tiendaAbierta = false
	if fueManual then cerradaManualmente = true end

	animarCerrar:Play()
	task.spawn(function()
		task.wait(0.3)
		if not tiendaAbierta then panelTiendaVip.Visible = false end
	end)
end

task.spawn(function()
	while task.wait(0.2) do 
		local character = jugadorLocal.Character
		if character then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart and puestoTiendaVip then
				local distancia = (rootPart.Position - puestoTiendaVip.Position).Magnitude
				if distancia <= DISTANCIA_APERTURA then
					abrirTienda()
				elseif distancia > DISTANCIA_CIERRE then
					cerrarTienda(false) 
					cerradaManualmente = false 
				end
			end
		end
	end
end)

botonCerrar.MouseButton1Click:Connect(function() cerrarTienda(true) end)

-- ==========================================
-- ACTUALIZACIÓN DINÁMICA DE DATOS
-- ==========================================
local function actualizarTextosTienda()
	local function setEstructuraBoton(boton, idArticulo)
		if not boton then return end
		local datos = TiendaDatabase[idArticulo]
		if not datos then return end

		local precioActual = datos.PrecioBase

		local contenedorMejora = boton.Parent
		if not contenedorMejora then return end

		local labelTitulo = contenedorMejora:FindFirstChild("TextoTitulo", true)
		local labelNiveles = contenedorMejora:FindFirstChild("TextoNiveles", true)

		if labelTitulo then labelTitulo.Text = datos.TextoBase end
		if labelNiveles then labelNiveles.Text = "Especial" end -- Ya que no hay niveles

		local labelDentroBoton = boton:FindFirstChildWhichIsA("TextLabel")
		if labelDentroBoton then
			labelDentroBoton.Text = "Comprar por $" .. precioActual
		end
	end

	setEstructuraBoton(btnVip, "Vip")
	setEstructuraBoton(btnSigma, "SpawnSigma")
end

-- ==========================================
-- EVENT LISTENERS DE RED Y ESTADO
-- ==========================================

if btnVip then btnVip.MouseButton1Click:Connect(function() PeticionCompraEspecial:FireServer("Vip") end) end
if btnSigma then btnSigma.MouseButton1Click:Connect(function() PeticionCompraEspecial:FireServer("SpawnSigma") end) end

-- Sistema de renderizado en tiempo real para la moneda
task.spawn(function()
	local leaderstats = jugadorLocal:WaitForChild("leaderstats")
	local dinero = leaderstats:WaitForChild("Dinero")

	local function actualizarRenderDinero()
		if textoDineroUI then
			textoDineroUI.Text = "Creditos: " .. dinero.Value
		end
	end

	dinero.Changed:Connect(actualizarRenderDinero)
	actualizarRenderDinero()
end)

-- Carga inicial del estado
actualizarTextosTienda()
