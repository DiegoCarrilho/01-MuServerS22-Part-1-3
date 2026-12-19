--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- SkinShop.lua - buying and wearing transformation skins.
--
-- Shop lists the catalogue, My skins what the character owns. A skin is
-- bought for a time or for good, extended, put on and taken off; worn, it
-- changes the character's look into the skin's monster.
--
-- The catalogue is Data\Local\SkinShop.xdc, the server's Config\SkinShop.xml
-- encrypted, so both sides know the same skins, options and prices. Every
-- text, the skin names included, comes from CustomText.xml, section
-- SkinShop. The protocol is P.SkinShop in Protocol.lua.
--
-- The key in the catalogue (Key) toggles the window, the X in the header
-- closes it.
-- ============================================================================

local ui  = require("UI")
local R   = require("Registry")
local net = require("Net")
local P   = require("Protocol")

local S = P.SkinShop

local CONFIG_XDC = "Data\\Local\\SkinShop.xdc"
local ATLAS_PATH = "Custom\\Interface\\SkinShop\\SkinShop.tga"
local TABS_PATH  = "Custom\\Interface\\SkinShop\\SkinShopTabs.tga"

local MAX_OPTS = 5

-- Every text comes from CustomText.xml, section SkinShop; a missing one shows its key, so the gap is plain to see
local function T(id)
	return ui.LangText("SkinShop", id, "[SkinShop " .. id .. "]")
end

local L = {
	title = T(0), tabShop = T(1), tabOwned = T(2),
	search = T(3), hideExpired = T(4), info = T(5),
	buy = T(6), equip = T(7), unequip = T(8), extend = T(9),
	permanent = T(10), days = T(11), hours = T(12), minutes = T(13),
	expired = T(14), active = T(15), owned = T(16), left = T(17),
	noFunds = T(18), ownedForever = T(19),
	notOwned = T(20), isExpired = T(21),
	priceChanged = T(22), blocked = T(23),
	badSkin = T(24), bought = T(25),
	confirmBuy = T(26), yes = T(27), no = T(28), balance = T(29),
	noPreview = T(30), dragHint = T(31),
	equipped = T(32), unequipped = T(33),
	confirmExtend = T(34), empty = T(35), failed = T(36),
	unknownSkin = T(37), errorBar = T(38), badKey = T(39),
	idTaken = T(40), expiredNotice = T(41), statusJoin = T(42), nameSpan = T(43), thousands = T(44),
	badgeMonster = T(45), badgePlayer = T(46), typePlayer = T(47), typeMonster = T(48),
}

-- Without dev mode a broken script or catalogue is silent; this puts the reason on screen instead.
local function report(text)
	local w = UI.NewWindow(R.win.skinshoperror, 8, 8, 440, 18)

	if w == nil then
		return
	end

	w.mode = "hud"
	w.clickThrough = true
	w.render = function(h)
		h:renderColor(0, 0, 440, 18, RGBA(0, 0, 0, 210))
		local line = L.errorBar:find("%s", 1, true) and L.errorBar:format(tostring(text)) or (L.errorBar .. " " .. tostring(text))
		h:renderText(line, 4, 0, 432, 18, ALIGN_LEFT, RGBA(255, 110, 110, 255), FontM)
	end
	w.visible = true
end

local NOTICE_W, NOTICE_H = 640, 44
local NOTICE_MS = 5000
local noticeText, noticeUntil = "", 0

-- A timed look running out, shown like the game's own notices: gold, mid-screen, gone after a few seconds.
local function notice(text)
	local w = UI.GetWindow(R.win.skinshopnotice)

	if w == nil then
		-- x and y are canvas units, the size is scaled by UI.Scale()
		w = UI.NewWindow(R.win.skinshopnotice, (640 - NOTICE_W * UI.Scale()) / 2, 80, NOTICE_W, NOTICE_H)

		if w == nil then
			return
		end

		w.mode = "hud"
		w.clickThrough = true
		w.render = function(h)
			h:renderColor(0, 0, NOTICE_W, NOTICE_H, RGBA(0, 0, 0, 150))
			h:renderText(noticeText, 0, 0, NOTICE_W, NOTICE_H, ALIGN_CENTER, RGBA(255, 210, 80, 255), FontL)
		end
	end

	noticeText = text
	noticeUntil = UI.GetTickCount() + NOTICE_MS
	w.visible = true
end

Event.on("update", function()
	if noticeUntil ~= 0 and UI.GetTickCount() > noticeUntil then
		noticeUntil = 0
		local w = UI.GetWindow(R.win.skinshopnotice)

		if w ~= nil then
			w.visible = false
		end
	end
end)

-- ---- catalogue -------------------------------------------------------------

local Catalog = { skins = {}, byId = {}, coins = {}, key = nil }

local function attrNum(node, name, default)
	local v = tonumber(node.attr[name] or "")
	return v ~= nil and v or default
end

-- The catalogue's *ID attributes point at texts of the same section: currencies 50 and up, skins 100 and up
local function catalogText(node, name, fallback)
	local id = attrNum(node, name, nil)
	return id ~= nil and T(id) or fallback
end

-- Ctrl, Shift and Alt under the names Key accepts; VK calls Alt MENU
local MODIFIERS = { CTRL = VK.CONTROL, CONTROL = VK.CONTROL, SHIFT = VK.SHIFT, ALT = VK.MENU }

-- Key is modifiers joined with "+" before one key named as in VK: "F5", "Ctrl+K", "Ctrl+Shift+F5"
-- nil for two keys, a modifier alone, a mouse button or a name VK does not know
local function parseKey(text)
	local combo = { key = nil, mods = { [VK.CONTROL] = false, [VK.SHIFT] = false, [VK.MENU] = false } }

	for part in text:gmatch("[^+]+") do
		local name = part:match("^%s*(.-)%s*$"):upper()
		local vk = VK[name]

		if MODIFIERS[name] ~= nil then
			combo.mods[MODIFIERS[name]] = true
		elseif combo.key == nil and vk ~= nil and combo.mods[vk] == nil and vk > VK.MBUTTON then
			combo.key = vk
		else
			return nil
		end
	end

	return combo.key ~= nil and combo or nil
end

-- The combination must match exactly, so F5 stays free while Ctrl+F5 is bound elsewhere
local function keyPressed(combo)
	if not Input.KeyPressed(combo.key) then
		return false
	end

	for vk, wanted in pairs(combo.mods) do
		if Input.KeyDown(vk) ~= wanted then
			return false
		end
	end

	return true
end

local function loadCatalog()
	local root, err = Data.LoadXdc(CONFIG_XDC)

	if root == nil then
		report(tostring(err))
		return
	end

	local defaultCoin = attrNum(root, "DefaultCurrency", P.COIN.WCOIN)
	local key = root.attr.Key or ""

	if key:find("%S") ~= nil then
		Catalog.key = parseKey(key)

		if Catalog.key == nil then
			report(L.badKey:format(key, CONFIG_XDC))
		end
	end

	for _, group in ipairs(root.kids) do
		if group.name == "Currencies" then
			for _, c in ipairs(group.kids) do
				local id = attrNum(c, "ID", -1)

				if id >= 0 then
					local icon = c.attr.Icon or ""
					local name = catalogText(c, "NameID", "?")
					Catalog.coins[id] = {
						name = name,
						short = catalogText(c, "ShortID", name),
						icon = icon ~= "" and icon or nil,
						slot = icon ~= "" and R.slot["skinshop_coin" .. id] or nil,
					}
				end
			end
		elseif group.name == "Skins" then
			for _, node in ipairs(group.kids) do
				local id = attrNum(node, "ID", 0)

				if node.name == "Skin" and id > 0 and id < S.NONE and Catalog.byId[id] == nil then
					local skinCoin = attrNum(node, "Currency", defaultCoin)
					local skin = {
						id = id,
						monster = attrNum(node, "Monster", -1),
						name = catalogText(node, "NameID", L.unknownSkin:format(id)),
						desc = catalogText(node, "DescriptionID", ""),
						summary = catalogText(node, "SummaryID", ""),
						-- only the badge here; how the skin plays is up to the DLL
						player = attrNum(node, "Player", 0) == 1,
						zoom = attrNum(node, "Zoom", 1),
						options = {},
					}

					for _, o in ipairs(node.kids) do
						if o.name == "Option" and #skin.options < MAX_OPTS then
							skin.options[#skin.options + 1] = {
								seconds = attrNum(o, "Days", 0) * 86400 + attrNum(o, "Hours", 0) * 3600,
								price = attrNum(o, "Price", 0),
								coin = attrNum(o, "Currency", skinCoin),
							}
						end
					end

					skin.search = skin.name:lower()
					Catalog.skins[#Catalog.skins + 1] = skin
					Catalog.byId[id] = skin
				end
			end
		end
	end
end

-- ---- state from the server -------------------------------------------------

local State = { balance = {}, active = S.NONE, owned = {} }

local function ownedEntry(id)
	return State.owned[id]
end

local function secondsLeft(entry)
	if entry.permanent then
		return nil
	end

	local left = entry.expireAt - os.time()
	return left > 0 and left or 0
end

-- ---- formatting ------------------------------------------------------------

local function grouped(n)
	local s = tostring(math.floor(n or 0))
	local head = #s % 3
	local parts = {}

	if head > 0 then
		parts[1] = s:sub(1, head)
	end

	for i = head + 1, #s, 3 do
		parts[#parts + 1] = s:sub(i, i + 2)
	end

	return table.concat(parts, L.thousands)
end

local function spanText(seconds)
	if seconds == nil or seconds <= 0 then
		return L.permanent
	end

	local d = math.floor(seconds / 86400)
	local h = math.floor(seconds % 86400 / 3600)
	local m = math.floor(seconds % 3600 / 60)

	if d > 0 then
		return h > 0 and (L.days:format(d) .. " " .. L.hours:format(h)) or L.days:format(d)
	elseif h > 0 then
		return m > 0 and (L.hours:format(h) .. " " .. L.minutes:format(m)) or L.hours:format(h)
	end

	return L.minutes:format(math.max(m, 1))
end

local function coinOf(id)
	return Catalog.coins[id] or { name = "?", short = "?" }
end

local function priceText(opt)
	local coin = coinOf(opt.coin)
	return coin.slot and grouped(opt.price) or (grouped(opt.price) .. " " .. coin.short)
end

-- A label slides overflowing text instead of cutting it, so anything that may not fit is shortened here.
local function fit(text, width, size)
	text = tostring(text or "")

	if UI.GetTextWidth(text, size) <= width then
		return text
	end

	while #text > 0 and UI.GetTextWidth(text .. "..", size) > width do
		local i = #text

		-- step back over UTF-8 continuation bytes so a character is never cut in half
		while i > 1 and text:byte(i) >= 128 and text:byte(i) < 192 do
			i = i - 1
		end

		text = text:sub(1, i - 1)
	end

	return text .. ".."
end

-- Lua UI does not wrap; break on spaces by measured width, explicit newlines kept.
local function wrap(text, width, size)
	local lines = {}

	for para in (text .. "\n"):gmatch("(.-)\n") do
		local line = ""

		for word in para:gmatch("%S+") do
			local try = line == "" and word or (line .. " " .. word)

			if line ~= "" and UI.GetTextWidth(try, size) > width then
				lines[#lines + 1] = line
				line = word
			else
				line = try
			end
		end

		lines[#lines + 1] = line
	end

	return lines
end

-- ---- window ----------------------------------------------------------------

local function build()
	loadCatalog()

	-- 70% of the Season Pass window plus half of the screen left around it: a Lua window covers w * UI.Scale() of the 640x480 canvas.
	-- Text stays fixed screen pixels while boxes scale with the resolution, so the sizes leave room for a low one.
	local W, H     = 1064, 630
	local PAD      = 20
	local HEADER_H = 44
	local TAB_Y    = 52
	local TAB_H    = 30
	local TAB_GAP  = 4
	local TAB_W    = 130
	local BODY_Y   = TAB_Y + TAB_H + 14
	local BODY_H   = H - BODY_Y - PAD

	local LIST_X, LIST_W = PAD, 360
	local VIEW_X, VIEW_W = LIST_X + LIST_W + 14, 340
	local INFO_X         = VIEW_X + VIEW_W + 14
	local INFO_W         = W - INFO_X - PAD

	local LINE_H    = 20
	local ICON      = 16
	local SEARCH_H  = 26
	local BOX_LBL_W = 100
	local LIST_Y    = BODY_Y + SEARCH_H + 6
	local LIST_H    = BODY_H - SEARCH_H - 6
	local ROW_W     = LIST_W - 20
	local ROW_H     = 50
	local ROW_STEP  = ROW_H + 6
	local TAG_W     = 90
	local BADGE_H   = 18
	local PRICE_W   = 150
	-- summaries and statuses; not FontM - 2: Arial Unicode at 10px keeps the 9px letter heights and reads squashed
	local SMALL_FONT = FontM - 1

	local VIEW_H    = BODY_H - 44
	local ARROW_S   = 34
	local VIEW_ZOOM = 0.9

	local OPT_Y     = BODY_Y + 96
	local OPT_H     = 28
	local OPT_STEP  = OPT_H + 5
	local SPAN_W    = 120
	local OPT_PRICE_W = INFO_W - 12 - SPAN_W - 44
	local DESC_LINE = 21
	local MAX_DESC  = 12
	local NOTE_LINE = 19
	local NOTE_MAX  = 5
	local FOOT_H    = 104
	local FOOT_Y    = H - PAD - FOOT_H
	local BTN_H     = 34

	local SPIN_DEG  = 25    -- auto-rotation, degrees a second
	local TURN_DEG  = 120   -- while an arrow is held
	local SPIN_IDLE = 3000  -- ms after the last manual turn before auto-rotation resumes

	local GOLD   = RGBA(198, 157, 0, 255)
	local RULE   = RGBA(198, 157, 0, 140)
	local WHITE  = RGBA(220, 220, 220, 255)
	local BLUE   = RGBA(150, 200, 255, 255)
	local GREY   = RGBA(150, 150, 150, 255)
	local RED    = RGBA(255, 120, 120, 255)
	local GREEN  = RGBA(140, 220, 140, 255)
	-- UIPlacement is a HUD at alpha 110; a window that covers the world needs a denser back
	local BACK   = RGBA(0, 0, 0, 235)
	local SHADE  = RGBA(0, 0, 0, 110)
	-- most monsters are dark; a warm backdrop keeps them apart from the window
	local STAGE  = RGBA(58, 50, 37, 235)
	local SEP    = RGBA(198, 157, 0, 110)

	local ROW_FACE     = RGBA(255, 255, 255, 14)
	local ROW_SELECTED = RGBA(198, 157, 0, 70)
	local BTN_FACE     = RGBA(74, 52, 30, 255)
	local BADGE_MONSTER = RGBA(120, 52, 30, 255)
	local BADGE_PLAYER  = RGBA(34, 78, 124, 255)
	-- the type note: a tint of the badge's colour and a brighter bar on its left
	local NOTE_MONSTER = { tint = RGBA(120, 52, 30, 70), bar = RGBA(214, 118, 72, 255) }
	local NOTE_PLAYER  = { tint = RGBA(34, 78, 124, 70), bar = RGBA(96, 156, 220, 255) }

	local SR = {
		btn = { 0, 0, 128, 32 }, btnHover = { 128, 0, 128, 32 }, btnPressed = { 256, 0, 128, 32 }, btnOff = { 384, 0, 128, 32 },
		-- the MU Helper's tabs, in an atlas of their own
		tab = { R.slot.skinshoptabs, 0, 32, 103, 30 }, tabOn = { R.slot.skinshoptabs, 0, 0, 103, 30 },
		boxOff = { 256, 32, 16, 16 }, boxOffHover = { 272, 32, 16, 16 }, boxOffPressed = { 288, 32, 16, 16 },
		boxOn = { 304, 32, 16, 16 }, boxOnHover = { 320, 32, 16, 16 }, boxOnPressed = { 336, 32, 16, 16 },
		left = { 0, 64, 32, 32 }, leftHover = { 32, 64, 32, 32 }, leftPressed = { 64, 64, 32, 32 },
		right = { 128, 64, 32, 32 }, rightHover = { 160, 64, 32, 32 }, rightPressed = { 192, 64, 32, 32 },
		close = { 256, 64, 32, 32 }, closeHover = { 288, 64, 32, 32 }, closePressed = { 320, 64, 32, 32 },
		clock = { 352, 64, 32, 32 },
	}

	local win = ui.Window{
		id = R.win.skinshop,
		center = true,
		w = W, height = H,
		drag = { 0, 0, W - 48, HEADER_H },
	}

	if win == nil then
		report(L.idTaken:format(R.win.skinshop))
		return
	end

	local h = win:handle()
	local atlasTried, atlasReady, skinned = false, false, false
	local skinnable = {}

	local tab = "shop"
	local selected = { shop = nil, owned = nil }
	local option = 1
	local hideExpired = false
	local pending = 0
	local lastManual = 0
	-- { y, h, look } while Skin info shows a type note; the background draws its box
	local note = nil

	local function newButton(parent, x, y, w, hh, text)
		local b = parent:addButton(win:nextId(), x, y, w, hh)
		b.faceColor = BTN_FACE

		if text then
			b:setText(text, WHITE, FontM)
		end

		return b
	end

	local function newLabel(parent, x, y, w, hh, text, color, align)
		local l = parent:addLabel(win:nextId(), x, y, w, hh)
		l.text = text or ""
		l.slide = false
		l:setAlign(align or ALIGN_LEFT)
		l:setColor(color or WHITE)
		l.fontSize = FontM
		return l
	end

	-- a cut is { sx, sy, sw, sh } in the main atlas, or { slot, sx, sy, sw, sh }
	local function setCut(btn, state, cut)
		if #cut == 5 then
			btn:setImage(state, unpack(cut))
		else
			btn:setImage(state, R.slot.skinshop, unpack(cut))
		end
	end

	-- cuts = { normal, hover, pressed }; remembered so they can be applied once the atlas exists
	local function dress(btn, cuts)
		skinnable[btn] = cuts

		if skinned then
			setCut(btn, ui.STATE.NORMAL, cuts[1])
			setCut(btn, ui.STATE.HOVER, cuts[2] or cuts[1])
			setCut(btn, ui.STATE.PRESSED, cuts[3] or cuts[2] or cuts[1])
		end
	end

	local BTN_ON  = { SR.btn, SR.btnHover, SR.btnPressed }
	local BTN_OFF = { SR.btnOff, SR.btnOff, SR.btnOff }

	local enabled = {}

	local function setEnabled(btn, on)
		enabled[btn] = on
		dress(btn, on and BTN_ON or BTN_OFF)
	end

	win:background(function(s, hh)
		if not atlasTried then
			atlasTried = true
			atlasReady = UI.LoadImage(R.slot.skinshop, ATLAS_PATH) ~= false
			UI.LoadImage(R.slot.skinshoptabs, TABS_PATH)

			for _, coin in pairs(Catalog.coins) do
				if coin.slot and UI.LoadImage(coin.slot, coin.icon) == false then
					coin.slot = nil
				end
			end
		end

		hh:renderColor(0, 0, s.w, s.h, BACK)
		hh:renderColor(0, 0, s.w, 1, RULE)
		hh:renderColor(0, s.h - 1, s.w, 1, RULE)
		hh:renderColor(0, 0, 1, s.h, RULE)
		hh:renderColor(s.w - 1, 0, 1, s.h, RULE)
		hh:renderText(L.title, 0, 0, s.w, HEADER_H, ALIGN_CENTER, GOLD, FontLB)
		hh:renderColor(PAD, TAB_Y + TAB_H + 5, s.w - 2 * PAD, 1, RULE)

		hh:renderColor(VIEW_X, BODY_Y, VIEW_W, VIEW_H, STAGE)
		hh:renderColor(VIEW_X, BODY_Y, VIEW_W, 1, RULE)
		hh:renderColor(VIEW_X, BODY_Y + VIEW_H - 1, VIEW_W, 1, RULE)

		hh:renderColor(INFO_X, BODY_Y, INFO_W, BODY_H, SHADE)
		hh:renderColor(INFO_X, BODY_Y + 28, INFO_W, 1, RULE)
		hh:renderColor(INFO_X, FOOT_Y, INFO_W, 1, RULE)

		if note ~= nil then
			hh:renderColor(INFO_X + 8, note.y, INFO_W - 16, note.h, note.look.tint)
			hh:renderColor(INFO_X + 8, note.y, 3, note.h, note.look.bar)
		end
	end)

	-- the canvas stretches 640x480 over the screen; a square image keeps its height and gives up width on a wide screen
	local squash = 1

	local function screenSquash()
		local sw, sh = 0, 0

		if UI.ScreenPixels then
			sw, sh = UI.ScreenPixels()
		end

		return (sw and sh and sw > 0 and sh > 0) and (4 / 3) * sh / sw or 1
	end

	local closeBtn = newButton(h, W - 38, 8, 28, 28)
	closeBtn.click = function() win:show(false) end
	dress(closeBtn, { SR.close, SR.closeHover, SR.closePressed })

	-- ---- tabs ---------------------------------------------------------------

	local tabShop = newButton(h, PAD, TAB_Y, TAB_W, TAB_H, L.tabShop)
	local tabOwned = newButton(h, PAD + TAB_W + TAB_GAP, TAB_Y, TAB_W, TAB_H, L.tabOwned)

	-- ---- left column: search and list ---------------------------------------

	local search = h:addTextInput(win:nextId(), LIST_X, BODY_Y, LIST_W, SEARCH_H, 24)
	search.placeholder = L.search
	search.fontSize = FontM
	search:setBackColor(RGBA(0, 0, 0, 160))

	local boxBtn = newButton(h, LIST_X + LIST_W - BOX_LBL_W - 22, BODY_Y + 5, 16, 16)
	local boxLabel = newLabel(h, LIST_X + LIST_W - BOX_LBL_W, BODY_Y + 2, BOX_LBL_W, LINE_H, fit(L.hideExpired, BOX_LBL_W, FontM), GREY)
	local boxHit = h:addButton(win:nextId(), LIST_X + LIST_W - BOX_LBL_W, BODY_Y, BOX_LBL_W, SEARCH_H)
	boxHit.render = function() end

	local list = h:addScrollPanel(win:nextId(), LIST_X, LIST_Y, LIST_W, LIST_H)
	list:setBackColor(SHADE)
	list:setScrollbar(true, 10)
	list:setScrollbarMargin(2, 2, 2)

	local emptyLabel = newLabel(h, LIST_X, LIST_Y + 12, LIST_W, LINE_H, L.empty, GREY, ALIGN_CENTER)
	local rows = {}
	local named = {} -- [label] = { full, short, width, open }

	-- a long name shows cut with ".." and slides to its end while the cursor is on it
	local function setName(label, full, width, size)
		local n = named[label]

		if n ~= nil and n.full == full and n.width == width then
			return
		end

		named[label] = { full = full, short = fit(full, width, size), width = width, open = false }
		label.slide = false
		label.text = named[label].short
	end

	local function hoverName(label, hovered)
		local n = named[label]

		if n == nil or n.full == n.short or n.open == hovered then
			return
		end

		n.open = hovered
		label.slide = hovered
		label.text = hovered and n.full or n.short
	end

	local function rowAt(i)
		local row = rows[i]

		if row == nil then
			local y = (i - 1) * ROW_STEP + 2
			row = {}
			row.btn = list:addButton(win:nextId(), 2, y, ROW_W, ROW_H)
			row.btn.faceColor = ROW_FACE
			row.name = newLabel(list, 8, y + 3, ROW_W - 16, LINE_H, "", WHITE)
			row.tag = newLabel(list, ROW_W - TAG_W - 8, y + 3, TAG_W, LINE_H, "", GREEN, ALIGN_RIGHT)
			row.tag.fontSize = SMALL_FONT
			-- a button for its face colour; it lies over the row, so it gets the row's click
			row.badge = list:addButton(win:nextId(), ROW_W - 8, y + 4, 0, BADGE_H)
			row.detail = newLabel(list, 8, y + 24, ROW_W - 16, LINE_H, "", GREY)
			row.detail.fontSize = SMALL_FONT
			row.price = newLabel(list, ROW_W - ICON - 14 - PRICE_W, y + 24, PRICE_W, LINE_H, "", GOLD, ALIGN_RIGHT)
			row.coin = list:addImage(win:nextId(), ROW_W - ICON - 8, y + 26, ICON * squash, ICON)
			-- a child control, not panel.render: the callback drew nothing in game; 2 units so it never falls between pixels
			row.sep = list:addButton(win:nextId(), 8, y + ROW_H + 2, ROW_W - 16, 2)
			row.sep.faceColor = SEP
			rows[i] = row
		end

		return row
	end

	-- ---- middle column: preview ---------------------------------------------

	local view = nil

	if h.addModelView then
		view = h:addModelView(win:nextId(), VIEW_X + 2, BODY_Y + 2, VIEW_W - 4, VIEW_H - 4)
		view.drag = true
		view.spin = SPIN_DEG
	end

	newLabel(h, VIEW_X, BODY_Y + VIEW_H / 2 - LINE_H / 2, VIEW_W, LINE_H, view and "" or fit(L.noPreview, VIEW_W - 8, FontM), GREY, ALIGN_CENTER)

	local turnLeft = newButton(h, VIEW_X + 4, BODY_Y + BODY_H - ARROW_S, ARROW_S, ARROW_S)
	local turnRight = newButton(h, VIEW_X + VIEW_W - ARROW_S - 4, BODY_Y + BODY_H - ARROW_S, ARROW_S, ARROW_S)
	dress(turnLeft, { SR.left, SR.leftHover, SR.leftPressed })
	dress(turnRight, { SR.right, SR.rightHover, SR.rightPressed })
	newLabel(h, VIEW_X + ARROW_S + 8, BODY_Y + BODY_H - ARROW_S, VIEW_W - 2 * ARROW_S - 16, ARROW_S, fit(L.dragHint, VIEW_W - 2 * ARROW_S - 16, FontM), GREY, ALIGN_CENTER)

	-- ---- right column: info -------------------------------------------------

	newLabel(h, INFO_X, BODY_Y + 4, INFO_W, LINE_H, L.info, GOLD, ALIGN_CENTER)
	-- hit area only: a label reports no hover
	local infoHit = h:addButton(win:nextId(), INFO_X + 8, BODY_Y + 36, INFO_W - 16, 26)
	infoHit.render = function() end
	local infoName = newLabel(h, INFO_X + 8, BODY_Y + 36, INFO_W - 16, 26, "", GOLD)
	infoName.bold = true
	infoName.fontSize = FontL
	local infoStatus = newLabel(h, INFO_X + 8, BODY_Y + 64, INFO_W - 16, LINE_H, "", BLUE)
	local infoBadge = newButton(h, INFO_X + INFO_W - 8, BODY_Y + 65, 0, BADGE_H)

	local opts = {}

	for i = 1, MAX_OPTS do
		local y = OPT_Y + (i - 1) * OPT_STEP
		local o = {}
		o.btn = h:addButton(win:nextId(), INFO_X + 6, y, INFO_W - 12, OPT_H)
		o.btn.faceColor = ROW_FACE
		o.span = newLabel(h, INFO_X + 12, y + 4, SPAN_W, LINE_H, "", WHITE)
		o.price = newLabel(h, INFO_X + 12 + SPAN_W, y + 4, OPT_PRICE_W, LINE_H, "", GOLD, ALIGN_RIGHT)
		o.coin = h:addImage(win:nextId(), INFO_X + INFO_W - ICON - 12, y + 6, ICON, ICON)
		o.index = i
		opts[i] = o
	end

	local desc = {}

	for i = 1, MAX_DESC do
		desc[i] = newLabel(h, INFO_X + 8, 0, INFO_W - 16, DESC_LINE, "", GREY)
	end

	-- what the skin's type allows in play, inside the note box at the foot of the column
	local noteLines = {}

	for i = 1, NOTE_MAX do
		noteLines[i] = newLabel(h, INFO_X + 19, 0, INFO_W - 35, NOTE_LINE, "", WHITE)
	end

	local balanceLabel = newLabel(h, INFO_X + 6, FOOT_Y + 8, INFO_W - 12, LINE_H, "", WHITE, ALIGN_CENTER)
	local statusLabel = newLabel(h, INFO_X + 6, FOOT_Y + 34, INFO_W - 12, LINE_H, "", RED, ALIGN_CENTER)
	local mainBtn = newButton(h, INFO_X + 8, FOOT_Y + 62, INFO_W - 16, BTN_H, L.buy)
	local equipBtn = newButton(h, INFO_X + 6, FOOT_Y + 62, INFO_W / 2 - 9, BTN_H, L.equip)
	local extendBtn = newButton(h, INFO_X + INFO_W / 2 + 3, FOOT_Y + 62, INFO_W / 2 - 9, BTN_H, L.extend)

	-- ---- confirmation overlay, added last so it sits over everything ---------

	local overlay = h:addScrollPanel(win:nextId(), 0, 0, W, H)
	overlay:setBackColor(RGBA(0, 0, 0, 150))
	overlay.visible = false

	local BOX_W, BOX_H = 440, 150
	local box = overlay:addScrollPanel(win:nextId(), (W - BOX_W) / 2, (H - BOX_H) / 2, BOX_W, BOX_H)
	box:setBackColor(RGBA(18, 14, 8, 245))
	newButton(box, 0, 0, BOX_W, 1).faceColor = RULE
	newButton(box, 0, BOX_H - 1, BOX_W, 1).faceColor = RULE

	local confirmLines = { newLabel(box, 10, 20, BOX_W - 20, LINE_H, "", WHITE, ALIGN_CENTER), newLabel(box, 10, 46, BOX_W - 20, LINE_H, "", WHITE, ALIGN_CENTER) }
	local yesBtn = newButton(box, BOX_W / 2 - 136, BOX_H - 52, 130, BTN_H, L.yes)
	local noBtn = newButton(box, BOX_W / 2 + 6, BOX_H - 52, 130, BTN_H, L.no)
	dress(yesBtn, BTN_ON)
	dress(noBtn, BTN_ON)
	local confirmAction = nil

	local function ask(text, action)
		local lines = wrap(text, BOX_W - 20, FontM)
		confirmLines[1].text = lines[1] or ""
		confirmLines[2].text = lines[2] or ""
		confirmAction = action
		overlay.visible = true
	end

	yesBtn.click = function()
		overlay.visible = false

		if confirmAction then
			confirmAction()
		end
	end

	noBtn.click = function() overlay.visible = false end

	-- ---- refresh ------------------------------------------------------------

	local function status(text, color)
		statusLabel.text = text or ""
		statusLabel:setColor(color or RED)
	end

	local function setCoinImage(img, coinId)
		local coin = coinOf(coinId)
		img.visible = coin.slot ~= nil

		if coin.slot then
			img:setImage(coin.slot, 0, 0, 32, 32)
		end
	end

	-- Monster or Player, right edge at right; returns the width taken, 0 for a skin the catalogue does not know
	local function setBadge(badge, skin, right)
		local text = (skin and skin.player ~= nil) and (skin.player and L.badgePlayer or L.badgeMonster) or ""
		badge.visible = text ~= ""

		if text == "" then
			return 0
		end

		local w = UI.GetTextWidth(text, SMALL_FONT) + 12
		badge.width = w
		badge.x = right - w
		badge.faceColor = skin.player and BADGE_PLAYER or BADGE_MONSTER
		badge:setText(text, WHITE, SMALL_FONT)
		return w
	end

	local function currentSkin()
		local id = selected[tab]
		return id and (Catalog.byId[id] or { id = id, monster = -1, name = L.unknownSkin:format(id), desc = "", zoom = 1, options = {} })
	end

	local function visibleSkins()
		local out = {}
		local needle = (search.text or ""):lower()

		local function match(skin)
			return needle == "" or skin.search == nil or skin.search:find(needle, 1, true) ~= nil
		end

		if tab == "shop" then
			for _, skin in ipairs(Catalog.skins) do
				if match(skin) then
					out[#out + 1] = skin
				end
			end

			return out
		end

		for id, entry in pairs(State.owned) do
			local skin = Catalog.byId[id] or { id = id, monster = -1, name = L.unknownSkin:format(id), desc = "", zoom = 1, options = {} }
			local left = secondsLeft(entry)

			if match(skin) and not (hideExpired and left == 0) then
				out[#out + 1] = skin
			end
		end

		-- active first, then the longest remaining, expired last
		table.sort(out, function(a, b)
			if (a.id == State.active) ~= (b.id == State.active) then
				return a.id == State.active
			end

			local la, lb = secondsLeft(State.owned[a.id]), secondsLeft(State.owned[b.id])
			la, lb = la == nil and math.huge or la, lb == nil and math.huge or lb

			if la ~= lb then
				return la > lb
			end

			return a.name < b.name
		end)

		return out
	end

	local shown = {}
	local refreshInfo

	local function fillRow(row, skin)
		local entry = ownedEntry(skin.id)
		row.btn.faceColor = (skin.id == selected[tab]) and ROW_SELECTED or ROW_FACE

		if skin.id == State.active then
			row.tag.text = L.active
			row.tag:setColor(GREEN)
		elseif entry and tab == "shop" then
			local expired = secondsLeft(entry) == 0
			row.tag.text = expired and L.expired or L.owned
			row.tag:setColor(expired and RED or BLUE)
		else
			row.tag.text = ""
		end

		-- first line from the right: the badge, the status tag, then the name in what is left
		local badgeW = setBadge(row.badge, skin, ROW_W - 8)
		local badgeSpace = badgeW > 0 and badgeW + 6 or 0
		row.tag.x = ROW_W - 8 - badgeSpace - TAG_W

		local nameW = ROW_W - 16 - badgeSpace - (row.tag.text == "" and 0 or UI.GetTextWidth(row.tag.text, SMALL_FONT) + 8)
		row.name.width = nameW
		setName(row.name, skin.name, nameW, FontM)

		-- the shop's prices stay full size, a status in My skins goes small like the tags
		local priceFont = tab == "shop" and FontM or SMALL_FONT
		row.price.fontSize = priceFont

		-- the second line: the admin's summary on the left, the price (shop) or the time left (owned) on the right
		if tab == "shop" then
			local opt = skin.options[1]
			row.price.text = opt and fit(priceText(opt), PRICE_W, priceFont) or ""
			row.price:setColor(GOLD)

			if opt then
				setCoinImage(row.coin, opt.coin)
			else
				row.coin.visible = false
			end
		else
			local left = secondsLeft(entry)
			row.price.text = fit(left == nil and L.permanent or (left == 0 and L.expired or L.left:format(spanText(left))), PRICE_W, priceFont)
			row.price:setColor(left == 0 and RED or BLUE)
			row.coin.visible = false
		end

		row.coin.width = ICON * squash
		row.coin.x = ROW_W - 8 - ICON * squash

		local right = ROW_W - 8 - (row.coin.visible and ICON * squash + 6 or 0)
		row.price.x = right - PRICE_W
		row.detail.text = fit(skin.summary, right - UI.GetTextWidth(row.price.text, priceFont) - 18, SMALL_FONT)
	end

	local function refreshList()
		shown = visibleSkins()

		local kept = false

		for _, skin in ipairs(shown) do
			kept = kept or skin.id == selected[tab]
		end

		if not kept then
			selected[tab] = shown[1] and shown[1].id or nil
			option = 1
		end

		for i, skin in ipairs(shown) do
			local row = rowAt(i)

			for _, ctl in pairs(row) do
				ctl.visible = true
			end

			fillRow(row, skin)
			row.btn.click = function()
				selected[tab] = skin.id
				option = 1
				status("")
				refreshList()
			end
			row.badge.click = row.btn.click
		end

		for i = #shown + 1, #rows do
			for _, ctl in pairs(rows[i]) do
				ctl.visible = false
			end
		end

		if #shown > 0 then
			rows[#shown].sep.visible = false
		end

		emptyLabel.visible = #shown == 0
		list:setContentHeight(#shown * ROW_STEP + 4)
		refreshInfo()
	end

	refreshInfo = function()
		local skin = currentSkin()
		local entry = skin and ownedEntry(skin.id)
		local left = entry and secondsLeft(entry)
		local owned = tab == "owned"

		-- bold is drawn wider than GetTextWidth measures
		setName(infoName, skin and skin.name or "", (INFO_W - 16) * 0.9, FontL)

		if view then
			view.monster = skin and skin.monster or -1
			view.zoom = (skin and skin.zoom or 1) * VIEW_ZOOM
		end

		if skin == nil then
			infoStatus.text = ""
		elseif entry == nil then
			infoStatus.text = ""
		elseif left == nil then
			infoStatus.text = skin.id == State.active and L.statusJoin:format(L.active, L.permanent) or L.permanent
		elseif left == 0 then
			infoStatus.text = L.expired
		else
			infoStatus.text = skin.id == State.active and L.statusJoin:format(L.active, L.left:format(spanText(left))) or L.left:format(spanText(left))
		end

		infoStatus:setColor(left == 0 and RED or (skin and skin.id == State.active and GREEN or BLUE))
		local badgeW = setBadge(infoBadge, skin, INFO_X + INFO_W - 8)
		infoStatus.text = fit(infoStatus.text, INFO_W - 16 - (badgeW > 0 and badgeW + 8 or 0), FontM)

		-- the note sits on the footer, so it stays put whatever the number of options; the description gets the space above it
		local noteText = badgeW > 0 and (skin.player and L.typePlayer or L.typeMonster) or ""
		local noteWrapped = noteText ~= "" and wrap(noteText, INFO_W - 35, FontM) or {}
		local nNote = math.min(#noteWrapped, NOTE_MAX)
		local descEnd = FOOT_Y - 2

		if nNote > 0 then
			local boxH = nNote * NOTE_LINE + 12
			note = { y = FOOT_Y - 10 - boxH, h = boxH, look = skin.player and NOTE_PLAYER or NOTE_MONSTER }
			descEnd = note.y - 8
		else
			note = nil
		end

		for i, l in ipairs(noteLines) do
			l.y = note and note.y + 6 + (i - 1) * NOTE_LINE or 0
			l.text = noteWrapped[i] or ""
		end

		-- a skin owned for good has nothing left to buy
		local buyable = skin ~= nil and left ~= nil or (skin ~= nil and entry == nil)
		local nOpts = buyable and #skin.options or 0

		if option > nOpts then
			option = 1
		end

		for i, o in ipairs(opts) do
			local opt = skin and skin.options[i]
			local on = i <= nOpts

			o.btn.visible, o.span.visible, o.price.visible = on, on, on
			o.coin.visible = false

			if on then
				o.span.text = fit(spanText(opt.seconds), SPAN_W, FontM)
				o.price.text = fit(priceText(opt), OPT_PRICE_W, FontM)
				o.btn.faceColor = (i == option) and ROW_SELECTED or ROW_FACE
				setCoinImage(o.coin, opt.coin)
				o.btn.click = function()
					option = i
					status("")
					refreshInfo()
				end
			end
		end

		local lines = skin and wrap(skin.desc, INFO_W - 16, FontM) or {}
		local y = OPT_Y + nOpts * OPT_STEP + 6

		for i, l in ipairs(desc) do
			local fits = y + i * DESC_LINE <= descEnd
			l.y = y + (i - 1) * DESC_LINE
			l.text = fits and (lines[i] or "") or ""
		end

		local opt = skin and skin.options[option]

		if opt and buyable then
			local have = State.balance[opt.coin]
			balanceLabel.text = fit(L.balance:format(coinOf(opt.coin).name, have and grouped(have) or "-"), INFO_W - 12, FontM)
		else
			balanceLabel.text = ""
		end

		mainBtn.visible = not owned
		equipBtn.visible = owned
		extendBtn.visible = owned

		if owned then
			local isActive = skin ~= nil and skin.id == State.active
			equipBtn:setText(isActive and L.unequip or L.equip, WHITE, FontM)
			setEnabled(equipBtn, skin ~= nil and pending == 0 and (isActive or (entry ~= nil and left ~= 0)))
			setEnabled(extendBtn, opt ~= nil and buyable and pending == 0)
		else
			mainBtn:setText(entry and left ~= nil and L.extend or (entry and L.owned or L.buy), WHITE, FontM)
			setEnabled(mainBtn, opt ~= nil and buyable and pending == 0)
		end
	end

	local function setTab(name)
		tab = name
		local shop = name == "shop"
		dress(tabShop, { shop and SR.tabOn or SR.tab })
		dress(tabOwned, { shop and SR.tab or SR.tabOn })
		tabShop:setText(L.tabShop, shop and WHITE or GREY, FontM)
		tabOwned:setText(L.tabOwned, shop and GREY or WHITE, FontM)

		search.width = shop and LIST_W or (LIST_W - BOX_LBL_W - 24)
		boxBtn.visible, boxLabel.visible, boxHit.visible = not shop, not shop, not shop

		status("")
		refreshList()
	end

	local function toggleExpired()
		hideExpired = not hideExpired
		dress(boxBtn, hideExpired and { SR.boxOn, SR.boxOnHover, SR.boxOnPressed } or { SR.boxOff, SR.boxOffHover, SR.boxOffPressed })
		refreshList()
	end

	tabShop.click = function() setTab("shop") end
	tabOwned.click = function() setTab("owned") end
	boxBtn.click = toggleExpired
	boxHit.click = toggleExpired
	dress(boxBtn, { SR.boxOff, SR.boxOffHover, SR.boxOffPressed })

	-- ---- actions ------------------------------------------------------------

	local function send(action)
		pending = UI.GetTickCount()
		status("")
		refreshInfo()
		return net.send(S.id, action)
	end

	local function buy()
		local skin = currentSkin()
		local opt = skin and skin.options[option]

		if opt == nil then
			return
		end

		local cost = grouped(opt.price) .. " " .. coinOf(opt.coin).name
		local entry = ownedEntry(skin.id)
		local text = entry and L.confirmExtend:format(skin.name, spanText(opt.seconds), cost)
			or L.confirmBuy:format(L.nameSpan:format(skin.name, spanText(opt.seconds)), cost)

		ask(text, function()
			-- price and currency travel along so the server refuses a sale the player did not see
			send(S.BUY):word(skin.id):byte(option - 1):dword(opt.price):byte(opt.coin):send()
		end)
	end

	mainBtn.click = function()
		if enabled[mainBtn] then
			buy()
		end
	end

	extendBtn.click = function()
		if enabled[extendBtn] then
			buy()
		end
	end

	equipBtn.click = function()
		local skin = currentSkin()

		if not enabled[equipBtn] or skin == nil then
			return
		end

		if skin.id == State.active then
			send(S.UNEQUIP):send()
		else
			send(S.EQUIP):word(skin.id):send()
		end
	end

	local RESULT_TEXT = {
		[S.RESULT.BAD_SKIN] = L.badSkin,
		[S.RESULT.OWNED] = L.ownedForever,
		[S.RESULT.NOT_OWNED] = L.notOwned,
		[S.RESULT.EXPIRED] = L.isExpired,
		[S.RESULT.PRICE_CHANGED] = L.priceChanged,
		[S.RESULT.BLOCKED] = L.blocked,
	}

	local function answer(okText)
		return function(result)
			pending = 0

			if result == S.RESULT.OK then
				status(okText, GREEN)
			elseif result == S.RESULT.NO_FUNDS then
				local skin = currentSkin()
				local opt = skin and skin.options[option]
				status(L.noFunds:format(opt and coinOf(opt.coin).name or "?"))
			else
				status(RESULT_TEXT[result] or L.failed:format(result))
			end

			refreshInfo()
		end
	end

	net.on(S.id, S.BUY, answer(L.bought))
	net.on(S.id, S.EQUIP, answer(L.equipped))
	net.on(S.id, S.UNEQUIP, answer(L.unequipped))

	-- the server only names the skin; a STATE follows with it taken off
	net.on(S.id, S.EXPIRY, function(result, reader)
		local id = reader:word()
		local skin = Catalog.byId[id]
		local text = L.expiredNotice:format(skin and skin.name or L.unknownSkin:format(id))

		notice(text)

		if win:isVisible() then
			status(text, RED)
		end
	end)

	net.on(S.id, S.STATE, function(result, reader)
		State.balance = {}

		for _ = 1, reader:byte() do
			local coin = reader:byte()
			State.balance[coin] = reader:dword()
		end

		State.active = reader:word()
		State.owned = {}

		local now = os.time()

		for _ = 1, reader:byte() do
			local id = reader:word()
			local permanent = reader:byte() == 1
			local left = reader:dword()
			State.owned[id] = { permanent = permanent, expireAt = now + left }
		end

		refreshList()
	end)

	-- ---- per frame ----------------------------------------------------------

	local lastSearch = ""
	local lastTick = UI.GetTickCount()
	local lastSecond = 0
	local wasVisible = false

	local function placeSquares()
		closeBtn.width = 28 * squash
		closeBtn.x = W - 10 - 28 * squash

		for _, o in ipairs(opts) do
			o.coin.width = ICON * squash
			o.coin.x = INFO_X + INFO_W - 12 - ICON * squash
		end
	end

	local function onUpdate()
		if Catalog.key and keyPressed(Catalog.key) then
			win:show(not win:isVisible())
		end

		if not skinned and atlasReady then
			skinned = true

			for btn, cuts in pairs(skinnable) do
				dress(btn, cuts)
			end
		end

		local visible = win:isVisible()

		if visible and not wasVisible then
			overlay.visible = false
			status("")
			refreshList()
		end

		wasVisible = visible

		if not visible then
			return
		end

		-- a resolution change reshapes the canvas
		local newSquash = screenSquash()

		if newSquash ~= squash then
			squash = newSquash
			placeSquares()
			refreshList()
		end

		local now = UI.GetTickCount()
		local dt = (now - lastTick) / 1000
		lastTick = now

		if (search.text or "") ~= lastSearch then
			lastSearch = search.text or ""
			refreshList()
		end

		-- a lost answer must not lock the buttons for good
		if pending ~= 0 and now - pending > 5000 then
			pending = 0
			refreshInfo()
		end

		if now - lastSecond >= 1000 then
			lastSecond = now

			for i, skin in ipairs(shown) do
				fillRow(rows[i], skin)
			end

			refreshInfo()
		end

		for i = 1, #shown do
			hoverName(rows[i].name, rows[i].btn.hover)
		end

		hoverName(infoName, infoHit.hover)

		if view then
			local turn = 0

			-- a release outside the window never reaches the button, so its PRESSED state can outlive the click
			local held = Input.KeyDown(VK.LBUTTON)

			if held and turnLeft.state == ui.STATE.PRESSED then
				turn = -TURN_DEG
			elseif held and turnRight.state == ui.STATE.PRESSED then
				turn = TURN_DEG
			end

			if turn ~= 0 then
				view.angle = view.angle + turn * dt
			end

			if turn ~= 0 or view.dragging then
				lastManual = now
			end

			view.spin = (now - lastManual > SPIN_IDLE) and SPIN_DEG or 0
		end
	end

	local reported = false

	Event.on("update", function()
		local ok, err = pcall(onUpdate)

		if not ok and not reported then
			reported = true
			report(err)
		end
	end)

	squash = screenSquash()
	placeSquares()
	setTab("shop")
end

local ok, err = pcall(build)

if not ok then
	report(err)
end
