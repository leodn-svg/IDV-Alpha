import SwiftUI
import AVFoundation

// MARK: - Oval Cutout Overlay

struct SelfieOvalOverlay: View {
    // Matches Figma: 244 × 360 pt oval, centred horizontally, top at 196 pt
    private let ovalW: CGFloat = 244
    private let ovalH: CGFloat = 360
    private let ovalTopY: CGFloat = 196

    var body: some View {
        GeometryReader { geo in
            let rect = ovalRect(in: geo.size)
            Path { path in
                path.addRect(CGRect(origin: .zero, size: geo.size))
                path.addEllipse(in: rect)
            }
            .fill(Color.black.opacity(0.6), style: FillStyle(eoFill: true))
        }
        .ignoresSafeArea()
    }

    private func ovalRect(in size: CGSize) -> CGRect {
        CGRect(x: (size.width - ovalW) / 2, y: ovalTopY, width: ovalW, height: ovalH)
    }
}

// MARK: - Oval Border (white → green with ripple)

struct SelfieOvalBorder: View {
    var isGreen: Bool = false

    private let ovalW: CGFloat = 244
    private let ovalH: CGFloat = 360
    private let ovalTopY: CGFloat = 196

    @State private var rippleScaleX: CGFloat = 1.0
    @State private var rippleScaleY: CGFloat = 1.0
    @State private var rippleOpacity: Double  = 0.0

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(
                x: (geo.size.width - ovalW) / 2,
                y: ovalTopY,
                width: ovalW,
                height: ovalH
            )
            ZStack {
                // Ripple ring
                Ellipse()
                    .strokeBorder(Color.idvCaptureGreen, lineWidth: 3.5)
                    .frame(width: ovalW, height: ovalH)
                    .scaleEffect(x: rippleScaleX, y: rippleScaleY)
                    .opacity(rippleOpacity)

                // Fixed border — grows thicker when green
                Ellipse()
                    .strokeBorder(isGreen ? Color.idvCaptureGreen : Color.white,
                                  lineWidth: isGreen ? 6 : 3.5)
                    .frame(width: ovalW, height: ovalH)
                    .animation(.easeInOut(duration: 0.5), value: isGreen)
            }
            .position(x: rect.midX, y: rect.midY)
        }
        .ignoresSafeArea()
        .onChange(of: isGreen) { _, green in
            if green {
                rippleScaleX = 1.0
                rippleScaleY = 1.0
                rippleOpacity = 0.6
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 1.3).repeatForever(autoreverses: false)) {
                        rippleScaleX  = 1.03
                        rippleScaleY  = 1.03
                        rippleOpacity = 0.0
                    }
                }
            } else {
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) {
                    rippleScaleX  = 1.0
                    rippleScaleY  = 1.0
                    rippleOpacity = 0.0
                }
            }
        }
    }
}

// MARK: - Selfie Capture View

struct SelfieCaptureView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var camera = CameraSessionManager()

    @State private var sheetVisible    = false
    @State private var showHelp        = false
    @State private var cutoutGreen     = false
    @State private var showCenteredPill = false   // "Keep your face centered"
    @State private var showHoldStill   = false    // "Hold still..."
    @State private var holdStillDots   = 1
    @State private var showReview      = false

    private let sheetSpring: Animation = .spring(response: 0.45, dampingFraction: 0.82)
    private func closeHelp() { withAnimation(sheetSpring) { showHelp = false } }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Live front camera
            CameraPreviewView(session: camera.session)
                .ignoresSafeArea()

            // Dark overlay with oval hole
            SelfieOvalOverlay()

            // Oval border
            SelfieOvalBorder(isGreen: cutoutGreen)

            // Bottom sheet
            bottomSheet
                .offset(y: sheetVisible ? 0 : 600)
                .animation(sheetSpring, value: sheetVisible)

            // Permission denied
            if camera.permissionDenied { permissionDeniedOverlay }

            // Help backdrop
            Color(red: 33/255, green: 38/255, blue: 48/255)
                .opacity(showHelp ? 0.3 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(showHelp)
                .onTapGesture { closeHelp() }
                .animation(sheetSpring, value: showHelp)

            // Help sheet
            VStack { Spacer(); helpSheet }
                .offset(y: showHelp ? 0 : 600)
                .animation(sheetSpring, value: showHelp)
        }
        .overlay(alignment: .top) { topNavigation }
        // Pills overlay — both at y=138, crossfade between them
        .overlay(alignment: .top) {
            ZStack {
                // "Keep your face centered" — full-width pill
                Text("Keep your face centered")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                    .background(Color.black.opacity(0.8))
                    .clipShape(Capsule())
                    .padding(.horizontal, 16)
                    .opacity(showCenteredPill ? 1 : 0)

                // "Hold still..." — compact animated pill
                ZStack {
                    Text("Hold still...").opacity(0)
                    Text("Hold still\(String(repeating: ".", count: holdStillDots))")
                }
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(Color.black.opacity(0.8))
                .clipShape(Capsule())
                .opacity(showHoldStill ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.35), value: showCenteredPill)
            .animation(.easeInOut(duration: 0.35), value: showHoldStill)
            .padding(.top, 138)
        }
        .ignoresSafeArea()
        .navigationBarHidden(true)
        .onAppear {
            camera.cameraPosition = .front
            camera.requestAccessAndStart()
            withAnimation(sheetSpring.delay(0.55)) { sheetVisible = true }
        }
        .onDisappear { camera.stop() }
        .onChange(of: showHoldStill) { _, showing in
            guard showing else { return }
            holdStillDots = 1
            Task { @MainActor in
                while showHoldStill {
                    try? await Task.sleep(for: .milliseconds(500))
                    if showHoldStill { holdStillDots = holdStillDots % 3 + 1 }
                }
            }
        }
        .fullScreenCover(isPresented: $showReview) {
            ReviewingPhotosView()
        }
    }

    // MARK: Capture Sequence

    private func startCaptureSequence() {
        // Sheet slides down
        withAnimation(sheetSpring) { sheetVisible = false }

        // "Keep your face centered" pill appears
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.easeIn(duration: 0.3)) { showCenteredPill = true }
        }

        // Crossfade to "Hold still..."  after ~1.5 s
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
            withAnimation { showCenteredPill = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                showHoldStill = true
            }
        }

        // Oval turns green after ~2.5 s of "Hold still"
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.8) {
            cutoutGreen = true
        }

        // Navigate to reviewing screen
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.8) {
            showReview = true
        }
    }

    // MARK: Top Navigation

    private var statusBarHeight: CGFloat {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
            .statusBarManager?.statusBarFrame.height ?? 44
    }

    private var topNavigation: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
            }
            .padding(.leading, 8)
            Spacer()
            Button(action: { withAnimation(sheetSpring) { showHelp = true } }) {
                Text("Help")
                    .font(.idvSemiBold(14))
                    .foregroundColor(.white)
            }
            .padding(.trailing, 16)
        }
        .frame(height: 56)
        .padding(.top, statusBarHeight)
    }

    // MARK: Bottom Sheet

    private var bottomSheet: some View {
        VStack(spacing: 0) {
            VStack(spacing: 32) {
                Text("Place your face in the oval and tap 'I'm ready' to begin")
                    .font(.idvSemiBold(20))
                    .foregroundColor(Color.idvTextPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .screenPadding()
                    .padding(.top, 24)

                Button(action: { startCaptureSequence() }) {
                    Text("I'm ready")
                        .font(.idvSemiBold(14))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(CTAButtonStyle())
                .screenPadding()
                .padding(.bottom, 16)
            }
            Color.white.frame(height: 34)
        }
        .background(Color.white)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16))
    }

    // MARK: Help Sheet

    private var helpSheet: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Text("Tips for taking your selfie")
                        .font(.idvSemiBold(20))
                        .foregroundColor(Color.idvTextPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button(action: { closeHelp() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color.idvTextPrimary)
                            .frame(width: 24, height: 24)
                    }
                }
                Text("The picture will be taken automatically once your face is in the oval. To make sure everything goes smoothly:")
                    .font(.idvRegular(14))
                    .foregroundColor(Color.idvTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 16) {
                    selfieHelpTipRow("You're in a well lit area")
                    selfieHelpTipRow("Nothing is covering your face")
                    selfieHelpTipRow("Look directly at the camera")
                }
            }
            .screenPadding()
            .padding(.top, 24)
            .padding(.bottom, 16)

            Color.white.frame(height: 34)
        }
        .background(Color.white)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16))
    }

    private func selfieHelpTipRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(Color.idvBlue)
                .frame(width: 24, height: 24)
            Text(text)
                .font(.idvRegular(14))
                .foregroundColor(Color.idvTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
    }

    // MARK: Permission Denied

    private var permissionDeniedOverlay: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 44))
                    .foregroundColor(.white)
                Text("Camera access required")
                    .font(.idvSemiBold(18))
                    .foregroundColor(.white)
                Text("Please enable camera access in Settings.")
                    .font(.idvRegular(14))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button(action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("Open Settings")
                        .font(.idvSemiBold(14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Color.idvBlue)
                        .clipShape(Capsule())
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Selfie Capture") {
    SelfieCaptureView()
}
