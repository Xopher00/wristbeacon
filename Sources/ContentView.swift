import SwiftUI

struct ContentView: View {
    @State private var status = "idle"

    private var endpoint: URL {
        let configured = Bundle.main.object(forInfoDictionaryKey: "BeaconEndpoint") as? String
        return URL(string: configured ?? "https://example.com/")!
    }

    var body: some View {
        VStack(spacing: 6) {
            Text("WristBeacon").font(.headline)
            Text(status)
                .font(.caption2)
                .multilineTextAlignment(.center)
            Button("Ping") { Task { await ping() } }
        }
        .padding()
        .task { await ping() }
    }

    private func ping() async {
        status = "connecting…"
        do {
            let (data, response) = try await URLSession.shared.data(from: endpoint)
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            status = "HTTP \(code)\n\(data.count) bytes"
        } catch {
            status = "error:\n\(error.localizedDescription)"
        }
    }
}
