return {
	Teclas = { Enum.KeyCode.H, Enum.KeyCode.ButtonR1 },
	Recarga = 8,
	JanelaCombo = 1.4,          -- após um acerto, o golpe vira EXTENDER
	AcertaAliados = false,

	PreparoStarter = 0.2,
	PreparoExtender = 0.07,
	Alcance = 16,
	VelocidadeAvanco = 85,
	Distancia = 2.25,           -- distância entre os corpos no agarrão
	RecuperarErro = 0.7,

	EscalaStarter = 1,
	EscalaExtender = 0.8,       -- dano reduzido dentro de combo
	DanoArremesso = 8,

	-- Arremesso e janela de continuação
	TempoErguer = 0.42,
	ArremessoFrente = 46,
	ArremessoCima = 14,
	QuiqueCima = 28,
	QuiqueFrente = 6,
	TempoSuspenso = 0.75,       -- o alvo flutua e pode ser atingido de novo
	LivreApos = 0.18,           -- quando o atacante volta a agir

	CameraCinematica = false,
	TremorCamera = 1,
	Flashes = true,
	Cor = Color3.fromRGB(255, 135, 30),
	CorNucleo = Color3.fromRGB(255, 245, 205),
	CorExtra = Color3.fromRGB(255, 70, 40),

	-- Envie os arquivos da pasta "sons" ao Roblox e cole os IDs: "rbxassetid://123"
	-- Vazio = usa um som nativo do Roblox como substituto.
	Sons = { Avanco = "", Agarrar = "", SocoLeve = "", SocoMedio = "", SocoPesado = "", Arremesso = "", Queda = "" },
}
