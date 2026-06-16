import SwiftUI
import UIKit

struct IDPhotoReviewView: View {
    let image: UIImage?
    let side: IDSide
    let onRetake: () -> Void

    @State private var navigateToBackCapture = false
    @State private var navigateToSelfie     = false

    var body: some View {
        VStack(spacing: 0) {
            IDVTopNavigation(variant: .helpOnly())

            // Title
            Text("Is your ID photo clear and readable?")
                .font(.idvSemiBold(20))
                .foregroundColor(Color.idvTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .screenPadding()
                .padding(.top, 16)
                .padding(.bottom, 24)

            // Photo + notification centred in remaining space
            Spacer(minLength: 0)

            VStack(spacing: 16) {
                photoCard
                successNotification
            }
            .screenPadding()

            Spacer(minLength: 0)

            buttonGroup
        }
        .frame(width: UIScreen.main.bounds.width)
        .background(Color.white)
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: $navigateToBackCapture) {
            IDCaptureView(side: .back)
        }
        .fullScreenCover(isPresented: $navigateToSelfie) {
            SelfieReadyView()
        }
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
        .frame(width: UIScreen.main.bounds.width - 2 * Spacing.screenMargin, height: 250)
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
                    .frame(height: 50)
            }
            .buttonStyle(CTAButtonStyle())

            Button(action: onRetake) {
                Text("No, take a new photo")
                    .font(.idvSemiBold(14))
                    .foregroundColor(Color.idvBlue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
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
