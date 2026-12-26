// PeakLife web app — same design as the iOS build, runs in any phone browser.
// Data lives in localStorage on this device. No account, no server.

const DAY = 86400000;
const KEY = "peaklife.web.v1";

const ICONS = {
  home: "M3 11.5 12 4l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z",
  gym: "M6.5 6.5v11M3.5 9v6M17.5 6.5v11M20.5 9v6M6.5 12h11",
  moon: "M20.5 13.5A8.5 8.5 0 1 1 10.5 3.5a6.6 6.6 0 0 0 10 10z",
  food: "M7 3v8a2 2 0 0 0 4 0V3M9 11v10M16 3c-1.6 1.6-2.2 3.4-2.2 5.4S14.4 12 16 12s2.2-1.6 2.2-3.6S17.6 4.6 16 3ZM16 12v9",
  chart: "M4 20V5M4 20h16M8 17v-5M12.5 17V9M17 17v-7",
  flame: "M12 3c3 4 5 5.5 5 9a5 5 0 0 1-10 0c0-2 .8-3.2 2-4.2 0 2 .8 3 2 3 .8-1.8.8-5 1-7.8Z",
  water: "M12 3.2s6 6.4 6 10.3A6 6 0 0 1 6 13.5c0-3.9 6-10.3 6-10.3Z",
  check: "M4.5 12.5l4.5 4.5L19.5 6.5",
  plus: "M12 5v14M5 12h14",
  minus: "M5 12h14",
  close: "M6.5 6.5l11 11M17.5 6.5l-11 11",
  user: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM4.5 20.5a7.5 7.5 0 0 1 15 0",
  face: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18ZM9 10h.01M15 10h.01M8.8 14.5a4 4 0 0 0 6.4 0",
  timer: "M12 21a7.5 7.5 0 1 0 0-15 7.5 7.5 0 0 0 0 15ZM12 10.5V14l2.5 1.5M9.5 2.5h5",
  lock: "M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3",
  chev: "M9 5.5l6.5 6.5L9 18.5",
  sparkles: "M12 3l1.8 4.7L18.5 9.5 13.8 11.3 12 16l-1.8-4.7L5.5 9.5l4.7-1.8zM18.5 15.5l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9z",
  scale: "M4.5 20.5h15M7 20.5V9.5a5 5 0 0 1 10 0v11M10 7.5h4",
  bed: "M3.5 18.5V8M3.5 12h17v6.5M8 12V9.5h4V12",
  quote: "M9 6c-3 1.5-4 4-4 7v5h6v-6H7.5c0-2 .6-3.2 2.5-4.2zM19 6c-3 1.5-4 4-4 7v5h6v-6h-3.5c0-2 .6-3.2 2.5-4.2z",
};

function icon(name, size = 16, extra = "") {
  const fill = name === "play" ? "currentColor" : "none";
  return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="${fill}" stroke="currentColor"
    stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" style="flex:none;${extra}" aria-hidden="true"
    ><path d="${ICONS[name]}"/></svg>`;
}

// ---------- helpers ----------
const $ = (sel, el = document) => el.querySelector(sel);
const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const clamp = (v, a = 0, b = 1) => Math.min(Math.max(v, a), b);
const iso = (d) => new Date(d).toISOString();
const daysAgo = (n) => iso(Date.now() - n * DAY);
const sameDay = (a, b) => new Date(a).toDateString() === new Date(b).toDateString();
const isToday = (d) => sameDay(d, Date.now());
const pct = (v) => Math.round(clamp(v) * 100);
const fmtHours = (v) => {
  const m = Math.round(v * 60);
  return `${Math.floor(m / 60)}h ${m % 60}m`;
};
const fmtDur = (min) => (min >= 60 ? `${Math.floor(min / 60)}h ${min % 60}m` : `${min}m`);
const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const WDAYS = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
const shortDate = (d) => {
  const x = new Date(d);
  return `${x.getDate()} ${MONTHS[x.getMonth()]}`;
};
const relDate = (d) => (isToday(d) ? "Today" : sameDay(d, Date.now() - DAY) ? "Yesterday" : shortDate(d));
const longDate = () => {
  const x = new Date();
  return `${WDAYS[x.getDay()]} ${x.getDate()} ${MONTHS[x.getMonth()]}`.toUpperCase();
};

// ---------- seed data ----------
function seed() {
  const hours = [7.4, 6.8, 8.1, 7.0, 6.2, 7.8, 7.3];
  const scores = [82, 71, 90, 76, 64, 86, 80];
  return {
    onboarded: false,
    goals: ["body", "sleep", "diet"],
    sleepGoal: 8,
    weight: 78,
    streak: 12,
    water: 5,
    waterGoal: 10,
    targets: { calories: 2500, protein: 180, carbs: 260, fat: 75 },
    workouts: [
      {
        id: "w1", title: "Push Day", focus: "Chest · Shoulders · Triceps", date: daysAgo(0),
        duration: 52, calories: 410,
        exercises: [
          { name: "Barbell Bench Press", sets: 4, reps: 8, kg: 70 },
          { name: "Incline Dumbbell Press", sets: 3, reps: 10, kg: 22 },
          { name: "Cable Fly", sets: 3, reps: 12, kg: 15 },
        ],
      },
      {
        id: "w2", title: "Pull Day", focus: "Back · Biceps", date: daysAgo(2), duration: 48, calories: 380,
        exercises: [
          { name: "Lat Pulldown", sets: 4, reps: 10, kg: 55 },
          { name: "Barbell Row", sets: 3, reps: 8, kg: 60 },
        ],
      },
      {
        id: "w3", title: "Leg Day", focus: "Quads · Glutes", date: daysAgo(4), duration: 61, calories: 520,
        exercises: [
          { name: "Back Squat", sets: 4, reps: 6, kg: 90 },
          { name: "Romanian Deadlift", sets: 3, reps: 10, kg: 70 },
        ],
      },
    ],
    sleep: hours.map((h, i) => ({
      date: daysAgo(6 - i), hours: h, score: scores[i],
      bedtime: i % 2 === 0 ? "23:10" : "23:45", wake: i % 2 === 0 ? "06:45" : "07:05",
    })),
    meals: [
      { id: "m1", name: "Greek yogurt, berries, oats", slot: "Breakfast", calories: 420, protein: 28, carbs: 52, fat: 9 },
      { id: "m2", name: "Grilled chicken and rice", slot: "Lunch", calories: 720, protein: 52, carbs: 82, fat: 16 },
    ],
    habits: [
      { id: "h1", title: "Walk 8,000 steps", icon: "gym", streak: 12, target: 7, done: true, tint: "var(--lime)" },
      { id: "h2", title: "No screens after 22:30", icon: "moon", streak: 4, target: 6, done: false, tint: "var(--sleep)" },
      { id: "h3", title: "Drink 2.5 L water", icon: "water", streak: 9, target: 7, done: false, tint: "var(--water)" },
      { id: "h4", title: "10 min stretch", icon: "face", streak: 3, target: 5, done: false, tint: "var(--mind)" },
    ],
    skin: [
      { id: "s1", title: "Cleanser", time: "AM", done: true },
      { id: "s2", title: "Vitamin C serum", time: "AM", done: true },
      { id: "s3", title: "SPF 50", time: "AM", done: false },
      { id: "s4", title: "Retinol", time: "PM", done: false },
    ],
    posture: [
      { id: "p1", title: "Wall slides", minutes: 3, done: false },
      { id: "p2", title: "Chin tucks", minutes: 2, done: false },
      { id: "p3", title: "Hip flexor stretch", minutes: 4, done: false },
    ],
    focus: [
      { label: "Deep work", minutes: 25, date: daysAgo(0) },
      { label: "Reading", minutes: 25, date: daysAgo(1) },
    ],
    measurements: [78.4, 77.9, 78.1, 77.6, 77.8, 77.4].map((w, i) => ({
      date: daysAgo((5 - i) * 7), kg: w, fat: 18.6 - i * 0.2, waist: 84 - i * 0.4,
    })),
    exercises: [
      { name: "Barbell Bench Press", muscle: "Chest" },
      { name: "Back Squat", muscle: "Legs" },
      { name: "Deadlift", muscle: "Back" },
      { name: "Pull Up", muscle: "Back" },
      { name: "Overhead Press", muscle: "Shoulders" },
      { name: "Lunges", muscle: "Legs" },
      { name: "Plank", muscle: "Core" },
      { name: "Face Pull", muscle: "Shoulders" },
    ],
  };
}

let s = load();
let tab = "home";
let filter = "All";
let obStep = 0;

function load() {
  try {
    const raw = localStorage.getItem(KEY);
    if (raw) return Object.assign(seed(), JSON.parse(raw));
  } catch (e) {}
  return seed();
}
function save() {
  try { localStorage.setItem(KEY, JSON.stringify(s)); } catch (e) {}
}

// ---------- derived ----------
function metrics() {
  const todayMin = s.workouts.filter((w) => isToday(w.date)).reduce((a, w) => a + w.duration, 0);
  const last = s.sleep[s.sleep.length - 1];
  const sleepHours = last ? last.hours : 0;
  const sleepScore = last ? last.score : 0;
  const eaten = s.meals.reduce((a, m) => a + m.calories, 0);
  const protein = s.meals.reduce((a, m) => a + m.protein, 0);
  const habitsDone = s.habits.filter((h) => h.done).length;
  const focusMin = s.focus.filter((f) => isToday(f.date)).reduce((a, f) => a + f.minutes, 0);
  const bodyV = clamp(todayMin / 45);
  const sleepV = clamp(sleepScore / 100);
  const dietV = clamp(1 - Math.abs(eaten + 600 - s.targets.calories) / s.targets.calories);
  const mindV = clamp(focusMin / 60 + (s.habits.length ? habitsDone / s.habits.length : 0) * 0.4);
  const total = Math.round(((bodyV + sleepV + dietV + mindV) / 4) * 100);
  const label = total < 40 ? "Getting started" : total < 60 ? "Building" : total < 80 ? "On track" : total < 95 ? "Strong day" : "Peak day";
  return {
    todayMin, sleepHours, sleepScore, eaten, protein, habitsDone, focusMin, total, label,
    bodyV, sleepV, dietV, mindV,
    pillows: [
      { title: "Body", value: `${todayMin} / 45 min`, p: bodyV, tint: "var(--lime)", icon: "gym" },
      { title: "Sleep", value: `${sleepHours.toFixed(1)} / ${s.sleepGoal} h`, p: clamp(sleepHours / s.sleepGoal), tint: "var(--sleep)", icon: "moon" },
      { title: "Food", value: `${eaten} / ${s.targets.calories} kcal`, p: dietV, tint: "var(--diet)", icon: "food" },
      { title: "Mind", value: `${focusMin} / 60 min focus`, p: mindV, tint: "var(--mind)", icon: "timer" },
    ],
  };
}

function weekBars(todayScore) {
  const base = [64, 71, 58, 79, 82, 74, todayScore];
  return base.map((v) => clamp(v / 100));
}

// ---------- components ----------
function ring(p, size, stroke, color, mid = "") {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  return `<div class="ring" style="width:${size}px;height:${size}px">
    <svg width="${size}" height="${size}">
      <circle cx="${size / 2}" cy="${size / 2}" r="${r}" fill="none" stroke="rgba(255,255,255,0.08)" stroke-width="${stroke}"/>
      <circle cx="${size / 2}" cy="${size / 2}" r="${r}" fill="none" stroke="${color}" stroke-width="${stroke}"
        stroke-linecap="round" stroke-dasharray="${c}" stroke-dashoffset="${c * (1 - clamp(p))}"
        style="transition:stroke-dashoffset .6s ease"/>
    </svg>
    <div class="mid">${mid}</div>
  </div>`;
}

function photo(src, height, inner, cls = "") {
  return `<div class="photo ${cls}" style="height:${height}px">
    <img src="img/${src}.jpg" alt="" loading="lazy" />
    <div class="inner">${inner}</div>
  </div>`;
}

function bars(values, labels, color, activeIndex = -1) {
  return `<div class="bars">${values
    .map((v, i) => `<div class="col"><div class="bar" style="height:${Math.max(v * 78, 6)}px;background:${i === activeIndex || activeIndex < 0 ? color : "rgba(255,255,255,0.12)"};opacity:${activeIndex < 0 ? 0.35 + v * 0.65 : 1}"></div><div class="lab">${labels[i]}</div></div>`)
    .join("")}</div>`;
}

function legendRow(p) {
  return `<div><div class="top"><b>${p.title}</b><span>${esc(p.value)}</span></div>
    <div class="track"><i style="width:${pct(p.p)}%;background:${p.tint}"></i></div></div>`;
}

function quickAction(label, ic, tint, act) {
  return `<button data-act="${act}"><span class="circle" style="background:${tint}22;color:${tint}">${icon(ic, 17)}</span>${label}</button>`;
}

function header(title, sub) {
  const m = metrics();
  return `<div class="head">
    <div class="grow">
      <p class="eyebrow">${sub || longDate()}</p>
      <h1 class="h1">${title}</h1>
    </div>
    ${title === "Good morning" || title === "Good afternoon" || title === "Good evening"
      ? `<span class="pill">${icon("flame", 12, "color:var(--lime)")}<span class="num">${s.streak}</span></span>
         <button class="avatar" data-act="sheet-profile">A</button>`
      : `<span class="pill">${icon("flame", 12, "color:var(--lime)")}<span class="num">${s.streak}</span></span>
         <button class="avatar" data-act="sheet-profile">A</button>`}
  </div>`;
}

function greeting() {
  const h = new Date().getHours();
  return h < 12 && h >= 5 ? "Good morning" : h < 18 && h >= 12 ? "Good afternoon" : "Good evening";
}

function sectionHead(title, action, act) {
  return `<div class="between"><h2 class="h2">${title}</h2>
    ${action ? `<button class="tiny" data-act="${act}" style="display:flex;align-items:center;gap:2px;font-size:13px;font-weight:600">${action}${icon("chev", 12)}</button>` : ""}</div>`;
}

// ---------- screens ----------
function homeScreen() {
  const m = metrics();
  const avg = Math.round((m.total + 64 + 71 + 58 + 79 + 82 + 74) / 7);
  return `<div class="screen stack">
    ${header(greeting())}

    <div class="card up stack">
      <div class="between"><div><h2 class="h2">Daily score</h2><p class="tiny">${m.label}</p></div><span class="tag">Live</span></div>
      <div class="row" style="gap:18px;align-items:center">
        ${ring(m.total / 100, 124, 13, "var(--lime)", `<div class="big num">${m.total}</div><div class="cap">out of 100</div>`)}
        <div class="legend">${m.pillows.map(legendRow).join("")}</div>
      </div>
    </div>

    ${photo("streets", 186, `
      <span class="tag">${m.todayMin > 0 ? "Done today" : "Today's focus"}</span>
      <h2 style="font-size:24px;font-weight:800;margin:8px 0 6px">${m.todayMin > 0 ? "Session logged" : "Push day"}</h2>
      <p>${m.todayMin > 0 ? `${m.todayMin} min of training. Recovery is part of the plan.` : "Chest, shoulders and triceps. 45 minutes, 5 exercises."}</p>
      <button class="btn-sm" style="margin-top:12px" data-act="sheet-workout">${icon("plus", 14)} Log a workout</button>`, "bleed")}

    <div class="grid2">
      ${m.pillows.map((p) => `<div class="pillar">
        <div class="between" style="color:${p.tint}">${icon(p.icon, 14)}<span class="tiny num">${pct(p.p)}%</span></div>
        <div class="h2" style="font-size:13px;margin-top:8px">${p.title}</div>
        <div class="val">${esc(p.value)}</div>
        <div class="track"><i style="width:${Math.max(pct(p.p), 4)}%;background:${p.tint}"></i></div>
      </div>`).join("")}
    </div>

    <div class="quick">
      ${quickAction("Meal", "food", "var(--diet)", "sheet-meal")}
      ${quickAction("Sleep", "moon", "var(--sleep)", "sheet-sleep")}
      ${quickAction("Skin", "face", "var(--mind)", "sheet-appearance")}
      ${quickAction("Focus", "timer", "var(--lime)", "sheet-habits")}
    </div>

    ${photo("water", 140, `<div class="between" style="align-items:flex-end">
      <div>
        <span class="tag" style="color:var(--water);background:rgba(79,209,224,.16)">Water</span>
        <h2 style="font-size:26px;font-weight:800;margin:8px 0 2px" class="num">${(s.water * 0.25).toFixed(2)} L</h2>
        <p>${s.water} of ${s.waterGoal} glasses · 250 ml each</p>
      </div>
      <div style="display:flex;gap:8px">
        <button class="icon-btn" data-act="water-minus" aria-label="Remove a glass of water">${icon("minus", 18)}</button>
        <button class="icon-btn water-add" data-act="water-add" aria-label="Add a glass of water">${icon("plus", 18)}</button>
      </div>
    </div>`)}

    <div class="card stack">
      ${sectionHead("Habits", "All habits", "sheet-habits")}
      ${s.habits.slice(0, 3).map(habitRow).join("")}
    </div>

    <div class="card stack">
      ${sectionHead("This week", "Report", "tab:progress")}
      ${bars(weekBars(m.total), ["M", "T", "W", "T", "F", "S", "S"], "var(--lime)")}
      <div class="between"><span class="tiny">Average</span><b class="num" style="font-size:12px">${avg} / 100</b></div>
    </div>

    <div class="card row" style="align-items:flex-start;gap:10px">
      <span style="color:var(--lime)">${icon("quote", 14)}</span>
      <div><p class="tiny" style="font-weight:600">Today's note</p>
      <p style="font-size:13px;margin:4px 0 0">Hit 180 g protein on three more days this week.</p></div>
    </div>
  </div>`;
}

function habitRow(h) {
  return `<div class="item">
    <span class="icon-dot" style="background:${h.tint}22;color:${h.tint}">${icon(h.icon, 13)}</span>
    <div class="grow"><div style="font-size:13px;font-weight:600">${esc(h.title)}</div>
      <div class="tiny">${h.streak} day streak · ${h.target}× a week</div></div>
    <button class="check ${h.done ? "on" : ""}" data-act="habit:${h.id}" aria-label="Toggle ${esc(h.title)}">
      <i style="${h.done ? `background:${h.tint};border-color:${h.tint}` : ""}">${h.done ? `<span style="color:#070807">${icon("check", 12)}</span>` : ""}</i>
    </button>
  </div>`;
}

function gymScreen() {
  const totalMin = s.workouts.reduce((a, w) => a + w.duration, 0);
  const volume = s.workouts.reduce((a, w) => a + w.exercises.reduce((b, e) => b + e.sets * e.reps * e.kg, 0), 0);
  const muscles = ["All", ...new Set(s.exercises.map((e) => e.muscle))];
  const list = filter === "All" ? s.exercises : s.exercises.filter((e) => e.muscle === filter);
  return `<div class="screen stack">
    ${header("Gym", "Training")}
    ${photo("kettlebell", 170, `
      <span class="tag">Next up</span>
      <h2 style="font-size:24px;font-weight:800;margin:8px 0 6px">Push day</h2>
      <p>Chest, shoulders and triceps. 5 exercises, 45 minutes.</p>
      <button class="btn-sm" style="margin-top:12px" data-act="sheet-workout">${icon("plus", 14)} Log session</button>`, "bleed")}

    <div class="grid2">
      <div class="metric"><div class="k">${icon("gym", 12)}Sessions</div><div class="v">${s.workouts.length}</div></div>
      <div class="metric"><div class="k">${icon("timer", 12)}Time</div><div class="v">${fmtDur(totalMin)}</div></div>
      <div class="metric"><div class="k">${icon("scale", 12)}Volume</div><div class="v">${(volume / 1000).toFixed(1)}k kg</div></div>
      <div class="metric"><div class="k">${icon("flame", 12)}Calories</div><div class="v">${s.workouts.reduce((a, w) => a + w.calories, 0)}</div></div>
    </div>

    <div class="card stack">
      ${sectionHead("Recent workouts")}
      ${s.workouts.slice(0, 5).map((w) => `<div class="item" style="align-items:flex-start">
        <span class="icon-dot" style="background:rgba(198,242,78,.14);color:var(--lime)">${icon("gym", 14)}</span>
        <div class="grow">
          <div class="between"><b style="font-size:14px">${esc(w.title)}</b><span class="tiny">${relDate(w.date)}</span></div>
          <div class="tiny" style="margin:2px 0 6px">${esc(w.focus)} · ${w.duration} min · ${w.calories} kcal</div>
          ${w.exercises.map((e) => `<div class="between" style="font-size:11px;color:var(--text-2);padding:2px 0">
            <span>${esc(e.name)}</span><span class="num">${e.sets}×${e.reps} · ${e.kg} kg</span></div>`).join("")}
          <div class="tiny" style="margin-top:6px">Volume ${Math.round(w.exercises.reduce((a, e) => a + e.sets * e.reps * e.kg, 0)).toLocaleString()} kg</div>
        </div>
      </div>`).join("")}
    </div>

    <div class="card stack">
      ${sectionHead("Exercise library")}
      <div class="chips">${muscles.map((mu) => `<button class="chip ${mu === filter ? "on" : ""}" data-act="filter:${mu}">${mu}</button>`).join("")}</div>
      ${list.map((e) => `<div class="item"><span class="icon-dot" style="background:rgba(255,255,255,.06);color:var(--text-2)">${icon("gym", 13)}</span>
        <div class="grow"><div style="font-size:13px;font-weight:600">${esc(e.name)}</div><div class="tiny">${esc(e.muscle)}</div></div>
        <button class="btn-ghost" style="min-height:34px;padding:0 12px;font-size:12px" data-act="sheet-workout">Log</button></div>`).join("")}
    </div>

    <button class="btn-primary" data-act="sheet-workout">${icon("plus", 16)} Log a workout</button>
  </div>`;
}

function sleepScreen() {
  const last = s.sleep[s.sleep.length - 1] || { hours: 0, score: 0, bedtime: "-", wake: "-" };
  const avg = s.sleep.reduce((a, x) => a + x.hours, 0) / (s.sleep.length || 1);
  return `<div class="screen stack">
    ${header("Sleep", "Recovery")}
    ${photo("sleep", 210, `
      <div class="between" style="align-items:flex-end">
        <div>
          <span class="tag" style="color:var(--sleep);background:rgba(124,156,255,.18)">Last night</span>
          <h2 style="font-size:34px;font-weight:800;margin:8px 0 2px" class="num">${fmtHours(last.hours)}</h2>
          <p>${last.bedtime} → ${last.wake} · score ${last.score}</p>
        </div>
        ${ring(last.score / 100, 76, 8, "var(--sleep)", `<div style="font-size:20px;font-weight:800" class="num">${last.score}</div>`)}
      </div>`, "bleed")}

    <div class="grid2">
      <div class="metric"><div class="k">${icon("bed", 12)}7-day average</div><div class="v" style="color:var(--sleep)">${fmtHours(avg)}</div></div>
      <div class="metric"><div class="k">${icon("moon", 12)}Goal</div><div class="v">${s.sleepGoal} h</div></div>
    </div>

    <div class="card stack">
      ${sectionHead("This week")}
      ${bars(s.sleep.map((x) => x.hours / 10), s.sleep.map((x) => WDAYS[new Date(x.date).getDay()][0]), "var(--sleep)")}
      <div class="between"><span class="tiny">Deep sleep</span><b class="num" style="font-size:12px">${fmtHours(avg * 0.22)}</b></div>
      <div class="between"><span class="tiny">REM</span><b class="num" style="font-size:12px">${fmtHours(avg * 0.21)}</b></div>
    </div>

    <div class="card stack">
      ${sectionHead("Sleep log")}
      ${s.sleep.slice().reverse().map((x) => `<div class="item">
        <span class="icon-dot" style="background:rgba(124,156,255,.14);color:var(--sleep)">${icon("moon", 13)}</span>
        <div class="grow"><div style="font-size:13px;font-weight:600">${relDate(x.date)}</div>
          <div class="tiny">${x.bedtime} → ${x.wake}</div></div>
        <div style="text-align:right"><div class="num" style="font-size:14px;font-weight:700">${x.hours.toFixed(1)} h</div>
          <div class="tiny">score ${x.score}</div></div>
      </div>`).join("")}
    </div>

    <button class="btn-primary" data-act="sheet-sleep">${icon("plus", 16)} Log last night</button>
  </div>`;
}

function foodScreen() {
  const m = metrics();
  const t = s.targets;
  const macro = (label, value, goal, color) => `<div style="flex:1;text-align:center">
    <div class="num" style="font-size:15px;font-weight:700;color:${color}">${Math.round(value)}<span style="font-size:10px;color:var(--text-3)">/${goal}g</span></div>
    <div class="tiny" style="margin-top:2px">${label}</div>
    <div class="track" style="margin-top:6px"><i style="width:${pct(value / goal)}%;background:${color}"></i></div>
  </div>`;
  return `<div class="screen stack">
    ${header("Food", "Nutrition")}
    ${photo("gymmeal", 178, `
      <span class="tag" style="color:var(--diet);background:rgba(255,179,92,.18)">Today</span>
      <h2 style="font-size:30px;font-weight:800;margin:8px 0 2px" class="num">${Math.max(t.calories - m.eaten, 0)} kcal</h2>
      <p>${m.eaten} eaten of ${t.calories} · ${Math.round(m.protein)} g protein</p>`, "bleed")}

    <div class="card stack">
      ${sectionHead("Macros", "Targets", "sheet-profile")}
      <div class="row" style="gap:14px">${macro("Protein", m.protein, t.protein, "var(--lime)")}${macro("Carbs", s.meals.reduce((a, x) => a + x.carbs, 0), t.carbs, "var(--diet)")}${macro("Fat", s.meals.reduce((a, x) => a + x.fat, 0), t.fat, "var(--mind)")}</div>
    </div>

    <div class="card stack">
      ${sectionHead("Meals")}
      ${s.meals.map((meal) => `<div class="item">
        <span class="icon-dot" style="background:rgba(255,179,92,.14);color:var(--diet)">${icon("food", 13)}</span>
        <div class="grow"><div style="font-size:13px;font-weight:600">${esc(meal.name)}</div>
          <div class="tiny">${esc(meal.slot)} · ${meal.protein} g protein · ${meal.carbs} g carbs</div></div>
        <b class="num" style="font-size:13px">${meal.calories}</b>
      </div>`).join("")}
      ${s.meals.length === 0 ? `<p class="muted" style="padding:12px 0">No meals yet today.</p>` : ""}
    </div>

    ${photo("meal", 175, `<div><span class="tag" style="color:var(--diet);background:rgba(255,179,92,.18)">Log food</span>
      <h2 style="font-size:20px;font-weight:800;margin:8px 0 4px">Add a meal in 10 seconds</h2>
      <p>Name, calories and protein. The daily score updates at once.</p></div>`)}

    <div class="card stack">
      ${sectionHead("Water")}
      <div class="row" style="gap:14px">
        ${ring(s.water / s.waterGoal, 52, 6, "var(--water)", `<span style="color:var(--water)">${icon("water", 15)}</span>`)}
        <div class="grow"><div style="font-size:13px;font-weight:600">${(s.water * 0.25).toFixed(2)} L</div>
          <div class="tiny">${s.water} of ${s.waterGoal} glasses</div></div>
        <button class="icon-btn" data-act="water-minus" aria-label="Remove a glass of water">${icon("minus", 17)}</button>
        <button class="icon-btn water-add" data-act="water-add" aria-label="Add a glass of water">${icon("plus", 17)}</button>
      </div>
    </div>

    <button class="btn-primary" data-act="sheet-meal">${icon("plus", 16)} Log a meal</button>
  </div>`;
}

function sparkline(values) {
  const min = Math.min(...values) - 0.3;
  const max = Math.max(...values) + 0.3;
  const pts = values.map((v, i) => {
    const x = (i / (values.length - 1)) * 300;
    const y = 62 - ((v - min) / (max - min)) * 54;
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });
  return `<svg class="spark" viewBox="0 0 300 70" preserveAspectRatio="none">
    <polyline points="${pts.join(" ")}" fill="none" stroke="var(--lime)" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
  </svg>`;
}

function progressScreen() {
  const m = metrics();
  const weights = s.measurements.map((x) => x.kg);
  const delta = (weights[weights.length - 1] - weights[0]).toFixed(1);
  const avgScore = Math.round((64 + 71 + 58 + 79 + 82 + 74 + m.total) / 7);
  return `<div class="screen stack">
    ${header("Progress", "Your trend")}

    ${photo("pushup", 200, `<div><span class="tag">6 week view</span>
      <h2 style="font-size:24px;font-weight:800;margin:8px 0 2px">Consistency beats intensity</h2>
      <p>${Math.abs(delta)} kg ${delta <= 0 ? "down" : "up"} since you started tracking.</p></div>`, "bleed")}

    <div class="card up stack">
      <div class="between"><div><h2 class="h2">Daily score</h2><p class="tiny">${m.label}</p></div><span class="tag">Live</span></div>
      <div class="row" style="gap:18px;align-items:center">
        ${ring(m.total / 100, 118, 12, "var(--lime)", `<div class="big num">${m.total}</div><div class="cap">out of 100</div>`)}
        <div class="legend">${m.pillows.map(legendRow).join("")}</div>
      </div>
    </div>

    <div class="card stack">
      ${sectionHead("This week")}
      ${bars(weekBars(m.total), ["M", "T", "W", "T", "F", "S", "S"], "var(--lime)")}
      <div class="between"><span class="tiny">Average</span><b class="num" style="font-size:12px">${avgScore} / 100</b></div>
    </div>

    <div class="card stack">
      ${sectionHead("Body weight")}
      ${sparkline(weights)}
      <div class="between"><span class="tiny">${shortDate(s.measurements[0].date)}</span>
        <b class="num" style="font-size:18px">${weights[weights.length - 1].toFixed(1)} kg</b>
        <span class="tiny">${shortDate(s.measurements[s.measurements.length - 1].date)}</span></div>
      ${s.measurements.slice().reverse().map((x) => `<div class="item">
        <span class="icon-dot" style="background:rgba(255,255,255,.06);color:var(--text-2)">${icon("scale", 13)}</span>
        <div class="grow"><div style="font-size:13px;font-weight:600">${shortDate(x.date)}</div>
          <div class="tiny">${x.fat.toFixed(1)}% fat · waist ${x.waist.toFixed(1)} cm</div></div>
        <b class="num" style="font-size:13px">${x.kg.toFixed(1)} kg</b>
      </div>`).join("")}
    </div>

    <div class="card stack">
      ${sectionHead("Weekly report")}
      <div class="grid2">
        <div class="metric"><div class="k">Workouts</div><div class="v">4</div></div>
        <div class="metric"><div class="k">Avg sleep</div><div class="v">7.2 h</div></div>
        <div class="metric"><div class="k">Avg calories</div><div class="v">2180</div></div>
        <div class="metric"><div class="k">Avg score</div><div class="v" style="color:var(--lime)">${avgScore}</div></div>
      </div>
      <p style="font-size:13px;margin:0">Sleep and training are up. Food is the weak link.</p>
      <p class="tiny" style="color:var(--lime)">Focus: hit 180 g protein on three more days.</p>
    </div>

    ${photo("cycle", 180, `<div><span class="tag" style="color:var(--mind);background:rgba(192,132,252,.18)">Skin & posture</span>
      <h2 style="font-size:19px;font-weight:800;margin:8px 0 4px">Daily care for your face and body</h2>
      <p>${s.skin.filter((x) => x.done).length} of ${s.skin.length} skin steps done today.</p></div>`)}

    <button class="btn-primary" data-act="sheet-appearance">${icon("face", 16)} Open skin & posture</button>
  </div>`;
}

// ---------- sheets ----------
function sheetBody(kind) {
  if (kind === "profile") {
    const toggle = (key, label, sub, val) => `<div class="item"><div class="grow"><div style="font-size:13px;font-weight:600">${label}</div>
      <div class="tiny">${sub}</div></div>
      <button data-act="toggle-setting:${key}" aria-label="${label}" style="flex:none">
        <span style="width:44px;height:26px;border-radius:999px;position:relative;display:block;background:${val ? "var(--lime)" : "rgba(255,255,255,.14)"}">
        <span style="position:absolute;top:3px;${val ? "right:3px" : "left:3px"};width:20px;height:20px;border-radius:50%;background:${val ? "#070807" : "#fff"}"></span></span>
      </button></div>`;
    return `<div class="stack" style="gap:16px">
      <h2 style="font-size:24px;font-weight:800;margin:0">Profile</h2>
      <p class="muted">Alex · ${s.weight} kg · goal ${s.sleepGoal} h sleep</p>
      <div class="card stack">
        <h3 class="h2" style="font-size:14px">Your goals</h3>
        <div class="row" style="flex-wrap:wrap;gap:6px">${["body", "face", "sleep", "diet", "mind"].map((g) =>
          `<span class="chip ${s.goals.includes(g) ? "on" : ""}">${g}</span>`).join("")}</div>
      </div>
      <div class="card">
        ${toggle("notifications", "Reminders", "Habit and sleep nudges", true)}
        ${toggle("health", "Health sync", "Steps and workouts from your phone", false)}
        ${toggle("private", "Private photos", "Keep progress photos on this device", true)}
      </div>
      <div class="card stack">
        <h3 class="h2" style="font-size:14px">Macro targets</h3>
        <div class="grid2">
          <div class="metric"><div class="k">Calories</div><div class="v">${s.targets.calories}</div></div>
          <div class="metric"><div class="k">Protein</div><div class="v">${s.targets.protein} g</div></div>
        </div>
      </div>
      <button class="btn-ghost" data-act="reset">Reset onboarding</button>
      <p class="tiny" style="text-align:center">PeakLife web 1.0 · data stays in this browser</p>
    </div>`;
  }

  if (kind === "appearance") {
    return `<div class="stack" style="gap:16px">
      <h2 style="font-size:24px;font-weight:800;margin:0">Skin & posture</h2>
      ${photo("cycle", 120, `<p style="font-size:12px">Small daily steps. The score follows them.</p>`)}
      <div class="card">
        <h3 class="h2" style="font-size:14px;margin-bottom:6px">Skin routine</h3>
        ${s.skin.map((x) => `<div class="item"><div class="grow"><div style="font-size:13px;font-weight:600">${x.title}</div>
          <div class="tiny">${x.time}</div></div>
          <button class="check ${x.done ? "on" : ""}" data-act="skin:${x.id}"><i style="${x.done ? "background:var(--mind);border-color:var(--mind)" : ""}">${x.done ? `<span style="color:#070807">${icon("check", 12)}</span>` : ""}</i></button></div>`).join("")}
      </div>
      <div class="card">
        <h3 class="h2" style="font-size:14px;margin-bottom:6px">Posture</h3>
        ${s.posture.map((x) => `<div class="item"><div class="grow"><div style="font-size:13px;font-weight:600">${x.title}</div>
          <div class="tiny">${x.minutes} min</div></div>
          <button class="check ${x.done ? "on" : ""}" data-act="posture:${x.id}"><i style="${x.done ? "background:var(--lime);border-color:var(--lime)" : ""}">${x.done ? `<span style="color:#070807">${icon("check", 12)}</span>` : ""}</i></button></div>`).join("")}
      </div>
      <div class="card stack">
        <h3 class="h2" style="font-size:14px">Focus sessions</h3>
        ${s.focus.slice(-3).reverse().map((f) => `<div class="between"><span style="font-size:13px">${f.label}</span><span class="tiny">${f.minutes} min · ${relDate(f.date)}</span></div>`).join("")}
        <button class="btn-ghost" data-act="focus">${icon("timer", 14)} Start a 25 min focus</button>
      </div>
    </div>`;
  }

  if (kind === "habits") {
    return `<div class="stack" style="gap:16px">
      <h2 style="font-size:24px;font-weight:800;margin:0">Habits</h2>
      <p class="muted">${s.habits.filter((h) => h.done).length} of ${s.habits.length} done today.</p>
      <div class="card">${s.habits.map(habitRow).join("")}</div>
      <div class="card stack">
        <h3 class="h2" style="font-size:14px">Mind and focus</h3>
        <p class="tiny">${metrics().focusMin} min of focus today.</p>
        <button class="btn-ghost" data-act="focus">${icon("timer", 14)} Add 25 min focus</button>
      </div>
    </div>`;
  }

  if (kind === "workout") {
    return `<div class="stack" style="gap:14px">
      <h2 style="font-size:24px;font-weight:800;margin:0">Log a workout</h2>
      ${photo("hero-gym", 100, `<p style="font-size:12px">Every session feeds the body score.</p>`)}
      <div class="form">
        <div class="field"><label>Session name</label><input class="input" id="w-title" placeholder="Push day" /></div>
        <div class="field"><label>Focus</label><input class="input" id="w-focus" placeholder="Chest · Shoulders" /></div>
        <div class="grid2">
          <div class="field"><label>Minutes</label><input class="input" id="w-dur" type="number" inputmode="numeric" value="45" min="1" /></div>
          <div class="field"><label>Calories</label><input class="input" id="w-cal" type="number" inputmode="numeric" value="400" min="0" /></div>
        </div>
        <div class="divider"></div>
        <div class="field"><label>Exercise</label>
          <select class="input" id="w-ex">${s.exercises.map((e) => `<option>${esc(e.name)}</option>`).join("")}</select></div>
        <div class="grid2">
          <div class="field"><label>Sets</label><input class="input" id="w-sets" type="number" inputmode="numeric" value="3" min="1" /></div>
          <div class="field"><label>Reps</label><input class="input" id="w-reps" type="number" inputmode="numeric" value="10" min="1" /></div>
        </div>
        <div class="field"><label>Weight (kg)</label><input class="input" id="w-kg" type="number" inputmode="decimal" value="20" min="0" /></div>
        <button class="btn-primary" data-act="save-workout">${icon("check", 16)} Save session</button>
      </div>
    </div>`;
  }

  if (kind === "meal") {
    return `<div class="stack" style="gap:14px">
      <h2 style="font-size:24px;font-weight:800;margin:0">Log a meal</h2>
      ${photo("meal", 130, `<p style="font-size:12px">Food score counts calories, not perfection.</p>`)}
      <div class="form">
        <div class="field"><label>What did you eat?</label><input class="input" id="m-name" placeholder="Chicken, rice and salad" /></div>
        <div class="field"><label>Meal</label><div class="seg" id="m-slot">
          ${["Breakfast", "Lunch", "Dinner", "Snack"].map((x, i) => `<button class="${i === 1 ? "on" : ""}" data-act="slot:${x}">${x}</button>`).join("")}
        </div></div>
        <div class="grid2">
          <div class="field"><label>Calories</label><input class="input" id="m-cal" type="number" inputmode="numeric" value="620" min="0" /></div>
          <div class="field"><label>Protein (g)</label><input class="input" id="m-pro" type="number" inputmode="numeric" value="40" min="0" /></div>
          <div class="field"><label>Carbs (g)</label><input class="input" id="m-carb" type="number" inputmode="numeric" value="60" min="0" /></div>
          <div class="field"><label>Fat (g)</label><input class="input" id="m-fat" type="number" inputmode="numeric" value="15" min="0" /></div>
        </div>
        <button class="btn-primary" data-act="save-meal">${icon("check", 16)} Save meal</button>
      </div>
    </div>`;
  }

  if (kind === "sleep") {
    const last = s.sleep[s.sleep.length - 1] || { hours: 7.5, bedtime: "23:00", wake: "06:45" };
    return `<div class="stack" style="gap:14px">
      <h2 style="font-size:24px;font-weight:800;margin:0">Log sleep</h2>
      <div class="form">
        <div class="card stack">
          <div class="between"><span style="font-size:14px;font-weight:600">Hours slept</span>
            <b class="num" id="sleep-val" style="font-size:20px;color:var(--sleep)">${last.hours.toFixed(1)} h</b></div>
          <input type="range" id="s-hours" min="3" max="12" step="0.5" value="${last.hours}"
            oninput="document.getElementById('sleep-val').textContent=(+this.value).toFixed(1)+' h'" />
        </div>
        <div class="grid2">
          <div class="field"><label>Bedtime</label><input class="input" id="s-bed" value="${last.bedtime}" /></div>
          <div class="field"><label>Wake</label><input class="input" id="s-wake" value="${last.wake}" /></div>
        </div>
        <div class="field"><label>Sleep goal (hours)</label><input class="input" id="s-goal" type="number" inputmode="decimal" step="0.5" value="${s.sleepGoal}" /></div>
        <button class="btn-primary" data-act="save-sleep">${icon("check", 16)} Save sleep</button>
      </div>
    </div>`;
  }
  return "";
}

let slotChoice = "Lunch";
let settings = { notifications: true, health: false, private: true };

function openSheet(kind) {
  const back = $("#sheet-back");
  const sheet = $("#sheet");
  if (kind === "meal") slotChoice = "Lunch";
  sheet.innerHTML = `<div class="grab"></div>${sheetBody(kind)}`;
  sheet.classList.remove("hide");
  back.classList.add("open");
  requestAnimationFrame(() => sheet.classList.add("open"));
  sheet.scrollTop = 0;
  document.body.style.overflow = "hidden";
}

function closeSheet() {
  const sheet = $("#sheet");
  sheet.classList.remove("open");
  $("#sheet-back").classList.remove("open");
  document.body.style.overflow = "";
  setTimeout(() => {
    if (!sheet.classList.contains("open")) sheet.classList.add("hide");
  }, 260);
}

// Drag the grab handle down to dismiss. Motion only: open/close logic is unchanged.
let sheetDrag = null;

function endSheetDrag() {
  if (!sheetDrag) return;
  const sheet = $("#sheet");
  const dy = sheetDrag.dy;
  sheetDrag = null;
  sheet.style.transition = "";
  sheet.style.transform = "";
  if (dy > 96) closeSheet();
}

document.addEventListener("pointerdown", (e) => {
  const sheet = $("#sheet");
  if (!sheet.classList.contains("open") || !e.target.closest(".grab")) return;
  sheetDrag = { y: e.clientY, dy: 0, id: e.pointerId };
  sheet.style.transition = "none";
  try { sheet.setPointerCapture(e.pointerId); } catch (err) {}
});

document.addEventListener("pointermove", (e) => {
  if (!sheetDrag || e.pointerId !== sheetDrag.id) return;
  sheetDrag.dy = Math.max(0, e.clientY - sheetDrag.y);
  $("#sheet").style.transform = `translate3d(0, ${sheetDrag.dy}px, 0)`;
});

document.addEventListener("pointerup", endSheetDrag);
document.addEventListener("pointercancel", endSheetDrag);

// ---------- render ----------
const TABS = [
  { id: "home", label: "Home", icon: "home" },
  { id: "gym", label: "Gym", icon: "gym" },
  { id: "sleep", label: "Sleep", icon: "moon" },
  { id: "food", label: "Food", icon: "food" },
  { id: "progress", label: "Progress", icon: "chart" },
];

function renderTabbar() {
  $("#tabbar").innerHTML = TABS.map((t) =>
    `<button data-act="tab:${t.id}" class="${tab === t.id ? "active" : ""}" aria-current="${tab === t.id}">
      ${icon(t.icon, 22)}<span>${t.label}</span></button>`).join("");
}

function render() {
  if (!s.onboarded) {
    $("#app").classList.add("hide");
    $("#onboarding").classList.remove("hide");
    $("#onboarding").innerHTML = onboarding();
    return;
  }
  $("#onboarding").classList.add("hide");
  $("#app").classList.remove("hide");
  const map = { home: homeScreen, gym: gymScreen, sleep: sleepScreen, food: foodScreen, progress: progressScreen };
  $("#view").innerHTML = map[tab]();
  renderTabbar();
}

// ---------- onboarding ----------
const OB_GOALS = [
  { id: "body", label: "Body", tint: "var(--lime)" },
  { id: "face", label: "Face", tint: "var(--mind)" },
  { id: "sleep", label: "Sleep", tint: "var(--sleep)" },
  { id: "diet", label: "Diet", tint: "var(--diet)" },
  { id: "mind", label: "Focus", tint: "var(--lime)" },
];

function onboarding() {
  const dots = [0, 1, 2].map((i) => `<i class="${i === obStep ? "on" : ""}"></i>`).join("");
  let body = "";
  if (obStep === 0) {
    body = `${photo("runner", 380, `<span class="tag">All in one</span>
      <h2 style="font-size:38px;font-weight:800;margin:8px 0 6px">PeakLife</h2>
      <p style="font-size:14px">One score for body, sleep, food and mind.</p>`, "bleed")}
      <div class="stack" style="gap:12px;margin-top:4px">
        ${[["gym", "Train and track every lift"], ["moon", "Sleep, recover and hold a streak"], ["food", "Food, macros and water in one place"], ["face", "Skin, posture and private progress photos"]]
          .map(([ic, t]) => `<div class="bullet"><span class="icon-dot" style="background:rgba(198,242,78,.12);color:var(--lime)">${icon(ic, 14)}</span>
            <span class="muted" style="font-size:13px">${t}</span></div>`).join("")}
      </div>`;
  } else if (obStep === 1) {
    body = `<h2 style="font-size:28px;font-weight:800;margin:0">What do you want to improve?</h2>
      <p class="muted">Pick at least one. Your daily score follows these.</p>
      <div class="grid2">${OB_GOALS.map((g) => {
        const on = s.goals.includes(g.id);
        return `<button class="goal ${on ? "on" : ""}" data-act="obgoal:${g.id}">
          <div class="between"><span style="color:${g.tint}">${icon(g.id === "face" ? "face" : g.id === "sleep" ? "moon" : g.id === "diet" ? "food" : g.id === "mind" ? "timer" : "gym", 18)}</span>
          <span style="color:${on ? "var(--lime)" : "var(--text-3)"}">${icon(on ? "check" : "plus", 14)}</span></div>
          <div style="font-size:15px;font-weight:700;margin-top:10px">${g.label}</div></button>`;
      }).join("")}</div>`;
  } else {
    body = `<h2 style="font-size:28px;font-weight:800;margin:0">Set your starting targets</h2>
      <p class="muted">You can change these later in Profile.</p>
      <div class="card stack">
        <div class="between"><span style="font-size:14px;font-weight:600">Sleep goal</span>
          <b class="num" id="ob-sleep-val" style="font-size:16px;color:var(--sleep)">${s.sleepGoal.toFixed(1)} h</b></div>
        <input type="range" id="ob-sleep" min="6" max="10" step="0.5" value="${s.sleepGoal}"
          oninput="document.getElementById('ob-sleep-val').textContent=(+this.value).toFixed(1)+' h'" />
      </div>
      <div class="card stack">
        <div class="between"><span style="font-size:14px;font-weight:600">Current weight</span>
          <b class="num" id="ob-weight-val" style="font-size:16px;color:var(--lime)">${s.weight.toFixed(1)} kg</b></div>
        <input type="range" id="ob-weight" min="45" max="140" step="0.5" value="${s.weight}"
          oninput="document.getElementById('ob-weight-val').textContent=(+this.value).toFixed(1)+' kg'" />
      </div>
      <div class="row" style="gap:8px;color:var(--text-3)">${icon("lock", 12)}
        <span class="tiny">Your logs stay on this device.</span></div>`;
  }
  return `<div class="ob"><div class="dots">${dots}</div>
    <div class="body">${body}</div>
    <div class="foot">
      <button class="btn-primary" data-act="obnext" ${obStep === 1 && s.goals.length === 0 ? "disabled" : ""}>
        ${obStep === 2 ? `${icon("sparkles", 16)} Start PeakLife` : "Continue"}</button>
      ${obStep > 0 ? `<button class="tiny" style="min-height:44px;font-size:13px" data-act="obback">Back</button>` : ""}
    </div>
  </div>`;
}

// ---------- actions ----------
document.addEventListener("click", (e) => {
  const el = e.target.closest("[data-act]");
  if (!el) return;
  const [act, arg] = el.dataset.act.split(":");
  if (el.dataset.act.startsWith("tab:")) {
    tab = arg;
    filter = "All";
    render();
    const view = $("#view");
    view.classList.remove("enter");
    void view.offsetWidth;
    view.classList.add("enter");
    window.scrollTo({ top: 0 });
    return;
  }
  if (el.dataset.act.startsWith("sheet-")) {
    openSheet(el.dataset.act.slice(6));
    return;
  }
  switch (act) {
    case "water-add":
      if (s.water < s.waterGoal + 4) s.water++;
      save(); render(); break;
    case "water-minus":
      if (s.water > 0) s.water--;
      save(); render(); break;
    case "habit": {
      const h = s.habits.find((x) => x.id === arg);
      if (h) { h.done = !h.done; if (h.done) h.streak++; }
      save(); render();
      if ($("#sheet").classList.contains("open")) openSheet("habits");
      break;
    }
    case "skin": {
      const x = s.skin.find((y) => y.id === arg);
      if (x) x.done = !x.done;
      save(); openSheet("appearance"); break;
    }
    case "posture": {
      const x = s.posture.find((y) => y.id === arg);
      if (x) x.done = !x.done;
      save(); openSheet("appearance"); break;
    }
    case "focus":
      s.focus.push({ label: "Focus block", minutes: 25, date: iso(Date.now()) });
      save(); closeSheet(); render(); break;
    case "toggle-setting":
      settings[arg] = !settings[arg];
      openSheet("profile"); break;
    case "filter":
      filter = arg; render(); break;
    case "slot":
      slotChoice = arg;
      document.querySelectorAll("#m-slot button").forEach((b) => b.classList.toggle("on", b.textContent.trim() === arg));
      break;
    case "save-workout": {
      const title = $("#w-title").value.trim() || "Training session";
      const ex = {
        name: $("#w-ex").value,
        sets: Math.max(1, +$("#w-sets").value || 3),
        reps: Math.max(1, +$("#w-reps").value || 10),
        kg: Math.max(0, +$("#w-kg").value || 0),
      };
      s.workouts.unshift({
        id: "w" + Date.now(), title,
        focus: $("#w-focus").value.trim() || "Full body",
        date: iso(Date.now()),
        duration: Math.max(1, +$("#w-dur").value || 45),
        calories: Math.max(0, +$("#w-cal").value || 0),
        exercises: [ex],
      });
      save(); closeSheet(); render(); break;
    }
    case "save-meal": {
      s.meals.push({
        id: "m" + Date.now(),
        name: $("#m-name").value.trim() || "Quick meal",
        slot: slotChoice,
        calories: Math.max(0, +$("#m-cal").value || 0),
        protein: Math.max(0, +$("#m-pro").value || 0),
        carbs: Math.max(0, +$("#m-carb").value || 0),
        fat: Math.max(0, +$("#m-fat").value || 0),
      });
      save(); closeSheet(); render(); break;
    }
    case "save-sleep": {
      const hours = +$("#s-hours").value || 7;
      const goal = +$("#s-goal").value || 8;
      s.sleepGoal = goal;
      const entry = {
        date: iso(Date.now()), hours,
        score: Math.max(30, Math.min(100, Math.round((hours / goal) * 82 + 12))),
        bedtime: $("#s-bed").value.trim() || "23:00",
        wake: $("#s-wake").value.trim() || "07:00",
      };
      if (s.sleep.length && isToday(s.sleep[s.sleep.length - 1].date)) s.sleep[s.sleep.length - 1] = entry;
      else s.sleep.push(entry);
      save(); closeSheet(); render(); break;
    }
    case "obgoal": {
      const i = s.goals.indexOf(arg);
      if (i >= 0) s.goals.splice(i, 1); else s.goals.push(arg);
      render(); break;
    }
    case "obnext":
      if (obStep < 2) { obStep++; render(); window.scrollTo({ top: 0 }); }
      else {
        const sl = $("#ob-sleep");
        const wt = $("#ob-weight");
        if (sl) s.sleepGoal = +sl.value;
        if (wt) s.weight = +wt.value;
        s.onboarded = true;
        save(); render(); window.scrollTo({ top: 0 });
      }
      break;
    case "obback":
      obStep = Math.max(0, obStep - 1); render(); break;
    case "reset":
      s.onboarded = false; obStep = 0; save(); closeSheet(); render(); break;
    case "close-sheet":
      closeSheet(); break;
  }
});

$("#sheet-back").addEventListener("click", closeSheet);
document.addEventListener("keydown", (e) => { if (e.key === "Escape") closeSheet(); });

render();

if ("serviceWorker" in navigator && location.protocol === "https:") {
  navigator.serviceWorker.register("sw.js").catch(() => {});
}
