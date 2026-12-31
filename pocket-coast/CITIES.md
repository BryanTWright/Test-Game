# City skylines

Each city on the courses gets its own skyline, modelled on the real one. You write the
buildings as data; Claude turns them into scenery, adds windows, lights and water, and
places them beside the road. Then Claude reviews and improves your layout.

## The format
One file per city, returning:

```lua
return {
	id = "new-york", name = "New York",
	buildings = {
		{ name = "empire-state", x = 0, z = 120, tiers = {
			{ shape = "block", w = 50, h = 100, d = 40, rgb = { 190, 180, 165 } },
			{ shape = "block", w = 32, h = 80, d = 26, rgb = { 190, 180, 165 } },
			{ shape = "spire", w = 6, h = 40, d = 6, rgb = { 160, 165, 175 } },
		} },
		{ x = -80, z = 60, tiers = { { shape = "block", w = 30, h = 60, d = 30, rgb = { 150, 90, 70 } } } },
	},
}
```

- **Tiers stack** from the ground up, so a building's height is its tiers added together.
  `w` is across the view, `d` is front to back, `h` is height, all in studs.
- `shape` is "block", "cylinder", "ball", "pyramid" or "spire" (a thin pointed mast).
- `x` runs along the skyline (-600 to 600), `z` away from the road (0 to 300).
- **1 stud = 2 metres**, so use half the real height in metres.
- **No two buildings may overlap**: check the widest `w` and `d` of each.
- Landmarks have a `name` (listed below). Fill buildings have none. Put tall things
  further back, and vary widths, heights and colours so it reads like the real place.
- No company names, logos or signs.
- **Not a grid.** Group tall buildings in clusters as the real city does, with low streets
  between, and never stand anything over 70% of a landmark's height in front of it.
- Look at `CityNewYork.luau` and `CitySanFrancisco.luau` for the standard to reach. They are
  made by `tools/make_cities.py`: do not edit those three files.

## Tasks
Rules as in `STAGE3.md`: one file and one commit each, never edit a test, run
`sh tools/check.sh` after each. 50 to 90 buildings per city, no more than 250 tiers.

| Task | File | Landmarks (real height in metres) |
|---|---|---|
| K1 | `src/shared/CityNewYork.luau` | one-world-trade 541, empire-state 443, chrysler 319, flatiron 87, liberty 93 (stands apart at one end) |
| K2 | `src/shared/CitySanFrancisco.luau` | salesforce 326, transamerica 260 (a tall pyramid), golden-gate-north 227, golden-gate-south 227 (two red towers), coit 64 |
| K3 | `src/shared/CityHonolulu.luau` | diamond-head 232 (a wide crater hill), aloha-tower 56. Low white hotels, none over 140 m |
| K4 | `src/shared/CityTokyo.luau` | skytree 634, tokyo-tower 333 (red and white), mori-tower 238 |
| K5 | `src/shared/CityBeijing.luau` | citic-tower 528, cctv 234, temple-of-heaven 38 (round, blue, three roofs) |

- [x] K1
- [x] K2
- [ ] K3
- [ ] K4
- [ ] K5
