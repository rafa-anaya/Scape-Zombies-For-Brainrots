local TiendaDatabase = {

	["Velocidad1"] = {
		TextoBase = "Speed Boost + 1",
		PrecioBase = 40,
		Multiplicador = 1.3, -- El precio aumenta 30% por nivel
		Aumento = 1,
		Atributo = "VelocidadExtra"
	},

	["Velocidad10"] = {
		TextoBase = "Speed Boost + 10",
		PrecioBase = 350,
		Multiplicador = 1.5, -- El precio aumenta 50% por nivel
		Aumento = 10,
		Atributo = "VelocidadExtra"
	},

	["Salto"] = {
		TextoBase = "Jump Boost + 1",
		PrecioBase = 50,
		Multiplicador = 1.4,
		Aumento = 1,
		Atributo = "SaltoExtra"
	},

	["Capacidad"] = {
		TextoBase = "Capacidad + 1",
		PrecioBase = 500,
		Multiplicador = 2.0, -- El precio se duplica (es una mejora muy fuerte)
		Aumento = 1,
		Atributo = "CargaMaxima"
	},

	-- =====================================
	-- TIENDA ESPECIAL (VIP y SIGMA)
	-- =====================================
	["Vip"] = {
		TextoBase = "Pase VIP (Sesión)",
		PrecioBase = 5000, -- Precio alto
		Multiplicador = 1.0, -- Solo se compra 1 vez por sesión (o no afecta si lo compra de nuevo)
		Aumento = 0,
		Atributo = "VIP_Status"
	},

	["SpawnSigma"] = {
		TextoBase = "Lanzar Zombis Sigma",
		PrecioBase = 10000, -- Muy caro
		Multiplicador = 1.0, -- Costo estático
		Aumento = 0,
		Atributo = "SigmaEvent"
	}
}

return TiendaDatabase