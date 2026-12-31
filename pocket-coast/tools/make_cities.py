#!/usr/bin/env python3
"""Lays out the New York and San Francisco skylines and writes them into src/shared/.
Edit the plan here and run it again, rather than editing those two files by hand."""
import math, random
from pathlib import Path

SHARED = Path(__file__).resolve().parent.parent / "src" / "shared"
STONE = [(206, 192, 168), (188, 170, 146), (168, 112, 88), (150, 92, 74)]
GLASS = [(104, 134, 164), (82, 108, 140), (134, 158, 180), (70, 88, 110), (150, 170, 190)]
PASTEL = [(232, 222, 204), (240, 232, 218), (224, 190, 170), (206, 214, 220), (236, 214, 160), (190, 206, 188)]


def tier(shape, w, h, d, rgb):
    return (shape, w, h, d, rgb)


def block(w, h, d, rgb):
    return tier("block", w, h, d, rgb)


class City:
    def __init__(self, seed):
        self.rng = random.Random(seed)
        self.buildings = []

    def add(self, x, z, tiers, name=None):
        self.buildings.append((name, x, z, tiers))

    @staticmethod
    def size(tiers):
        return max(t[1] for t in tiers), sum(t[2] for t in tiers), max(t[3] for t in tiers)

    def fits(self, x, z, tiers):
        w, h, d = self.size(tiers)
        for name, ox, oz, other in self.buildings:
            ow, oh, od = self.size(other)
            if abs(x - ox) < (w + ow) / 2 + 2 and abs(z - oz) < (d + od) / 2 + 2:
                return False
            # Never hide a landmark behind something tall, nor crowd the statue.
            if name and z < oz and abs(x - ox) < (w + ow) / 2 + 6 and h > oh * 0.6:
                return False
            if name == "liberty" and abs(x - ox) < 90:
                return False
        return True

    def fill(self, count, spot, make):
        made, tries = 0, 0
        while made < count and tries < 20000:
            tries += 1
            x, z = spot(self.rng)
            x, z = round(x), round(z)
            if not (-590 <= x <= 590 and 4 <= z <= 296):
                continue
            tiers = make(self.rng, x, z)
            if self.fits(x, z, tiers):
                self.add(x, z, tiers)
                made += 1
        assert made == count, f"only placed {made} of {count}"

    def write(self, file, cid, title, extra=""):
        out = [f"-- {title}: 1 stud = 2 metres. Made by tools/make_cities.py; change it there.",
               "-- No Roblox objects, so it can be tested by itself.",
               "return {", f'\tid = "{cid}", name = "{title}",', extra + "\tbuildings = {"]
        for name, x, z, tiers in self.buildings:
            label = f'name = "{name}", ' if name else ""
            parts = ", ".join(
                f'{{ shape = "{s}", w = {w}, h = {h}, d = {d}, rgb = {{ {c[0]}, {c[1]}, {c[2]} }} }}'
                for s, w, h, d, c in tiers)
            out.append(f"\t\t{{ {label}x = {x}, z = {z}, tiers = {{ {parts} }} }},")
        out += ["\t},", "}", ""]
        (SHARED / file).write_text("\n".join(out))


def tower(rng, height, width):
    """A tower that steps in as it rises, the way city towers do."""
    rgb = rng.choice(GLASS + STONE)
    height = max(10, round(height))
    if height < 55:
        return [block(width, height, round(width * rng.uniform(0.7, 1.1)), rgb)]
    low = round(height * rng.uniform(0.6, 0.75))
    tiers = [block(width, low, width - 2, rgb), block(round(width * 0.72), height - low, round(width * 0.68), rgb)]
    if rng.random() < 0.3:
        tiers.append(tier("spire", 3, rng.randint(8, 20), 3, (180, 185, 195)))
    return tiers


def new_york():
    c = City(7)
    silver, lime = (196, 202, 212), (210, 198, 172)
    # The statue stands alone in the harbour at the left end.
    c.add(-545, 14, [block(30, 8, 30, (120, 132, 140)), block(14, 18, 14, (176, 170, 150)),
                     block(7, 12, 7, (108, 170, 148)), tier("ball", 5, 4, 5, (108, 170, 148)),
                     block(2, 4, 2, (255, 200, 80))], "liberty")
    # Lower Manhattan, then a gap of low streets, then Midtown.
    blue = (132, 168, 200)
    c.add(-290, 150, [block(44, 70, 44, blue), block(36, 90, 36, blue), block(28, 74, 28, blue),
                      tier("spire", 5, 36, 5, silver)], "one-world-trade")
    c.add(170, 165, [block(62, 62, 46, lime), block(46, 66, 34, lime), block(32, 56, 26, lime),
                     block(16, 14, 14, lime), tier("spire", 4, 23, 4, silver)], "empire-state")
    c.add(310, 120, [block(34, 70, 34, (180, 176, 170)), block(24, 44, 24, (180, 176, 170)),
                     tier("cylinder", 18, 10, 18, silver), tier("pyramid", 16, 20, 16, silver),
                     tier("spire", 3, 16, 3, silver)], "chrysler")
    c.add(20, 40, [block(34, 38, 18, (214, 196, 164)), block(36, 6, 20, (190, 170, 138))], "flatiron")

    def cluster(cx, spread, peak):
        def spot(rng):
            return rng.gauss(cx, spread), rng.uniform(45, 250)

        def make(rng, x, z):
            near = math.exp(-((x - cx) / (spread * 1.4)) ** 2)
            return tower(rng, 26 + (peak - 26) * near * rng.uniform(0.4, 1), rng.randint(18, 34))
        return spot, make

    c.fill(20, *cluster(-290, 75, 150))
    c.fill(30, *cluster(220, 110, 140))
    c.fill(26, lambda r: (r.uniform(-450, 590), r.uniform(6, 110)),
           lambda r, x, z: [block(r.randint(18, 34), r.randint(12, 34), r.randint(16, 28), r.choice(STONE))])
    c.write("CityNewYork.luau", "new-york", "New York")


def san_francisco():
    c = City(11)
    red = (196, 74, 52)
    # The Golden Gate stands over the water at the left; the city rises on its hills to the right.
    for name, x in (("golden-gate-north", -560), ("golden-gate-south", -360)):
        c.add(x, 30, [block(16, 40, 22, red), block(13, 40, 18, red), block(10, 29, 14, red),
                      block(16, 4, 20, red)], name)
    white = (236, 232, 222)
    c.add(330, 150, [block(40, 70, 40, (140, 168, 190)), block(34, 60, 34, (150, 178, 200)),
                     tier("cylinder", 26, 33, 26, (190, 208, 224))], "salesforce")
    c.add(190, 110, [tier("pyramid", 44, 118, 44, white), tier("spire", 3, 12, 3, white)], "transamerica")
    c.add(30, 90, [tier("cylinder", 14, 27, 14, white), tier("cylinder", 17, 5, 17, white)], "coit")

    def downtown(rng):
        return rng.gauss(300, 90), rng.uniform(50, 260)

    def office(rng, x, z):
        near = math.exp(-((x - 300) / 130) ** 2)
        return tower(rng, 24 + 82 * near * rng.uniform(0.45, 1), rng.randint(18, 30))

    c.fill(24, downtown, office)
    # Rows of small pastel houses climbing the hills.
    c.fill(50, lambda r: (r.uniform(-230, 560), r.uniform(6, 230)),
           lambda r, x, z: [block(r.randint(14, 22), r.randint(9, 20), r.randint(12, 20), r.choice(PASTEL)),
                            tier("pyramid", 14, r.randint(4, 7), 12, r.choice([(150, 92, 74), (96, 104, 118)]))])
    hills = ("\thills = {\n"
             "\t\t{ x = -130, z = 150, radius = 150, height = 36 },\n"
             "\t\t{ x = 60, z = 170, radius = 170, height = 46 },\n"
             "\t\t{ x = 500, z = 200, radius = 140, height = 30 },\n\t},\n"
             '\tbridge = { from = "golden-gate-north", to = "golden-gate-south", deck = 28, past = 60 },\n')
    c.write("CitySanFrancisco.luau", "san-francisco", "San Francisco", hills)


new_york()
san_francisco()
