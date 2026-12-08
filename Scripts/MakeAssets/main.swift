// Generates the app icon images and the warning sound.
// Built together with Sources/GameOver/InvaderPixels.swift; run via `make assets`.
//
// Usage: make-assets <iconset-dir> <wav-file>

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    FileHandle.standardError.write("usage: make-assets <iconset-dir> <wav-file>\n".data(using: .utf8)!)
    exit(1)
}

// MARK: - App icon

func color(_ hex: UInt32) -> CGColor {
    CGColor(
        red: CGFloat((hex >> 16) & 0xff) / 255,
        green: CGFloat((hex >> 8) & 0xff) / 255,
        blue: CGFloat(hex & 0xff) / 255,
        alpha: 1
    )
}

func renderIcon(size: Int) -> CGImage {
    let context = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    let scale = CGFloat(size) / 1024

    // Rounded square background following the macOS icon grid (824pt on 1024pt).
    let background = CGRect(x: 100, y: 100, width: 824, height: 824)
        .applying(CGAffineTransform(scaleX: scale, y: scale))
    context.addPath(CGPath(
        roundedRect: background, cornerWidth: 185 * scale, cornerHeight: 185 * scale, transform: nil
    ))
    context.setFillColor(color(0x10101e))
    context.fillPath()

    let pixel = 40 * scale
    let originX = (CGFloat(size) - CGFloat(InvaderPixels.width) * pixel) / 2
    let top = (CGFloat(size) + CGFloat(InvaderPixels.height) * pixel) / 2
    InvaderPixels.forEachPixel { x, y, char in
        context.setFillColor(char == "o" ? color(0xff3b4a) : color(0x39ff5a))
        // Slight overlap avoids hairline seams between pixels at small sizes.
        context.fill(CGRect(
            x: originX + CGFloat(x) * pixel, y: top - CGFloat(y + 1) * pixel,
            width: pixel + 0.5, height: pixel + 0.5
        ))
    }
    return context.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) {
    let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { fatalError("Failed to write \(url.path)") }
}

let iconset = URL(fileURLWithPath: arguments[1])
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    writePNG(renderIcon(size: base), to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    writePNG(renderIcon(size: base * 2), to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}

// MARK: - Warning sound
// An homage to the arcade sounds, synthesized from scratch: the four-note
// descending invader march (played twice), followed by the UFO warble.

let sampleRate = 44_100.0
var samples: [Double] = []

func square(_ phase: Double) -> Double { phase.truncatingRemainder(dividingBy: 1) < 0.5 ? 1 : -1 }

func appendTone(frequency: Double, duration: Double, volume: Double) {
    let count = Int(duration * sampleRate)
    for i in 0..<count {
        let t = Double(i) / sampleRate
        let envelope = exp(-t * 18)
        samples.append(square(t * frequency) * envelope * volume)
    }
}

func appendSilence(_ duration: Double) {
    samples.append(contentsOf: repeatElement(0, count: Int(duration * sampleRate)))
}

for _ in 0..<2 {
    for frequency in [196.0, 174.6, 155.6, 146.8] {
        appendTone(frequency: frequency, duration: 0.14, volume: 0.45)
        appendSilence(0.09)
    }
}

var phase = 0.0
let ufoCount = Int(1.0 * sampleRate)
for i in 0..<ufoCount {
    let t = Double(i) / sampleRate
    let frequency = 760 + 260 * sin(2 * .pi * 11 * t)
    phase += frequency / sampleRate
    let fade = min(1, t / 0.05, (1.0 - t) / 0.15)
    samples.append((0.6 * sin(2 * .pi * phase) + 0.4 * square(phase)) * 0.3 * fade)
}

func writeWAV(_ samples: [Double], to url: URL) throws {
    var data = Data()
    func append<T: FixedWidthInteger>(_ value: T) {
        withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
    let byteCount = UInt32(samples.count * 2)
    data.append(contentsOf: Array("RIFF".utf8)); append(36 + byteCount)
    data.append(contentsOf: Array("WAVE".utf8))
    data.append(contentsOf: Array("fmt ".utf8)); append(UInt32(16))
    append(UInt16(1))                      // PCM
    append(UInt16(1))                      // mono
    append(UInt32(sampleRate))             // sample rate
    append(UInt32(sampleRate) * 2)         // byte rate
    append(UInt16(2))                      // block align
    append(UInt16(16))                     // bits per sample
    data.append(contentsOf: Array("data".utf8)); append(byteCount)
    for sample in samples {
        append(Int16(max(-1, min(1, sample)) * Double(Int16.max)))
    }
    try data.write(to: url)
}

try writeWAV(samples, to: URL(fileURLWithPath: arguments[2]))
