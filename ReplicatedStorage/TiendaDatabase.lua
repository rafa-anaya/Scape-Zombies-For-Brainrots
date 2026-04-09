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
	}
}

return TiendaDatabase