.pragma library
// Advent calendar logic. Pure JavaScript, no Qt dependencies.
// Dates are handled in local time, at midnight, to avoid time zone drift.

var DAY = 24 * 60 * 60 * 1000

var WEEKS = [
    { name: "First Sunday of Advent", theme: "Hope", color: "purple" },
    { name: "Second Sunday of Advent", theme: "Peace", color: "purple" },
    { name: "Third Sunday of Advent", theme: "Joy", color: "pink" },
    { name: "Fourth Sunday of Advent", theme: "Love", color: "purple" }
]

function startOfDay(d) {
    return new Date(d.getFullYear(), d.getMonth(), d.getDate())
}

function addDays(d, n) {
    // Calendar arithmetic (not milliseconds) so DST changes do not shift the date.
    return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n)
}

function daysBetween(a, b) {
    return Math.round((startOfDay(b) - startOfDay(a)) / DAY)
}

// First Sunday of Advent for the given year: the fourth Sunday before 25 December.
function adventStart(year) {
    var christmas = new Date(year, 11, 25)
    var dow = christmas.getDay() // 0 = Sunday
    var fourthSunday = addDays(christmas, -(dow === 0 ? 7 : dow))
    return addDays(fourthSunday, -21)
}

// Revised Common Lectionary cycle for the Advent that starts in `year`.
// Advent 2025 begins Year A, Advent 2026 Year B, Advent 2027 Year C.
function lectionaryYear(year) {
    return ["A", "B", "C"][year % 3]
}

// Describe the state of the season on a given day.
// phase: "before"  - waiting for Advent (all candles unlit)
//        "advent"  - weeks 1 to 4
//        "christmas" - 24 December to 5 January (white candle lit)
function seasonState(now) {
    var today = startOfDay(now || new Date())
    var y = today.getFullYear()
    var seasonYear = y
    // 1 to 5 January still belong to the season that began last year.
    if (today < adventStart(y) && today <= new Date(y, 0, 5))
        seasonYear = y - 1

    var start = adventStart(seasonYear)
    var christmasEve = new Date(seasonYear, 11, 24)
    var christmas = new Date(seasonYear, 11, 25)
    var twelfthNight = new Date(seasonYear + 1, 0, 5)

    var s = {
        seasonYear: seasonYear,
        cycle: lectionaryYear(seasonYear),
        adventStart: start,
        christmas: christmas,
        phase: "before",
        week: 0,           // 0 before Advent, else 1 to 4
        litCount: 0,       // purple/pink candles lit, 0 to 4
        christLit: false,
        daysToAdvent: Math.max(0, daysBetween(today, start)),
        daysToChristmas: Math.max(0, daysBetween(today, christmas)),
        reading: "week1"   // key of the readings set for today
    }

    if (today >= christmasEve && today <= twelfthNight) {
        s.phase = "christmas"
        s.week = 4
        s.litCount = 4
        s.christLit = true
        s.reading = today.getTime() === christmasEve.getTime() ? "eve" : "day"
    } else if (today >= start) {
        s.phase = "advent"
        s.week = Math.min(4, Math.floor(daysBetween(start, today) / 7) + 1)
        s.litCount = s.week
        s.reading = "week" + s.week
    }
    return s
}

// Pages the viewer can browse: four Sundays, then Christmas Eve and Day.
var PAGES = ["week1", "week2", "week3", "week4", "eve", "day"]

function pageIndex(key) {
    return PAGES.indexOf(key)
}
