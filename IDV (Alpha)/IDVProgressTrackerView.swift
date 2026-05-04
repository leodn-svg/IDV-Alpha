import SwiftUI

// MARK: - CTA Button Style

struct CTAButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color.idvBluePressed : Color.idvBlue)
            .foregroundColor(.white)
            .clipShape(Capsule())
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Step Indicator

enum StepState { case complete, active, inactive }

struct StepIndicator: View {
    let state: StepState

    var body: some View {
        ZStack {
            Circle()
                .fill(state == .complete ? Color.idvBlue : Color.clear)
            Circle()
                .strokeBorder(
                    state == .inactive ? Color.idvInactive : Color.idvBlue,
                    lineWidth: state == .complete ? 0 : 1.75
                )
            if state == .complete {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(width: 24, height: 24)
    }
}

// MARK: - Connector Line

enum LineStyle { case solid, dashed, none }

struct ConnectorLine: View {
    let style: LineStyle

    var body: some View {
        GeometryReader { geo in
            switch style {
            case .solid:
                Rectangle()
                    .fill(Color.idvBlue)
                    .frame(width: 1.5)
                    .frame(maxWidth: .infinity)
            case .dashed:
                Path { path in
                    path.move(to: CGPoint(x: geo.size.width / 2, y: 0))
                    path.addLine(to: CGPoint(x: geo.size.width / 2, y: geo.size.height))
                }
                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                .foregroundColor(Color.idvInactive)
            case .none:
                Color.clear
            }
        }
    }
}

// MARK: - Time Badge

struct TimeBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.idvRegular(12))
            .foregroundColor(Color.idvBlue)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.idvInfoBg)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(Color.idvInfoBorder, lineWidth: 1)
            )
            .cornerRadius(4)
    }
}

// MARK: - Person Illustration

struct PersonIllustration: View {
    var body: some View {
        ZStack {
            Circle().fill(Color.idvInfoBg)
            Image(systemName: "person.fill")
                .font(.system(size: 22, weight: .regular))
                .foregroundColor(Color.idvBlue)
        }
        .frame(width: 48, height: 48)
    }
}

// MARK: - Active Step Card

struct ActiveStepCard: View {
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                TimeBadge(text: "5 minutes")
                VStack(alignment: .leading, spacing: 4) {
                    Text("Confirm your identity")
                        .font(.idvSemiBold(14))
                        .foregroundColor(Color.idvTextPrimary)
                    Text("We'll ask for a photo of your physical ID and a selfie")
                        .font(.idvRegular(12))
                        .foregroundColor(Color.idvTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.leading, 16)
            .padding(.vertical, 16)
            .padding(.trailing, 8)

            Spacer(minLength: 0)

            PersonIllustration()
                .padding(.trailing, 16)
        }
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.idvBlue, lineWidth: 1.5)
        )
        .cornerRadius(16)
    }
}

// MARK: - Path Column

struct PathColumn: View {
    let state: StepState
    let topLine: LineStyle
    let bottomLine: LineStyle

    var body: some View {
        VStack(spacing: 0) {
            ConnectorLine(style: topLine)
                .frame(maxHeight: .infinity)
            StepIndicator(state: state)
            ConnectorLine(style: bottomLine)
                .frame(maxHeight: .infinity)
        }
        .frame(width: 40)
    }
}

// MARK: - Main View

struct IDVProgressTrackerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToIDSelect = false

    var body: some View {
        VStack(spacing: 0) {
            topNavigation
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    headerSection
                    progressSteps
                        .padding(.horizontal, 16)
                }
            }
            continueButton
        }
        .background(Color.white)
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToIDSelect) {
            IDSelectView()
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
            Text("Step 2 of 4")
                .font(.idvSemiBold(12))
                .foregroundColor(Color.idvTextSecondary)
            Text("Good start, 3 steps left and you're set for 2% cashback")
                .font(.idvSemiBold(20))
                .foregroundColor(Color.idvTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 24)
    }

    // MARK: Progress Steps

    private var progressSteps: some View {
        VStack(spacing: 0) {

            // Step 1 — Complete
            HStack(alignment: .center, spacing: 0) {
                PathColumn(state: .complete, topLine: .none, bottomLine: .solid)
                Text("Tell us about you")
                    .font(.idvSemiBold(12))
                    .foregroundColor(Color.idvTextPrimary)
                    .padding(16)
                Spacer()
            }
            .frame(minHeight: 52)

            // Step 2 — Active (expanded card)
            HStack(alignment: .top, spacing: 0) {
                PathColumn(state: .active, topLine: .solid, bottomLine: .dashed)
                ActiveStepCard()
                    .padding(.vertical, 8)
            }
            .frame(minHeight: 100)

            // Step 3 — Inactive
            HStack(alignment: .center, spacing: 0) {
                PathColumn(state: .inactive, topLine: .dashed, bottomLine: .dashed)
                Text("Add your employment, income and spending")
                    .font(.idvSemiBold(12))
                    .foregroundColor(Color.idvTextPrimary)
                    .padding(16)
                Spacer()
            }
            .frame(minHeight: 52)

            // Step 4 — Inactive (last)
            HStack(alignment: .center, spacing: 0) {
                PathColumn(state: .inactive, topLine: .dashed, bottomLine: .none)
                Text("Order your card")
                    .font(.idvSemiBold(12))
                    .foregroundColor(Color.idvTextPrimary)
                    .padding(16)
                Spacer()
            }
            .frame(minHeight: 52)
        }
    }

    // MARK: Continue Button

    private var continueButton: some View {
        VStack(spacing: 0) {
            Button(action: { navigateToIDSelect = true }) {
                Text("Continue")
                    .font(.idvSemiBold(14))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(CTAButtonStyle())
            .padding(.horizontal, 16)
            .padding(.top, 16)

            Color.clear.frame(height: 34)
        }
        .background(Color.white)
    }
}

// MARK: - Preview

#Preview("IDV Progress Tracker") {
    IDVProgressTrackerView()
}
