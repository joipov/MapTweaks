-- Four checkboxes in the game's own settings. Each feature turns off on its own.
local ADDON_NAME, ns = ...

local Settings = Settings
local CreateSettingsButtonInitializer = CreateSettingsButtonInitializer
local SettingsPanel = SettingsPanel

local OPTIONS = {
	{
		key = "docks",
		label = "Boats and zeppelins",
		tip = "Dock pins, the crossing, and where each boat or zeppelin goes.",
	},
	{
		key = "exploration",
		label = "Unexplored areas",
		tip = "Dim blue terrain for the parts of a zone you have not explored.",
	},
	{
		key = "zoneLevels",
		label = "Zone level ranges",
		tip = "The level range after the name of the zone under the cursor.",
	},
	{
		key = "entrances",
		label = "Instance entrances",
		tip = "Dungeon and raid pins. They still follow the map's own Show instance entrances checkbox.",
	},
}

function ns.Print(text)
	print("|cff8b5cf6Joipov|r " .. ns.DISPLAY .. ": " .. tostring(text or ""))
end

-- Login line. Name and version come from the TOC, so they never drift.
function ns.Welcome()
	local title = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Title") or ns.DISPLAY
	local version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "?"
	print(string.format("|cff8b5cf6Joipov|r %s (|cff22d3eev%s|r). Type |cffffffff/mt|r to open settings.", title, version))
end

local function Apply(key)
	if key == "docks" then
		if ns.RefreshDocks then
			ns.RefreshDocks()
		end
	elseif key == "exploration" then
		if ns.RefreshExploration then
			ns.RefreshExploration()
		end
	elseif key == "entrances" then
		if ns.RefreshEntrances then
			ns.RefreshEntrances()
		end
	elseif key == "zoneLevels" then
		if ns.RefreshZoneLevels then
			ns.RefreshZoneLevels()
		end
	end
end

function ns.OpenSettings()
	if not ns.settingsCategory then
		ns.InitOptions()
	end
	if not ns.settingsCategory then
		ns.Print("Settings are not available yet.")
		return
	end
	Settings.OpenToCategory(ns.settingsCategory:GetID())
end

function _G.MapTweaks_OnAddonCompartmentClick()
	ns.OpenSettings()
end

function _G.MapTweaks_OnAddonCompartmentEnter(_, owner)
	if not GameTooltip then
		return
	end
	GameTooltip:SetOwner(owner or UIParent, "ANCHOR_LEFT")
	GameTooltip:AddLine(ns.DISPLAY)
	GameTooltip:AddLine("Click for settings.", 1, 1, 1)
	GameTooltip:Show()
end

function _G.MapTweaks_OnAddonCompartmentLeave()
	if GameTooltip then
		GameTooltip:Hide()
	end
end

function ns.InitOptions()
	if ns.settingsCategory or not ns.db then
		return
	end

	local category = Settings.RegisterVerticalLayoutCategory(ns.DISPLAY)
	ns.settingsCategory = category
	local optionSettings = {}

	for _, option in ipairs(OPTIONS) do
		local key = option.key
		local setting = Settings.RegisterAddOnSetting(
			category,
			"MAPTWEAKS_" .. key:upper(),
			key,
			ns.db,
			Settings.VarType.Boolean,
			option.label,
			ns.defaults[key]
		)
		setting:SetValueChangedCallback(function()
			Apply(key)
		end)
		optionSettings[key] = setting
		Settings.CreateCheckbox(category, setting, option.tip)
	end

	local minimapSetting = Settings.RegisterAddOnSetting(
		category,
		"MAPTWEAKS_SHOW_MINIMAP",
		"showMinimapButton",
		ns.db,
		Settings.VarType.Boolean,
		"Minimap button",
		ns.defaults.showMinimapButton
	)
	minimapSetting:SetValueChangedCallback(function()
		ns.UpdateMinimapButton()
	end)
	optionSettings.showMinimapButton = minimapSetting
	Settings.CreateCheckbox(
		category,
		minimapSetting,
		"Button on the minimap. Opens settings."
	)

	local layout = SettingsPanel:GetLayout(category)
	layout:AddInitializer(CreateSettingsButtonInitializer(
		"Reset settings",
		"Reset",
		function()
			ns.ResetAllSettings()
		end,
		"Restore Map Tweaks settings to their defaults.",
		true
	))

	ns.AddProfileShareButtons(category)

	Settings.RegisterAddOnCategory(category)

	function ns.ResetAllSettings()
		local db = ns.db
		local defaults = ns.defaults
		if not db or not defaults then
			return
		end
		for key, setting in pairs(optionSettings) do
			local value = defaults[key]
			if value ~= nil and setting:GetValue() ~= value then
				setting:SetValue(value)
			end
		end
		ns.Print("Settings reset.")
	end
end

_G.SLASH_MAPTWEAKS1 = "/mt"
_G.SLASH_MAPTWEAKS2 = "/maptweaks"
_G.SlashCmdList.MAPTWEAKS = function(msg)
	msg = (msg and msg:match("^%s*(.-)%s*$") or ""):lower()
	if msg == "help" then
		ns.Print("/mt opens settings. /mt reset restores defaults.")
		return
	end
	if msg == "reset" then
		ns.InitOptions()
		if ns.ResetAllSettings then
			ns.ResetAllSettings()
		end
		return
	end
	ns.OpenSettings()
end
