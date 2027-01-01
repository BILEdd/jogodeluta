return {
	Teclas = { Enum.KeyCode.R, Enum.KeyCode.ButtonL1 },

	Janela = 0.45,           -- tempo em que a postura pega um ataque
	JanelaReversal = 0.3,    -- mais curta quando usada apanhando (hitstun)
	RecuperarErro = 0.55,
	RecargaErro = 4,
	RecargaAcerto = 3,
	RecargaReversal = 10,
	AlcanceMaximo = 14,
	AcertaAliados = false,

	Dano = 18,
	BonusGolpeEspecial = 1.25, -- punir Extender/Agarrão/Ender dá mais dano
	LancarFrente = 40,
	LancarCima = 20,

	ModoTreino = true,       -- só no Studio: bonecos próximos "atacam" quando você usa R

	CameraCinematica = false,
	TremorCamera = 1,
	Flashes = true,
	Cor = Color3.fromRGB(255, 45, 45),
	CorNucleo = Color3.fromRGB(255, 248, 225),
	CorExtra = Color3.fromRGB(80, 190, 255),
	Luvas = Color3.fromRGB(200, 25, 30),

	Sons = { Postura = "", Esquiva = "", Impacto = "", Queda = "" }, -- "rbxassetid://..."
}
