--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- Emoji.lua - the emoji picker of the game chat.
--
-- A button at the right end of the chat input opens a grid of emoji, and a
-- click puts the emoji's code into the message. The chat draws the pictures
-- itself: Chat.ozg and hudPlayerName.ozg turn the codes into images.
--
-- The emoji come from EmojiData.lua, the texts from CustomText.xml, section
-- Emoji. The server can turn emoji off for everyone (Config\Emoji.xml on its
-- side), a player only for their own client with "Show emoji" in the picker,
-- kept as EmojiShow under [LuaUI] in config.ini.
-- ============================================================================

local ui    = require("UI")
local R     = require("Registry")
local Enums = require("Enums")

-- Every text comes from CustomText.xml, section Emoji; a missing one shows its key, so the gap is plain to see
local function T(id)
	return ui.LangText("Emoji", id, "[Emoji " .. id .. "]")
end

local L = {
	title = T(0),
	recent = T(1),
	hint = T(2),
	full = T(3),
	noChat = T(4),
	show = T(5),
	noData = T(6),
	oldDll = T(7),
	idTaken = T(8),
	noOverlay = T(9),
	cats = { faces = T(10), hands = T(11), game = T(12) },
	close = T(13),
}

local function report(text)
	local w = UI.NewWindow(R.win.emojierror, 8, 26, 440, 18)

	if w == nil then
		return
	end

	w.mode = "hud"
	w.clickThrough = true
	w.render = function(h)
		h:renderColor(0, 0, 440, 18, RGBA(0, 0, 0, 210))
		h:renderText(L.title .. ": " .. tostring(text), 4, 0, 432, 18, ALIGN_LEFT, RGBA(255, 110, 110, 255), FontM)
	end
	w.visible = true
end

local okData, D = pcall(require, "EmojiData")

if not okData or type(D) ~= "table" then
	-- gsub, not string.format: a translation that drops or adds a % marker must not raise
	report((L.noData:gsub("%%s", function() return tostring(D) end)))
	return
end

if UI.GameInvoke == nil or UI.ScreenPixels == nil or UI.GameToCanvas == nil then
	report(L.oldDll)
	return
end

-- General channel opcode of the server's Emoji.lua: the client asks once in game, the server answers byte 1 on / 0 off
local CONFIG_OP = 130
local OPTION = "EmojiShow"

-- server: the admin's switch (on until the server says otherwise); show: the player's, kept in config.ini [LuaUI]
local State = { server = true, show = true }

if UI.GetOption then
	State.show = UI.GetOption(OPTION, "1") ~= "0"
end

local function setShow(on)
	State.show = on

	if UI.SetOption then
		UI.SetOption(OPTION, on and "1" or "0")
	end
end

if Net and Net.OnPacket and Net.CreatePacket then
	Net.OnPacket(CONFIG_OP, function(reader)
		State.server = reader:byte() ~= 0
	end)

	local function ask()
		Net.CreatePacket(CONFIG_OP):send()
	end

	Event.on("ingame", ask)

	if Input.GameState() == Enums.GameState.IN_GAME then
		ask()
	end
end

local GOLD      = RGBA(198, 157, 0, 255)
local GOLD_SOFT = RGBA(198, 157, 0, 150)
local TEXT      = RGBA(225, 220, 205, 255)
local MUTED     = RGBA(150, 142, 125, 255)
local RED       = RGBA(255, 110, 110, 255)
local WHITE     = RGBA(255, 255, 255, 255)

-- Layout in 1080p pixels; Y() and X() turn them into window units (X also undoes the canvas stretch on wide screens)
local PAD, CELL, ICON, HEADER, FOOTER, BUTTON, GAP, TAB_ICON = 8, 32, 26, 28, 28, 22, 4, 18
local MIN_COLS = 8
local RECENT_MAX = 8
local DEFAULT_RECENT = { "smile", "lol", "love", "like", "heart", "fire", "gg", "pvp" }
local CAT_ICON = { faces = "smile", hands = "like", game = "pvp" }

local byId = {}

for _, e in ipairs(D.list) do
	byId[e.id] = e
end

local recent = {}

for _, id in ipairs(DEFAULT_RECENT) do
	if byId[id] then
		recent[#recent + 1] = id
	end
end

-- Tab 1 is the recent list, the rest follow the categories of EmojiData
local tabs = { { label = L.recent, icon = "star", ids = recent, recent = true } }

for _, c in ipairs(D.categories) do
	local ids = {}

	for _, e in ipairs(D.list) do
		if e.cat == c.id then
			ids[#ids + 1] = e.id
		end
	end

	tabs[#tabs + 1] = { label = L.cats[c.id] or c.id, icon = CAT_ICON[c.id] or ids[1], ids = ids }
end

local M = { u = 0, k = 1, px = 1 }

local function measure()
	local sw, sh = UI.ScreenPixels()

	if sw == nil or sw <= 0 or sh <= 0 then
		return false
	end

	local u = 480 / (1080 * UI.Scale())
	local k = (sh / 480) / (sw / 640)
	local changed = math.abs(u - M.u) > 0.0001 or math.abs(k - M.k) > 0.0001
	M.u, M.k, M.px = u, k, sh / 1080
	return changed
end

local function Y(px) return px * M.u end
local function X(px) return px * M.u * M.k end

-- The smallest atlas at least as big as the icon on screen, so GL_LINEAR only ever shrinks it a little
local atlasLoaded = {}

local function atlasFor(iconPx)
	local want = iconPx * M.px
	local pick = D.atlas[#D.atlas]

	for _, a in ipairs(D.atlas) do
		if a.size >= want * 0.95 then
			pick = a
			break
		end
	end

	local slot = R.slot["emoji" .. pick.size]

	if not atlasLoaded[pick.size] then
		atlasLoaded[pick.size] = UI.LoadImage(slot, pick.path) ~= false
	end

	return slot, pick
end

local function drawEmoji(h, id, x, y, w, hgt, iconPx, color)
	local e = byId[id]

	if e == nil then
		return
	end

	local slot, a = atlasFor(iconPx)
	local col, row = e.cell % D.cols, math.floor(e.cell / D.cols)
	h:renderImage(slot, x, y, w, hgt, col * a.size, row * a.size, a.size, a.size, color or WHITE, Enums.Image.SMOOTH)
end

local function frame(h, w, hgt, back)
	h:renderColor(0, 0, w, hgt, back)
	h:renderColor(0, 0, w, Y(1), GOLD_SOFT)
	h:renderColor(0, hgt - Y(1), w, Y(1), GOLD_SOFT)
	h:renderColor(0, 0, X(1), hgt, GOLD_SOFT)
	h:renderColor(w - X(1), 0, X(1), hgt, GOLD_SOFT)
end

-- ---- chat state ------------------------------------------------------------

local Chat = { ok = false, visible = false, edit = 0, x = 0, y = 0, w = 0, h = 0, left = 0, right = 0, top = 0, shown = nil, misses = 0 }

local function readChat()
	local s = UI.GameInvoke("_root.EmojiQuery")
	local v = {}

	if type(s) == "string" then
		for part in s:gmatch("[^,]+") do
			v[#v + 1] = tonumber(part)
		end
	end

	if #v < 6 then
		Chat.ok, Chat.visible = false, false
		Chat.misses = Chat.misses + 1
		return
	end

	-- an older Chat.ozg answers only the text box: the bar it sits in is then the box itself
	local left, right, top = v[7] or v[3], v[8] or v[5], v[9] or v[4]
	local cx, cy, cw, ch = UI.GameToCanvas(v[3], v[4], v[5] - v[3], v[6] - v[4])
	local bl, bt, bw = UI.GameToCanvas(left, top, right - left, 0)

	if cx == nil or bl == nil then
		Chat.ok, Chat.visible = false, false
		return
	end

	Chat.ok, Chat.misses = true, 0
	Chat.visible = v[1] == 1 and cw > 0 and ch > 0
	Chat.edit = v[2]
	Chat.x, Chat.y, Chat.w, Chat.h = cx, cy, cw, ch
	Chat.left, Chat.right, Chat.top = bl, bl + bw, bt
	-- stays nil for a Chat.ozg that cannot switch emoji off
	Chat.shown = nil

	if v[10] ~= nil then
		Chat.shown = v[10] ~= 0
	end
end

-- ---- picker ----------------------------------------------------------------

local picker = UI.NewWindow(R.win.emojipicker, 0, 0, 10, 10)
local bar = UI.NewWindow(R.win.emojibar, 0, 0, 10, 10)

if picker == nil or bar == nil then
	report(L.idTaken)
	return
end

local overlayOk = pcall(function()
	picker.mode = "overlay"
	bar.mode = "overlay"
end)

if not overlayOk then
	report(L.noOverlay)
	return
end

local P = { built = false, cells = {}, tabBtns = {}, tab = 2, hover = nil, flash = nil, flashUntil = 0, w = 0, h = 0, widthPx = 0, cols = MIN_COLS }

local function insert(id)
	local e = byId[id]
	local r = UI.GameInvoke("_root.EmojiInsert", e.code)

	if r == 1 or r == true then
		for i = #recent, 1, -1 do
			if recent[i] == id then
				table.remove(recent, i)
			end
		end

		table.insert(recent, 1, id)

		while #recent > RECENT_MAX do
			table.remove(recent)
		end
	elseif r == 0 or r == false then
		P.flash, P.flashUntil = L.full, UI.GetTickCount() + 1800
	else
		P.flash, P.flashUntil = L.noChat, UI.GetTickCount() + 2500
	end
end

local function textPx(text)
	return UI.GetTextWidth(text, FontM) / X(1)
end

local function build(widthPx)
	for _, b in ipairs(P.cells) do
		picker:delControl(b.id)
	end

	for _, t in ipairs(P.tabBtns) do
		picker:delControl(t.id)
	end

	if P.closeBtn then
		picker:delControl(P.closeBtn.id)
	end

	if P.showBtn then
		picker:delControl(P.showBtn.id)
	end

	P.cells, P.tabBtns = {}, {}
	P.cols = math.max(MIN_COLS, math.floor((widthPx - PAD * 2) / CELL))
	P.widthPx = math.max(widthPx, P.cols * CELL + PAD * 2)
	P.w = X(P.widthPx)

	-- one page high enough for the longest tab, so switching tabs never resizes the window
	local rows = 1

	for _, t in ipairs(tabs) do
		local count = t.recent and RECENT_MAX or #t.ids
		rows = math.max(rows, math.floor((count + P.cols - 1) / P.cols))
	end

	P.rows = rows

	-- tabs sit after the title, which gives way when the chat is too narrow for both
	local tabsPx = 0

	for _, t in ipairs(tabs) do
		t.wPx = TAB_ICON + 6 + textPx(t.label) + 14
		tabsPx = tabsPx + t.wPx
	end

	-- too narrow even for the labels: icons only
	P.iconTabs = PAD + tabsPx + 24 > P.widthPx

	if P.iconTabs then
		for _, t in ipairs(tabs) do
			t.wPx = TAB_ICON + 16
		end

		tabsPx = #tabs * (TAB_ICON + 16)
	end

	P.showTitle = PAD + textPx(L.title) + 16 + tabsPx + 24 <= P.widthPx
	local x = P.showTitle and (PAD + textPx(L.title) + 16) or PAD
	local nextId = 1

	for i, t in ipairs(tabs) do
		local b = picker:addButton(nextId, X(x), 0, X(t.wPx), Y(HEADER))
		nextId = nextId + 1
		b.render = function() end
		b.click = function() P.tab = i end
		P.tabBtns[i] = { id = b.id, btn = b, x = x }
		x = x + t.wPx
	end

	local gridLeft = (P.widthPx - P.cols * CELL) / 2
	local gridTop = HEADER + PAD / 2

	for i = 1, P.cols * rows do
		local col, row = (i - 1) % P.cols, math.floor((i - 1) / P.cols)
		local bx, by = X(gridLeft + col * CELL), Y(gridTop + row * CELL)
		local b = picker:addButton(nextId, bx, by, X(CELL), Y(CELL))
		local cell = { id = nextId, btn = b, index = i, x = bx, y = by }

		nextId = nextId + 1
		b.render = function() end
		b.click = function()
			local id = tabs[P.tab].ids[cell.index]

			if id then
				insert(id)
			end
		end
		P.cells[#P.cells + 1] = cell
	end

	P.closeBtn = picker:addButton(nextId, P.w - X(PAD + 16), Y((HEADER - 16) / 2), X(16), Y(16))
	P.closeBtn.render = function() end
	P.closeBtn.click = function() picker.visible = false end

	P.footerY = Y(gridTop + rows * CELL + PAD / 2)
	P.h = P.footerY + Y(FOOTER)

	-- the player's switch sits at the right of the footer: a box and its label
	P.showWPx = 12 + 6 + textPx(L.show) + 4
	P.showXPx = P.widthPx - PAD - P.showWPx
	P.showBtn = picker:addButton(nextId + 1, X(P.showXPx - 4), P.footerY, X(P.showWPx + 8), Y(FOOTER))
	P.showBtn.render = function() end
	P.showBtn.click = function() setShow(not State.show) end
	picker.width, picker.height = P.w, P.h
	P.built = true
end

local function renderPicker(h)
	local now = UI.GetTickCount()
	frame(h, P.w, P.h, RGBA(10, 8, 5, 232))

	h:renderColor(X(1), Y(1), P.w - X(2), Y(HEADER) - Y(1), RGBA(32, 25, 12, 235))
	h:renderColor(0, Y(HEADER), P.w, Y(1), GOLD_SOFT)

	if P.showTitle then
		h:renderText(L.title, X(PAD), 0, X(textPx(L.title) + 4), Y(HEADER), ALIGN_LEFT, GOLD, FontM)
	end

	for i, t in ipairs(tabs) do
		local tb = P.tabBtns[i]
		local active = P.tab == i
		local hot = tb.btn.hover

		if active then
			h:renderColor(X(tb.x + 2), Y(3), X(t.wPx - 4), Y(HEADER - 4), RGBA(198, 157, 0, 38))
			h:renderColor(X(tb.x + 2), Y(HEADER - 2), X(t.wPx - 4), Y(2), GOLD)
		elseif hot then
			h:renderColor(X(tb.x + 2), Y(3), X(t.wPx - 4), Y(HEADER - 4), RGBA(198, 157, 0, 20))
		end

		local iconAlpha = (active or hot) and 255 or 150
		local ix = P.iconTabs and (t.wPx - TAB_ICON) / 2 or 7
		drawEmoji(h, t.icon, X(tb.x + ix), Y((HEADER - TAB_ICON) / 2), X(TAB_ICON), Y(TAB_ICON), TAB_ICON, RGBA(255, 255, 255, iconAlpha))

		if not P.iconTabs then
			h:renderText(t.label, X(tb.x + 7 + TAB_ICON + 6), 0, X(t.wPx - TAB_ICON - 13), Y(HEADER), ALIGN_LEFT, (active or hot) and TEXT or MUTED, FontM)
		end
	end

	h:renderText(L.close, P.w - X(PAD + 16), Y((HEADER - 16) / 2), X(16), Y(16), ALIGN_CENTER, P.closeBtn.hover and WHITE or MUTED, FontM)

	P.hover = nil
	local ids = tabs[P.tab].ids
	local inset = (CELL - ICON) / 2

	for _, c in ipairs(P.cells) do
		local id = ids[c.index]

		if id then
			if c.btn.hover then
				P.hover = id
				h:renderColor(c.x + X(1), c.y + Y(1), X(CELL - 2), Y(CELL - 2), RGBA(198, 157, 0, 50))
				local big = ICON * 1.15
				local off = (CELL - big) / 2
				drawEmoji(h, id, c.x + X(off), c.y + Y(off), X(big), Y(big), big)
			else
				drawEmoji(h, id, c.x + X(inset), c.y + Y(inset), X(ICON), Y(ICON), ICON)
			end
		elseif tabs[P.tab].recent and c.index <= RECENT_MAX then
			h:renderColor(c.x + X(inset + 8), c.y + Y(CELL / 2), X(ICON - 16), Y(1), RGBA(198, 157, 0, 35))
		end
	end

	local fy = P.footerY
	h:renderColor(X(PAD), fy, P.w - X(PAD * 2), Y(1), RGBA(198, 157, 0, 70))

	-- room left of the switch for the hint, the warning or the hovered code
	local textW = P.showXPx - PAD - 10

	if P.flash and now < P.flashUntil then
		h:renderText(P.flash, X(PAD), fy, X(textW), Y(FOOTER), ALIGN_LEFT, RED, FontM)
	elseif P.hover then
		local e = byId[P.hover]
		local size = FOOTER - 8
		drawEmoji(h, e.id, X(PAD), fy + Y(4), X(size), Y(size), size)
		local cx = PAD + size + 8
		h:renderText(e.code, X(cx), fy, X(textPx(e.code) + 4), Y(FOOTER), ALIGN_LEFT, GOLD, FontM)

		if #e.aliases > 0 then
			local ax = cx + textPx(e.code) + 14
			h:renderText(table.concat(e.aliases, "   "), X(ax), fy, X(math.max(0, PAD + textW - ax)), Y(FOOTER), ALIGN_LEFT, MUTED, FontM)
		end
	else
		h:renderText(L.hint, X(PAD), fy, X(textW), Y(FOOTER), ALIGN_LEFT, MUTED, 11)
	end

	local bx, by = P.showXPx, (FOOTER - 12) / 2
	local hot = P.showBtn.hover
	h:renderColor(X(bx), fy + Y(by), X(12), Y(12), RGBA(0, 0, 0, 200))
	h:renderColor(X(bx), fy + Y(by), X(12), Y(1), hot and GOLD or GOLD_SOFT)
	h:renderColor(X(bx), fy + Y(by + 11), X(12), Y(1), hot and GOLD or GOLD_SOFT)
	h:renderColor(X(bx), fy + Y(by), X(1), Y(12), hot and GOLD or GOLD_SOFT)
	h:renderColor(X(bx + 11), fy + Y(by), X(1), Y(12), hot and GOLD or GOLD_SOFT)

	if State.show then
		h:renderColor(X(bx + 3), fy + Y(by + 3), X(6), Y(6), GOLD)
	end

	h:renderText(L.show, X(bx + 18), fy, X(P.showWPx - 18), Y(FOOTER), ALIGN_LEFT, (hot or State.show) and TEXT or MUTED, FontM)
end

picker.render = renderPicker

-- ---- chat button -------------------------------------------------------------

local B = { btn = nil, w = 0, h = 0, size = BUTTON }

local function buildBar()
	if B.btn then
		bar:delControl(B.btn.id)
	end

	B.w, B.h = X(B.size), Y(B.size)
	bar.width, bar.height = B.w, B.h
	B.btn = bar:addButton(1, 0, 0, B.w, B.h)
	B.btn.render = function() end
	B.btn.click = function()
		picker.visible = not picker.visible
	end
end

bar.render = function(h)
	local open = picker.visible
	local hot = B.btn and B.btn.hover

	-- the picker's own dark panel and gold edge, so the open button reads as part of it
	if open then
		frame(h, B.w, B.h, RGBA(10, 8, 5, 232))
	elseif hot then
		frame(h, B.w, B.h, RGBA(24, 19, 10, 215))
	end

	local s = B.size * ((open or hot) and 0.86 or 0.8)
	local off = (B.size - s) / 2
	-- dimmed while the player has emoji off, so the button still says where to turn them back on
	drawEmoji(h, "smile", X(off), Y(off), X(s), Y(s), s, (State.show or open or hot) and WHITE or RGBA(255, 255, 255, 110))
end

-- ---- per frame -----------------------------------------------------------------

local wasEdit = 0

local function place()
	local scale = UI.Scale()
	-- the button fills the text box's height, within reason
	local size = math.floor(math.max(16, math.min(BUTTON, Chat.h / (Y(1) * scale))) + 0.5)

	if size ~= B.size then
		B.size = size
		buildBar()
	end

	local bw, bh = B.w * scale, B.h * scale
	-- inside the text box at its right end, so the button covers nothing but the box itself
	bar.x = Chat.x + Chat.w - bw - X(3) * scale
	bar.y = Chat.y + (Chat.h - bh) / 2

	if picker.visible then
		-- as wide as the chat's bottom bar and standing on top of it, above the tab buttons
		local widthPx = (Chat.right - Chat.left) / (X(1) * scale)

		if math.abs(widthPx - P.widthPx) > 1 and math.max(MIN_COLS * CELL + PAD * 2, widthPx) ~= P.widthPx then
			build(widthPx)
		end

		local pw, ph = P.w * scale, P.h * scale
		local x = math.max(0, math.min(Chat.left, UI.ScreenWidth() - pw))
		local y = Chat.top - ph - Y(GAP) * scale

		if y < 0 then
			y = Chat.y + Chat.h + Y(GAP) * scale
		end

		picker.x, picker.y = x, y
	end
end

local function hideAll()
	picker.visible = false
	bar.visible = false
end

local function clickedOutside()
	if not Input.KeyPressed(VK.LBUTTON) then
		return false
	end

	local mx, my = Input.MouseX(), Input.MouseY()
	local scale = UI.Scale()
	local inside = function(x, y, w, h) return mx >= x and mx <= x + w and my >= y and my <= y + h end

	return not (inside(picker.x, picker.y, P.w * scale, P.h * scale)
		or inside(bar.x, bar.y, B.w * scale, B.h * scale)
		or inside(Chat.x, Chat.y, Chat.w, Chat.h))
end

Event.on("update", function()
	if Input.GameState() ~= Enums.GameState.IN_GAME then
		hideAll()
		return
	end

	if measure() or not P.built then
		build(P.widthPx > 0 and P.widthPx or 0)
		buildBar()
	end

	readChat()

	-- in game for a while and the chat still has no EmojiQuery: the client has the stock Chat.ozg
	if Chat.misses == 600 then
		report(L.noChat)
	end

	-- the chat movie forgets the switch when it reloads, so it is compared every frame rather than sent once
	local want = State.server and State.show

	if Chat.ok and Chat.shown ~= nil and Chat.shown ~= want then
		UI.GameInvoke("_root.EmojiSetEnabled", want)
	end

	if not Chat.visible or not State.server then
		hideAll()
		return
	end

	if not bar.visible then
		bar.visible = true
	end

	if picker.visible then
		-- the chat input closing (message sent, ESC) closes the picker with it
		if (wasEdit ~= 0 and Chat.edit == 0) or Input.KeyPressed(VK.ESCAPE) or clickedOutside() then
			picker.visible = false
		end
	end

	wasEdit = Chat.edit
	place()
end)
