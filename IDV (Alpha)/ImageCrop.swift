import UIKit

extension UIImage {

    /// Normalises the image orientation so cgImage W/H match the visual dimensions.
    func orientationFixed() -> UIImage {
        guard imageOrientation != .up else { return self }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }

    /// Crops the image to the region shown through the ID cutout rectangle.
    ///
    /// The camera preview uses `.resizeAspectFill`, so the captured image extends
    /// beyond the screen edges. This method reverses that transform to find the
    /// exact pixels that were visible inside the cutout.
    ///
    /// - Parameters:
    ///   - screenSize: Full screen size in **points**.
    ///   - cutoutRect: Cutout frame in **points** (origin from top-left of screen).
    func croppedToIDCutout(screenSize: CGSize, cutoutRect: CGRect) -> UIImage {
        let base = orientationFixed()
        guard let cgImg = base.cgImage else { return self }

        let imgW = CGFloat(cgImg.width)
        let imgH = CGFloat(cgImg.height)

        let s    = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
                       .screen.scale ?? 3.0     // points → pixels
        let scrW = screenSize.width  * s
        let scrH = screenSize.height * s

        // aspectFill: scale so the image COVERS the screen entirely
        let fillScale  = max(scrW / imgW, scrH / imgH)

        // How many image-pixels overflow each edge after filling the screen
        let overflowX  = (imgW * fillScale - scrW) / 2
        let overflowY  = (imgH * fillScale - scrH) / 2

        // Convert cutout rect from screen-points → image-pixels
        let cropRect = CGRect(
            x:      (cutoutRect.minX * s + overflowX) / fillScale,
            y:      (cutoutRect.minY * s + overflowY) / fillScale,
            width:  (cutoutRect.width  * s)            / fillScale,
            height: (cutoutRect.height * s)            / fillScale
        )

        let safe = cropRect.intersection(CGRect(x: 0, y: 0, width: imgW, height: imgH))
        guard !safe.isNull, let cropped = cgImg.cropping(to: safe) else { return self }
        return UIImage(cgImage: cropped, scale: base.scale, orientation: .up)
    }
}
