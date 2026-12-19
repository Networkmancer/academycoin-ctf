"""Build both handouts from the included Markdown subset with ReportLab 4.
One section per page, separated by --- on a line of its own. Each paragraph
is a single source line. Supports headings, tables, callouts, code, links
and local Markdown images. Use one image on a line
for a full-width shot, two for a pair. The optional HTML comment sets the
width in points of an image next to its caption, e.g. <!-- width=320 -->.
"""
from html import escape
from pathlib import Path
import re
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import Paragraph
from reportlab.lib.utils import ImageReader
from functools import lru_cache

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
NAVY, TEAL, MUTED, GOLD = '#112841', '#00685E', '#40566D', '#F8C254'
WIDTH, HEIGHT, LEFT = 612, 792, 45
W = WIDTH - 2*LEFT
for font, filename in [('Body','LiberationSans-Regular'),('Heavy','LiberationSans-Bold'),
                       ('Code','LiberationMono-Regular'),('Strong','LiberationMono-Bold')]:
    candidates = list(Path('/usr/share/fonts').rglob(filename+'.ttf'))
    if not candidates:
        raise RuntimeError('Install Liberation Sans and Liberation Mono for guide builds.')
    pdfmetrics.registerFont(TTFont(font, str(candidates[0])))
pdfmetrics.registerFontFamily('Body', normal='Body', bold='Heavy')

def inline(s, size):
    s = escape(s, quote=False)
    s = re.sub(r'\*\*(.+?)\*\*', r'<b>\1</b>', s)
    s = re.sub(r'`([^`]+)`', rf'<font name="Code" size="{size*.9}" color="{TEAL}">\1</font>',s)
    return re.sub(r'\[([^]]+)\]\(([^)]+)\)',rf'<a href="\2" color="{TEAL}"><u>\1</u></a>',s)

TERMINAL = {'server','port-check','install','spin-log','directory','hidden','sequence',
            'wallet-edit','rates','receipt','reset','reset-all'}

@lru_cache(maxsize=None)
def aspect(source):
    w,h = ImageReader(str(source)).getSize()
    return h / w

def blocks(section):
    it = iter(section.splitlines())
    for line in it:
        if line.startswith('```'):
            yield 'code', list(iter(lambda: next(it),'```'))
        elif line.startswith('|'):
            rows = [line]
            for ln in it:
                if not ln.strip():
                    break
                rows.append(ln)
            yield 'table', [[cell.strip() for cell in row.strip('|').split('|')]
                            for row in rows[:1]+rows[2:]]
        elif line.startswith('!['):
            images = re.findall(r'!\[([^]]*)\]\(([^)]+)\)',line)
            width = re.search(r'<!-- width=(\d+) -->',line)
            if len(images) not in (1,2) or (width and len(images)>1):
                raise ValueError(line)
            yield 'images', (images, int(width[1]) if width else None)
        elif line.startswith('## '):
            yield 'h2', line[3:]
        elif line.startswith('# '):
            yield 'h1', line[2:]
        elif line.startswith('> **Open a second terminal** / '):
            yield 'warning',line.split(' / ',1)[1]
        elif line.startswith('> '):
            yield 'call', line[2:].replace(' / ', '  |  ')
        elif line:
            yield 'p', line

def render(role):
    teacher = role == 'Instructor'
    name = 'AcademyCoin-'+role+'-Guide'
    parts = (HERE/(name+'.md')).read_text(encoding='utf8').strip().split('\n---\n')
    pdf = ROOT/('guides' if teacher else 'docs')/(name+'.pdf')
    c = Canvas(str(pdf),pagesize=(WIDTH,HEIGHT),invariant=True)
    c.setTitle('AcademyCoin | '+parts[0].splitlines()[0][2:])
    c.setAuthor('AcademyCoin')
    def text(x,y,string,font='Body',size=11,color=NAVY,right=False):
        c.setFillColor(HexColor(color))
        c.setFont(font,size)
        (c.drawRightString if right else c.drawString)(x,y,string)
    def rect(x,y,w,h,color):
        c.setFillColor(HexColor(color))
        c.rect(x,y,w,h,stroke=0,fill=1)
    def layout(data,pt,gap,paint):
        def para(s,width,size,face='Body',color=NAVY):
            style=ParagraphStyle('lab',fontName=face,fontSize=size,leading=size*1.36,
                                 textColor=HexColor(color),spaceAfter=0)
            p=Paragraph(inline(s,size),style)
            p.wrap(width,800)
            return p
        y=HEIGHT-71
        for kind,value in data:
            if kind=='h1':
                size=min(29, W*1.0/pdfmetrics.stringWidth(value,'Heavy',1))
                if paint: text(LEFT,y-size,value,'Heavy',size)
                y-=size+gap+4
            if kind=='h2':
                y-=gap*.58+15
                if paint: text(LEFT,y,value,'Heavy',15,TEAL)
                y-=gap*.7+2
            if kind=='warning':
                p=para(value,W-42,12.3,color='#502B16')
                h=p.height+52
                y-=h
                if paint:
                    rect(LEFT,y,W,h,'#FFF1D6')
                    rect(LEFT,y,5,h,'#C14B0F')
                    text(LEFT+19,y+h-27,'Open a second terminal','Heavy',19,'#8A2F0C')
                    p.drawOn(c,LEFT+19,y+14)
                y-=gap
            if kind in ('p','call'):
                call=kind=='call'
                pad=10 if call else 0
                p=para(value,W-pad*2.6,pt)
                y-=p.height+2*pad
                if paint:
                    if call:
                        rect(LEFT,y,W,p.height+2*pad,'#FFF5D9')
                        rect(LEFT,y,3,p.height+2*pad,GOLD)
                    p.drawOn(c,LEFT+pad*1.3,y+pad)
                y-=gap
            if kind=='code':
                h=pt*1.29*len(value)+15
                y-=h
                if paint:
                    rect(LEFT,y,W,h,'#EBF5F2')
                    rect(LEFT,y,3,h,TEAL)
                    for i,line in enumerate(value):
                        assert pdfmetrics.stringWidth(line,'Code',pt*.94)<W-23
                        text(LEFT+12,y+h-7-pt-i*pt*1.29,line,'Code',pt*.94)
                y-=gap
            if kind=='images':
                images, column = value
                width = column or (W if len(images)==1 else (W-12)/2)
                if images[0][1].split('/')[-1] in ('scripted-spins.png','wallet-result.png','payout.png'):
                    width = 440
                if images[0][1].endswith('/complete.png'):
                    width=467
                x, extent = LEFT+((W-width)/2 if len(images)==1 and not column else 0), 0
                for caption, relpath in images:
                    path = (HERE/relpath).resolve()
                    if path.parent != ROOT/'screenshots':
                        raise ValueError(path)
                    pad = 6 if path.stem in TERMINAL else 0
                    h = (width-2*pad)*aspect(path)+2*pad
                    if paint:
                        if pad:
                            rect(x,y-h,width,h,'#111E33')
                        c.drawImage(ImageReader(str(path)),x+pad,y-h+pad,width-2*pad,h-2*pad)
                    if column:
                        p = para(caption, W-width-18, max(pt*.935,10.1),color=MUTED)
                        height = max(h, p.height+13)
                        if paint:
                            rect(x+width+17,y-3,25,2.5,GOLD)
                            p.drawOn(c,x+width+17,y-11-p.height)
                    else:
                        p = para(caption,width-10,10.1,color=MUTED)
                        height = h+6+p.height
                        if paint:
                            rect(x,y-h-6-p.height,2.5,p.height,GOLD)
                            p.drawOn(c,x+9,y-height)
                    extent = max(extent,height)
                    x += width+12
                y -= extent+gap+2
            if kind=='table':
                widths={2:[.304,.696],3:[.105,.426,.469],4:[.17,.12,.12,.59]}[len(value[0])]
                for i,row in enumerate(value):
                    pad=min(8,gap*.55)
                    ps=[para(s,W*widths[j]-17,pt*.932 if i else pt*.89,
                             'Body' if i else 'Heavy',NAVY if i else '#FFFFFF')
                        for j,s in enumerate(row)]
                    h=max(p.height for p in ps)+2*pad
                    y-=h
                    if paint:
                        rect(LEFT,y,W,h,NAVY if not i else ('#EEF3F6' if i%2 else '#F9FAFC'))
                        rect(LEFT,y,W,.45,'#CBD8E1')
                        x=LEFT
                        for f,p in zip(widths,ps):
                            p.drawOn(c,x+8,y+h-pad-p.height)
                            x+=W*f
                y-=gap
        return y+gap

    for i,section in enumerate(parts,1):
        data=list(blocks(section.strip()))
        label=data[0][1]
        if not teacher:
            safe={'downloads','port-check','server','game-panel','welcome','directory','hints','reset','reset-all'}
            for kind,value in data:
                if kind=='images' and any(Path(rel).stem not in safe for _,rel in value[0]):
                    raise ValueError('Review the student image for spoilers before allowing it.')
        c.bookmarkPage(str(i))
        c.addOutlineEntry(label,str(i))
        cx,cy=LEFT+12,HEIGHT-41
        for r,ink in [(12,NAVY),(10,GOLD),(8.6,NAVY)]:
            c.setFillColor(HexColor(ink))
            c.circle(cx,cy,r,fill=1,stroke=0)
        text(cx-4,cy-4,'A','Heavy',11,GOLD)
        text(LEFT+31,cy-4,'ACADEMYCOIN','Heavy',13,NAVY)
        text(LEFT+138,cy-3,'/  V3','Strong',9,TEAL)
        text(WIDTH-LEFT,cy-3,('INSTRUCTOR   /   SPOILERS' if teacher else 'STUDENT   /   INVESTIGATION'),
             'Strong',9.5,'#8D4218' if teacher else TEAL,True)
        rect(LEFT,730,W,1.1,NAVY)
        rect(LEFT,730,66,2.4,GOLD)
        rect(LEFT,48,W,.7,'#A4B4BF')
        text(LEFT,30,'LINUX   /   NETWORKING                                  LOCAL LAB     127.0.0.1:7777','Strong',8.6,MUTED)
        text(WIDTH-LEFT,30,f'{i:02}   /   {len(parts):02}','Strong',9,TEAL,True)
        for pt,gap in [(12,12),(11.8,11.5),(11.6,11),(11.4,10.5),(11.2,10),(11,9.5),(10.9,9)]:
            if layout(data,pt,gap,False)>=73:
                break
        else:
            raise ValueError(f'Shorten page {label} by {73-layout(data,pt,gap,False):.0f} points')
        # Distribute spare room between blocks while keeping type legible.
        while gap < 16 and layout(data,pt,gap+.25,False)>=78:
            gap+=.25
        end=layout(data,pt,gap,True)
        print(role,i,pt,round(end),label)
        c.showPage()
    c.save()

if __name__=='__main__':
    for audience in ['Student','Instructor']:
        render(audience)
