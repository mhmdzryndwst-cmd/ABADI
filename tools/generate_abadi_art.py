#!/usr/bin/env python3
"""Generate original pixel-art atlas for ABADI. All artwork is original."""
from PIL import Image, ImageDraw
from pathlib import Path
import random

S = 64
COLS = ROWS = 8
atlas = Image.new("RGBA", (S * COLS, S * ROWS), (0, 0, 0, 0))

def cell(x, y):
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)

def put(x, y, im):
    atlas.alpha_composite(im, (x * S, y * S))

def poly(d, pts, fill, outline=None, width=1):
    d.polygon(pts, fill=fill)
    if outline:
        d.line(pts + [pts[0]], fill=outline, width=width, joint="curve")

def tile(x, y, base, light, dark, seed):
    im, d = cell(x, y)
    pts = [(32, 13), (62, 29), (32, 46), (2, 29)]
    poly(d, pts, base, dark, 2)
    d.line([(5,29),(32,44),(59,29)], fill=light, width=2)
    rng = random.Random(seed)
    for _ in range(34):
        px = rng.randint(8,56); py = rng.randint(19,39)
        if abs(px-32)/30 + abs(py-29)/16 < 0.78:
            d.rectangle((px,py,px+1,py+1), fill=light if rng.random() < .55 else dark)
    put(x,y,im)

# Ground tiles: lush grass, sunlit grass, tilled soil, road, pond.
tile(0,0,(87,137,72,255),(125,169,86,255),(49,94,52,255),4)
tile(1,0,(105,151,78,255),(145,184,100,255),(59,105,56,255),8)
tile(2,0,(119,78,48,255),(163,112,69,255),(73,45,33,255),12)
tile(3,0,(67,111,139,255),(111,159,177,255),(35,68,91,255),17)
tile(4,0,(125,112,88,255),(178,161,126,255),(76,67,55,255),21)

# Crop stages.
for idx, stage in enumerate((1,2,3), start=5):
    im,d=cell(idx,0)
    d.ellipse((9,48,55,59), fill=(31,62,35,100))
    d.rectangle((29,27 if stage==1 else 19,34,50), fill=(52,105,48,255))
    if stage >= 2:
        poly(d,[(31,34),(15,23),(17,18),(30,28)],(70,151,66,255),(32,94,46,255))
        poly(d,[(33,31),(49,20),(51,25),(34,37)],(92,174,70,255),(32,94,46,255))
    if stage == 3:
        for cx,cy in [(23,16),(40,13),(31,8)]:
            d.ellipse((cx-6,cy-5,cx+6,cy+5), fill=(231,190,67,255), outline=(139,99,42,255))
            d.ellipse((cx-2,cy-2,cx+1,cy+1), fill=(255,229,135,255))
    put(idx,0,im)

# Tree.
im,d=cell(0,1)
d.ellipse((5,48,59,61),fill=(34,58,34,120))
d.rectangle((27,31,37,55),fill=(104,67,39,255),outline=(57,43,31,255))
d.rectangle((30,34,33,53),fill=(151,103,55,255))
for box,col in [((8,13,39,44),(35,91,48,255)),((20,4,55,39),(48,119,57,255)),((2,24,31,50),(56,132,62,255)),((31,22,61,49),(42,105,51,255))]:
    d.ellipse(box,fill=col,outline=(31,75,43,255),width=2)
d.ellipse((18,10,37,27),fill=(91,158,73,255))
d.rectangle((23,13,28,17),fill=(128,183,91,255))
put(0,1,im)

# Large tree / fruit tree.
im,d=cell(1,1)
d.ellipse((2,50,62,62),fill=(32,55,31,120))
d.rectangle((28,30,37,57),fill=(105,67,38,255),outline=(55,41,29,255))
for box,col in [((4,16,34,47),(37,93,48,255)),((20,3,57,40),(47,119,57,255)),((32,17,62,51),(42,103,49,255)),((1,29,30,53),(54,128,61,255))]:
    d.ellipse(box,fill=col,outline=(29,72,40,255),width=2)
for px,py in [(18,25),(43,17),(50,34),(14,39)]:
    d.ellipse((px,py,px+5,py+5),fill=(201,75,49,255),outline=(107,48,39,255))
put(1,1,im)

# House.
im,d=cell(2,1)
d.ellipse((3,52,61,62),fill=(34,51,31,120))
poly(d,[(7,25),(31,8),(57,25),(57,52),(7,52)],(210,181,128,255),(70,54,43,255),2)
poly(d,[(3,25),(31,3),(61,25),(55,29),(31,12),(9,29)],(125,57,43,255),(62,39,34,255),2)
for yy in (27,34,41):
    d.line((10,yy,54,yy),fill=(185,147,99,255),width=1)
d.rectangle((26,34,39,53),fill=(94,59,39,255),outline=(54,39,31,255),width=2)
d.rectangle((29,37,36,43),fill=(183,132,65,255))
d.rectangle((12,29,22,39),fill=(85,133,147,255),outline=(65,50,38,255),width=2)
d.line((17,29,17,39),fill=(225,210,163,255),width=2)
d.rectangle((43,29,52,39),fill=(85,133,147,255),outline=(65,50,38,255),width=2)
d.rectangle((44,8,50,20),fill=(89,67,51,255))
d.rectangle((45,7,51,10),fill=(185,165,128,255))
put(2,1,im)

# Barn.
im,d=cell(3,1)
d.ellipse((3,51,61,62),fill=(34,51,31,120))
poly(d,[(6,21),(32,5),(58,21),(58,54),(6,54)],(164,76,57,255),(65,42,34,255),2)
poly(d,[(2,22),(32,2),(62,22),(56,26),(32,10),(8,26)],(91,51,42,255),(53,37,31,255),2)
for x0 in (12,48):
    d.line((x0,25,x0,51),fill=(205,119,82,255),width=2)
d.rectangle((20,31,44,55),fill=(100,59,43,255),outline=(55,39,32,255),width=2)
d.line((20,32,44,54),fill=(180,111,70,255),width=2)
d.line((44,32,20,54),fill=(180,111,70,255),width=2)
d.rectangle((9,27,15,34),fill=(224,191,131,255))
put(3,1,im)

# Shed / market / water pump / workshop variations.
im,d=cell(4,1)
poly(d,[(8,20),(32,5),(56,20),(56,52),(8,52)],(107,119,119,255),(49,57,58,255),2)
poly(d,[(4,21),(32,2),(60,21),(54,25),(32,10),(10,25)],(69,78,79,255),(39,45,46,255),2)
d.rectangle((22,31,42,53),fill=(70,55,42,255),outline=(42,36,31,255),width=2)
d.rectangle((12,27,19,37),fill=(120,164,168,255))
put(4,1,im)

im,d=cell(5,1)
poly(d,[(5,22),(32,5),(59,22),(56,53),(8,53)],(194,157,92,255),(70,51,36,255),2)
poly(d,[(2,22),(32,2),(62,22),(56,27),(32,11),(7,27)],(70,91,70,255),(44,55,45,255),2)
d.rectangle((24,32,40,54),fill=(76,55,37,255),outline=(45,38,29,255),width=2)
d.rectangle((10,29,19,40),fill=(104,152,157,255),outline=(59,48,37,255),width=2)
d.line((14,29,14,40),fill=(221,204,154,255),width=2)
put(5,1,im)

# Chicken.
im,d=cell(6,1)
d.ellipse((8,47,56,59),fill=(34,51,31,100))
d.ellipse((12,23,48,49),fill=(239,226,194,255),outline=(91,75,55,255),width=2)
d.ellipse((34,15,53,35),fill=(245,234,207,255),outline=(91,75,55,255),width=2)
d.ellipse((41,21,44,24),fill=(36,37,31,255))
poly(d,[(52,24),(62,28),(52,31)],(214,143,54,255),(105,70,38,255))
d.polygon([(39,13),(42,7),(46,13),(50,7),(51,16)],fill=(177,60,48,255))
d.line((25,47,23,56),fill=(192,131,52,255),width=3)
d.line((39,47,41,56),fill=(192,131,52,255),width=3)
put(6,1,im)

# Cow.
im,d=cell(7,1)
d.ellipse((3,48,61,61),fill=(34,51,31,100))
d.rounded_rectangle((7,21,49,48),radius=8,fill=(229,222,204,255),outline=(74,66,57,255),width=2)
d.ellipse((39,18,59,40),fill=(230,222,204,255),outline=(74,66,57,255),width=2)
d.ellipse((43,26,47,30),fill=(38,36,33,255))
d.ellipse((54,30,57,34),fill=(52,43,38,255))
d.ellipse((39,15,45,23),fill=(184,139,132,255),outline=(85,60,55,255))
d.ellipse((52,15,58,23),fill=(184,139,132,255),outline=(85,60,55,255))
d.ellipse((12,23,26,37),fill=(68,59,54,255))
d.ellipse((29,31,41,44),fill=(68,59,54,255))
for x0 in (15,39):
    d.rectangle((x0,43,x0+5,57),fill=(226,219,201,255),outline=(77,67,57,255))
d.rectangle((5,26,10,44),fill=(83,65,49,255))
put(7,1,im)

# Player frames (idle, left foot, right foot).
def player(x,y,step):
    im,d=cell(x,y)
    d.ellipse((9,53,55,62),fill=(28,44,31,110))
    # boots and trousers
    left_y = 48 + (4 if step==1 else 0)
    right_y = 48 + (4 if step==2 else 0)
    d.rectangle((21,left_y,29,58),fill=(53,53,55,255),outline=(30,32,33,255))
    d.rectangle((35,right_y,43,58),fill=(53,53,55,255),outline=(30,32,33,255))
    d.rectangle((19,left_y+7,30,left_y+10),fill=(116,77,49,255))
    d.rectangle((34,right_y+7,45,right_y+10),fill=(116,77,49,255))
    # tunic, arms and hands
    poly(d,[(19,27),(44,27),(48,48),(16,48)],(48,104,121,255),(31,54,61,255),2)
    d.rectangle((13,31,19,45),fill=(190,137,96,255),outline=(73,53,43,255))
    d.rectangle((44,31,50,45),fill=(190,137,96,255),outline=(73,53,43,255))
    # backpack
    d.rectangle((12,31,18,43),fill=(133,85,47,255),outline=(66,47,33,255))
    d.rectangle((13,34,17,36),fill=(198,148,72,255))
    # head and hair
    d.ellipse((21,10,43,32),fill=(198,145,105,255),outline=(77,53,41,255),width=2)
    d.rectangle((21,10,42,17),fill=(66,49,38,255))
    d.rectangle((24,18,27,20),fill=(38,37,32,255))
    d.rectangle((37,18,40,20),fill=(38,37,32,255))
    # cap
    d.rectangle((18,8,46,13),fill=(185,143,68,255),outline=(83,61,38,255))
    d.rectangle((23,4,41,9),fill=(202,161,81,255),outline=(83,61,38,255))
    d.line((20,25,42,25),fill=(157,88,71,255),width=2)
    put(x,y,im)
player(0,2,0); player(1,2,1); player(2,2,2)

# Pickup truck.
im,d=cell(3,2)
d.ellipse((5,45,59,60),fill=(26,39,30,130))
d.rounded_rectangle((8,21,57,48),radius=4,fill=(74,119,143,255),outline=(31,48,57,255),width=2)
d.rectangle((8,17,32,39),fill=(84,137,157,255),outline=(31,48,57,255),width=2)
d.polygon([(11,19),(28,19),(28,31),(11,31)],fill=(151,190,193,255))
d.rectangle((34,25,53,41),fill=(164,128,78,255),outline=(49,46,39,255),width=2)
d.line((36,28,51,28),fill=(215,177,110,255),width=2)
for x0 in (13,43):
    d.ellipse((11 if x0==13 else 41,41,23 if x0==13 else 53,55),fill=(34,37,38,255),outline=(13,16,17,255),width=2)
    d.ellipse((15 if x0==13 else 45,45,19 if x0==13 else 49,51),fill=(135,139,132,255))
d.rectangle((5,36,10,41),fill=(223,196,112,255))
put(3,2,im)

# Fence segment.
im,d=cell(4,2)
d.ellipse((4,48,60,59),fill=(32,52,32,90))
for x0 in (9,29,49):
    d.rectangle((x0,13,x0+5,54),fill=(124,83,49,255),outline=(66,47,33,255))
    d.rectangle((x0+1,15,x0+2,49),fill=(169,121,69,255))
d.rectangle((7,22,56,28),fill=(163,119,69,255),outline=(73,51,34,255))
d.rectangle((7,38,56,44),fill=(143,99,57,255),outline=(73,51,34,255))
put(4,2,im)

# Flower patch.
im,d=cell(5,2)
d.ellipse((4,49,60,60),fill=(35,56,32,100))
for px,py,col in [(13,30,(239,199,92,255)),(30,20,(223,133,112,255)),(47,32,(225,220,184,255)),(24,43,(194,125,179,255)),(43,47,(241,195,81,255))]:
    d.line((px,py+4,px,py+17),fill=(51,113,54,255),width=2)
    d.ellipse((px-5,py-5,px+5,py+5),fill=col,outline=(87,66,43,255))
    d.ellipse((px-1,py-1,px+1,py+1),fill=(255,237,164,255))
put(5,2,im)

# Rock.
im,d=cell(6,2)
d.ellipse((3,44,61,60),fill=(31,49,34,100))
poly(d,[(7,44),(12,25),(24,16),(42,19),(55,34),(57,48),(43,55),(18,54)],(113,119,113,255),(53,61,57,255),2)
poly(d,[(13,36),(21,23),(35,20),(29,33)],(162,168,153,255))
d.line((16,44,42,45),fill=(83,91,85,255),width=2)
put(6,2,im)

# Bush.
im,d=cell(7,2)
d.ellipse((3,47,61,59),fill=(34,54,32,100))
for box,col in [((5,26,31,52),(46,106,52,255)),((22,17,50,49),(57,128,60,255)),((37,28,60,52),(41,95,48,255))]:
    d.ellipse(box,fill=col,outline=(30,69,39,255),width=2)
for px,py in [(18,34),(38,29),(49,40)]:
    d.ellipse((px,py,px+4,py+4),fill=(195,67,55,255))
put(7,2,im)

# Additional detail sprites: watering can, basket, well, windmill, bridge, sign.
im,d=cell(0,3)
d.polygon([(14,25),(43,25),(40,48),(18,48)],fill=(119,139,145,255),outline=(43,57,61,255))
d.arc((19,15,41,38),180,360,fill=(63,81,84,255),width=4)
d.line((42,29,57,18),fill=(157,173,169,255),width=4)
d.ellipse((53,14,60,20),fill=(110,170,196,255))
put(0,3,im)
im,d=cell(1,3)
d.ellipse((9,35,55,57),fill=(160,107,55,255),outline=(71,48,31,255),width=2)
d.arc((18,17,47,51),180,360,fill=(100,65,37,255),width=4)
for yy in (42,48):
    d.arc((12,yy-5,52,yy+7),0,180,fill=(207,158,88,255),width=2)
put(1,3,im)
im,d=cell(2,3)
d.ellipse((8,25,56,55),fill=(116,111,92,255),outline=(52,53,47,255),width=2)
d.rectangle((13,22,51,35),fill=(139,126,96,255),outline=(52,53,47,255),width=2)
d.ellipse((19,30,45,47),fill=(49,91,108,255))
d.line((32,3,32,24),fill=(91,64,43,255),width=3)
d.line((17,10,47,10),fill=(91,64,43,255),width=3)
put(2,3,im)
im,d=cell(3,3)
poly(d,[(26,18),(38,18),(40,53),(24,53)],(140,99,56,255),(61,48,34,255),2)
d.rectangle((27,12,37,22),fill=(176,137,80,255),outline=(69,54,36,255))
for a in range(4):
    import math
    cx,cy=32,14
    ex=int(cx+math.cos(a*math.pi/2)*25); ey=int(cy+math.sin(a*math.pi/2)*25)
    d.line((cx,cy,ex,ey),fill=(219,208,174,255),width=4)
d.ellipse((27,9,37,19),fill=(94,77,54,255))
put(3,3,im)
im,d=cell(4,3)
d.rectangle((4,37,60,54),fill=(85,118,144,255))
for x0 in (9,25,41,55):
    d.rectangle((x0,25,x0+4,58),fill=(128,91,54,255))
d.line((4,31,60,31),fill=(180,139,82,255),width=4)
put(4,3,im)
im,d=cell(5,3)
d.rectangle((6,19,58,54),fill=(123,77,47,255),outline=(59,43,32,255),width=2)
d.rectangle((11,24,53,34),fill=(197,155,83,255))
d.rectangle((13,38,51,49),fill=(85,132,144,255))
d.line((13,43,51,43),fill=(210,204,160,255),width=2)
put(5,3,im)

# Village elder and a farm dog, used for the first daily-routine NPC.
im,d=cell(6,3)
d.ellipse((8,54,56,62),fill=(28,44,31,110))
d.rectangle((22,43,30,58),fill=(57,53,49,255),outline=(31,31,30,255))
d.rectangle((36,43,44,58),fill=(57,53,49,255),outline=(31,31,30,255))
poly(d,[(17,27),(46,27),(49,49),(14,49)],(125,75,54,255),(53,40,34,255),2)
d.rectangle((11,31,18,45),fill=(195,151,111,255),outline=(75,54,40,255))
d.rectangle((45,31,52,45),fill=(195,151,111,255),outline=(75,54,40,255))
d.ellipse((20,9,44,33),fill=(205,160,119,255),outline=(77,53,40,255),width=2)
d.rectangle((20,9,44,16),fill=(220,215,196,255))
d.rectangle((18,5,46,11),fill=(72,91,67,255),outline=(42,56,41,255),width=2)
d.rectangle((23,17,26,19),fill=(39,37,32,255))
d.rectangle((37,17,40,19),fill=(39,37,32,255))
d.line((25,25,39,25),fill=(108,70,53,255),width=2)
d.line((25,28,39,28),fill=(239,224,202,255),width=2)
d.rectangle((13,32,19,43),fill=(135,90,52,255),outline=(67,48,32,255))
d.rectangle((14,35,18,37),fill=(216,173,88,255))
put(6,3,im)

im,d=cell(7,3)
d.ellipse((4,48,60,61),fill=(28,44,31,110))
d.ellipse((12,22,50,48),fill=(170,118,73,255),outline=(65,47,34,255),width=2)
d.ellipse((37,15,56,36),fill=(180,128,80,255),outline=(65,47,34,255),width=2)
d.polygon([(39,19),(37,5),(47,14)],fill=(94,63,45,255),outline=(55,41,32,255))
d.polygon([(51,17),(60,8),(57,25)],fill=(94,63,45,255),outline=(55,41,32,255))
d.ellipse((45,22,48,25),fill=(30,29,27,255))
d.ellipse((53,27,60,33),fill=(76,49,36,255))
d.ellipse((25,28,35,38),fill=(225,208,177,255))
for x0 in (19,40):
    d.rectangle((x0,42,x0+5,57),fill=(151,102,64,255),outline=(65,47,34,255))
d.line((13,29,4,22),fill=(130,88,57,255),width=4)
put(7,3,im)

out = Path("Abadi_Godot_Project/assets/generated/abadi_world_atlas.png")
out.parent.mkdir(parents=True, exist_ok=True)
atlas.save(out, optimize=True)
print(f"Generated original ABADI pixel-art atlas: {out} ({out.stat().st_size} bytes)")
