return {
	Teclas = { Enum.KeyCode.G, Enum.KeyCode.ButtonX },
	Recarga = 14,
	ExigeCombo = false,       -- true: só funciona logo após acertar outro golpe
	JanelaCombo = 1.4,
	AcertaAliados = false,

	Ativacao = 0.45,          -- pose de ativação
	AtivacaoCombo = 0.18,     -- versão curta quando ligado a um combo
	DistanciaInvestida = 28,
	VelocidadeInvestida = 120,
	Distancia = 3.2,          -- distância entre os lutadores durante a sequência

	EscalaDano = 0.8,
	DanoFinal = 22,
	LancarFrente = 62,
	LancarCima = 26,
	TempoVoo = 0.6,
	TempoCaido = 0.9,
	TempoLevantar = 0.5,
	RecuperarErro = 0.8,

	CameraCinematica = true,  -- só para quem ataca e quem apanha
	TremorCamera = 1,
	Flashes = true,

	Cor = Color3.fromRGB(135, 75, 255),
	CorNucleo = Color3.fromRGB(235, 225, 255),
	CorExtra = Color3.fromRGB(50, 195, 255),
	Sons = { Carga = "", Maximo = "", Soco = "", Impacto = "" },
}
