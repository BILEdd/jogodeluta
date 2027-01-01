--!strict
-- Texturas de VFX.
-- PulsoLocal: desenhos originais + Kenney CC0 copiados para content/textures/pulsoastral do Studio.
-- KenneyIds: pack CC0 já publicado. Textures: fallback nativo do Roblox.
local EffectsConfig = {
	Colors = {
		Grafite = Color3.fromRGB(34, 37, 48),
		Ciano = Color3.fromRGB(60, 230, 255),
		Violeta = Color3.fromRGB(150, 90, 255),
		Ouro = Color3.fromRGB(222, 184, 105),
		Branco = Color3.fromRGB(245, 250, 255),
		Couro = Color3.fromRGB(24, 22, 30),
		Faixa = Color3.fromRGB(208, 200, 182),
		Preto = Color3.fromRGB(6, 4, 10),
		Vermelho = Color3.fromRGB(255, 30, 60),
		Poeira = Color3.fromRGB(168, 154, 132),
		Concreto = Color3.fromRGB(112, 106, 98),
		Ambar = Color3.fromRGB(232, 176, 92),
		Faisca = Color3.fromRGB(255, 214, 150),
	},
	Quality = {
		Alta = { particles = 1, segments = 28, flashes = true, highlight = true, lines = 26, ambient = 7 },
		Baixa = { particles = 0.35, segments = 14, flashes = false, highlight = false, lines = 10, ambient = 2 },
	},
	Textures = {
		Spark = "rbxasset://textures/particles/sparkles_main.dds",
		Sparks = "rbxasset://textures/particles/fire_sparks_main.dds",
		Smoke = "rbxasset://textures/particles/smoke_main.dds",
		ExplosionSmoke = "rbxasset://textures/particles/explosion01_smoke_main.dds",
		Shockwave = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
		Implosion = "rbxasset://textures/particles/explosion01_implosion_main.dds",
		Glow = "rbxasset://textures/particles/forcefield_glow_main.dds",
		Vortex = "rbxasset://textures/particles/forcefield_vortex_main.dds",
		Fire = "rbxasset://textures/particles/fire_main.dds",
	},
	KenneyIds = {
		Spark = "rbxassetid://99492818515639",
		Smoke = "rbxassetid://131981848588015",
		Slash = "rbxassetid://124194124681593",
		Dirt = "rbxassetid://126157061731677",
		Magic = "rbxassetid://89030007829079",
		Twirl = "rbxassetid://122536869082233",
		Flare = "rbxassetid://73522944101189",
		Scorch = "rbxassetid://75750759002367",
	},
	PulsoLocal = {
		Flare = "rbxasset://textures/pulsoastral/AstralFlare.png",
		Glow = "rbxasset://textures/pulsoastral/AstralGlow.png",
		Slash = "rbxasset://textures/pulsoastral/AstralSlash.png",
		Claw = "rbxasset://textures/pulsoastral/AstralClaw.png",
		Spark = "rbxasset://textures/pulsoastral/AstralStreak.png",
		Streak = "rbxasset://textures/pulsoastral/AstralStreak.png",
		Twirl = "rbxasset://textures/pulsoastral/AstralTwirl.png",
		Star = "rbxasset://textures/pulsoastral/AstralStar.png",
		Ring = "rbxasset://textures/pulsoastral/AstralRing.png",
		Dirt = "rbxasset://textures/pulsoastral/AstralDust.png",
		Smoke = "rbxassetid://131981848588015",
		Trail = "rbxasset://textures/pulsoastral/AstralTrail.png",
		Hex = "rbxasset://textures/pulsoastral/AstralHex.png",
		Impact = "rbxasset://textures/pulsoastral/AstralImpact.flipbook.png",
		Magic = "rbxasset://textures/pulsoastral/magic_03.png",
		Muzzle = "rbxasset://textures/pulsoastral/muzzle_01.png",
		KenneySlash = "rbxasset://textures/pulsoastral/slash_02.png",
		KenneyStar = "rbxasset://textures/pulsoastral/star_05.png",
		Light = "rbxasset://textures/pulsoastral/light_02.png",
		Trace = "rbxasset://textures/pulsoastral/trace_04.png",
		Circle = "rbxasset://textures/pulsoastral/circle_03.png",
	},
}

local KenneyAlias = {
	Sparks = "Spark",
	ExplosionSmoke = "Smoke",
	Glow = "Flare",
	Vortex = "Twirl",
	Implosion = "Magic",
	Shockwave = "Slash",
	Fire = "Flare",
	Streak = "Spark",
	Star = "Flare",
	Ring = "Twirl",
	Claw = "Slash",
	Trail = "Flare",
	Hex = "Twirl",
	Impact = "Flare",
	Muzzle = "Flare",
	KenneySlash = "Slash",
	KenneyStar = "Flare",
	Light = "Flare",
	Trace = "Slash",
	Circle = "Twirl",
}

local NativeFallback = {
	Slash = "Shockwave",
	Dirt = "Smoke",
	Magic = "Implosion",
	Twirl = "Vortex",
	Flare = "Glow",
	Scorch = "Fire",
	Star = "Glow",
	Ring = "Shockwave",
	Claw = "Shockwave",
	Trail = "Glow",
	Hex = "Vortex",
	Impact = "Glow",
	Streak = "Sparks",
}

function EffectsConfig.texture(kind: string): string
	local localTex = (EffectsConfig.PulsoLocal :: any)[kind]
	if type(localTex) == "string" and localTex ~= "" then
		return localTex
	end
	local uploaded = (EffectsConfig.KenneyIds :: any)[kind]
	if type(uploaded) == "string" and uploaded ~= "" then
		return uploaded
	end
	local alias = KenneyAlias[kind]
	if alias then
		localTex = (EffectsConfig.PulsoLocal :: any)[alias]
		if type(localTex) == "string" and localTex ~= "" then
			return localTex
		end
		uploaded = (EffectsConfig.KenneyIds :: any)[alias]
		if type(uploaded) == "string" and uploaded ~= "" then
			return uploaded
		end
	end
	local native = (EffectsConfig.Textures :: any)[kind]
	if type(native) == "string" then
		return native
	end
	local fallback = NativeFallback[kind]
	if fallback then
		return (EffectsConfig.Textures :: any)[fallback] or EffectsConfig.Textures.Spark
	end
	return EffectsConfig.Textures.Spark
end

return EffectsConfig
