-- Unit tests for the pure parts of Map Tweaks.
--   luajit tests/run.lua
--   lua5.1 tests/run.lua
-- Entrances.lua is run against a stand-in map. The other files that build
-- providers and pins are not loaded.

local root = (arg and arg[0] or "tests/run.lua"):match("^(.*)[/\\]tests[/\\]") or "."

local ns = {}

CreateFrame = function()
	return {
		RegisterEvent = function() end,
		UnregisterEvent = function() end,
		SetScript = function() end,
	}
end
MapTweaksDB = nil

local function load(file)
	local chunk, err = loadfile(root .. "/" .. file)
	assert(chunk, err)
	chunk("MapTweaks", ns)
end

load("Database.lua")
load("Profile.lua")
load("Transports.lua")

local passed, failed = 0, 0

local function eq(actual, expected, label)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label or "value", tostring(expected), tostring(actual)), 2)
	end
end

local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
	else
		failed = failed + 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

test("LoadDB fills every feature on", function()
	local db = ns.LoadDB(nil)
	eq(db.docks, true, "docks")
	eq(db.exploration, true, "exploration")
	eq(db.zoneLevels, true, "zoneLevels")
	eq(db.entrances, true, "entrances")
end)

test("LoadDB keeps an explicit off", function()
	local db = ns.LoadDB({ docks = false })
	eq(db.docks, false, "docks")
	eq(db.exploration, true, "exploration")
end)

test("LoadDB replaces a non-boolean value", function()
	local db = ns.LoadDB({ entrances = 0 })
	eq(db.entrances, true)
end)

test("Enabled treats a missing db as on", function()
	ns.db = nil
	eq(ns.Enabled("docks"), true)
end)

test("Enabled reads the saved flag", function()
	ns.db = { docks = false }
	eq(ns.Enabled("docks"), false)
	eq(ns.Enabled("entrances"), true)
end)

-- Transport data is verified against the upstream regeneration for build
-- 1.60.1.70450. A count change here means a data sync, not a silent drift.
test("Transport data keeps 25 docks and 13 routes", function()
	eq(#ns.Docks, 25, "docks")
	local routes = 0
	for _ in pairs(ns.Routes) do
		routes = routes + 1
	end
	eq(routes, 13, "routes")
end)

test("Every route stop is a dock", function()
	for id, route in pairs(ns.Routes) do
		for i = 1, #route.stops do
			if not ns.Docks[route.stops[i]] then
				error("route " .. tostring(id) .. " stop " .. i .. " is not a dock")
			end
		end
	end
end)

test("profile export roundtrips settings", function()
	ns.db = ns.LoadDB({ docks = false, exploration = false, minimapIcon = { minimapPos = 33 } })
	local str = ns.ExportProfile()
	eq(str:sub(1, 14), "!JPV:MapTweaks", "prefix")
	ns.db = ns.LoadDB(nil)
	eq(ns.db.docks, true, "reset")
	eq(ns.ImportProfile(str), true, "import")
	eq(ns.db.docks, false, "docks")
	eq(ns.db.exploration, false, "exploration")
	eq(ns.db.minimapIcon.minimapPos, 33, "minimapPos")
end)

test("profile import rejects another addon", function()
	ns.db = ns.LoadDB(nil)
	eq(ns.ImportProfile("!JPV:GearStats!{docks=false}"), nil, "other")
end)

test("profile import reads data and never runs code", function()
	ns.db = ns.LoadDB(nil)
	local head = "!JPV:MapTweaks!"
	for _, payload in ipairs({
		"{[\"x\"]=(function() return 1 end)()}",
		"{[\"x\"]=(\"y\"):rep(9)}",
		"{[\"x\"]=1}, 2",
		"{[\"x\"]=1",
		"{[\"x\"]=\"open}",
		"{[\"x\"]=nan}",
		"",
	}) do
		eq(ns.ImportProfile(head .. payload), nil, payload)
	end

	local text = "quote \" slash \\ line\nreturn\r zero\0" .. "1 {[]=,}"
	local before, seen = ns.LoadDB, nil
	ns.LoadDB = function(data)
		seen = data
		return data
	end
	ns.db = { text = text, small = -0.00001, [3] = { on = true, off = false, empty = {} } }
	local ok = ns.ImportProfile(ns.ExportProfile())
	ns.LoadDB = before
	eq(ok, true, "import")
	eq(seen.text, text, "text")
	eq(seen.small, -0.00001, "small")
	eq(seen[3].on, true, "on")
	eq(seen[3].off, false, "off")
	eq(next(seen[3].empty), nil, "empty")
end)

test("entrance markers are only collected when the map has a pin", function()
	local pins, asked, onUpdate = {}, 0, nil
	_G.BaseMapPoiPinMixin = { CreateSubPin = function() return {} end }
	_G.MapCanvasDataProviderMixin = {}
	_G.CreateFromMixins = function() return {} end
	_G.InCombatLockdown = function() return false end
	local marker = {
		GetPosition = function() return 0.5, 0.5 end,
		IsShown = function() return true end,
	}
	local map = {
		AddDataProvider = function() end,
		GetCanvas = function()
			return { GetWidth = function() return 1000 end, GetHeight = function() return 1000 end }
		end,
		GetScaleForMinZoom = function() return 1 end,
		HookScript = function(_, _, fn) onUpdate = fn end,
		EnumeratePinsByTemplate = function(_, template)
			local list = pins
			if template ~= "MapTweaksEntrancePinTemplate" then
				asked = asked + 1
				list = { [marker] = true }
			end
			return pairs(list)
		end,
	}
	load("Entrances.lua")
	ns.SetupEntrances(map)

	onUpdate(map, 1)
	eq(asked, 0, "no pin, no marker walk")

	local function Pin(x)
		return {
			GetPosition = function() return x, x end,
			SetShown = function(self, shown) self.shown = shown end,
		}
	end
	local covered, clear = Pin(0.501), Pin(0.9)
	pins = { [covered] = true, [clear] = true }
	onUpdate(map, 1)
	eq(asked, 2, "one walk over both marker templates for all pins")
	eq(covered.shown, false, "covered pin hides")
	eq(clear.shown, true, "clear pin shows")
end)

if failed > 0 then
	print(string.format("%d passed, %d failed", passed, failed))
	os.exit(1)
end
print(string.format("%d passed", passed))
