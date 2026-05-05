import SwiftUI
import UIKit

struct IDPhotoReviewView: View {
    let image: UIImage?
    let side: IDSide
    let onRetake: () -> Void

    @State private var navigateToBackCapture = false
    @State private var navigateToSelfie      = false

    var body: some View {
        ZStack {
            // Main review content
            VStack(spacing: 0) {
                topNavigation

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Is your ID photo clear and readable?")
                            .font(.idvSemiBold(20))
                            .foregroundColor(Color.idvTextPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 16)

                        photoCard
                            .padding(.top, 16)

                        successNotification

                        Spacer().frame(height: 0)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .screenPadding()
                    .padding(.bottom, 16)
                }

                Spacer(minLength: 0)
                buttonGroup
            }
            .background(Color.white)
            .navigationBarHidden(true)
            .ignoresSafeArea(edges: .bottom)

            // SelfieReadyView slides in from the right like a navigation push
            SelfieReadyView(onDismiss: { navigateToSelfie = false })
                .offset(x: navigateToSelfie ? 0 : (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen.bounds.width ?? 430)
                .animation(.easeInOut(duration: 0.32), value: navigateToSelfie)
        }
        .fullScreenCover(isPresented: $navigateToBackCapture) {
            IDCaptureView(side: .back)
        }
    }

    // MARK: Top Navigation

    private var topNavigation: some View {
        HStack {
            Spacer()
            Button(action: {}) {
                Text("Help")
                    .font(.idvSemiBold(14))
                    .foregroundColor(Color.idvBlue)
            }
            .padding(.trailing, 20)
        }
        .frame(height: 56)
    }

    // MARK: Photo Card

    private var photoCard: some View {
        ZStack {
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.idvInactive.opacity(0.25)
                VStack(spacing: 8) {
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color.idvInactive)
                    Text("Photo preview\n(real device only)")
                        .font(.idvRegular(12))
                        .foregroundColor(Color.idvTextSecondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 250)
        .clipped()
        .cornerRadius(10)
    }

    // MARK: Success Notification

    private var successNotification: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(Color(hex: "447D18"))
                .frame(width: 24, height: 24)
            Text("Looks good – your ID is clear.")
                .font(.idvRegular(12))
                .foregroundColor(Color.idvTextPrimary)
            Spacer()
        }
        .padding(16)
        .background(Color.idvSuccessBg)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.idvSuccessBorder, lineWidth: 1)
        )
        .cornerRadius(8)
    }

    // MARK: Button Group

    private var buttonGroup: some View {
        VStack(spacing: 16) {
            Button(action: {
                switch side {
                case .front: navigateToBackCapture = true
                case .back:  navigateToSelfie      = true
                }
            }) {
                Text("Yes, the photo is clear")
                    .font(.idvSemiBold(14))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(CTAButtonStyle())

            Button(action: onRetake) {
                Text("No, take a new photo")
                    .font(.idvSemiBold(14))
                    .foregroundColor(Color.idvBlue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(Color.idvBorderSecondary, lineWidth: 1)
                    )
            }
        }
        .screenPadding()
        .padding(.top, 16)
        .padding(.bottom, 34)
        .background(Color.white)
    }
}

// MARK: - Preview

#Preview("ID Photo Review – Front") {
    IDPhotoReviewView(image: nil, side: .front, onRetake: {})
}

#Preview("ID Photo Review – Back") {
    IDPhotoReviewView(image: nil, side: .back, onRetake: {})
}
