--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- Weather.lua : reusable ambient effects for custom maps.
--
-- The client skips every world it does not recognise, so a custom map gets no
-- weather at all; these presets are the client's own, redone for any map.
--
-- Each effect belongs to exactly one pass:
-- Map.OnRenderWorld   rain, snow, leaves, steam - drawn in world coordinates
-- Map.OnUpdate        motes and birds - spawned into the client's ambient and Boids slots
-- Map.OnRender        sandstorm, grade, storm - flat over the scene, under the UI
--
-- A preset's sound is a Registry name, looped while the preset runs; sound = false mutes it.
--
-- Weather.Snow()                       -- from the handler its pass belongs to
-- Weather.Snow({ count = 40 })         -- every preset takes overrides
--
-- Sizes are world units and a tile is 100. A PARTICLE multiplies by the texture's
-- pixel width instead (Width = pBitmap->Width * Scale), which is why the two paths
-- want different numbers for the same picture.
--
-- Ship as Weather.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Helpers = require("Helpers")
local R = require("Registry")
local Enums = require("Enums")

local Weather = {}

-- The one particle emitter; every preset below is this with different numbers.
-- rate is particles per FRAME - below one it is read as a probability.
local function Emit(cfg)
	local hx, hy, hz = Map.HeroPosition()

	-- Nothing before the world is up. HeroPosition returns nothing rather than a
	-- made up point, so this is the check that keeps weather out of the login screen.
	if not hx then
		return
	end

	-- A name from Registry, resolved here so the file is only read when something
	-- actually asks for this weather. No picture, nothing to draw.
	local texture = Helpers.Texture(R, cfg.texture)

	if not texture then
		return
	end

	local count = math.floor(cfg.rate)

	if math.random() < cfg.rate - count then
		count = count + 1
	end

	for i = 1, count do
		local x = hx + math.random(-cfg.radius, cfg.radius)
		local y = hy + math.random(-cfg.radius, cfg.radius)

		-- ground measures low/high from the terrain under the particle rather than from
		-- the player, so it follows a slope.
		local base = cfg.ground and Map.TerrainHeight(x, y) or hz
		local z = base + math.random(cfg.low, cfg.high)

		Map.SpawnParticle(texture, cfg.subType, cfg.scale, x, y, z, cfg.r, cfg.g, cfg.b)
	end
end

-- Fills in whatever the caller left out.
local function Merge(defaults, o)
	if not o then
		return defaults
	end

	local cfg = {}

	for k, v in pairs(defaults) do
		cfg[k] = v
	end

	for k, v in pairs(o) do
		cfg[k] = v
	end

	return cfg
end

-- A Registry sound, looped for as long as this is called every frame; nil or false plays nothing.
local function Loop(name)
	local id = name and Helpers.Sound(R, name)

	if id then
		Map.PlaySound(id, true)
	end
end

-- The same, once.
local function Once(name)
	local id = name and Helpers.Sound(R, name)

	if id then
		Map.PlaySound(id)
	end
end

-- Ground steam, the one preset the client has no counterpart for. Drawn rather than
-- spawned: the particle system picks behaviour by bitmap id, so a texture from our own
-- pool always gets its default branch and the sub type is ignored.
local STEAM =
{
	texture = "smoke",

	-- Frames. Long, because the whole point is that a puff hangs rather than blinks.
	life = 110,

	-- One puff every so many frames, and how far around the player they appear.
	every = 9, radius = 400,

	-- Opens from this to this, and drifts up by this much over the whole life.
	from = 30, to = 90, rise = 18,

	-- Off the ground on purpose: a flat quad at the terrain's own height is coplanar
	-- with it and looks buried, and a wide puff has to clear the slope it sits on.
	lift = 14,

	-- Peak brightness, reached a third of the way in. Near white because smoke01 is a
	-- very faint picture - an average of 14 out of 255.
	r = 1.0, g = 0.95, b = 0.85,
}

local puffs = {}
local puffTick = 0

-- Ground steam. Call once a frame from the map's Map.OnRenderWorld handler; it both
-- spawns and draws, and keeps its own pool between frames.
function Weather.Steam(o)
	local cfg = Merge(STEAM, o)
	local hx, hy = Map.HeroPosition()

	if not hx then
		return
	end

	local texture = Helpers.Texture(R, cfg.texture)

	if not texture then
		return
	end

	puffTick = puffTick + 1

	if puffTick >= cfg.every then
		puffTick = 0

		local x = hx + math.random(-cfg.radius, cfg.radius)
		local y = hy + math.random(-cfg.radius, cfg.radius)

		puffs[#puffs + 1] = { x = x, y = y, z = Map.TerrainHeight(x, y), life = cfg.life }
	end

	for i = #puffs, 1, -1 do
		local p = puffs[i]
		local t = 1 - p.life / cfg.life
		local size = cfg.from + (cfg.to - cfg.from) * t

		-- In over the first third, out over the rest. Squared on the way out so it
		-- thins away rather than switching off.
		local fade

		if t < 0.33 then
			fade = t / 0.33
		else
			fade = (1 - t) / 0.67
			fade = fade * fade
		end

		-- Flat, lying on the ground rather than standing up to face the camera. For
		-- ground steam that is the shape wanted, and it is also the only draw that works
		-- in this pass - see the note on the snow.
		Map.RenderPlane(texture, p.x, p.y, p.z + cfg.lift + cfg.rise * t, size, size, 0, 0, 0,
			cfg.r * fade, cfg.g * fade, cfg.b * fade, true)

		p.life = p.life - 1

		if p.life <= 0 then
			table.remove(puffs, i)
		end
	end
end

-- ============================================================================
-- Motes - the drifting specks of Tarkan and Aida. The script spawns them into the
-- client's ambient slots; on a custom map the client then drives them as on Tarkan.
local MOTES =
{
	model = "bug",

	-- The streak behind each, drawn by Weather.MoteTrails as the client's own trail looked: trailPoints points a 40 ms step apart, trailWidth wide, in the trail's colour.
	trail = "jointlaser01", trailPoints = 20, trailWidth = 30, trailR = 0.3, trailG = 0.15, trailB = 0.1,

	-- Tighter than the client's 512: all ten slots fill in one frame, which spreads a ring.
	radius = 260, scaleMin = 0.8, scaleMax = 1.1, speed = 2.5,

	slots = 10,

	r = 0.5, g = 0.5, b = 0.5,
}

-- Counts each slot's fills, so Weather.MoteTrails starts a refilled slot's streak afresh.
local moteFills = {}

-- SafeZone is a bit, not a value: a safe tile with a fence through it reads 5, so comparing
-- the whole number against 1 lets those through. No bit library in the sandbox, hence the
-- arithmetic Enums.lua prescribes.
local function SafeZone(x, y)
	return math.floor(Map.TerrainWall(x, y) / Enums.TerrainWall.SafeZone) % 2 == 1
end

-- The drifting insects. Call once a frame from Map.OnUpdate.
function Weather.Motes(o)
	local cfg = Merge(MOTES, o)
	local hx, hy = Map.HeroPosition()

	if not hx then
		return
	end

	-- Resolved on a map that is up; free once the slot is filled.
	local model = Helpers.Model(R, cfg.model)

	if not model then
		return
	end

	for i = 1, cfg.slots do
		local m = Map.Ambient(i)

		if m.live then
			-- The client moves these itself, so one that drifted onto a safe zone has to be
			-- dropped here - spawning away from one is not enough to keep them out of town.
			if SafeZone(m.positionX, m.positionY) then
				m.live = false
			end
		else
			-- The client's own rule for its insects: they keep off a plain safe zone and off
			-- anything from NoGround up; walls and characters do not stop them.
			local x = hx + math.random(-cfg.radius, cfg.radius)
			local y = hy + math.random(-cfg.radius, cfg.radius)
			local wall = Map.TerrainWall(x, y)

			if SafeZone(x, y) == false and wall < Enums.TerrainWall.NoGround then
				m.positionX = x
				m.positionY = y
				m.positionZ = Map.TerrainHeight(x, y)

				m.type = model
				m.scale = cfg.scaleMin + math.random() * (cfg.scaleMax - cfg.scaleMin)
				m.velocity = cfg.speed / m.scale
				m.gravity = 9 -- the flocking turn rate, degrees per frame
				m.subType = 0
				m.hiddenMesh = -1
				m.blendMesh = -1
				m.lifeTime = 100

				m.angleX = 0
				m.angleY = 0
				m.angleZ = math.random(0, 359)

				m:SetLight(cfg.r, cfg.g, cfg.b)
				m.alpha = 0
				m.alphaTarget = 1
				m.alphaEnable = true
				m.lightEnable = true
				m.billBoard = true

				-- Live last: the client picks the slot up the moment this is set.
				m.live = true
				moteFills[i] = (moteFills[i] or 0) + 1
			end
		end
	end
end

-- Each slot's streak, newest point first as flat x, y, z, and the fill it belongs to.
local trails = {}
local trailStep = -1

-- The streaks behind the motes. Call once a frame from Map.OnRenderWorld, with the same o as Weather.Motes: a point every 40 ms game step, the newest joined to the mote itself, dimming to nothing along the streak.
function Weather.MoteTrails(o)
	local cfg = Merge(MOTES, o)
	local tex = Helpers.Texture(R, cfg.trail)

	if not tex then
		return
	end

	local step = math.floor(Map.WorldTime() / 40)
	local advance = step ~= trailStep
	local length = cfg.trailPoints * 3

	trailStep = step

	Map.BeginBillboards(tex)

	for i = 1, cfg.slots do
		local m = Map.Ambient(i)

		if not m.live then
			trails[i] = nil
		else
			local t = trails[i]

			if not t or t.fill ~= moteFills[i] then
				t = { fill = moteFills[i] }
				trails[i] = t
			end

			local x, y, z = m.positionX, m.positionY, m.positionZ

			if advance then
				table.insert(t, 1, z)
				table.insert(t, 1, y)
				table.insert(t, 1, x)

				for k = #t, length + 1, -1 do
					t[k] = nil
				end
			end

			for k = 1, #t - 2, 3 do
				local fade = 1 - (k - 1) / length

				Map.Beam(x, y, z, t[k], t[k + 1], t[k + 2], cfg.trailWidth, cfg.trailR * fade, cfg.trailG * fade, cfg.trailB * fade)
				x, y, z = t[k], t[k + 1], t[k + 2]
			end
		end
	end

	Map.EndBillboards()
end

-- ============================================================================
-- Birds - Lorencia's, flown by the client in its Boids slots. The script fills a slot and runs
-- the dive-and-climb the client keys on its own bird model; the client flocks and moves them.
-- ============================================================================

local BIRDS =
{
	model = "bird",

	-- Lorencia's five, spawned this far around the player at 150..350 over the ground.
	count = 5, radius = 512,
	scale = 0.8, velocity = 1, gravity = 13,

	-- The flying band over the ground; the client's 200..600 is absolute, right for Lorencia only.
	low = 200, high = 600,

	-- Within soundRange of the player a bird calls each of these one frame in soundOneIn.
	sounds = { "bird1", "bird2" }, soundOneIn = 512, soundRange = 600,
}

-- The client's boid states in o.ai; 2, sitting on the ground, is one it does not move.
local FLY, DOWN, UP = 0, 1, 3

-- The client's MoveBird: near the player a bird dives to the ground and climbs away.
local function Bird(cfg, b, hx, hy, now)
	local ai = b.ai
	local ground = Map.TerrainHeight(b.positionX, b.positionY)
	local dx, dy = b.positionX - hx, b.positionY - hy
	local range = math.sqrt(dx * dx + dy * dy)

	if ai == FLY then
		-- Two seconds in every eight, a bird 200..400 from the player goes down.
		if now % 8192 < 2048 and range >= 200 and range <= 400 then
			ai = DOWN
		end

		b.velocity = 1
		b.positionZ = b.positionZ + math.random(-8, 7)

		if b.positionZ < ground + cfg.low then
			b.directionZ = 10
		elseif b.positionZ > ground + cfg.high then
			b.directionZ = -10
		end
	end

	if ai == DOWN then
		b.directionZ = -20

		if b.positionZ < ground then
			ai = UP
			b.velocity = 1.1
			b.directionZ = 20
		end
	end

	if ai == UP then
		b.positionZ = b.positionZ + math.random(-8, 7)
		b.velocity = b.velocity - 0.005

		if b.velocity <= 1 then
			ai = FLY
		end
	end

	b.ai = ai

	if range < cfg.soundRange then
		for _, name in ipairs(cfg.sounds) do
			if math.random(cfg.soundOneIn) == 1 then
				Once(name)
			end
		end
	end
end

-- Birds overhead. Call once a frame from Map.OnUpdate; the client has moved them by then.
function Weather.Birds(o)
	local cfg = Merge(BIRDS, o)
	local hx, hy = Map.HeroPosition()

	if not hx then
		return
	end

	local model = Helpers.Model(R, cfg.model)

	if not model then
		return
	end

	local now = Map.WorldTime()

	for i = 1, math.min(cfg.count, Map.BoidCount()) do
		local b = Map.Boid(i)

		if b.live then
			Bird(cfg, b, hx, hy, now)
		else
			local x = hx + math.random(-cfg.radius, cfg.radius)
			local y = hy + math.random(-cfg.radius, cfg.radius)

			b.positionX = x
			b.positionY = y
			b.positionZ = Map.TerrainHeight(x, y) + math.random(150, 349)
			b.angleX, b.angleY, b.angleZ = 0, 0, 0
			b.directionX, b.directionY, b.directionZ = 0, 0, 0

			b.type = model
			b.scale = cfg.scale
			b.shadowScale = 10
			b.velocity = cfg.velocity
			b.gravity = cfg.gravity
			b.ai = FLY
			b.subType = 0
			b.lifeTime = 0
			b.timer = math.random() * 3.14
			b.hiddenMesh = -1
			b.blendMesh = -1

			b:SetLight(0.5, 0.5, 0.5)
			b.lightEnable = true
			b.alpha = 0
			b.alphaTarget = 1
			b.alphaEnable = true

			-- Live last: the client flies the slot from its next pass on.
			b.live = true
		end
	end
end

-- ============================================================================
-- Sandstorm - two sheets drawn flat over the finished world, as the client draws
-- Tarkan's. Called from Map.OnRender; the update pass is too early.
--
-- The blend is additive, so a layer can only brighten and the 0.3 tint is the whole
-- of what keeps it from washing the map out.
-- ============================================================================

local SANDSTORM =
{
	near = "sand01", far = "sand02",
	-- The client draws 640x435 and leaves the bar strip clear; we cover the full
	-- height instead and let the interface paint over it.
	width = 640, height = 480,
	r = 0.3, g = 0.3, b = 0.25, a = 0.5,
	period = 100000,
	slow = 0.0002, fast = 0.001,
	sound = "desert",
}

-- The two scrolling sheets. Call once a frame from Map.OnRender - the 2D pass over
-- the finished scene.
function Weather.Sandstorm(o)
	local cfg = Merge(SANDSTORM, o)
	Loop(cfg.sound)

	local near = Helpers.Texture(R, cfg.near)
	local far = Helpers.Texture(R, cfg.far)

	if not near or not far then
		return
	end

	local t = Map.WorldTime() % cfg.period

	-- One wide blurred sheet, then the fine one over it five times faster. The two
	-- sliding over each other at different speeds are what makes it read as moving air
	-- rather than a texture on glass.
	Map.RenderOverlay(near, t * cfg.slow, 0, 0.3, 0.3, cfg.r, cfg.g, cfg.b, cfg.a, cfg.width, cfg.height)
	Map.RenderOverlay(far, t * cfg.fast, 0, 3.0, 2.0, cfg.r, cfg.g, cfg.b, cfg.a, cfg.width, cfg.height)
end

-- ============================================================================
-- Grade - a colour wash and a vignette over the finished scene, from Map.OnRender.
-- Flat rectangles only, no art; the vignette is edge bands, so the corners come out
-- darkest for free where two overlap.
--
-- Weather.Grade()                                   -- warm, subtle
-- Weather.Grade({ tint = 0x102040, tintAlpha = 40 }) -- cold night
-- ============================================================================

local GRADE =
{
	width = 640, height = 480,

	-- 0xRRGGBB and a 0..255 strength. Low numbers: this should read as light, not as
	-- a coloured pane over the screen.
	tint = 0x2A1C0E, tintAlpha = 26,

	-- How far the darkening reaches in from each edge, how black it gets there, and
	-- how many steps the falloff is drawn in. More bands is smoother and costs one
	-- rectangle each.
	vignette = 130, vignetteAlpha = 70, bands = 10,
}

-- Named looks, so a map picks one by name instead of carrying numbers.
-- Weather.Grade("coldNight")   /   Weather.Grade("sepiaDusk", { vignetteAlpha = 110 })
Weather.Look =
{
	off        = { tintAlpha = 0, vignetteAlpha = 0 },
	vignette   = { tintAlpha = 0 },
	warm       = {},
	warmStrong = { tintAlpha = 55, vignetteAlpha = 110 },
	coldNight  = { tint = 0x102040, tintAlpha = 45, vignetteAlpha = 90 },
	sepiaDusk  = { tint = 0x3A2410, tintAlpha = 60, vignetteAlpha = 80 },
	bleached   = { tint = 0xC8C8D0, tintAlpha = 30, vignetteAlpha = 60 },
}

-- Takes a look by name, a table of its own, or a name plus overrides.
function Weather.Grade(o, extra)
	if type(o) == "string" then
		local look = Weather.Look[o]

		if not look then
			error("unknown look '" .. o .. "'")
		end

		o = extra and Merge(look, extra) or look
	end

	local cfg = Merge(GRADE, o)
	local w, h = cfg.width, cfg.height

	if cfg.tintAlpha > 0 then
		Map.RenderRect(0, 0, w, h, cfg.tint * 256 + cfg.tintAlpha)
	end

	if cfg.vignette <= 0 or cfg.bands < 1 then
		return
	end

	local step = cfg.vignette / cfg.bands

	for i = 1, cfg.bands do
		-- Strongest at the edge, nothing at the inner end. Squared so the falloff
		-- leans toward the rim instead of greying the middle of the screen.
		local t = (cfg.bands - i + 1) / cfg.bands
		local a = math.floor(cfg.vignetteAlpha * t * t / cfg.bands + 0.5)

		if a > 0 then
			local d = step * (i - 1)
			local colour = a   -- black; the alpha is the whole colour here

			Map.RenderRect(0, d, w, step, colour)                    -- top
			Map.RenderRect(0, h - d - step, w, step, colour)         -- bottom
			Map.RenderRect(d, 0, step, h, colour)                    -- left
			Map.RenderRect(w - d - step, 0, step, h, colour)         -- right
		end
	end
end

-- ============================================================================
-- Falling weather - rain, snow, leaves, as the client keeps them: a pool of eighty
-- drifting quads, each drawn inside the 3D pass.
--
-- Driven from Map.OnRenderWorld, because drawing is part of the step and that is the
-- only handler inside the 3D pass. Sizes are world units, a tile being 100.
-- ============================================================================

-- One pool per preset, kept between frames.
local pools = {}

-- The slot table a preset keeps between frames, created on first use. Called only
-- by Fall.
local function Pool(name)
	local p = pools[name]

	if not p then
		p = {}
		pools[name] = p
	end

	return p
end

-- The shared step: fill the empty slots, move the live ones, draw them. All three
-- parts belong to the preset, so this stays the only place the loop lives.
local function Fall(name, cfg)
	local hx, hy, hz = Map.HeroPosition()

	if not hx then
		return
	end

	local texture = Helpers.Texture(R, cfg.texture)

	if not texture then
		return
	end

	local pool = Pool(name)

	for i = 1, cfg.count do
		local d = pool[i]

		if not d then
			d = {}
			pool[i] = d
			cfg.spawn(cfg, d, hx, hy, hz)

			-- Stagger the first fall, or the whole sheet arrives in one line.
			d.z = d.z - math.random(0, 500)
		end

		if cfg.move(cfg, d, hx, hy, hz) == false then
			cfg.spawn(cfg, d, hx, hy, hz)
		end

		cfg.draw(cfg, d, texture)
	end
end

-- Velocity is (0, 0, -speed) turned about the X axis, which is what gives the slant.
-- Rotating that by angle a leaves y = speed*sin(a) and z = -speed*cos(a).
local function Slant(d, degrees, speed)
	local rad = math.rad(degrees)

	d.angleX = degrees
	d.vx = 0
	d.vy = speed * math.sin(rad)
	d.vz = -speed * math.cos(rad)
end

-- ============================================================================
-- Rain, from the pair Lorencia and Heaven share:
-- spawn  hero + (+-800, -500..+900, +200..+400), angle -30 about X, fall 20..44
-- move   below the ground it dies and leaves one splash ten units up
-- draw   a plane one wide by twenty tall, turned by the same angle
--
-- The splash rings are drawn here rather than spawned: the client's own carry their
-- behaviour on its bitmap id, which a copy of ours cannot reach.
-- ============================================================================

local splashes = {}

local RAIN =
{
	count = 80,
	texture = "raindrop",
	sound = "rain",
	splash = "splash1", splash2 = "splash2",
	slant = -30, speedMin = 20, speedMax = 44,
	width = 1, height = 20,

	-- The ring: how long it lives in frames, and how wide it opens.
	splashLife = 8, splashFrom = 4, splashTo = 14,

	spawn = function(cfg, d, hx, hy, hz)
		d.x = hx + math.random(-800, 799)
		d.y = hy + math.random(-500, 899)
		d.z = hz + math.random(200, 399)
		Slant(d, cfg.slant, math.random(cfg.speedMin, cfg.speedMax))
	end,

	move = function(cfg, d, hx, hy, hz)
		d.x = d.x + d.vx
		d.y = d.y + d.vy
		d.z = d.z + d.vz

		local ground = Map.TerrainHeight(d.x, d.y)

		if d.z >= ground then
			return true
		end

		splashes[#splashes + 1] =
		{
			x = d.x, y = d.y, z = ground + 10,
			life = cfg.splashLife,
			second = math.random(4) ~= 1,
		}

		return false
	end,

	draw = function(cfg, d, texture)
		Map.RenderPlane(texture, d.x, d.y, d.z, cfg.width, cfg.height, d.angleX, 0, 0)
	end,
}

-- Draws and ages the rings left where drops landed. Called by Weather.Rain, which is
-- what fills the list from its move step.
local function DrawSplashes(cfg)
	local first = Helpers.Texture(R, cfg.splash)
	local second = Helpers.Texture(R, cfg.splash2)

	if not first or not second then
		return
	end

	for i = #splashes, 1, -1 do
		local s = splashes[i]
		local t = 1 - s.life / cfg.splashLife
		local size = cfg.splashFrom + (cfg.splashTo - cfg.splashFrom) * t
		local fade = 1 - t

		-- The ring is 32x16, already squashed for a camera facing quad, so flat on the
		-- ground it needs a quad twice as deep to come out round. The spray is square.
		--
		-- Alpha blended, not added - both carry a real alpha channel.
		if s.second then
			Map.RenderPlane(second, s.x, s.y, s.z, size, size, 0, 0, 0, fade, fade, fade)
		else
			Map.RenderPlane(first, s.x, s.y, s.z, size, size * 2, 0, 0, 0, fade, fade, fade)
		end

		s.life = s.life - 1

		if s.life <= 0 then
			table.remove(splashes, i)
		end
	end
end

-- Rain and its splashes. Call once a frame from Map.OnRenderWorld.
function Weather.Rain(o)
	local cfg = Merge(RAIN, o)

	Fall("rain", cfg)
	DrawSplashes(cfg)
	Loop(cfg.sound)
end

-- ============================================================================
-- Snow, from Devias:
-- spawn  the same box as the rain, angle -30, fall 8..23
-- size   five world units, one flake in ten the other picture at ten
--
-- The pictures are Devias' own leaf01/leaf02, named in Registry so the preset is not
-- tied to the folder of the map it runs on.
-- ============================================================================

local SNOW =
{
	count = 80,
	texture = "snowflake1", texture2 = "snowflake2", rareOneIn = 10,
	sound = "wind",
	slant = -30, speedMin = 8, speedMax = 23,

	-- Half the client's five and ten: its RenderSprite halves what it is given, and
	-- RenderPlane does not.
	size = 2.5, size2 = 5,

	spawn = function(cfg, d, hx, hy, hz)
		d.x = hx + math.random(-800, 799)
		d.y = hy + math.random(-500, 899)
		d.z = hz + math.random(200, 399)
		d.rare = math.random(cfg.rareOneIn) == 1
		Slant(d, cfg.slant, math.random(cfg.speedMin, cfg.speedMax))
	end,

	move = function(cfg, d, hx, hy, hz)
		d.x = d.x + d.vx
		d.y = d.y + d.vy
		d.z = d.z + d.vz

		return d.z >= Map.TerrainHeight(d.x, d.y)
	end,

	-- A plane, not the client's camera facing quad: RenderSprite applies the camera
	-- matrix itself and our pass already carries it, so the quad lands nowhere.
	draw = function(cfg, d, texture)
		local size = d.rare and cfg.size2 or cfg.size
		local which = d.rare and Helpers.Texture(R, cfg.texture2) or texture

		if which then
			Map.RenderPlane(which, d.x, d.y, d.z, size, size, d.angleX, 0, 0, 1, 1, 1, true)
		end
	end,
}

-- Snow. Call once a frame from Map.OnRenderWorld.
function Weather.Snow(o)
	local cfg = Merge(SNOW, o)

	Fall("snow", cfg)
	Loop(cfg.sound)
end

-- ============================================================================
-- Leaves, from Lorencia. Unlike the two above they drift and tumble rather than
-- falling on a slant, and die by distance rather than by hitting the ground:
-- spawn  hero + (+-800, -500..+900, +50..+350), a sideways drift and a turning
--        force per axis, with the start point remembered
-- move   both wander a little each frame; dies about 450 units from the start
-- draw   a plane three by three, turned by its angle
--
-- The client measures from the camera; the hero position stands in for it here.
-- ============================================================================

local LEAVES =
{
	count = 80,
	texture = "leaf",
	sound = "wind",
	width = 3, height = 3,
	range = 200000,

	spawn = function(cfg, d, hx, hy, hz)
		d.x = hx + math.random(-800, 799)
		d.y = hy + math.random(-500, 899)
		d.z = hz + math.random(50, 349)

		d.startX, d.startY, d.startZ = d.x, d.y, d.z

		d.vx = -math.random(64, 127) * 0.1

		if d.y < hy + 400 then
			d.vx = -d.vx + 3.2
		end

		d.vy = math.random(-16, 15) * 0.1
		d.vz = math.random(-16, 15) * 0.1

		d.tx = math.random(-8, 7) * 0.1
		d.ty = math.random(-32, 31) * 0.1
		d.tz = math.random(-8, 7) * 0.1

		d.angleX, d.angleY, d.angleZ = 0, 0, 0
	end,

	move = function(cfg, d, hx, hy, hz)
		d.vx = d.vx + math.random(-8, 7) * 0.1
		d.vy = d.vy + math.random(-8, 7) * 0.1
		d.vz = d.vz + math.random(-8, 7) * 0.1

		d.x = d.x + d.vx
		d.y = d.y + d.vy
		d.z = d.z + d.vz

		d.tx = d.tx + math.random(-4, 3) * 0.02
		d.ty = d.ty + math.random(-8, 7) * 0.02
		d.tz = d.tz + math.random(-4, 3) * 0.02

		d.angleX = d.angleX + d.tx
		d.angleY = d.angleY + d.ty
		d.angleZ = d.angleZ + d.tz

		local rx, ry, rz = d.startX - d.x, d.startY - d.y, d.startZ - d.z

		return (rx * rx + ry * ry + rz * rz) < cfg.range
	end,

	draw = function(cfg, d, texture)
		Map.RenderPlane(texture, d.x, d.y, d.z, cfg.width, cfg.height, d.angleX, d.angleY, d.angleZ)
	end,
}

-- Drifting leaves. Call once a frame from Map.OnRenderWorld.
function Weather.Leaves(o)
	local cfg = Merge(LEAVES, o)

	Fall("leaves", cfg)
	Loop(cfg.sound)
end

-- ============================================================================
-- Storm, from world 9's: a blue ground flash near the player now and then. The bolt, the screen flash, the darkening and the thunder are ours - the bolt drawn out of Effect\JointThunder01.jpg by Weather.StormBolt.
-- ============================================================================

local STORM =
{
	-- Milliseconds between strikes, drawn anew after each one.
	everyMin = 5000, everyMax = 15000,

	-- A strike flickers this many times; each flash lasts flashLength ms, flashGap apart.
	flashesMin = 1, flashesMax = 3, flashLength = 110, flashGap = 60,

	-- World 9's ground flash: within radius of the player, lumMin..lumMax times the tint, range in tiles.
	radius = 600, lumMin = 0.4, lumMax = 1.5, r = 0.2, g = 0.3, b = 0.5, range = 12,

	-- 0xRRGGBB and 0..255: the sky between strikes, and a strike at full brightness.
	width = 640, height = 480,
	dark = 0x0A1020, darkAlpha = 50,
	flash = 0xD0DCFF, flashAlpha = 120,

	-- Thunder trails the flash by thunderMin..thunderMax ms, as if the strike were that far off.
	thunderMin = 400, thunderMax = 2500,
	thunder = { "thunder1", "thunder2", "thunder3" },

	-- A jagged bolt from boltHeight over the strike, its top up to boltDrift aside, in boltSegments pieces kinked up to boltJitter; a glow boltGlow wide and a core boltCore wide. bolt = false leaves the flash alone.
	bolt = true, boltHeight = 1200, boltDrift = 300, boltGlow = 50, boltCore = 10, boltSegments = 12, boltJitter = 90,
}

local strike = {}

-- A jagged line from one point to another as a flat list of x, y, z: kinks up to jitter aside, widest halfway, none at the ends.
local function BoltPath(x1, y1, z1, x2, y2, z2, segments, jitter)
	local path = { x1, y1, z1 }

	for i = 1, segments - 1 do
		local t = i / segments
		local reach = jitter * math.sin(t * math.pi)

		path[#path + 1] = x1 + (x2 - x1) * t + (math.random() * 2 - 1) * reach
		path[#path + 1] = y1 + (y2 - y1) * t + (math.random() * 2 - 1) * reach
		path[#path + 1] = z1 + (z2 - z1) * t
	end

	path[#path + 1] = x2
	path[#path + 1] = y2
	path[#path + 1] = z2

	return path
end

-- Lightning and thunder. Call once a frame from Map.OnRender, with Weather.StormBolt in Map.OnRenderWorld for the bolt (and Weather.Rain there for the drops and their sound).
function Weather.Storm(o)
	local cfg = Merge(STORM, o)
	local hx, hy = Map.HeroPosition()

	if not hx then
		return
	end

	local now = Map.WorldTime()

	if not strike.next then
		strike.next = now + math.random(cfg.everyMin, cfg.everyMax)
	end

	if now >= strike.next then
		-- A strike still waiting for its thunder would lose it; let it roll now.
		if strike.thunderAt then
			Once(strike.sound)
		end

		strike.start = now
		strike.boltFlash = nil
		strike.flashes = math.random(cfg.flashesMin, cfg.flashesMax)
		strike.lum = cfg.lumMin + math.random() * (cfg.lumMax - cfg.lumMin)
		strike.x = hx + math.random(-cfg.radius, cfg.radius)
		strike.y = hy + math.random(-cfg.radius, cfg.radius)
		strike.ground = Map.TerrainHeight(strike.x, strike.y)
		strike.topX = strike.x + math.random(-cfg.boltDrift, cfg.boltDrift)
		strike.topY = strike.y + math.random(-cfg.boltDrift, cfg.boltDrift)
		strike.sound = cfg.thunder[math.random(#cfg.thunder)]
		strike.thunderAt = now + math.random(cfg.thunderMin, cfg.thunderMax)
		strike.next = now + math.random(cfg.everyMin, cfg.everyMax)
	end

	-- Which flash of the flicker this is and how far into it; each one weaker than the last.
	local bright = 0

	if strike.start then
		local period = cfg.flashLength + cfg.flashGap
		local k = math.floor((now - strike.start) / period)
		local into = now - strike.start - k * period

		if k < strike.flashes and into < cfg.flashLength then
			local fade = 1 - into / cfg.flashLength
			bright = strike.lum * fade * fade / (k + 1)
		end
	end

	if cfg.darkAlpha > 0 then
		Map.RenderRect(0, 0, cfg.width, cfg.height, cfg.dark * 256 + cfg.darkAlpha)
	end

	if bright > 0 then
		Map.AddTerrainLight(strike.x, strike.y, cfg.r * bright, cfg.g * bright, cfg.b * bright, cfg.range)
		Map.RenderRect(0, 0, cfg.width, cfg.height, cfg.flash * 256 + math.floor(cfg.flashAlpha * math.min(bright, 1)))
	end

	-- For Weather.StormBolt in the world pass; every flash of the flicker gets a path of its own.
	if cfg.bolt and bright > 0 then
		local flash = math.floor((now - strike.start) / (cfg.flashLength + cfg.flashGap))

		if strike.boltFlash ~= flash or not strike.boltPath then
			strike.boltFlash = flash
			strike.boltPath = BoltPath(strike.topX, strike.topY, strike.ground + cfg.boltHeight, strike.x, strike.y, strike.ground, cfg.boltSegments, cfg.boltJitter)
		end

		strike.boltBright, strike.boltGlow, strike.boltCore = bright, cfg.boltGlow, cfg.boltCore
	else
		strike.boltBright = 0
	end

	if strike.thunderAt and now >= strike.thunderAt then
		Once(strike.sound)
		strike.thunderAt = nil
	end
end

-- The storm's bolt, from Map.OnRenderWorld: a bluish glow and a white core along one path, and a flare where it lands.
function Weather.StormBolt()
	local bright = strike.boltBright or 0
	local path = strike.boltPath

	if bright <= 0 or not path then
		return
	end

	local tex = Helpers.Texture(R, "thunder")

	if tex then
		local lum = math.min(bright, 1)

		Map.BeginBillboards(tex)

		for i = 1, #path - 3, 3 do
			Map.Beam(path[i], path[i + 1], path[i + 2], path[i + 3], path[i + 4], path[i + 5], strike.boltGlow, 0.4 * lum, 0.5 * lum, lum)
		end

		for i = 1, #path - 3, 3 do
			Map.Beam(path[i], path[i + 1], path[i + 2], path[i + 3], path[i + 4], path[i + 5], strike.boltCore, lum, lum, lum)
		end

		Map.EndBillboards()
	end

	local glow = Helpers.Texture(R, "glow")

	if glow then
		local n = #path
		local lum = math.min(bright, 1)

		Map.RenderBillboard(glow, path[n - 2], path[n - 1], path[n] + 20, 90, 90, 0.5 * lum, 0.6 * lum, lum)
	end
end

-- For anything the presets do not cover. No defaults, so every field has to be given;
-- texture is a name from Registry, and ground = true measures low/high from terrain.
-- Weather.Emit({ texture = "smoke", subType = 0, scale = 1.0, rate = 1,
--                radius = 600, low = 0, high = 400, r = 1, g = 1, b = 1 })
Weather.Emit = Emit

return Weather
