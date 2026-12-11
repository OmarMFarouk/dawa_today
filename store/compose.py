from PIL import Image, ImageDraw, ImageFont, ImageFilter
import arabic_reshaper
from bidi.algorithm import get_display
R='../assets/fonts/'
W,H=1080,1920
def grad(w,h,c1,c2):
    g=Image.new('RGB',(w,h));px=g.load()
    for y in range(h):
        for x in range(w):
            t=(x/w*.4+y/h*.6)
            px[x,y]=tuple(int(c1[i]+(c2[i]-c1[i])*t) for i in range(3))
    return g
def ar(t): return get_display(arabic_reshaper.reshape(t))
SETS={
 'en':[('home','Every Egyptian drug,\nin one search'),('search','Instant results,\neven offline'),('details','Price, change and\ncheaper options'),('tools','Scan prescriptions\nand barcodes'),('settings','English and Arabic,\nlight and dark')],
 'ar':[('home','كل دواء مصري\nفي بحث واحد'),('search','نتائج فورية\nحتى بدون إنترنت'),('details','السعر والتغيّر\nوبدائل أرخص'),('tools','امسح الروشتة\nوالباركود'),('settings','عربي وإنجليزي\nفاتح وداكن')],
}
FILES={'home':'3_home','search':'4_search','details':'5_details','tools':'6_tools','settings':'7_settings'}
os=__import__('os');os.makedirs('out',exist_ok=True)
for lang,items in SETS.items():
    font=ImageFont.truetype(R+'jakarta/static/PlusJakartaSans-ExtraBold.ttf',74) if lang=='en' else ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',78)
    for n,(k,head) in enumerate(items,1):
        im=grad(W,H,(0,119,255),(0,89,198)).convert('RGBA')
        ov=Image.new('RGBA',(W,H),(0,0,0,0));d=ImageDraw.Draw(ov)
        d.ellipse((760,-200,1260,300),fill=(255,255,255,24));d.ellipse((-200,1500,300,2000),fill=(255,255,255,18))
        im.alpha_composite(ov)
        shot=Image.open(f'shots/{lang}_{FILES[k]}.png').convert('RGB')
        sw=860;sh=int(shot.height*sw/shot.width);shot=shot.resize((sw,sh),Image.LANCZOS)
        mask=Image.new('L',(sw,sh),0);ImageDraw.Draw(mask).rounded_rectangle((0,0,sw,sh),70,fill=255)
        px,py=(W-sw)//2,360
        sh_im=Image.new('RGBA',(W,H),(0,0,0,0));ImageDraw.Draw(sh_im).rounded_rectangle((px,py+24,px+sw,py+sh+24),70,fill=(0,20,70,110))
        im.alpha_composite(sh_im.filter(ImageFilter.GaussianBlur(26)))
        phone=Image.new('RGBA',(sw,sh));phone.paste(shot,(0,0));phone.putalpha(mask)
        # bezel
        bz=Image.new('RGBA',(sw+24,sh+24),(255,255,255,255));bm=Image.new('L',(sw+24,sh+24),0);ImageDraw.Draw(bm).rounded_rectangle((0,0,sw+23,sh+23),82,fill=255);bz.putalpha(bm)
        im.alpha_composite(bz,(px-12,py-12));im.alpha_composite(phone,(px,py))
        d=ImageDraw.Draw(im)
        lines=head.split('\n')
        for i,t in enumerate(lines):
            if lang=='ar':
                t=ar(t);w=d.textlength(t,font=font);x=(W-w)/2
            else:
                w=d.textlength(t,font=font);x=(W-w)/2
            d.text((x,90+i*105),t,font=font,fill='white')
        im.convert('RGB').save(f'out/{lang}_shot{n}.png')
print('ok')
