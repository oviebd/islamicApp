constructor(props) {
super(props);
const s = (props && props.start) || 'welcome', p = this.preset(s);
this.state = { th: 'auto', t: Number((props && props.at) || 905), city: 0, meth: 0, sc: 2, asr: 0, adj: { fajr: 0, dhuhr: 0, asr: 0, maghrib: 0, isha: 0 }, jam: { fajr: 20, dhuhr: 15, asr: 15, maghrib: 5, isha: 15 }, three: ['monthu', 'evening', 'witr'], done: {}, corr: 0, alarm: false, lead: 45, rem: { fajr: 1, dhuhr: 1, asr: 1, maghrib: 1, isha: 1, evening: 1, eve: 1, morning: 1, hour: 1 }, pause: false, why: '', len: 0, dayRem: {}, cnt: { evening: { i: 2, n: 0 } }, a: 2, vib: true, later: LATER.includes(s) || !!(props && props.later), stack: p.stack, leaving: null, dir: 'tab', am: 'white', dd: 14, sel: 13, calV: 'm', mt: 210, on: false, topic: 'a', shT: 850, q: '', cat: 0, setK: 'evening', fr: { p: 0, n: 0, g: 0 }, perView: 'd', adjV: 'a', openV: 'tahajjud', loc: '', tcOpen: false, shakeN: 0, sheet: null, banner: false, toast: '', kind: '', note: '', sent: false, look: 0, rdT: true, rdP: -1, marks: { 3: 1 }, su: 0, pace: 3, days: [1, 1, 1, 1, 0, 1, 0], hp: 0, hw: 2, mp: 3, plan: 1, sel7: {}, tick: 0, ...p.st };
if (this.state.t >= 993) this.state.done = { monthu: true, ...this.state.done };
}
preset(s) {
const O = ['welcome', 'location', 'timecheck', 'school', 'pick', 'reminders'], i = O.indexOf(s), st = {};
if (i >= 0) return { stack: O.slice(0, i + 1), st };
const P = { prayers: ['today'], adjust: ['today', 'prayers'], voluntary: ['today', 'prayers'], fasting: ['today'], pause: ['week'], moon: ['today'], day: ['calendar'], amol: ['calendar', 'day'], schools: ['calendar', 'amol'], all: ['calendar'], counter: ['sets'], complete: ['sets'], free: ['sets'], myamols: ['week'], centre: ['week'], settings: ['week'], sources: ['week'], report: ['week', 'sources'], share: ['calendar', 'amol'], reader: ['quran'], setup: ['quran'], hifz: ['quran'], map: ['quran', 'hifz'], pro: ['week', 'settings'] };
if (s === 'counter') st.cnt = { evening: { i: 5, n: 33 } };
if (s === 'free') st.fr = { p: 0, n: 12, g: 0 };
if (s === 'complete') st.cnt = {};
return { stack: [...(P[s] || []), s], st };
}
componentDidMount() { this.tell(); }
componentWillUnmount() { [this.tm, this.iv, this.au, this.ts, this.bn, this.rd].forEach((x) => { clearTimeout(x); clearInterval(x); }); }
componentDidUpdate(pp) {
const c = this.props.cmd;
if (c && c.n !== this.cn) { this.cn = c.n; this.run(c); }
this.tell();
}
tell() { const s = this.state, k = this.top() + '|' + s.t + '|' + s.later + '|' + s.th; if (this.props && this.props.onState && k !== this.told) { this.told = k; this.props.onState({ id: this.top(), t: s.t, later: s.later, th: s.th }); } }
run(c) {
if (c.t !== undefined) this.setState({ t: c.t });
if (c.later !== undefined) this.setState({ later: c.later });
if (c.test) this.test();
if (c.go) { const p = this.preset(c.go), st = c.go === 'counter' || c.go === 'free' || c.go === 'complete' ? {} : p.st; if (LATER.includes(c.go)) st.later = true; this.nav(p.stack, TABS.includes(c.go) ? 'tab' : 'push', st); }
}
top() { const s = this.state.stack; return s[s.length - 1]; }
nav(stack, dir, st) {
const cur = this.top(), nx = stack[stack.length - 1];
clearTimeout(this.tm); clearInterval(this.iv); this.iv = null; clearInterval(this.rd); this.rd = null;
this.setState({ ...(st || {}), stack, dir, leaving: cur !== nx ? cur : null, on: false, rdP: -1, tick: this.state.tick + 1 });
this.tm = setTimeout(() => this.setState({ leaving: null }), 200);
}
go(id, st) { return () => this.nav([...this.state.stack, id], 'push', st); }
tab(id) { return () => this.nav([id], 'tab', id === 'week' ? {} : {}); }
back() { const s = this.state.stack; this.nav(s.length > 1 ? s.slice(0, -1) : ['today'], 'pop'); }
obNext(id) { return () => (this.state.stack[0] === 'welcome' ? this.nav([...this.state.stack, id], 'push') : this.back()); }
say(m) { clearTimeout(this.ts); this.setState({ toast: m }); this.ts = setTimeout(() => this.setState({ toast: '' }), 2400); }
test() { clearTimeout(this.bn); this.setState({ banner: true }); this.bn = setTimeout(() => this.setState({ banner: false }), 6000); }
buzz(n) { if (this.state.vib) { try { navigator.vibrate && navigator.vibrate(n); } catch (e) {} } }
f(m) { m = ((Math.round(m) % 1440) + 1440) % 1440; return String(Math.floor(m / 60)).padStart(2, '0') + ':' + String(m % 60).padStart(2, '0'); }
dur(m) { m = Math.max(0, Math.round(m)); const h = Math.floor(m / 60); return h ? h + 'h ' + String(m % 60).padStart(2, '0') + 'm' : m + ' min'; }
ix(d) { return Math.min(30, Math.max(1, d - this.state.corr)); }
pt(i, raw) {
const s = PT[this.state.city][this.state.meth], o = (Math.min(30, Math.max(1, i)) - 1) * 14, v = [], a = raw ? { fajr: 0, dhuhr: 0, asr: 0, maghrib: 0, isha: 0 } : this.state.adj;
for (let k = 0; k < 7; k++) v.push(B64.indexOf(s[o + 2 * k]) * 64 + B64.indexOf(s[o + 2 * k + 1]));
return { fajr: v[0] + a.fajr, sunrise: v[1], dhuhr: v[2] + a.dhuhr, asr: v[3 + this.state.asr] + a.asr, maghrib: v[5] + a.maghrib, isha: v[6] + a.isha };
}
dark(a, r, R) {
const w = a <= 180, k = Math.cos(a * Math.PI / 180), x = Math.max(0.1, Math.abs(k) * r).toFixed(2), s = k > 0 ? 1 : 0;
return 'M0 ' + -R + 'A' + R + ' ' + R + ' 0 0 ' + (w ? 0 : 1) + ' 0 ' + R + 'L0 ' + r + 'A' + x + ' ' + r + ' 0 0 ' + (w ? 1 - s : s) + ' 0 ' + -r + 'z';
}
day(d) {
const w = (((d + 4 - this.state.corr) % 7) + 7) % 7, white = d >= 13 && d <= 15, fast = w === 0 || w === 3, fri = w === 4, g = d + 8 - this.state.corr;
let title = 'Your three, nothing extra', sub = 'An ordinary day. Small and regular is the whole plan.';
if (white && fast) { title = WDN[w] + ' and White Day fast'; sub = 'One fast covers both. Suhoor is the only change to plan.'; }
else if (white && fri) { title = 'White Day fast and Friday'; sub = 'Fast, bathe, go early and send more salawat.'; }
else if (white) { title = 'White Day fast'; sub = 'The 13th, 14th and 15th of each lunar month.'; }
else if (fast) { title = WDN[w] + ' fast'; sub = 'Deeds are presented on Monday and Thursday.'; }
else if (fri) { title = 'Friday sunnahs'; sub = 'Bathe, go early, and make dua before Maghrib.'; }
return { d, w, white, fast, fri, title, sub, date: WDN[w] + ' ' + (g > 31 ? g - 31 + ' February' : g + ' January') };
}
name(id) { const i = this.day(13 + this.state.corr); return id === 'monthu' && i.white && i.fast ? i.w === 3 ? 'Thursday and White Day fast' : 'Monday and White Day fast' : AM[id].n; }
prog(k) { const c = this.state.cnt[k] || { i: 0, n: 0 }, l = SETS[k].s.length; return { i: Math.min(c.i, l), l, n: c.n, f: this.state.done[k] ? 1 : Math.min(1, (c.i + c.n / (SETS[k].s[c.i] ? SETS[k].s[c.i].x : 1)) / l) }; }
openSet(k) { return () => { const c = this.state.cnt[k]; if (this.state.done[k] || !c || c.i >= SETS[k].s.length) this.setState((s) => ({ cnt: { ...s.cnt, [k]: { i: 0, n: 0 } } })); this.nav([...this.state.stack, 'counter'], 'push', { setK: k }); }; }
openAm(id) { return AM[id].z ? this.openSet(AM[id].z) : this.go('amol', { am: id }); }
tick(id) { return () => { if (this.state.pause && !AM[id].z) return this.say('Resting. End the pause to mark this.'); this.buzz(12); this.setState((s) => ({ done: { ...s.done, [id]: !s.done[id] } })); }; }
addAm(id) {
const th = this.state.three;
if (th.includes(id)) { this.setState({ three: th.filter((x) => x !== id) }); return this.say('Taken out of your three'); }
if (th.length < 3) { this.setState({ three: [...th, id] }); return this.say('Added to your three'); }
this.setState({ sheet: id });
}
now() {
const s = this.state, T = s.t, D = this.pt(13), N = this.pt(14), day = (T >= D.sunrise && T < D.maghrib) || T >= 1440 + N.sunrise;
return { T, D, N, F2: 1440 + N.fajr, L3: D.maghrib + (1440 + N.fajr - D.maghrib) * 2 / 3, mode: s.th === 'auto' ? (day ? 'day' : 'night') : s.th, hj: (T >= D.maghrib ? 14 : 13) + s.corr, up: day };
}
nextEv(z) {
const { T, D, F2 } = z, p = this.state.pause;
if (T < D.fajr) return [p ? 'Fajr in' : 'Suhoor ends in', D.fajr - T, 'Fajr', D.fajr];
if (T < D.sunrise) return ['Sunrise in', D.sunrise - T, 'Sunrise', D.sunrise];
if (T < D.dhuhr) return ['Dhuhr in', D.dhuhr - T, 'Dhuhr', D.dhuhr];
if (T < D.asr) return ['Asr in', D.asr - T, 'Asr', D.asr];
if (T < D.maghrib) return [p ? 'Maghrib in' : 'Iftar in', D.maghrib - T, 'Maghrib', D.maghrib];
if (T < D.isha) return ['Isha in', D.isha - T, 'Isha', D.isha];
return [p ? 'Fajr in' : 'Suhoor ends in', F2 - T, 'Fajr', F2];
}
subOf(id, z) {
const { T, D, N, L3, F2 } = z, a = AM[id];
if (this.state.pause && !a.z) return 'Resting while you are paused';
if (id === 'monthu') return this.state.done.monthu ? 'Kept today, both days counted' : T < D.fajr ? 'Suhoor ends ' + this.f(D.fajr) : 'One fast, both days counted';
if (id === 'evening' || id === 'morning') { const p = this.prog(id), st = id === 'evening' ? D.asr : D.fajr; return this.state.done[id] ? 'Said for today' : T < st ? 'Opens at ' + this.f(st) : p.i ? p.i + ' of ' + p.l + ' said, carry on' : p.l + ' short duas, open now'; }
if (id === 'witr') return this.state.done.witr ? 'Prayed. Sleep well' : T < D.isha ? 'After Isha at ' + this.f(D.isha) + ', before you sleep' : 'Isha has passed. Pray it before you sleep';
if (id === 'tahajjud') return 'Last third from ' + this.f(L3);
if (id === 'duha') return 'From sunrise ' + this.f(D.sunrise) + ' until before ' + this.f(D.dhuhr);
return a.w;
}
/* ---- first open ---- */
s_welcome() { return { next: this.obNext('location') }; }
s_location() {
const s = this.state, q = s.loc.trim().toLowerCase(), list = CT.map((c, i) => ({ n: c[0], k: c[1], on: s.city === i, t: this.f(B64.indexOf(PT[i][s.meth][12 * 14 + 10]) * 64 + B64.indexOf(PT[i][s.meth][12 * 14 + 11])), pick: () => this.setState({ city: i }) })).filter((c) => c.n.toLowerCase().includes(q) || c.k.toLowerCase().includes(q));
return { q: s.loc, type: (e) => this.setState({ loc: e.target.value }), list, none: !list.length, locText: s.finding ? 'Finding you' : s.found ? 'You are in London' : 'Use my location', locate: () => { this.setState({ finding: true }); setTimeout(() => this.setState({ finding: false, found: true, city: 0, loc: '' }), 900); }, next: this.obNext('timecheck') };
}
meths() { return METH.map((n, i) => ({ n, on: this.state.meth === i, pick: () => this.setState({ meth: i }) })); }
s_timecheck() { const D = this.pt(13), s = this.state; return { city: CT[s.city][0], rows: FIVE.map((k, i) => ({ n: CAP[k], t: this.f(D[k]), bt: i ? '1px solid var(--line)' : '0' })), open: s.tcOpen, shut: !s.tcOpen, more: () => this.setState({ tcOpen: true }), meths: this.meths(), next: this.obNext('school') }; }
s_school() { const s = this.state; return { list: SCH.map((n, i) => ({ n, d: i === 0 ? 'Later Asr' : i === 4 ? 'We show all four views equally' : 'Earlier Asr', on: s.sc === i, pick: () => this.setState({ sc: i, asr: i === 0 ? 1 : 0 }) })), asr: this.f(this.pt(13).asr), next: this.obNext('pick') }; }
s_pick() {
const s = this.state, n = s.three.length;
return { shake: s.shakeN ? (s.shakeN % 2 ? 'shake .4s ease' : 'shake .401s ease') : 'none', msg: s.shakeN && n === 3 ? 'Three is plenty. Drop one to change.' : n + ' of 3 chosen', pips: [0, 1, 2].map((i) => ({ f: i < n ? 'var(--fill)' : 'transparent' })), cta: n ? 'Continue' : 'Skip for now',
list: ['evening', 'witr', 'monthu', 'white', 'duha', 'tahajjud'].map((id) => ({ n: AM[id].n, d: AM[id].w, on: s.three.includes(id), pick: () => (s.three.includes(id) ? this.setState({ three: s.three.filter((x) => x !== id), shakeN: 0 }) : n < 3 ? this.setState({ three: [...s.three, id], shakeN: 0 }) : this.setState({ shakeN: s.shakeN + 1 })) })), next: this.obNext('reminders') };
}
sw(k) { return { on: !!this.state.rem[k], pick: () => this.setState((s) => ({ rem: { ...s.rem, [k]: !s.rem[k] } })) }; }
allP() { const r = this.state.rem, on = FIVE.some((k) => r[k]); return { on, pick: () => this.setState((s) => ({ rem: { ...s.rem, ...Object.fromEntries(FIVE.map((k) => [k, !on])) } })) }; }
s_reminders() { const end = () => this.nav(['today'], 'tab'); return { list: [{ n: 'The evening before', d: 'Fasts, White Days, Friday, special nights', ...this.sw('eve') }, { n: 'Prayer times', d: 'At each prayer', ...this.allP() }, { n: 'Morning and evening zikr', d: 'After Fajr and after Asr', ...this.sw('evening') }], next: end, skip: end }; }
/* ---- today ---- */
s_today(z) {
const s = this.state, { T, D, N, F2, L3, hj, mode } = z, e = this.nextEv(z), P = (m, R) => { const a = (m - 720) / 4 * Math.PI / 180; return [171 + R * Math.sin(a), 150 - R * Math.cos(a)]; }, arc = (a, b) => { const p = P(a, 112), q = P(b, 112); return 'M' + p.map((v) => v.toFixed(1)).join(' ') + 'A112 112 0 ' + ((b - a) / 4 > 180 ? 1 : 0) + ' 1 ' + q.map((v) => v.toFixed(1)).join(' '); }, len = (m) => (Math.max(0, m) / 1440 * 703.7).toFixed(1);
const raw = [['Fajr', D.fajr, T >= D.fajr && T < D.isha], ['Dhuhr', D.dhuhr, T >= D.dhuhr], ['Asr', D.asr, T >= D.asr], ['Maghrib', D.maghrib, T >= D.maghrib], ['Isha', D.isha, T >= D.isha], ['Last third', L3, T >= L3]];
const pts = raw.map(([n, m, past]) => { const p = P(m, 112), l = P(m, n === 'Last third' ? 126 : 130), nx = n === e[2]; return { n, x: p[0].toFixed(1), y: p[1].toFixed(1), lx: l[0].toFixed(1), ly: (l[1] + 4).toFixed(1), a: l[0] > 188 ? 'start' : l[0] < 154 ? 'end' : 'middle', r: nx ? 7 : 5, f: past && !nx ? 'var(--fill)' : 'var(--bg)', s: nx ? 'var(--gold)' : past ? 'var(--fill)' : 'var(--mut)', w: nx ? 600 : 400, c: nx ? 'var(--ink)' : 'var(--mut)' }; });
const a = (T - 720) / 4, mo = MO[s.city], alt = T >= 1020 && T <= 1890 ? this.mAt(T - 1020)[0] : null, rise = mo.rises[12], g = T >= 1440 ? 'Friday 22 January' : 'Thursday 21 January';
return { hijri: hj + ' Sha\u2019ban 1448', greg: (T >= D.maghrib && T < 1440 ? 'Thursday night, 21 January' : T >= 1440 && T < F2 ? 'Before Fajr, Friday 22 January' : g) , pts, arcD: arc(D.sunrise, D.maghrib), arcN: arc(D.maghrib, F2), opD: T > D.sunrise ? 1 : 0, opN: T > D.maghrib ? 1 : 0, daD: len(Math.min(T, D.maghrib) - D.sunrise), daN: len(Math.min(T, F2) - D.maghrib), orbit: 'rotate(' + a.toFixed(2) + 'deg)', upright: 'rotate(' + (-a).toFixed(2) + 'deg)', sunO: z.up ? 1 : 0, moonO: z.up ? 0 : 1,
what: e[0], left: this.dur(e[1]), next: e[2] + ' ' + this.f(e[3]), ringLabel: 'The day ring at ' + this.f(T) + '. ' + e[2] + ' is next at ' + this.f(e[3]) + '.', moonLine: alt !== null && alt > 0.5 ? 'Moon ' + Math.round(alt) + '\u00b0 up' : T < rise ? 'Moonrise ' + this.f(rise) : 'Moon rising',
times: this.go('prayers'), moon: this.go('moon'), bell: this.go('centre'), edit: this.go('myamols'), paused: s.pause, unpause: () => { this.setState({ pause: false }); this.say('Welcome back'); },
items: s.three.map((id) => { const on = !!s.done[id], r = s.pause && !AM[id].z; return { n: this.name(id), d: this.subOf(id, z), on: on && !r, op: r ? 0.55 : 1, bg: on && !r ? 'var(--cardon)' : 'var(--card)', al: 'Mark ' + AM[id].n + ' done', tick: this.tick(id), open: this.openAm(id) }; }),
tomorrow: this.go('day', { dd: 14 + s.corr }), tomSub: s.pause ? 'Bathe, go early, more salawat.' : 'Second White Day. Suhoor ends ' + this.f(N.fajr) + '.', alarmOn: s.alarm, alarmSt: s.alarm ? 'background-color:var(--cardon);color:var(--gold)' : '', alarmText: s.alarm ? 'Alarm ' + this.f(N.fajr - s.lead) : 'Set alarm', alarm: () => { this.buzz(12); this.setState({ alarm: !s.alarm }); } };
}
s_prayers(z) {
const s = this.state, { T, D } = z, K = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'], TT = T >= 1440 + z.N.fajr ? T - 1440 : T, base = K.map((k) => D[k]);
let y; if (TT <= base[0] || TT >= 1440) y = 0; else { let i = 5; while (i > 0 && base[i] > TT) i--; y = i >= 5 ? 5 : i + (TT - base[i]) / (base[i + 1] - base[i]); if (TT < base[0]) y = 0; }
if (T >= 1440 && T < 1440 + z.N.fajr) y = 5;
const cur = T >= 1440 && T < 1440 + z.N.fajr ? 5 : Math.floor(y);
return { sub: CT[s.city][0] + ', ' + METH[s.meth], isDay: s.perView === 'd', isMonth: s.perView === 'm', setDay: () => this.setState({ perView: 'd' }), setMonth: () => this.setState({ perView: 'm' }), my: (19 + y * 58).toFixed(1),
rows: K.map((k, i) => { const a = s.adj[k] || 0, on = !!s.rem[k]; return { n: CAP[k], t: this.f(D[k]), adj: a ? (a > 0 ? '+' : '\u2212') + Math.abs(a) + ' min' : '', bg: i === cur && T >= D.fajr ? 'var(--cardon)' : 'transparent', w: i === cur && T >= D.fajr ? 600 : 500, bo: on ? 1 : 0.4, bv: k === 'sunrise' ? 'hidden' : 'visible', on, al: CAP[k] + ' reminder', bell: () => { this.setState((q) => ({ rem: { ...q.rem, [k]: !q.rem[k] } })); this.say(CAP[k] + (on ? ' reminder is off' : ' reminder is on')); } }; }),
forbid: 'While the sun rises (' + this.f(D.sunrise) + '), at its highest point before Dhuhr, and while it sets, just before ' + this.f(D.maghrib) + '.',
month: s.perView === 'm' ? Array.from({ length: 23 }, (_, i) => i + 1).map((i) => { const p = this.pt(i), t = i === 13; return { d: i + 8, a: this.f(p.fajr), b: this.f(p.sunrise), c: this.f(p.dhuhr), e: this.f(p.asr), f: this.f(p.maghrib), g: this.f(p.isha), bg: t ? 'var(--cardon)' : 'transparent', w: t ? 600 : 400 }; }) : [], adjust: this.go('adjust'), vol: this.go('voluntary') };
}
s_adjust() {
const s = this.state, D = this.pt(13), R = this.pt(13, true), j = s.adjV === 'j';
const mv = (k, d) => () => (j ? this.setState((q) => ({ jam: { ...q.jam, [k]: Math.min(60, Math.max(0, q.jam[k] + d * 5)) } })) : this.setState((q) => ({ adj: { ...q.adj, [k]: Math.min(30, Math.max(-30, q.adj[k] + d)) } })));
return { sub: j ? 'When your mosque starts' : 'Moves the time everywhere in the app', isA: !j, isJ: j, setA: () => this.setState({ adjV: 'a' }), setJ: () => this.setState({ adjV: 'j' }), rows: FIVE.map((k) => ({ n: CAP[k], t: this.f(D[k] + (j ? s.jam[k] : 0)), d: j ? s.jam[k] + ' min after adhan' : s.adj[k] ? (s.adj[k] > 0 ? '+' : '\u2212') + Math.abs(s.adj[k]) + ' min from ' + this.f(R[k]) : 'As calculated', la: CAP[k] + ' earlier', lb: CAP[k] + ' later', less: mv(k, -1), more: mv(k, 1) })), meths: this.meths(), a0: !s.asr, a1: !!s.asr, setA0: () => this.setState({ asr: 0 }), setA1: () => this.setState({ asr: 1 }), reset: () => { this.setState({ adj: { fajr: 0, dhuhr: 0, asr: 0, maghrib: 0, isha: 0 }, jam: { fajr: 20, dhuhr: 15, asr: 15, maghrib: 5, isha: 15 } }); this.say('Back to the calculated times'); } };
}
s_voluntary(z) {
const s = this.state, { T, D, F2, L3 } = z, span = F2 - D.isha, p = (T - D.isha) / span * 100, inN = p >= 0 && p <= 100;
const mk = (id, w, now) => ({ n: AM[id].n, w, now, open: s.openV === id, rot: s.openV === id ? 'rotate(180deg)' : 'rotate(0deg)', bg: now ? 'var(--cardon)' : 'var(--card)', tap: () => this.setState({ openV: s.openV === id ? '' : id }), what: AM[id].what, why: AM[id].why, ref: AM[id].r[0], more: this.go('amol', { am: id }), rem: !!s.rem[id], remT: this.sw(id).pick });
return { sub: 'Tonight in ' + CT[s.city][0], isha: this.f(D.isha), fajr: this.f(F2), last: this.f(L3), lt: ((L3 - D.isha) / span * 100).toFixed(1), now: Math.min(98, Math.max(2, p)).toFixed(1), no: inN ? 1 : 0, list: [mk('tahajjud', this.f(L3) + ' to ' + this.f(F2) + ' is best', T >= L3 && T < F2), mk('witr', this.f(D.isha) + ' to ' + this.f(F2), T >= D.isha && T < F2), mk('duha', 'After sunrise, before Dhuhr', T >= D.sunrise + 20 && T < D.dhuhr - 10), mk('rawatib', 'Around the five prayers', false)] };
}
s_fasting(z) {
const s = this.state, { T, D, N, F2 } = z, e = T < D.fajr ? 0 : T < D.maghrib ? 1 : 2, pr = e === 1 ? (T - D.fajr) / (D.maghrib - D.fajr) : 0;
return { sub: z.hj + ' Sha\u2019ban 1448', what: e === 1 ? 'Iftar in' : 'Suhoor ends in', left: this.dur(e === 0 ? D.fajr - T : e === 1 ? D.maghrib - T : F2 - T), dash: (471.2 * pr).toFixed(1), rot: 'rotate(' + (-90 + 180 * pr).toFixed(1) + 'deg)', so: e === 1 ? 1 : 0.35, fajr: this.f(e === 2 ? N.fajr : D.fajr), maghrib: this.f(e === 2 ? N.maghrib : D.maghrib), title: e === 2 ? 'Tomorrow, second White Day' : 'Thursday and White Day', why: e === 2 ? 'Make the intention tonight and set your alarm.' : 'One fast, two reasons. Both are counted.', canKeep: T >= D.asr, kept: !!s.done.monthu, keep: this.tick('monthu'), alarm: s.alarm, alarmT: this.f(N.fajr - s.lead), alarmTap: () => this.setState({ alarm: !s.alarm }), leads: [30, 45, 60].map((n) => ({ n, on: s.lead === n, pick: () => this.setState({ lead: n }) })), kl: e === 2 ? 'I kept Thursday\u2019s fast' : 'I kept this fast', list: [14, 15].map((d) => { const i = this.day(d + s.corr); return { n: i.title, d: i.date, open: this.go('day', { dd: d + s.corr }) }; }), live: this.go('live') };
}
s_pause() { const s = this.state; return { sub: s.pause ? 'You are resting now' : 'Step back for a while', off: !s.pause, why: ['Period', 'Illness', 'Travel', 'A hard week'].map((n) => ({ n, on: s.why === n, pick: () => this.setState({ why: s.why === n ? '' : n }) })), len: ['Until I end it', '3 days', '7 days'].map((n, i) => ({ n, on: s.len === i, pick: () => this.setState({ len: i }) })), stops: 'Fasting\nPrayer amols\nSuhoor alarm', cta: s.pause ? 'End pause' : 'Start pause', go: () => { this.nav(['today'], 'tab', { pause: !s.pause, alarm: s.pause ? s.alarm : false }); this.say(s.pause ? 'Welcome back' : 'Rest well. Zikr stays with you.'); } }; }
mAt(m) { const t = MO[this.state.city].tab, x = Math.min(28.999, Math.max(0, m / 30)), i = Math.floor(x), f = x - i, a = t[i], b = t[i + 1], w = (u, v) => { let d = v - u; if (d > 180) d -= 360; if (d < -180) d += 360; return u + d * f; }; return [a[0] + (b[0] - a[0]) * f, (w(a[1], b[1]) + 360) % 360, w(a[2], b[2])]; }
s_moon() {
const s = this.state, m = s.mt, mo = MO[s.city], lat = CT[s.city][2], R = Math.PI / 180, [alt, az, rot] = this.mAt(m), rel = (q) => ((q - az + 540) % 360) - 180, put = (al, d) => { const ca = Math.cos(al * R), q = 1 + ca * Math.cos(d * R); return [195 + 460 * ca * Math.sin(d * R) / q, 420 - 460 * Math.sin(al * R) / q]; };
const lst = mo.lst + m / 60 * 15.041, sl = Math.sin(lat * R), cl = Math.cos(lat * R), st = ['', '', ''], my = Math.min(500, put(alt, 0)[1]);
for (const [ra, dec, mag] of ST) { const H = (lst - ra) * R, sd = Math.sin(dec * R), cd = Math.cos(dec * R), sa = sl * sd + cl * cd * Math.cos(H); if (sa < 0.02) continue; const q = Math.atan2(-cd * Math.sin(H), cl * sd - sl * cd * Math.cos(H)) / R, d = rel((q + 360) % 360); if (Math.abs(d) > 100) continue; const [x, y] = put(Math.asin(sa) / R, d); if (x < 2 || x > 388 || y < 112 || y > 412 || Math.hypot(x - 195, y - my) < 44) continue; st[mag < 1.3 ? 0 : mag < 2.6 ? 1 : 2] += 'M' + x.toFixed(1) + ' ' + y.toFixed(1) + 'h.01'; }
let past = '', ahead = ''; for (let i = 0; i <= 870; i += 10) { const p = this.mAt(i), d = rel(p[1]); if (Math.abs(d) > 95) continue; const [x, y] = put(p[0], d); if (y < 122 || x < -20 || x > 410) continue; const c = x.toFixed(1) + ' ' + y.toFixed(1); if (i <= m) past += (past ? 'L' : 'M') + c; if (i >= m) ahead += (ahead ? 'L' : 'M') + c; }
const compass = []; ['North', 'North-east', 'East', 'South-east', 'South', 'South-west', 'West', 'North-west'].forEach((n, i) => { const d = rel(i * 45); if (Math.abs(d) < 55) compass.push({ t: n, x: put(0, d)[0].toFixed(1) }); });
const W = ['north', 'north-northeast', 'northeast', 'east-northeast', 'east', 'east-southeast', 'southeast', 'south-southeast', 'south', 'south-southwest', 'southwest', 'west-southwest', 'west', 'west-northwest', 'northwest', 'north-northwest'], w16 = (a) => W[Math.round(a / 22.5) % 16], c0 = mo.cr[0], ok = c0[4] > -0.293, c = ok ? c0 : mo.cr[1], q = c[4];
return { sub: 'Thursday 21 January, ' + CT[s.city][0], s1: st[0], s2: st[1], s3: st[2], past, ahead, compass, my: my.toFixed(1), tilt: 'rotate(' + rot.toFixed(1) + 'deg)', shadow: this.dark(167.6 + m * 0.00967, 36, 50), t: m, clock: this.f(1020 + m), where: alt < 0 ? 'Below the horizon' : Math.round(alt) + '\u00b0 up in the ' + w16(az), label: 'Sky over ' + CT[s.city][0] + ' at ' + this.f(1020 + m), move: (e) => { clearInterval(this.iv); this.iv = null; this.setState({ mt: Number(e.target.value), on: false }); }, pl: s.on ? 'Pause' : 'Play the night', pi: s.on ? 'M7 5h4v14H7zM13 5h4v14h-4z' : 'M8 5l11 7-11 7z', play: () => this.playMoon(), r0: mo.r[0], r1: mo.r[1], r2: mo.r[2],
cres: (ok ? 'Sunday 7' : 'Monday 8') + ' February, ' + c[0] + ' to ' + c[1] + '. Look low in the ' + w16(c[2]) + '. ' + (q > 0.216 ? 'Easy to see if the sky is clear.' : q > -0.014 ? 'You need a very clear sky.' : 'Hard to see without binoculars.') };
}
playMoon() {
if (this.iv) { clearInterval(this.iv); this.iv = null; return this.setState({ on: false }); }
if (matchMedia('(prefers-reduced-motion: reduce)').matches) return this.setState((s) => ({ mt: s.mt >= 870 ? 0 : Math.min(870, s.mt + 60) }));
this.setState((s) => ({ on: true, mt: s.mt >= 870 ? 0 : s.mt }));
this.iv = setInterval(() => { if (this.state.mt >= 870) { clearInterval(this.iv); this.iv = null; return this.setState({ on: false }); } this.setState((s) => ({ mt: Math.min(870, s.mt + 4) })); }, 33);
}
/* ---- calendar ---- */
s_calendar() {
const s = this.state, x = this.day(s.sel), cells = [], i0 = this.ix(s.sel), pc = Math.round(IL[i0 - 1] * 100), r = MO[s.city].rises[i0 - 1], rn = 8 - s.corr;
for (let i = 0; i < (s.corr < 0 ? 42 : 35); i++) { const d = i - 4 + s.corr, ok = d > 0 && d < 31, y = this.day(ok ? d : 1), on = d === s.sel; cells.push({ d: ok ? d : '', label: ok ? y.date + ', ' + y.title : 'Empty', vis: ok ? 'visible' : 'hidden', pick: () => this.setState({ sel: d }), moon: this.dark(ok ? PH[this.ix(d) - 1] : 1, 14, 20), ring: y.white ? 'var(--fill)' : 'var(--ring)', rw: y.white ? 2.5 : 1, bg: on ? 'var(--cell)' : 'transparent', fw: on ? 600 : 500, dot: y.fast || y.white ? 'var(--gold)' : y.fri ? 'var(--blue)' : 'transparent' }); }
const list = []; for (let d = 13 + s.corr; d <= 30; d++) { const y = this.day(d); if (y.white || y.fast || y.fri) list.push({ n: y.title, d: d + ' Sha\u2019ban, ' + y.date, rw: y.white ? 2.5 : 1, ring: y.white ? 'var(--fill)' : 'var(--ring)', moon: this.dark(PH[this.ix(d) - 1], 14, 20), open: this.go('day', { dd: d }) }); }
return { ram: (rn > 0 ? rn : 28 + rn) + ' February', cal: 'Umm al-Qura' + (s.corr ? ', corrected' : ''), all: this.go('all'), isM: s.calV === 'm', isL: s.calV === 'l', setM: () => this.setState({ calV: 'm' }), setL: () => this.setState({ calV: 'l' }), cells, list, date: x.date, title: x.title, sub: x.sub, lit: 'Moon ' + (pc < 1 ? 'new' : pc + '%') + (r >= 0 ? ', rises ' + this.f(r) : ''), moon: this.go('moon'), rem: s.dayRem[s.sel] !== undefined ? s.dayRem[s.sel] : x.white || x.fast || x.fri, remT: this.remDay(s.sel), open: this.go('day', { dd: s.sel }) };
}
remDay(d) { return () => { const y = this.day(d), c = this.state.dayRem[d], on = c !== undefined ? c : y.white || y.fast || y.fri; this.setState((s) => ({ dayRem: { ...s.dayRem, [d]: !on } })); this.say(on ? 'No reminder for this day' : 'You will hear the evening before'); }; }
s_day() {
const s = this.state, d = s.dd, y = this.day(d), i = this.ix(d), P = this.pt(i), Q = this.pt(i - 1), l = [], fast = y.white || y.fast, on = s.dayRem[d] !== undefined ? s.dayRem[d] : fast || y.fri;
const add = (t, n, x, id, big) => l.push({ t, n, d: x, open: id ? this.openAm(id) : () => {}, dot: big ? 'var(--fill)' : 'var(--bg)', dr: big ? 'var(--fill)' : 'var(--ring)', ln: 'var(--ring)' });
if (fast) add(this.f(Q.maghrib), 'The evening before', 'Make the intention and set the alarm', y.white ? 'white' : 'monthu');
if (fast) add(this.f(P.fajr), 'Suhoor ends', y.white && y.fast ? 'One fast for two reasons' : y.white ? 'White Day fast' : y.date.split(' ')[0] + ' fast', y.white ? 'white' : 'monthu', 1); else add(this.f(P.fajr), 'Fajr', 'Morning zikr after it', 'morning');
if (y.fri) { add(this.f(P.dhuhr - 60), 'Bathe and go early', 'Perfume, and listen in silence', 'friday', 1); add(this.f(P.dhuhr), 'Jumuah', 'More salawat through the day', 'salawat', 1); } else add(this.f(P.sunrise + 120), 'Duha', 'Two rakahs in the forenoon', 'duha');
add(this.f(P.asr), 'Asr', 'Evening zikr after it', 'evening');
if (y.fri) add(this.f(P.maghrib - 60), 'The hour of dua', 'Ask for what you need', 'hour', 1);
add(this.f(P.maghrib), fast ? 'Iftar' : 'Maghrib', fast ? 'Break your fast' : 'The next Hijri day begins', null, fast);
l[l.length - 1].ln = 'transparent';
return { hijri: d + ' Sha\u2019ban 1448', date: y.date, title: y.title, sub: y.sub, moon: this.dark(PH[i - 1], 14, 20), line: l, prev: () => d > 1 && this.setState({ dd: d - 1 }), nextD: () => d < 30 && this.setState({ dd: d + 1 }), rem: on, bc: on ? 'btn2' : 'btn', cta: on ? 'Reminder is set. Turn off' : 'Remind me of this day', remT: this.remDay(d) };
}
s_amol(z) { const s = this.state, id = s.am, a = AM[id], inn = s.three.includes(id); return { cat: a.c, n: a.n, when: a.w, what: a.what, why: a.why, refs: a.r.map((t) => ({ t })), grade: GR[a.g], gc: a.g === 2 ? 'g b' : 'm', sch: s.sc < 4 ? SCH[s.sc] + '. Waiting for a reviewer' : 'All four. Waiting for reviewers', schools: this.go('schools', { topic: 'b' }), rem: !!s.rem[id], remT: this.sw(id).pick, rt: a.t, share: this.go('share'), report: this.go('report', { sent: false, kind: '', note: '' }), inn, bc: inn ? 'btn2' : 'btn', cta: inn ? 'In your three. Take out' : 'Add to my three', add: () => this.addAm(id) }; }
s_schools(z) {
const s = this.state, A = s.topic === 'a', lat = CT[s.city][2] * Math.PI / 180, de = -19.9 * Math.PI / 180, d0 = z.D, raw = this.pt(13, true), noon = raw.dhuhr - 5, sh = (t) => { const H = (t - noon) / 4 * Math.PI / 180, al = Math.asin(Math.sin(lat) * Math.sin(de) + Math.cos(lat) * Math.cos(de) * Math.cos(H)); return [1 / Math.tan(Math.max(0.09, al)), al]; };
const lo = noon, hi = raw.maghrib - 25, t = Math.min(hi, Math.max(lo, s.shT)), n0 = sh(noon)[0], k = 250 / (n0 + 3.4), [L, al] = sh(t), px = 60 + L * k, x1 = 60 + (n0 + 1) * k, x2 = 60 + (n0 + 2) * k, keep = s.asr; 
const T0 = B64T(PT[s.city][s.meth], 12, 3), T1 = B64T(PT[s.city][s.meth], 12, 4), order = s.sc < 4 ? [s.sc, ...[0, 1, 2, 3].filter((i) => i !== s.sc)] : [0, 1, 2, 3];
return { sub: A ? CT[s.city][0] + ', Thursday 21 January' : AM[s.am].n, isA: A, isB: !A, setA: () => this.setState({ topic: 'a' }), setB: () => this.setState({ topic: 'b' }), name: AM[s.am].s || AM[s.am].n, lo, hi, at: t, clock: this.f(t), move: (e) => this.setState({ shT: Number(e.target.value) }), sx: (60 - Math.cos(al) * 0 - (t - lo) / (hi - lo) * 34).toFixed(1), sy: (28 + (t - lo) / (hi - lo) * 34).toFixed(1), shadow: 'M58 132H' + Math.min(340, px).toFixed(1) + 'L' + Math.min(340, px + 5).toFixed(1) + ' 139H62z', x1: x1.toFixed(1), x2: x2.toFixed(1), m1: 'M' + x1.toFixed(1) + ' 106V148', m2: 'M' + x2.toFixed(1) + ' 106V148', shLabel: 'The shadow at ' + this.f(t) + ' is ' + L.toFixed(1) + ' times the stick.',
list: order.map((i) => { const st = i === 0 ? T1 : T0, lit = A && t >= st; return { n: SCH[i], y: i === s.sc ? 'Yours' : '', on: lit, bg: lit ? 'var(--cardon)' : 'var(--card)', bd: lit ? 'var(--fill)' : 'var(--line)', d: A ? (i === 0 ? 'Noon shadow plus twice the object' : 'Noon shadow plus once the object') : 'Waiting for a reviewer. No ruling shown yet', t: A ? this.f(st) : '' }; }), foot: A ? 'Calculated times. The wording still needs a reviewer\u2019s signature.' : 'We would rather show nothing than guess.', sources: this.go('sources') };
}
s_all() {
const s = this.state, C = ['All', 'Daily', 'Weekly', 'Monthly', 'Yearly'], q = s.q.trim().toLowerCase(), l = Object.keys(AM).filter((id) => (!s.cat || AM[id].c === C[s.cat]) && (AM[id].n + ' ' + AM[id].w + ' ' + AM[id].what).toLowerCase().includes(q));
return { sub: Object.keys(AM).length + ' in the first version', q: s.q, type: (e) => this.setState({ q: e.target.value }), cats: C.map((n, i) => ({ n, on: s.cat === i, pick: () => this.setState({ cat: i }) })), none: !l.length, clear: () => this.setState({ q: '', cat: 0 }), list: l.map((id) => { const on = s.three.includes(id); return { n: AM[id].n, d: AM[id].w, open: this.go('amol', { am: id }), on, al: (on ? 'Take out ' : 'Add ') + AM[id].n, add: () => this.addAm(id), ic: on ? 'M5 12.500l4.500 4.500L19 7.500' : 'M12 5v14M5 12h14', st: on ? 'background-color:var(--fill);color:#1A1A2E;border-color:var(--fill)' : '' }; }) };
}
/* ---- zikr ---- */
s_sets(z) {
const s = this.state, { T, D, F2 } = z, nk = T < D.fajr ? 'sleep' : T < D.asr ? 'morning' : T < D.isha ? 'evening' : T < F2 ? 'sleep' : 'morning', card = (k) => { const p = this.prog(k), dn = s.done[k]; return { n: SETS[k].n, moon: dn ? '' : this.dark(p.f * 180, 14, 20), d: dn ? 'Said for today' : p.i ? p.i + ' of ' + p.l + ' said' : p.l + ' steps. ' + SETS[k].w, open: this.openSet(k), cta: dn ? 'Say it again' : p.i || p.n ? 'Carry on' : 'Begin' }; };
return { now: { ...card(nk), tag: s.done[nk] ? 'Done' : 'For this hour' }, list: ['after', 'morning', 'evening', 'sleep'].filter((k) => k !== nk).map(card), free: this.go('free') };
}
cur() { const k = this.state.setK, c = this.state.cnt[k] || { i: 0, n: 0 }, S = SETS[k].s, i = Math.min(c.i, S.length - 1); return { k, S, i, n: c.i > S.length - 1 ? S[i].x : c.n, x: S[i] }; }
step() { clearTimeout(this.au); this.au = null; const { k, S, i } = this.cur(); if (i + 1 >= S.length) { this.nav(['sets', 'complete'], 'push', { done: { ...this.state.done, [k]: true }, cnt: { ...this.state.cnt, [k]: { i: S.length, n: 0 } } }); return; } this.setState((s) => ({ cnt: { ...s.cnt, [k]: { i: i + 1, n: 0 } } })); }
s_counter() {
const s = this.state, { k, S, i, n, x } = this.cur(), full = n >= x.x, big = x.x >= 33;
return { n: SETS[k].n, pos: i + 1 + ' of ' + S.length, pips: S.map((_, j) => ({ c: j < i || (j === i && full) ? 'var(--fill)' : j === i ? 'var(--gold)' : 'var(--ring)' })), one: [{ ar: x.a, tr: x.t, en: x.e, ref: x.r, fs: Math.max(18, (x.a.length < 60 ? 40 : x.a.length < 130 ? 31 : x.a.length < 330 ? 25 : 21) + (s.a - 2) * 3), cl: i % 2 ? 'ca' : 'cb' }], size: big ? 236 : 158, glow: (0.15 + Math.min(1, n / x.x) * 0.75).toFixed(3), ring: n ? (n % 2 ? 'ra' : 'rb') : '', moon: this.dark(Math.min(1, n / x.x) * 180, 122, 170), so: full ? 0 : 0.95, c: n, left: full ? 'Full' : x.x - n + (n ? ' more' : x.x === 1 ? ' time. Tap when said' : ' times'), cta: i + 1 < S.length ? 'Next' : 'Finish', nextS: () => this.step(), undo: () => { clearTimeout(this.au); this.au = null; this.setState((q) => ({ cnt: { ...q.cnt, [k]: { i, n: Math.max(0, n - 1) } } })); },
tap: () => { const c = this.cur(); if (c.n >= c.x.x) return; const m = c.n + 1; this.buzz(m === c.x.x ? 40 : 8); this.setState((q) => ({ cnt: { ...q.cnt, [c.k]: { i: c.i, n: m } } })); if (m === c.x.x) { clearTimeout(this.au); this.au = setTimeout(() => this.top() === 'counter' && this.step(), 900); } } };
}
s_complete(z) { const s = this.state, k = s.setK, nx = { evening: 'The sleep set opens after Isha, ' + this.f(z.D.isha) + '.', sleep: 'Sleep in peace. Morning opens at Fajr, ' + this.f(z.N.fajr) + '.', morning: 'The evening set opens at Asr, ' + this.f(z.D.asr) + '.', after: 'It waits for you after the next prayer.' }; return { t: SETS[k].n + ', said', d: nx[k], today: () => this.nav(['today'], 'tab'), again: () => this.nav(['sets'], 'pop') }; }
s_free() { const s = this.state, f = s.fr, G = [33, 100, 0], g = G[f.g], set = (o) => () => this.setState((q) => ({ fr: { ...q.fr, ...o } })); return { sub: 'Any phrase, any number', ph: FREE.map((x, i) => ({ n: x[0], on: f.p === i, pick: set({ p: i, n: 0 }) })), ar: FREE[f.p][1], n: f.n, of: g ? (f.n >= g ? 'Complete' : 'of ' + g) : 'Open count', rot: 'rotate(' + (-f.n * 360 / 33).toFixed(2) + 'deg)', beads: Array.from({ length: 33 }, (_, i) => { const a = (i + 1) * 2 * Math.PI / 33, c = f.n % 33, full = f.n > 0 && c === 0; return { x: (142 * Math.sin(a)).toFixed(1), y: (-142 * Math.cos(a)).toFixed(1), r: (i + 1) % 11 === 0 ? 11 : 9, f: full || i < c ? 'var(--fill)' : 'var(--sheet)' }; }), tap: () => { if (g && f.n >= g) return; this.buzz(f.n + 1 === g ? 40 : 8); this.setState((q) => ({ fr: { ...q.fr, n: q.fr.n + 1 } })); }, tg: ['33', '100', 'Open'].map((n, i) => ({ n, on: f.g === i, pick: set({ g: i }) })), reset: set({ n: 0 }) }; }
/* ---- you ---- */
wk(id, d) { const k = id + d; if (this.state.sel7[k] !== undefined) return this.state.sel7[k]; if (d === 3) return !!this.state.done[id]; if (d > 3) return false; return id === 'monthu' ? d === 0 : !((id.length + d) % 4 === 0); }
s_week() {
const s = this.state, app = (id, d) => (id === 'monthu' ? d === 0 || d === 3 || d === 4 || d === 5 : id === 'white' ? d > 2 && d < 6 : id === 'friday' || id === 'salawat' || id === 'hour' ? d === 4 : true);
const rows = s.three.map((id) => ({ n: AM[id].s || AM[id].n, c: [0, 1, 2, 3, 4, 5, 6].map((d) => { const on = this.wk(id, d), a = app(id, d); return { on, al: AM[id].n + ', ' + WDN[d], f: on ? 'var(--fill)' : 'transparent', s: on ? 'var(--fill)' : 'var(--mut)', o: !a ? 0.12 : d > 3 ? 0.4 : 1, tap: () => { if (!a || d > 3) return; d === 3 ? this.tick(id)() : this.setState((q) => ({ sel7: { ...q.sel7, [id + d]: !on } })); } }; }) }));
let best = null; s.three.forEach((id) => { const ds = [0, 1, 2, 3].filter((d) => app(id, d) && (d < 3 || this.wk(id, 3))), n = ds.filter((d) => this.wk(id, d)).length; if (ds.length && (!best || n > best[2] || (n === best[2] && n / ds.length > best[1]))) best = [id, n / ds.length, n, ds.length]; });
const m = [['My amols', s.three.length + ' chosen', 'myamols'], ['Reminders', 'Every reminder in one list', 'centre'], ['Pause', s.pause ? 'You are resting now' : 'Period, illness, travel, or a hard week', 'pause'], ['Settings', 'Look, city, method, Arabic size', 'settings'], ['Sources and reviewers', 'Who checked what', 'sources']].map((x) => ({ n: x[0], d: x[1], go: this.go(x[2]) }));
if (!s.later) m.push({ n: 'Quran and hifz', d: 'Comes after Ramadan. Take a look', go: () => { this.setState({ later: true }); this.nav(['quran'], 'tab'); } });
return { days: 'MTWTFSS'.split('').map((n, i) => ({ n, w: i === 3 ? 600 : 400, c: i === 3 ? 'var(--gold)' : 'var(--mut)' })), rows, say: s.pause ? 'You are resting. These days stay blank, not missed.' : best && best[2] ? (AM[best[0]].s || AM[best[0]].n) + ', ' + best[2] + ' of ' + best[3] + (best[3] === 1 ? ' day' : ' days') + ' so far. Small and regular.' : 'A new week. One small thing is enough.', menu: m };
}
s_myamols(z) { const s = this.state, th = s.three; return { sub: 'Your one to three', list: th.map((id, i) => ({ n: AM[id].n, d: AM[id].w, uv: i ? 'visible' : 'hidden', ul: 'Move ' + AM[id].n + ' up', up: () => { const a = [...th]; [a[i - 1], a[i]] = [a[i], a[i - 1]]; this.setState({ three: a }); }, open: this.go('amol', { am: id }), swap: () => { this.setState({ three: th.filter((x) => x !== id) }); this.nav([...s.stack, 'all'], 'push', { q: '', cat: 0 }); this.say('Choose what takes its place'); }, off: () => { this.setState({ three: th.filter((x) => x !== id) }); this.say('Retired. Its history is kept.'); } })), room: th.length < 3, add: this.go('all', { q: '', cat: 0 }) }; }
s_centre(z) {
const s = this.state, D = z.D, N = z.N, T = z.T, up = [['Asr', D.asr, 'asr'], ['Evening zikr', D.asr + 20, 'evening'], ['Maghrib', D.maghrib, 'maghrib'], ['White Day tomorrow', D.maghrib + 30, 'eve'], ['Isha', D.isha, 'isha'], ['Suhoor alarm', 1440 + N.fajr - s.lead, null], ['Fajr', 1440 + N.fajr, 'fajr']].find((x) => x[1] > T && (x[2] ? s.rem[x[2]] : s.alarm)), it = (k, n, d) => ({ n, d, ...this.sw(k) });
return { sub: 'Everything the app may say to you', next: up ? up[0] + ', ' + this.f(up[1]) : 'Nothing more today', test: () => this.test(), groups: [{ n: 'Special days', l: [it('eve', 'The evening before', 'Half an hour after Maghrib, ' + this.f(D.maghrib + 30)), { n: 'Suhoor alarm', d: s.lead + ' minutes before Fajr, ' + this.f(N.fajr - s.lead), on: s.alarm, pick: () => this.setState({ alarm: !s.alarm }) }, it('hour', 'Friday, the hour of dua', 'One hour before Maghrib')] }, { n: 'Prayers', l: FIVE.map((k) => it(k, CAP[k], this.f(D[k]))) }, { n: 'Zikr', l: [it('morning', 'Morning', 'After Fajr, ' + this.f(D.fajr + 20)), it('evening', 'Evening', 'After Asr, ' + this.f(D.asr + 20)), it('sleep', 'Sleep', 'At 22:30')] }] };
}
s_settings() { const s = this.state; return { sub: 'Kept on this phone', looks: [['Auto', 'auto'], ['Day', 'day'], ['Night', 'night']].map((x) => ({ n: x[0], on: s.th === x[1], pick: () => this.setState({ th: x[1] }) })), a: s.a, setA: (e) => this.setState({ a: Number(e.target.value) }), fs: 34 + (s.a - 2) * 4, az: ['Smallest', 'Small', 'Normal', 'Large', 'Largest'][s.a], ar: TX.bihamd, rows: [['City', CT[s.city][0], 'location'], ['Prayer times', METH[s.meth], 'adjust'], ['School', SCH[s.sc], 'school'], ['Language', 'English', ''], ['Pro', 'Hifz, backup, family', 'pro']].map((r) => ({ n: r[0], v: r[1], go: r[2] ? this.go(r[2]) : () => this.say('More languages come later') })), hij: 'Today is ' + this.now().hj + ' Sha\u2019ban', corr: s.corr > 0 ? '+' + s.corr : s.corr < 0 ? '\u2212' + -s.corr : '0', less: () => this.setState({ corr: Math.max(-1, s.corr - 1), sel: 13, dd: 14 }), more: () => this.setState({ corr: Math.min(1, s.corr + 1), sel: 13, dd: 14 }), vib: s.vib, vibT: () => this.setState({ vib: !s.vib }) }; }
s_sources() { return { sub: 'Check our work', rev: SCH.slice(0, 4).map((n) => ({ n })), steps: ['We collect the hadith with its number and its grading.', 'A scholar of each school checks the ruling and the wording.', 'Both names and the date appear on the amol.'].map((t, i) => ({ i: i + 1, t })), lic: [['Prayer times', 'adhan, MIT'], ['Moon and sun', 'Astronomy Engine, MIT'], ['Stars', 'd3-celestial, BSD'], ['Moon picture', 'NASA\u2019s Scientific Visualization Studio'], ['Quran text', 'quranenc.com'], ['Translation', 'Pickthall, 1930']].map((x) => ({ n: x[0], d: x[1] })), report: this.go('report', { sent: false, kind: '', note: '' }) }; }
s_report() { const s = this.state; return { sub: 'It goes to a person', form: !s.sent, sent: s.sent, about: AM[s.am].n, ref: AM[s.am].r.join(', '), kinds: ['The reference', 'The translation', 'The time', 'The ruling', 'Something else'].map((n) => ({ n, on: s.kind === n, pick: () => this.setState({ kind: n }) })), note: s.note, type: (e) => this.setState({ note: e.target.value }), dis: !s.kind, so: s.kind ? 1 : 0.45, send: () => this.setState({ sent: true }) }; }
/* ---- outside ---- */
s_home(z) { const e = this.nextEv(z); return { open: () => this.nav(['today'], 'tab'), what: e[0], left: this.dur(e[1]), next: e[2] + ' ' + this.f(e[3]), hijri: z.hj + ' Sha\u2019ban', items: this.state.three.map((id) => ({ n: this.name(id), on: !!this.state.done[id], al: 'Mark ' + AM[id].n + ' done', tick: this.tick(id) })) }; }
lk(z, t) { return { clock: this.f(t === undefined ? z.T : t), date: z.T >= 1440 ? 'Friday 22 January' : 'Thursday 21 January' }; }
s_lockw(z) { const e = this.nextEv(z); return { ...this.lk(z), ring: (201 * Math.min(1, e[1] / 240)).toFixed(0), short: e[1] >= 60 ? Math.floor(e[1] / 60) + ':' + String(Math.round(e[1]) % 60).padStart(2, '0') : Math.round(e[1]) + 'm', name: e[2], hijri: z.hj + ' Sha\u2019ban', next: e[2] + ' ' + this.f(e[3]), today: () => this.nav(['today'], 'tab') }; }
s_live(z) { const { T, D, F2, N } = z, i = T >= D.fajr && T < D.maghrib, a = i ? D.fajr : D.maghrib, b = i ? D.maghrib : F2; return { ...this.lk(z), what: i ? 'Iftar in' : 'Suhoor ends in', next: (i ? 'Maghrib ' : 'Fajr ') + this.f(b), left: this.dur(b - T), pc: Math.min(97, Math.max(3, (T - a) / (b - a) * 100)).toFixed(1), sub: i ? 'Fasting since ' + this.f(D.fajr) : 'Second White Day, Friday', open: () => this.nav(['today', 'fasting'], 'push') }; }
s_reminder(z) { const s = this.state; return { ...this.lk(z, z.D.maghrib + 30), date: 'Thursday 21 January', d: 'Suhoor ends at ' + this.f(z.N.fajr) + '. Bathe and go early for Jumuah at ' + this.f(z.N.dhuhr) + '.', open: () => this.nav(['calendar', 'day'], 'push', { dd: 14 + s.corr }), cta: s.alarm ? 'Alarm ' + this.f(z.N.fajr - s.lead) : 'Set alarm', set: () => this.setState({ alarm: !s.alarm }) }; }
s_alarm(z) { const s = this.state; return { t: this.f(z.N.fajr - s.lead), lead: s.lead, up: () => this.nav(['today', 'fasting'], 'push', { t: 1440 + z.N.fajr - s.lead + 2, alarm: false }), snooze: () => { this.nav(['lockw'], 'pop', { t: 1440 + z.N.fajr - s.lead }); this.say('Again in 9 minutes'); } }; }
s_share() { const s = this.state, L = [['Night', 'linear-gradient(#1C2860,#0B1026)', '#F3F0E6', 'rgba(127,168,232,.3)', '#1B2450', 'rgba(246,223,164,.4)', '#1C2860'], ['Day', 'linear-gradient(#A6CBF1,#EDF4FC)', '#17204A', 'rgba(255,255,255,.8)', '#33437F', 'rgba(255,255,255,.9)', '#A6CBF1'], ['Dawn', 'linear-gradient(#5B5E9C,#F0B27A)', '#14183A', 'rgba(255,255,255,.4)', '#3A3F78', 'rgba(255,240,210,.7)', '#E3A578']], l = L[s.look], a = AM[s.am]; return { sub: 'A card for family and friends', bg: l[1], ink: l[2], ln: l[3], dark: l[4], glow: l[5], moon: s.am === 'white' ? this.dark(176, 14, 20) : this.dark(PH[12], 14, 20), t: s.am === 'white' ? 'The White Days have begun' : a.n, d: s.am === 'white' ? 'Fast the 13th, 14th and 15th of the lunar month.' : a.what, ref: a.r[0], looks: L.map((x, i) => ({ n: x[0], c: x[6], b: s.look === i ? 'var(--gold)' : 'var(--sheet)', on: s.look === i, pick: () => this.setState({ look: i }) })), go: () => this.say('Your phone\u2019s share sheet opens here') }; }
/* ---- after Ramadan ---- */
s_quran() { const s = this.state, q = (s.sq || '').toLowerCase(); return { read: this.go('reader'), hifz: s.plan2 ? this.go('hifz') : this.go('setup'), hn: s.plan2 ? 'Hifz today' : 'Start memorising', hd: s.plan2 ? '3 portions, about 12 minutes' : 'A plan that ends on a real date', q: s.sq || '', type: (e) => this.setState({ sq: e.target.value }), list: SUR.filter((x) => x[1].toLowerCase().includes(q)).map((x) => ({ i: x[0], n: x[1], v: x[2], a: x[3], open: x[0] === 67 ? this.go('reader') : () => this.say('This sample holds Al-Mulk only') })) }; }
s_reader() {
const s = this.state;
return { bis: TX.fatiha1, tr: s.rdT, trT: () => this.setState({ rdT: !s.rdT }), fs: 27 + (s.a - 2) * 3, list: TX.mulk.map((ar, i) => ({ ar, en: TX.mulk_en[i], i: 'Verse ' + (i + 1) + (s.marks[i + 1] ? ', bookmarked' : ''), bg: s.rdP === i ? 'var(--cardon)' : 'transparent', al: 'Verse ' + (i + 1) + ', bookmark', tap: () => { this.setState((q) => ({ marks: q.marks[i + 1] ? {} : { [i + 1]: 1 } })); this.say(s.marks[i + 1] ? 'Bookmark removed' : 'Bookmarked verse ' + (i + 1)); } })), pl: s.rdP >= 0 ? 'Pause' : 'Play', pi: s.rdP >= 0 ? 'M7 5h4v14H7zM13 5h4v14h-4z' : 'M8 5l11 7-11 7z', now: s.rdP >= 0 ? 'Verse ' + (s.rdP + 1) : 'Listen', sub: s.rdP >= 0 ? 'Follow the lit verse. Silent in this sample' : 'Verses light up as they are read',
play: () => { if (this.rd) { clearInterval(this.rd); this.rd = null; return this.setState({ rdP: -1 }); } this.setState({ rdP: 0 }); this.rd = setInterval(() => { if (this.state.rdP >= TX.mulk.length - 1) { clearInterval(this.rd); this.rd = null; return this.setState({ rdP: -1 }); } this.setState((q) => ({ rdP: q.rdP + 1 })); }, 2400); }, hifz: this.go('setup') };
}
s_setup() {
const s = this.state, S = [['Al-Mulk', 30], ['Ya-Sin', 83], ['Al-Kahf', 110], ['Juz Amma', 564]], v = S[s.su][1], need = Math.ceil(v / s.pace), dt = new Date(Date.UTC(2027, 0, 22)); let left = need, g = 0; if (s.days.some(Boolean)) while (g < 6000) { if (s.days[(dt.getUTCDay() + 6) % 7]) left--; if (left <= 0) break; dt.setUTCDate(dt.getUTCDate() + 1); g++; }
const M = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'], any = s.days.some(Boolean);
return { sub: 'A pace you can keep', su: S.map((x, i) => ({ n: x[0], on: s.su === i, pick: () => this.setState({ su: i }) })), pace: s.pace, setP: (e) => this.setState({ pace: Number(e.target.value) }), warn: s.pace > 10 ? 'That is a lot to hold. Most people keep 3 to 5.' : 'Gentle enough to revise as well.', wc: s.pace > 10 ? 'var(--gold)' : 'var(--mut)', days: 'MTWTFSS'.split('').map((n, i) => ({ n, al: WDN[i], on: !!s.days[i], pick: () => this.setState({ days: s.days.map((x, j) => (j === i ? (x ? 0 : 1) : x)) }) })), end: any ? dt.getUTCDate() + ' ' + M[dt.getUTCMonth()] + ' ' + dt.getUTCFullYear() : 'Choose a day', info: v + ' verses in ' + need + ' sittings', go: () => (any ? this.nav(['quran', 'hifz'], 'push', { plan2: true, hp: 0, hw: 0 }) : this.say('Choose at least one day')) };
}
s_hifz() {
const s = this.state, P = [['New', 'Al-Mulk, verse 1', 'Learn it today', TX.mulk[0]], ['Recent', 'Al-Mulk, verse 2', 'Learned yesterday', TX.mulk[1]], ['Old', 'Al-Ikhlas', 'Last revised 12 days ago', TX.quls[0]]], p = P[s.hp], w = p[3].split(' '), all = s.hw >= w.length, nx = (m) => () => { if (s.hp < 2) { this.setState({ hp: s.hp + 1, hw: 0 }); this.say(m); } else { this.nav(['quran'], 'pop', { hp: 0, hw: 0 }); this.say('Done for today. May it stay with you.'); } };
return { sub: 'Three portions, about 12 minutes', parts: P.map((x, i) => ({ n: x[0], on: s.hp === i, pick: () => this.setState({ hp: i, hw: 0 }) })), t: p[1], d: p[2], pos: s.hp + 1 + ' of 3', words: w.map((t, i) => ({ t, f: i < s.hw ? 'blur(0px)' : 'blur(9px)', o: i < s.hw ? 1 : 0.4 })), hint: all ? 'How did it go?' : 'Say it, then tap for the next word', reveal: () => (all ? this.setState({ hw: 0 }) : this.setState({ hw: s.hw + 1 })), grade: [{ n: 'Again', d: 'today', pick: () => { this.setState({ hw: 0 }); this.say('Once more, slowly'); } }, { n: 'Shaky', d: 'tomorrow', pick: nx('Back tomorrow') }, { n: 'Easy', d: 'in 5 days', pick: nx('Back in 5 days') }], map: this.go('map'), setup: this.go('setup') };
}
s_map() { const s = this.state, V = [3, 3, 2, 3, 2, 2, 3, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0, 0, 0], N = ['Not started', 'Weak', 'Good', 'Strong'], D = ['Your plan reaches it later.', 'Last revised 19 days ago. Two mistakes.', 'Last revised 8 days ago. One pause.', 'Last revised 3 days ago. No mistakes.'], k = V[s.mp]; return { sub: 'Juz 29, pages 562 to 581', cells: V.map((v, i) => ({ n: 562 + i, al: 'Page ' + (562 + i) + ', ' + N[v], f: v ? 'var(--m' + v + ')' : 'transparent', c: v === 3 ? '#1A1A2E' : 'var(--ink)', b: s.mp === i ? 'var(--gold)' : v ? 'transparent' : 'var(--line)', pick: () => this.setState({ mp: i }) })), t: 'Page ' + (562 + s.mp), s: N[k], d: D[k], go: () => this.nav(['quran', 'hifz'], 'pop', { hp: 2, hw: 0 }) }; }
s_pro() { const s = this.state; return { list: [['Hifz plan', 'Portions, reviews and the page map'], ['Backup', 'Your history on a new phone'], ['Family', 'One plan for your household']].map((x, i) => ({ n: x[0], d: x[1], bt: i ? '1px solid var(--line)' : '0' })), plans: ['Monthly', 'Yearly'].map((n, i) => ({ n, on: s.plan === i, pick: () => this.setState({ plan: i }) })), go: () => this.say('The store\u2019s payment sheet opens here') }; }
renderVals() {
const s = this.state, z = this.now(), id = this.top(), vis = [id, s.leaving].filter(Boolean), on = {}, cl = {}, v = {};
vis.forEach((k) => { on[k] = true; cl[k] = k === id ? 'in-' + s.dir : 'leave'; v[k] = this['s_' + k](z); });
const wall = ['lockw', 'live', 'reminder', 'alarm'].includes(id), deep = ['welcome', 'counter', 'complete', 'free'].includes(id), T0 = TABS.filter((k) => k !== 'quran' || s.later), O = ['location', 'timecheck', 'school', 'pick', 'reminders'], oi = O.indexOf(id), ob = oi >= 0 && s.stack[0] === 'welcome', u = (oi + 1) / 6, bx = 6 + 224 * u, by = (1 - u) * (1 - u) * 40 + 2 * u * (1 - u) * -16 + u * u * 40;
return { mode: z.mode, on, cl, v, back: () => this.back(), flipMode: () => this.setState({ th: z.mode === 'day' ? 'night' : 'day' }), modeLabel: z.mode === 'day' ? 'Switch to the night look' : 'Switch to the day look', wallO: wall ? 1 : 0, deepO: deep ? 1 : 0, skyO: wall ? 0 : 1, light: wall ? 'night' : z.mode,
showTabs: T0.includes(id) ? 'translateY(0)' : 'translateY(90px)', tabs: T0.map((k) => ({ n: { today: 'Today', calendar: 'Calendar', quran: 'Quran', sets: 'Zikr', week: 'You' }[k], d: IC[k], cur: k === id ? 'page' : 'false', go: this.tab(k) })), obShow: oi >= 0, obArc: ob ? 1 : 0, obT: 'translate(' + bx.toFixed(1) + 'px,' + by.toFixed(1) + 'px)', obDash: (u * 250).toFixed(0), toast: s.toast, hasToast: !!s.toast, banner: s.banner, bannerGo: () => { this.setState({ banner: false }); this.nav(['calendar', 'day'], 'push', { dd: 14 + s.corr }); }, bannerX: () => this.setState({ banner: false }), sheet: !!s.sheet, sheetN: s.sheet ? AM[s.sheet].n : '', sheetX: () => this.setState({ sheet: null }), sheetL: s.sheet ? s.three.map((k) => ({ n: AM[k].n, d: AM[k].w, pick: () => { this.setState({ three: s.three.map((x) => (x === k ? s.sheet : x)), sheet: null }); this.say('Swapped'); } })) : [], remT: this.f(z.D.maghrib + 30), remD: 'Second White Day. Suhoor ends at ' + this.f(z.N.fajr) + '.' };
}
