import SwiftUI

// MARK: - Read-only Info Row

struct InfoRow: View {
    let icon: String
    let label: String
    var showTopDivider: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .foregroundColor(Color.idvBlue)
                .frame(width: 24, height: 24)
            Text(label)
                .font(.idvSemiBold(14))
                .foregroundColor(Color.idvTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .top) {
            if showTopDivider {
                Color.idvBorderSecondary.frame(height: 1)
            }
        }
    }
}

// MARK: - Driving License Ready View

struct DrivingLicenseReadyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToCapture = false

    var body: some View {
        VStack(spacing: 0) {
            topNavigation
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    illustration
                    headerSection
                    infoList
                        .screenPadding()
                }
                .padding(.bottom, 24)
            }
            Spacer(minLength: 0)
            continueButton
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: $navigateToCapture) {
            IDCaptureView()
        }
    }

    // MARK: Navigation Bar

    private var topNavigation: some View {
        HStack {
            Button(action: { dismiss() }) {
                navIconButton(systemName: "arrow.left")
            }
            Spacer()
            Button(action: {}) {
                navIconButton(systemName: "phone")
            }
        }
        .padding(.horizontal, 12)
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
        Image("driving-license-illustration")
            .resizable()
            .scaledToFit()
            .frame(height: 140)
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
    }

    // MARK: Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Get your driving license ready")
                .font(.idvSemiBold(20))
                .foregroundColor(Color.idvTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text("To ensure your ID is clear enough, make sure:")
                .font(.idvRegular(14))
                .foregroundColor(Color.idvTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .screenPadding()
    }

    // MARK: Info List

    private var infoList: some View {
        VStack(spacing: 0) {
            InfoRow(icon: "square.2.layers.3d.bottom.filled",       label: "Your document against a dark surface where there's no glare")
            InfoRow(icon: "camera.metering.center.weighted.average", label: "The ID document is in focus",            showTopDivider: true)
            InfoRow(icon: "person.text.rectangle",                  label: "All your details are visible",           showTopDivider: true)
            InfoRow(icon: "camera",                                 label: "Make sure your back camera is clean",    showTopDivider: true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.idvBorderSecondary, lineWidth: 1)
        )
    }

    // MARK: Got It Button

    private var continueButton: some View {
        VStack(spacing: 0) {
            Button(action: { navigateToCapture = true }) {
                Text("Got it")
                    .font(.idvSemiBold(14))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(CTAButtonStyle())
            .screenPadding()
            .padding(.top, 16)

            Color.clear.frame(height: 34)
        }
        .background(Color.white)
    }
}

// MARK: - Preview

#Preview("Driving License Ready") {
    NavigationStack {
        DrivingLicenseReadyView()
    }
}
