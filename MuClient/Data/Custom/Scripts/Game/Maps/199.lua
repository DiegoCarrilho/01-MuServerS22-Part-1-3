--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- 199.lua : Lost Land of Tarkan (map 199, Data\World200).
--
-- The world's scenery is Tarkan's - the model names inside the BMDs read
-- Data2\Object9\... - but it places almost none of the animated pieces. Of the 22
-- types 160.lua drives, only type 82 is placed here (8 of them): Object83.bmd, the
-- sunray, which gets the same treatment as on Tarkan.
--
-- Types 93 and 94 are NOT Tarkan's P2-3 pair. They are the map author's own models
-- (Tanarisruinwall_01.jpg, Tanarisgate.jpg), so they get none of its animation;
-- 94 is the temple roof.
--
-- Weather is Tarkan's: the drifting motes and the sandstorm sheet.
--
-- Ship as 199.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Helpers = require("Helpers")
local Weather = require("Weather")
local R = require("Registry")

-- ============================================================================
-- Roofs, two ways - a type is handled everywhere it stands, a rectangle only where
-- it is drawn.
--
-- ROOFS is for a model that is a roof wherever it appears: every one of them opens
-- when the hero walks under it, no coordinates needed. whole = true opens every slab
-- of that building together; without it only the slabs over the hero open. upper = true
-- also opens whatever stands on the building above its roof.
--
-- BUILDINGS is for the cases a type cannot express - a model used both as a roof
-- and as something else, or one building out of many pieces. A rectangle listed
-- here wins over ROOFS for the objects inside it.
-- ============================================================================
local ROOFS =
{
	-- Object95.bmd, the temple roof. 18 of them across the map. They stand 240 over the floor
	-- the hero walks (440 against 200), which the Helpers defaults for below/above cover.
	-- Four slabs make one temple roof; with whole, sizeX/sizeY are the reach from the
	-- outermost slabs to the walls. upper also opens what hangs over the hero in the
	-- pyramid - the wall tier at 400, the stone and the gems on top.
	[94] =
	{
		sizeX = 150, sizeY = 150, whole = true, upper = true,

		per =
		{
			-- The pyramid. A gem (186.51, z 607) and a cobra (186.68, z 454) stand just past
			-- its footprint over the entrance, so it opens a tile sooner and takes them with it.
			{ x = 184, y = 23, early = 100 },
		},
	},
}

local BUILDINGS =
{
}

-- upper has to see objects of every type standing on a roof, not only the roof types.
Helpers.RegisterAll()

-- ============================================================================
-- The golden gems - type 81, Object82.bmd, 14 of them set high on the buildings. A
-- steady, soft gold light around each: the halo reaches well past the mesh, so the gem
-- reads as giving off light rather than only being bright.
--
-- The mesh lies flat in the file and bone 0 stands it up; upright it spans z 1.5..60.5
-- with x and y on the origin, so its centre is 31 up, times the object's scale.
-- ============================================================================
local GEM_CENTRE_Z = 31

-- Halo half-sizes in world units at the gem's scale 1, and how strong each is - the size the
-- sprites had: 128 pixels of glow times 1.6 and 3.2, halved.
local GEM_CORE, GEM_CORE_LIGHT = 100, 0.55
local GEM_WIDE, GEM_WIDE_LIGHT = 200, 0.22

-- How far towards the camera the halo is pulled, so the stone the gem is set in does not cut it.
local GEM_TO_CAMERA = 40

-- Drawn in the world pass as one run of billboards; the object pass only notes each gem.
local gems, gemCount = {}, 0

local function Gem(o)
	gemCount = gemCount + 1

	local g = gems[gemCount]

	if not g then
		g = {}
		gems[gemCount] = g
	end

	-- Its alpha too, so the light goes when a building it stands on opens.
	g.x, g.y, g.z = o.positionX, o.positionY, o.positionZ + GEM_CENTRE_Z * o.scale
	g.scale, g.alpha = o.scale, o.alpha

	o:AddTerrainLight(0.45 * o.alpha, 0.36 * o.alpha, 0.15 * o.alpha, 2)
end

local function DrawGems()
	local glow = Helpers.Texture(R, "glow")

	if not glow then
		return
	end

	Map.BeginBillboards(glow)

	for i = 1, gemCount do
		local g = gems[i]
		local core = GEM_CORE_LIGHT * g.alpha
		local wide = GEM_WIDE_LIGHT * g.alpha
		local lift = GEM_TO_CAMERA * g.scale

		Map.Billboard(g.x, g.y, g.z, GEM_CORE * g.scale, GEM_CORE * g.scale,
			core, core * 0.8, core * 0.35, lift)
		Map.Billboard(g.x, g.y, g.z, GEM_WIDE * g.scale, GEM_WIDE * g.scale,
			wide, wide * 0.8, wide * 0.35, lift)
	end

	Map.EndBillboards()
end

-- ============================================================================
-- Tarkan's weather. Motes spawn into the client's ambient slots (update pass), their
-- streaks are drawn in the world (world pass), and the sandstorm is drawn flat over the
-- finished scene (render pass).
-- ============================================================================

Map.OnUpdate(function()
	-- A new frame: the object pass that follows notes the gems again.
	gemCount = 0

	Weather.Motes()
end)

Map.OnRenderWorld(function()
	DrawGems()
	Weather.MoteTrails()
end)

Map.OnRender(function()
	Weather.Sandstorm()
end)

Map.OnObject(function(o)
	if o.type == 81 then
		Gem(o)
	elseif o.type == 82 then
		-- The sunray, as 160.lua drives it.
		o.blendMesh = 0
		o:SetLight(1, 1, 1)
	end

	-- Rectangles first: they are the more specific rule, so one listed there takes the
	-- object away from its type entry. The first rectangle that claims it wins, so an
	-- object is never fought over by two of them.
	for i = 1, #BUILDINGS do
		if Helpers.FadeArea(o, BUILDINGS[i]) ~= nil then
			return
		end
	end

	local roof = ROOFS[o.type]

	if roof then
		Helpers.FadeUnder(o, roof)
		return
	end

	Helpers.FadeAboveRoofs(o)
end)
