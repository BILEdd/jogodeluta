// Texturas originais do Pulso Astral. Branco no alfa, para o Color do ParticleEmitter tingir.
// Sem Python nesta máquina: o desenho segue o vocabulário da skill (flare simétrico, crescente torto, anel, rastro).
const fs = require("fs");
const path = require("path");
const zlib = require("zlib");

const OUT = path.join(__dirname, "out");
fs.mkdirSync(OUT, { recursive: true });

function crc32(buf) {
	let c = ~0;
	for (let i = 0; i < buf.length; i++) {
		c ^= buf[i];
		for (let k = 0; k < 8; k++) c = (c >>> 1) ^ (0xedb88320 & -(c & 1));
	}
	return ~c >>> 0;
}

function chunk(kind, data) {
	const len = Buffer.alloc(4);
	len.writeUInt32BE(data.length);
	const body = Buffer.concat([Buffer.from(kind), data]);
	const crc = Buffer.alloc(4);
	crc.writeUInt32BE(crc32(body));
	return Buffer.concat([len, body, crc]);
}

function writePng(file, w, h, rgba) {
	const raw = Buffer.alloc((w * 4 + 1) * h);
	for (let y = 0; y < h; y++) {
		raw[y * (w * 4 + 1)] = 0;
		rgba.copy(raw, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
	}
	const ihdr = Buffer.alloc(13);
	ihdr.writeUInt32BE(w, 0);
	ihdr.writeUInt32BE(h, 4);
	ihdr[8] = 8;
	ihdr[9] = 6;
	const png = Buffer.concat([
		Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
		chunk("IHDR", ihdr),
		chunk("IDAT", zlib.deflateSync(raw, { level: 9 })),
		chunk("IEND", Buffer.alloc(0)),
	]);
	fs.writeFileSync(file, png);
}

function clamp(v, a, b) {
	return Math.max(a, Math.min(b, v));
}

function smooth(e0, e1, x) {
	const t = clamp((x - e0) / (e1 - e0), 0, 1);
	return t * t * (3 - 2 * t);
}

function hash(x, y) {
	const n = Math.sin(x * 127.1 + y * 311.7) * 43758.5453;
	return n - Math.floor(n);
}

function noise(x, y) {
	const x0 = Math.floor(x), y0 = Math.floor(y);
	const fx = x - x0, fy = y - y0;
	const u = fx * fx * (3 - 2 * fx), v = fy * fy * (3 - 2 * fy);
	const a = hash(x0, y0), b = hash(x0 + 1, y0), c = hash(x0, y0 + 1), d = hash(x0 + 1, y0 + 1);
	return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
}

function put(rgba, w, x, y, a, v = 1) {
	if (x < 0 || y < 0 || x >= w || y >= w) return;
	const i = (y * w + x) * 4;
	const na = clamp(a, 0, 1);
	if (na <= rgba[i + 3] / 255) return;
	const g = Math.round(clamp(v, 0, 1) * 255);
	rgba[i] = g;
	rgba[i + 1] = g;
	rgba[i + 2] = g;
	rgba[i + 3] = Math.round(na * 255);
}

function draw(name, size, fn) {
	const rgba = Buffer.alloc(size * size * 4);
	for (let y = 0; y < size; y++) {
		for (let x = 0; x < size; x++) {
			const u = (x + 0.5) / size * 2 - 1;
			const v = 1 - (y + 0.5) / size * 2;
			const [a, val] = fn(u, v, x, y);
			put(rgba, size, x, y, a, val == null ? 1 : val);
		}
	}
	writePng(path.join(OUT, name + ".png"), size, size, rgba);
}

function flare(u, v) {
	const r = Math.hypot(u, v);
	const core = Math.exp(-r * r * 18);
	const armX = Math.exp(-Math.abs(v) * 28) * Math.exp(-Math.abs(u) * 2.1);
	const armY = Math.exp(-Math.abs(u) * 28) * Math.exp(-Math.abs(v) * 2.1);
	const halo = Math.exp(-r * r * 4.2) * 0.35;
	return [clamp(core + armX * 0.95 + armY * 0.95 + halo, 0, 1)];
}

function glow(u, v) {
	const r = Math.hypot(u, v);
	return [Math.exp(-r * r * 5.5)];
}

function ring(u, v) {
	const r = Math.hypot(u, v);
	const band = Math.exp(-((r - 0.62) ** 2) / 0.012);
	return [band * (0.55 + 0.45 * Math.exp(-((r - 0.62) ** 2) / 0.003))];
}

function slash(u, v) {
	const wx = u + (noise(u * 3.2, v * 3.2) - 0.5) * 0.08;
	const wy = v + (noise(u * 3.2 + 8, v * 3.2) - 0.5) * 0.08;
	const ang = Math.atan2(wy + 0.08, wx - 0.05);
	const rad = Math.hypot(wx - 0.05, wy + 0.08);
	const along = clamp((ang + 2.3) / 2.6, 0, 1);
	const width = 0.22 * Math.sin(along * Math.PI) ** 0.7 * (1.05 - along * 0.35);
	const d = Math.abs(rad - 0.58);
	const body = 1 - smooth(width * 0.55, width, d);
	const cut = along > 0.04 && along < 0.96 ? 1 : 0;
	return [body * cut, 0.55 + 0.45 * (1 - along)];
}

function claw(u, v) {
	let a = 0, val = 0.6;
	for (let i = 0; i < 3; i++) {
		const ox = -0.18 + i * 0.16;
		const oy = 0.22 - i * 0.08;
		const wx = u - ox + (noise(u * 4 + i, v * 4) - 0.5) * 0.05;
		const wy = v - oy;
		const ang = Math.atan2(wy, wx);
		const rad = Math.hypot(wx, wy);
		const along = clamp((ang + 1.7) / 2.1, 0, 1);
		const width = (0.11 - i * 0.015) * Math.sin(along * Math.PI);
		const d = Math.abs(rad - (0.42 + i * 0.05));
		const s = (1 - smooth(width * 0.4, width, d)) * (along > 0.05 && along < 0.95 ? 1 : 0);
		if (s > a) {
			a = s;
			val = 0.5 + 0.5 * (1 - along);
		}
	}
	return [a, val];
}

function streak(u, v) {
	const t = (v + 1) * 0.5;
	const w = 0.08 + 0.18 * (1 - t);
	const body = 1 - smooth(w * 0.4, w, Math.abs(u));
	const fade = smooth(0, 0.12, t) * (1 - smooth(0.78, 1, t));
	return [body * fade];
}

function twirl(u, v) {
	const r = Math.hypot(u, v);
	const ang = Math.atan2(v, u);
	const spiral = Math.abs(((ang / Math.PI + r * 2.4) % 2) - 1);
	const arm = 1 - smooth(0.08, 0.22, spiral);
	const fade = Math.exp(-((r - 0.45) ** 2) / 0.18) * (1 - smooth(0.85, 1, r));
	return [arm * fade];
}

function star(u, v) {
	const r = Math.hypot(u, v);
	const ang = Math.atan2(v, u);
	const spikes = 0.22 + 0.55 * Math.abs(Math.cos(ang * 3.5)) ** 3;
	const body = 1 - smooth(spikes * 0.55, spikes, r);
	const core = Math.exp(-r * r * 22);
	return [clamp(body * 0.85 + core, 0, 1)];
}

function dust(u, v) {
	const wx = u + (noise(u * 2.4, v * 2.4) - 0.5) * 0.18;
	const wy = v + (noise(u * 2.4 + 4, v * 2.4) - 0.5) * 0.18;
	const r = Math.hypot(wx * 1.05, wy * 0.92);
	const lumps = 0.52 + (noise(wx * 3, wy * 3) - 0.5) * 0.22;
	const body = 1 - smooth(lumps - 0.04, lumps, r);
	const holes = noise(u * 6, v * 6);
	const a = body * smooth(0.28, 0.5, holes + body * 0.3);
	const shade = 0.45 + (noise(u * 4, v * 4) - 0.5) * 0.7 + wy * 0.12;
	return [a, clamp(shade, 0.15, 0.95)];
}

function hex(u, v) {
	const ax = Math.abs(u), ay = Math.abs(v);
	const d = Math.max(ax * 0.866 + ay * 0.5, ay);
	const band = Math.exp(-((d - 0.62) ** 2) / 0.004);
	return [band];
}

function trail(u, v) {
	const t = (v + 1) * 0.5;
	const w = 0.55 * (1 - t) ** 0.65;
	const body = 1 - smooth(w * 0.35, w, Math.abs(u));
	const core = 1 - smooth(w * 0.08, w * 0.28, Math.abs(u));
	return [body * (0.35 + 0.65 * (1 - t)), 0.55 + 0.45 * core];
}

function impactFrame(t, u, v) {
	const grow = 0.18 + 0.62 * (1 - (1 - Math.min(t * 2.4, 1)) ** 3);
	const r = Math.hypot(u, v);
	const ang = Math.atan2(v, u);
	const spikes = grow * (0.45 + 0.55 * Math.abs(Math.cos(ang * 4 + t)) ** 2);
	let a = 1 - smooth(spikes * 0.5, spikes, r);
	if (t > 0.45) {
		const eat = noise(u * 5 + t * 3, v * 5 - t * 2);
		a *= smooth(t - 0.35, t + 0.15, eat + 0.2);
	}
	if (t > 0.88) a *= 1 - (t - 0.88) / 0.12;
	return [clamp(a, 0, 1)];
}

function drawFlipbook(name, grid, frameFn) {
	const side = 1024;
	const cell = side / grid;
	const rgba = Buffer.alloc(side * side * 4);
	const frames = grid * grid;
	for (let f = 0; f < frames; f++) {
		const t = f / (frames - 1);
		const cx = (f % grid) * cell;
		const cy = Math.floor(f / grid) * cell;
		for (let y = 0; y < cell; y++) {
			for (let x = 0; x < cell; x++) {
				const u = (x + 0.5) / cell * 2 - 1;
				const v = 1 - (y + 0.5) / cell * 2;
				const [a, val] = frameFn(t, u, v);
				put(rgba, side, cx + x, cy + y, a, val == null ? 1 : val);
			}
		}
	}
	writePng(path.join(OUT, name + ".flipbook.png"), side, side, rgba);
}

draw("AstralFlare", 256, flare);
draw("AstralGlow", 256, glow);
draw("AstralRing", 256, ring);
draw("AstralSlash", 256, slash);
draw("AstralClaw", 256, claw);
draw("AstralStreak", 256, streak);
draw("AstralTwirl", 256, twirl);
draw("AstralStar", 256, star);
draw("AstralDust", 256, dust);
draw("AstralHex", 256, hex);
draw("AstralTrail", 256, trail);
drawFlipbook("AstralImpact", 4, impactFrame);
console.log("wrote", fs.readdirSync(OUT).join(", "));
