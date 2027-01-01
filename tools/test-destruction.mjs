import fs from "node:fs";
import path from "node:path";

const root = path.resolve("C:/Users/GAMER/Desktop/jogodeluta");

function read(rel) {
	return fs.readFileSync(path.join(root, rel), "utf8");
}

function num(src, key) {
	const match = src.match(new RegExp(`${key}\\s*=\\s*([0-9.]+)`));
	if (!match) throw new Error(`missing ${key}`);
	return Number(match[1]);
}

function mag(x, y, z) {
	return Math.hypot(x, y, z);
}

function skipMark(part, minMark) {
	if (part.transparency >= 0.95 || part.broken) return true;
	if (part.kitWall) return false;
	return mag(part.x, part.y, part.z) < minMark;
}

function closestOnAabb(origin, center, size) {
	const half = size.map((v) => v / 2);
	return origin.map((v, i) => Math.min(center[i] + half[i], Math.max(center[i] - half[i], v)));
}

function inHitRange(origin, center, size, radius, hitHeight) {
	const closest = closestOnAabb(origin, center, size);
	const dx = closest[0] - origin[0];
	const dy = closest[1] - origin[1];
	const dz = closest[2] - origin[2];
	return Math.hypot(dx, dz) <= radius && Math.abs(dy) <= hitHeight;
}

function localWallBlocks(wallSize, origin, wallCenter, radius, cell, patchMin, hitHeight, cap) {
	const patch = Math.max(radius, patchMin);
	const [sx, sy, sz] = wallSize;
	const local = [origin[0] - wallCenter[0], origin[1] - wallCenter[1], origin[2] - wallCenter[2]];
	const xFace = Math.abs(Math.abs(local[0]) - sx / 2) <= Math.abs(Math.abs(local[2]) - sz / 2);
	const axis = xFace ? "X" : "Z";
	const sign = axis === "X" ? (local[0] >= 0 ? 1 : -1) : (local[2] >= 0 ? 1 : -1);
	const uSize = sy;
	const vSize = axis === "X" ? sz : sx;
	const extent = axis === "X" ? sx : sz;
	const uCount = Math.max(1, Math.ceil(uSize / cell));
	const vCount = Math.max(1, Math.ceil(vSize / cell));
	const uStep = uSize / uCount;
	const vStep = vSize / vCount;
	const pending = [];
	for (let iu = 0; iu < uCount; iu++) {
		for (let iv = 0; iv < vCount; iv++) {
			const u = -uSize / 2 + (iu + 0.5) * uStep;
			const v = -vSize / 2 + (iv + 0.5) * vStep;
			const point = axis === "X" ? [sign * (extent / 2), u, v] : [v, u, sign * (extent / 2)];
			const world = [wallCenter[0] + point[0], wallCenter[1] + point[1], wallCenter[2] + point[2]];
			const flat = Math.hypot(world[0] - origin[0], world[2] - origin[2]);
			if (flat <= patch && Math.abs(world[1] - origin[1]) <= hitHeight + cell) {
				pending.push(Math.hypot(world[0] - origin[0], world[1] - origin[1], world[2] - origin[2]));
			}
		}
	}
	pending.sort((a, b) => a - b);
	return Math.min(pending.length, cap);
}

function fullWallBlocks(wallSize, cell) {
	const [sx, sy, sz] = wallSize;
	const xFace = Math.max(1, Math.ceil(sy / cell)) * Math.max(1, Math.ceil(sz / cell));
	const zFace = Math.max(1, Math.ceil(sy / cell)) * Math.max(1, Math.ceil(sx / cell));
	return (xFace + zFace) * 2;
}

const cfg = read("src/shared/Config/DestructionConfig.luau");
const destruction = read("src/server/Services/DestructionService.luau");
const core = read("src/shared/Combat/CombatCore.luau");
const resolver = read("src/server/Services/CombatResolver.luau");
const arena = read("src/server/Services/ArenaService.luau");

const hitRadius = num(cfg, "HitRadius");
const hitHeight = num(cfg, "HitHeight");
const debrisCount = num(cfg, "DebrisCount");
const minMark = num(cfg, "MinMarkSize");
const maxBreaks = num(cfg, "MaxBreaksPerHit");
const wallCell = num(cfg, "WallCell");
const wallPatch = num(cfg, "WallPatch");
const wallBlocks = num(cfg, "WallBlocks");
const maxDebris = num(cfg, "MaxDebris");

const failures = [];
function check(name, ok, detail) {
	if (!ok) failures.push(`${name}: ${detail}`);
	else console.log(`ok  ${name}`);
}

check("punch radius is local", hitRadius <= 5, `HitRadius=${hitRadius}`);
check("punch height is local", hitHeight <= 6.5, `HitHeight=${hitHeight}`);
check("few debris per break", debrisCount <= 2, `DebrisCount=${debrisCount}`);
check("small parts can break", minMark <= 0.25, `MinMarkSize=${minMark}`);
check("punch breaks few pieces", maxBreaks <= 3, `MaxBreaksPerHit=${maxBreaks}`);
check("debris cap is modest", maxDebris <= 60, `MaxDebris=${maxDebris}`);

check(
	"glass is marked",
	!skipMark({ name: "Booth_Glass", x: 2.2, y: 4.4, z: 0.2, transparency: 0.35 }, minMark),
	"Booth_Glass still skipped",
);
check(
	"window glass is marked",
	!skipMark({ name: "Apt_Glass", x: 3.4, y: 4.1, z: 0.18, transparency: 0.35 }, minMark),
	"Apt_Glass still skipped",
);
check(
	"rat is marked",
	!skipMark({ name: "Rat", x: 0.9, y: 0.55, z: 1.3, transparency: 0 }, minMark),
	"Rat still skipped",
);
check(
	"large vehicle body is marked",
	!skipMark({ name: "Body", x: 8.4, y: 3.2, z: 18.5, transparency: 0 }, minMark),
	"large body still skipped",
);
check(
	"invisible helper stays skipped",
	skipMark({ name: "Helper", x: 1, y: 1, z: 1, transparency: 1 }, minMark),
	"invisible part became breakable",
);

const punchOrigin = [0, 3, 0];
const farCrate = inHitRange(punchOrigin, [8.2, 1.3, 0], [2.2, 2.2, 2.2], hitRadius, hitHeight);
const nearCrate = inHitRange(punchOrigin, [3.1, 1.3, 0], [2.2, 2.2, 2.2], hitRadius, hitHeight);
check("crate 8 studs away stays intact", !farCrate, "far crate still in punch range");
check("crate in front of the punch breaks", nearCrate, "near crate missed punch range");

const wallSize = [30, 37.5, 22];
const wallCenter = [18, 18.75, 0];
const wallOrigin = [2.2, 3, 0];
const wallHit = inHitRange(wallOrigin, wallCenter, wallSize, hitRadius, hitHeight);
const localBlocks = localWallBlocks(wallSize, wallOrigin, wallCenter, hitRadius, wallCell, wallPatch, hitHeight, wallBlocks);
const oldBlocks = fullWallBlocks(wallSize, 3.15);
check("near wall can be hit", wallHit, "local wall punch missed");
check("wall punch makes a local patch", localBlocks > 0 && localBlocks <= 6, `localBlocks=${localBlocks}`);
check("wall block cap is small", wallBlocks <= 6, `WallBlocks=${wallBlocks}`);
check("wall punch no longer shells the building", localBlocks < oldBlocks / 4, `local=${localBlocks} old=${oldBlocks}`);

const farWall = inHitRange([-6, 3, 0], [18, 18.75, 0], wallSize, hitRadius, hitHeight);
check("wall 8+ studs away stays intact", !farWall, "distant wall still in punch range");

check("debris cannot touch players", destruction.includes("chunk.CanTouch = false"), "debris still touchable");
check("debris no longer applies hit", !destruction.includes("DebrisHit") && !destruction.includes('kind = "Destroco"'), "debris damage path still present");
const skipMarkBody = destruction.slice(destruction.indexOf("local function skipMark"), destruction.indexOf("function DestructionService.markModel"));
check("glass skip removed", !skipMarkBody.includes("Glass"), "Glass skip still in skipMark");
check("window skip removed", !skipMarkBody.includes("Window"), "Window skip still in skipMark");
check("small-size skip removed", !destruction.includes("Magnitude < 2.6"), "old small skip still present");
check("large-size skip removed", !destruction.includes("Magnitude > 14"), "old large skip still present");
check("full wall hide removed", !destruction.includes('part:SetAttribute("Chunked"'), "whole-wall chunk flag still present");
check("fracture uses DebrisCount", destruction.includes("DestructionConfig.DebrisCount"), "fracture still hardcodes extra pieces");
check("strikeWorld ignores combat range", !core.includes("spec.range or DestructionConfig.HitRadius"), "strikeWorld still falls back to combat range");
check("resolver does not double-strike", !resolver.includes("strikeWorld"), "CombatResolver still strikes the world");
check("street props are breakable", !/put\("[^"]+",[^)]+false\)/.test(arena), "some street props are still unbreakable");
check("rat colors still exist", read("src/shared/Config/CityKitColors.luau").includes('["Rat"]'), "rat asset missing from kit colors");
check("glass and rat still break beside wall blocks", destruction.includes('string.find(name, "Glass"') && destruction.includes('string.find(name, "Rat"'), "fragile pieces can lose the break cap");

if (failures.length) {
	console.error("\nFAILED");
	for (const failure of failures) console.error(" - " + failure);
	process.exit(1);
}

console.log("\nall destruction checks passed");
console.log(JSON.stringify({ hitRadius, hitHeight, debrisCount, maxBreaks, localBlocks, oldBlocks }, null, 2));
