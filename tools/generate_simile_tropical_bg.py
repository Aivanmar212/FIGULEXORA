#!/usr/bin/env python
"""Generate bg_map_simile_tropical.svg (1920x1080) for the Simile jungle map.

Plain shapes/gradients only (Godot ThorVG-safe): no filters, no <text>.
Trail coordinates (fractions) MUST match NODE_LAYOUT["jungle"] in
scripts/screens/mission_map_screen.gd.
"""
import math, random

W, H = 1920, 1080
rng = random.Random(42)

# START, 1..10, PROCEED (fractions) -- keep in sync with mission_map_screen.gd
POINTS = [(0.070,0.820),(0.160,0.790),(0.240,0.700),(0.305,0.580),(0.400,0.485),
          (0.530,0.420),(0.630,0.500),(0.665,0.630),(0.585,0.760),(0.685,0.815),
          (0.775,0.765),(0.905,0.828)]
PTS = [(x*W, y*H) for x, y in POINTS]
NODE_PTS = PTS[1:11]

def island_path(inset=0):
    # Blobby island outline around the play area, slightly rounded rect-ish blob.
    cx, cy = W*0.50, H*0.60
    pts = []
    n = 26
    for i in range(n):
        a = 2*math.pi*i/n
        r = 1.0 + 0.07*math.sin(a*3+1.2) + 0.05*math.sin(a*5+0.4)
        x = cx + math.cos(a)*W*0.47*r
        y = cy + math.sin(a)*H*0.44*r
        pts.append((x, y))
    d = f"M {pts[0][0]:.0f},{pts[0][1]:.0f} "
    for i in range(n):
        p0 = pts[i]; p1 = pts[(i+1) % n]
        mx, my = (p0[0]+p1[0])/2, (p0[1]+p1[1])/2
        d += f"Q {p0[0]:.0f},{p0[1]:.0f} {mx:.0f},{my:.0f} "
    return d + "Z"

def smooth_path(pts):
    d = f"M {pts[0][0]:.0f},{pts[0][1]:.0f} "
    for i in range(len(pts)-1):
        p0 = pts[max(0,i-1)]; p1 = pts[i]; p2 = pts[i+1]; p3 = pts[min(len(pts)-1,i+2)]
        c1 = (p1[0]+(p2[0]-p0[0])/6, p1[1]+(p2[1]-p0[1])/6)
        c2 = (p2[0]-(p3[0]-p1[0])/6, p2[1]-(p3[1]-p1[1])/6)
        d += f"C {c1[0]:.0f},{c1[1]:.0f} {c2[0]:.0f},{c2[1]:.0f} {p2[0]:.0f},{p2[1]:.0f} "
    return d

def far_from_nodes(x, y, d=105):
    return all(math.hypot(x-nx, y-ny) > d for nx, ny in NODE_PTS)

out = []
out.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">')
out.append("""<defs>
<linearGradient id="ocean" x1="0" y1="0" x2="0.6" y2="1">
<stop offset="0" stop-color="#46CBD8"/><stop offset="0.55" stop-color="#22A8C4"/><stop offset="1" stop-color="#1283AC"/>
</linearGradient>
<linearGradient id="land" x1="0" y1="0" x2="0" y2="1">
<stop offset="0" stop-color="#57B368"/><stop offset="0.5" stop-color="#3B9A52"/><stop offset="1" stop-color="#2A7D44"/>
</linearGradient>
<radialGradient id="clear" cx="0.5" cy="0.5" r="0.5">
<stop offset="0" stop-color="#FFF3D4" stop-opacity="0.95"/><stop offset="0.75" stop-color="#F2D492" stop-opacity="0.9"/><stop offset="1" stop-color="#F2D492" stop-opacity="0"/>
</radialGradient>
</defs>""")
out.append(f'<rect x="0" y="0" width="{W}" height="{H}" fill="url(#ocean)"/>')

# Ocean sparkles / wave arcs
for i in range(70):
    x, y = rng.uniform(0, W), rng.uniform(0, H)
    # skip deep interior handled approximately: keep if outside island bbox center ellipse
    if ((x-W*0.5)/(W*0.46))**2 + ((y-H*0.60)/(H*0.43))**2 < 1.0:
        continue
    r = rng.uniform(14, 42)
    out.append(f'<path d="M {x-r:.0f},{y:.0f} Q {x:.0f},{y-r*0.45:.0f} {x+r:.0f},{y:.0f}" fill="none" stroke="#BDF0F2" stroke-opacity="0.55" stroke-width="4" stroke-linecap="round"/>')

# Sand ring then island
big = island_path()
out.append(f'<path d="{big}" fill="#F2D492" transform="translate(0,0) scale(1.035)" transform-origin="960 648"/>')
out.append(f'<path d="{big}" fill="url(#land)"/>')

# River from waterfall (upper centre-left) down to south beach, west of trail centre
river = [(700,300),(735,450),(700,600),(745,760),(730,930),(780,1050)]
out.append(f'<path d="{smooth_path(river)}" fill="none" stroke="#8ADCF0" stroke-width="30" stroke-linecap="round"/>')
out.append(f'<path d="{smooth_path(river)}" fill="none" stroke="#C4F0FA" stroke-width="12" stroke-linecap="round" opacity="0.8"/>')
# Waterfall at river head
for dx in (-26,-9,9,26):
    out.append(f'<rect x="{700+dx-6}" y="250" width="12" height="70" rx="6" fill="#DFF7FF" opacity="0.9"/>')
out.append('<path d="M 648,250 L 752,250 L 738,312 L 662,312 Z" fill="#9ADCF0" opacity="0.9"/>')
out.append('<ellipse cx="700" cy="330" rx="72" ry="20" fill="#BDF0FF" opacity="0.8"/>')
# Rocks by waterfall
for (x,y,r) in [(630,285,26),(775,278,32),(655,338,18),(752,340,20)]:
    out.append(f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r*0.65:.0f}" fill="#8D9299"/><ellipse cx="{x-r*0.3:.0f}" cy="{y-r*0.25:.0f}" rx="{r*0.45:.0f}" ry="{r*0.3:.0f}" fill="#B9BFC6"/>')

# Dense canopy blobs (skip near nodes)
greens = ["#1E6B3C","#2F8A4A","#57B368","#256E46","#6FBF73"]
for i in range(260):
    x, y = rng.uniform(90, W-90), rng.uniform(280, H-110)
    if ((x-W*0.5)/(W*0.45))**2 + ((y-H*0.62)/(H*0.42))**2 > 1.0:
        continue
    if not far_from_nodes(x, y, 95):
        continue
    # keep off river roughly
    if abs(x - (715 + 18*math.sin(y/140.0))) < 42:
        continue
    r = rng.uniform(16, 48)
    c = rng.choice(greens)
    out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.0f}" fill="{c}" opacity="{rng.uniform(0.75,1.0):.2f}"/>')
    out.append(f'<circle cx="{x-r*0.35:.0f}" cy="{y-r*0.35:.0f}" r="{r*0.5:.0f}" fill="{c}" opacity="0.55"/>')

# Palm trees near beaches/clearings
def palm(x, y, s=1.0, flip=1):
    g = [f'<path d="M {x:.0f},{y:.0f} Q {x+14*s*flip:.0f},{y-52*s:.0f} {x+30*s*flip:.0f},{y-88*s:.0f}" fill="none" stroke="#7A5230" stroke-width="{9*s:.0f}" stroke-linecap="round"/>']
    tx, ty = x+30*s*flip, y-88*s
    for ang in (-160,-110,-60,-10,35):
        a = math.radians(ang)
        x2 = tx + math.cos(a)*58*s; y2 = ty + math.sin(a)*30*s + 16*s
        g.append(f'<path d="M {tx:.0f},{ty:.0f} Q {(tx+x2)/2:.0f},{ty-16*s:.0f} {x2:.0f},{y2:.0f}" fill="none" stroke="#2F8A4A" stroke-width="{6*s:.0f}" stroke-linecap="round"/>')
    g.append(f'<circle cx="{tx:.0f}" cy="{ty+4:.0f}" r="{7*s:.0f}" fill="#8A6238"/>')
    return "".join(g)

for (x,y,s,f) in [(1050,300,1.0,1),(1420,430,0.9,-1),(330,900,1.0,1),(1180,880,0.95,-1),(1650,700,1.0,-1),(520,360,0.85,1),(880,760,0.9,1),(300,420,0.9,-1)]:
    if far_from_nodes(x, y, 130):
        out.append(palm(x, y, s, f))

# Coastal rocks east/south
for i in range(16):
    a = rng.uniform(-0.4, 2.2)
    x = W*0.5 + math.cos(a)*W*0.455
    y = H*0.60 + math.sin(a)*H*0.425
    if y < 300: continue
    r = rng.uniform(12, 30)
    out.append(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r:.0f}" ry="{r*0.6:.0f}" fill="#8D9299"/>')

# Flowers dots
for i in range(90):
    x, y = rng.uniform(140, W-140), rng.uniform(320, H-140)
    if not far_from_nodes(x, y, 70): continue
    if ((x-W*0.5)/(W*0.46))**2 + ((y-H*0.62)/(H*0.43))**2 > 1.0: continue
    c = rng.choice(["#FF8FB2","#FFD84D","#FF7A59","#FFFFFF"])
    out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rng.uniform(3,6):.0f}" fill="{c}"/>')

# Hut on stilts upper-right (near 1500,330), clear of node 6 (1210,540)
hx, hy = 1470, 335
out.append(f"""<g>
<rect x="{hx-8}" y="{hy+52}" width="10" height="46" fill="#5A3A1E"/><rect x="{hx+78}" y="{hy+52}" width="10" height="46" fill="#5A3A1E"/>
<rect x="{hx}" y="{hy}" width="96" height="58" rx="6" fill="#A9743F" stroke="#5A3A1E" stroke-width="4"/>
<path d="M {hx-16},{hy+4} L {hx+48},{hy-38} L {hx+112},{hy+4} Z" fill="#5A3A1E"/>
<rect x="{hx+38}" y="{hy+18}" width="24" height="40" fill="#3B2412"/>
<rect x="{hx+8}" y="{hy+10}" width="20" height="18" fill="#FFE9A8" stroke="#5A3A1E" stroke-width="3"/>
</g>""")

# Wooden bridge over river near (738, 800)
out.append("""<g transform="rotate(-4 738 800)">
<rect x="668" y="786" width="140" height="18" rx="6" fill="#8A5A2E" stroke="#5A3A1E" stroke-width="3"/>
<rect x="668" y="762" width="140" height="8" rx="4" fill="#A9743F" stroke="#5A3A1E" stroke-width="2"/>
<rect x="686" y="764" width="8" height="24" fill="#5A3A1E"/><rect x="736" y="764" width="8" height="24" fill="#5A3A1E"/><rect x="786" y="764" width="8" height="24" fill="#5A3A1E"/>
</g>""")

# Clearings under nodes (soft sand discs) + trail on top
for (x, y) in NODE_PTS:
    out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="86" fill="url(#clear)"/>')

trail = smooth_path(PTS)
out.append(f'<path d="{trail}" fill="none" stroke="#9A6A35" stroke-width="30" stroke-linecap="round" stroke-linejoin="round" opacity="0.55"/>')
out.append(f'<path d="{trail}" fill="none" stroke="#EFD9A0" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>')
out.append(f'<path d="{trail}" fill="none" stroke="#C89A5E" stroke-width="7" stroke-linecap="round" stroke-linejoin="round" opacity="0.85"/>')

out.append("</svg>")
svg = "\n".join(out)
open("assets/art/backgrounds/bg_map_simile_tropical.svg", "w", encoding="utf-8").write(svg)
print("wrote bg_map_simile_tropical.svg bytes=", len(svg.encode()))
