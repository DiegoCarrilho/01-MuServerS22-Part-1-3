--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- Registry.lua : what map and monster scripts may load, and out of which pool.
--
-- Data only - the loading lives in Helpers, so adding a picture or a model is a one
-- line change here.
--
-- local R = require("Registry")
-- local sand = Helpers.Texture(R, "sand01")
-- local bug  = Helpers.Model(R, "bug")
--
-- Separate from UI\Registry.lua: a different Lua state and different pools, so a name
-- here has nothing to do with a name there.
--
-- Ship as Registry.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Helpers = require("Helpers")

local R =
{
	-- Map.LoadImage slots, 0..2999.
	slot = Helpers.NewIdSet(0, 3000, "texture slot"),

	-- Map.LoadModel slots, 0..2999.
	model = Helpers.NewIdSet(0, 3000, "model slot"),

	-- Map.LoadSound slots, 0..999.
	soundSlot = Helpers.NewIdSet(0, 1000, "sound slot"),

	-- Filled by Helpers, shared by every script in this state.
	loadedModel = {},
	loadedSound = {},
	loadedImage = {},
	loadedClientModel = {},
}

-- ============================================================================
-- Pictures - our own copies, so a map works wherever it is and a new client needs
-- no id hunting. Write the logical .jpg/.tga name; the loader resolves the .OZJ/.OZT.
--
-- A plain string is the common case. A table adds:
-- repeat_  GL_REPEAT. Required for anything whose texture coordinates scroll past
--          one, or the sampler drags the edge pixels across the screen as streaks.
-- smooth   a mipmapped minification filter. Only for a picture that HAS mipmaps -
--          without them the texture is incomplete and samples as flat white.
-- ============================================================================

R.file =
{
	-- The two sandstorm layers, the same files Tarkan loads.
	sand01 = { path = "Effect\\sand01.jpg", repeat_ = true },
	sand02 = { path = "Effect\\sand02.jpg", repeat_ = true },

	-- Rain and the two rings a drop leaves. World1 is the client's own fallback for
	-- every world that carries no copy of its own.
	raindrop = "World1\\rain01.tga",
	splash1  = "World1\\rain02.tga",
	splash2  = "World1\\rain03.tga",

	-- Every world supplies leaf01/leaf02 and they are whatever its weather is made
	-- of: a leaf in Lorencia, snow in Devias. Named here so a preset is not tied to
	-- the folder of the map it runs on.
	leaf       = "World1\\leaf01.tga",
	snowflake1 = "World3\\leaf01.jpg",
	snowflake2 = "World3\\leaf02.jpg",

	smoke  = "Effect\\smoke01.jpg",
	impact = "Effect\\Impack03.jpg",

	-- A soft halo. Mono, so it takes whatever colour it is drawn with.
	glow = "Effect\\FlareGlow00_mono.jpg",

	-- The two lights on the Hydra's head, and the golden monsters' marks.
	lightning2 = "Effect\\lightning2.jpg",
	shiny03    = "Effect\\Shiny03.jpg",
	lightmarks = "Effect\\lightmarks.jpg",

	-- The storm's bolt, drawn with Map.Beam.
	thunder = "Effect\\JointThunder01.jpg",

	-- The streaks behind Tarkan's insects, drawn with Map.Beam.
	jointlaser01 = "Effect\\JointLaser01.jpg",

	-- The Hydra's lasers, a row of these.
	spark03 = "Effect\\Spark03.jpg",

	-- The golden monsters' flames.
	firehikmono03 = "Effect\\firehik_mono03.jpg",
}

-- ============================================================================
-- Models - slots of ours, never a client model id: the client refills its own per
-- world, and several of them carry rules of their own.
-- ============================================================================

R.modelFile =
{
	bug = { folder = "Data\\Object161\\", name = "Bug", index = 2, file = "Bug02.bmd" },

	-- Lorencia's bird, out of Lorencia's own folder - every client has it.
	bird = { folder = "Data\\Object1\\", name = "Bird", index = 1, file = "Bird01.bmd" },
}

-- ============================================================================
-- Client effect models - by the file the client loads each from. Their behaviour is keyed on the client's own id (Inferno's ring of fire, the arc of Tarkan's stones), so a copy in a slot of ours would only stand still; Helpers.ClientModel asks the plugin which id the client gave the file.
-- ============================================================================

R.clientModel =
{
	inferno = "Data\\Skill\\Inferno01.bmd",

	-- What an arrow skill drops (model 1083). AccessModel is given a base name and an index and builds
	-- the file name from them, so what a name here has to match is the built one: Arrow01.bmd, not Arrow.bmd.
	arrow = "Data\\Skill\\Arrow01.bmd",

	stone1  = "Data\\Skill\\Stone01.bmd",
	stone2  = "Data\\Skill\\Stone02.bmd",

	-- The six pieces SkillEffects lays on the ground under Raining Arrow.
	elfRing04 = "Data\\Effect\\min_elf_skill_ring04.bmd",
	elfRing05 = "Data\\Effect\\min_elf_skill_ring05.bmd",
	elfRing06 = "Data\\Effect\\min_elf_skill_ring06.bmd",
	elfRing07 = "Data\\Effect\\min_elf_skill_ring07.bmd",
}

-- ============================================================================
-- Sounds - any .wav, the client's own or a file of yours, loaded into our slots on first use.
-- ============================================================================

R.sound =
{
	rain     = "Data\\Sound\\aRain.wav",
	wind     = "Data\\Sound\\aWind.wav",
	desert   = "Data\\Sound\\desert.wav",
	thunder1 = "Data\\Sound\\aThunder01.wav",
	thunder2 = "Data\\Sound\\aThunder02.wav",
	thunder3 = "Data\\Sound\\aThunder03.wav",
	bird1    = "Data\\Sound\\aBird1.wav",
	bird2    = "Data\\Sound\\aBird2.wav",
}

return R
