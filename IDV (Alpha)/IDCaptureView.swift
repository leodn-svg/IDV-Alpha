import SwiftUI
import AVFoundation
import Combine
import UIKit

// MARK: - Camera Preview (UIKit bridge)

final class _CameraPreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> _CameraPreviewUIView {
        let view = _CameraPreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: _CameraPreviewUIView, context: Context) {}
}

// MARK: - Camera Session Manager

final class CameraSessionManager: NSObject, ObservableObject {
    let session = AVCaptureSession()
    @Published var permissionDenied = false
    @Published var capturedImage: UIImage?

    var cameraPosition: AVCaptureDevice.Position = .back

    private let sessionQueue    = DispatchQueue(label: "idv.camera.session")
    private let photoOutput     = AVCapturePhotoOutput()
    private var pendingCropRect:   CGRect?
    private var pendingScreenSize: CGSize?

    func requestAccessAndStart() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            sessionQueue.async { self.configureAndStart() }
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                if granted {
                    self.sessionQueue.async { self.configureAndStart() }
                } else {
                    DispatchQueue.main.async { self.permissionDenied = true }
                }
            }
        default:
            DispatchQueue.main.async { self.permissionDenied = true }
        }
    }

    private func configureAndStart() {
        session.beginConfiguration()
        session.sessionPreset = .photo

        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: cameraPosition),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
        }

        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }

        session.commitConfiguration()
        session.startRunning()
    }

    func capturePhoto(cropTo rect: CGRect, screenSize: CGSize) {
        pendingCropRect   = rect
        pendingScreenSize = screenSize
        sessionQueue.async {
            let settings = AVCapturePhotoSettings()
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    func reset() {
        pendingCropRect   = nil
        pendingScreenSize = nil
        DispatchQueue.main.async { self.capturedImage = nil }
    }

    func stop() {
        sessionQueue.async { self.session.stopRunning() }
    }
}

extension CameraSessionManager: @preconcurrency AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        guard let data  = photo.fileDataRepresentation(),
              let raw   = UIImage(data: data) else { return }

        var result = raw
        if let rect = pendingCropRect, let size = pendingScreenSize {
            result = raw.croppedToIDCutout(screenSize: size, cutoutRect: rect)
        }
        DispatchQueue.main.async { self.capturedImage = result }
    }
}

// MARK: - Dark Overlay with ID Cutout

struct IDCutoutOverlay: View {
    let cutoutCornerRadius: CGFloat

    var body: some View {
        GeometryReader { geo in
            let (w, h) = cutoutSize(screenWidth: geo.size.width)
            let rect = CGRect(x: 16, y: 164, width: w, height: h)
            Path { path in
                path.addRect(CGRect(origin: .zero, size: geo.size))
                path.addRoundedRect(in: rect, cornerSize: CGSize(width: cutoutCornerRadius, height: cutoutCornerRadius))
            }
            .fill(Color.black.opacity(0.6), style: FillStyle(eoFill: true))
        }
        .ignoresSafeArea()
    }
}

// MARK: - Cutout Border (white → green, with ripple pulse behind)

struct IDCutoutBorder: View {
    let cutoutCornerRadius: CGFloat
    var isGreen: Bool = false

    @State private var rippleScale:   CGFloat = 1.0
    @State private var rippleOpacity: Double  = 0.0

    var body: some View {
        GeometryReader { geo in
            let (w, h) = cutoutSize(screenWidth: geo.size.width)
            ZStack {
                // Ripple ring — expands outward and fades, sits behind the main border
                RoundedRectangle(cornerRadius: cutoutCornerRadius)
                    .strokeBorder(Color.idvCaptureGreen, lineWidth: 3.5)
                    .frame(width: w, height: h)
                    .scaleEffect(rippleScale)
                    // isGreen guard ensures the ripple is invisible even if the
                    // repeatForever animation is still running internally
                    .opacity(isGreen ? rippleOpacity : 0)

                // Fixed border — colour transitions white → green, never moves
                RoundedRectangle(cornerRadius: cutoutCornerRadius)
                    .strokeBorder(isGreen ? Color.idvCaptureGreen : Color.white, lineWidth: 3.5)
                    .frame(width: w, height: h)
                    .animation(.easeInOut(duration: 0.4), value: isGreen)
            }
            .position(x: geo.size.width / 2, y: 164 + h / 2)
        }
        .ignoresSafeArea()
        .onChange(of: isGreen) { _, green in
            if green {
                // Start from the border edge and grow outward very slightly so
                // the ripple never visually detaches from the green line
                rippleScale   = 1.0
                rippleOpacity = 0.6
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 1.3).repeatForever(autoreverses: false)) {
                        rippleScale   = 1.03
                        rippleOpacity = 0.0
                    }
                }
            } else {
                // Kill the animation immediately so retake shows no pulse
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) {
                    rippleScale   = 1.0
                    rippleOpacity = 0.0
                }
            }
        }
    }
}

// Width = screen minus 16 pt on each side; height scales from original 335×217 ratio
private func cutoutSize(screenWidth: CGFloat) -> (CGFloat, CGFloat) {
    let width  = screenWidth - 32
    let height = width * (217.0 / 335.0)
    return (width, height)
}

// MARK: - Side

enum IDSide: Equatable {
    case front, back

    var bottomSheetText: String {
        switch self {
        case .front: return "Place the front of your ID in the box and tap 'I'm ready' to begin"
        case .back:  return "Now place the back of your ID in the box and tap 'I'm ready' to begin"
        }
    }
}

// MARK: - ID Capture View

struct IDCaptureView: View {
    var side: IDSide = .front
    @Environment(\.dismiss) private var dismiss
    @StateObject private var camera = CameraSessionManager()

    // Sheet & help states
    @State private var sheetVisible  = false
    @State private var showHelp      = false

    // Capture sequence states
    @State private var showHoldStill = false
    @State private var holdStillDots = 1
    @State private var cutoutGreen   = false
    @State private var showReview    = false

    private let cutoutCornerRadius: CGFloat = 8
    private let sheetSpring: Animation = .spring(response: 0.45, dampingFraction: 0.82)

    private func closeHelp() { withAnimation(sheetSpring) { showHelp = false } }

    private func startCaptureSequence() {
        // 1 — slide sheet down
        withAnimation(sheetSpring) { sheetVisible = false }

        // 2 — "Hold still…" appears after sheet finishes sliding
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            withAnimation(.easeIn(duration: 0.25)) { showHoldStill = true }
        }

        // 3 — border goes green + pulse after 3 s
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.55) {
            cutoutGreen = true
        }

        // 4 — capture photo 0.7 s after green; navigation happens via onChange
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.25) {
            let screen = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
                .screen.bounds.size ?? CGSize(width: 375, height: 812)
            let w = screen.width - 32
            let h = w * (217.0 / 335.0)
            camera.capturePhoto(
                cropTo:     CGRect(x: 16, y: 164, width: w, height: h),
                screenSize: screen
            )
        }
    }

    private func resetForRetake() {
        showReview    = false
        cutoutGreen   = false
        showHoldStill = false
        camera.reset()
        withAnimation(sheetSpring.delay(0.3)) { sheetVisible = true }
    }

    var body: some View {
        ZStack(alignment: .bottom) {

            // 1 — Live camera feed
            CameraPreviewView(session: camera.session)
                .ignoresSafeArea()

            // 2 — Dark overlay with cutout hole
            IDCutoutOverlay(cutoutCornerRadius: cutoutCornerRadius)

            // 3 — Cutout border (white → green)
            IDCutoutBorder(cutoutCornerRadius: cutoutCornerRadius, isGreen: cutoutGreen)

            // 4 — "Hold still…" pill, positioned 64pt below cutout bottom
            if showHoldStill {
                GeometryReader { geo in
                    let (_, cutoutH) = cutoutSize(screenWidth: geo.size.width)
                    let pillTopY = 164 + cutoutH + 64

                    VStack(spacing: 0) {
                        Spacer().frame(height: pillTopY)
                        HStack(spacing: 0) {
                            Text("Hold still")
                            // Fixed-width slot for dots — sized to "..." so "Hold still" never moves
                            ZStack(alignment: .leading) {
                                Text("...").opacity(0)
                                Text(String(repeating: ".", count: holdStillDots))
                            }
                        }
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(Color.black.opacity(0.8))
                        .clipShape(Capsule())
                            .frame(maxWidth: .infinity)
                        Spacer()
                    }
                }
                .ignoresSafeArea()
                .transition(.opacity)
            }

            // 5 — Bottom sheet
            bottomSheet
                .offset(y: sheetVisible ? 0 : 600)
                .animation(sheetSpring, value: sheetVisible)

            // 6 — Permission denied
            if camera.permissionDenied { permissionDeniedOverlay }

            // 7 — Help backdrop + sheet
            Color(red: 33/255, green: 38/255, blue: 48/255)
                .opacity(showHelp ? 0.3 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(showHelp)
                .onTapGesture { closeHelp() }
                .animation(sheetSpring, value: showHelp)

            VStack { Spacer(); helpSheet }
                .offset(y: showHelp ? 0 : 600)
                .animation(sheetSpring, value: showHelp)
        }
        .overlay(alignment: .top) { topNavigation }
        .ignoresSafeArea()
        .navigationBarHidden(true)
        .onAppear {
            camera.requestAccessAndStart()
            withAnimation(sheetSpring.delay(0.55)) { sheetVisible = true }
        }
        .onDisappear { camera.stop() }
        // Navigate as soon as the delegate delivers the cropped image
        .onChange(of: camera.capturedImage) { _, image in
            if image != nil { showReview = true }
        }
        .onChange(of: showHoldStill) { _, showing in
            guard showing else { return }
            holdStillDots = 1
            Task { @MainActor in
                while showHoldStill {
                    try? await Task.sleep(for: .milliseconds(500))
                    if showHoldStill {
                        holdStillDots = holdStillDots % 3 + 1
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showReview) {
            IDPhotoReviewView(image: camera.capturedImage, side: side, onRetake: resetForRetake)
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
                Text(side.bottomSheetText)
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
            // Home indicator safe area
            Color.white.frame(height: 34)
        }
        .background(Color.white)
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: 16,
            topTrailingRadius: 16
        ))
    }

    // MARK: Help Sheet

    private var helpSheet: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {

                // Header: title + close button
                HStack(alignment: .top) {
                    Text("Tips for taking the picture")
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

                // Subtitle
                Text("Once your ID is in the box, we'll take the photo automatically. To ensure it's clear enough, make sure:")
                    .font(.idvRegular(14))
                    .foregroundColor(Color.idvTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                // Checklist
                VStack(alignment: .leading, spacing: 16) {
                    helpTipRow("Your document against a dark surface")
                    helpTipRow("The document is in focus")
                    helpTipRow("All your details are visible")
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

    private func helpTipRow(_ text: String) -> some View {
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
                Text("Please enable camera access in Settings to scan your ID.")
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

#Preview("ID Capture") {
    NavigationStack {
        IDCaptureView()
    }
}
