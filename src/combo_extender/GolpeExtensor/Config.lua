-- ReplicatedStorage > GolpeExtensor > Config (ModuleScript)
return {
	Teclas = { Enum.KeyCode.E, Enum.KeyCode.ButtonY },

	-- Tempos (segundos). "Combo" = usado logo depois de acertar outro golpe.
	Preparo = 0.22,
	Carga = 0.95,
	PreparoCombo = 0.08,
	CargaCombo = 0.34,
	JanelaCombo = 0.9,        -- tempo após um acerto em que a carga é rápida
	SegurarMaximo = 0.6,      -- quanto pode segurar no máximo antes de soltar sozinho
	MinimoNoMaximo = 0.08,    -- o clímax sempre é visível antes do soco
	ForcarModoCombo = false,  -- true para testar a versão rápida

	-- Investida e acerto
	DistanciaInvestida = 22,
	TempoInvestida = 0.18,
	ToleranciaRede = 0.22,
	Largura = 6,
	Altura = 7,
	Alcance = 4.5,
	MaxAlvos = 3,

	Dano = 18,
	DanoRepetido = 8,         -- alvo que já está suspenso pelo Extender
	Recarga = 6,
	InterrompeComDano = true,
	AcertaAliados = false,

	-- Extender (o que mantém o combo vivo)
	HitStop = 0.11,
	LancarFrente = 14,
	LancarCima = 30,
	TempoSubida = 0.2,
	TempoSuspenso = 0.85,
	QuiqueParede = 34,
	CancelarApos = 0.1,       -- depois do hit-stop, você já pode agir
	RecuperarAcerto = 0.22,
	RecuperarErro = 0.6,      -- errar é punível

	VelocidadeCarregando = 4,

	-- Visual
	Cor = Color3.fromRGB(70, 150, 255),
	CorNucleo = Color3.fromRGB(225, 245, 255),
	CorExtra = Color3.fromRGB(170, 90, 255),
	TremorCamera = 1,         -- 0 desliga
	Flashes = true,           -- false para reduzir clarões (fotossensibilidade)

	-- Coloque aqui "rbxassetid://..." de áudios que você tem permissão de usar
	Sons = { Carga = "", Maximo = "", Soco = "", Impacto = "" },
}
