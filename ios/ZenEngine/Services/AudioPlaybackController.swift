import AVFoundation
import Foundation

@MainActor
final class AudioPlaybackController: NSObject, ObservableObject {
    @Published private(set) var currentSession: AudioSessionContent?
    @Published private(set) var isPlaying = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var isPreviewMode = false

    private var player: AVAudioPlayer?
    private var timer: Timer?

    func load(_ session: AudioSessionContent) {
        stop()
        currentSession = session
        currentTime = 0
        progress = 0
        isPreviewMode = false

        guard let fileName = session.fileName,
              let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            isPreviewMode = true
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
        } catch {
            isPreviewMode = true
        }
    }

    func togglePlayback() {
        guard let session = currentSession else { return }

        if isPlaying {
            pause()
            return
        }

        if let player {
            player.play()
        }

        isPlaying = true
        startTimer(for: session.duration)
    }

    func pause() {
        player?.pause()
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    func stop() {
        pause()
        player?.stop()
        player = nil
        currentTime = 0
        progress = 0
    }

    private func startTimer(for duration: TimeInterval) {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self else { return }

            if let player {
                currentTime = player.currentTime
                progress = min(player.duration == 0 ? 0 : player.currentTime / player.duration, 1)
                if player.isPlaying == false, progress >= 1 {
                    pause()
                }
            } else {
                currentTime += 0.2
                progress = min(duration == 0 ? 0 : currentTime / duration, 1)
                if progress >= 1 {
                    pause()
                }
            }
        }
    }
}
