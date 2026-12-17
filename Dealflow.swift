// Dealflow desktop widget: a borderless WKWebView window at desktop level, like Highrise.
// Data lives in ~/Library/Application Support/Dealflow:
//   index.html          the page
//   deals/YYYY-MM-DD.json  one deal per day (written by the daily scheduled task)
//   answers.json        your three questions per deal (written by this app)
import Cocoa
import WebKit

let support = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/Application Support/Dealflow")
let dealsDir = support.appendingPathComponent("deals")
let answersFile = support.appendingPathComponent("answers.json")
let pageFile = support.appendingPathComponent("index.html")

final class WidgetWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class DragStrip: NSView {
    override func mouseDown(with event: NSEvent) { window?.performDrag(with: event) }
}

final class App: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    var window: WidgetWindow!
    var web: WKWebView!
    var signature = ""

    // First launch from a download: copy the bundled page and starter deals into place,
    // and register a login item so the widget comes back after a restart.
    func setUp() {
        let fm = FileManager.default
        try? fm.createDirectory(at: dealsDir, withIntermediateDirectories: true)
        if let res = Bundle.main.resourceURL {
            let page = res.appendingPathComponent("index.html")
            if fm.fileExists(atPath: page.path) {
                try? fm.removeItem(at: pageFile)
                try? fm.copyItem(at: page, to: pageFile)
            }
            let bundled = (try? fm.contentsOfDirectory(at: res.appendingPathComponent("deals"), includingPropertiesForKeys: nil)) ?? []
            for u in bundled where u.pathExtension == "json" {
                let dest = dealsDir.appendingPathComponent(u.lastPathComponent)
                if !fm.fileExists(atPath: dest.path) { try? fm.copyItem(at: u, to: dest) }
            }
        }
        let agent = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents/com.dealflow.widget.plist")
        let exe = Bundle.main.executablePath ?? CommandLine.arguments[0]
        let plist: [String: Any] = ["Label": "com.dealflow.widget", "ProgramArguments": [exe],
                                    "RunAtLoad": true, "LimitLoadToSessionType": "Aqua"]
        let current = NSDictionary(contentsOf: agent) as? [String: Any]
        if (current?["ProgramArguments"] as? [String])?.first != exe,
           let d = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
            try? fm.createDirectory(at: agent.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? d.write(to: agent)
        }
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        setUp()
        let w: CGFloat = 820, h: CGFloat = 500
        let vf = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1470, height: 900)
        // Default spot: left of Highrise (which sits near the right edge), top-aligned.
        let x = max(vf.minX + 16, vf.maxX - 400 - 60 - 16 - w)
        let rect = NSRect(x: x, y: vf.maxY - h - 12, width: w, height: h)
        window = WidgetWindow(contentRect: rect, styleMask: [.borderless, .resizable], backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.minSize = NSSize(width: 640, height: 360)
        window.setFrameAutosaveName("DealflowWindow")

        let cfg = WKWebViewConfiguration()
        cfg.userContentController.add(self, name: "dealflow")
        web = WKWebView(frame: NSRect(origin: .zero, size: rect.size), configuration: cfg)
        web.autoresizingMask = [.width, .height]
        web.setValue(false, forKey: "drawsBackground")
        web.navigationDelegate = self
        web.uiDelegate = self
        web.wantsLayer = true
        web.layer?.cornerRadius = 20
        web.layer?.masksToBounds = true

        let root = NSView(frame: NSRect(origin: .zero, size: rect.size))
        root.autoresizingMask = [.width, .height]
        root.addSubview(web)
        let strip = DragStrip(frame: NSRect(x: 0, y: rect.height - 36, width: rect.width, height: 36))
        strip.autoresizingMask = [.width, .minYMargin]
        root.addSubview(strip)
        window.contentView = root

        load()
        window.orderFront(nil)

        // Pick up the new morning deal: local files every 10 minutes, GitHub at launch, hourly and on wake.
        syncFromGitHub()
        Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { [weak self] _ in self?.reloadIfChanged() }
        Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in self?.syncFromGitHub() }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.reloadIfChanged()
            DispatchQueue.main.asyncAfter(deadline: .now() + 20) { self?.syncFromGitHub() } // give Wi-Fi time to reconnect
        }
    }

    // New deals are published to the repo's deals/ folder, listed in deals/index.json.
    let feed = "https://raw.githubusercontent.com/SamyudhaR/dealflow/main/deals/"

    func syncFromGitHub() {
        guard let indexURL = URL(string: feed + "index.json") else { return }
        var req = URLRequest(url: indexURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        req.setValue("Dealflow-widget", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { [weak self] data, resp, _ in
            guard let self, let data, (resp as? HTTPURLResponse)?.statusCode == 200,
                  let ids = (try? JSONSerialization.jsonObject(with: data)) as? [String] else { return }
            let valid = ids.filter { $0.range(of: #"^\d{4}-\d{2}-\d{2}$"#, options: .regularExpression) != nil }
            let missing = valid.filter { !FileManager.default.fileExists(atPath: dealsDir.appendingPathComponent($0 + ".json").path) }
            let group = DispatchGroup()
            for id in missing {
                guard let u = URL(string: self.feed + id + ".json") else { continue }
                group.enter()
                URLSession.shared.dataTask(with: URLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)) { d, r, _ in
                    defer { group.leave() }
                    guard let d, (r as? HTTPURLResponse)?.statusCode == 200, d.count < 500_000,
                          (try? JSONSerialization.jsonObject(with: d)) is [String: Any] else { return }
                    try? d.write(to: dealsDir.appendingPathComponent(id + ".json"), options: .atomic)
                }.resume()
            }
            group.notify(queue: .main) { self.reloadIfChanged() }
        }.resume()
    }

    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows f: Bool) -> Bool {
        window.orderFront(nil); return true
    }

    func currentSignature() -> String {
        let files = (try? FileManager.default.contentsOfDirectory(at: dealsDir, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        let parts = files.filter { $0.pathExtension == "json" }.map { u -> String in
            let d = (try? u.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate)?.timeIntervalSince1970 ?? 0
            return "\(u.lastPathComponent):\(d)"
        }.sorted()
        let day = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .none)
        return parts.joined(separator: "|") + day
    }

    func reloadIfChanged() { if currentSignature() != signature { load() } }

    func load() {
        signature = currentSignature()
        var deals: [Any] = []
        let files = (try? FileManager.default.contentsOfDirectory(at: dealsDir, includingPropertiesForKeys: nil)) ?? []
        for u in files where u.pathExtension == "json" {
            guard let data = try? Data(contentsOf: u),
                  var obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { continue }
            obj["id"] = u.deletingPathExtension().lastPathComponent
            deals.append(obj)
        }
        let answers = (try? Data(contentsOf: answersFile)).flatMap { try? JSONSerialization.jsonObject(with: $0) } ?? [:]
        func json(_ v: Any) -> String {
            let d = (try? JSONSerialization.data(withJSONObject: v)) ?? Data("null".utf8)
            return String(decoding: d, as: UTF8.self).replacingOccurrences(of: "<", with: "\\u003c")
        }
        let js = "window.DEALS=\(json(deals));window.ANSWERS=\(json(answers));"
        let ucc = web.configuration.userContentController
        ucc.removeAllUserScripts()
        ucc.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web.loadFileURL(pageFile, allowingReadAccessTo: support)
    }

    // Save "your three questions" from the page.
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        guard let body = m.body as? [String: Any], let id = body["id"] as? String, let q = body["q"] as? [Any] else { return }
        var all = ((try? Data(contentsOf: answersFile)).flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]) ?? [:]
        all[id] = q
        if let d = try? JSONSerialization.data(withJSONObject: all, options: [.prettyPrinted]) { try? d.write(to: answersFile) }
    }

    // Open source links in the default browser.
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let u = a.request.url, ["http", "https"].contains(u.scheme ?? ""), a.navigationType == .linkActivated {
            NSWorkspace.shared.open(u); decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }
    func webView(_ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures f: WKWindowFeatures) -> WKWebView? {
        if let u = a.request.url, ["http", "https"].contains(u.scheme ?? "") { NSWorkspace.shared.open(u) }
        return nil
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
