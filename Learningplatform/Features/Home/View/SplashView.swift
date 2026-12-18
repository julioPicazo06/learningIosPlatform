import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Sigue a `LaunchScreen` con el mismo PNG y `scaledToFill`, para que el mapache no salte.
struct SplashView: View {
    /// Cyan de Afinador: 43, 198, 196.
    private static let cyan = Color(red: 43 / 255, green: 198 / 255, blue: 196 / 255)

    var body: some View {
        ZStack {
            Self.cyan.ignoresSafeArea()
            splashImage
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var splashImage: some View {
        #if canImport(UIKit)
        if let image = UIImage(named: "SplashMapache") {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
        #elseif canImport(AppKit)
        if let url = Bundle.main.url(forResource: "SplashMapache", withExtension: "png"),
           let image = NSImage(contentsOf: url) {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
        #endif
    }
}

#Preview {
    SplashView()
}
