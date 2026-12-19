--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ==========================================================================
-- ItemModels.lua - the game's own item models drawn in a Lua window.
--
-- Every cell is one renderItem call: the model is fitted to the box and the
-- game's tooltip shows on hover. renderItem answers true while the mouse is
-- on the model, which is what the "mouse:" line reads. The captions are the
-- items' own names (item.name). The Tooltip button switches the tooltip off
-- and on; Close hides the window until the game is entered again.
-- ==========================================================================

local ui = require("UI")
local R = require("Registry")
local Enums = require("Enums")

-- cat, index, level
local ITEMS = {
	{ 14, 13, 0 },
	{ 14, 14, 0 },
	{ 14, 53, 0 },
	{ 0, 0, 9 },
	{ 5, 0, 0 },
	{ 6, 0, 0 },
	{ 12, 36, 0 },
	{ 13, 0, 0 },
}

local COLS, CELL, GAP, CAPTION = 4, 72, 8, 14
local BUTTON_W = 120
local W = COLS * CELL + (COLS + 1) * GAP
local GRID_TOP = 34
local ROWS = math.ceil(#ITEMS / COLS)
local H = GRID_TOP + ROWS * (CELL + CAPTION + GAP) + 54

local WHITE = RGBA(255, 255, 255, 255)

-- The way the game names an item: its name, then " +level" once it has one.
local function itemName(it)
	if it.level > 0 then
		return ("%s +%d"):format(it.name, it.level)
	end

	return it.name
end

-- Item.Create answers nil until the game has its item factory, so items are made on first use.
local made, names = {}, {}

local function item(i)
	if made[i] == nil then
		local e = ITEMS[i]
		made[i] = Item.Create(e[1], e[2], e[3])

		if made[i] then
			names[i] = itemName(made[i])
		end
	end

	return made[i]
end

local tooltip = true

local win = ui.Window{
	id = R.win.itemmodels,
	center = true,
	w = W, height = H,
	title = "Item models",
	drag = true,
}

if win then
	win:background(function(s, h)
		h:renderColor(0, 0, s.w, s.h, RGBA(0, 0, 0, 200))
		h:renderColor(0, 0, s.w, 1, RGBA(198, 157, 0, 140))
		h:renderColor(0, s.h - 1, s.w, 1, RGBA(198, 157, 0, 140))

		local hovered = "-"

		for i = 1, #ITEMS do
			local x = GAP + ((i - 1) % COLS) * (CELL + GAP)
			local y = GRID_TOP + math.floor((i - 1) / COLS) * (CELL + CAPTION + GAP)
			local it = item(i)

			h:renderColor(x, y, CELL, CELL, RGBA(25, 22, 18, 255))

			if it and h:renderItem(it, x + 2, y + 2, CELL - 4, CELL - 4, tooltip) then
				hovered = names[i]
			end

			h:renderText(names[i] or "(no item)", x - GAP / 2, y + CELL + 1, CELL + GAP, 12, ALIGN_CENTER, RGBA(200, 200, 200, 255), FontS)
		end

		h:renderText("mouse: " .. hovered, 0, s.h - 52, s.w, 14, ALIGN_CENTER, RGBA(150, 200, 255, 255), FontS)
	end)

	local row = win:Row{ top = H - 34, x = (W - 2 * BUTTON_W - GAP) / 2, spacing = GAP }
	local tooltipButton

	tooltipButton = row:Button("Tooltip: on", {
		w = BUTTON_W,
		onClick = function()
			tooltip = not tooltip
			tooltipButton:setText(tooltip and "Tooltip: on" or "Tooltip: off", WHITE, 0)
		end,
	})

	row:Button("Close", {
		w = BUTTON_W,
		onClick = function()
			win:show(false)
		end,
	})

	Event.on("ingame", function()
		win:show(true)
	end)

	if Input.GameState() == Enums.GameState.IN_GAME then
		win:show(true)
	end
end
