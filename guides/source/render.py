"""Make all three Letter handouts with Python 3.9+, ReportLab 4 and Liberation fonts.

One Markdown paragraph per line. Each page begins with an H1 and a lead,
and --- separates pages. A pair comment gives the left width in points,
then next and end delimit the two columns. Images with bold alt text show
that text as a caption. An optional width comment sets the image size.
"""
from functools import lru_cache
from html import escape
from pathlib import Path
import re

from reportlab.lib.colors import HexColor
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.utils import ImageReader
from reportlab.pdfbase import pdfmetrics as fonts
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas
from reportlab.platypus import Paragraph

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BASE = 'https://networkmancer.github.io/academycoin-ctf/'
REPO = 'https://github.com/Networkmancer/academycoin-ctf'
NAVY = '#0C1C35'
INK = '#172C45'
TEXT = '#1D3348'
TEAL = '#006D63'
BLUE = '#134A7F'
PALE = '#EAF4F3'
GOLD = '#FFC654'
MUTED = '#445E73'
WHITE = '#FFFFFF'
L, W, H = 42, 528, 792
labels = {
    'Student-Guide': ('Investor welcome package','INVESTOR RELATIONS', 'docs'),
    'Troubleshooting': ('Troubleshooting guide','TECHNICAL SUPPORT', 'docs'),
    'Instructor-Guide': ('Instructor guide','INSTRUCTOR ONLY   /   ANSWERS','guides'),
}
for alias, f in [('Body','Sans-Regular'),('Heavy','Sans-Bold'),('Slant','Sans-BoldItalic'),
                 ('Code','Mono-Regular'),('BoldCode','Mono-Bold')]:
    files = sorted(Path('/usr/share/fonts').rglob('Liberation'+f+'.ttf'))
    if not files:
        raise ValueError('Install Liberation Sans and Mono.')
    fonts.registerFont(TTFont(alias,str(files[0])))
fonts.registerFontFamily('Body',normal='Body',bold='Heavy',italic='Slant',boldItalic='Slant')

def inline(s,pt):
    s=escape(s,quote=False)
    s=re.sub(r'\*\*(.+?)\*\*',r'<b>\1</b>',s)
    s=re.sub(r'`([^`]+)`',rf'<font name="Code" size="{pt*.91:.2f}" color="{TEAL}">\1</font>',s)
    return re.sub(r'\[([^]]+)\]\(([^)]+)\)',rf'<a href="\2" color="{TEAL}"><u>\1</u></a>',s)

@lru_cache(None)
def para(s,w,pt,color=TEXT,leading=1.36):
    style=ParagraphStyle('body',fontName='Body',fontSize=pt,leading=leading*pt,
                         textColor=HexColor(color),splitLongWords=0)
    p=Paragraph(inline(s,pt),style)
    p.wrap(w,800)
    return p

@lru_cache(None)
def picture(path):
    im=ImageReader(str(path))
    x,y=im.getSize()
    return im,y/x

def blocks(lines):
    lines=iter(lines)
    for line in lines:
        if not line.strip():
            continue
        if line.startswith('<!-- pair'):
            left=list(iter(lambda:next(lines),'<!-- next -->'))
            right=list(iter(lambda:next(lines),'<!-- end -->'))
            yield 'pair',(int(line.split()[2]),list(blocks(left)),list(blocks(right)))
        elif line.startswith('```'):
            yield 'code',list(iter(lambda:next(lines),'```'))
        elif line.startswith('## '):
            yield 'title',line[3:]
        elif line.startswith('- '):
            yield 'bullet',line[2:]
        elif line.startswith('> '):
            match=re.fullmatch(r'> \*\*(.+?)\*\* / (.*)',line)
            yield ('warning', match.groups()) if match else ('quote',line[2:])
        elif line.startswith('|'):
            rows=[line]
            for row in lines:
                if not row.strip():break
                rows.append(row)
            yield 'table',[[v.strip() for v in row.strip('|').split('|')] for row in rows[:1]+rows[2:]]
        elif line.startswith('!['):
            caption,rel=re.match(r'!\[([^]]+)\]\(([^)]+)\)',line).groups()
            path=(HERE/rel).resolve()
            if path.parent != ROOT/'screenshots':
                raise ValueError(path)
            width=re.search(r'width=(\d+)',line)
            yield 'image',(path, int(width[1]) if width else None,caption if '**' in caption else None)
        else:
            yield 'text',line

def generate(role):
    label,tag,where=labels[role]
    name='AcademyCoin-'+role
    pages=(HERE/(name+'.md')).read_text(encoding='utf8').strip().split('\n---\n')
    path=ROOT/where/(name+'.pdf')
    c=Canvas(str(path),pagesize=(612,H),invariant=1,pageCompression=1,lang='en-US')
    c.setTitle('AcademyCoin 4.0 | '+label)
    c.setAuthor('AcademyCoin')
    c.setSubject('Linux and networking classroom activity')
    c.showOutline()
    student=role.startswith('Student')
    support=role.startswith('Trouble')
    accent=BLUE if support else TEAL

    # Coordinates below use a top-left origin.
    def fill(col):c.setFillColor(HexColor(col))
    def rect(x,y,w,h,col,r=0):
        fill(col)
        c.roundRect(x,H-y-h,w,h,r,stroke=0,fill=1)
    def text(x,y,s,f='Body',pt=11,color=INK,align='left'):
        fill(color)
        c.setFont(f,pt)
        {'left':c.drawString,'right':c.drawRightString,'center':c.drawCentredString}[align](x,H-y,s)
    def disk(x,y,r,col):
        fill(col)
        c.circle(x,H-y,r,fill=1,stroke=0)
    def ring(x,y,r,col,weight=1):
        c.setLineWidth(weight)
        c.setStrokeColor(HexColor(col))
        c.circle(x,H-y,r,fill=0,stroke=1)
    def mark(x,y):
        disk(x,y,13,NAVY)
        for radius,col in [(11.5,GOLD),(9,'#AA8146')]:
            ring(x,y,radius,col,1 if radius>10 else .4)
        text(x-.4,y+4,'A','Slant',12,GOLD,'center')
        rect(x-4.5,y+5.3,9,.65,GOLD)
    def chrome(i,title,lead):
        c.bookmarkPage(str(i))
        if support:
            # Match the heading links in the Markdown support guide.
            c.bookmarkPage(re.sub(r'[^a-z0-9 -]', '', title.lower()).replace(' ', '-'))
        c.addOutlineEntry(title,str(i))
        if student:
            rect(0,0,612,158,NAVY)
            c.saveState()
            shape=c.beginPath()
            shape.rect(0,H-158,612,158)
            c.clipPath(shape,stroke=0)
            for r in [55,59,82,86,124,157,164]:
                ring(560,2,r,'#213954',1.1)
            c.restoreState()
            rect(0,155,612,3,GOLD)
            mark(L+13,29)
            text(L+35,34,'ACADEMYCOIN','Heavy',13,WHITE)
            text(570,33,'NEW INVESTOR WELCOME PACKAGE','BoldCode',10,'#8BEBCE','right')
            title=title.upper()
            pt=min(37,525/fonts.stringWidth(title,'Slant',1))
            text(L-1,81,title,'Slant',pt,GOLD)
            p=para(lead,524,12.8,'#F2F6FC',1.32)
            if p.height>52:raise ValueError('Shorten the student introduction')
            p.drawOn(c,L,H-96-p.height)
            start=177
        else:
            rect(0,0,612,5,accent)
            mark(L+13,34)
            text(L+34,38,'ACADEMYCOIN','Heavy',12.4,NAVY)
            text(L+138,38,'/  V4.0','BoldCode',9.5,accent)
            text(570,38,tag,'BoldCode',10,accent if support else '#934010','right')
            rect(L,56,W,1,'#BCCBD6')
            rect(L,55,67,3,GOLD)
            finding=lead.startswith('Finding ')
            x=L
            if finding:
                x+=63
                rect(L,73,49,49,NAVY,8)
                text(L+24.5,106,lead[8:10],'Heavy',23,GOLD,'center')
                lead=lead.split(' /  ')[-1]
            pt=min(29.5,(570-x)/fonts.stringWidth(title,'Heavy',1))
            text(x,97,title,'Heavy',pt,NAVY)
            if finding:
                text(x,119,lead,'Heavy',12,accent)
                start=139
            else:
                p=para(lead,W,12.1,MUTED)
                p.drawOn(c,L,H-109-p.height)
                start=125+p.height
        rect(L,746,W,.8,'#B8C8D4')
        foot='ACADEMYCOIN   /   '+label.upper()
        text(L,762,foot,'BoldCode',8.6,accent)
        text(L,776,'github.com/Networkmancer/academycoin-ctf','Code',8.8,MUTED)
        c.linkURL(REPO,(L,12,L+218,26),relative=0,thickness=0)
        text(570,769,f'V4.0    /    {i:02} OF {len(pages):02}','BoldCode',9.2,NAVY,'right')
        return start

    def layout(parts,x,y,w,pt,gap,draw=False):
        prev=None
        for k,v in parts:
            if prev:
                y+=gap*(.50 if prev=='title' else .58 if k==prev=='bullet' else 1.15 if k=='title' else 1)
            prev=k
            if k=='pair':
                a,A,B=v
                b=w-a-18
                h1=layout(A,x,0,a,pt,gap*.72)
                h2=layout(B,x+a+18,0,b,pt,gap*.72)
                height=max(h1,h2)
                if draw:
                    layout(A,x,y+(height-h1)/2,a,pt,gap*.72,True)
                    layout(B,x+a+18,y+(height-h2)/2,b,pt,gap*.72,True)
                y+=height
            elif k=='title':
                number=re.match(r'^(\d\d)  (.*)',v)
                caption=number[2] if number else v
                titlept=min(pt+4.4,(w-31*bool(number))/fonts.stringWidth(caption,'Heavy',1))
                if draw:
                    if number:
                        rect(x,y,24,21,NAVY if student else accent,4)
                        text(x+12,y+14.3,number[1],'BoldCode',11,GOLD if student else WHITE,'center')
                    text(x+31*bool(number),y+15.5,caption,'Heavy',titlept,INK if student else accent)
                y+=21
            elif k in ('text','bullet'):
                dx=19 if k=='bullet' else 0
                p=para(v,w-dx,pt)
                if draw:
                    if dx:disk(x+6,y+pt*.56,2.4,accent)
                    p.drawOn(c,x+dx,H-y-p.height)
                y+=p.height
            elif k=='code':
                size=min(pt*.955,(w-23)/max(fonts.stringWidth(line,'Code',1) for line in v))
                if size<9.1:raise ValueError(v)
                h=len(v)*size*1.35+17
                if draw:
                    rect(x,y,w,h,PALE if not support else '#EDF3FA',4)
                    rect(x,y,2.7,h,accent)
                    for j,line in enumerate(v):
                        text(x+11,y+7.3+size+j*size*1.35,line,'Code',size,NAVY)
                y+=h
            elif k=='image':
                path,width,caption=v
                if student and path.stem not in {'downloads','install','start','jackpot','directory','game-panel','play','jackpot-reels','hints'}:
                    raise ValueError('Review student image for spoilers')
                width=width or w
                pad=6 if path.stem in {'port-check','server','directory','hidden','curl','busy','overwrite','reset-all','reset','spin-log','history','flag','install','sequence','wallet-edit','rates','duplicate','hints'} else 0
                image,ratio=picture(path)
                image_height=ratio*(width-pad*2)
                # Show the three request rows in the networking example.
                # The original terminal capture stays intact in screenshots/.
                request_rows=path.stem=='spin-log'
                height=image_height*(.20 if request_rows else 1)+pad*2
                offset=x+(w-width)/2
                if draw:
                    if pad:rect(offset,y,width,height,'#111E33',4)
                    if request_rows:
                        c.saveState()
                        frame=c.beginPath()
                        frame.rect(offset+pad,H-y-height+pad,width-2*pad,height-2*pad)
                        c.clipPath(frame,stroke=0)
                    c.drawImage(image,offset+pad,H-y-height+pad,width-2*pad,image_height,mask='auto')
                    if request_rows:
                        c.restoreState()
                    if student and path.stem=='downloads':
                        c.linkURL(BASE,(offset,H-y-height,offset+width,H-y),thickness=0)
                y+=height
                if caption:
                    y+=5
                    p=para(caption,width-10,10.1,MUTED,1.25)
                    if draw:
                        rect(offset,y+.5,2.2,p.height,GOLD)
                        p.drawOn(c,offset+8,H-y-p.height)
                    y+=p.height
            elif k=='warning':
                head,comment=v
                p=para(comment,w-34,pt,'#493314',1.27)
                h=p.height+43
                if draw:
                    rect(x,y,w,h,'#FFF1CF',5)
                    rect(x,y,4,h,'#C16A0D')
                    text(x+15,y+21,head,'Heavy',15.5,'#73330B')
                    p.drawOn(c,x+15,H-y-28-p.height)
                y+=h
            elif k=='quote':
                p=para('**'+v+'**',w-38,pt+2,WHITE,1.24)
                h=p.height+24
                if draw:
                    rect(x,y,w,h,NAVY,5)
                    rect(x,y,4,h,GOLD)
                    p.drawOn(c,x+17,H-y-12-p.height)
                y+=h
            elif k=='table':
                left=429 if v[0][1]=='Points' else 162 if v[0][0]=='Command' else 156
                widths=[left,w-left]
                for j,row in enumerate(v):
                    pp=[para(('**'+a+'**' if not j else a),sz-20,pt*.93,WHITE if not j else TEXT,1.28) for a,sz in zip(row,widths)]
                    h=max(item.height for item in pp)+pt+2
                    if draw:
                        rect(x,y,w,h, NAVY if not j else '#EDF3F7' if j%2 else '#F7F9FB')
                        for item,dx in zip(pp,[0,left]):
                            item.drawOn(c,x+dx+10,H-y-(h+item.height)/2)
                    y+=h
            else:raise ValueError(k)
        return y

    for i,section in enumerate(pages,1):
        title,lead,body=section.strip().split('\n\n',2)
        title=title.removeprefix('# ')
        y=chrome(i,title,lead)
        parts=list(blocks(body.splitlines()))
        for sz in range(124,104,-1):
            pt=sz/10
            gap=10 if pt>11.4 else 8.8
            if layout(parts,L,y,W,pt,gap)<=729:
                break
        else:
            raise ValueError(f'Page too long: {title}, ends at {layout(parts,L,y,W,pt,gap):.0f}')
        while gap<21 and layout(parts,L,y,W,pt,gap+.25)<=726:
            gap+=.25
        end=layout(parts,L,y,W,pt,gap,True)
        print(name,i,pt,round(gap,2),round(end),title)
        c.showPage()
    c.save()

if __name__=='__main__':
    for key in labels:
        generate(key)
