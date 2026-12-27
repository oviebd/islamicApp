import json,re,sys,math
sys.path.insert(0,'/home/claude/canvas/gen')
from g import star
from spec import S as SPEC,G as GROUPS
D=json.load(open('data.json')); TX=json.load(open('texts.json')); ST=json.load(open('/tmp/ast/s4.json'))
q={c['id']:c for c in json.load(open('/tmp/q/node_modules/quran-json/dist/quran.json'))}
P='/home/claude/canvas/project/'
NB='/_blob/7d44e35ec2753fc43b12b158e97243b8'; DB='/_blob/d4dde94b8e03ed1103d708f8707bb9fd'
lay=open('../gen/layl.py').read()
VARS=lay.split("VARS='''")[1].split("'''\nTOG")[0].replace("'''+NB+'''",NB).replace("'''+DB+'''",DB)
VARS=re.sub(r"\.scr,\.scr \*\{transition.*?\}\n",'',VARS).replace('--hill:#121A3E}','--hill:#121A3E;--m1:#2A2F57;--m2:#6E6247;--m3:#E9C877}').replace('--hill:#C9DCF0}','--hill:#C9DCF0;--m1:#FFF3D2;--m2:#F6D685;--m3:#E3A92C}')
VARS=VARS.replace('.n{opacity:var(--n)}.d{opacity:var(--d)}','.n{opacity:var(--n);transition:opacity .8s ease}.d{opacity:var(--d);transition:opacity .8s ease}')
CSS=VARS.strip()+'\n'+open('app.css').read().strip()+'\n@keyframes ca{from{opacity:0;transform:translateX(30px)}}@keyframes cb{from{opacity:0;transform:translateX(30px)}}.ca{animation:ca .45s cubic-bezier(.2,.8,.2,1) backwards}.cb{animation:cb .45s cubic-bezier(.2,.8,.2,1) backwards}'
TOG=lay.split("TOG='''")[1].split("'''\ndef rootdiv")[0]
svg=lambda p,w=20,sw=1.7:f'<svg aria-hidden="true" width="{w}" height="{w}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" style="flex:none">{p}</svg>'
IC={'bell':svg('<path d="M6 16V11a6 6 0 0 1 12 0v5l1.500 2h-15z"></path><path d="M10 21h4"></path>'),'back':svg('<path d="M15 5l-7 7 7 7"></path>',22,1.8),'left':svg('<path d="M15 5l-7 7 7 7"></path>',18),'go':svg('<path d="M9 5l7 7-7 7"></path>',18),'up':svg('<path d="M12 19V6M6 11l6-6 6 6"></path>'),'plus':svg('<path d="M12 5v14M5 12h14"></path>'),'minus':svg('<path d="M5 12h14"></path>'),'search':svg('<circle cx="11" cy="11" r="6"></circle><path d="M16 16l4 4"></path>'),'share':svg('<path d="M12 15V4M8 7l4-4 4 4M6 11H5v9h14v-9h-1"></path>'),'pin':svg('<path d="M12 21s7-6.200 7-11a7 7 0 1 0-14 0c0 4.800 7 11 7 11z"></path><circle cx="12" cy="10" r="2.500"></circle>')}
STAR='<path d="M15 1.500 19 6h5v5l4.500 4-4.500 4v5h-5l-4 4.500L11 24H6v-5l-4.500-4L6 11V6h5z"></path>'
def chk(w): return f'<svg aria-hidden="true" width="{w}" height="{w}" viewBox="0 0 30 30"><g stroke-width="1.400">{STAR}</g><path class="k" d="M10 15.300l3.500 3.500 6.500-7" fill="none" stroke="#1A1A2E" stroke-width="2.200" stroke-linecap="round" stroke-linejoin="round"></path></svg>'
sqs=''.join(f'<rect x="105" y="84" width="132" height="132" transform="rotate({r} 171 150)"></rect>' for r in (0,22.5,45,67.5))
sqB=''.join(f'<rect x="{171-a}" y="{131-a}" width="{2*a}" height="{2*a}" transform="rotate({r} 171 131)"></rect>' for a in (74,90) for r in (0,22.5,45,67.5))
draw=''
for j,(a,rs) in enumerate(((93,(0,45)),(105,(22.5,67.5)),(117,(0,45)))):
    for r in rs: draw+=f'<path d="M{171-a} {171-a}h{2*a}v{2*a}h-{2*a}z" transform="rotate({r} 171 171)" style="--len:{8*a};stroke-dasharray:{8*a};animation:draw 1.8s cubic-bezier(.4,0,.2,1) {.15+j*.28:.2f}s backwards;opacity:{.8-.22*j:.2f}"></path>'
beads=''.join(f'<circle cx="{17*math.sin(i*math.pi/5.5):.1f}" cy="{-17*math.cos(i*math.pi/5.5):.1f}" r="{3.6 if i else 4.6}"></circle>' for i in range(11))
gh='<span aria-hidden="true" style="aspect-ratio:1;border-radius:17px;background-color:var(--card);border:1px solid var(--line)"></span>'
DUSK='<svg aria-hidden="true" width="84" height="108" viewBox="0 0 84 108" style="flex:none;border-radius:14px"><defs><linearGradient id="dusk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1B2658"></stop><stop offset=".7" stop-color="#7C6C97"></stop><stop offset="1" stop-color="#F0B27A"></stop></linearGradient></defs><rect width="84" height="108" fill="url(#dusk)"></rect><path d="M0 -15A15 15 0 0 1 0 15A16.500 16.500 0 0 0 0 -15z" transform="translate(40 56) rotate(61)" fill="#FFF6DA"></path><path d="M0 92C20 84 50 92 84 86V108H0z" fill="#111838"></path></svg>'
h=''.join(open(f'screens{i}.html').read() for i in (1,2,3))
ids=re.findall(r'\[\[scr:(\w+)\]\]',h); assert sorted(ids)==sorted(s[0] for s in SPEC),set(ids)^set(s[0] for s in SPEC)
TABV={'today','calendar','quran','sets','week'}
def scr(m):
    i=m[1]; return f'<sc-if value="{{{{ on.{i} }}}}" hint-placeholder-val="{{{{ false }}}}"><main class="view {"tabv " if i in TABV else ""}{{{{ cl.{i} }}}}">'
h=re.sub(r'\[\[scr:(\w+)\]\]',scr,h).replace('[[/scr]]','</main></sc-if>')
h=re.sub(r'\[\[top:([^|\]]+)\|([^\]]+)\]\]',lambda m:f'<header class="f"><button class="ib" aria-label="Back" onClick="{{{{ back }}}}">[[ic:back]]</button><div class="f1"><h1 style="font-size:22px">{m[1]}</h1><div class="t13 s">{{{{ {m[2]} }}}}</div></div></header>',h)
h=re.sub(r'\[\[lock:(\w+)\]\]',lambda m:f'<div style="text-align:center;color:#FFFFFF;padding-top:22px"><div class="t16">{{{{ v.{m[1]}.date }}}}</div><div class="num" style="font-size:88px;line-height:1.05">{{{{ v.{m[1]}.clock }}}}</div></div>',h)
h=h.replace('[[ob]]','<div style="height:66px"></div>')
h=re.sub(r'\[\[for:([\w.]+) as (\w+) (\d+)\]\]',r'<sc-for list="{{ \1 }}" as="\2" hint-placeholder-count="\3">',h).replace('[[/for]]','</sc-for>')
h=re.sub(r'\[\[if:([\w.]+)\]\]',r'<sc-if value="{{ \1 }}" hint-placeholder-val="{{ false }}">',h).replace('[[/if]]','</sc-if>')
h=re.sub(r'\[\[ic:(\w+)\]\]',lambda m:IC[m[1]],h)
for k,v in {'tog':TOG,'star':STAR,'check':chk(30),'checkS':chk(22),'squares':sqs,'squaresB':sqB,'draw':draw,'beads':beads,'ghost4':gh*4,'ghost8':gh*8,'dusk':DUSK}.items(): h=h.replace(f'[[{k}]]',v)
assert '[[' not in h, re.findall(r'\[\[[^\]]*\]\]',h)
h=re.sub(r'(\d\.\d)00\b',r'\1',h)
# skies
import random; random.seed(11)
def dots(n,ok):
    o='';i=0
    while i<n:
        x,y=random.randint(6,384),random.randint(8,836)
        if not ok(x,y): continue
        i+=1; tw=f'class="tw" style="animation-delay:{random.random()*3:.1f}s" ' if i%4==0 else ''
        o+=f'<circle {tw}cx="{x}" cy="{y}" r="{random.choice([.8,1,1.2,1.4])}"></circle>'
    return o
edge=dots(26,lambda x,y:y<46 or x<17 or x>373); deepS=dots(30,lambda x,y:(y<46 or x<20 or x>370) or (150<y<560 and (x<46 or x>344)))
t=64;c=32;a=23
lat=f'<svg width="390" height="844" viewBox="0 0 390 844" style="display:block"><defs><pattern id="lt" width="64" height="64" patternUnits="userSpaceOnUse"><g fill="none" stroke="#FFFFFF" stroke-width="1.2"><rect x="9" y="9" width="46" height="46"></rect><rect x="9" y="9" width="46" height="46" transform="rotate(45 32 32)"></rect></g></pattern><radialGradient id="lm" gradientUnits="userSpaceOnUse" cx="330" cy="40" r="330"><stop offset="0" stop-color="#FFFFFF"></stop><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"></stop></radialGradient><mask id="lk"><rect width="390" height="844" fill="url(#lm)"></rect></mask></defs><rect width="390" height="844" fill="url(#lt)" mask="url(#lk)" opacity=".7"></rect></svg>'
L='position:absolute;inset:0;'
sky=f'''<div aria-hidden="true" class="n" style="{L}background:radial-gradient(130% 60% at 60% 12%,#2A3570,#0B1026)"><svg width="390" height="844" viewBox="0 0 390 844" style="display:block"><g fill="#F3F0E6">{edge}</g></svg></div>
<div aria-hidden="true" class="d" style="{L}background:linear-gradient(#B9D7F5,#D9E9F9 36%,#F1F6FC 62%)">{lat}</div>
<div aria-hidden="true" class="sm" style="{L}opacity:{{{{ deepO }}}};transition:opacity .7s ease"><div class="n" style="{L}background:radial-gradient(120% 80% at 50% 40%,#2C3878,#0B1026)"><svg width="390" height="844" viewBox="0 0 390 844" style="display:block"><g fill="#F3F0E6">{deepS}</g></svg></div><div class="d" style="{L}background:linear-gradient(#A6CBF1,#B4D3F2 45%,#BBD8F4 64%,#DCEAF9 84%,#EDF4FC)"></div></div>
<div aria-hidden="true" style="{L}opacity:{{{{ wallO }}}};transition:opacity .6s ease;background:radial-gradient(130% 80% at 50% 15%,#33417F,#0B1026)"><svg width="390" height="844" viewBox="0 0 390 844" style="display:block"><g fill="#F3F0E6">{deepS}</g></svg></div>'''
over=f'''<sc-if value="{{{{ obShow }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="f" style="position:absolute;left:24px;right:24px;top:54px;height:44px;gap:20px"><button class="ib" aria-label="Back" onClick="{{{{ back }}}}">{IC['back']}</button><svg aria-hidden="true" width="250" height="44" viewBox="0 0 250 44" style="opacity:{{{{ obArc }}}};overflow:visible"><path d="M6 40Q118 -16 230 40" fill="none" stroke-width="2" style="stroke:var(--ring)"></path><path d="M6 40Q118 -16 230 40" fill="none" stroke-width="3" stroke-linecap="round" style="stroke:var(--fill);stroke-dasharray:{{{{ obDash }}}} 900;transition:stroke-dasharray .8s cubic-bezier(.4,0,.2,1)"></path><circle r="9" fill="#F2AE2E" stroke="#FFFFFF" stroke-width="3" style="transform:{{{{ obT }}}};transition:transform .8s cubic-bezier(.4,0,.2,1)"></circle></svg></div></sc-if>
<nav aria-label="Main" class="tabs" style="transform:{{{{ showTabs }}}}"><sc-for list="{{{{ tabs }}}}" as="b" hint-placeholder-count="4"><button aria-current="{{{{ b.cur }}}}" onClick="{{{{ b.go }}}}"><svg aria-hidden="true" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="{{{{ b.d }}}}"></path></svg>{{{{ b.n }}}}</button></sc-for></nav>
<sc-if value="{{{{ hasToast }}}}" hint-placeholder-val="{{{{ false }}}}"><div role="status" style="position:absolute;left:0;right:0;bottom:98px;display:flex;justify-content:center;pointer-events:none;animation:rise .35s cubic-bezier(.2,.8,.2,1) backwards"><span class="t14 b" style="max-width:320px;padding:11px 18px;border-radius:22px;background-color:var(--ink);color:var(--bg);text-align:center">{{{{ toast }}}}</span></div></sc-if>
<sc-if value="{{{{ banner }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="f" style="position:absolute;left:12px;right:12px;top:14px;padding:12px;border-radius:26px;background-color:var(--sheet);border:1px solid var(--line);box-shadow:0 16px 40px rgba(11,16,38,.3);animation:drop .55s cubic-bezier(.2,.9,.2,1) backwards"><button class="f f1" style="border:0;background:none;padding:0;text-align:left;color:var(--ink)" onClick="{{{{ bannerGo }}}}"><span class="mn" aria-hidden="true" style="width:40px;height:40px;border-radius:50%;flex:none"></span><span class="f1"><span class="b" style="display:block">Tomorrow: White Day and Friday</span><span class="t13 m">{{{{ remD }}}}</span></span></button><button class="ib" aria-label="Dismiss" onClick="{{{{ bannerX }}}}">{svg('<path d="M7 7l10 10M17 7L7 17"></path>',18)}</button></div></sc-if>
<sc-if value="{{{{ sheet }}}}" hint-placeholder-val="{{{{ false }}}}"><div style="position:absolute;inset:0"><button aria-label="Close" onClick="{{{{ sheetX }}}}" style="position:absolute;inset:0;width:100%;height:100%;border:0;background-color:rgba(11,16,38,.55);animation:fade .3s ease backwards;transform:none"></button><section aria-label="Swap" style="position:absolute;left:0;right:0;bottom:0;padding:24px 24px 34px;border-radius:30px 30px 0 0;background-color:var(--sheet);animation:up .42s cubic-bezier(.2,.85,.2,1) backwards"><h2 style="font-size:24px">Which one rests?</h2><p class="s" style="margin-top:6px">You have three. {{{{ sheetN }}}} takes the place of the one you tap.</p><div class="col" style="gap:8px;margin-top:16px"><sc-for list="{{{{ sheetL }}}}" as="k" hint-placeholder-count="3"><button class="pick" onClick="{{{{ k.pick }}}}"><span class="f1"><span class="b" style="display:block">{{{{ k.n }}}}</span><span class="t13 m">{{{{ k.d }}}}</span></span></button></sc-for></div><button class="btn3" style="width:100%;margin-top:10px" onClick="{{{{ sheetX }}}}">Keep my three</button></section></div></sc-if>'''
body=f'<div class="scr {{{{ light }}}}">\n{sky}\n{h}\n{over}\n</div>'
# ---------- data
J=lambda x:json.dumps(x,ensure_ascii=False,separators=(',',':'))
src=re.search(r'ph=(\[.*?\])\nil=(\[.*?\])',lay,re.S)
am=lambda n,c,w,what,why,r,g,t,z=None,s=None:{k:v for k,v in dict(n=n,c=c,w=w,what=what,why=why,r=r,g=g,t=t,z=z,s=s).items() if v is not None}
AM={
'evening':am('Evening adhkar','Daily','After Asr, until Maghrib','Six short duas said in the evening.','Protection for the night, and words the Prophet ﷺ said each evening.',['Muslim 2723','Muslim 2692'],0,'20 minutes after Asr','evening'),
'morning':am('Morning adhkar','Daily','After Fajr','Five short duas said in the morning.','The day begins with remembrance.',['Muslim 2723','Bukhari 6306'],0,'20 minutes after Fajr','morning'),
'witr':am('Witr','Daily','After Isha, until Fajr','Make an odd-numbered prayer the last one of the night. Pray it before sleep if you may not wake.','The prayer that closes the night.',['Bukhari 998','Muslim 755'],0,'30 minutes after Isha'),
'tahajjud':am('Tahajjud','Daily','Night, best in the last third','Pray after sleeping, in pairs, then make dua.','The best prayer after the obligatory ones. Dua is answered in the last third of the night.',['Muslim 1163','Bukhari 1145'],0,'At the last third of the night'),
'duha':am('Duha','Daily','After sunrise, before Dhuhr','Pray at least two rakahs in the forenoon.','It counts as charity for every joint of the body.',['Muslim 720','Bukhari 1981'],0,'2 hours after sunrise'),
'rawatib':am('12 rakahs of sunnah','Daily','Around the five prayers','Pray 12 voluntary rakahs over the day and night.','A house in Paradise.',['Muslim 728'],0,'With each prayer',None,'12 rakahs'),
'after':am('Zikr after prayer','Daily','After each salam','Istighfar three times, a short dua, then the tasbih of 33.','Sins forgiven, even if they are like the foam of the sea.',['Muslim 591','Muslim 597'],0,'After each prayer','after'),
'sleep':am('Sleep adhkar','Daily','Before sleep','Ayat al-Kursi, the last verses of al-Baqarah, three surahs and tasbih.','A guard from Allah until morning.',['Bukhari 2311','Bukhari 5009'],0,'At bedtime','sleep'),
'monthu':am('Monday and Thursday fast','Weekly','Monday and Thursday','Fast on Monday and Thursday.','Deeds are presented on these days. The Prophet ﷺ was born on a Monday.',['Tirmidhi 747','Muslim 1162'],0,'The evening before, then suhoor',None,'Fasting'),
'friday':am('Friday bath and early arrival','Weekly','Friday, before Jumuah','Bathe, use perfume, go early and listen in silence.','Sins forgiven until the next Friday.',['Bukhari 883','Bukhari 881'],0,'Thursday night, then 2 hours before',None,'Friday bath'),
'salawat':am('More salawat on Friday','Weekly','All of Friday','Send more salawat.','It is presented to the Prophet ﷺ.',['Abu Dawud 1047'],2,'Friday morning',None,'Salawat'),
'hour':am('The hour of accepted dua','Weekly','Friday, the last hour before Maghrib','Make dua, and ask for what you need.','Allah gives what is asked in this hour.',['Bukhari 935','Abu Dawud 1048'],0,'1 hour before Maghrib on Friday',None,'Friday dua'),
'white':am('White Days fast','Monthly','13, 14 and 15 of each lunar month','Fast the three days when the moon is full.','Three days a month counts like fasting always.',['Tirmidhi 761','Bukhari 1979'],0,'The evening of the 12th, then suhoor',None,'White Days'),
'ashura':am('Ashura, with the 9th','Yearly','9 and 10 Muharram','Fast both days.','It expiates the past year.',['Muslim 1162','Muslim 1134'],0,'3 days before',None,'Ashura'),
'shaban':am('Fasting in Sha’ban','Yearly','Sha’ban, this month','Fast often in the month.','No month outside Ramadan had more of his ﷺ fasts.',['Bukhari 1969'],0,'1 Sha’ban',None,'Sha’ban'),
'ten':am('The last ten nights','Yearly','21 to 30 Ramadan','Pray more, wake the family, and seek the Night in the odd nights.','Past sins forgiven.',['Bukhari 2024','Bukhari 1901'],0,'Maghrib of each odd night',None,'Ten nights'),
'qdua':am('Dua of Laylat al-Qadr','Yearly','The last ten nights','Say the dua taught to Aishah, asking for pardon.','What the Prophet ﷺ told her to say.',['Tirmidhi 3513','Ibn Majah 3850'],2,'With the last ten nights',None,'Qadr dua'),
'shawwal':am('Six fasts of Shawwal','Yearly','Any six days after Eid','Fast six days in the month.','Like fasting all year.',['Muslim 1164'],0,'2 Shawwal, then weekly',None,'Shawwal'),
'dhul':am('First ten days of Dhul Hijjah','Yearly','1 to 10 Dhul Hijjah','Do more good deeds, and fast the first nine.','No days have better deeds.',['Bukhari 969','Abu Dawud 2438'],0,'3 days before',None,'Dhul Hijjah'),
'arafah':am('Day of Arafah fast','Yearly','9 Dhul Hijjah','Fast, if you are not on Hajj.','It expiates the year before and the year after.',['Muslim 1162'],0,'2 days before',None,'Arafah')}
z=lambda a,t,e,r,x:dict(a=a,t=t,e=e,r=r,x=x)
quls='\n'.join(TX['quls'])
QU=z(quls,'Al-Ikhlas, al-Falaq and an-Nas','Read all three surahs, then tap once.','Abu Dawud 5082',3)
SAY=z(TX['sayyid'],'Sayyid al-Istighfar','The best way to ask forgiveness: You are my Lord, You made me, I admit Your favour and my sin, so forgive me.','Bukhari 6306',1)
BIS=z(TX['bism'],'Bismillahilladhi la yadurru','In the name of Allah, with whose name nothing on earth or in heaven can harm.','Tirmidhi 3388',3)
BH=z(TX['bihamd'],'Subhan Allahi wa bihamdihi','Glory and praise belong to Allah.','Muslim 2692',100)
SA='سُبْحَانَ اللَّهِ';HA='الْحَمْدُ لِلَّهِ';AK='اللَّهُ أَكْبَرُ'
def tas(ref,last): return [z(SA,'Subhan Allah','Glory be to Allah.',ref,33),z(HA,'Alhamdu lillah','Praise be to Allah.',ref,33),z(AK,'Allahu akbar','Allah is the greatest.',ref,last)]
SETS={'after':dict(n='After prayer',w='Any prayer',s=[z(TX['ist'],'Astaghfirullah','I ask Allah to forgive me.','Muslim 591',3),z(TX['salam'],'Allahumma antas-salam','O Allah, You are Peace and peace comes from You. Blessed are You, Lord of majesty and honour.','Muslim 591',1)]+tas('Muslim 597',33)+[z(TX['tahlil'],'La ilaha illallahu wahdahu','No god but Allah, alone, without partner. His is the kingdom and the praise, and He can do all things.','Muslim 597',1)]),
'morning':dict(n='Morning adhkar',w='After Fajr',s=[z(TX['mo'],'Asbahna wa asbahal-mulku lillah','We have reached the morning, and the kingdom belongs to Allah.','Muslim 2723',1),SAY,QU,BIS,BH]),
'evening':dict(n='Evening adhkar',w='After Asr',s=[z(TX['ev_a']+' '+TX['ev_b'],'Amsayna wa amsal-mulku lillah','We have reached the evening, and the kingdom belongs to Allah. I ask You for the good of this night, and seek refuge from its harm, from laziness and from the grave.','Muslim 2723',1),SAY,QU,BIS,z(TX['kalimat'],'A’udhu bi kalimatillahit-tammat','I seek refuge in the perfect words of Allah from the evil of what He made.','Muslim 2709',1),BH]),
'sleep':dict(n='Sleep adhkar',w='After Isha',s=[z(TX['kursi'],'Ayat al-Kursi',TX['kursi_en'].replace('Allah! There','Allah! There')+'. Pickthall','Quran 2:255, Bukhari 2311',1),z(TX['baq'].replace(' لَا يُكَلِّفُ','\nلَا يُكَلِّفُ'),'The last two verses of al-Baqarah','Enough for you tonight.','Quran 2:285-286, Bukhari 5009',1),{**QU,'r':'Bukhari 5017'}]+tas('Bukhari 5362',34)+[z(TX['sleep'],'Bismika Allahumma amutu wa ahya','In Your name, O Allah, I die and I live.','Bukhari 6324',1)])}
SAL='اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ'
FREE=[['Subhan Allah',SA],['Alhamdu lillah',HA],['Allahu akbar',AK],['Astaghfirullah',TX['ist']],['Salawat',SAL]]
SUR=[[i,n,len(q[i]['verses']),q[i]['name']] for i,n in ((1,'Al-Fatiha'),(2,'Al-Baqarah'),(18,'Al-Kahf'),(36,'Ya-Sin'),(55,'Ar-Rahman'),(67,'Al-Mulk'),(112,'Al-Ikhlas'))]
circ=lambda x,y,r:f'M{x-r:g} {y:g}a{r:g} {r:g} 0 1 0 {2*r:g} 0a{r:g} {r:g} 0 1 0 -{2*r:g} 0'
ICD={'today':'M3 17h18M6 17a6 6 0 0 1 12 0M12 4v3M4.5 8.5l2 2M19.5 8.5l-2 2M8 21h8','calendar':'M20 14.5A8.5 8.5 0 1 1 11 3.5a6.8 6.800 0 0 0 9 11z','quran':'M12 6.5C10 5 7 4.500 3.500 4.800v13.700c3.500-.3 6.500.2 8.500 1.700 2-1.500 5-2 8.500-1.700V4.800C17 4.500 14 5 12 6.500zM12 6.500v13.700','sets':circ(12,4.5,2)+circ(6,7.5,2)+circ(18,7.5,2)+circ(5.5,14,2)+circ(18.5,14,2)+circ(12,18,2.2),'week':circ(12,8,4)+'M4.5 20.500a7.500 7.500 0 0 1 15 0'}
TXu={k:TX[k] for k in('bihamd','fatiha1','mulk','mulk_en')}; TXu['quls']=[TX['quls'][0]]
METH=['Moonsighting','Muslim World League','North America','Egypt','Karachi','Umm al-Qura']
const=f'''const B64='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_',B64T=(s,d,k)=>B64.indexOf(s[d*14+2*k])*64+B64.indexOf(s[d*14+2*k+1]);
const PT={J(D['PT'])},MO={J(D['MO'])},CT={J(D['C'])},ST={J(ST)},PH={src[1]},IL={src[2]};
const WDN=['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'],METH={J(METH)},SCH=['Hanafi','Maliki','Shafi\\u2019i','Hanbali','Not sure'],FIVE=['fajr','dhuhr','asr','maghrib','isha'],CAP={{fajr:'Fajr',sunrise:'Sunrise',dhuhr:'Dhuhr',asr:'Asr',maghrib:'Maghrib',isha:'Isha'}},TABS=['today','calendar','quran','sets','week'],LATER=['quran','reader','setup','hifz','map','pro'];
const GR=['Found in Bukhari or Muslim','Sound. The graders agree','Graders differ. Al-Albani calls it sound, Zubair Ali Zai calls it weak'],IC={J(ICD)};
const AM={J(AM)};
const SETS={J(SETS)},FREE={J(FREE)},SUR={J(SUR)},TX={J(TXu)};
'''
FT='family=Amiri&family=Figtree:wght@400;500;600&family=Marcellus'
def page(title,css,body,js,props,w,h,pre='',fonts=FT):
    return f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?{fonts}&display=swap">
<style>
body{{margin:0}}
a{{color:#7A4F08}}a:hover{{color:#17204A}}
button{{font:inherit;color:inherit;cursor:pointer}}
{css}
</style>
</helmet>
{body}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{json.dumps({**props,"$preview":{"width":w,"height":h}})}'>
{pre}class Component extends DCLogic {{
{js}
}}
</script>
</body>
</html>
'''
js=open('app.js').read().strip()
js=re.sub(r'\n\s*/\* ----.*?---- \*/','',js)
props={"start":{"editor":"enum","default":"welcome","options":[s[0] for s in SPEC]},"at":{"editor":None,"default":905}}
app=page('Sunnah app',CSS,body,js,props,390,844,const)
open(P+'App.dc.html','w').write(app); print('App',len(app))
# ---------- one thin artboard per screen
def wrap(i,title,at): return page(title,'','<div style="width:390px;height:844px;overflow:hidden"><dc-import name="App" start="%s" at="%d" hint-size="390px,844px"></dc-import></div>'%(i,at),'renderVals() { return {}; }',{},390,844)
names=[]
for s in SPEC:
    for K,at in (('Day',905),('Night',1230)):
        n=f"{K}-{s[0].capitalize()}"; 
        a2={'sets':(500,1110),'prayers':(905,1230),'voluntary':(620,1560),'fasting':(905,1230)}.get(s[0],(905,1230))[K=='Night']
        open(P+n+'.dc.html','w').write(wrap(s[0],f'{s[2]}, {K.lower()}',a2)); names.append(n)
print(len(names),'screen boards')
