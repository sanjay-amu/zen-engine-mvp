import AVFoundation
import Foundation
import Speech

@MainActor
final class VoiceCheckInController: NSObject, ObservableObject {
    @Published private(set) var transcript = ""
    @Published private(set) var state: VoiceCheckInState = .idle
    @Published private(set) var errorMessage: String?

    private let audioEngine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    func start() async {
        errorMessage = nil

        guard await requestPermissions() else {
            state = .error
            errorMessage = "Microphone or speech permission is not enabled."
            return
        }

        guard let recognizer, recognizer.isAvailable else {
            state = .error
            errorMessage = "Speech recognition is not available right now."
            return
        }

        stop()

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: [.duckOthers])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                self?.recognitionRequest?.append(buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()

            state = .recording

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor in
                    guard let self else { return }

                    if let result {
                        self.transcript = result.bestTranscription.formattedString
                    }

                    if let error {
                        self.errorMessage = error.localizedDescription
                        self.state = .error
                        self.stop()
                        return
                    }

                    if result?.isFinal == true {
                        self.state = .finished
                        self.stopAudio()
                    }
                }
            }
        } catch {
            state = .error
            errorMessage = error.localizedDescription
            stop()
        }
    }

    func stop() {
        stopAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil

        if transcript.isEmpty == false, state != .error {
            state = .finished
        } else if state != .error {
            state = .idle
        }
    }

    func clear() {
        transcript = ""
        errorMessage = nil
        state = .idle
    }

    private func stopAudio() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func requestPermissions() async -> Bool {
        let speechAuthorized = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }

        let micAuthorized = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }

        return speechAuthorized && micAuthorized
    }
}

enum VoiceCheckInState: Equatable {
    case idle
    case recording
    case finished
    case error

    var actionTitle: String {
        switch self {
        case .idle, .finished, .error:
            return "Start Voice Check-In"
        case .recording:
            return "Stop Recording"
        }
    }

    var helperText: String {
        switch self {
        case .idle:
            return "Use your voice instead of typing."
        case .recording:
            return "Listening now. Speak naturally."
        case .finished:
            return "Transcript captured."
        case .error:
            return "Voice check-in is unavailable."
        }
    }
}
