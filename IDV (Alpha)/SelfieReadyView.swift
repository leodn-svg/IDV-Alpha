import SwiftUI

struct SelfieReadyView: View {
    var onDismiss: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToCapture = false

    private func goBack() {
        if let onDismiss { onDismiss() } else { dismiss() }
    }

    var body: some View {
        VStack(spacing: 0) {
            topNavigation

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    illustration
                    headerSection
                    infoRowsCard
                        .screenPadding()
                        .padding(.top, 8)
                }
                .padding(.bottom, 24)
            }

            Spacer(minLength: 0)
            bottomSection
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: $navigateToCapture) {
            SelfieCaptureView()
        }
    }

    // MARK: Top Navigation

    private var topNavigation: some View {
        HStack {
            Button(action: { goBack() }) {
                navIconButton(systemName: "arrow.left")
            }
            Spacer()
            Button(action: {}) {
                Text("Help")
                    .font(.idvSemiBold(14))
                    .foregroundColor(Color.idvBlue)
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 20)
        .frame(height: 56)
    }

    private func navIconButton(systemName: String) -> some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 1)
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.idvTextPrimary)
        }
        .frame(width: 42, height: 42)
    }

    // MARK: Illustration

    private var illustration: some View {
        Image("selfie-illustration")
            .resizable()
            .scaledToFit()
            .frame(height: 140)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 8)
    }

    // MARK: Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Ready for your selfie?")
                .font(.idvSemiBold(20))
                .foregroundColor(Color.idvTextPrimary)
            Text("We'll guide you into position and then we'll take your photo. Please make sure:")
                .font(.idvRegular(12))
                .foregroundColor(Color.idvTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .screenPadding()
        .padding(.bottom, 24)
    }

    // MARK: Info Rows Card

    private var infoRowsCard: some View {
        VStack(spacing: 0) {
            InfoRow(icon: "icon-light", label: "You're in a well lit area – we need to clearly see your face")
            InfoRow(icon: "icon-face",  label: "Your face has nothing covering it – reading glasses are fine", showTopDivider: true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.idvBorderSecondary, lineWidth: 1)
        )
    }

    // MARK: Bottom Section (pinned)

    private var bottomSection: some View {
        VStack(spacing: 16) {
            infoNotification
            Button(action: { navigateToCapture = true }) {
                Text("Next")
                    .font(.idvSemiBold(14))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(CTAButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .screenPadding()
        .padding(.top, 16)
        .padding(.bottom, 34)
        .background(Color.white)
    }

    // MARK: Info Notification Banner

    private var infoNotification: some View {
        HStack(spacing: 8) {
            Image("icon-info-fill")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundColor(Color.idvBlue)
                .frame(width: 24, height: 24)

            Text("You don't need to worry about how you look, this photo is just for our checks.")
                .font(.idvRegular(12))
                .foregroundColor(Color.idvTextPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Color.idvInfoBg)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.idvInfoBorder, lineWidth: 1)
        )
        .cornerRadius(8)
    }
}

// MARK: - Preview

#Preview("Selfie Ready") {
    NavigationStack {
        SelfieReadyView()
    }
}
