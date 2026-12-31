# Combo Extender: soco carregado

## Instalar (Roblox Studio)
1. Clique com o direito em Workspace > **Insert from File** e escolha `Extensor.rbxmx`.
2. Mova, de dentro de `Extensor_Instalar`:
   - `GolpeExtensor` (pasta) para **ReplicatedStorage**
   - `ExtensorServidor` para **ServerScriptService**
   - `ExtensorCliente` para **StarterPlayer > StarterPlayerScripts**
3. Apague `Extensor_Instalar`.
4. Para testar: aba Avatar > **Rig Builder** e coloque um ou dois bonecos (não ancorados). Aperte Play.

## Controles
F (teclado), Y (controle) ou botão SOCO (celular). Toque: carrega até o máximo e dispara.
Segurando: mantém no máximo por até 0,6 s para escolher o momento. Mire com a câmera.

## Fases
Preparo > braço estendido para trás e carga > clímax "MÁXIMO!" > arco explosivo e investida >
hit-stop e impacto > alvo sobe e flutua (janela de combo).

## Ligar ao seu combo (importante)
No **servidor**, quando outro golpe seu acertar:

    personagemAtacante:SetAttribute("UltimoAcertoEm", workspace:GetServerTimeNow())

Com isso a carga cai de ~1,17 s para ~0,42 s. O atordoamento do golpe anterior precisa durar
pelo menos uns 0,6 s (carga rápida + investida + rede) para o Extender conectar de verdade.

Seus outros golpes devem respeitar os atributos `Atordoado` e `ExtensorAtivo` do personagem.
Sem sistema de combo ainda? Ponha `ForcarModoCombo = true` no Config para sentir a versão rápida.

## Regras de balanceamento
- Acertar um alvo já suspenso dá menos dano e não relança alto (evita combo infinito fácil; a recarga de 6 s também limita).
- Alvo perto de parede quica de volta.
- Errar deixa você exposto; levar dano durante a carga interrompe.

## Ajustes
Tudo em `Config` (tempos, dano, alcance, cores, tremor, clarões e IDs de som).
Os sons estão vazios: coloque IDs de áudios que você possa usar.
