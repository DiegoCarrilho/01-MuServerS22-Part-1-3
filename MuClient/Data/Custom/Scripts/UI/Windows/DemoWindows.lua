--═══════════════════════════════════════════════════════════════
--== INTERNATIONAL GAMING CENTER NETWORK
--== www.igcn.mu
--== (C) 2010-2026 IGC-Network (R)
--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--== File is a part of IGCN Group MuOnline Server files.
--═══════════════════════════════════════════════════════════════

-- ==========================================================================
-- DemoWindows.lua - loads the example windows.
--
-- They live in Windows\Demo\, which the automatic scan does not reach, so this
-- file is what pulls them in. Set R.LOAD_DEMO to 0 in Registry.lua to run
-- without them; deleting this file does the same thing.
--
-- Order does not matter here: none of them reads another at load time.
-- ==========================================================================

local R = require("Registry")

if R.LOAD_DEMO ~= 1 then
	return
end

require("UI.Windows.Demo.CoinExchange")
require("UI.Windows.Demo.CoinExchangeHud")
require("UI.Windows.Demo.Demo")
require("UI.Windows.Demo.FxShowcase")
require("UI.Windows.Demo.ItemModels")
require("UI.Windows.Demo.UIPlacement")
