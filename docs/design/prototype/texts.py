import json,re
R='/tmp/hd/ar/'
def had(f,k):
    for h in json.load(open(R+f+'.json'))['hadiths']:
        if str(h.get('arabicnumber') or h['hadithnumber'])==k: return re.sub(r'\s+',' ',re.sub('[\u200e\u200f\u202a-\u202e"“”]','',h['text']))
def bare(t):
    o=[];m=[]
    for i,c in enumerate(t):
        if '\u064b'<=c<='\u065f' or c in '\u0670\u0640': continue
        o.append({'أ':'ا','إ':'ا','آ':'ا','ٱ':'ا','ى':'ي'}.get(c,c)); m.append(i)
    return ''.join(o),m
def cut(t,a,b,inc=True):
    T0,m=bare(t); A,B=bare(a)[0],bare(b)[0]
    i=T0.index(A); j=T0.index(B,i); e=j+(len(B) if inc else 0)
    return t[m[i]:(m[e] if e<len(m) else len(t))].strip(' .،')
bu,mu='bukhari','muslim'
q={c['id']:c for c in json.load(open('/tmp/q/node_modules/quran-json/dist/quran.json'))}
Q=lambda s,a,b=None:[v['text'] for v in q[s]['verses'][a-1:(b or a)]]
pick=json.load(open(R+'pick.json'))['quran']
P=lambda s,a,b=None:[x['text'] for x in pick if x['chapter']==s and a<=x['verse']<=(b or a)]
T={}
t=had(mu,'591'); T['salam']=cut(t,'اللَّهُمَّ أَنْتَ السَّلاَمُ','وَالإِكْرَامِ'); T['ist']=cut(t,'أَسْتَغْفِرُ اللَّهَ','اللَّهَ')
t=had(mu,'597.01'); T['tahlil']=cut(t,'لاَ إِلَهَ إِلاَّ اللَّهُ','قَدِيرٌ')
t=had(mu,'2692'); T['bihamd']=cut(t,'سُبْحَانَ اللَّهِ','وَبِحَمْدِهِ')
t=had(bu,'6306'); T['sayyid']=cut(t,'اللَّهُمَّ أَنْتَ رَبِّي','إِلاَّ أَنْتَ، خَلَق',False)+' '+cut(t,'إِلاَّ أَنْتَ، خَلَقْتَنِي','الذُّنُوبَ إِلاَّ أَنْتَ')
t=had('tirmidhi','3388'); T['bism']=cut(t,'بِسْمِ اللَّهِ الَّذِي','الْعَلِيمُ')
t=had(mu,'2709.01'); T['kalimat']=cut(t,'أَعُوذُ بِكَلِمَاتِ','مَا خَلَقَ')
t=had(mu,'2723.02'); print(t[-900:]); T['ev_a']=cut(t,'أَمْسَيْنَا وَأَمْسَى','لاَ شَرِيكَ لَهُ'); T['ev_b']=cut(t,'لَهُ الْمُلْكُ وَلَهُ','فِي الْقَبْرِ'); T['mo']=cut(t,'أَصْبَحْنَا وَأَصْبَحَ','لِلَّهِ')
t=had(bu,'6324'); T['sleep']=cut(t,'بِاسْمِكَ اللَّهُمَّ','وَأَحْيَا'); T['wake']=cut(t,'الْحَمْدُ لِلَّهِ الَّذِي','النُّشُورُ')
T['kursi']=Q(2,255)[0]; T['baq']=' '.join(Q(2,285,286)); T['quls']=[' '.join(Q(s,1,9)) for s in (112,113,114)]
T['mulk']=Q(67,1,6); T['mulk_en']=P(67,1,6); T['kursi_en']=P(2,255)[0]; T['fatiha1']=Q(1,1)[0]
json.dump(T,open('/home/claude/canvas/app/texts.json','w'),ensure_ascii=False)
for k,v in T.items(): print(k,'=',v)
print(q[67]['name'],q[1])if 0 else None
