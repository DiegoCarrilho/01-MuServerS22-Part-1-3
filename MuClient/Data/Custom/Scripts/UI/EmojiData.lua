--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ============================================================================
-- EmojiData.lua - the emoji of the chat picker (Windows\Emoji.lua).
--
--   set         the picture set in the atlas files (Noto Emoji 3D)
--   cols        pictures per atlas row
--   atlas       the same pictures at three sizes; the picker draws from the
--               smallest one at least as big as the icon on screen
--   categories  the picker's tabs after Recent, in this order; their names
--               are CustomText.xml, section Emoji, IDs 10-12
--   list        id       the emoji's name in the scripts
--               code     what the picker puts into the message
--               aliases  other codes the chat shows as the same picture
--               cat      the tab the emoji is listed under
--               cell     its place in the atlas, counted row by row from 0
-- ============================================================================

return {
	set = "noto3d",
	cols = 8,
	atlas = {
		{ size = 32, path = "Custom\\Interface\\Emoji\\Emoji32.tga", w = 256, h = 256 },
		{ size = 48, path = "Custom\\Interface\\Emoji\\Emoji48.tga", w = 512, h = 512 },
		{ size = 64, path = "Custom\\Interface\\Emoji\\Emoji64.tga", w = 512, h = 512 },
	},
	categories = {
		{ id = "faces" },
		{ id = "hands" },
		{ id = "game" },
	},
	list = {
		{ id = "smile", code = ":smile:", aliases = { ":)", ":-)" }, cat = "faces", cell = 0 },
		{ id = "happy", code = ":happy:", aliases = { ":D", ":-D" }, cat = "faces", cell = 1 },
		{ id = "lol", code = ":lol:", aliases = {}, cat = "faces", cell = 2 },
		{ id = "rofl", code = ":rofl:", aliases = {}, cat = "faces", cell = 3 },
		{ id = "wink", code = ":wink:", aliases = { ";)", ";-)" }, cat = "faces", cell = 4 },
		{ id = "love", code = ":love:", aliases = {}, cat = "faces", cell = 5 },
		{ id = "kiss", code = ":kiss:", aliases = { ":*" }, cat = "faces", cell = 6 },
		{ id = "yum", code = ":yum:", aliases = { ":P", ":p", ":-P" }, cat = "faces", cell = 7 },
		{ id = "crazy", code = ":crazy:", aliases = {}, cat = "faces", cell = 8 },
		{ id = "cool", code = ":cool:", aliases = {}, cat = "faces", cell = 9 },
		{ id = "hmm", code = ":hmm:", aliases = {}, cat = "faces", cell = 10 },
		{ id = "meh", code = ":meh:", aliases = { ":|" }, cat = "faces", cell = 11 },
		{ id = "roll", code = ":roll:", aliases = {}, cat = "faces", cell = 12 },
		{ id = "smirk", code = ":smirk:", aliases = {}, cat = "faces", cell = 13 },
		{ id = "oops", code = ":oops:", aliases = {}, cat = "faces", cell = 14 },
		{ id = "sad", code = ":sad:", aliases = { ":(", ":-(" }, cat = "faces", cell = 15 },
		{ id = "cry", code = ":cry:", aliases = { ":'(" }, cat = "faces", cell = 16 },
		{ id = "sob", code = ":sob:", aliases = {}, cat = "faces", cell = 17 },
		{ id = "angry", code = ":angry:", aliases = {}, cat = "faces", cell = 18 },
		{ id = "rage", code = ":rage:", aliases = {}, cat = "faces", cell = 19 },
		{ id = "wow", code = ":wow:", aliases = { ":O", ":o" }, cat = "faces", cell = 20 },
		{ id = "omg", code = ":omg:", aliases = {}, cat = "faces", cell = 21 },
		{ id = "zzz", code = ":zzz:", aliases = {}, cat = "faces", cell = 22 },
		{ id = "sick", code = ":sick:", aliases = {}, cat = "faces", cell = 23 },
		{ id = "pls", code = ":pls:", aliases = {}, cat = "faces", cell = 24 },
		{ id = "party", code = ":party:", aliases = {}, cat = "faces", cell = 25 },
		{ id = "angel", code = ":angel:", aliases = {}, cat = "faces", cell = 26 },
		{ id = "devil", code = ":devil:", aliases = {}, cat = "faces", cell = 27 },
		{ id = "clown", code = ":clown:", aliases = {}, cat = "faces", cell = 28 },
		{ id = "rich", code = ":rich:", aliases = {}, cat = "faces", cell = 29 },
		{ id = "skull", code = ":skull:", aliases = {}, cat = "faces", cell = 30 },
		{ id = "poop", code = ":poop:", aliases = {}, cat = "faces", cell = 31 },
		{ id = "like", code = ":like:", aliases = {}, cat = "hands", cell = 32 },
		{ id = "dislike", code = ":dislike:", aliases = {}, cat = "hands", cell = 33 },
		{ id = "clap", code = ":clap:", aliases = {}, cat = "hands", cell = 34 },
		{ id = "thx", code = ":thx:", aliases = {}, cat = "hands", cell = 35 },
		{ id = "strong", code = ":strong:", aliases = {}, cat = "hands", cell = 36 },
		{ id = "hi", code = ":hi:", aliases = {}, cat = "hands", cell = 37 },
		{ id = "ok", code = ":ok:", aliases = {}, cat = "hands", cell = 38 },
		{ id = "deal", code = ":deal:", aliases = {}, cat = "hands", cell = 39 },
		{ id = "heart", code = ":heart:", aliases = { "<3" }, cat = "game", cell = 40 },
		{ id = "broken", code = ":broken:", aliases = { "</3" }, cat = "game", cell = 41 },
		{ id = "fire", code = ":fire:", aliases = {}, cat = "game", cell = 42 },
		{ id = "100", code = ":100:", aliases = {}, cat = "game", cell = 43 },
		{ id = "star", code = ":star:", aliases = {}, cat = "game", cell = 44 },
		{ id = "crown", code = ":crown:", aliases = {}, cat = "game", cell = 45 },
		{ id = "pvp", code = ":pvp:", aliases = {}, cat = "game", cell = 46 },
		{ id = "shield", code = ":shield:", aliases = {}, cat = "game", cell = 47 },
		{ id = "gem", code = ":gem:", aliases = {}, cat = "game", cell = 48 },
		{ id = "zen", code = ":zen:", aliases = {}, cat = "game", cell = 49 },
		{ id = "gift", code = ":gift:", aliases = {}, cat = "game", cell = 50 },
		{ id = "gg", code = ":gg:", aliases = {}, cat = "game", cell = 51 },
		{ id = "tada", code = ":tada:", aliases = {}, cat = "game", cell = 52 },
		{ id = "beer", code = ":beer:", aliases = {}, cat = "game", cell = 53 },
		{ id = "eyes", code = ":eyes:", aliases = {}, cat = "game", cell = 54 },
		{ id = "dragon", code = ":dragon:", aliases = {}, cat = "game", cell = 55 },
	},
}
