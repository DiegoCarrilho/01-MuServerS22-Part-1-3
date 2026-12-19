--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- 160.lua : Tarkan copy (world 160) - what the client runs for Tarkan (world 8), redone for
-- the copy:
--
-- animated  2 4 7 11 12 13 61 63 64 65 66 72 73 75 79 82 93 94
-- effects   60 63 70 76 83
--
-- Ship as 160.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Helpers = require("Helpers")
local Weather = require("Weather")
local R = require("Registry")

-- Our own copies of the client's pictures, loaded on first use - a picture needs a map
-- that is up. Asking again is free once the slot is filled.
local function Smoke()
	return Helpers.Texture(R, "smoke")
end

local function Impact()
	return Helpers.Texture(R, "impact")
end

-- The stones the vents throw: the client's own effect, which gives them their arc, found by the file the client loads each from (Registry.lua R.clientModel).
local STONES = { "stone1", "stone2" }

-- The client's -(int)WorldTime % period * rate.
local function Scroll(period, rate)
	return -(Map.WorldTime() % period) * rate
end

Map.RegisterObject(2)  -- water
Map.RegisterObject(4)  -- lava
Map.RegisterObject(7)  -- fire
Map.RegisterObject(11) -- running water
Map.RegisterObject(12) -- sand sheet
Map.RegisterObject(13)
Map.RegisterObject(60) -- smoke box
Map.RegisterObject(61) -- brazier
Map.RegisterObject(63) -- blue lamp
Map.RegisterObject(64)
Map.RegisterObject(65) -- brazier
Map.RegisterObject(66)
Map.RegisterObject(70) -- smoke box 2
Map.RegisterObject(72)
Map.RegisterObject(73)
Map.RegisterObject(75)
Map.RegisterObject(76) -- smoke box 3
Map.RegisterObject(79)
Map.RegisterObject(82)
Map.RegisterObject(83) -- erupting vent
Map.RegisterObject(93)
Map.RegisterObject(94)

-- ============================================================================
-- Tarkan's weather. Each effect belongs to one pass: motes spawn into the client's
-- ambient slots (update), their streaks are drawn in world coordinates (world), and the
-- sandstorm is drawn flat over the scene (render).
-- ============================================================================

Map.OnUpdate(function()
	Weather.Motes()
end)

Map.OnRenderWorld(function()
	Weather.MoteTrails()
end)

Map.OnRender(function()
	Weather.Sandstorm()

	-- Weather.Grade("warm") or any other name from Weather.Look adds a colour wash.
end)

Map.OnObject(function(o)
	if o.type == 2 then
		o.blendMesh = 0
		o.blendMeshTexCoordU = Scroll(1000, 0.001)

	elseif o.type == 4 then
		-- Lava: the texture crawls, the brightness breathes, and the same brightness is
		-- spilled on the terrain so the rock around the pit lights up with it.
		local sine = math.sin(Map.WorldTime() * 0.002) * 0.35 + 0.65

		o.blendMesh = 0
		o.blendMeshLight = sine
		o.blendMeshTexCoordV = Scroll(10000, 0.0001)
		o:AddTerrainLight(sine, sine, sine, 3)

	elseif o.type == 7 then
		-- Same pulse as the lava, tinted, phased off the object's rotation so a row of
		-- them does not blink in unison.
		local sine = math.sin((o.angleZ * 100 + Map.WorldTime()) * 0.002) * 0.35 + 0.65

		o.blendMesh = 0
		o.blendMeshLight = sine
		o:AddTerrainLight(sine, sine * 0.6, sine * 0.2, 3)

	elseif o.type == 12 then
		-- The same offset on both axes is what makes it drift diagonally rather than
		-- pour straight down. A full cycle every fifty seconds.
		local drift = Scroll(50000, 0.00005)

		o.blendMeshTexCoordU = drift
		o.blendMeshTexCoordV = drift

	elseif o.type == 11 or o.type == 13 or o.type == 73 or o.type == 75 or o.type == 79 then
		-- Running water and steam, all on one rate.
		o.blendMeshTexCoordV = Scroll(10000, 0.0002)

	elseif o.type == 72 then
		o.blendMesh = 0
		o.blendMeshTexCoordV = Scroll(10000, 0.0002)

	elseif o.type == 61 or o.type == 65 or o.type == 66 then
		-- Braziers. Blend mesh 1 rather than 0, and a tighter light than the fire.
		local lum = math.sin(Map.WorldTime() * 0.002) * 0.35 + 0.65

		o.blendMesh = 1
		o.blendMeshTexCoordV = Scroll(1000, 0.001)
		o:AddTerrainLight(lum, lum * 0.6, lum * 0.2, 2)

	elseif o.type == 82 then
		o.blendMesh = 0
		o:SetLight(1, 1, 1)

	elseif o.type == 93 or o.type == 94 then
		-- A plain sine over 6.28 seconds.
		o.blendMesh = 0
		o.blendMeshLight = math.sin(Map.WorldTime() * 0.001) * 0.3 + 0.7

	elseif o.type == 64 then
		-- Hidden by the animation pass, and unlike 63 it has no effect of its own.
		o.hiddenMesh = -2

	elseif o.type == 60 then
		-- Smoke box: spawn the cloud once, then latch on hiddenMesh like the client.
		if o.hiddenMesh ~= -2 then
			for i = 1, 20 do
				o:SpawnParticle(Smoke(), 6, o.scale)
			end

			o.hiddenMesh = -2
		end

	elseif o.type == 63 then
		-- Blue lamps: mesh hidden, the whole visual is one sprite on bone 2, phased off
		-- the object's rotation.
		o.hiddenMesh = -2

		local lum = math.sin((Helpers.PhaseOf(o) + Map.WorldTime()) * 0.002) * 0.3 + 0.7
		local x, y, z = o:TransformPosition(2, 0, 0, 0)

		if x then
			o:SpawnSprite(Impact(), lum * 1.5, 0, 0, 1, 1, 1, x, y, z, lum / 1.7, lum, lum)
		end

	elseif o.type == 70 then
		-- Smoke box 2: an occasional puff rather than a steady stream.
		o.hiddenMesh = -2

		if math.random(5) == 1 then
			o:SpawnParticle(Smoke(), 7, o.scale)
		end

	elseif o.type == 76 then
		-- Smoke box 3: a puff in the last half second of every five.
		o.hiddenMesh = -2

		if Map.WorldTime() % 5000 > 4500 then
			o:SpawnParticle(Smoke(), 4, o.scale)
		end

	elseif o.type == 83 then
		-- A half second window every ten, offset per object, and one throw in three also
		-- kicks up a stone.
		o.hiddenMesh = -2

		local inter = o.angleZ * 10
		local timing = Map.WorldTime() % 10000

		if timing > 3500 + inter and timing < 4000 + inter then
			o:SpawnParticle(Smoke(), 8, o.scale)

			if math.random(3) == 1 then
				local x, y, z = o:GetPosition()

				o:SpawnParticle(Smoke(), 4, o.scale * 0.5, x + math.random(-64, 63), y + math.random(-64, 63), z)

				local stone = Helpers.ClientModel(R, STONES[math.random(#STONES)])

				if stone then
					o:SpawnEffect(stone)
				end
			end
		end
	end
end)
