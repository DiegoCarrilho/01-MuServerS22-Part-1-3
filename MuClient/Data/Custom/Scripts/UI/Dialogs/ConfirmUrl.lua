--==========================================================================
-- ConfirmUrl.lua - the box shown before a link takes the player out of the game.
-- Opened on demand: by a button carrying a url, or by calling ui.ConfirmUrl.
--
--   ui.ConfirmUrl(url, opts)
--     title, prompt, yes, no   wording; defaults come from the UrlConfirm section
--                             of CustomText.xml, English built in as a fallback
--     parent                   centre on that window instead of on the screen
--     dim                      how dark the rest of the screen goes, 0 to 100
--     dimClickThrough          drops modality and lets clicks reach what is behind
--
-- One window, reused; modal unless dimClickThrough is set. UI.OpenUrl does the
-- opening and refuses anything that is not http or https.
--==========================================================================

local M = require("UI")

local URL_WIN_ID = 9001   -- out of the way of the ids a server owner hands out
local urlWin, urlTitle, urlMsg, urlLink, urlYes, urlNo, urlTarget

local CF_EDGE  = RGBA(163, 133, 53, 255)   -- gold trim, as on the game frames
local CF_INNER = RGBA(44, 33, 18, 255)     -- dark line just inside it
local CF_BODY  = RGBA(26, 20, 16, 250)     -- dark brown, not black
local CF_HEAD  = RGBA(108, 24, 22, 255)    -- title bar, middle band
local CF_HEAD2 = RGBA(150, 42, 38, 255)    -- its lit top
local CF_HEAD3 = RGBA(74, 16, 16, 255)     -- and shaded bottom
local CF_RULE  = RGBA(92, 74, 34, 255)
local CF_BTN   = RGBA(84, 26, 24, 255)     -- button face, in the frame's red
local CF_TEXT = RGBA(226, 220, 205, 255)
local CF_LINK = RGBA(226, 182, 40, 255)

function M.ConfirmUrl(url, opts)
	opts = opts or {}

	if type(url) ~= "string" or url == "" then
		return
	end

	urlTarget = url

	local w, h = 360, 148
	local head = 26

	if not urlWin then
		-- draggable by its title bar, like any other window
		urlWin = M.Window{ id = URL_WIN_ID, anchor = "center", w = w, height = h,
							   priority = 1000, dim = opts.dim or 45,
							   dimClickThrough = opts.dimClickThrough,
							   drag = { 0, 0, w, head } }

		if not urlWin then
			return
		end

		urlWin:background(function(s, hh)
			hh:renderColor(0, 0, s.w, s.h, CF_BODY)

			-- title bar in three bands, so it reads as lit from above
			hh:renderColor(0, 0, s.w, head, CF_HEAD)
			hh:renderColor(0, 1, s.w, 3, CF_HEAD2)
			hh:renderColor(0, head - 4, s.w, 3, CF_HEAD3)
			hh:renderColor(0, head, s.w, 1, CF_EDGE)

			hh:renderColor(14, s.h - 44, s.w - 28, 1, CF_RULE)

			-- gold outline with a dark line inside it, like the game frames
			hh:renderColor(0, 0, s.w, 1, CF_EDGE)
			hh:renderColor(0, s.h - 1, s.w, 1, CF_EDGE)
			hh:renderColor(0, 0, 1, s.h, CF_EDGE)
			hh:renderColor(s.w - 1, 0, 1, s.h, CF_EDGE)
			hh:renderColor(1, head + 1, 1, s.h - head - 2, CF_INNER)
			hh:renderColor(s.w - 2, head + 1, 1, s.h - head - 2, CF_INNER)
			hh:renderColor(1, s.h - 2, s.w - 2, 1, CF_INNER)
		end)

		local col = urlWin:Column{ top = 4, padding = 14, spacing = 8, align = "left" }
		urlTitle = col:Label("", { w = w - 28, h = 18, align = ALIGN_CENTER,
							  color = CF_LINK, fontSize = 13, bold = true, slide = false })
		urlMsg = col:Label("", { w = w - 28, h = 18, align = ALIGN_CENTER,
							  color = CF_TEXT, fontSize = 12, slide = false })
		urlLink = col:Label("", { w = w - 28, h = 18, align = ALIGN_CENTER,
							  color = CF_LINK, fontSize = 12 })

		-- centred by hand: a horizontal group lays out from its left padding
		local bw, gap = 118, 24
		local row = urlWin:Row{ top = h - 34, padding = (w - bw * 2 - gap) / 2, spacing = gap }

		urlYes = row:Button("", { w = bw, h = 24, fontSize = 12, faceColor = CF_BTN, onClick = function()
			urlWin:setModal(false)
			urlWin:show(false)
			UI.OpenUrl(urlTarget)
		end })

		urlNo = row:Button("", { w = bw, h = 24, fontSize = 12, faceColor = CF_BTN, onClick = function()
			urlWin:setModal(false)
			urlWin:show(false)
		end })
	end

	urlTitle.text = opts.title or M.LangText("UrlConfirm", 0, "Leaving the game")
	urlMsg.text = opts.prompt or M.LangText("UrlConfirm", 1, "This link opens in your web browser:")
	urlLink.text = url
	urlYes:setText(opts.yes or M.LangText("UrlConfirm", 2, "Continue"), CF_TEXT, 12)
	urlNo:setText(opts.no or M.LangText("UrlConfirm", 3, "Cancel"), CF_TEXT, 12)

	if opts.dim then urlWin:setDim(opts.dim) end
	urlWin:setDimClickThrough(opts.dimClickThrough == true)
	urlWin:centerOn(opts.parent)
	urlWin:show(true)

	-- Modal and click-through are the same question asked twice: a modal blocks
	-- everything before the dim is ever consulted.
	urlWin:setModal(opts.dimClickThrough ~= true)
end

return M.ConfirmUrl
