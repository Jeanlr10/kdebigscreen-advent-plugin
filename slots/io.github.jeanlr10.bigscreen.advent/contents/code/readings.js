.pragma library
// Revised Common Lectionary readings for Advent and Christmas.
// References only, plus one short key verse per set in the King James Version
// (public domain). Full readings come from the user's own Bible.

var NATIVITY_EVE = {
    title: "Christmas Eve",
    theme: "Light",
    first: "Isaiah 9:2-7",
    psalm: "Psalm 96",
    second: "Titus 2:11-14",
    gospel: "Luke 2:1-14 (15-20)",
    verse: "Fear not: for, behold, I bring you good tidings of great joy, which shall be to all people. For unto you is born this day in the city of David a Saviour, which is Christ the Lord.",
    verseRef: "Luke 2:10-11"
}

var NATIVITY_DAY = {
    title: "Christmas Day",
    theme: "Word made flesh",
    first: "Isaiah 52:7-10",
    psalm: "Psalm 98",
    second: "Hebrews 1:1-4 (5-12)",
    gospel: "John 1:1-14",
    verse: "And the Word was made flesh, and dwelt among us, (and we beheld his glory, the glory as of the only begotten of the Father,) full of grace and truth.",
    verseRef: "John 1:14"
}

var CYCLES = {
    A: {
        week1: { first: "Isaiah 2:1-5", psalm: "Psalm 122", second: "Romans 13:11-14", gospel: "Matthew 24:36-44",
            verse: "And that, knowing the time, that now it is high time to awake out of sleep: for now is our salvation nearer than when we believed. The night is far spent, the day is at hand.", verseRef: "Romans 13:11-12" },
        week2: { first: "Isaiah 11:1-10", psalm: "Psalm 72:1-7, 18-19", second: "Romans 15:4-13", gospel: "Matthew 3:1-12",
            verse: "And there shall come forth a rod out of the stem of Jesse, and a Branch shall grow out of his roots: and the spirit of the LORD shall rest upon him.", verseRef: "Isaiah 11:1-2" },
        week3: { first: "Isaiah 35:1-10", psalm: "Psalm 146:5-10 or Luke 1:46b-55", second: "James 5:7-10", gospel: "Matthew 11:2-11",
            verse: "The wilderness and the solitary place shall be glad for them; and the desert shall rejoice, and blossom as the rose.", verseRef: "Isaiah 35:1" },
        week4: { first: "Isaiah 7:10-16", psalm: "Psalm 80:1-7, 17-19", second: "Romans 1:1-7", gospel: "Matthew 1:18-25",
            verse: "Behold, a virgin shall be with child, and shall bring forth a son, and they shall call his name Emmanuel, which being interpreted is, God with us.", verseRef: "Matthew 1:23" }
    },
    B: {
        week1: { first: "Isaiah 64:1-9", psalm: "Psalm 80:1-7, 17-19", second: "1 Corinthians 1:3-9", gospel: "Mark 13:24-37",
            verse: "But now, O LORD, thou art our father; we are the clay, and thou our potter; and we all are the work of thy hand.", verseRef: "Isaiah 64:8" },
        week2: { first: "Isaiah 40:1-11", psalm: "Psalm 85:1-2, 8-13", second: "2 Peter 3:8-15a", gospel: "Mark 1:1-8",
            verse: "Comfort ye, comfort ye my people, saith your God. Speak ye comfortably to Jerusalem, and cry unto her, that her warfare is accomplished, that her iniquity is pardoned.", verseRef: "Isaiah 40:1-2" },
        week3: { first: "Isaiah 61:1-4, 8-11", psalm: "Psalm 126 or Luke 1:46b-55", second: "1 Thessalonians 5:16-24", gospel: "John 1:6-8, 19-28",
            verse: "The Spirit of the Lord GOD is upon me; because the LORD hath anointed me to preach good tidings unto the meek; he hath sent me to bind up the brokenhearted.", verseRef: "Isaiah 61:1" },
        week4: { first: "2 Samuel 7:1-11, 16", psalm: "Luke 1:46b-55 or Psalm 89:1-4, 19-26", second: "Romans 16:25-27", gospel: "Luke 1:26-38",
            verse: "And Mary said, Behold the handmaid of the Lord; be it unto me according to thy word.", verseRef: "Luke 1:38" }
    },
    C: {
        week1: { first: "Jeremiah 33:14-16", psalm: "Psalm 25:1-10", second: "1 Thessalonians 3:9-13", gospel: "Luke 21:25-36",
            verse: "In those days, and at that time, will I cause the Branch of righteousness to grow up unto David; and he shall execute judgment and righteousness in the land.", verseRef: "Jeremiah 33:15" },
        week2: { first: "Malachi 3:1-4", psalm: "Luke 1:68-79", second: "Philippians 1:3-11", gospel: "Luke 3:1-6",
            verse: "Behold, I will send my messenger, and he shall prepare the way before me: and the Lord, whom ye seek, shall suddenly come to his temple.", verseRef: "Malachi 3:1" },
        week3: { first: "Zephaniah 3:14-20", psalm: "Isaiah 12:2-6", second: "Philippians 4:4-7", gospel: "Luke 3:7-18",
            verse: "Rejoice in the Lord alway: and again I say, Rejoice. Let your moderation be known unto all men. The Lord is at hand.", verseRef: "Philippians 4:4-5" },
        week4: { first: "Micah 5:2-5a", psalm: "Luke 1:46b-55 or Psalm 80:1-7", second: "Hebrews 10:5-10", gospel: "Luke 1:39-45 (46-55)",
            verse: "But thou, Bethlehem Ephratah, though thou be little among the thousands of Judah, yet out of thee shall he come forth unto me that is to be ruler in Israel.", verseRef: "Micah 5:2" }
    }
}

// Returns {title, theme, first, psalm, second, gospel, verse, verseRef} for a
// cycle letter ("A", "B", "C") and page key ("week1".."week4", "eve", "day").
function get(cycle, key, weeks) {
    if (key === "eve") return NATIVITY_EVE
    if (key === "day") return NATIVITY_DAY
    var set = CYCLES[cycle][key]
    var w = weeks[parseInt(key.substring(4)) - 1]
    return {
        title: w.name,
        theme: w.theme,
        first: set.first, psalm: set.psalm, second: set.second, gospel: set.gospel,
        verse: set.verse, verseRef: set.verseRef
    }
}
