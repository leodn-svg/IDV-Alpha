import SwiftUI

// MARK: - Row Button Style

struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color.idvRowPressed : Color.white)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - ID Option Row

struct IDOptionRow: View {
    let icon: String
    let label: String
    var showTopDivider: Bool = false
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(Color.idvBlue)
                    .frame(width: 24, height: 24)
                Text(label)
                    .font(.idvSemiBold(14))
                    .foregroundColor(Color.idvTextPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.idvTextSecondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowButtonStyle())
        .overlay(alignment: .top) {
            if showTopDivider {
                Color.idvBorderSecondary.frame(height: 1)
            }
        }
    }
}

// MARK: - ID Select View

struct IDSelectView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToDrivingLicense = false

    var body: some View {
        VStack(spacing: 0) {
            topNavigation
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    optionsList
                        .screenPadding()
                }
            }
            Spacer()
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToDrivingLicense) {
            DrivingLicenseReadyView()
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
        .padding(.horizontal, 7)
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

    // MARK: Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Let's take a photo of your ID")
                .font(.idvSemiBold(20))
                .foregroundColor(Color.idvTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text("The document must be valid and in date. Choose an ID type to continue.")
                .font(.idvRegular(12))
                .foregroundColor(Color.idvTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .screenPadding()
        .padding(.top, 16)
    }

    // MARK: Options List

    private var optionsList: some View {
        VStack(spacing: 0) {
            IDOptionRow(icon: "icon-passport",        label: "Passport")
            IDOptionRow(icon: "icon-driving-license", label: "UK driving license", showTopDivider: true, action: { navigateToDrivingLicense = true })
            IDOptionRow(icon: "icon-driving-license", label: "EU national ID",     showTopDivider: true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.idvBorderSecondary, lineWidth: 1)
        )
    }
}

// MARK: - Preview

#Preview("ID Select") {
    NavigationStack {
        IDSelectView()
    }
}
