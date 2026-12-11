from PIL import Image, ImageDraw, ImageFont
import arabic_reshaper
from bidi.algorithm import get_display
R='../assets/'
logo=Image.open(R+'images/logo.png').convert('RGBA')
def grad(w,h,c1,c2):
    g=Image.new('RGB',(w,h));px=g.load()
    for y in range(h):
        for x in range(w):
            t=(x/w+y/h)/2
            px[x,y]=tuple(int(c1[i]+(c2[i]-c1[i])*t) for i in range(3))
    return g
B1,B2=(0,119,255),(0,89,198)
# icon 512
ic=grad(512,512,B1,B2).convert('RGBA')
l=logo.resize((300,300),Image.LANCZOS);ic.alpha_composite(l,(106,106))
ic.convert('RGB').save('icon_512.png')
def ar(t): return get_display(arabic_reshaper.reshape(t))
def feature(lang):
    W,H=1024,500
    im=grad(W,H,B1,B2).convert('RGBA');d=ImageDraw.Draw(im)
    for cx,cy,r in((900,60,200),(980,470,150),(60,500,120)):
        ov=Image.new('RGBA',(W,H),(0,0,0,0));ImageDraw.Draw(ov).ellipse((cx-r,cy-r,cx+r,cy+r),fill=(255,255,255,22));im.alpha_composite(ov)
    if lang=='en':
        f=R+'fonts/jakarta/static/PlusJakartaSans-ExtraBold.ttf'
        try: ImageFont.truetype(f,10)
        except Exception: f=R+'fonts/jakarta/PlusJakartaSans-VariableFont_wght.ttf'
        T,S=ImageFont.truetype(f,64),ImageFont.truetype(f,30)
        lines=['Every drug.','Every price.','Cheaper options.'];sub='Egypt drug index - works offline'
        x=70
        for i,t in enumerate(lines): d.text((x,95+i*80),t,font=T,fill='white')
        d.text((x,355),sub,font=S,fill=(220,236,255))
        im.alpha_composite(logo.resize((200,200),Image.LANCZOS),(760,150))
    else:
        f='C:/Windows/Fonts/tahomabd.ttf'
        T,S=ImageFont.truetype(f,70),ImageFont.truetype(f,34)
        lines=['كل دواء.','كل سعر.','بدائل أرخص.'];sub='دليل أدوية مصر - يعمل بدون إنترنت'
        x=W-70
        for i,t in enumerate(lines):
            t=ar(t);w=d.textlength(t,font=T);d.text((x-w,85+i*85),t,font=T,fill='white')
        t=ar(sub);w=d.textlength(t,font=S);d.text((x-w,360),t,font=S,fill=(220,236,255))
        im.alpha_composite(logo.resize((200,200),Image.LANCZOS),(70,150))
    im.convert('RGB').save(f'feature_{lang}.png')
feature('en');feature('ar')
