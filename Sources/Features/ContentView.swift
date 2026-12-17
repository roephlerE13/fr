import SwiftUI
import UIKit
import WebKit

/// Màn hình duy nhất của app: toàn bộ giao diện là game HTML trong WKWebView.
struct ContentView: View {
    var body: some View {
        GameWebView()
            .ignoresSafeArea()
            .background(Color.black)
            .statusBarHidden(true)
            .persistentSystemOverlays(.hidden)
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}

struct GameWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        // JS gọi: webkit.messageHandlers.haptic.postMessage("light" | "medium")
        config.userContentController.add(context.coordinator, name: "haptic")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.backgroundColor = .black
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.delaysContentTouches = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        web.allowsBackForwardNavigationGestures = false

        // Tìm Game/index.html (thư mục tham chiếu), nếu không có thì tìm index.html ở gốc bundle.
        let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Game")
            ?? Bundle.main.url(forResource: "index", withExtension: "html")

        if let url {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            web.loadHTMLString(
                "<body style='background:#000;color:#ccc;font:18px sans-serif;padding:32px'>Không tìm thấy Game/index.html trong app. Kiểm tra lại project.yml.</body>",
                baseURL: nil
            )
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        private let light = UIImpactFeedbackGenerator(style: .light)
        private let medium = UIImpactFeedbackGenerator(style: .medium)

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.name == "haptic" else { return }
            if (message.body as? String) == "medium" {
                medium.impactOccurred()
            } else {
                light.impactOccurred()
            }
        }
    }
}

#Preview {
    ContentView()
}
