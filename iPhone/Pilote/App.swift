import UIKit
import WebKit
import LocalAuthentication

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Pilote", sessionRole: session.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let cover = UIView()
    private let controller = PiloteController()
    private var background: TimeInterval?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: scene)
        w.rootViewController = controller
        window = w
        w.makeKeyAndVisible()
    }
    func sceneWillResignActive(_ scene: UIScene) {
        guard let window else { return }
        cover.backgroundColor = PiloteController.navy
        cover.frame = window.bounds
        cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(cover)
    }
    func sceneDidEnterBackground(_ scene: UIScene) { background = ProcessInfo.processInfo.systemUptime }
    func sceneDidBecomeActive(_ scene: UIScene) {
        if let t = background, ProcessInfo.processInfo.systemUptime - t >= 60 { controller.lock() }
        background = nil
        cover.removeFromSuperview()
        controller.unlockIfNeeded()
    }
}

final class PiloteController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    static let navy = UIColor(red: 0.06, green: 0.17, blue: 0.26, alpha: 1)
    private let teal = UIColor(red: 0.01, green: 0.42, blue: 0.39, alpha: 1)
    private var cabinet: Cabinet?
    private var web: WKWebView?
    private let body = UIStackView()
    private var locked = false
    private var checking = false
    private var cancelWebDialog: (() -> Void)?
    private let status = UILabel()
    private let preferences = UserDefaults.standard
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Self.navy
        body.axis = .vertical
        body.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(body)
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([body.topAnchor.constraint(equalTo: g.topAnchor), body.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
                                     body.leadingAnchor.constraint(equalTo: g.leadingAnchor), body.trailingAnchor.constraint(equalTo: g.trailingAnchor)])
        if let base = preferences.string(forKey: "cabinet"), let c = Cabinet(base) { cabinet = c; lock() }
        else { setup() }
    }

    private func clean() {
        body.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }
    private func label(_ value: String, _ size: CGFloat, _ color: UIColor, bold: Bool = false) -> UILabel {
        let l = UILabel()
        l.text = value
        l.numberOfLines = 0
        l.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: size, weight: bold ? .semibold : .regular))
        l.adjustsFontForContentSizeCategory = true
        l.textColor = color
        return l
    }
    private func button(_ title: String, _ color: UIColor, _ action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setTitleColor(color, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        b.titleLabel?.adjustsFontSizeToFitWidth = true
        b.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        b.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return b
    }
    private func alert(_ title: String, _ message: String, confirm: String? = nil, action: (() -> Void)? = nil) {
        let a = UIAlertController(title: title, message: message, preferredStyle: .alert)
        if let confirm {
            a.addAction(UIAlertAction(title: "Annuler", style: .cancel))
            a.addAction(UIAlertAction(title: confirm, style: .default) { _ in action?() })
        } else { a.addAction(UIAlertAction(title: "OK", style: .default)) }
        present(a, animated: true)
    }
    private func setup() {
        clean()
        locked = false
        cabinet = nil
        let scroll = UIScrollView()
        scroll.backgroundColor = .systemBackground
        scroll.keyboardDismissMode = .onDrag
        body.addArrangedSubview(scroll)
        let form = UIStackView()
        form.axis = .vertical
        form.spacing = 18
        form.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(form)
        let g = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([form.topAnchor.constraint(equalTo: g.topAnchor, constant: 42),
            form.bottomAnchor.constraint(equalTo: g.bottomAnchor, constant: -26),
            form.leadingAnchor.constraint(equalTo: g.leadingAnchor, constant: 24),
            form.trailingAnchor.constraint(equalTo: g.trailingAnchor, constant: -24),
            form.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -48)])
        form.addArrangedSubview(label("AXIORHUB   /   PILOTE", 14, .secondaryLabel, bold: true))
        form.addArrangedSubview(label("Relier mon cabinet", 29, .label, bold: true))
        form.addArrangedSubview(label("Retrouvez vos dossiers et vos décisions sur ce téléphone. Les traitements restent sur votre installation AxiorHub.", 17, .secondaryLabel))
        form.addArrangedSubview(label("Adresse HTTPS ou invitation", 15, .label, bold: true))
        let field = UITextField()
        field.placeholder = "https://pilote.exemple.fr"
        field.keyboardType = .URL
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.borderStyle = .roundedRect
        field.heightAnchor.constraint(equalToConstant: 50).isActive = true
        field.accessibilityLabel = "Adresse ou invitation du cabinet"
        form.addArrangedSubview(field)
        form.addArrangedSubview(label("Incluez le chemin de l’application, par exemple /agent-courriel, ou collez le lien du QR d’association.", 15, .secondaryLabel))
        let connect = button("Continuer", .white) { [weak self, weak field] in
            guard let self else { return }
            field?.resignFirstResponder()
            guard let c = Cabinet(field?.text ?? "") else {
                self.alert("Adresse invalide", "Utilisez une adresse HTTPS ou une invitation AxiorHub complète.")
                return
            }
            self.alert("Vérifiez votre serveur", c.base + "\n\nVérifiez le domaine avant de saisir vos identifiants.", confirm: "Ouvrir") { [weak self] in
                field?.text = nil
                self?.cabinet = c
                self?.lock()
                self?.unlockIfNeeded()
            }
        }
        connect.backgroundColor = teal
        connect.layer.cornerRadius = 12
        form.addArrangedSubview(connect)
        form.addArrangedSubview(label("5.6.128  ·  Version d’essai", 13, .secondaryLabel))
    }
    func lock() {
        guard cabinet != nil, !locked else { return }
        locked = true
        let cancel = cancelWebDialog
        cancelWebDialog = nil
        cancel?()
        presentedViewController?.dismiss(animated: false)
        clean()
        body.addArrangedSubview(UIView())
        let title = label("AxiorHub Pilote", 26, .white, bold: true)
        title.textAlignment = .center
        body.addArrangedSubview(title)
        body.addArrangedSubview(button("Déverrouiller", .white) { [weak self] in self?.unlockIfNeeded() })
        body.addArrangedSubview(button("Oublier ce serveur", .white) { [weak self] in self?.forget() })
        body.addArrangedSubview(UIView())
    }
    func unlockIfNeeded() {
        guard locked, !checking, view.window != nil else { return }
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else {
            alert("Verrouillage requis", "Configurez un code de déverrouillage dans les réglages de votre iPhone.")
            return
        }
        checking = true
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Déverrouiller votre cabinet AxiorHub") { [weak self] ok, _ in
            DispatchQueue.main.async {
                guard let self else { return }
                self.checking = false
                if ok && self.locked { self.locked = false; self.showCabinet() }
            }
        }
    }
    private func showCabinet() {
        guard let c = cabinet else { return }
        clean()
        let top = UIStackView()
        top.axis = .horizontal
        let domain = label(c.host, 14, .white, bold: true)
        domain.numberOfLines = 1
        domain.textAlignment = .center
        domain.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let back = button("Retour", .white) { [weak self] in
            if self?.web?.canGoBack == true { self?.web?.goBack() } else { self?.go(0) }
        }
        let menu = button("Menu", .white) { [weak self] in self?.menu() }
        for b in [back, menu] { b.widthAnchor.constraint(equalToConstant: 70).isActive = true }
        top.addArrangedSubview(back)
        top.addArrangedSubview(domain)
        top.addArrangedSubview(menu)
        body.addArrangedSubview(top)
        status.numberOfLines = 0
        status.textAlignment = .center
        status.textColor = .white
        status.font = .systemFont(ofSize: 14)
        status.isHidden = true
        body.addArrangedSubview(status)
        let fresh = web == nil
        if fresh {
            let config = WKWebViewConfiguration()
            config.websiteDataStore = .default()
            config.preferences.javaScriptCanOpenWindowsAutomatically = false
            let w = WKWebView(frame: .zero, configuration: config)
            w.navigationDelegate = self
            w.uiDelegate = self
            w.allowsBackForwardNavigationGestures = true
            web = w
        }
        guard let web else { return }
        body.addArrangedSubview(web)
        let tabs = UIStackView()
        tabs.axis = .horizontal
        tabs.distribution = .fillEqually
        tabs.backgroundColor = .white
        for (index,title) in ["À relire","Dossiers","Courriels","Délais"].enumerated() {
            tabs.addArrangedSubview(button(title, teal) { [weak self] in self?.go(index) })
        }
        body.addArrangedSubview(tabs)
        if fresh { web.load(URLRequest(url: c.initial, cachePolicy: .reloadIgnoringLocalCacheData)) }
    }
    private func go(_ index: Int) {
        guard !locked, let c = cabinet, let url = URL(string: c.base + Cabinet.routes[index]) else { return }
        web?.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData))
    }
    private func menu() {
        let a = UIAlertController(title: "AxiorHub Pilote", message: cabinet?.base, preferredStyle: .actionSheet)
        let names = ["Mon résumé","Aujourd’hui","Assistant","Mes tâches","Actualiser","Verrouiller","Ouvrir dans Safari","Oublier ce serveur"]
        for (i,title) in names.enumerated() {
            a.addAction(UIAlertAction(title: title, style: i == 7 ? .destructive : .default) { [weak self] _ in
                guard let self, let c = self.cabinet else { return }
                switch i {
                case 0: self.summary()
                case 1...3: self.go(i+3)
                case 4: self.web?.reload()
                case 5: self.lock()
                case 6: if let u = URL(string: c.base + Cabinet.routes[0]) { UIApplication.shared.open(u) }
                default: self.forget()
                }
            })
        }
        a.addAction(UIAlertAction(title: "Annuler", style: .cancel))
        a.popoverPresentationController?.sourceView = view
        present(a, animated: true)
    }
    private func summary() {
        guard let c = cabinet, let w = web, c.allows(w.url) else { return }
        let js = """
        const r = await fetch(endpoint, {mode:'same-origin',credentials:'same-origin',cache:'no-store',redirect:'error'});
        const s = await r.json();
        return [s.drafts,s.deadlines,s.decisions];
        """
        w.callAsyncJavaScript(js, arguments: ["endpoint": c.base + "/api440/mobile/summary"], in: nil, in: .defaultClient) { [weak self] result in
            guard let self, !self.locked, self.cabinet?.base == c.base else { return }
            guard case .success(let value) = result, let n = value as? [Int], n.count == 3 else {
                self.alert("Résumé indisponible", "Vérifiez votre connexion au cabinet."); return
            }
            self.alert("Mon résumé", "Brouillons à valider · \(n[0])\nÉchéances proches · \(n[1])\nPoints à décider · \(n[2])")
        }
    }
    private func forget() {
        alert("Oublier ce serveur ?", "La session locale sera effacée. Retirez aussi le téléphone des appareils associés du cabinet pour le révoquer.", confirm: "Oublier") { [weak self] in
            guard let self else { return }
            self.preferences.removeObject(forKey: "cabinet")
            self.web?.stopLoading()
            self.web?.navigationDelegate = nil
            self.web?.uiDelegate = nil
            self.web = nil
            self.cabinet = nil
            self.clean()
            WKWebsiteDataStore.default().removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) {
                self.setup()
            }
        }
    }
    private func notice(_ message: String) { status.text = message; status.isHidden = false }
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.targetFrame?.isMainFrame == false { decisionHandler(.allow); return }
        guard cabinet?.allows(action.request.url) == true else {
            notice("Ce lien sort de l’espace du cabinet.")
            decisionHandler(.cancel); return
        }
        if action.targetFrame == nil {
            decisionHandler(.cancel)
            webView.load(action.request)
            return
        }
        decisionHandler(.allow)
    }
    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        if response.isForMainFrame && (cabinet?.allows(response.response.url) != true || !response.canShowMIMEType) {
            notice("Pour ce document, utilisez le navigateur du téléphone.")
            decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard let c = cabinet, let url = webView.url, c.allows(url), url.query?.contains("jeton=") != true else { return }
        preferences.set(c.base, forKey: "cabinet")
        cabinet = Cabinet(c.base)
        status.isHidden = true
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code != NSURLErrorCancelled { notice("Serveur inaccessible. Vérifiez le réseau, le certificat et l’adresse du cabinet.") }
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code != NSURLErrorCancelled { notice("Chargement interrompu. Réessayez depuis le menu.") }
    }
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        guard !locked, presentedViewController == nil else { completionHandler(); return }
        let a = UIAlertController(title: cabinet?.host, message: message, preferredStyle: .alert)
        cancelWebDialog = { completionHandler() }
        a.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            guard let done = self?.cancelWebDialog else { return }
            self?.cancelWebDialog = nil
            done()
        })
        present(a, animated: true)
    }
    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        guard !locked, presentedViewController == nil else { completionHandler(false); return }
        let a = UIAlertController(title: cabinet?.host, message: message, preferredStyle: .alert)
        cancelWebDialog = { completionHandler(false) }
        let finish: (Bool) -> Void = { [weak self] accepted in
            guard self?.cancelWebDialog != nil else { return }
            self?.cancelWebDialog = nil
            completionHandler(accepted)
        }
        a.addAction(UIAlertAction(title: "Annuler", style: .cancel) { _ in finish(false) })
        a.addAction(UIAlertAction(title: "Confirmer", style: .default) { _ in finish(true) })
        present(a, animated: true)
    }
}
