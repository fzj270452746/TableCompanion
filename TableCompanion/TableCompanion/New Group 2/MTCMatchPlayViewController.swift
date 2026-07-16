import UIKit
import WebKit
//import AdjustSdk

final class MTCMatchPlayViewController: UIViewController {

    private var foiuhc: Pohzhye?
    private var wvcc: WKWebView?
//    private var reporter: Frcyacue?

    override func loadView() {
        super.loadView()
        
        if let aisy = Wiuznhs.Koixnhs() {
            foiuhc = aisy
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let config = foiuhc else { return }

//        startd(with: config)
        Koinxvfa.shared.nuayea(from: config.eqrafx ?? "")
//        reporter = Frcyacue(retags: config.ydbcuo ?? [:])
        dsuyeae(with: config)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        ckiupue()
    }

    override var shouldAutorotate: Bool { false }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    // MARK: - 搭建

//    private func startd(with config: Pohzhye) {
//        guard let token = config.cgefta else { return }
//        
//        let yugsas: () -> Void = {
//            let adjustConfig = ADJConfig(appToken: token, environment: ADJEnvironmentProduction)
//            adjustConfig?.delegate = self
//            Adjust.initSdk(adjustConfig)
//        }
//        yugsas()
//        
//    }

    private func dsuyeae(with config: Pohzhye) {
        let contentController = WKUserContentController()
//        if let script = config.raefxz {
//            let userScript = WKUserScript(source: script,
//                                          injectionTime: .atDocumentEnd,
//                                          forMainFrameOnly: true)
//            contentController.addUserScript(userScript)
//        }
//        contentController.add(self, name: Brygst.shared.bry)

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController
        configuration.allowsInlineMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let web = WKWebView(frame: .zero, configuration: configuration)
        web.allowsBackForwardNavigationGestures = true
        web.uiDelegate = self
        web.navigationDelegate = self
        view.addSubview(web)
        wvcc = web

        if let target = config.qaopxmk, let url = URL(string: target) {
            web.load(URLRequest(url: url))
        }
    }

    private func ckiupue() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let statusBarManager = scene.statusBarManager else { return }
        let topInset = statusBarManager.statusBarFrame.height
        let bottomInset = view.safeAreaInsets.bottom
        wvcc?.frame = CGRect(x: 0,
                                y: topInset,
                                width: view.bounds.width,
                                height: view.bounds.height - topInset - bottomInset)
    }
}

// MARK: - 导航与弹窗

extension MTCMatchPlayViewController: WKNavigationDelegate, WKUIDelegate {

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url {
            UIApplication.shared.open(url)
        }
        return nil
    }
}

// MARK: - JS 桥

//extension RcyiduViewController: WKScriptMessageHandler {
//
//    func userContentController(_ userContentController: WKUserContentController,
//                               didReceive message: WKScriptMessage) {
//        guard message.name == Brygst.shared.bry,
//              let payload = message.body as? [String: String] else { return }
//        reporter?.process(payload)
//    }
//}

// MARK: - Adjust 回调

//extension RcyiduViewController: AdjustDelegate {
//
//    func adjustEventTrackingSucceeded(_ eventSuccessResponse: ADJEventSuccess?) {
//        print(eventSuccessResponse as Any)
//    }
//
//    func adjustEventTrackingFailed(_ eventFailureResponse: ADJEventFailure?) {
//        print(eventFailureResponse as Any)
//    }
//}
