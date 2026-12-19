--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- 2499.lua : Pharaoh, custom monster 2499.
--
-- The model comes with no effects of its own, so its look is built here: a sand-gold
-- aura behind the body, a slow vortex of sand climbing round it, gold dust on the skin,
-- warm light on the ground, and a ring of sand thrown out when it attacks.
--
-- Ship as 2499.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Enums = require("Enums")
local Helpers = require("Helpers")
local R = require("Registry")
local SkillEffects = require("SkillEffects")

-- Bones of its Biped skeleton.
local BONE_CHEST = 4        -- Bip001 Spine1
local BONE_STAFF = 30       -- Bone011, the staff, under the right hand

-- The middle of the staff's head, in Bone011's own space, so the light follows every swing.
local STAFF_HEAD_X, STAFF_HEAD_Y, STAFF_HEAD_Z = 150, 1, 0
local STAFF_LIGHT = { 0.55, 0.8, 1.0 }

local SAND = { 1.0, 0.78, 0.42 }

-- The vortex: grains on rings round the body, climbing and thinning out as they rise,
-- then starting again at the feet. Sizes are world units at scale 1.
local GRAINS = 28
local RING_MIN, RING_MAX = 55, 115
local RISE_HEIGHT = 280
local RISE_SPEED = 0.05     -- units per millisecond
local GRAIN_SIZE = 6

-- The attack ring: how long it takes to spread, and how far.
local BURST_TIME = 500
local BURST_FROM, BURST_TO = 40, 220

-- When the current attack's ring started, per instance.
local bursts = {}

local function PhaseOf(o)
	return (o.id % 997) * 7
end

-- One grain of the vortex or the ring, inside the open run of billboards.
local function Sand(x, y, z, size, lum)
	Map.Billboard(x, y, z, size, size, SAND[1] * lum, SAND[2] * lum, SAND[3] * lum)
end

-- ============================================================================
-- Once per spawn: a bounding box, so it can be clicked and is culled at the right
-- distance - the model carries none the client would use.
-- ============================================================================
Monster.OnCreate(function(o, m)
	o.boundingBoxMaxX = 140.0
	o.boundingBoxMaxY = 140.0
	o.boundingBoxMaxZ = 320.0
end)

-- ============================================================================
-- Before the body is drawn, so the body covers the middle of the aura and it shows
-- only round the edges.
-- ============================================================================
Monster.OnRender(function(o, m)
	SkillEffects.OnRender(o, m)

	local glow = Helpers.Texture(R, "glow")

	if not glow then
		return
	end

	local now = Monster.WorldTime()
	local s, a = o.scale, o.alpha
	local breath = math.sin(now * 0.0015 + PhaseOf(o)) * 0.15 + 0.85

	-- The aura, the vortex and the ring are one run of billboards in one texture.
	Map.BeginBillboards(glow)

	local cx, cy, cz = o:TransformPosition(BONE_CHEST, 0, 0, 0)

	if cx then
		local lum = 0.45 * breath * a
		Map.Billboard(cx, cy, cz, 170 * s, 210 * s, SAND[1] * lum, SAND[2] * lum, SAND[3] * lum)
	end

	local px, py, pz = o:GetPosition()

	for i = 1, GRAINS do
		local k = i / GRAINS
		local radius = (RING_MIN + (RING_MAX - RING_MIN) * ((i * 7) % GRAINS) / GRAINS) * s
		local ang = now * (0.0009 + 0.00012 * ((i * 3) % 5)) + k * math.pi * 2
		local h = (now * RISE_SPEED + k * RISE_HEIGHT * 3.7) % RISE_HEIGHT
		local fade = 1.0 - h / RISE_HEIGHT

		Sand(px + math.cos(ang) * radius, py + math.sin(ang) * radius, pz + (15 + h) * s,
			GRAIN_SIZE * s * (0.6 + 0.6 * fade), 0.9 * fade * a)
	end

	local t0 = bursts[o.id]

	if t0 then
		local t = (now - t0) / BURST_TIME

		if t >= 1.0 then
			bursts[o.id] = nil
		else
			local radius = (BURST_FROM + (BURST_TO - BURST_FROM) * t) * s

			for i = 0, 23 do
				local ang = i / 24 * math.pi * 2
				Sand(px + math.cos(ang) * radius, py + math.sin(ang) * radius, pz + 20 * s,
					10 * s * (1.0 - t * 0.5), (1.0 - t) * a)
			end
		end
	end

	Map.EndBillboards()

	o:AddTerrainLight(0.55 * a, 0.43 * a, 0.22 * a, 2)
end)

-- ============================================================================
-- After the body: both meshes once more, chrome and added, faint and breathing - a
-- dusting of gold on the skin. Then the point of light on the staff.
-- ============================================================================
Monster.OnRenderPost(function(o, m)
	local now = Monster.WorldTime()
	local s, a = o.scale, o.alpha
	local light = (math.sin(now * 0.0015 + PhaseOf(o)) * 0.02 + 0.07) * a

	m:BeginRender(a)

	for mesh = 0, m.meshCount - 1 do
		m:RenderMesh(mesh, Enums.RenderFlags.CHROME + Enums.RenderFlags.BRIGHT, a, mesh, light)
	end

	m:EndRender()

	local glow = Helpers.Texture(R, "glow")
	local sx, sy, sz = o:TransformPosition(BONE_STAFF, STAFF_HEAD_X, STAFF_HEAD_Y, STAFF_HEAD_Z)

	if glow and sx then
		local lum = (math.sin(now * 0.004 + PhaseOf(o)) * 0.1 + 0.9) * a

		-- The point sits inside the head's geometry, hence the pull towards the viewer.
		Map.BeginBillboards(glow)
		Map.Billboard(sx, sy, sz, 28 * s, 28 * s,
			STAFF_LIGHT[1] * 0.5 * lum, STAFF_LIGHT[2] * 0.5 * lum, STAFF_LIGHT[3] * 0.5 * lum, 20 * s)
		Map.Billboard(sx, sy, sz, 9 * s, 9 * s, lum, lum, lum, 22 * s)
		Map.EndBillboards()
	end
end)

-- ============================================================================
-- attackTime is 1 on an attack's first frame, which starts the ring. Its skill
-- (MonsterList AttackType 2123, Raining Arrow) is drawn by SkillEffects.
-- ============================================================================
Monster.OnAttack(function(o, m)
	if m.attackTime == 1 and bursts[o.id] == nil then
		bursts[o.id] = Monster.WorldTime()
	end

	SkillEffects.OnAttack(o, m)
end)
