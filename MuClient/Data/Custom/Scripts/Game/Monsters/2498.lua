--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- 2498.lua : Hydra, custom monster 2498 - the game's own Hydra (monster 49) redone as a custom
-- monster:
--
-- OnCreate      its bounding box, and the head beams as a blend mesh at light 0
-- OnRender      the beams fade in while it attacks; two lights on the head bone; the lasers
-- OnRenderPost  a second pass over two meshes on top of the body - the lit skin and
--               the head crystal
-- OnAttack      the head laser every 5th attack frame, and a nine way laser fan on
--               the boss skill - rows of sparks the script draws, as the client draws its own
--
-- Ship as 2498.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Enums = require("Enums")
local Helpers = require("Helpers")
local R = require("Registry")

local BONE_HEAD = 63

-- The second render pass: mesh 0 is the body, drawn again with the model's own texture 6
-- (the lit skin), and mesh 3 is the head crystal, chrome + bright with a scrolling V.
local MESH_BODY = 0
local MESH_CRYSTAL = 3
local TEXTURE_LIT_SKIN = 6

-- The head beams are geometry, mesh 5 of the model. As the blend mesh it is drawn
-- additively at blendMeshLight - invisible at 0, full beam at 1 - instead of solid and
-- always on.
local MESH_BEAMS = 5

local BOX_MAX = { 100.0, 100.0, 150.0 }

local LIGHT_OFFSET_Z = 20.0

local SKILL_BOSS = Enums.Skill.Boss

-- The lasers, as the client draws its own: LASER_SPARKS sprites of spark03, LASER_GAP apart along the laser's heading, for LASER_STEPS game steps of 40 ms, in the client's colour for each kind whatever light it is made with.
local LASER_SPARKS, LASER_GAP, LASER_STEPS, LASER_SCALE, LASER_LIGHT_RANGE = 20, 50, 20, 16, 2
local LASER_BLUE = { 0.5, 0.7, 1.0 }
local LASER_ORANGE = { 1.0, 0.4, 0.2 }

local lasers = {}
local lasersDrawnAt

-- (0, -gap, 0) turned by angles in degrees, the way the client's AngleMatrix turns an effect's direction.
local function Heading(ax, ay, az, gap)
	local sr, cr = math.sin(math.rad(ax)), math.cos(math.rad(ax))
	local sp, cp = math.sin(math.rad(ay)), math.cos(math.rad(ay))
	local sy, cy = math.sin(math.rad(az)), math.cos(math.rad(az))

	return -gap * (sr * sp * cy - cr * sy), -gap * (sr * sp * sy + cr * cy), -gap * (sr * cp)
end

local function Laser(x, y, z, ax, ay, az, colour)
	local dx, dy, dz = Heading(ax, ay, az, LASER_GAP)

	lasers[#lasers + 1] = { x = x, y = y, z = z, dx = dx, dy = dy, dz = dz, colour = colour, dieAt = Map.WorldTime() + LASER_STEPS * 40 }
end

-- Every live laser once a frame, from whichever Hydra is drawn first: a laser outlasts the attack that made it, and a sprite needs a drawn object to hang on.
local function DrawLasers(o)
	local now = Map.WorldTime()

	if lasersDrawnAt == now then
		return
	end

	lasersDrawnAt = now

	local spark = Helpers.Texture(R, "spark03")

	for i = #lasers, 1, -1 do
		local l = lasers[i]

		if now >= l.dieAt then
			table.remove(lasers, i)
		elseif spark then
			local x, y, z = l.x, l.y, l.z
			local r, g, b = l.colour[1], l.colour[2], l.colour[3]

			for k = 1, LASER_SPARKS do
				o:SpawnSprite(spark, LASER_SCALE, 0, 0, 1, 1, 1, x, y, z, r, g, b)
				Map.AddTerrainLight(x, y, r, g, b, LASER_LIGHT_RANGE)
				x, y, z = x + l.dx, y + l.dy, z + l.dz
			end
		end
	end
end

-- ============================================================================
-- Once per spawn. The bounding box decides how far away the monster can be clicked
-- and when it is culled.
-- ============================================================================
Monster.OnCreate(function(o, m)
	o.boundingBoxMaxX = BOX_MAX[1]
	o.boundingBoxMaxY = BOX_MAX[2]
	o.boundingBoxMaxZ = BOX_MAX[3]

	-- Both of these, or the head beams are permanently on.
	o.blendMesh = MESH_BEAMS
	o.blendMeshLight = 0.0

	-- The shadow pass would draw the beams too, as black bars across the floor.
	o.renderShadow = false
	o.enableShadow = false
	m.hideShadow = true
end)

-- ============================================================================
-- Every drawn frame: the beams ramp by 0.1 a frame, up while it attacks and down
-- after, the two lights sit on the head bone, and every live laser is drawn.
-- ============================================================================
Monster.OnRender(function(o, m)
	local action = o.currentAction
	local attacking = action >= Enums.Action.Attack1 and action <= Enums.Action.Attack2
	local light = o.blendMeshLight + (attacking and 0.1 or -0.1)

	if light > 1.0 then light = 1.0 end
	if light < 0.0 then light = 0.0 end

	o.blendMeshLight = light

	local x, y, z = o:TransformPosition(BONE_HEAD, 0, 0, LIGHT_OFFSET_Z)

	local lightning, shiny = Helpers.Texture(R, "lightning2"), Helpers.Texture(R, "shiny03")

	if x and lightning and shiny then
		Helpers.RenderLightAt(o, lightning, 1.0, x, y, z)
		Helpers.RenderLightAt(o, shiny, 4.0, x, y, z)
	end

	DrawLasers(o)
end)

-- ============================================================================
-- After the body is drawn: the two extra mesh passes that make the Hydra look like
-- the Hydra. From OnRender they would end up underneath the body.
-- ============================================================================
Monster.OnRenderPost(function(o, m)
	local light = math.sin(Map.WorldTime() * 0.002) * 0.3 + 0.5

	-- World time truncated before the remainder, as the client does.
	local scroll = math.floor(Map.WorldTime()) % 100 * 0.01

	m:BeginRender(o.alpha)
	m:RenderMesh(MESH_BODY, Enums.RenderFlags.TEXTURE, o.alpha, 0, light, o.blendMeshTexCoordU, o.blendMeshTexCoordV, m:TextureIndex(TEXTURE_LIT_SKIN))
	m:RenderMesh(MESH_CRYSTAL, Enums.RenderFlags.CHROME + Enums.RenderFlags.BRIGHT, o.alpha, 3, light, o.blendMeshTexCoordU, -scroll)
	m:EndRender()
end)

-- ============================================================================
-- Every frame of the attack. attackTime counts up from 1, so "% 5 == 1" fires at
-- 1, 6 and 11, and "== 1" is the first frame.
-- ============================================================================
Monster.OnAttack(function(o, m)
	if m.attackTime % 5 == 1 then
		local x, y, z = o:TransformPosition(BONE_HEAD, 0, 0, 0)

		if x then
			Laser(x, y, z, o.angleX, o.angleY, o.angleZ, LASER_ORANGE)
		end
	end

	-- The nine way fan, once, on the first frame of a boss skill attack.
	if m.skill == SKILL_BOSS and m.attackTime == 1 then
		local px, py, pz = o:GetPosition()
		local az = o.angleZ + 20.0

		for i = 1, 9 do
			az = az + 40.0

			Laser(px, py, pz + 50.0, o.angleX, o.angleY, az, LASER_BLUE)
		end
	end
end)
