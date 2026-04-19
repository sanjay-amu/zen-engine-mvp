import AVFoundation
import Foundation
import Vision

final class VisionSessionViewModel: NSObject, ObservableObject {
    @Published private(set) var authorizationStatus: AVAuthorizationStatus = .notDetermined
    @Published private(set) var fullBodyDetected = false
    @Published private(set) var statusMessage = "Allow camera access to start Vision Mode."
    @Published private(set) var confidenceScore: Double = 0
    @Published private(set) var isSessionRunning = false

    let session = AVCaptureSession()

    private let sessionQueue = DispatchQueue(label: "com.zenengine.camera.session")
    private let visionQueue = DispatchQueue(label: "com.zenengine.camera.vision")
    private var isConfigured = false
    private var lastProcessedTime = Date.distantPast

    func requestAccessAndStart() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        authorizationStatus = status

        switch status {
        case .authorized:
            statusMessage = "Center yourself in frame."
            configureAndStartIfNeeded()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.authorizationStatus = granted ? .authorized : .denied
                    self?.statusMessage = granted
                        ? "Center yourself in frame."
                        : "Camera access is required for posture guidance."
                }
                if granted {
                    self?.configureAndStartIfNeeded()
                }
            }
        case .denied, .restricted:
            statusMessage = "Camera access is off. Enable it in Settings."
        @unknown default:
            statusMessage = "Camera access is unavailable."
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
            DispatchQueue.main.async {
                self.isSessionRunning = false
            }
        }
    }

    private func configureAndStartIfNeeded() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if !self.isConfigured {
                self.configureSession()
            }

            guard !self.session.isRunning else { return }
            self.session.startRunning()
            DispatchQueue.main.async {
                self.isSessionRunning = true
            }
        }
    }

    private func configureSession() {
        session.beginConfiguration()
        session.sessionPreset = .high

        defer {
            session.commitConfiguration()
        }

        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            DispatchQueue.main.async {
                self.statusMessage = "The front camera is not available."
            }
            return
        }

        session.addInput(input)

        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: visionQueue)
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]

        guard session.canAddOutput(videoOutput) else {
            DispatchQueue.main.async {
                self.statusMessage = "Unable to analyze camera frames."
            }
            return
        }

        session.addOutput(videoOutput)
        videoOutput.connection(with: .video)?.isVideoMirrored = true
        isConfigured = true
    }

    private func processObservation(_ observation: VNHumanBodyPoseObservation?) {
        guard let observation else {
            publishDetection(score: 0, isFullBody: false)
            return
        }

        guard let points = try? observation.recognizedPoints(.all) else {
            publishDetection(score: 0, isFullBody: false)
            return
        }

        let required: [VNHumanBodyPoseObservation.JointName] = [
            .leftShoulder,
            .rightShoulder,
            .leftHip,
            .rightHip,
            .leftKnee,
            .rightKnee,
            .leftAnkle,
            .rightAnkle
        ]

        let visible = required.compactMap { points[$0] }.filter { $0.confidence > 0.28 }
        let score = Double(visible.count) / Double(required.count)

        let shoulders = [points[.leftShoulder], points[.rightShoulder]].compactMap { $0 }
        let ankles = [points[.leftAnkle], points[.rightAnkle]].compactMap { $0 }
        let hasHeightCoverage: Bool
        if let top = shoulders.map(\.location.y).max(), let bottom = ankles.map(\.location.y).min() {
            hasHeightCoverage = (top - bottom) > 0.45
        } else {
            hasHeightCoverage = false
        }

        publishDetection(score: score, isFullBody: score >= 0.75 && hasHeightCoverage)
    }

    private func publishDetection(score: Double, isFullBody: Bool) {
        DispatchQueue.main.async {
            self.confidenceScore = score
            self.fullBodyDetected = isFullBody
            self.statusMessage = isFullBody
                ? "Framing looks good."
                : "Step back until your full body is visible."
        }
    }
}

extension VisionSessionViewModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        let now = Date()
        guard now.timeIntervalSince(lastProcessedTime) >= 0.3 else {
            return
        }
        lastProcessedTime = now

        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(
            cmSampleBuffer: sampleBuffer,
            orientation: .leftMirrored,
            options: [:]
        )

        do {
            try handler.perform([request])
            processObservation(request.results?.first)
        } catch {
            publishDetection(score: 0, isFullBody: false)
        }
    }
}
