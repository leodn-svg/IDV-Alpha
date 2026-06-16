import SwiftUI

struct ReviewingPhotosView: View {

    var body: some View {
        VStack(spacing: 0) {
            topNavigation
            Spacer()
            content
            Spacer()
            Color.clear.frame(height: 34) // home indicator
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .ignoresSafeArea(edges: .bottom)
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

    // MARK: Centred Content

    private var content: some View {
        VStack(spacing: 24) {
            Image("reviewing-photos-illustration")
                .resizable()
                .scaledToFit()
                .frame(width: 279, height: 279)

            VStack(spacing: 16) {
                Text("We're reviewing your photos")
                    .font(.idvSemiBold(16))
                    .foregroundColor(Color.idvTextPrimary)
                    .multilineTextAlignment(.center)

                Text("This shouldn't take too long. We'll send you a text to let you know when we're done.")
                    .font(.idvRegular(12))
                    .foregroundColor(Color.idvTextPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Please don't delete the app while you wait – it'll take longer to continue if you do.")
                    .font(.idvRegular(12))
                    .foregroundColor(Color.idvTextSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .screenPadding()
        }
    }
}

// MARK: - Preview

#Preview("Reviewing Photos") {
    ReviewingPhotosView()
}
