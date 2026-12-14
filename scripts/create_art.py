from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
import math, random

OUT = Path(__file__).resolve().parents[1] / 'assets' / 'images'
OUT.mkdir(parents=True, exist_ok=True)
W,H=960,720

products = [
    ('hoverchoc', (220,239,232), (28,129,119), 'pod'),
    ('silver_lining', (235,237,241), (166,177,190), 'cloud'),
    ('big_night_out', (250,231,224), (133,47,65), 'orb'),
    ('giraffe_macaroon', (250,239,218), (190,137,69), 'macaron'),
    ('forty_second_sweet', (247,232,238), (183,63,105), 'ribbon'),
    ('hair_repair_eclair', (249,237,213), (190,139,65), 'eclair'),
    ('acacia_mint', (231,242,226), (87,135,94), 'mint'),
    ('wonka_bar', (238,225,213), (91,49,39), 'bar'),
]

def mix(a,b,t): return tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3))

def draw_star(draw, cx, cy, r, fill):
    pts=[]
    for i in range(10):
        a=-math.pi/2+i*math.pi/5
        rr=r if i%2==0 else r*.42
        pts.append((cx+math.cos(a)*rr, cy+math.sin(a)*rr))
    draw.polygon(pts, fill=fill)

for idx,(slug,bg,accent,kind) in enumerate(products):
    im=Image.new('RGB',(W,H),bg)
    px=im.load()
    top=mix(bg,(255,255,255),.34); bottom=mix(bg,(225,210,194),.12)
    for y in range(H):
        t=y/(H-1)
        c=mix(top,bottom,t)
        for x in range(W): px[x,y]=c
    # delicate decorative halo
    halo=Image.new('RGBA',(W,H),(0,0,0,0)); hd=ImageDraw.Draw(halo)
    hd.ellipse((220,65,740,585), fill=(*accent,22))
    halo=halo.filter(ImageFilter.GaussianBlur(35)); im=Image.alpha_composite(im.convert('RGBA'),halo)
    d=ImageDraw.Draw(im)
    light=mix(accent,(255,255,255),.55); dark=mix(accent,(38,22,18),.52)
    # confetti dots and stars
    random.seed(idx+10)
    for _ in range(26):
        x=random.randint(45,915); y=random.randint(45,670); r=random.randint(2,6)
        d.ellipse((x-r,y-r,x+r,y+r), fill=(*accent,45))
    for x,y,r in [(140,150,16),(810,160,11),(790,590,14),(170,565,10)]:
        draw_star(d,x,y,r,(*light,125))
    # cast shadow
    shadow=Image.new('RGBA',(W,H),(0,0,0,0)); sd=ImageDraw.Draw(shadow)
    sd.ellipse((275,500,695,600), fill=(47,29,24,62))
    shadow=shadow.filter(ImageFilter.GaussianBlur(24)); im=Image.alpha_composite(im,shadow); d=ImageDraw.Draw(im)
    if kind=='pod':
        d.ellipse((270,195,690,540), fill=(*dark,255))
        d.ellipse((292,180,670,515), fill=(*accent,255), outline=(*light,255), width=14)
        d.ellipse((362,248,600,455), fill=(*light,255))
        d.ellipse((395,278,570,430), fill=(105,57,41,255))
        d.ellipse((418,300,545,410), fill=(235,171,107,255))
        for x,y in [(335,260),(612,315),(343,410),(607,420)]:
            d.ellipse((x-26,y-26,x+26,y+26), fill=(*dark,255), outline=(*light,255), width=7)
        for x,y in [(340,225),(630,255),(315,460),(620,470)]: d.ellipse((x-9,y-9,x+9,y+9), fill=(245,120,140,255))
    elif kind=='cloud':
        # silver cloud cluster
        for x,y,r in [(390,360,125),(500,290,150),(610,375,120),(480,430,130),(580,455,95)]:
            d.ellipse((x-r,y-r,x+r,y+r), fill=(173,184,194,255), outline=(235,239,243,255), width=8)
        d.polygon([(305,355),(395,355),(465,300),(520,345),(610,340),(680,385),(595,405),(500,390),(410,420)], fill=(180,190,200,255))
        d.line((360,365,470,365,525,315,580,370,670,370), fill=(242,214,130,255), width=28, joint='curve')
        d.line((470,365,525,315,580,370), fill=(255,236,177,255), width=9, joint='curve')
        for x,y in [(390,290),(555,245),(630,420)]: d.ellipse((x-8,y-8,x+8,y+8), fill=(255,255,255,200))
    elif kind=='orb':
        d.ellipse((275,180,685,560), fill=(*dark,255), outline=(251,221,179,255), width=16)
        d.ellipse((300,160,660,525), fill=(*accent,255), outline=(255,239,221,255), width=12)
        d.ellipse((365,225,595,460), fill=(235,190,131,255), outline=(255,247,231,255), width=12)
        d.ellipse((405,265,555,420), fill=(103,49,48,255), outline=(255,222,170,255), width=8)
        d.polygon([(480,270),(535,360),(480,430),(425,360)], fill=(247,225,190,255), outline=(255,247,225,255))
        d.ellipse((445,325,515,395), fill=(173,91,77,255))
    elif kind=='macaron':
        d.ellipse((300,170,665,535), fill=(135,77,48,255), outline=(255,247,225,255), width=18)
        d.ellipse((320,190,645,515), fill=(230,190,132,255), outline=(248,222,179,255), width=10)
        # giraffe blotches
        spots=[(395,285,45),(520,270,52),(455,385,55),(565,405,37),(355,425,28),(535,470,25)]
        for x,y,r in spots: d.ellipse((x-r,y-r*.75,x+r,y+r*.75), fill=(125,75,42,255))
        # little ears
        d.ellipse((340,150,430,255), fill=(228,178,106,255), outline=(255,237,205,255), width=8)
        d.ellipse((535,150,625,255), fill=(228,178,106,255), outline=(255,237,205,255), width=8)
        d.ellipse((370,225,595,460), outline=(255,246,225,160), width=9)
    elif kind=='ribbon':
        d.rounded_rectangle((260,250,700,480), radius=90, fill=(*dark,255), outline=(255,240,229,255), width=12)
        d.rounded_rectangle((280,220,680,455), radius=85, fill=(*accent,255), outline=(*light,255), width=14)
        d.polygon([(310,250),(475,330),(645,245),(600,420),(475,365),(350,430)], fill=(244,197,135,255), outline=(255,241,220,255))
        d.line((335,270,475,337,625,267), fill=(255,255,255,220), width=13)
        d.line((355,410,475,350,585,410), fill=(255,232,242,220), width=9)
    elif kind=='eclair':
        d.rounded_rectangle((245,295,715,470), radius=85, fill=(94,48,36,255), outline=(255,241,216,255), width=12)
        d.rounded_rectangle((265,265,695,430), radius=78, fill=(236,194,121,255), outline=(255,235,194,255), width=12)
        # dark chocolate hair flourish
        d.arc((365,180,650,380), 190, 350, fill=(64,38,30,255), width=38)
        d.arc((395,185,645,365), 205, 340, fill=(110,68,49,255), width=13)
        for x in range(360,630,42): d.ellipse((x,325+(x%3)*9,x+8,333+(x%3)*9), fill=(255,243,220,190))
    elif kind=='mint':
        d.ellipse((250,230,710,500), fill=(64,106,74,255), outline=(255,249,226,255), width=14)
        d.ellipse((270,205,690,470), fill=(190,220,176,255), outline=(255,255,244,255), width=12)
        d.ellipse((330,250,630,430), fill=(105,161,111,255), outline=(226,245,216,255), width=8)
        # mint leaf shapes
        for x,y,ang in [(400,335,0),(505,300,1),(535,370,0)]:
            d.ellipse((x-70,y-25,x+70,y+25), fill=(225,245,218,255), outline=(255,255,245,255), width=5)
            d.line((x-55,y,x+55,y), fill=(96,151,105,255), width=6)
        for x,y in [(360,275),(620,350),(455,415)]: d.ellipse((x-8,y-8,x+8,y+8), fill=(255,255,255,210))
    elif kind=='bar':
        d.rounded_rectangle((250,210,710,520), radius=42, fill=(55,30,24,255), outline=(239,207,157,255), width=16)
        d.rounded_rectangle((278,235,682,490), radius=28, fill=(105,58,43,255), outline=(174,124,83,255), width=8)
        for row in range(2):
            for col in range(4):
                x=302+col*92; y=260+row*110
                d.rounded_rectangle((x,y,x+78,y+92), radius=15, fill=(90,47,36,255), outline=(183,133,91,255), width=5)
                d.line((x+12,y+16,x+58,y+16), fill=(157,112,76,255), width=5)
                d.arc((x+17,y+22,x+60,y+70), 180, 315, fill=(201,162,111,255), width=4)
    # top highlight sparkle and tiny gold lines
    d.arc((100,85,850,680), 195, 335, fill=(*light,95), width=5)
    d.ellipse((760,250,775,265), fill=(255,236,184,180))
    im.convert('RGB').save(OUT/f'{slug}.png', quality=94, optimize=True)
print('Created', len(products), 'art assets in', OUT)
