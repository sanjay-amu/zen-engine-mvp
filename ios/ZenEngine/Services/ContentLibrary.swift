import Foundation

enum ContentLibrary {
    static let dailyPractice = AudioSessionContent(
        title: "Start Your Meditation",
        subtitle: "A soft landing to steady breath and attention.",
        duration: 300,
        icon: "sparkles",
        artworkMood: .dawn,
        fileName: "start_your_meditation",
        categoryTitle: "Daily Practice"
    )

    static let quickGroups: [QuickSoundGroup] = [
        QuickSoundGroup(
            title: "Nature Sounds",
            items: [
                AudioSessionContent(title: "Rain", subtitle: "Soft rainfall and distant hush.", duration: 1800, icon: "cloud.rain", artworkMood: .indigo, fileName: "rain", categoryTitle: "Nature Sounds"),
                AudioSessionContent(title: "Forest", subtitle: "Leaves, low wind, and woodland air.", duration: 1800, icon: "leaf", artworkMood: .mint, fileName: "forest", categoryTitle: "Nature Sounds"),
                AudioSessionContent(title: "Ocean", subtitle: "Long waves and warm horizon light.", duration: 1800, icon: "water.waves", artworkMood: .amber, fileName: "ocean", categoryTitle: "Nature Sounds")
            ]
        ),
        QuickSoundGroup(
            title: "Sleep Sounds",
            items: [
                AudioSessionContent(title: "White Noise", subtitle: "Even texture for a quieter room.", duration: 2400, icon: "waveform", artworkMood: .dawn, fileName: "white_noise", categoryTitle: "Sleep Sounds"),
                AudioSessionContent(title: "Moonlight", subtitle: "Soft night ambience and slow drift.", duration: 2400, icon: "moon.stars", artworkMood: .indigo, fileName: "moonlight", categoryTitle: "Sleep Sounds")
            ]
        )
    ]

    static let collections: [ContentCollection] = [
        makeCollection("5 Mins Mindful Mins", "Short grounding sessions for busy days.", "hourglass", .dawn, "Mindful Minutes", "A five-minute pause to gather yourself.", 300, "mindful_mins"),
        makeCollection("Empower Yourself", "Build internal momentum and steadiness.", "sun.max", .amber, "Empower", "A confidence practice with upright energy.", 420, "empower_yourself"),
        makeCollection("Practice Patience", "Lengthen your breath and soften reactivity.", "drop", .mint, "Patience", "A slower cadence for waiting without tightening.", 480, "practice_patience"),
        makeCollection("Boost Self-Esteem", "Return to a kinder inner voice.", "sparkle.magnifyingglass", .dawn, "Self-Esteem", "Warm self-regard and body softening.", 420, "boost_self_esteem"),
        makeCollection("Recognize Yourself", "See your patterns with gentleness and clarity.", "eye", .indigo, "Recognize", "A reflective practice for inner insight.", 540, "recognize_yourself"),
        makeCollection("Practice Gratitude", "Widen attention toward what is already here.", "hands.and.sparkles", .amber, "Gratitude", "Open-hearted gratitude with long exhales.", 480, "practice_gratitude"),
        makeCollection("Remember Your Greatness", "A calm reminder of your own strength.", "mountain.2", .mint, "Greatness", "Ground into self-trust without forcing confidence.", 540, "remember_your_greatness")
    ]

    static let kidsCorner: [AudioSessionContent] = [
        AudioSessionContent(title: "Little Calm", subtitle: "A soft bedtime story about quiet stars.", duration: 420, icon: "sparkles", artworkMood: .indigo, fileName: nil, categoryTitle: "Kids' Corner"),
        AudioSessionContent(title: "Moonboat Lullaby", subtitle: "Gentle night singing with drifting imagery.", duration: 360, icon: "moon.stars.fill", artworkMood: .indigo, fileName: nil, categoryTitle: "Kids' Corner"),
        AudioSessionContent(title: "Cloud Nest", subtitle: "A sleepy breathing story for smaller minds.", duration: 300, icon: "cloud.moon", artworkMood: .dawn, fileName: nil, categoryTitle: "Kids' Corner")
    ]

    static let libraryShelves: [ContentShelf] = [
        makeShelf(
            title: "Calm & Relaxation",
            subtitle: "Short unwinding, deeper settling, and soft release.",
            mood: .mint,
            items: [
                ("Quick Calm", "2-3 minute relief for tense moments.", "wind"),
                ("Deep Relaxation", "Longer downshifting for the whole body.", "sparkles"),
                ("Letting Go", "A gentler exhale for what you do not need to carry.", "leaf")
            ]
        ),
        makeShelf(
            title: "Anxiety & Stress Relief",
            subtitle: "Practices for overthinking, panic, and nervous-system recovery.",
            mood: .indigo,
            items: [
                ("Overthinking", "Slow the loop and widen internal space.", "brain.head.profile"),
                ("Panic Relief", "Immediate grounding for acute activation.", "heart"),
                ("Nervous System Reset", "Steady the body before the mind asks questions.", "waveform.path.ecg")
            ]
        ),
        makeShelf(
            title: "Sleep & Night",
            subtitle: "Evening wind-down, sleep entry, and night reassurance.",
            mood: .dawn,
            items: [
                ("Fall Asleep Fast", "A short pathway into sleep onset.", "moon.zzz"),
                ("Deep Sleep", "Longer settling with heavier pacing.", "bed.double"),
                ("Night Anxiety", "Ease late-night spirals and body alertness.", "moon.stars"),
                ("Body Scan Sleep", "A progressive release through the whole body.", "figure.mind.and.body")
            ]
        ),
        makeShelf(
            title: "Focus & Productivity",
            subtitle: "Clarity before work and resets between mental sprints.",
            mood: .amber,
            items: [
                ("Deep Work", "Concentration without tightness.", "timer"),
                ("Morning Clarity", "Start with cleaner mental edges.", "sunrise"),
                ("Reset Between Tasks", "A bridge out of cognitive residue.", "arrow.triangle.2.circlepath")
            ]
        ),
        makeShelf(
            title: "Manifestation & Mindset",
            subtitle: "Confidence, abundance, and direction-setting placeholders.",
            mood: .amber,
            items: [
                ("Law of Attraction", "Intentional thought rehearsal with softness.", "sparkles.rectangle.stack"),
                ("Confidence", "Stand inside your own voice without force.", "person.crop.circle.badge.checkmark"),
                ("Success Mindset", "A steadier relationship to ambition.", "chart.line.uptrend.xyaxis"),
                ("Abundance", "From scarcity tension into enoughness.", "hands.sparkles")
            ]
        ),
        makeShelf(
            title: "Gratitude & Positivity",
            subtitle: "Daily appreciation and joy-based mental training.",
            mood: .dawn,
            items: [
                ("Daily Gratitude", "A compact appreciation ritual.", "heart"),
                ("Appreciation Practice", "Notice what already supports you.", "hands.and.sparkles"),
                ("Joy Cultivation", "Train the mind toward brightness without denial.", "sun.max")
            ]
        ),
        makeShelf(
            title: "Emotional Healing",
            subtitle: "Self-love, forgiveness, and slower inner repair.",
            mood: .indigo,
            items: [
                ("Letting Go", "Release the grip without losing the lesson.", "leaf"),
                ("Self-Love", "A kinder internal tone and body posture.", "heart.circle"),
                ("Forgiveness", "Less bracing, more breath, more room.", "sparkle"),
                ("Inner Child", "Gentle care for older emotional imprints.", "figure.and.child.holdinghands")
            ]
        ),
        makeShelf(
            title: "Breathing Exercises",
            subtitle: "Placeholder catalog entries for breath-first sessions.",
            mood: .mint,
            items: [
                ("Box Breathing", "Balanced square pacing for nervous-system steadiness.", "square"),
                ("4-7-8 Breathing", "Longer exhale pacing for calm downshifts.", "circle.dotted"),
                ("Calm Breathing", "Simple even-length breathing for everyday reset.", "lungs")
            ]
        ),
        makeShelf(
            title: "Spiritual / Awareness",
            subtitle: "Presence, open awareness, and non-dual placeholders.",
            mood: .indigo,
            items: [
                ("Presence", "Return attention to what is here right now.", "eye"),
                ("Awareness Meditation", "Observe without gripping the object.", "sparkles.tv"),
                ("Non-Dual Mindfulness", "A softer boundary between watcher and experience.", "circle.hexagongrid")
            ]
        ),
        makeShelf(
            title: "Beginner Series",
            subtitle: "A practical starting path for new meditators.",
            mood: .dawn,
            items: [
                ("What Is Meditation", "A simple introduction to the practice.", "book"),
                ("How to Sit", "Posture without rigidity.", "figure.seated.side"),
                ("How to Focus", "Where attention goes and how to bring it back.", "viewfinder"),
                ("Handling Thoughts", "What to do when the mind keeps talking.", "brain")
            ]
        )
    ]

    static func dynamicIntentCards(for date: Date = .now) -> [AudioSessionContent] {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 11 {
            return [
                dailyPractice,
                collection(named: "Empower Yourself")?.session ?? dailyPractice,
                collection(named: "5 Mins Mindful Mins")?.session ?? dailyPractice
            ]
        } else if hour < 17 {
            return [
                collection(named: "Practice Patience")?.session ?? dailyPractice,
                collection(named: "Recognize Yourself")?.session ?? dailyPractice,
                collection(named: "Practice Gratitude")?.session ?? dailyPractice
            ]
        } else {
            return [
                quickSession(named: "Moonlight") ?? dailyPractice,
                collection(named: "Practice Gratitude")?.session ?? dailyPractice,
                quickSession(named: "White Noise") ?? dailyPractice
            ]
        }
    }

    static func todaysPick(for date: Date = .now) -> AudioSessionContent {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        let picks = [
            collection(named: "Remember Your Greatness")?.session,
            collection(named: "Practice Gratitude")?.session
        ].compactMap { $0 }

        return picks.isEmpty ? dailyPractice : picks[day % picks.count]
    }

    private static func makeCollection(
        _ title: String,
        _ subtitle: String,
        _ icon: String,
        _ mood: SessionMood,
        _ sessionTitle: String,
        _ sessionSubtitle: String,
        _ duration: TimeInterval,
        _ fileName: String
    ) -> ContentCollection {
        let session = AudioSessionContent(
            title: sessionTitle,
            subtitle: sessionSubtitle,
            duration: duration,
            icon: icon,
            artworkMood: mood,
            fileName: fileName,
            categoryTitle: title
        )
        return ContentCollection(title: title, subtitle: subtitle, icon: icon, mood: mood, session: session)
    }

    private static func makeShelf(
        title: String,
        subtitle: String,
        mood: SessionMood,
        items: [(String, String, String)]
    ) -> ContentShelf {
        ContentShelf(
            title: title,
            subtitle: subtitle,
            items: items.map { item in
                let session = AudioSessionContent(
                    title: item.0,
                    subtitle: item.1,
                    duration: 300,
                    icon: item.2,
                    artworkMood: mood,
                    fileName: nil,
                    categoryTitle: title
                )
                return ContentCollection(
                    title: item.0,
                    subtitle: item.1,
                    icon: item.2,
                    mood: mood,
                    session: session
                )
            }
        )
    }

    private static func collection(named title: String) -> ContentCollection? {
        collections.first { $0.title == title }
    }

    private static func quickSession(named title: String) -> AudioSessionContent? {
        quickGroups.flatMap(\.items).first { $0.title == title }
    }
}
