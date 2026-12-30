import SwiftUI
import GoogleMobileAds
#if canImport(UIKit)
import UIKit
#endif

struct AdBannerView: View {
    @Environment(\.magicTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let adSize = AdSizeBanner

        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "megaphone.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(theme.accent)
                Text("Advertisement")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }

            AdBannerRepresentable(adSize: adSize)
                .frame(width: adSize.size.width, height: adSize.size.height)
                .frame(maxWidth: .infinity)
                .frame(height: adSize.size.height)
                .clipped()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            theme.accent.opacity(0.38),
                            Color.white.opacity(0.26)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Advertisement")
    }

    private var cardFill: AnyShapeStyle {
        if colorScheme == .light {
            return AnyShapeStyle(Color.white.opacity(0.92))
        }
        return AnyShapeStyle(Color.black.opacity(0.30))
    }
}

private struct AdBannerRepresentable: UIViewRepresentable {
    let adSize: AdSize

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = AdMobManager.shared.bannerUnitID()
        banner.rootViewController = rootViewController()
        banner.clipsToBounds = true
        banner.delegate = context.coordinator
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        // The size is set once, in makeUIView. Setting it again during layout
        // doubled the banner to 640x100, so larger ads came back and were cut off.
        uiView.rootViewController = rootViewController()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        /// True once an ad has shown. After that the SDK refreshes the banner
        /// by itself, and a failed refresh keeps the current ad on screen.
        private var hasLoadedAd = false
        private var failedAttempts = 0
        private var retryTask: Task<Void, Never>?

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            hasLoadedAd = true
            failedAttempts = 0
            retryTask?.cancel()
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            #if DEBUG
            print("AdMob banner failed: \(error.localizedDescription)")
            #endif
            guard !hasLoadedAd else { return }
            failedAttempts += 1
            let delay = AdBannerRetryPolicy.delay(afterFailures: failedAttempts)
            retryTask?.cancel()
            retryTask = Task { @MainActor [weak bannerView] in
                try? await Task.sleep(for: .seconds(delay))
                // While the banner is off screen, wait another round instead of spending a request.
                while !Task.isCancelled, let view = bannerView, view.window == nil {
                    try? await Task.sleep(for: .seconds(delay))
                }
                guard !Task.isCancelled, let bannerView else { return }
                bannerView.load(Request())
            }
        }
    }

    private func rootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    }
}

/// Seconds to wait before asking for another banner after consecutive failed
/// first loads: 20, 40, 80, 160, then every 5 minutes while it is on screen.
enum AdBannerRetryPolicy {
    static func delay(afterFailures failures: Int) -> Double {
        guard failures <= 4 else { return 300 }
        return 20 * Double(1 << max(0, failures - 1))
    }
}
