import AVFoundation
import SwiftUI

struct VisionSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = VisionSessionViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: .indigo)

                VStack(spacing: 18) {
                    Spacer()

                    ZStack {
                        cameraFrame
                    }
                    .overlay(alignment: .topTrailing) {
                        Text(viewModel.fullBodyDetected ? "Aligned" : "Scanning")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(viewModel.fullBodyDetected ? Color.green.opacity(0.4) : Color.white.opacity(0.12))
                            .clipShape(Capsule())
                            .padding()
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Vision Mode")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)

                            Text("This now uses the native iPhone camera plus Apple's body-pose detection to verify full-body framing. MediaPipe can be swapped in later if you need tighter pose scoring.")
                                .font(.system(size: 14))
                                .foregroundStyle(ZenTheme.textSecondary)
                        }
                    }

                    Button(viewModel.fullBodyDetected ? "Start Guided Session" : "Keep Centering") {
                        if viewModel.fullBodyDetected {
                            dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.fullBodyDetected == false)

                    Spacer()
                }
                .padding(20)
            }
            .onAppear {
                viewModel.requestAccessAndStart()
            }
            .onDisappear {
                viewModel.stop()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
        }
    }

    private var cameraFrame: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(Color.black.opacity(0.32))
                .frame(height: 420)

            if viewModel.authorizationStatus == .authorized {
                CameraPreviewView(session: viewModel.session)
                    .frame(height: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .stroke(viewModel.fullBodyDetected ? Color.green.opacity(0.7) : Color.white.opacity(0.18), lineWidth: 2)
                    )
                    .overlay(alignment: .center) {
                        VStack(spacing: 18) {
                            Image(systemName: "figure.stand")
                                .font(.system(size: 88, weight: .ultraLight))
                                .foregroundStyle(Color.white.opacity(0.35))

                            Text(viewModel.statusMessage)
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                    }
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Body confidence")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(ZenTheme.textSecondary)
                            Text("\(Int(viewModel.confidenceScore * 100))%")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        .padding(16)
                    }
            } else {
                VStack(spacing: 14) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 52))
                        .foregroundStyle(Color.white.opacity(0.85))
                    Text(viewModel.statusMessage)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            }
        }
    }
}
