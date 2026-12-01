import Cocoa
import Foundation

let homeDir = NSHomeDirectory()
let saveDir = homeDir + "/Documents/MW3 Save"
let envPath = saveDir + "/.env"
let resDir = Bundle.main.resourcePath ?? (homeDir + "/Desktop/Modern Warfare 3.app/Contents/Resources")
let gameDir = resDir + "/mw2/game"

func loadEnv() -> [String: String] {
    var dict: [String: String] = [:]
    guard let text = try? String(contentsOfFile: envPath, encoding: .utf8) else { return dict }
    for line in text.components(separatedBy: .newlines) {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
        let parts = trimmed.split(separator: "=", maxSplits: 1)
        if parts.count == 2 {
            dict[String(parts.first!)] = String(parts.last!)
        }
    }
    return dict
}

func crc32(_ data: Data) -> UInt32 {
    var crc: UInt32 = 0xFFFFFFFF
    for byte in data {
        var c = (crc ^ UInt32(byte)) & 0xFF
        for _ in 0..<8 {
            c = (c & 1) != 0 ? (0xEDB88320 ^ (c >> 1)) : (c >> 1)
        }
        crc = c ^ (crc >> 8)
    }
    return crc ^ 0xFFFFFFFF
}

func findMpDataFiles() -> [URL] {
    let fm = FileManager.default
    guard let enumerator = fm.enumerator(at: URL(fileURLWithPath: saveDir), includingPropertiesForKeys: nil) else { return [] }
    var found: [URL] = []
    for case let url as URL in enumerator {
        let path = url.path
        if path.contains(".bak") || path.contains(".backup") { continue }
        var isDir: ObjCBool = false
        if fm.fileExists(atPath: path, isDirectory: &isDir), !isDir.boolValue {
            let name = url.lastPathComponent
            if name == "mpdata" || name.hasPrefix("mpdata_") {
                found.append(url)
            }
        }
    }
    return found
}

// XP at which each level (1 to 70) starts, from the game's own rank table; the top level ends at 2,516,000.
let rankStartXP: [UInt32] = [
    0, 500, 1700, 3600, 6200, 9500, 13500, 18200, 23600, 29700,
    36500, 44300, 53100, 62900, 73700, 85500, 98300, 112100, 126900, 142700,
    159500, 177300, 196100, 215900, 236700, 258500, 281300, 305100, 329900, 355700,
    382700, 410900, 440300, 470900, 502700, 535700, 569900, 605300, 641900, 679700,
    718700, 758900, 800300, 842900, 886700, 931700, 977900, 1025300, 1073900, 1123700,
    1175000, 1227800, 1282100, 1337900, 1395200, 1454000, 1514300, 1576100, 1639400, 1704200,
    1770500, 1838300, 1907600, 1978400, 2050700, 2124500, 2199800, 2276600, 2354900, 2434700
]

enum CheatOp { case maxRank, setLevel(Int), prestigeUp, unlockAllStats }

func applyMpDataCheat(_ op: CheatOp) -> String {
    let files = findMpDataFiles()
    if files.isEmpty {
        return "No mpdata save file found yet! Open Split Screen or System Link once to create your save, then click again."
    }
    let challenges: [Int] = [117, 8, 1000, 118, 8, 500, 119, 1, 20, 120, 1, 60, 121, 1, 15, 122, 1, 20, 123, 1, 40, 124, 1, 10, 109, 8, 1000, 110, 8, 500, 111, 1, 20, 112, 1, 60, 113, 1, 15, 114, 1, 20, 115, 1, 40, 116, 1, 10, 93, 8, 1000, 94, 8, 500, 95, 1, 20, 96, 1, 60, 97, 1, 15, 98, 1, 20, 99, 1, 40, 100, 1, 10, 156, 8, 1000, 157, 8, 500, 158, 1, 20, 159, 1, 60, 160, 1, 15, 161, 1, 20, 162, 1, 40, 163, 1, 10, 132, 8, 1000, 133, 8, 500, 134, 1, 20, 135, 1, 60, 136, 1, 15, 137, 1, 20, 138, 1, 40, 139, 1, 10, 85, 8, 1000, 86, 8, 500, 87, 1, 20, 88, 1, 60, 89, 1, 15, 90, 1, 20, 91, 1, 40, 92, 1, 10, 140, 8, 1000, 141, 8, 500, 142, 1, 20, 143, 1, 60, 144, 1, 15, 145, 1, 20, 146, 1, 40, 147, 1, 10, 148, 8, 1000, 149, 8, 500, 150, 1, 20, 151, 1, 60, 152, 1, 15, 153, 1, 20, 154, 1, 40, 155, 1, 10, 101, 8, 1000, 102, 8, 500, 103, 1, 20, 104, 1, 60, 105, 1, 15, 106, 1, 20, 107, 1, 40, 108, 1, 10, 210, 8, 1000, 211, 8, 500, 212, 1, 30, 213, 1, 60, 214, 1, 20, 215, 1, 40, 216, 1, 9, 196, 8, 1000, 197, 8, 500, 198, 1, 30, 199, 1, 60, 200, 1, 20, 201, 1, 40, 202, 1, 9, 182, 8, 1000, 183, 8, 500, 184, 1, 30, 185, 1, 60, 186, 1, 20, 187, 1, 40, 188, 1, 9, 189, 8, 1000, 190, 8, 500, 191, 1, 30, 192, 1, 60, 193, 1, 20, 194, 1, 40, 195, 1, 9, 203, 8, 1000, 204, 8, 500, 205, 1, 30, 206, 1, 60, 207, 1, 20, 208, 1, 40, 209, 1, 9, 125, 8, 1000, 126, 8, 500, 128, 1, 15, 127, 1, 60, 129, 1, 20, 130, 1, 40, 131, 1, 9, 231, 8, 1000, 232, 8, 500, 233, 1, 15, 234, 1, 60, 235, 1, 20, 236, 1, 40, 237, 1, 9, 224, 8, 1000, 225, 8, 500, 226, 1, 15, 227, 1, 60, 228, 1, 20, 229, 1, 40, 230, 1, 9, 217, 8, 1000, 218, 8, 500, 219, 1, 15, 220, 1, 60, 221, 1, 20, 222, 1, 40, 223, 1, 9, 245, 8, 1000, 244, 8, 500, 246, 1, 15, 247, 1, 60, 248, 1, 20, 249, 1, 40, 250, 1, 9, 164, 8, 1000, 165, 8, 500, 166, 1, 15, 167, 1, 20, 168, 1, 40, 169, 1, 6, 170, 8, 1000, 171, 8, 500, 172, 1, 15, 173, 1, 20, 174, 1, 40, 175, 1, 6, 176, 8, 1000, 177, 8, 500, 178, 1, 15, 179, 1, 20, 180, 1, 40, 181, 1, 6, 238, 8, 1000, 239, 8, 500, 240, 1, 15, 241, 1, 20, 242, 1, 40, 243, 1, 6, 255, 8, 1000, 256, 8, 500, 251, 8, 1000, 252, 8, 500, 257, 8, 1000, 258, 8, 500, 253, 8, 1000, 254, 8, 500, 259, 8, 1000, 260, 8, 500, 265, 8, 1000, 266, 8, 500, 261, 8, 1000, 262, 8, 500, 263, 8, 1000, 264, 8, 500, 269, 5, 2500, 270, 8, 500, 267, 5, 2500, 268, 8, 500, 273, 8, 1000, 274, 8, 500, 271, 8, 1000, 272, 8, 500, 277, 6, 2500, 278, 8, 500, 275, 6, 2500, 276, 8, 500, 279, 8, 1200, 280, 8, 1200, 281, 8, 1200, 282, 8, 1200, 283, 8, 250, 0, 9, 9, 479, 1, 1, 9, 3, 2500, 10, 3, 1000, 7, 3, 2500, 8, 3, 1000, 3, 3, 2500, 4, 3, 1000, 19, 3, 2500, 20, 3, 1000, 13, 3, 2500, 14, 3, 1000, 1, 3, 2500, 2, 3, 1000, 15, 3, 2500, 16, 3, 1000, 17, 3, 2500, 18, 3, 1000, 5, 3, 2500, 6, 3, 1000, 35, 3, 2500, 36, 3, 1000, 31, 3, 2500, 32, 3, 1000, 27, 3, 2500, 28, 3, 1000, 29, 3, 2500, 30, 3, 1000, 33, 3, 2500, 34, 3, 1000, 11, 3, 2500, 12, 3, 1000, 41, 3, 2500, 42, 3, 1000, 39, 3, 2500, 40, 3, 1000, 37, 3, 2500, 38, 3, 1000, 73, 3, 2500, 74, 3, 1000, 21, 3, 2500, 22, 3, 1000, 23, 3, 2500, 24, 3, 1000, 25, 3, 2500, 26, 3, 1000, 71, 3, 2500, 72, 3, 1000, 47, 3, 2500, 48, 3, 1000, 43, 3, 2500, 44, 3, 1000, 49, 3, 2500, 50, 3, 1000, 45, 3, 2500, 46, 3, 1000, 51, 3, 2500, 52, 3, 1000, 57, 3, 2500, 58, 3, 1000, 53, 3, 2500, 54, 3, 1000, 55, 3, 2500, 56, 3, 1000, 61, 3, 2500, 62, 3, 1000, 59, 3, 2500, 60, 3, 1000, 65, 3, 2500, 66, 3, 1000, 63, 3, 2500, 64, 3, 1000, 69, 3, 2500, 70, 3, 1000, 67, 3, 2500, 68, 3, 1000, 75, 3, 2500, 76, 3, 1000, 77, 3, 2500, 78, 3, 1000, 79, 3, 2500, 80, 3, 1000, 81, 3, 2500, 82, 3, 1000, 83, 4, 5000, 84, 3, 1000, 284, 6, 549120, 288, 6, 750, 295, 6, 500, 289, 6, 900, 292, 6, 750, 290, 6, 1000, 298, 6, 1320000, 291, 6, 250, 293, 6, 250, 299, 6, 500, 296, 6, 100, 285, 6, 500, 287, 6, 250, 286, 6, 250, 297, 6, 750, 294, 6, 100, 300, 3, 50, 301, 3, 50, 302, 3, 50, 303, 3, 50, 304, 3, 50, 305, 3, 50, 306, 3, 50, 307, 3, 50, 308, 3, 25, 309, 3, 25, 310, 3, 25, 311, 3, 25, 312, 3, 25, 313, 3, 10, 314, 3, 10, 315, 3, 1000, 316, 3, 1000, 317, 3, 1000, 318, 3, 1000, 319, 3, 50, 320, 3, 30, 321, 3, 50, 322, 3, 30, 323, 3, 50, 324, 3, 30, 325, 3, 30, 326, 1, 1, 327, 1, 25, 328, 1, 25, 329, 1, 1, 330, 1, 1, 331, 4, 1000, 332, 4, 1000, 333, 4, 1000, 334, 4, 1000, 335, 4, 1000, 336, 4, 1000, 337, 4, 1000, 338, 4, 1000, 339, 4, 1000, 340, 1, 1, 341, 1, 1, 342, 1, 1, 343, 1, 1, 344, 1, 1, 345, 1, 1, 346, 1, 1, 347, 1, 1, 348, 1, 1, 349, 1, 1, 350, 3, 20, 351, 1, 1, 352, 1, 1, 353, 1, 1, 354, 1, 1, 355, 3, 200, 356, 2, 10, 357, 2, 10, 358, 1, 1, 359, 1, 1, 360, 1, 1, 361, 1, 1, 362, 1, 1, 363, 1, 1, 364, 1, 1, 365, 1, 1, 366, 1, 1, 367, 1, 1, 368, 1, 1, 369, 1, 1, 370, 1, 1, 371, 1, 1, 372, 1, 1, 373, 1, 1, 374, 1, 1, 375, 1, 1, 376, 1, 1, 377, 3, 30, 378, 3, 30, 379, 3, 30, 380, 3, 15, 381, 3, 15, 382, 3, 15, 383, 1, 1, 384, 1, 1, 385, 3, 50000, 386, 3, 50000, 387, 3, 100, 388, 1, 1, 389, 1, 1, 390, 1, 1, 391, 1, 1, 392, 3, 50, 393, 3, 50, 394, 3, 50, 395, 3, 50, 396, 3, 50, 397, 3, 50, 398, 3, 50, 399, 1, 1, 400, 1, 1, 401, 1, 1, 402, 1, 1, 403, 1, 1, 404, 1, 1, 405, 1, 1, 406, 1, 1, 407, 2, 25, 408, 2, 25, 409, 1, 1, 410, 1, 1, 411, 1, 1, 412, 2, 25, 413, 2, 25, 414, 1, 1, 415, 2, 25, 416, 1, 1, 417, 1, 1, 418, 1, 1, 419, 1, 1, 420, 1, 1, 421, 1, 1, 422, 3, 20, 423, 1, 1, 424, 1, 1, 425, 3, 20, 426, 3, 20, 427, 1, 1, 428, 1, 1, 429, 1, 1, 430, 1, 1, 431, 1, 1, 432, 1, 1, 433, 1, 1, 434, 1, 1, 435, 1, 1, 436, 1, 1, 437, 1, 1, 438, 1, 1, 439, 1, 1, 440, 1, 1, 441, 1, 1, 442, 1, 1, 443, 1, 1, 444, 1, 1, 445, 1, 1, 446, 1, 1, 447, 1, 1, 448, 1, 1, 449, 1, 1, 450, 1, 1, 451, 1, 1, 452, 1, 1, 453, 1, 1, 454, 1, 1, 455, 1, 1, 456, 1, 1, 457, 1, 1, 458, 3, 200, 459, 1, 1, 478, 1, 1, 460, 3, 10, 461, 3, 30, 462, 3, 30, 463, 1, 1, 464, 3, 15, 465, 3, 50, 466, 1, 1, 467, 1, 1, 468, 2, 10, 469, 2, 10, 470, 2, 10, 471, 1, 1, 472, 2, 10, 473, 4, 250, 474, 4, 100, 475, 4, 1000, 476, 4, 300, 477, 4, 300]
    var count = 0
    var skipped = 0, wrongVersion = 0, opUnsupported = 0
    for url in files {
        guard var data = try? Data(contentsOf: url) else { continue }
        let lead: Int
        let payloadLen: Int
        if data.count == 8192 { lead = 0; payloadLen = 8188 }
        else if data.count == 8197 { lead = 4; payloadLen = 8188 }
        else if data.count == 12288 { lead = 0; payloadLen = 12284 }
        else if data.count == 12293 { lead = 4; payloadLen = 12284 }
        else { skipped += 1; continue }
        let base = lead + 4
        func u32be(_ at: Int) -> UInt32 {
            return (UInt32(data[at]) << 24) | (UInt32(data[at+1]) << 16) | (UInt32(data[at+2]) << 8) | UInt32(data[at+3])
        }
        func u32le(_ at: Int) -> UInt32 {
            return UInt32(data[at]) | (UInt32(data[at+1]) << 8) | (UInt32(data[at+2]) << 16) | (UInt32(data[at+3]) << 24)
        }
        func put32be(_ at: Int, _ v: UInt32) {
            data[at]   = UInt8((v >> 24) & 0xFF)
            data[at+1] = UInt8((v >> 16) & 0xFF)
            data[at+2] = UInt8((v >> 8) & 0xFF)
            data[at+3] = UInt8(v & 0xFF)
        }
        func put32le(_ at: Int, _ v: UInt32) {
            data[at]   = UInt8(v & 0xFF)
            data[at+1] = UInt8((v >> 8) & 0xFF)
            data[at+2] = UInt8((v >> 16) & 0xFF)
            data[at+3] = UInt8((v >> 24) & 0xFF)
        }
        let validCrc = (crc32(data.subdata(in: base..<(base + payloadLen))) == u32be(lead))
        guard validCrc else { skipped += 1; continue }
        // This build's stats are version 26 (a 12,284-byte buffer). Only its experience is known: it is at 540.
        let isV26 = (payloadLen == 12284)
        if isV26 {
            guard u32le(base) == 26 && u32le(base + 4) == 0xD97A6F88 else { wrongVersion += 1; continue }
            switch op {
            case .prestigeUp, .unlockAllStats: opUnsupported += 1; continue
            default: break
            }
        }

        let backup = url.appendingPathExtension("backup")
        if !FileManager.default.fileExists(atPath: backup.path) {
            try? data.write(to: backup)
        }
        let xpOff = isV26 ? 540 : 2056
        let prOff = 2064
        func writeStat(_ off: Int, _ v: UInt32) { put32le(base + off, v) }
        switch op {
        case .maxRank:
            writeStat(xpOff, 2516000)
        case .setLevel(let level):
            writeStat(xpOff, rankStartXP[max(1, min(level, rankStartXP.count)) - 1])
        case .prestigeUp:
            let cur = UInt32(data[base + prOff]) | (UInt32(data[base + prOff + 1]) << 8)
            writeStat(prOff, (cur + 1) % 11)
        case .unlockAllStats:
            writeStat(xpOff, 2516000)
            var idx = 0
            while idx + 2 < challenges.count {
                let cIdx = challenges[idx]
                let tiers = challenges[idx + 1]
                let target = challenges[idx + 2]
                if base + 3643 + cIdx < data.count { data[base + 3643 + cIdx] = UInt8(tiers + 1) }
                if base + 4155 + 4 * cIdx + 3 < data.count { put32le(base + 4155 + 4 * cIdx, UInt32(target)) }
                idx += 3
            }
            for t in 0...570 {
                let at = base + 6631 + t / 8
                if at < data.count { data[at] |= UInt8(1 << (t % 8)) }
            }
            for ic in 0...302 {
                let at = base + 6503 + ic / 8
                if at < data.count { data[at] |= UInt8(1 << (ic % 8)) }
            }
            for ks in 0...25 {
                let at = base + 6759 + ks / 8
                if at < data.count { data[at] |= UInt8(1 << (ks % 8)) }
            }
        }
        let sum = crc32(data.subdata(in: base..<(base + payloadLen)))
        put32be(lead, sum)
        try? data.write(to: url)
        count += 1
    }
    if count == 0 {
        if opUnsupported > 0 {
            return "Your save's stats layout only supports the level buttons so far. For unlocks use the Unlock All checkbox above."
        }
        if wrongVersion > 0 {
            return "Found \(wrongVersion) stats file(s) of a version this launcher does not know, so nothing was changed."
        }
        return "No readable stats file found (\(skipped) skipped: unknown size or bad checksum). Start the game once to create your save, then try again."
    }
    return "Done: patched \(count) stats file(s) (a .backup of each was kept). Close the game first, then click Save & Play to see the new level."
}

var env = loadEnv()

let app = NSApplication.shared
app.setActivationPolicy(.regular)

let window = NSWindow(
    contentRect: NSRect(x: 0, y: 0, width: 610, height: 630),
    styleMask: [.titled, .closable, .miniaturizable],
    backing: .buffered,
    defer: false
)
window.title = "Modern Warfare 3 — Complete Launcher & Settings"
window.center()

let rootView = NSView(frame: window.contentRect(forFrameRect: window.frame))
window.contentView = rootView

let tabView = NSTabView(frame: NSRect(x: 16, y: 64, width: 578, height: 550))
rootView.addSubview(tabView)

func makeTab(_ label: String) -> NSView {
    let item = NSTabViewItem(identifier: label)
    item.label = label
    let v = NSView(frame: NSRect(x: 0, y: 0, width: 560, height: 510))
    item.view = v
    tabView.addTabViewItem(item)
    return v
}

func addLabel(_ parent: NSView, _ text: String, x: CGFloat, y: CGFloat, w: CGFloat = 210, bold: Bool = false) {
    let lbl = NSTextField(labelWithString: text)
    lbl.frame = NSRect(x: x, y: y, width: w, height: 22)
    if bold { lbl.font = NSFont.boldSystemFont(ofSize: 13) }
    parent.addSubview(lbl)
}

func addPopup(_ parent: NSView, _ items: [String], selected: String, x: CGFloat, y: CGFloat, w: CGFloat = 295) -> NSPopUpButton {
    let pop = NSPopUpButton(frame: NSRect(x: x, y: y - 2, width: w, height: 26), pullsDown: false)
    pop.addItems(withTitles: items)
    if let idx = items.firstIndex(where: { $0.lowercased().hasPrefix(selected.lowercased()) }) {
        pop.selectItem(at: idx)
    }
    parent.addSubview(pop)
    return pop
}

func addCheck(_ parent: NSView, _ title: String, checked: Bool, x: CGFloat, y: CGFloat, w: CGFloat = 255) -> NSButton {
    let btn = NSButton(checkboxWithTitle: title, target: nil, action: nil)
    btn.frame = NSRect(x: x, y: y, width: w, height: 22)
    btn.state = checked ? .on : .off
    parent.addSubview(btn)
    return btn
}

func addField(_ parent: NSView, _ text: String, x: CGFloat, y: CGFloat, w: CGFloat = 295) -> NSTextField {
    let tf = NSTextField(frame: NSRect(x: x, y: y - 2, width: w, height: 24))
    tf.stringValue = text
    parent.addSubview(tf)
    return tf
}

// A number typed in a field, kept within its range; the fallback when the field is empty or not a number.
func exactInt(_ field: NSTextField, _ fallback: String, _ lo: Int, _ hi: Int) -> String {
    let text = field.stringValue.trimmingCharacters(in: .whitespaces)
    if let v = Int(text) { return String(min(max(v, lo), hi)) }
    return fallback
}

// ================= TAB 1: MULTIPLAYER, BOTS & MATCH OPTIONS =================
let t1 = makeTab("Multiplayer & Bots")
var y: CGFloat = 475
addLabel(t1, "ONLINE & NETWORK", x: 16, y: y, bold: true); y -= 28
addLabel(t1, "Network Backend:", x: 16, y: y)
let netMap = ["none": "Offline", "server": "Server", "lan": "LAN", "steam": "Steam"]
let netPop = addPopup(t1, ["Offline / System Link", "Server (Online Relay)", "LAN", "Steam"], selected: netMap[env["MW2_NETWORK"] ?? "none"] ?? "Offline", x: 235, y: y); y -= 28

addLabel(t1, "Relay Server Address:", x: 16, y: y)
let serverField = addField(t1, env["MW2_SERVER"] ?? "mw3.yassin.app", x: 235, y: y); y -= 28

addLabel(t1, "Server Password:", x: 16, y: y)
let passField = addField(t1, env["MW2_SERVER_PASSWORD"] ?? "", x: 235, y: y); y -= 28

addLabel(t1, "Player Name:", x: 16, y: y)
let nameField = addField(t1, env["MW2_NAME"] ?? "Vds1111", x: 235, y: y); y -= 28

addLabel(t1, "LAN Adapter (Optional):", x: 16, y: y)
let ifaceField = addField(t1, env["MW2_LAN_IFACE"] ?? "", x: 235, y: y); y -= 28

let liveChk = addCheck(t1, "Xbox LIVE Sign-In (MW2_LIVE)", checked: (env["MW2_LIVE"] ?? "1") == "1", x: 16, y: y)
let lanAcceptChk = addCheck(t1, "Auto-Accept LAN Invites", checked: (env["MW2_LAN_ACCEPT"] ?? "1") == "1", x: 285, y: y); y -= 32

addLabel(t1, "BOTS & MATCH OPTIONS", x: 16, y: y, bold: true); y -= 28
addLabel(t1, "Auto Bots (0 = Manual):", x: 16, y: y)
let botItems = (0...17).map { $0 == 0 ? "0 (Manual via ~ console)" : "\($0)" }
let botCur = env["MW2_BOTS"] ?? "0"
let botPop = addPopup(t1, botItems, selected: botCur == "0" ? "0 (" : botCur, x: 235, y: y); y -= 28

addLabel(t1, "Bot Difficulty:", x: 16, y: y)
let skillPop = addPopup(t1, ["0 - Recruit", "1 - Regular", "2 - Hardened", "3 - Veteran"], selected: env["MW2_BOT_SKILL"] ?? "3", x: 235, y: y); y -= 28

addLabel(t1, "Cut Game Mode:", x: 16, y: y)
let modeCur = env["MW2_CUT_MODE"] ?? "Normal"
let modePop = addPopup(t1, ["Normal", "arena (Arena)", "oneflag (One-Flag CTF)", "gtnw (Global Thermonuclear War)"], selected: modeCur.isEmpty ? "Normal" : modeCur, x: 235, y: y); y -= 28

addLabel(t1, "Gravity / Speed / Jump:", x: 16, y: y)
let gravPop = addPopup(t1, ["800 (Normal)", "400 (Low)", "200 (Moon)", "1600 (Heavy)"], selected: env["MW2_MATCH_GRAVITY"] ?? "800", x: 235, y: y, w: 95)
let spdPop = addPopup(t1, ["100%", "130%", "175%", "250%", "60%"], selected: (env["MW2_MATCH_SPEED"] ?? "100") + "%", x: 335, y: y, w: 90)
let jmpPop = addPopup(t1, ["39 (Normal)", "80 (High)", "160 (Super)", "320 (Moon)"], selected: env["MW2_MATCH_JUMP"] ?? "39", x: 430, y: y, w: 100); y -= 28
let againstChk = addCheck(t1, "Bots Against Players Only", checked: env["MW2_BOT_TEAMS"] == "against", x: 16, y: y)
let voteChk = addCheck(t1, "End-of-Match Map Vote", checked: (env["MW2_MAP_VOTE"] ?? "1") == "1", x: 285, y: y); y -= 25
let sprintChk = addCheck(t1, "Unlimited Sprint", checked: (env["MW2_MATCH_SPRINT"] ?? "0") == "1", x: 16, y: y)
let fallChk = addCheck(t1, "No Fall Damage", checked: (env["MW2_MATCH_FALL_DAMAGE"] ?? "1") == "0", x: 285, y: y); y -= 25
let voiceChk = addCheck(t1, "Voice Chat", checked: (env["MW2_VOICE"] ?? "0") == "1", x: 16, y: y)
let pttChk = addCheck(t1, "Voice Push-to-Talk", checked: (env["MW2_VOICE_PTT"] ?? "0") == "1", x: 285, y: y)
// ================= TAB 2: CHEATS & MPDATA STATS =================
let t2 = makeTab("Cheats & Stats")
y = 475
addLabel(t2, "RUNTIME UNLOCKS (NON-DESTRUCTIVE)", x: 16, y: y, w: 420, bold: true); y -= 28
let unlockChk = addCheck(t2, "Unlock All Camos, Weapons, Perks, Titles, Emblems & 15 Classes (MW2_UNLOCK_ALL)", checked: (env["MW2_UNLOCK_ALL"] ?? "1") == "1", x: 16, y: y, w: 530); y -= 40
addLabel(t2, "MPDATA SAVE FILE CHEATS (AUTOMATIC .BACKUP)", x: 16, y: y, w: 460, bold: true); y -= 34
let statusLbl = NSTextField(wrappingLabelWithString: "Save Folder: ~/Documents/MW3 Save (Detected: \(findMpDataFiles().count) mpdata file(s))")
statusLbl.frame = NSRect(x: 16, y: 105, width: 520, height: 60)
t2.addSubview(statusLbl)
let levelPop = addPopup(t2, (1...70).map { "Level \($0)" }, selected: "Level 70", x: 235, y: y - 40, w: 150)
class CheatHandler: NSObject {
@objc func doSetLevel() { statusLbl.stringValue = applyMpDataCheat(.setLevel(levelPop.indexOfSelectedItem + 1)) }
@objc func doMaxRank() { statusLbl.stringValue = applyMpDataCheat(.maxRank) }
@objc func doPrestige() { statusLbl.stringValue = applyMpDataCheat(.prestigeUp) }
@objc func doUnlockStats() { statusLbl.stringValue = applyMpDataCheat(.unlockAllStats) }
@objc func openSaves() { NSWorkspace.shared.open(URL(fileURLWithPath: saveDir)) }
@objc func openGame() { NSWorkspace.shared.open(URL(fileURLWithPath: gameDir)) }
}
let cheatHandler = CheatHandler()
let b1 = NSButton(title: "Set Max Rank (Level 70 — 2,516,000 XP)", target: cheatHandler, action: #selector(CheatHandler.doMaxRank))
b1.frame = NSRect(x: 16, y: y, width: 340, height: 32); b1.bezelStyle = .rounded; t2.addSubview(b1); y -= 40
addLabel(t2, "Or set an exact level:", x: 16, y: y)
let b1b = NSButton(title: "Set Level", target: cheatHandler, action: #selector(CheatHandler.doSetLevel))
b1b.frame = NSRect(x: 395, y: y - 4, width: 120, height: 32); b1b.bezelStyle = .rounded; t2.addSubview(b1b); y -= 40
let b2 = NSButton(title: "Prestige Up (+1 Prestige Level)", target: cheatHandler, action: #selector(CheatHandler.doPrestige))
b2.frame = NSRect(x: 16, y: y, width: 340, height: 32); b2.bezelStyle = .rounded; t2.addSubview(b2); y -= 40
let b3 = NSButton(title: "Unlock Everything Permanently in Stats (Challenges/Titles/Icons)", target: cheatHandler, action: #selector(CheatHandler.doUnlockStats))
b3.frame = NSRect(x: 16, y: y, width: 460, height: 32); b3.bezelStyle = .rounded; t2.addSubview(b3); y -= 45
// Prestige and the unlock flags need a stats layout this launcher knows (the 8,192 and 8,197-byte files). This
// build's own (12,288 and 12,293 bytes) has only its experience found so far, so those two buttons are off for it.
func statsFileSize(_ url: URL) -> Int {
    guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path) else { return 0 }
    return (attrs[.size] as? NSNumber)?.intValue ?? 0
}
let statsFiles = findMpDataFiles()
let knownStatsLayout = statsFiles.contains { statsFileSize($0) == 8192 || statsFileSize($0) == 8197 }
if !statsFiles.isEmpty && !knownStatsLayout {
    b2.isEnabled = false
    b3.isEnabled = false
    statusLbl.stringValue += "\nPrestige and Unlock Everything are off for this save version (only its level is known). The Unlock All checkbox above unlocks everything in the game."
}
let b4 = NSButton(title: "Open ~/Documents/MW3 Save Folder", target: cheatHandler, action: #selector(CheatHandler.openSaves))
b4.frame = NSRect(x: 16, y: y, width: 270, height: 30); b4.bezelStyle = .rounded; t2.addSubview(b4)
// ================= TAB 3: GRAPHICS & PERFORMANCE =================
let t3 = makeTab("Graphics & Presets")
y = 475
addLabel(t3, "GRAPHICS PRESETS & RESOLUTION", x: 16, y: y, w: 380, bold: true); y -= 30
addLabel(t3, "Graphics Preset:", x: 16, y: y)
let presetPop = addPopup(t3, ["Custom (Use Settings Below)", "Automatic (Follows Device)", "Battery Saver (30 FPS / 70%)", "Balanced (60 FPS)", "Best Looking (100% / Shadows On)"], selected: "Custom", x: 235, y: y); y -= 28
addLabel(t3, "Render Scale:", x: 16, y: y)
let scalePop = addPopup(t3, ["1x (Console 720p)", "2x (Retina 1440p)", "3x (4K)"], selected: (env["MW2_SCALE"] ?? "1") + "x", x: 235, y: y); y -= 28
addLabel(t3, "3D Scene Resolution:", x: 16, y: y)
let sceneCur = (env["MW2_SCENE_DYNAMIC"] ?? "1") == "0" ? "Console" : ((env["MW2_SCENE_SHARE"] ?? "") == "70" ? "70%" : "Dynamic")
let scenePop = addPopup(t3, ["Dynamic (Follows GPU Load)", "Console Whole (100%)", "70% Smaller (Battery Saver)"], selected: sceneCur, x: 235, y: y); y -= 28
addLabel(t3, "Field of View (FOV):", x: 16, y: y)
let fovPop = addPopup(t3, ["65 (Console)", "75", "80", "90", "100", "110"], selected: env["MW2_FOV"] ?? "90", x: 235, y: y); y -= 28
addLabel(t3, "FPS Limit:", x: 16, y: y)
let fpsPop = addPopup(t3, ["Auto (follows the load)", "60 FPS", "30 FPS (Battery)", "120 FPS (ProMotion)", "0 (Unlimited)"], selected: env["MW2_FPS_AUTO"] == "1" ? "Auto" : (env["MW2_FPS_LIMIT"] ?? "60"), x: 235, y: y); y -= 28
addLabel(t3, "Sun Shadows:", x: 16, y: y)
let shdCur = env["MW2_SHADOWS"] == nil ? ((env["MW2_ADAPTIVE"] ?? "0") == "1" ? "Auto" : "On") : (env["MW2_SHADOWS"] == "0" ? "Off" : "On")
let shdPop = addPopup(t3, ["On", "Off", "Auto"], selected: shdCur, x: 235, y: y); y -= 28
addLabel(t3, "Sharpening / Anisotropy:", x: 16, y: y)
let sharpPop = addPopup(t3, ["0% (Off)", "25%", "50%", "75%", "100%"], selected: (env["MW2_SHARPEN"] ?? "0") + "%", x: 235, y: y, w: 145)
let anisoPop = addPopup(t3, ["16x", "8x", "4x", "1x"], selected: (env["MW2_ANISOTROPY"] ?? "16") + "x", x: 385, y: y, w: 145); y -= 28
addLabel(t3, "Texture Budget:", x: 16, y: y)
let texPop = addPopup(t3, ["1024 MB", "512 MB", "2048 MB", "256 MB"], selected: (env["MW2_TEXTURE_BUDGET_MB"] ?? "1024") + " MB", x: 235, y: y); y -= 30
let fsChk = addCheck(t3, "Start in Fullscreen", checked: (env["MW2_FULLSCREEN"] ?? "0") == "1", x: 16, y: y)
let msaaChk = addCheck(t3, "Multisample Anti-Aliasing (MSAA)", checked: (env["MW2_NO_MSAA"] ?? "") != "1", x: 285, y: y); y -= 25
let asyncChk = addCheck(t3, "Background Shaders (No Stutter)", checked: (env["MW2_ASYNC_PIPELINES"] ?? "1") == "1", x: 16, y: y)
let prewarmChk = addCheck(t3, "Prewarm All Shaders on Boot", checked: (env["MW2_SHADER_PREWARM_ALL"] ?? "") == "1", x: 285, y: y); y -= 25
let persistChk = addCheck(t3, "Persistent Pipeline Cache", checked: (env["MW2_PERSIST_PIPELINE_CACHE"] ?? "1") == "1", x: 16, y: y)
let audioChk = addCheck(t3, "Enable Game Audio", checked: (env["MW2_NO_AUDIO"] ?? "") != "1", x: 285, y: y)
// ================= TAB 4: MODS, CUSTOM MAPS, CAMOS & DLC =================
let t4 = makeTab("Mods, Maps & Camos")
y = 475
addLabel(t4, "CUSTOM CONTENT & CAMO PACKS", x: 16, y: y, w: 380, bold: true); y -= 28
let customMapsChk = addCheck(t4, "Allow Custom PC Maps (MW2_CUSTOM_MAPS=1)", checked: (env["MW2_CUSTOM_MAPS"] ?? "1") == "1", x: 16, y: y, w: 460); y -= 26
let customCamosChk = addCheck(t4, "Enable Custom Camo Packs in Create-a-Class", checked: (env["MW2_CUSTOM_CAMOS"] ?? "1") != "0", x: 16, y: y, w: 460); y -= 26
let optText = (try? String(contentsOfFile: saveDir + "/camos/options.txt", encoding: .utf8)) ?? ""
let animGoldChk = addCheck(t4, "Animate Gold-Target Custom Camos (animate-gold=1)", checked: optText.contains("animate-gold=1"), x: 16, y: y, w: 460); y -= 36
let camoStatusLbl = NSTextField(wrappingLabelWithString: "Camo Packs Folder: ~/Documents/MW3 Save/camos")
camoStatusLbl.frame = NSRect(x: 16, y: 280, width: 530, height: 36)
t4.addSubview(camoStatusLbl)
class ContentHandler: NSObject {
@objc func installOfficialCamos() {
        let dir = saveDir + "/camos"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        if let url = URL(string: "https://github.com") {
            NSWorkspace.shared.open(url)
        }
        NSWorkspace.shared.open(URL(fileURLWithPath: dir))
        camoStatusLbl.stringValue = "Opened Releases & ~/Documents/MW3 Save/camos — extract any camo pack folder (with pack.json) into camos/."
    }
    @objc func openCamos() {
let dir = saveDir + "/camos"
try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
NSWorkspace.shared.open(URL(fileURLWithPath: dir))
}
@objc func openGame() { NSWorkspace.shared.open(URL(fileURLWithPath: gameDir)) }
}
let contentHandler = ContentHandler()
let installCamosBtn = NSButton(title: "Download & Install Official Camo Packs", target: contentHandler, action: #selector(ContentHandler.installOfficialCamos))
installCamosBtn.frame = NSRect(x: 16, y: y, width: 280, height: 30); installCamosBtn.bezelStyle = .rounded; t4.addSubview(installCamosBtn)
let openCamosBtn = NSButton(title: "Open Camos Folder", target: contentHandler, action: #selector(ContentHandler.openCamos))
openCamosBtn.frame = NSRect(x: 306, y: y, width: 160, height: 30); openCamosBtn.bezelStyle = .rounded; t4.addSubview(openCamosBtn); y -= 40
let openGameBtn = NSButton(title: "Open Game Folder (mods / usermaps)", target: contentHandler, action: #selector(ContentHandler.openGame))
openGameBtn.frame = NSRect(x: 16, y: y, width: 280, height: 30); openGameBtn.bezelStyle = .rounded; t4.addSubview(openGameBtn); y -= 95
addLabel(t4, "XBOX 360 DLC PACKAGES (MW2_DLC_DIR)", x: 16, y: y, w: 380, bold: true); y -= 28
addLabel(t4, "DLC Folder:", x: 16, y: y, w: 90)
let dlcField = addField(t4, env["MW2_DLC_DIR"] ?? (saveDir + "/dlc"), x: 110, y: y, w: 420); y -= 34
class DlcHandler: NSObject {
@objc func chooseDlc() {
let panel = NSOpenPanel()
panel.canChooseFiles = false
panel.canChooseDirectories = true
panel.allowsMultipleSelection = false
if panel.runModal() == .OK, let url = panel.url {
dlcField.stringValue = url.path
}
}
@objc func openDlc() {
let dir = dlcField.stringValue.isEmpty ? (saveDir + "/dlc") : dlcField.stringValue
try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
NSWorkspace.shared.open(URL(fileURLWithPath: dir))
}
}
let dlcHandler = DlcHandler()
let chooseDlcBtn = NSButton(title: "Choose DLC Folder...", target: dlcHandler, action: #selector(DlcHandler.chooseDlc))
chooseDlcBtn.frame = NSRect(x: 16, y: y, width: 180, height: 30); chooseDlcBtn.bezelStyle = .rounded; t4.addSubview(chooseDlcBtn)
let openDlcBtn = NSButton(title: "Open DLC Folder", target: dlcHandler, action: #selector(DlcHandler.openDlc))
openDlcBtn.frame = NSRect(x: 206, y: y, width: 160, height: 30); openDlcBtn.bezelStyle = .rounded; t4.addSubview(openDlcBtn)
// ================= TAB 5: ADVANCED (more of the Android app's options) =================
let t5 = makeTab("Advanced")
y = 475
addLabel(t5, "MATCH VALUES (EXACT), in matches you host", x: 16, y: y, w: 400, bold: true); y -= 26
addLabel(t5, "Gravity (50-3000, 800 is normal):", x: 16, y: y, w: 250)
let gravField = addField(t5, env["MW2_MATCH_GRAVITY"] ?? "800", x: 275, y: y, w: 100); y -= 26
addLabel(t5, "Speed in % (25-400, 100 is normal):", x: 16, y: y, w: 250)
let spdField = addField(t5, env["MW2_MATCH_SPEED"] ?? "100", x: 275, y: y, w: 100); y -= 26
addLabel(t5, "Jump (10-1000, 39 is normal):", x: 16, y: y, w: 250)
let jmpField = addField(t5, env["MW2_MATCH_JUMP"] ?? "39", x: 275, y: y, w: 100); y -= 32
addLabel(t5, "VOICE CHAT", x: 16, y: y, w: 400, bold: true); y -= 26
addLabel(t5, "Volume of the other players (1-400 %):", x: 16, y: y, w: 250)
let voiceVolField = addField(t5, env["MW2_VOICE_VOLUME"] ?? "100", x: 275, y: y, w: 100); y -= 32
addLabel(t5, "NEXT-MAP VOTE, in matches you host", x: 16, y: y, w: 400, bold: true); y -= 26
addLabel(t5, "Vote time in seconds (5-60):", x: 16, y: y, w: 250)
let voteSecField = addField(t5, env["MW2_MAP_VOTE_SECONDS"] ?? "20", x: 275, y: y, w: 100); y -= 26
addLabel(t5, "Game types to vote on (war,dom,conf):", x: 16, y: y, w: 255)
let voteModesField = addField(t5, env["MW2_MAP_VOTE_MODES"] ?? "", x: 275, y: y, w: 270); y -= 26
addLabel(t5, "Map rotation (mp_dome:dom,mp_seatown):", x: 16, y: y, w: 255)
let rotationField = addField(t5, env["MW2_MAP_ROTATION"] ?? "", x: 275, y: y, w: 270); y -= 32
addLabel(t5, "PICTURE", x: 16, y: y, w: 400, bold: true); y -= 26
addLabel(t5, "Shadow map quality:", x: 16, y: y, w: 250)
let shadowScalePop = addPopup(t5, ["Console (1x)", "2x", "3x", "4x"], selected: env["MW2_SHADOW_SCALE"].map { $0 + "x" } ?? "Console", x: 275, y: y, w: 150); y -= 28
let stretchChk = addCheck(t5, "Stretch the picture to fill the window (no black bars)", checked: (env["MW2_STRETCH"] ?? "0") == "1", x: 16, y: y, w: 420); y -= 32
addLabel(t5, "BUG REPORTS", x: 16, y: y, w: 400, bold: true); y -= 26
let reportChk = addCheck(t5, "Save a performance report and log (MW2_REPORT)", checked: (env["MW2_REPORT"] ?? "0") == "1", x: 16, y: y, w: 420); y -= 30
class AdvancedHandler: NSObject {
    // The quick picks on the Multiplayer tab fill in the exact values here.
    @objc func syncGravity() { gravField.stringValue = gravPop.titleOfSelectedItem!.components(separatedBy: " ").first! }
    @objc func syncSpeed() { spdField.stringValue = spdPop.titleOfSelectedItem!.replacingOccurrences(of: "%", with: "") }
    @objc func syncJump() { jmpField.stringValue = jmpPop.titleOfSelectedItem!.components(separatedBy: " ").first! }
    @objc func openLog() {
        let path = saveDir + "/game.log"
        if FileManager.default.fileExists(atPath: path) { NSWorkspace.shared.open(URL(fileURLWithPath: path)) }
        else { NSWorkspace.shared.open(URL(fileURLWithPath: saveDir)) }
    }
}
let advancedHandler = AdvancedHandler()
gravPop.target = advancedHandler; gravPop.action = #selector(AdvancedHandler.syncGravity)
spdPop.target = advancedHandler; spdPop.action = #selector(AdvancedHandler.syncSpeed)
jmpPop.target = advancedHandler; jmpPop.action = #selector(AdvancedHandler.syncJump)
let openLogBtn = NSButton(title: "Open the Log", target: advancedHandler, action: #selector(AdvancedHandler.openLog))
openLogBtn.frame = NSRect(x: 16, y: y, width: 160, height: 30); openLogBtn.bezelStyle = .rounded; t5.addSubview(openLogBtn)
// ================= LAUNCH BUTTON =================
class LaunchHandler: NSObject {
@objc func playClicked() {
// Save camos/options.txt
let camosDir = saveDir + "/camos"
try? FileManager.default.createDirectory(atPath: camosDir, withIntermediateDirectories: true)
let optPath = camosDir + "/options.txt"
var optLines = ((try? String(contentsOfFile: optPath, encoding: .utf8)) ?? "").components(separatedBy: .newlines).filter { !$0.isEmpty && !$0.hasPrefix("animate-gold=") }
if animGoldChk.state == .on { optLines.append("animate-gold=1") }
try? (optLines.joined(separator: "\n") + (optLines.isEmpty ? "" : "\n")).write(toFile: optPath, atomically: true, encoding: .utf8)
let netVals = ["none", "server", "lan", "steam"]
let netVal = netVals[netPop.indexOfSelectedItem]
let botsVal = String(botPop.indexOfSelectedItem)
let skillVal = String(skillPop.indexOfSelectedItem)
let modeVals = ["", "arena", "oneflag", "gtnw"]
let modeVal = modeVals[modePop.indexOfSelectedItem]
let gravVal = gravPop.titleOfSelectedItem!.components(separatedBy: " ").first!
let spdVal = spdPop.titleOfSelectedItem!.replacingOccurrences(of: "%", with: "")
let jmpVal = jmpPop.titleOfSelectedItem!.components(separatedBy: " ").first!
let fovVal = fovPop.titleOfSelectedItem!.components(separatedBy: " ").first!
var fpsVal = String(fpsPop.titleOfSelectedItem!.components(separatedBy: " ").first!)
var scaleVal = String(scalePop.indexOfSelectedItem + 1)
var shdIdx = shdPop.indexOfSelectedItem
var sceneIdx = scenePop.indexOfSelectedItem
// Apply Graphics Preset overrides if selected
switch presetPop.indexOfSelectedItem {
case 1: fpsVal = "Auto"; shdIdx = 2; scaleVal = "1"; sceneIdx = 0 // Automatic
case 2: fpsVal = "30"; shdIdx = 1; scaleVal = "1"; sceneIdx = 2 // Battery Saver
case 3: fpsVal = "60"; shdIdx = 2; scaleVal = "1"; sceneIdx = 0 // Balanced
case 4: fpsVal = "0"; shdIdx = 0; scaleVal = "1"; sceneIdx = 1 // Best Looking
default: break
}
let sharpVal = sharpPop.titleOfSelectedItem!.replacingOccurrences(of: "%", with: "").components(separatedBy: " ").first!
let anisoVal = anisoPop.titleOfSelectedItem!.replacingOccurrences(of: "x", with: "")
let texVal = texPop.titleOfSelectedItem!.components(separatedBy: " ").first!
// Auto frame rate: the screen's fastest rate, and the run may be held to a slower one of its halves.
let autoLimit = max(30, NSScreen.main?.maximumFramesPerSecond ?? 60)
var lines = [
"MW2_ASYNC_PIPELINES=\(asyncChk.state == .on ? "1" : "0")",
"MW2_PIPELINE_WAIT_MS=8",
"MW2_PERSIST_PIPELINE_CACHE=\(persistChk.state == .on ? "1" : "0")",
"MW2_SCALE=\(scaleVal)",
"MW2_FOV=\(fovVal)",
"MW2_FPS_LIMIT=\(fpsVal == "Auto" ? String(autoLimit) : fpsVal)",
"MW2_SHARPEN=\(sharpVal)",
"MW2_ANISOTROPY=\(anisoVal)",
"MW2_TEXTURE_BUDGET_MB=\(texVal)",
"MW2_NETWORK=\(netVal)",
"MW2_SERVER=\(serverField.stringValue.isEmpty ? "mw3.yassin.app" : serverField.stringValue)",
"MW2_NAME=\(nameField.stringValue.isEmpty ? "Vds1111" : nameField.stringValue)",
"MW2_LIVE=\(liveChk.state == .on ? "1" : "0")",
"MW2_LAN_ACCEPT=\(lanAcceptChk.state == .on ? "1" : "0")",
"MW2_BOTS=\(botsVal)",
"MW2_BOT_SKILL=\(skillVal)",
"MW2_UNLOCK_ALL=\(unlockChk.state == .on ? "1" : "0")",
"MW2_MAP_VOTE=\(voteChk.state == .on ? "1" : "0")",
"MW2_VOICE=\(voiceChk.state == .on ? "1" : "0")",
"MW2_VOICE_PTT=\(pttChk.state == .on ? "1" : "0")",
"MW2_MATCH_GRAVITY=\(exactInt(gravField, gravVal, 50, 3000))",
"MW2_MATCH_SPEED=\(exactInt(spdField, spdVal, 25, 400))",
"MW2_MATCH_JUMP=\(exactInt(jmpField, jmpVal, 10, 1000))",
"MW2_MATCH_SPRINT=\(sprintChk.state == .on ? "1" : "0")",
"MW2_MATCH_FALL_DAMAGE=\(fallChk.state == .on ? "0" : "1")",
"MW2_CUSTOM_MAPS=\(customMapsChk.state == .on ? "1" : "0")",
"MW2_CUSTOM_CAMOS=\(customCamosChk.state == .on ? "1" : "0")"
]
if !passField.stringValue.isEmpty { lines.append("MW2_SERVER_PASSWORD=\(passField.stringValue)") }
if !ifaceField.stringValue.isEmpty { lines.append("MW2_LAN_IFACE=\(ifaceField.stringValue)") }
if !dlcField.stringValue.isEmpty { lines.append("MW2_DLC_DIR=\(dlcField.stringValue)") }
if againstChk.state == .on { lines.append("MW2_BOT_TEAMS=against") }
if !modeVal.isEmpty { lines.append("MW2_CUT_MODE=\(modeVal)") }
if fsChk.state == .on { lines.append("MW2_FULLSCREEN=1") }
if msaaChk.state == .off { lines.append("MW2_NO_MSAA=1") }
if prewarmChk.state == .on { lines.append("MW2_SHADER_PREWARM_ALL=1") }
if audioChk.state == .off { lines.append("MW2_NO_AUDIO=1") }
if shdIdx == 0 { lines.append("MW2_SHADOWS=1") }
else if shdIdx == 1 { lines.append("MW2_SHADOWS=0") }
if sceneIdx == 0 {
lines.append("MW2_SCENE_DYNAMIC=1")
} else if sceneIdx == 1 {
lines.append("MW2_SCENE_DYNAMIC=0")
lines.append("MW2_SCENE=console")
} else if sceneIdx == 2 {
lines.append("MW2_SCENE_SHARE=70")
}
// Auto frame rate and Auto shadows follow what the Mac sustains: the runtime's adaptive mode, which is on by
// itself under Android only.
if fpsVal == "Auto" {
var steps: [String] = []
var rate = autoLimit
while rate >= 30 { steps.append(String(rate)); rate /= 2 }
lines.append("MW2_FPS_AUTO=1")
lines.append("MW2_FPS_STEPS=\(steps.joined(separator: ","))")
}
if fpsVal == "Auto" || shdIdx == 2 { lines.append("MW2_ADAPTIVE=1") }
lines.append("MW2_VOICE_VOLUME=\(exactInt(voiceVolField, "100", 1, 400))")
lines.append("MW2_MAP_VOTE_SECONDS=\(exactInt(voteSecField, "20", 5, 60))")
if !voteModesField.stringValue.isEmpty { lines.append("MW2_MAP_VOTE_MODES=\(voteModesField.stringValue)") }
if !rotationField.stringValue.isEmpty { lines.append("MW2_MAP_ROTATION=\(rotationField.stringValue)") }
if shadowScalePop.indexOfSelectedItem > 0 { lines.append("MW2_SHADOW_SCALE=\(shadowScalePop.indexOfSelectedItem + 1)") }
if stretchChk.state == .on { lines.append("MW2_STRETCH=1") }
if reportChk.state == .on {
lines.append("MW2_REPORT=1")
lines.append("MW2_LOG_FILE=\(saveDir)/game.log")
}
// Lines of the settings file that this launcher does not manage (MW2_PC_GAME, MW2_MOD_DIR, comments...) are kept.
let optionalKeys: Set<String> = ["MW2_SERVER_PASSWORD", "MW2_LAN_IFACE", "MW2_DLC_DIR", "MW2_BOT_TEAMS", "MW2_CUT_MODE",
"MW2_FULLSCREEN", "MW2_NO_MSAA", "MW2_SHADER_PREWARM_ALL", "MW2_NO_AUDIO", "MW2_SHADOWS", "MW2_SCENE_DYNAMIC",
"MW2_SCENE", "MW2_SCENE_SHARE", "MW2_ADAPTIVE", "MW2_FPS_AUTO", "MW2_FPS_STEPS", "MW2_MAP_VOTE_MODES",
"MW2_MAP_ROTATION", "MW2_SHADOW_SCALE", "MW2_STRETCH", "MW2_REPORT", "MW2_LOG_FILE"]
let managedKeys = Set(lines.map { String($0.split(separator: "=", maxSplits: 1).first ?? "") }).union(optionalKeys)
var keptLines: [String] = []
if let oldText = try? String(contentsOfFile: envPath, encoding: .utf8) {
for rawLine in oldText.components(separatedBy: .newlines) {
let trimmedLine = rawLine.trimmingCharacters(in: .whitespaces)
if trimmedLine.isEmpty { continue }
let lineKey = String(trimmedLine.split(separator: "=", maxSplits: 1).first ?? "")
if trimmedLine.hasPrefix("#") || !managedKeys.contains(lineKey) { keptLines.append(rawLine) }
}
}
try? ((lines + keptLines).joined(separator: "\n") + "\n").write(toFile: envPath, atomically: true, encoding: .utf8)
NSApp.terminate(nil)
}
}
let launchHandler = LaunchHandler()
let playBtn = NSButton(title: "Save & Play Modern Warfare 3 Multiplayer", target: launchHandler, action: #selector(LaunchHandler.playClicked))
playBtn.frame = NSRect(x: 155, y: 16, width: 300, height: 38)
playBtn.bezelStyle = .rounded
playBtn.keyEquivalent = "\r"
rootView.addSubview(playBtn)
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
app.run()

