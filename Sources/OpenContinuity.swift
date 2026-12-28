import Foundation
import SwiftUI

struct Phone: Identifiable {
    let id: String
    let status: String
    let model: String

    init?(_ row: Substring) {
        let parts = row.split(separator: "\t").map(String.init)
        guard parts.count == 3 else { return nil }
        (id, status, model) = (parts[0], parts[1], parts[2])
    }

    var guidance: String {
        switch status {
        case "device": return "Ready"
        case "unauthorized": return "Unlock and approve USB debugging"
        case "offline": return "Reconnect the cable and refresh"
        default: return status
        }
    }
}

// Development launcher. Run from the checkout root so both tools share PATH.
func invoke(_ arguments: [String]) async -> (Bool, String) {
    await Task.detached {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("bin/opencontinuity")
        process.arguments = arguments
        let output = Pipe()
        process.standardOutput = output
        let errors = Pipe()
        process.standardError = errors
        // Drain diagnostics concurrently. adb may start its daemon on first use.
        let diagnostics = Task.detached {
            errors.fileHandleForReading.readDataToEndOfFile()
        }
        do {
            try process.run()
        } catch {
            errors.fileHandleForWriting.closeFile()
            return (false, error.localizedDescription)
        }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        let detail = await diagnostics.value
        let ok = process.terminationStatus == 0
        return (ok, String(decoding: ok ? data : detail, as: UTF8.self))
    }.value
}

struct DeviceView: View {
    @State private var phones: [Phone] = []
    @State private var busy = false
    @State private var message = ""

    @MainActor func refresh() async {
        busy = true
        phones = []
        message = "Checking connected devices…"
        let (ok, text) = await invoke(["list"])
        if ok { phones = text.split(separator: "\n").compactMap(Phone.init) }
        message = ok ? "Choose an authorized device to mirror." : text
        busy = false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("OpenContinuity", systemImage: "iphone.and.arrow.forward").font(.title)
                Spacer()
                Button("Refresh") { Task { await refresh() } }
            }
            Text(message).foregroundStyle(.secondary).lineLimit(4)
            List(phones) { phone in
                HStack {
                    VStack(alignment: .leading) {
                        Text(phone.model).bold()
                        Text(phone.id).font(.caption.monospaced())
                        Text(phone.guidance).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Mirror") {
                        busy = true
                        message = "Close the mirror window to end the session."
                        Task {
                            let (ok, detail) = await invoke(["mirror", phone.id])
                            await refresh()
                            if !ok { message = "Mirror stopped. " + String(detail.suffix(320)) }
                        }
                    }.disabled(phone.status != "device")
                }.padding(.vertical, 6)
            }
        }
        .disabled(busy)
        .padding(24)
        .frame(minWidth: 560, minHeight: 360)
        .task { await refresh() }
    }
}

@main struct OpenContinuityApp: App {
    var body: some Scene {
        Window("OpenContinuity", id: "devices") { DeviceView() }
    }
}
