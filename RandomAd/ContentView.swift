import SwiftUI
import MessageUI
import JavaScriptCore
import UIKit
import AVKit

// Native shell only: networking, regex, Messages composer, UI.
// All behavior lives in core.js in the repo, fetched fresh every launch,
// so updates are a push to core.js — no rebuild, no re-sign.
let coreURL = "https://api.github.com/repos/jackalopealope/shortcut-/contents/core.js"

struct Plan: Decodable {
    var coreVersion: Int
    var advertiser: String
    var advertiserSource: String?
    var nextCandidate: String?
    var format: Int
    var tries: Int
    var endpoint: String
    var payload: String
    var imagePattern: String
    var videoPattern: String
    var bundlePattern: String
    var youtubePattern: String?
    var ytEndpoint: String?
    var filters: Filters?
    var messageBody: String
    var subject: String?
    var fetchLabel: String
    var sendLabel: String
}

struct Filters: Decodable {
    var whiteMax: Double?
    var flatMax: Double?
    var rejectAlpha: Bool?
    var rejectStills: Bool?
    var videoOnly: Bool?
}

struct Contact: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var destination: String  // phone number or email
}

struct ContentView: View {
    @State private var status = "Loading core…"
    @State private var mediaData: Data?
    @State private var mediaName = "ad.jpg"
    @State private var showComposer = false
    @State private var busy = false
    @State private var coreJS: String?
    @State private var plan: Plan?
    @State private var contacts: [Contact] = ContentView.loadContacts()
    @State private var learned: [String] =
        UserDefaults.standard.stringArray(forKey: "learnedAdvertisers") ?? []
    @State private var ytToken: String =
        UserDefaults.standard.string(forKey: "ytadToken") ?? ""
    @State private var currentAttempt = 1
    @State private var selectedID: UUID?
    @State private var showContacts = false

    var selected: Contact? { contacts.first { $0.id == selectedID } ?? contacts.first }

    static func loadContacts() -> [Contact] {
        guard let d = UserDefaults.standard.data(forKey: "contacts"),
              let list = try? JSONDecoder().decode([Contact].self, from: d) else { return [] }
        return list
    }
    func saveContacts() {
        if let d = try? JSONEncoder().encode(contacts) {
            UserDefaults.standard.set(d, forKey: "contacts")
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(status).multilineTextAlignment(.center).padding()
            if let mediaData, let img = UIImage(data: mediaData) {
                Image(uiImage: img).resizable().scaledToFit()
                    .frame(maxHeight: 320).padding(.horizontal)
            } else if let mediaData, mediaName.hasSuffix(".mp4"),
                      let url = previewURL(mediaData) {
                VideoPlayer(player: AVPlayer(url: url))
                    .frame(height: 320).padding(.horizontal)
            }
            Button(busy ? "Fetching…" : (plan?.fetchLabel ?? "Random Ad")) {
                Task { await fetchAd() }
            }
            .font(.title2).disabled(busy || coreJS == nil)
            HStack {
                if contacts.isEmpty {
                    Text("No contacts yet").foregroundStyle(.secondary)
                } else {
                    Picker("To", selection: $selectedID) {
                        ForEach(contacts) { c in Text(c.name).tag(Optional(c.id)) }
                    }.pickerStyle(.menu)
                }
                Button("Contacts") { showContacts = true }
            }
            Button(selected.map { "Send to \($0.name)" } ?? (plan?.sendLabel ?? "Send")) {
                showComposer = true
            }
            .disabled(mediaData == nil)
            Button("Reload core") { Task { await loadCore() } }
                .font(.footnote)
        }
        .task { await loadCore() }
        .sheet(isPresented: $showComposer) {
            if let mediaData {
                if let dest = selected?.destination, dest.contains("@") {
                    if MFMailComposeViewController.canSendMail() {
                        MailComposer(data: mediaData, filename: mediaName,
                                     body: plan?.messageBody ?? "",
                                     subject: plan?.subject ?? "", recipient: dest)
                    } else {
                        Text("That contact is an email, but Mail isn't set up on this phone. Sending email through Messages relays via your carrier gateway without TLS and Gmail blocks it. Set up Mail, or use a phone number for this contact.")
                            .padding()
                    }
                } else {
                    MessageComposer(data: mediaData, filename: mediaName,
                                    body: plan?.messageBody ?? "",
                                    recipients: selected.map { [$0.destination] } ?? [])
                }
            }
        }
        .sheet(isPresented: $showContacts) {
            ContactsView(contacts: $contacts, selectedID: $selectedID,
                         ytToken: $ytToken, onChange: saveContacts)
        }
    }

    func loadCore() async {
        status = "Reloading core…"
        let bust = "\(coreURL)?t=\(Int(Date().timeIntervalSince1970))"
        if let js = await get(bust), let p = makePlan(js) {
            coreJS = js; plan = p
            status = "Core v\(p.coreVersion) loaded — pool \(learned.count) learned — tap for a random ad"
        } else {
            status = "Couldn't load core.js — check connection, tap Reload core"
        }
    }

    func makePlan(_ js: String) -> Plan? {
        guard let ctx = JSContext() else { return nil }
        ctx.evaluateScript(js)
        ctx.setObject(learned, forKeyedSubscript: "LEARNED_ADVERTISERS" as NSString)
        ctx.setObject(currentAttempt, forKeyedSubscript: "ATTEMPT" as NSString)
        guard let fn = ctx.objectForKeyedSubscript("plan"),
              let out = fn.call(withArguments: [])?.toString(),
              let data = out.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(Plan.self, from: data)
    }

    // Every successful find grows the on-device pool: the winning
    // advertiser (proven to have ads) plus one fresh generated candidate
    // from the plan, so the pool gains at least one site per ad found.
    func learn(_ p: Plan) {
        if !learned.contains(p.advertiser) { learned.append(p.advertiser) }
        if let c = p.nextCandidate, !learned.contains(c) { learned.append(c) }
        UserDefaults.standard.set(learned, forKey: "learnedAdvertisers")
    }
    // A learned site that returns nothing when tried gets culled, so dead
    // candidates don't accumulate. Proven sites re-enter on their next win.
    func prune(_ p: Plan) {
        guard p.advertiserSource == "learned" else { return }
        learned.removeAll { $0 == p.advertiser }
        UserDefaults.standard.set(learned, forKey: "learnedAdvertisers")
    }

    func fetchAd() async {
        guard let coreJS else { return }
        busy = true; defer { busy = false }
        var attempt = 0
        var maxTries = 12
        while attempt < maxTries {
            attempt += 1
            currentAttempt = attempt
            guard let p = makePlan(coreJS) else { break }
            plan = p; maxTries = p.tries
            status = "Asking Google for \(p.advertiser) \(p.format == 2 ? "image" : "video")… (\(attempt)/\(maxTries))"
            guard let urls = await search(p), !urls.isEmpty else {
                prune(p)
                // Empty/failed search is often Google rate-limiting; brief
                // backoff instead of burning the remaining tries instantly.
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                continue
            }
            for pick in urls.shuffled() {
                if pick.contains("content.js") {
                    guard let bundle = await get(pick) else { continue }
                    // Try every mp4 in the bundle, not just the first: the
                    // first match is often a tiny tracking/preview file.
                    var bestVideo: Data?
                    let mp4s = allMatches(in: bundle, pattern: p.bundlePattern)
                    for mp4 in mp4s.prefix(6) {
                        if let data = await getData(mp4), data.count > 10000,
                           data.count > (bestVideo?.count ?? 0) { bestVideo = data }
                    }
                    if let data = bestVideo {
                        mediaData = data; mediaName = "ad.mp4"
                        learn(p)
                        status = "\(p.advertiser) video ready (\(data.count / 1024) KB) · pool \(learned.count)"
                        return
                    }
                    // YouTube-embed creative: fetch a real mp4 via the
                    // Oracle yt-dlp endpoint (token entered in Contacts).
                    let ytID = p.youtubePattern.flatMap { firstCapture(in: bundle, pattern: $0) }
                    if let ytID, let endpoint = p.ytEndpoint, !ytToken.isEmpty {
                        status = "Fetching YouTube ad via Oracle…"
                        if let data = await getData(endpoint + ytID,
                                                    headers: ["X-YTad-Token": ytToken]),
                           data.count > 10000 {
                            mediaData = data; mediaName = "ad.mp4"
                            learn(p)
                            status = "\(p.advertiser) video ready (\(data.count / 1024) KB) · pool \(learned.count)"
                            return
                        }
                    }
                    // An image inside a bundle that also has a video is a
                    // poster frame, never the ad. Only pure-image bundles
                    // may fall back to their designed image.
                    if p.filters?.videoOnly ?? false { continue }
                    if !mp4s.isEmpty || ytID != nil { continue }
                    // Responsive display bundle: pull the designed image out of it.
                    let imgPat = "(?:https://tpc\\.googlesyndication\\.com/(?:archive/)?simgad/[0-9]+|https://[^\"'<> ]+\\.(?:jpg|jpeg|png|gif)(?:\\?[^\"'<> ]*)?)"
                    var best: Data?
                    for img in allMatches(in: bundle, pattern: imgPat).prefix(6) {
                        if let data = await getData(img), isDesignedImage(data, p.filters),
                           data.count > (best?.count ?? 0) { best = data }
                    }
                    if let best {
                        mediaData = best; mediaName = "ad." + imageExt(best)
                        learn(p)
                        status = "\(p.advertiser) image ready (\(best.count / 1024) KB) · pool \(learned.count)"
                        return
                    }
                    continue
                }
                if (p.format == 3 && (p.filters?.rejectStills ?? true)) || (p.filters?.videoOnly ?? false) { continue }
                guard let data = await getData(pick), isDesignedImage(data, p.filters) else { continue }
                mediaData = data; mediaName = "ad." + imageExt(data)
                learn(p)
                status = "\(p.advertiser) image ready (\(data.count / 1024) KB) · pool \(learned.count)"
                return
            }
        }
        status = "No ad found — tap again"
    }

    func previewURL(_ d: Data) -> URL? {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("randomad-preview.mp4")
        try? d.write(to: url)
        return url
    }
    func isDesignedImage(_ d: Data, _ f: Filters?) -> Bool {
        guard let img = UIImage(data: d), let cg = img.cgImage else { return false }
        // Logo assets are PNGs with an alpha channel; designed creatives
        // are opaque. Reject alpha so a bare logo never wins the pick.
        if f?.rejectAlpha ?? true {
            switch cg.alphaInfo {
            case .none, .noneSkipFirst, .noneSkipLast: break
            default: return false
            }
        }
        // Reject mostly-white renders (text ads, broken-CSS page shots):
        // sample a grid, designed creatives are rarely >80% near-white.
        let w = cg.width, h = cg.height
        guard w > 0, h > 0,
              let ctx = CGContext(data: nil, width: 32, height: 32,
                                  bitsPerComponent: 8, bytesPerRow: 128,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return true }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: 32, height: 32))
        guard let buf = ctx.data else { return true }
        let px = buf.bindMemory(to: UInt8.self, capacity: 32 * 32 * 4)
        var white = 0
        var buckets: [Int: Int] = [:]
        for i in 0..<(32 * 32) {
            let r = px[i * 4], g = px[i * 4 + 1], b = px[i * 4 + 2]
            if r > 242, g > 242, b > 242 { white += 1 }
            let key = (Int(r) >> 4) << 8 | (Int(g) >> 4) << 4 | (Int(b) >> 4)
            buckets[key, default: 0] += 1
        }
        if Double(white) / Double(32 * 32) >= (f?.whiteMax ?? 0.80) { return false }
        // Flat logo tiles (one dominant color) are not designed creatives.
        let top = buckets.values.max() ?? 0
        return Double(top) / Double(32 * 32) < (f?.flatMax ?? 0.65)
    }
    func imageExt(_ d: Data) -> String {
        if d.starts(with: [0x89, 0x50]) { return "png" }
        if d.starts(with: [0x47, 0x49]) { return "gif" }
        return "jpg"
    }
    func search(_ p: Plan) async -> [String]? {
        var req = URLRequest(url: URL(string: p.endpoint)!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.httpBody = ("f.req=" + p.payload.addingPercentEncoding(
            withAllowedCharacters: .alphanumerics)!)
            .data(using: .utf8)
        guard let (data, _) = try? await URLSession.shared.data(for: req) else { return nil }
        // Structured parse: only previews from creatives whose format field
        // matches the plan (2=image, 3=video). Regex over the whole response
        // let text-ad renders (format 1) slip in as screenshot-looking PNGs.
        if let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let items = root["1"] as? [[String: Any]] {
            var urls: [String] = []
            var scripts: [String] = []
            for item in items {
                guard (item["4"] as? Int) == p.format,
                      let preview = item["3"] as? [String: Any] else { continue }
                if let imgBox = preview["3"] as? [String: Any],
                   let html = imgBox["2"] as? String {
                    urls += allMatches(in: html,
                        pattern: "https://tpc\\.googlesyndication\\.com/(?:archive/)?simgad/[0-9]+")
                }
                if let scriptBox = preview["1"] as? [String: Any],
                   let script = scriptBox["4"] as? String {
                    scripts.append(script.replacingOccurrences(of: "\\u0026", with: "&"))
                }
            }
            // Composites (rendered previews) are fine to keep.
            if !scripts.isEmpty || !urls.isEmpty { return (scripts + urls).shuffled() }
        }
        guard var text = String(data: data, encoding: .utf8) else { return nil }
        text = text.replacingOccurrences(of: "\\/", with: "/")
                   .replacingOccurrences(of: "\\u003c", with: "<")
                   .replacingOccurrences(of: "\\u003d", with: "=")
                   .replacingOccurrences(of: "\\\"", with: "\"")
        return allMatches(in: text, pattern: p.imagePattern) + allMatches(in: text, pattern: p.videoPattern)
    }

    func get(_ url: String) async -> String? {
        guard let data = await getData(url) else { return nil }
        return String(data: data, encoding: .utf8)?
            .replacingOccurrences(of: "\\/", with: "/")
    }
    func getData(_ url: String, headers: [String: String] = [:]) async -> Data? {
        guard let u = URL(string: url) else { return nil }
        var req = URLRequest(url: u)
        req.timeoutInterval = 150
        req.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        req.setValue("application/vnd.github.raw+json", forHTTPHeaderField: "Accept")
        for (k, v) in headers { req.setValue(v, forHTTPHeaderField: k) }
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              (resp as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return data
    }
    func allMatches(in text: String, pattern: String) -> [String] {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return [] }
        return re.matches(in: text, range: NSRange(text.startIndex..., in: text))
            .compactMap { Range($0.range, in: text).map { String(text[$0]) } }
    }
    func firstMatch(in text: String, pattern: String) -> String? {
        allMatches(in: text, pattern: pattern).first
    }
    func firstCapture(in text: String, pattern: String) -> String? {
        guard let re = try? NSRegularExpression(pattern: pattern),
              let m = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              m.numberOfRanges > 1,
              let r = Range(m.range(at: 1), in: text) else { return nil }
        return String(text[r])
    }
}

struct ContactsView: View {
    @Binding var contacts: [Contact]
    @Binding var selectedID: UUID?
    @Binding var ytToken: String
    var onChange: () -> Void
    @State private var name = ""
    @State private var destination = ""
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(contacts) { c in
                    Button {
                        selectedID = c.id; dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(c.name).foregroundStyle(.primary)
                                Text(c.destination).font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if c.id == selectedID { Image(systemName: "checkmark") }
                        }
                    }
                }
                .onDelete { idx in
                    contacts.remove(atOffsets: idx); onChange()
                }
                Section("YouTube endpoint token") {
                    SecureField("Token", text: $ytToken)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .onChange(of: ytToken) { _, v in
                            UserDefaults.standard.set(v, forKey: "ytadToken")
                        }
                }
                Section("Add contact") {
                    TextField("Name (Connor, Mom, …)", text: $name)
                    TextField("Phone or email", text: $destination)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Button("Add") {
                        let c = Contact(name: name.trimmingCharacters(in: .whitespaces),
                                        destination: destination.trimmingCharacters(in: .whitespaces))
                        guard !c.name.isEmpty, !c.destination.isEmpty else { return }
                        contacts.append(c); selectedID = c.id
                        name = ""; destination = ""; onChange()
                    }
                }
            }
            .navigationTitle("Contacts")
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}

struct MailComposer: UIViewControllerRepresentable {
    let data: Data; let filename: String; let body: String; let subject: String; let recipient: String
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        let mime = filename.hasSuffix(".mp4") ? "video/mp4"
            : filename.hasSuffix(".png") ? "image/png"
            : filename.hasSuffix(".gif") ? "image/gif" : "image/jpeg"
        vc.addAttachmentData(data, mimeType: mime, fileName: filename)
        return vc
    }
    func updateUIViewController(_ vc: MFMailComposeViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }
    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        func mailComposeController(_ vc: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult, error: Error?) {
            vc.dismiss(animated: true)
        }
    }
}

struct MessageComposer: UIViewControllerRepresentable {
    let data: Data; let filename: String; let body: String
    var recipients: [String] = []
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.messageComposeDelegate = context.coordinator
        vc.recipients = recipients
        vc.body = body
        let type = filename.hasSuffix(".mp4") ? "public.mpeg-4"
            : filename.hasSuffix(".png") ? "public.png"
            : filename.hasSuffix(".gif") ? "com.compuserve.gif" : "public.jpeg"
        vc.addAttachmentData(data, typeIdentifier: type, filename: filename)
        return vc
    }
    func updateUIViewController(_ vc: MFMessageComposeViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }
    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        func messageComposeViewController(_ vc: MFMessageComposeViewController,
            didFinishWith result: MessageComposeResult) { vc.dismiss(animated: true) }
    }
}
