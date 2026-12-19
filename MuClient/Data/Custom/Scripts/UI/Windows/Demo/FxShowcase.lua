--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ==========================================================================
-- FxShowcase.lua - eighteen sprite-sheet effects on one board.
--
-- Every cell is one renderImage per frame. The frame number comes from
-- UI.GetTickCount(), so nothing here keeps state between frames and each effect
-- runs at the same speed whatever the frame rate does.
-- ==========================================================================

local ui = require("UI")
local Enums = require("Enums")
local R = require("Registry")

local WIN_ID = R.win.fxshowcase
local SLOT0 = R.slot.effects

local CELL = 128     -- source cell in every atlas
local FRAMES = 16
local GRID = 4
local STEP = 85      -- ms per frame
local CYCLE = 2300   -- one run plus the pause before it starts over
local LOOP = FRAMES * STEP   -- effects that read as continuous never pause

local GOLD = RGBA(212, 172, 24, 255)
local GOLD_DIM = RGBA(126, 100, 8, 235)
local HEAD_BG = RGBA(48, 20, 20, 252)
local BODY_BG = RGBA(10, 9, 12, 246)
local CELL_BG = RGBA(20, 19, 26, 255)
local TEXT_DIM = RGBA(150, 142, 126, 255)
local WHITE = RGBA(255, 255, 255, 255)

-- name, label, draw mode, ms offset so the board does not pulse in unison.
-- loop marks the ones that read as continuous, so they run without a pause.
local FX = {
	{ file = "fx_explosion.tga", label = "explosion", mode = Enums.Image.ADD, offset = 0 },
	{ file = "fx_lightning.tga", label = "lightning", mode = Enums.Image.ADD, offset = 128 },
	{ file = "fx_coins.tga", label = "gold burst", mode = Enums.Image.NORMAL, offset = 256 },
	{ file = "fx_rune.tga", label = "summon rune", mode = Enums.Image.ADD, offset = 384 },
	{ file = "fx_sparkle.tga", label = "sparkle", mode = Enums.Image.ADD, offset = 512, loop = true },
	{ file = "fx_impact.tga", label = "hit spark", mode = Enums.Image.ADD, offset = 640 },
	{ file = "fx_smoke.tga", label = "smoke", mode = Enums.Image.NORMAL, offset = 768 },
	{ file = "fx_shock.tga", label = "shockwave", mode = Enums.Image.ADD, offset = 896 },
	{ file = "fx_flame.tga", label = "flame", mode = Enums.Image.ADD, offset = 1024, loop = true },
	{ file = "fx_portal.tga", label = "portal", mode = Enums.Image.ADD, offset = 1152, loop = true },
	{ file = "fx_slash.tga", label = "slash", mode = Enums.Image.ADD, offset = 1280 },
	{ file = "fx_meteor.tga", label = "meteor", mode = Enums.Image.ADD, offset = 1408 },
	{ file = "fx_heal.tga", label = "heal", mode = Enums.Image.ADD, offset = 1536, loop = true },
	{ file = "fx_frostshard.tga", label = "ice shards", mode = Enums.Image.ADD, offset = 1664 },
	{ file = "fx_levelup.tga", label = "level up", mode = Enums.Image.ADD, offset = 1792 },
	{ file = "fx_bubbles.tga", label = "poison", mode = Enums.Image.ADD, offset = 1920, loop = true },
	{ file = "fx_wisp.tga", label = "soul wisps", mode = Enums.Image.ADD, offset = 2048, loop = true },
	{ file = "fx_confetti.tga", label = "confetti", mode = Enums.Image.NORMAL, offset = 2176 },
}

for i, fx in ipairs(FX) do
	fx.slot = SLOT0 + i - 1
	UI.LoadImage(fx.slot, "Custom\\Interface\\UI\\Effects\\" .. fx.file)
end

local W, H = 634, 456
local PAD = 7
local HEADER_H = 22
local BOX = 100         -- how big a cell is drawn
local GAP = (W - PAD * 2 - BOX * 6) / 5
local ROW_Y = { 30, 156, 282 }

local hud = ui.Window{
	id = WIN_ID,
	anchor = "center",
	mode = "window",   -- floating tier: a HUD panel draws under the game windows
	drag = { 0, 0, W, HEADER_H },
	w = W, height = H,
}

-- Set by the reward button; nil while no burst is running.
local burstAt = nil

-- One cell of a sheet, picked by elapsed time. Returns false once it runs out.
local function drawFrame(h, slot, elapsed, x, y, size, mode)
	local i = math.floor(elapsed / STEP)

	if i < 0 or i >= FRAMES then
		return false
	end

	h:renderImage(slot, x, y, size, size,
				  (i % GRID) * CELL, math.floor(i / GRID) * CELL, CELL, CELL,
				  WHITE, mode + Enums.Image.SMOOTH)
	return true
end

if hud then
	hud:background(function(s, h)
		h:renderColor(0, 0, s.w, s.h, BODY_BG)
		h:renderColor(0, 0, s.w, HEADER_H, HEAD_BG)
		h:renderColor(0, HEADER_H, s.w, 1, GOLD_DIM)
		h:renderColor(0, 0, s.w, 1, GOLD_DIM)
		h:renderColor(0, s.h - 1, s.w, 1, GOLD_DIM)
		h:renderColor(0, 0, 1, s.h, GOLD_DIM)
		h:renderColor(s.w - 1, 0, 1, s.h, GOLD_DIM)

		h:renderText("LUA UI  -  EFFECT SHOWCASE", 0, 0, s.w, HEADER_H, ALIGN_CENTER, GOLD, 12)

		local now = UI.GetTickCount()

		for i, fx in ipairs(FX) do
			local col = (i - 1) % 6
			local row = math.floor((i - 1) / 6) + 1
			local x = PAD + col * (BOX + GAP)
			local y = ROW_Y[row]

			h:renderColor(x, y, BOX, BOX, CELL_BG)
			h:renderColor(x, y, BOX, 1, GOLD_DIM)
			h:renderColor(x, y + BOX - 1, BOX, 1, GOLD_DIM)
			h:renderColor(x, y, 1, BOX, GOLD_DIM)
			h:renderColor(x + BOX - 1, y, 1, BOX, GOLD_DIM)

			local span = fx.loop and LOOP or CYCLE
			drawFrame(h, fx.slot, (now + fx.offset) % span, x, y, BOX, fx.mode)
			h:renderText(fx.label, x, y + BOX + 3, BOX, 13, ALIGN_CENTER, TEXT_DIM, 10)
		end

		-- The click-driven case: one burst, centred, drawn over everything else.
		if burstAt then
			local size = 220

			if not drawFrame(h, FX[3].slot, now - burstAt, (s.w - size) / 2,
								  (s.h - size) / 2 - 12, size, Enums.Image.NORMAL) then
				burstAt = nil
			end
		end

		h:renderText("eighteen sprite sheets, one renderImage per frame, all timed from UI.GetTickCount()",
					  0, s.h - 17, s.w, 13, ALIGN_CENTER, TEXT_DIM, 9)
	end)

	local row = hud:Row{ top = 406, padding = (W - 150) / 2, spacing = 0 }

	row:Button("claim reward", {
		w = 150, h = 24, fontSize = 12,
		onClick = function() burstAt = UI.GetTickCount() end,
	})

	-- Windows are created hidden; "ingame" keeps it off character select.
	Event.on("ingame", function() hud:show(true) end)
end
