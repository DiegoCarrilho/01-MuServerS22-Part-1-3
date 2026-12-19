--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- SkillEffects.lua : what a custom monster's skill looks like round the monster itself.
--
-- A monster gets a skill from the server's MonsterList, AttackType = 100 + the skill,
-- cast on a random one attack in five; m.skill is its number here. The client draws such a
-- skill in two halves, and only one of them by itself:
--
-- On the targets - the client's, for these skills (a strengthened skill counts as its
-- base one):
--     241-243, 246, 247, 283, 288, 293, 294, 727, 1501, 2004-2006, 2023,
--     2028-2030, 2040, 2041, 2044-2046, 2059, 2060, 2069-2084, 2091-2096,
--     2101-2104, 2106, 2107, 2109
-- Any other skill shows nothing on its targets.
--
-- Round the caster - ours, for every skill: SkillEffects.Caster, one entry per skill.
-- A skill missing from it shows only what its targets get.
--
-- local SkillEffects = require("SkillEffects")
--
-- Monster.OnAttack(function(o, m)
--     SkillEffects.OnAttack(o, m)
-- end)
--
-- Monster.OnRender(function(o, m)
--     SkillEffects.OnRender(o, m)
-- end)
--
-- Ship as SkillEffects.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Helpers = require("Helpers")
local R = require("Registry")

local SkillEffects = {}

-- ============================================================================
-- Raining Arrow, built here rather than borrowed: the client's own rain is an effect it makes
-- in code and loads no file for, so there would be no way to name it. Every piece below is a
-- model named by its file instead - the ring the client lays on the ground, and the arrows.
--
-- One arrow leaves every 40 ms game step, from height above the ground, and the spot wanders by
-- up to spread with each one. An arrow flies at one of the characters the server said this cast hit -
-- m:ShootArrow takes that list from the server's own packet, so an arrow lands on somebody who really
-- took the damage rather than on whoever a guess of ours would pick.
-- ============================================================================
local RAIN =
{
	arrows = 11, spread = 200, height = 200,

	-- What falls, and the six pieces of the ring under it, each a model named in Registry.
	arrow = "arrow",

	rings =
	{
		{ model = "elfRing05", subType = 0, scale = 0.5 },
		{ model = "elfRing04", subType = 0, scale = 0.25 },
		{ model = "elfRing06", subType = 0, scale = 0.25 },
		{ model = "elfRing06", subType = 1, scale = 0.125 },
		{ model = "elfRing06", subType = 3, scale = 0.25 },
		{ model = "elfRing07", subType = 0, scale = 0.13 },
	},
}

-- The rain each caster has going, by object id.
local rains = {}

-- Skill number -> what is drawn round the caster, once an attack. An entry added here is
-- drawn by every monster script that calls SkillEffects.OnAttack.
SkillEffects.Caster =
{
	-- Inferno: the ring of fire round the caster, the client's own effect found by its file. Nothing on the targets.
	[14] = function(o, m)
		local inferno = Helpers.ClientModel(R, "inferno")

		if inferno then
			local x, y, z = o:GetPosition()
			o:SpawnEffect(inferno, 0, 0, x, y, z)
		end
	end,

	-- Raining Arrow: the ring on the ground where the monster's target stands, then arrows from
	-- SkillEffects.OnRender. The blasts on the targets are the client's.
	[2023] = function(o, m)
		local x, y = m:TargetPosition()

		if not x then
			return
		end

		local z = Map.TerrainHeight(x, y)

		for i = 1, #RAIN.rings do
			local ring = RAIN.rings[i]
			local model = Helpers.ClientModel(R, ring.model)

			if model then
				o:SpawnEffect(model, ring.subType, ring.scale, x, y, z)
			end
		end

		rains[o.id] = { skill = m.skill, x = x, y = y, left = RAIN.arrows, step = 0 }
	end,
}

-- The caster's half of m.skill, on the attack's first frame (attackTime 1, the only one
-- every attack reaches). Call from Monster.OnAttack.
function SkillEffects.OnAttack(o, m)
	if m.attackTime ~= 1 then
		return
	end

	local draw = SkillEffects.Caster[m.skill]

	if draw then
		draw(o, m)
	end
end

-- What a skill keeps doing after that one frame - the rain, one arrow a game step. Call from
-- Monster.OnRender, before any early return in it.
function SkillEffects.OnRender(o, m)
	local rain = rains[o.id]

	if not rain then
		return
	end

	local step = math.floor(Map.WorldTime() / 40)

	if step == rain.step then
		return
	end

	rain.step = step
	rain.x = rain.x + math.random(-RAIN.spread, RAIN.spread)
	rain.y = rain.y + math.random(-RAIN.spread, RAIN.spread)
	rain.left = rain.left - 1

	local arrow = Helpers.ClientModel(R, RAIN.arrow)

	if arrow then
		m:ShootArrow(arrow, rain.skill, rain.x, rain.y, Map.TerrainHeight(rain.x, rain.y) + RAIN.height)
	end

	if rain.left <= 0 then
		rains[o.id] = nil
	end
end

return SkillEffects
