# Changelog

## 1.3.17

Profile strings are read as data.

### Fixed

- Importing a profile string only reads data now. Before, a pasted string ran as Lua code.
- Turning docks on or off updates the lines on an open map.

### Changed

- Zone levels on the map label take less work per frame.

## 1.3.16

Maintenance release. Nothing changes in play.

### Changed

- The release build uses the current GitHub checkout action.

## 1.3.15

Less work while the world map is open.

### Changed

- Flight points and docks are only compared with entrances when the open map has an entrance icon.

## 1.3.14

Turning zone levels off or on updates the hover label at once, and settings can be reset.

### Changed

- The zone-level setting refreshes the map label on the next hover instead of waiting for the name to change.

### Added

- **Reset settings** in the panel and `/mt reset`. `/mt help` lists commands.

## 1.3.13

Settings can be copied as a string and pasted on another character or computer.

### Added

- **Export profile** and **Import profile** in settings. Import reloads the UI.

## 1.3.12

The minimap button sits at the bottom of settings, after the four map features.

### Changed

- Settings order is boats, unexplored, zone levels, and entrances, then the minimap button.

## 1.3.11

Re-checked against the current Forever client; no code change was needed.

### Changed

- Verified against Forever client 1.60.1.70862. The transport and entrance data remain marked verified for build 1.60.1.70450.

## 1.3.10

Entrance pins settle against current travel pins, and the transport data is pinned to the current client build.

### Fixed

- Dungeon and raid entrance pins now step aside for the boat, zeppelin, and flight pins placed by current Shortest Path Forever and Tweaks Forever, which no longer use the map's own pin pools.
- Discovering an area with the world map open redraws the unexplored tint at once.

### Changed

- Entrance pins check what covers them once per settle pass instead of once per pin.
- The adapted files now name their GPL source in each file, and the transport, zone-level, overlay, and entrance data is marked as verified for client build 1.60.1.70450.

## 1.3.9

Boat and zeppelin crossings draw dock to dock again, with a thinner stroke. Color stays Joipov violet.

### Fixed

- Overview and zone maps no longer draw the full loop past the docks; each crossing is pier to pier.

### Changed

- Route lines are 2 px thick again, with a 1 px dark outline around the stroke.

## 1.3.8

Boat and zeppelin crossings use the same Joipov violet.

### Changed

- Boat and zeppelin route lines are both Joipov violet (`#8b5cf6`).

## 1.3.7

The map data was checked against Forever 1.60.1.70425. Two Skyborne crossings follow the new course. Unexplored terrain, zone levels, and dungeon entrances are unchanged.

### Changed

- The Alliance skyship between Dalaran and Valanaar closes its loop farther west on Zephras Isle.
- The Horde zeppelin between Thunder Bluff and Zephras Isle bends slightly earlier on the approach to the island.
- Overlay, zone level, and route sources now cite Forever build 1.60.1.70425.

## 1.3.6

The map data was checked against Forever 1.60.1.70374. Boats, zeppelins, unexplored terrain, zone levels, and dungeon entrances are unchanged.

### Changed

- Overlay and zone level sources now cite Forever build 1.60.1.70374.

## 1.3.5

Boat and zeppelin routes are easier to tell apart, and the lines are a pixel thicker.

### Changed

- Boat routes are a lighter cyan, and zeppelin routes are brass.
- Route lines are 3 px thick, with the dark outline still one pixel around the stroke.

## 1.3.4

The minimap button tooltip is shorter.

### Changed

- The minimap button tooltip says the button opens settings.

## 1.3.3

New dungeon entrances on the world map.

### Added

- A dungeon entrance pin for Excavation Site: Wetlands, on the Wetlands map and on Eastern Kingdoms.
- The Hall of Thanes, in Ironforge.
- Ruins of Lordaeron, on the Tirisfal Glades and Undercity maps.
- City of Dalaran, on the Alterac Mountains, Silverpine Forest, and Dalaran City maps.

## 1.3.2

The login line shows the addon name and version. The Joipov name color is a brighter violet.

### Changed

- The login line reads Joipov <name> (v<version>). The name and version come from the TOC, so they never drift. The version is a different color.
- Joipov is now a saturated violet.

## 1.3.1

Minimap button, fewer stale pins when the map changes in combat, and a lighter map.

### Added

- A minimap button, via LibDBIcon when present and a built-in button otherwise. On by default. Click opens settings.

### Fixed

- A map change in combat no longer leaves the previous map's dock pins and route lines on screen. They are released and rebuilt when combat ends.
- The waypoint hint only shows on maps that allow waypoints.
- A dock ping is not placed in combat.

### Performance

- Route lines rescale without a full redraw when the map zooms.
- Dock, destination, and entrance lookups are cached.
- The unexplored tint no longer redraws on every zoom step.

### Changed

- The saved-variables table now has a version and a shared shape with the other Joipov addons.
- The addon loads only on the `forever` game type.

## 1.2.0

The addon list name is Map Tweaks. Each world map feature can be turned off on its own.

### Added

- Settings for boats and zeppelins, unexplored areas, zone level ranges, and instance entrances. `/mt` or `/maptweaks` opens them, and so does the addon compartment.

## 1.1.0

Renamed to MapTweaks. The world map also shows unexplored terrain, zone level ranges, and instance entrances.

### Added

- Unexplored parts of a zone map, in a dim blue tint under the explored tiles.
- The level range of the zone under the cursor, after its name, colored like a quest level.
- Dungeon and raid entrance pins with the retail icons. A complex lists each wing. Clicking one sets a waypoint, and the pins follow the map's "Show instance entrances" checkbox.

## 1.0.0

Boats and zeppelins on the world map.

### Added

- A dock pin for every boat and zeppelin. Boats use the map's ferry icon. Zeppelins use their own.
- Hovering a dock draws that crossing, names where it goes, and glows the other dock.
- Clicking a dock opens the destination map. A dock with more than one other map offers a menu.
