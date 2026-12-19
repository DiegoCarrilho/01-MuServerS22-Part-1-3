--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- Helpers.lua : shared helper functions for custom map and custom monster scripts.
--
-- Loaded after Enums.lua, so it may use anything Enums defines. Names belong in
-- Enums.lua, functions here.
--
-- Ship as Helpers.gsc; the .lua form only loads while the server enables LuaDevMode.
-- ============================================================================

local Helpers = {}

-- Smooth 0..1 oscillation, the shape the client uses for pulsing glows.
-- o.blendMeshLight = 0.3 + 0.4 * Helpers.Oscillate(10000)
function Helpers.Oscillate(periodMs)
	local t = Map.WorldTime() % periodMs

	return 0.5 * (1.0 - math.cos(t / periodMs * math.pi * 2.0))
end

-- Per object variation with no state kept: the phase comes from the object's own
-- rotation, so it is stable across frames and identical on every client.
-- local lum = math.sin((Map.WorldTime() + Helpers.PhaseOf(o)) * 0.002) * 0.3 + 0.7
function Helpers.PhaseOf(o)
	return o.angleZ * 5
end

-- Runs fn(x, y, z) at each bone, skipping any the model does not have -
-- TransformPosition returns nothing for an out of range index.
-- Helpers.AtBones(o, { 0, 4, 57 }, function(x, y, z)
--     o:SpawnSprite(Helpers.Texture(R, "lightmarks"), 2.5, 0, 0, 1, 1, 1, x, y, z, 1.0, 0.6, 0.1)
-- end)
function Helpers.AtBones(o, bones, fn)
	for i = 1, #bones do
		local x, y, z = o:TransformPosition(bones[i], 0, 0, 0)

		if x then
			fn(x, y, z)
		end
	end
end

-- The sprite half of the client's RenderLight, at a position already worked out.
-- Several lights on one bone then cost one bone transform instead of one each.
-- local x, y, z = o:TransformPosition(63, 0, 0, 20)
-- Helpers.RenderLightAt(o, Helpers.Texture(R, "lightning2"), 1.0, x, y, z)
function Helpers.RenderLightAt(o, texture, scale, x, y, z)
	local lum = math.sin(Map.WorldTime() * 0.002) * 0.3 + 0.7

	o:SpawnSprite(texture, scale, 0, 0, 1, 1, 1, x, y, z, lum, lum * 0.6, lum * 0.4)
end

-- Unpacks a 0xRRGGBBAA colour into the three 0..1 floats every light here wants.
-- There is no bit library in this sandbox, hence the arithmetic.
-- o:SetLight(Helpers.LightOf(Enums.Color.Gold))
-- m.bodyLightR, m.bodyLightG, m.bodyLightB = Helpers.LightOf(Enums.Color.Crimson)
function Helpers.LightOf(rgba)
	local r = math.floor(rgba / 0x1000000) % 256
	local g = math.floor(rgba / 0x10000) % 256
	local b = math.floor(rgba / 0x100) % 256

	return r / 255, g / 255, b / 255
end

-- The client RenderLight: a sprite pinned to a bone, pulsing off world time.
-- Helpers.RenderLight(o, Helpers.Texture(R, "lightning2"), 1.0, 63, 0, 0, 20)
function Helpers.RenderLight(o, texture, scale, bone, ox, oy, oz)
	local x, y, z = o:TransformPosition(bone, ox or 0, oy or 0, oz or 0)

	if not x then
		return
	end

	Helpers.RenderLightAt(o, texture, scale, x, y, z)
end

-- A named id pool, the same shape UI.lua gives the interface scripts. Reading a
-- name allocates a stable id; assigning pins one and pushes the allocator past it.
-- R.slot.sand01          -- allocates on first use, stable afterwards
-- R.slot.sand01 = 4      -- or pin it, for anything referenced from elsewhere
function Helpers.NewIdSet(startAt, maxCount, label)
	local names = {}
	local nextId = startAt or 0

	return setmetatable({}, {
		__index = function(_, name)
			local id = names[name]

			if id == nil then
				if maxCount and (nextId - (startAt or 0)) >= maxCount then
					error(("%s pool exhausted at '%s'"):format(label or "id", tostring(name)))
				end

				id = nextId
				names[name] = id
				nextId = nextId + 1
			end

			return id
		end,

		__newindex = function(_, name, value)
			names[name] = value

			if type(value) == "number" and value >= nextId then
				nextId = value + 1
			end
		end,

		__names = names,
	})
end

-- The texture id for a name in Registry, loading the file on first use. Asking twice
-- is free. Returns nothing when the file could not be read.
-- local sand = Helpers.Texture(R, "sand01")
function Helpers.Texture(R, name)
	local entry = R.file[name]

	if not entry then
		error("unknown texture name '" .. tostring(name) .. "'")
	end

	-- A plain string is the common case; a table adds the wrap mode and the filter.
	local path, wrap, trilinear = entry, false, false

	if type(entry) == "table" then
		path, wrap, trilinear = entry.path, entry.repeat_, entry.smooth
	end

	-- Loaded once per state: the slots outlive it, and one can still hold a picture the last
	-- map loaded there under another name.
	if R.loadedImage[name] == nil then
		R.loadedImage[name] = Map.LoadImage(R.slot[name], path, wrap, trilinear) or false
	end

	return R.loadedImage[name] or nil
end

-- The same for a model. A failed load is silent in the client and takes the whole
-- ambient pass down with it, so it is reported here once.
-- m.type = Helpers.Model(R, "bug")
function Helpers.Model(R, name)
	local m = R.modelFile[name]

	if not m then
		error("unknown model name '" .. tostring(name) .. "'")
	end

	if R.loadedModel[name] == nil then
		local slot = R.model[name]

		R.loadedModel[name] = Map.LoadModel(slot, m.folder, m.name, m.index) or false

		if R.loadedModel[name] == false then
			Log.Add("model '" .. name .. "' failed to load into slot " .. slot ..
				"  (" .. m.folder .. m.file .. ")")
		end
	end

	return R.loadedModel[name] or nil
end

-- The id the client gave one of its own model files (Registry R.clientModel), for an effect the client keys its behaviour on. Nothing when the client never opened the file.
-- o:SpawnEffect(Helpers.ClientModel(R, "inferno"), 0, 0, x, y, z)
function Helpers.ClientModel(R, name)
	local file = R.clientModel[name]

	if not file then
		error("unknown client model name '" .. tostring(name) .. "'")
	end

	if R.loadedClientModel[name] == nil then
		R.loadedClientModel[name] = Map.ClientModel(file) or false

		if R.loadedClientModel[name] == false then
			Log.Add("client model '" .. name .. "' is not a file the client opened  (" .. file .. ")")
		end
	end

	return R.loadedClientModel[name] or nil
end

-- The sound id for a name in Registry, loading the file on first use.
-- Map.PlaySound(Helpers.Sound(R, "rain"), true)
function Helpers.Sound(R, name)
	local path = R.sound[name]

	if not path then
		error("unknown sound name '" .. tostring(name) .. "'")
	end

	if R.loadedSound[name] == nil then
		R.loadedSound[name] = Map.LoadSound(R.soundSlot[name], path) or false
	end

	return R.loadedSound[name] or nil
end

-- ============================================================================
-- Helpers.FadeUnder - thins a roof out while the hero stands under it.
--
-- The client's own behaviour 8 (MapObjectAnimationInfo): a box around the object, and
-- the object goes see-through while the hero is inside it. Here the box is given per
-- object type by the map script, so a building is configured without repacking Lang.mpr.
--
-- Helpers.FadeUnder(o, { sizeX = 400, sizeY = 400 })
--
-- Defaults cover a normal building; override only what differs:
-- sizeX/sizeY  half-extents in world units around the object (one tile = 100)
-- below        how far under the object's origin the box still counts
-- above        how far above it reaches - a roof sits well over the hero
-- alpha        what it fades to (the client uses 0.1)
-- rate         how fast, per frame
-- whole        open every piece of the building at once, not only the pieces over the
--              hero - a roof built from several slabs then opens as one, the way a
--              single-model roof does in Devias. Pieces of the type within link of each
--              other are one building, and sizeX/sizeY reach out from its outermost pieces.
-- link         with whole: how far apart two pieces may stand and still be one building,
--              on either axis (default 300)
-- upper        with whole: everything else on the building standing more than clear above
--              the hero's feet opens with it - see Helpers.FadeAboveRoofs
-- clear        with upper: that height, in world units (default 100)
-- early        open this much before sizeX/sizeY would - for pieces standing out in
--              front of the roof, over the way in (default 0)
-- per          with whole: values for one building only, each naming a tile inside it
--                  per = { { x = 184, y = 23, early = 100 } }
--              and taking every key it leaves out from the entry around it
--
-- Call it every frame from Map.OnObject; it restores the object itself once the hero
-- leaves, so nothing is left half-faded.
-- ============================================================================
-- Objects a fade here has thinned. Only those are ever brought back, so every other object a
-- map registers keeps the fog's distance fade.
local faded = {}

-- One fade step, written straight into o.alpha; alphaTarget and alphaFadeRate are set beside
-- it so the client's own alpha pass, wherever it runs, pulls the same way.
local function SetFade(o, target, rate)
	if target < 1.0 then
		faded[o.id] = true
	elseif not faded[o.id] then
		return
	elseif o.alpha >= 0.99 then
		faded[o.id] = nil
		return
	end

	o.alphaTarget = target
	o.alphaFadeRate = rate
	o.alpha = o.alpha + (target - o.alpha) * rate

	-- Never under the floor the client drops bones at.
	if o.alpha < 0.02 then
		o.alpha = 0.02
	end
end

-- One tile, in world units.
local TILE = 100

local FADE_UNDER =
{
	sizeX = 350, sizeY = 350,

	-- How much earlier than sizeX/sizeY say the roof opens - for a building with pieces
	-- standing out in front of its roof, over the way in.
	early = 0,

	-- A roof stands well over the hero, so the box reaches DOWN from the object; above only
	-- has to keep it solid for someone standing on top of it.
	below = 700, above = 60,

	alpha = 0.1, rate = 0.12,

	-- whole: two pieces no further apart than this on either axis are one building.
	link = 300,

	-- upper: what stands more than this above the hero's feet opens with the roof. Walls
	-- standing on the floor the hero walks stay; a tier built on top of them does not.
	clear = 100,
}

-- Every piece a whole-building config has been shown, joined into buildings as the camera
-- brings them into view. Map objects never move and the whole Lua state is dropped on a map
-- change, so none of this is ever cleared.
local buildings = setmetatable({}, { __mode = "k" })

local function Root(parent, i)
	while parent[i] ~= i do
		parent[i] = parent[parent[i]]
		i = parent[i]
	end

	return i
end

-- The extent of the building o belongs to - the min and max of its pieces' origins.
-- Work is done only when a piece is seen for the first time, never per frame.
local function BuildingOf(o, cfg, link)
	local set = buildings[cfg]

	if not set then
		set = { index = {}, pieces = {}, parent = {}, box = {} }
		buildings[cfg] = set
	end

	local i = set.index[o.id]

	if i then
		return set.box[Root(set.parent, i)]
	end

	i = #set.pieces + 1
	set.index[o.id] = i
	set.pieces[i] = { x = o.positionX, y = o.positionY, z = o.positionZ }
	set.parent[i] = i

	for j = 1, i - 1 do
		local p = set.pieces[j]

		if math.abs(p.x - o.positionX) <= link and math.abs(p.y - o.positionY) <= link then
			set.parent[Root(set.parent, j)] = Root(set.parent, i)
		end
	end

	-- A new piece can bridge two buildings into one, so every extent is rebuilt.
	set.box = {}

	for j = 1, #set.pieces do
		local p = set.pieces[j]
		local r = Root(set.parent, j)
		local b = set.box[r]

		if b then
			b.x1, b.x2 = math.min(b.x1, p.x), math.max(b.x2, p.x)
			b.y1, b.y2 = math.min(b.y1, p.y), math.max(b.y2, p.y)
			b.z1, b.z2 = math.min(b.z1, p.z), math.max(b.z2, p.z)
		else
			set.box[r] = { x1 = p.x, x2 = p.x, y1 = p.y, y2 = p.y, z1 = p.z, z2 = p.z }
		end
	end

	return set.box[Root(set.parent, i)]
end

local function Reach(cfg, key)
	return (cfg and cfg[key]) or FADE_UNDER[key]
end

-- x, y inside b's origins stretched out by sizeX/sizeY plus early.
local function Around(cfg, b, x, y)
	local rx = Reach(cfg, "sizeX") + Reach(cfg, "early")
	local ry = Reach(cfg, "sizeY") + Reach(cfg, "early")

	return x > b.x1 - rx and x < b.x2 + rx and y > b.y1 - ry and y < b.y2 + ry
end

-- The hero inside that, and between below under b and above over it.
local function HeroIn(cfg, b, hx, hy, hz)
	return Around(cfg, b, hx, hy)
		and hz > b.z1 - Reach(cfg, "below") and hz < b.z2 + Reach(cfg, "above")
end

-- A whole building's own values: the first entry of cfg.per naming a tile inside it, reading
-- through to cfg for every key it leaves out; cfg itself when none does.
local function PerBuilding(cfg, b)
	local per = cfg.per

	if per then
		for i = 1, #per do
			local p = per[i]

			if Around(cfg, b, p.x * TILE, p.y * TILE) then
				if getmetatable(p) == nil then
					setmetatable(p, { __index = cfg })
				end

				return p
			end
		end
	end

	return cfg
end

-- Whole-building configs with upper set, noted by FadeUnder as it meets them, so objects of
-- every other type can find the building they stand on.
local uppers = {}

-- One piece on its own, reused rather than built per call.
local piece = {}

function Helpers.FadeUnder(o, cfg)
	local hx, hy, hz = Map.HeroPosition()

	if not hx then
		return false
	end

	-- One piece, or the building it belongs to: the same box either way, only stretched over
	-- every piece's origin, so all pieces of a building reach the same verdict in one frame.
	local b = piece

	local c = cfg

	if cfg and cfg.whole then
		b = BuildingOf(o, cfg, Reach(cfg, "link"))
		b.cfg = b.cfg or PerBuilding(cfg, b)
		c = b.cfg

		if c.upper then
			uppers[cfg] = true
		end
	else
		piece.x1, piece.x2 = o.positionX, o.positionX
		piece.y1, piece.y2 = o.positionY, o.positionY
		piece.z1, piece.z2 = o.positionZ, o.positionZ
	end

	local inside = HeroIn(c, b, hx, hy, hz)

	SetFade(o, inside and Reach(c, "alpha") or 1.0, Reach(c, "rate"))

	return inside
end

-- ============================================================================
-- Helpers.FadeAboveRoofs - whatever hangs over the hero in a building opens with its roof.
--
-- A roof is often only one layer of what stands over the hero, with a tier of walls under
-- it or more stone on top. With upper on the building's FadeUnder entry, every other object
-- inside the building's footprint whose origin stands more than clear above the hero's feet
-- opens together with
-- the roof, while walls standing on the floor the hero walks stay:
--
-- [94] = { sizeX = 150, sizeY = 150, whole = true, upper = true },
--
-- Call it from Map.OnObject for every object no other rule took. Those objects only reach the
-- handler once their type is registered, so a map using upper calls Helpers.RegisterAll.
-- Returns nil for an object on no such building.
-- ============================================================================
function Helpers.FadeAboveRoofs(o)
	if next(uppers) == nil then
		return nil
	end

	-- Every read of o and every Map call goes into the client, so the position is read once and the hero's only for an object inside a building.
	local ox, oy = o.positionX, o.positionY
	local hx, hy, hz

	for cfg in pairs(uppers) do
		for _, b in pairs(buildings[cfg].box) do
			b.cfg = b.cfg or PerBuilding(cfg, b)

			local c = b.cfg

			if c.upper and Around(c, b, ox, oy) then
				if not hx then
					hx, hy, hz = Map.HeroPosition()

					if not hx then
						return nil
					end
				end

				-- Measured from the hero, so the line moves as the hero climbs; an object faded
				-- under the old line is still this rule's to bring back.
				local over = o.positionZ > hz + Reach(c, "clear")

				if over or faded[o.id] then
					local open = over and HeroIn(c, b, hx, hy, hz)

					SetFade(o, open and Reach(c, "alpha") or 1.0, Reach(c, "rate"))

					return open
				end
			end
		end
	end

	return nil
end

-- Registers every object type the DLL keeps a flag for (0..999), for a map whose rules have to
-- see all of its objects. Every visible map object then costs one handler call a frame.
function Helpers.RegisterAll()
	for iType = 0, 999 do
		Map.RegisterObject(iType)
	end
end

-- ============================================================================
-- Helpers.FadeArea - the same fade, but for a rectangle of tiles instead of a type.
--
-- A building is made of many object types (walls, pillars, roof slabs) and each of
-- those types is used all over the map, so fading by type would empty the whole
-- world. This fades only what stands inside the rectangle, and only while the hero
-- is inside it too:
--
-- local HOUSE = { x1 = 195, y1 = 40, x2 = 199, y2 = 45 }
-- Helpers.FadeArea(o, HOUSE)
--
-- Coordinates are TILE coordinates, the ones the position readout shows. Optional keys:
-- types   only these object types fade; everything else in the rectangle is left
--         alone. This is how a roof goes while its walls stay - the origin of a
--         wall and of a roof slab sit at nearly the same height, so height alone
--         cannot tell them apart.
-- minZ    only fade what stands at least this high (world units)
-- alpha   what it fades to, default 0.1
-- rate    how fast, per frame
-- ============================================================================
function Helpers.FadeArea(o, area)
	local hx, hy = Map.HeroPosition()

	if not hx then
		return false
	end

	-- nil means "not mine": the caller may then hand the object to another rule. false
	-- means it is mine and simply not fading right now, which must not be handed on.
	if area.types and not area.types[o.type] then
		return nil
	end

	local x1 = math.min(area.x1, area.x2) * TILE
	local x2 = (math.max(area.x1, area.x2) + 1) * TILE
	local y1 = math.min(area.y1, area.y2) * TILE
	local y2 = (math.max(area.y1, area.y2) + 1) * TILE

	-- The object has to belong to the building, and the hero has to be in it.
	local objIn = o.positionX >= x1 and o.positionX <= x2
		and o.positionY >= y1 and o.positionY <= y2

	if not objIn then
		return nil
	end

	if area.minZ and o.positionZ < area.minZ then
		return nil
	end

	local heroIn = hx >= x1 and hx <= x2 and hy >= y1 and hy <= y2

	SetFade(o, heroIn and (area.alpha or 0.1) or 1.0, area.rate or 0.12)

	return heroIn
end

return Helpers
