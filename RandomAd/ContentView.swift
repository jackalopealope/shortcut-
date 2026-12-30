import SwiftUI
import MessageUI

let advertisers = ["walmart.com","target.com","nike.com","bestbuy.com","homedepot.com",
 "lowes.com","costco.com","mcdonalds.com","adidas.com","samsung.com","apple.com",
 "lego.com","amazon.com","ikea.com","starbucks.com","dominos.com","ford.com",
 "toyota.com","disney.com","netflix.com","spotify.com","airbnb.com","booking.com","expedia.com"]

struct ContentView: View {
    @State private var status = "Tap for a random ad"
    @State private var mediaData: Data?
    @State private var mediaName = "ad.jpg"
    @State private var showComposer = false
    @State private var busy = false

    var body: some View {
        VStack(spacing: 24) {
            Text(status).multilineTextAlignment(.center).padding()
            Button(busy ? "Fetching…" : "Random Ad") { Task { await fetchAd() } }
                .font(.title2).disabled(busy)
            Button("Send to Connor") { showComposer = true }
                .disabled(mediaData == nil)
        }
        .sheet(isPresented: $showComposer) {
            if let mediaData { MessageComposer(data: mediaData, filename: mediaName) }
        }
    }

    func fetchAd() async {
        busy = true; defer { busy = false }
        for _ in 0..<6 {
            let adv = advertisers.randomElement()!
            let format = [1, 3].randomElement()!   // 1 image, 3 video
            status = "Asking Google for \(adv) \(format == 1 ? "image" : "video")…"
            guard let urls = await search(advertiser: adv, format: format), !urls.isEmpty else { continue }
            let pick = urls.randomElement()!
            if pick.contains("content.js") {
                // video creative: fetch bundle, extract mp4
                guard let bundle = await get(pick),
                      let mp4 = firstMatch(in: bundle, pattern: #"https://[^"'\s\\]+\.mp4[^"'\s\\]*"#),
                      let data = await getData(mp4) else { continue }
                mediaData = data; mediaName = "ad.mp4"
                status = "\(adv) video ready (\(data.count / 1024) KB)"
                return
            }
            guard let data = await getData(pick) else { continue }
            mediaData = data; mediaName = "ad.jpg"
            status = "\(adv) image ready (\(data.count / 1024) KB)"
            return
        }
        status = "No ad found after 6 tries — tap again"
    }

    func search(advertiser: String, format: Int) async -> [String]? {
        var req = URLRequest(url: URL(string:
          "https://adstransparency.google.com/anji/_/rpc/SearchService/SearchCreatives?authuser=")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let payload = "{\"2\":40,\"3\":{\"4\":\(format),\"8\":[2840],\"12\":{\"1\":\"\(advertiser)\",\"2\":true}},\"7\":{\"1\":1,\"2\":0,\"3\":2840}}"
        req.httpBody = ("f.req=" + payload.addingPercentEncoding(
            withAllowedCharacters: .alphanumerics)!)
            .data(using: .utf8)
        guard let (data, _) = try? await URLSession.shared.data(for: req),
              var text = String(data: data, encoding: .utf8) else { return nil }
        text = text.replacingOccurrences(of: "\\/", with: "/")
                   .replacingOccurrences(of: "\\u003c", with: "<")
                   .replacingOccurrences(of: "\\u003d", with: "=")
                   .replacingOccurrences(of: "\\\"", with: "\"")
        let pattern = format == 1
          ? #"https://tpc\.googlesyndication\.com/(?:archive/)?simgad/[0-9]+"#
          : #"https://displayads-formats\.googleusercontent\.com/ads/preview/content\.js[^"'\s<]*"#
        return allMatches(in: text, pattern: pattern)
    }

    func get(_ url: String) async -> String? {
        guard let data = await getData(url) else { return nil }
        return String(data: data, encoding: .utf8)?
            .replacingOccurrences(of: "\\/", with: "/")
    }
    func getData(_ url: String) async -> Data? {
        guard let u = URL(string: url),
              let (data, resp) = try? await URLSession.shared.data(from: u),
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
}

struct MessageComposer: UIViewControllerRepresentable {
    let data: Data; let filename: String
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.messageComposeDelegate = context.coordinator
        vc.body = "random ad"
        vc.addAttachmentData(data, typeIdentifier: filename.hasSuffix(".mp4")
            ? "public.mpeg-4" : "public.jpeg", filename: filename)
        return vc
    }
    func updateUIViewController(_ vc: MFMessageComposeViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }
    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        func messageComposeViewController(_ vc: MFMessageComposeViewController,
            didFinishWith result: MessageComposeResult) { vc.dismiss(animated: true) }
    }
}
