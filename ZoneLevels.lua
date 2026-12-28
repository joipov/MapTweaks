-- Adapted from Tweaks Forever by cjber, GPL-3.0-or-later.
-- https://github.com/cjber/tweaks-forever
-- The zone under the cursor gets its level range, colored like a quest level.
local _, ns = ...

local function Range(mapID)
	local low, high = C_Map.GetMapLevels(mapID)
	if low and high and low > 0 and high > 0 then
		return low, high
	end
	local range = ns.ZoneRanges[mapID]
	if range then
		return range[1], range[2]
	end
end

-- The bottom of a zone above you, your level inside one, and two under the top of a zone below you.
local function ChallengeLevel(level, low, high)
	if level < low then
		return low
	elseif level > high then
		return high - 2
	end
	return level
end

local function Suffix(zone)
	local level = UnitEffectiveLevel("player")
	if zone.level ~= level then
		local low, high = zone.low, zone.high
		local color = GetRelativeDifficultyColor(level, ChallengeLevel(level, low, high))
		local range = low == high and low or (low .. "-" .. high)
		zone.level = level
		zone.suffix = RGBTableToColorCode(color) .. " (" .. range .. ")" .. FONT_COLOR_CODE_CLOSE
	end
	return zone.suffix
end

function ns.SetupZoneLevels(map)
	local byName, namedMap = {}, nil

	local function Zone(name)
		local mapID = map:GetMapID()
		if mapID ~= namedMap then
			namedMap = mapID
			byName = {}
			for _, child in ipairs(C_Map.GetMapChildrenInfo(mapID, Enum.UIMapType.Zone) or {}) do
				local low, high = Range(child.mapID)
				if low then
					byName[child.name] = { low = low, high = high }
				end
			end
		end
		return byName[name]
	end

	-- The hover label carries only the zone name. Hooking EvaluateLabels wrote a field onto the frame and the
	-- map's data providers then failed, so the label's own update is what adds the range after it draws.
	-- That update writes the plain name again every frame, so nothing has to be restored.
	for other in pairs(map.dataProviders) do
		if other.OnSetAreaLabel == AreaLabelDataProviderMixin.OnSetAreaLabel then
			other.Label:HookScript("OnUpdate", function(label)
				if not ns.Enabled("zoneLevels") then
					return
				end
				local text = label.Name:GetText()
				local zone = text and Zone(text)
				if zone then
					label.Name:SetText(text .. Suffix(zone))
				end
			end)
		end
	end
end
