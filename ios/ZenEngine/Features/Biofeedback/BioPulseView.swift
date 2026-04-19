import AVFoundation
import CoreImage
import QuartzCore
import SwiftUI

struct BioPulseView: View {
    @StateObject private var controller = BioPulseController()

    var body: some View {
        CalmModalContainer {
            LinearGradient(
                colors: [controller.backgroundColor.opacity(0.95), Color.white.opacity(0.95)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        } content: {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("Bio-Pulse")
                        .font(.system(size: 36, weight: .semibold, design: .serif))
                        .foregroundStyle(ZenTheme.ink)
                    Text("Place your fingertip over the back camera and flash. Watch the interface soften as your pulse steadies.")
                        .font(.system(size: 15))
                        .foregroundStyle(ZenTheme.subtleInk)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 28)

                ZStack {
                    Circle()
                        .fill(controller.backgroundColor.opacity(0.32))
                        .frame(width: 210, height: 210)
                        .blur(radius: 6)

                    Circle()
                        .stroke(Color.white.opacity(0.55), lineWidth: 10)
                        .frame(width: 184, height: 184)

                    VStack(spacing: 8) {
                        Text(controller.bpmText)
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(ZenTheme.ink)
                        Text(controller.statusText)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(ZenTheme.subtleInk)
                    }
                }
                .scaleEffect(controller.isDetectingPulse ? 1.04 : 0.96)
                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: controller.isDetectingPulse)

                FrostedCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("How to use it")
                            .font(.system(size: 22, weight: .semibold, design: .serif))
                            .foregroundStyle(ZenTheme.ink)
                        Text("1. Cover the back camera with one fingertip.\n2. Keep gentle pressure for 15-20 seconds.\n3. Breathe slowly and watch for the color shift from warm red to calm blue.")
                            .font(.system(size: 14))
                            .foregroundStyle(ZenTheme.textSecondary)
                        Text(controller.message)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(ZenTheme.subtleInk)
                    }
                }

                Button {
                    controller.toggle()
                } label: {
                    Text(controller.isRunning ? "Stop Bio-Pulse" : "Start Bio-Pulse")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(ZenTheme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.white.opacity(0.56))
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .onDisappear {
            controller.stop()
        }
    }
}

final class BioPulseController: NSObject, ObservableObject {
    @Published private(set) var bpm: Int?
    @Published private(set) var isRunning = false
    @Published private(set) var isDetectingPulse = false
    @Published private(set) var message = "Use a real iPhone for this feature. Simulator will fall back to a guided demo pulse."
    @Published private(set) var backgroundColor: Color = Color(red: 0.96, green: 0.72, blue: 0.68)

    private let session = AVCaptureSession()
    private let output = AVCaptureVideoDataOutput()
    private let context = CIContext()
    private let processingQueue = DispatchQueue(label: "bio.pulse.processing")
    private var smoothing: Double = 0
    private var recentValues: [(time: TimeInterval, value: Double)] = []
    private var peakTimes: [TimeInterval] = []
    private var lastPeakTime: TimeInterval = 0
    private var mockTimer: Timer?

    var bpmText: String {
        if let bpm {
            return "\(bpm) BPM"
        }
        return "-- BPM"
    }

    var statusText: String {
        if isRunning == false {
            return "Ready"
        }
        return isDetectingPulse ? "Pulse detected" : "Searching for signal"
    }

    func toggle() {
        isRunning ? stop() : start()
    }

    func start() {
        guard AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) != nil else {
            startMock()
            return
        }

        guard configureSession() else {
            startMock()
            return
        }

        isRunning = true
        message = "Hold steady. A stable fingertip signal gives the cleanest BPM estimate."
        processingQueue.async { [session] in
            session.startRunning()
        }
    }

    func stop() {
        mockTimer?.invalidate()
        mockTimer = nil

        if session.isRunning {
            session.stopRunning()
        }

        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
           device.hasTorch {
            try? device.lockForConfiguration()
            device.torchMode = .off
            device.unlockForConfiguration()
        }

        bpm = nil
        isRunning = false
        isDetectingPulse = false
        message = "Use a real iPhone for this feature. Simulator will fall back to a guided demo pulse."
        backgroundColor = Color(red: 0.96, green: 0.72, blue: 0.68)
        recentValues.removeAll()
        peakTimes.removeAll()
    }

    private func startMock() {
        isRunning = true
        isDetectingPulse = true
        message = "Running in demo mode. On a real iPhone, fingertip camera input will replace this simulated pulse."
        var mockBPM = 86.0
        mockTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            mockBPM = max(64, mockBPM - Double.random(in: 1...3))
            bpm = Int(mockBPM.rounded())
            backgroundColor = color(for: bpm ?? 0)
        }
    }

    private func configureSession() -> Bool {
        if session.inputs.isEmpty == false {
            enableTorchIfPossible()
            return true
        }
        session.beginConfiguration()
        session.sessionPreset = .low

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            session.commitConfiguration()
            return false
        }

        session.addInput(input)

        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.setSampleBufferDelegate(self, queue: processingQueue)

        guard session.canAddOutput(output) else {
            session.commitConfiguration()
            return false
        }

        session.addOutput(output)
        session.commitConfiguration()

        enableTorchIfPossible()

        return true
    }

    private func process(sampleBuffer: CMSampleBuffer) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let extent = ciImage.extent
        let centerRect = CGRect(
            x: extent.midX - 20,
            y: extent.midY - 20,
            width: 40,
            height: 40
        )

        guard let filter = CIFilter(name: "CIAreaAverage") else { return }
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(CIVector(cgRect: centerRect), forKey: kCIInputExtentKey)
        guard let outputImage = filter.outputImage else { return }

        var bitmap = [UInt8](repeating: 0, count: 4)
        context.render(outputImage, toBitmap: &bitmap, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBA8, colorSpace: nil)

        let red = Double(bitmap[0]) / 255.0
        let green = Double(bitmap[1]) / 255.0
        let blue = Double(bitmap[2]) / 255.0
        let normalizedRed = red / max(red + green + blue, 0.001)
        let timestamp = CACurrentMediaTime()

        smoothing = (smoothing * 0.85) + (normalizedRed * 0.15)
        recentValues.append((timestamp, smoothing))
        recentValues = Array(recentValues.suffix(90))

        let average = recentValues.map { $0.value }.reduce(0, +) / Double(max(recentValues.count, 1))
        let threshold = average + 0.01
        let signalStrong = red > 0.6 && red > green && red > blue

        if signalStrong && smoothing > threshold && timestamp - lastPeakTime > 0.45 {
            lastPeakTime = timestamp
            peakTimes.append(timestamp)
            peakTimes = Array(peakTimes.suffix(8))
        }

        let computedBPM = estimateBPM()

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            isDetectingPulse = signalStrong
            if signalStrong == false {
                message = "Press a little more gently over the lens and flash until the signal stabilizes."
            } else {
                message = "Good signal. Stay still and let the breath lengthen."
            }
            if let computedBPM {
                bpm = computedBPM
                backgroundColor = color(for: computedBPM)
            }
        }
    }

    private func estimateBPM() -> Int? {
        guard peakTimes.count >= 3 else { return nil }
        let intervals = zip(peakTimes.dropFirst(), peakTimes).map { current, previous in
            current - previous
        }
        let averageInterval = intervals.reduce(0, +) / Double(intervals.count)
        guard averageInterval > 0.45, averageInterval < 1.5 else { return nil }
        return Int((60 / averageInterval).rounded())
    }

    private func enableTorchIfPossible() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              device.hasTorch else { return }
        try? device.lockForConfiguration()
        try? device.setTorchModeOn(level: 0.2)
        device.unlockForConfiguration()
    }

    private func color(for bpm: Int) -> Color {
        let normalized = min(max((Double(bpm) - 60) / 40, 0), 1)
        let red = 0.62 + (normalized * 0.28)
        let green = 0.72 + ((1 - normalized) * 0.12)
        let blue = 0.88 - (normalized * 0.24)
        return Color(red: red, green: green, blue: blue)
    }
}

extension BioPulseController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        process(sampleBuffer: sampleBuffer)
    }
}
