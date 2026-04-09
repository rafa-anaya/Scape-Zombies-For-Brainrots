-- ControladorTienda.client.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- REFERENCIAS SEGURAS
local jugadorLocal = Players.LocalPlayer
local guiTienda = script.Parent
local panelTienda = guiTienda:WaitForChild("PanelTienda")

local PeticionCompra = ReplicatedStorage:WaitForChild("PeticionCompra")
local TiendaDatabase = require(ReplicatedStorage:WaitForChild("TiendaDatabase"))

-- BÚSQUEDA PROFUNDA DE BOTONES DE COMPRA Y ELEMENTOS GLOBALES
local botonCerrar = panelTienda:FindFirstChild("BotonCerrar", true)
local btnVelocidad1 = panelTienda:FindFirstChild("Btn_Velocidad1", true)
local btnVelocidad10 = panelTienda:FindFirstChild("Btn_Velocidad10", true)
local btnSalto = panelTienda:FindFirstChild("Btn_Salto", true)
local btnCapacidad = panelTienda:FindFirstChild("Btn_Capacidad", true)
local textoDineroUI = panelTienda:FindFirstChild("TextoDinero", true)

if not botonCerrar then warn("Falta el BotonCerrar en la jerarquía.") return end

local puestoTienda = Workspace:WaitForChild("ZonaTienda", 10) 
if not puestoTienda then return end

-- CONFIGURACIÓN DE ESTADOS
local DISTANCIA_APERTURA = 15 
local DISTANCIA_CIERRE = 20 
local tiendaAbierta = false
local cerradaManualmente = false 

-- CONSTANTES DE FÍSICA
local VELOCIDAD_BASE = 16
local SALTO_BASE = 7.2

-- TWEENS DE UI
local infoAnimacion = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tamanoOriginal = panelTienda.Size
local animarAbrir = TweenService:Create(panelTienda, infoAnimacion, {Size = tamanoOriginal})
local animarCerrar = TweenService:Create(panelTienda, infoAnimacion, {Size = UDim2.new(0, 0, 0, 0)})

panelTienda.Visible = false
panelTienda.Size = UDim2.new(0, 0, 0, 0)

-- ==========================================
-- LÓGICA DE APERTURA / CIERRE
-- ==========================================
local function abrirTienda()
	if tiendaAbierta or cerradaManualmente then return end
	tiendaAbierta = true
	panelTienda.Visible = true
	animarAbrir:Play()
end

local function cerrarTienda(fueManual)
	if not tiendaAbierta then return end
	tiendaAbierta = false
	if fueManual then cerradaManualmente = true end

	animarCerrar:Play()
	task.spawn(function()
		task.wait(0.3)
		if not tiendaAbierta then panelTienda.Visible = false end
	end)
end

task.spawn(function()
	while task.wait(0.2) do 
		local character = jugadorLocal.Character
		if character then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart and puestoTienda then
				local distancia = (rootPart.Position - puestoTienda.Position).Magnitude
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
-- ACTUALIZACIÓN DINÁMICA DE DATOS (DATA BINDING)
-- ==========================================

local function calcularValoresAtributo(idMejora, datos)
	local valorActual = 0

	if datos.Atributo == "VelocidadExtra" then
		valorActual = VELOCIDAD_BASE + (jugadorLocal:GetAttribute("VelocidadExtra") or 0)
	elseif datos.Atributo == "SaltoExtra" then
		valorActual = SALTO_BASE + (jugadorLocal:GetAttribute("SaltoExtra") or 0)
	elseif datos.Atributo == "CargaMaxima" then
		valorActual = jugadorLocal:GetAttribute("CargaMaxima") or 1
	end

	local valorSiguiente = valorActual + datos.Aumento
	valorActual = math.floor(valorActual * 10) / 10
	valorSiguiente = math.floor(valorSiguiente * 10) / 10

	return valorActual, valorSiguiente
end

local function actualizarTextosTienda()
	local function setEstructuraBoton(boton, idMejora)
		if not boton then return end
		local datos = TiendaDatabase[idMejora]
		if not datos then return end

		-- 1. Cálculo de Inflación y Stats
		local nivelActual = jugadorLocal:GetAttribute("Lvl_" .. idMejora) or 0
		local precioActual = math.floor(datos.PrecioBase * (datos.Multiplicador ^ nivelActual))
		local statActual, statSiguiente = calcularValoresAtributo(idMejora, datos)

		-- 2. Búsqueda Relativa de Instancias (Desde el Contenedor Padre)
		local contenedorMejora = boton.Parent
		if not contenedorMejora then return end

		local labelTitulo = contenedorMejora:FindFirstChild("TextoTitulo", true)
		local labelNiveles = contenedorMejora:FindFirstChild("TextoNiveles", true)

		-- 3. Inyección de valores
		if labelTitulo then labelTitulo.Text = datos.TextoBase end
		if labelNiveles then labelNiveles.Text = "[" .. statActual .. "] -> [" .. statSiguiente .. "]" end

		-- 4. Asignación del precio al ImageButton
		-- Extraemos el TextLabel que se encuentre dentro del botón
		local labelDentroBoton = boton:FindFirstChildWhichIsA("TextLabel")
		if labelDentroBoton then
			labelDentroBoton.Text = "Comprar por $" .. precioActual
		end
	end

	setEstructuraBoton(btnVelocidad1, "Velocidad1")
	setEstructuraBoton(btnVelocidad10, "Velocidad10")
	setEstructuraBoton(btnSalto, "Salto")
	setEstructuraBoton(btnCapacidad, "Capacidad")
end

-- ==========================================
-- EVENT LISTENERS DE RED Y ESTADO
-- ==========================================

if btnVelocidad1 then btnVelocidad1.MouseButton1Click:Connect(function() PeticionCompra:FireServer("Velocidad1") end) end
if btnVelocidad10 then btnVelocidad10.MouseButton1Click:Connect(function() PeticionCompra:FireServer("Velocidad10") end) end
if btnSalto then btnSalto.MouseButton1Click:Connect(function() PeticionCompra:FireServer("Salto") end) end
if btnCapacidad then btnCapacidad.MouseButton1Click:Connect(function() PeticionCompra:FireServer("Capacidad") end) end

-- Actualización reactiva al incrementar un stat/nivel
jugadorLocal.AttributeChanged:Connect(function(nombreAtributo)
	if string.sub(nombreAtributo, 1, 4) == "Lvl_" or nombreAtributo == "VelocidadExtra" or nombreAtributo == "SaltoExtra" or nombreAtributo == "CargaMaxima" then
		actualizarTextosTienda()
	end
end)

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
