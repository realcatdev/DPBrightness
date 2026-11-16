#!/usr/bin/swift

import Foundation
import CoreGraphics
let targetBrightness: Int = {
    if let value = ProcessInfo.processInfo.environment["TARGET_BRIGHTNESS"],
       let parsed = Int(value) {
        return parsed
    }
    return 100
}()

let restoreBrightness: Int = {
    if let value = ProcessInfo.processInfo.environment["TARGET_RESTORE_BRIGHTNESS"],
       let parsed = Int(value) {
        return parsed
    }
    return 50
}()

let stateURL: URL = {
    let base = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/DPBrightness", isDirectory: true)
    try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
    return base.appendingPathComponent("brightness-state", isDirectory: false)
}()

let logURL: URL = {
    let base = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Logs/DPBrightness", isDirectory: true)
    try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
    return base.appendingPathComponent("watch.log", isDirectory: false)
}()

func log(_ message: String) {
    let line = "[\(ISO8601DateFormatter().string(from: Date()))] \(message)\n"
    if let data = line.data(using: .utf8) {
        if FileManager.default.fileExists(atPath: logURL.path),
           let handle = try? FileHandle(forWritingTo: logURL) {
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
            try? handle.close()
        } else {
            try? data.write(to: logURL)
        }
    }
}

func externalDisplaysConnected() -> Bool {
    var displays = [CGDirectDisplayID](repeating: 0, count: 32)
    var displayCount: UInt32 = 0
    CGGetOnlineDisplayList(UInt32(displays.count), &displays, &displayCount)

    for display in displays.prefix(Int(displayCount)) {
        if CGDisplayIsBuiltin(display) == 0 {
            return true
        }
    }
    return false
}

func builtInDisplayID() -> CGDirectDisplayID? {
    var displays = [CGDirectDisplayID](repeating: 0, count: 32)
    var displayCount: UInt32 = 0
    CGGetOnlineDisplayList(UInt32(displays.count), &displays, &displayCount)

    for display in displays.prefix(Int(displayCount)) {
        if CGDisplayIsBuiltin(display) != 0 {
            return display
        }
    }
    return nil
}

func displaySummary() -> String {
    var displays = [CGDirectDisplayID](repeating: 0, count: 32)
    var displayCount: UInt32 = 0
    CGGetOnlineDisplayList(UInt32(displays.count), &displays, &displayCount)

    let parts = displays.prefix(Int(displayCount)).map { display -> String in
        let kind = CGDisplayIsBuiltin(display) != 0 ? "builtin" : "external"
        return "\(display):\(kind)"
    }
    return parts.joined(separator: ",")
}

func saveBrightness(_ value: Int) {
    try? "\(value)".write(to: stateURL, atomically: true, encoding: .utf8)
}

func loadBrightness() -> Int? {
    guard let text = try? String(contentsOf: stateURL, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines) else {
        return nil
    }
    return Int(text)
}

func clearSavedBrightness() {
    try? FileManager.default.removeItem(at: stateURL)
}

func handleDisplayChange() {
    log("handle change: displays=\(displaySummary()) external=\(externalDisplaysConnected())")
    if externalDisplaysConnected() {
        if !FileManager.default.fileExists(atPath: stateURL.path) {
            saveBrightness(restoreBrightness)
        }
        runShellAction(String(targetBrightness))
    } else if let saved = loadBrightness() {
        log("restoring brightness \(saved)")
        runShellAction(String(saved))
        clearSavedBrightness()
    }
}

func runShellAction(_ target: String) {
    let script = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/DPBrightness/brightnessctl.sh")
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/bash")
    process.arguments = [script.path, target]
    process.environment = ProcessInfo.processInfo.environment
    do {
        try process.run()
        process.waitUntilExit()
        log("ran shell action \(target) exit=\(process.terminationStatus)")
    } catch {
        log("failed shell action \(target): \(error)")
    }
}

let callback: CGDisplayReconfigurationCallBack = { _, flags, _ in
    let connectedOrDisconnected = flags.contains(.addFlag) || flags.contains(.removeFlag)
    if connectedOrDisconnected {
        handleDisplayChange()
    }
}

CGDisplayRegisterReconfigurationCallback(callback, nil)
log("started")
handleDisplayChange()
RunLoop.main.run()
