// Run: node tests/advent.test.js
const fs = require("fs"), path = require("path"), vm = require("vm"), assert = require("assert")
function load(file) {
    const src = fs.readFileSync(path.join(__dirname, "..", "slots", "io.github.jeanlr10.bigscreen.advent", "contents", "code", file), "utf8")
        .replace(/^\.pragma library.*$/m, "")
    const ctx = {}; vm.createContext(ctx); vm.runInContext(src, ctx); return ctx
}
const A = load("advent.js"), R = load("readings.js")
const ymd = d => `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,"0")}-${String(d.getDate()).padStart(2,"0")}`

// Known first Sundays of Advent
const known = { 2022: "2022-11-27", 2023: "2023-12-03", 2024: "2024-12-01", 2025: "2025-11-30", 2026: "2026-11-29", 2027: "2027-11-28" }
for (const [y, d] of Object.entries(known)) assert.strictEqual(ymd(A.adventStart(+y)), d, "adventStart " + y)

// Lectionary cycle: Advent 2023 = B, 2024 = C, 2025 = A, 2026 = B
assert.deepStrictEqual([2023, 2024, 2025, 2026].map(A.lectionaryYear), ["B", "C", "A", "B"])

const st = (y, m, d) => A.seasonState(new Date(y, m - 1, d, 13, 30))
let s = st(2026, 11, 28)
assert.strictEqual(s.phase, "before"); assert.strictEqual(s.litCount, 0); assert.strictEqual(s.daysToAdvent, 1)
s = st(2026, 11, 29); assert.strictEqual(s.phase, "advent"); assert.strictEqual(s.week, 1); assert.strictEqual(s.litCount, 1)
s = st(2026, 12, 5);  assert.strictEqual(s.week, 1)
s = st(2026, 12, 6);  assert.strictEqual(s.week, 2)
s = st(2026, 12, 13); assert.strictEqual(s.week, 3)
s = st(2026, 12, 20); assert.strictEqual(s.week, 4)
s = st(2026, 12, 23); assert.strictEqual(s.week, 4); assert.strictEqual(s.christLit, false); assert.strictEqual(s.daysToChristmas, 2)
s = st(2026, 12, 24); assert.strictEqual(s.phase, "christmas"); assert.strictEqual(s.reading, "eve"); assert.ok(s.christLit)
s = st(2026, 12, 25); assert.strictEqual(s.reading, "day")
s = st(2027, 1, 5);   assert.strictEqual(s.phase, "christmas"); assert.strictEqual(s.cycle, "B"); assert.strictEqual(s.seasonYear, 2026)
s = st(2027, 1, 6);   assert.strictEqual(s.phase, "before"); assert.strictEqual(s.seasonYear, 2027); assert.strictEqual(s.cycle, "C")
// Fourth Sunday falls on Christmas Eve (2023-12-24) and Christmas is Monday
s = st(2023, 12, 24); assert.strictEqual(s.phase, "christmas")
// Christmas on a Sunday (2022): Advent 4 is 18 Dec
assert.strictEqual(ymd(A.adventStart(2022)), "2022-11-27"); assert.strictEqual(st(2022, 12, 18).week, 4)

// Every cycle has complete readings for every page
for (const c of ["A", "B", "C"]) for (const k of A.PAGES) {
    const r = R.get(c, k, A.WEEKS)
    for (const f of ["title", "theme", "first", "psalm", "second", "gospel", "verse", "verseRef"])
        assert.ok(r[f] && r[f].length > 2, `${c}/${k}/${f}`)
}
console.log("all tests passed")
