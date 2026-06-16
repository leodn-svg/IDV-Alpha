import SwiftUI

struct IDVTopNavigation: View {

    enum Variant {
        case standard(onPhone: (() -> Void)? = nil)
        case camera(onHelp: () -> Void)
        case helpOnly(onHelp: (() -> Void)? = nil)
    }

    var variant: Variant = .standard()
    var onBack: (() -> Void)? = nil

    var body: some View {
        HStack {
            if case .helpOnly = variant {
                Spacer()
            } else {
                Button(action: { onBack?() }) {
                    Image(systemName: leftIcon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(foregroundColor)
                        .frame(width: 24, height: 24)
                }
                Spacer()
            }
            rightContent
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 56, maxHeight: 56)
    }

    private var leftIcon: String {
        switch variant {
        case .standard:  return "arrow.left"
        case .camera:    return "xmark"
        case .helpOnly:  return ""
        }
    }

    private var foregroundColor: Color {
        switch variant {
        case .standard:  return Color.idvTextPrimary
        case .camera:    return .white
        case .helpOnly:  return Color.idvTextPrimary
        }
    }

    @ViewBuilder
    private var rightContent: some View {
        switch variant {
        case .standard(let onPhone):
            Button(action: { onPhone?() }) {
                Image(systemName: "phone")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(foregroundColor)
                    .frame(width: 24, height: 24)
            }
        case .camera(let onHelp):
            Button(action: onHelp) {
                Text("Help")
                    .font(.idvSemiBold(14))
                    .foregroundColor(.white)
            }
        case .helpOnly(let onHelp):
            Button(action: { onHelp?() }) {
                Text("Help")
                    .font(.idvSemiBold(14))
                    .foregroundColor(Color.idvBlue)
            }
        }
    }
}
