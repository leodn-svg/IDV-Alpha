import SwiftUI

// ============================================================
//  DESIGN SYSTEM
//  Edit this file to update colours, fonts, and spacing across
//  the entire prototype.
// ============================================================

// MARK: - Colours

extension Color {

    // Brand
    static let idvBlue          = Color(hex: "4831BD")  // Primary / CTA
    static let idvBluePressed   = Color(hex: "072D60")  // CTA pressed state

    // Text
    static let idvTextPrimary   = Color(hex: "212630")  // Headings, labels
    static let idvTextSecondary = Color(hex: "586174")  // Captions, sub-labels

    // Info badge
    static let idvInfoBg        = Color(hex: "EDEAFF")  // Badge background
    static let idvInfoBorder    = Color(hex: "AFA3EA")  // Badge border

    // Step tracker
    static let idvInactive      = Color(hex: "C5CDD9")  // Inactive circle / dashed line

    // List rows
    static let idvRowPressed      = Color(hex: "F2F4F7")  // Row pressed background
    static let idvBorderSecondary = Color(hex: "E3E6EC")  // Row dividers + card border

    // Capture + success states
    static let idvCaptureGreen    = Color(hex: "94CF67")  // Cutout border when ID detected
    static let idvSuccessBg       = Color(hex: "EBFADE")  // Success notification background
    static let idvSuccessBorder   = Color(hex: "BBE59A")  // Success notification border

}

// MARK: - Hex helper (do not edit)

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double( int        & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Typography

extension Font {

    // Uses the Open Sans variable font (single .ttf file).
    // Weight is applied via .weight() — no separate files needed.
    // If the font still falls back, print UIFont.familyNames at runtime to
    // find the exact registered name and update openSansFamily below.

    private static let openSansFamily = "Open Sans"

    static func idvSemiBold(_ size: CGFloat) -> Font {
        .custom(openSansFamily, size: size).weight(.semibold)
    }

    static func idvRegular(_ size: CGFloat) -> Font {
        .custom(openSansFamily, size: size).weight(.regular)
    }
}

// MARK: - Spacing

enum Spacing {
    /// Horizontal margin from screen edge to content. Single source of truth.
    /// Change this value to update margins across the entire app.
    static let screenMargin: CGFloat = 20

    static let xs:  CGFloat = 4
    static let s:   CGFloat = 8
    static let m:   CGFloat = 16
    static let l:   CGFloat = 24
    static let xl:  CGFloat = 32
}

// MARK: - Radius

enum Radius {
    static let badge:   CGFloat = 4
    static let card:    CGFloat = 16
    static let button:  CGFloat = 24   // full capsule via .clipShape(Capsule())
    static let avatar:  CGFloat = 100  // full circle
}

// MARK: - View modifier — apply standard screen-edge horizontal padding

extension View {
    /// Adds the standard horizontal screen margin (`Spacing.screenMargin`).
    /// Use this everywhere instead of literal padding values to keep margins
    /// consistent across the app.
    func screenPadding() -> some View {
        self.padding(.horizontal, Spacing.screenMargin)
    }
}
