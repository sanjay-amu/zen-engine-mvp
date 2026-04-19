import Foundation

struct AudioSessionContent: Identifiable, Equatable {
    let id: UUID
    let title: String
    let subtitle: String
    let duration: TimeInterval
    let icon: String
    let artworkMood: SessionMood
    let fileName: String?
    let categoryTitle: String

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        duration: TimeInterval,
        icon: String,
        artworkMood: SessionMood,
        fileName: String?,
        categoryTitle: String
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.duration = duration
        self.icon = icon
        self.artworkMood = artworkMood
        self.fileName = fileName
        self.categoryTitle = categoryTitle
    }
}

struct ContentCollection: Identifiable, Equatable {
    let id: UUID
    let title: String
    let subtitle: String
    let icon: String
    let mood: SessionMood
    let session: AudioSessionContent

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        icon: String,
        mood: SessionMood,
        session: AudioSessionContent
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.mood = mood
        self.session = session
    }
}

struct QuickSoundGroup: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let items: [AudioSessionContent]
}

struct ContentShelf: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let items: [ContentCollection]
}
