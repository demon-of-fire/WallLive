#!/usr/bin/env swift

import Cocoa

let masterSize = 1024

func generateIcon() -> NSImage {
    let s = CGFloat(masterSize)
    return NSImage(size: NSSize(width: s, height: s), flipped: true) { rect in
        guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
        let cs = CGColorSpaceCreateDeviceRGB()

        // deep gradient: indigo-black to dark emerald
        let bgColors = [
            CGColor(colorSpace: cs, components: [0.07, 0.02, 0.16, 1.0])!,
            CGColor(colorSpace: cs, components: [0.02, 0.10, 0.08, 1.0])!,
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: bgColors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(g, start: .zero, end: CGPoint(x: s, y: s), options: [])
        }

        // aurora streaks
        ctx.setBlendMode(.screen)
        for i in 0..<5 {
            let fi = CGFloat(i)
            let path = CGMutablePath()
            let yBase = s * (0.3 + fi * 0.1)
            path.move(to: CGPoint(x: -20, y: yBase))

            for x in stride(from: 0, through: s + 40, by: 8) {
                let wave = sin(x * 0.006 + fi * 1.2) * (40 + fi * 15)
                    + sin(x * 0.015 - fi * 0.7) * 20
                path.addLine(to: CGPoint(x: x, y: yBase + wave))
            }

            ctx.addPath(path)
            let hue: CGFloat = (0.45 + fi * 0.08).truncatingRemainder(dividingBy: 1.0)
            let streakColor = NSColor(
                hue: hue, saturation: 0.8, brightness: 0.7, alpha: 0.12 + fi * 0.02
            ).cgColor
            ctx.setStrokeColor(streakColor)
            ctx.setLineWidth(18 - fi * 2)
            ctx.setLineCap(.round)
            ctx.strokePath()
        }

        // big radial glow bottom-right (teal)
        let glowColors = [
            CGColor(colorSpace: cs, components: [0.05, 0.4, 0.3, 0.25])!,
            CGColor(colorSpace: cs, components: [0.05, 0.4, 0.3, 0.0])!,
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: glowColors, locations: [0, 1]) {
            ctx.drawRadialGradient(g,
                startCenter: CGPoint(x: s * 0.75, y: s * 0.7),
                startRadius: 0,
                endCenter: CGPoint(x: s * 0.75, y: s * 0.7),
                endRadius: s * 0.5,
                options: [])
        }

        // smaller glow top-left (purple)
        let glow2 = [
            CGColor(colorSpace: cs, components: [0.3, 0.1, 0.5, 0.2])!,
            CGColor(colorSpace: cs, components: [0.3, 0.1, 0.5, 0.0])!,
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: glow2, locations: [0, 1]) {
            ctx.drawRadialGradient(g,
                startCenter: CGPoint(x: s * 0.25, y: s * 0.25),
                startRadius: 0,
                endCenter: CGPoint(x: s * 0.25, y: s * 0.25),
                endRadius: s * 0.35,
                options: [])
        }

        ctx.setBlendMode(.normal)

        // central spark: 4-point star
        let cx = s * 0.48
        let cy = s * 0.46
        let sparkOuter: CGFloat = 90
        let sparkInner: CGFloat = 18

        let spark = CGMutablePath()
        for j in 0..<8 {
            let angle = CGFloat(j) * .pi / 4.0 - .pi / 2.0
            let r = (j % 2 == 0) ? sparkOuter : sparkInner
            let px = cx + cos(angle) * r
            let py = cy + sin(angle) * r
            if j == 0 { spark.move(to: CGPoint(x: px, y: py)) }
            else { spark.addLine(to: CGPoint(x: px, y: py)) }
        }
        spark.closeSubpath()

        ctx.addPath(spark)
        ctx.setFillColor(CGColor(colorSpace: cs, components: [1, 1, 1, 0.9])!)
        ctx.fillPath()

        // halo around spark
        let haloColors = [
            CGColor(colorSpace: cs, components: [0.7, 0.85, 1.0, 0.3])!,
            CGColor(colorSpace: cs, components: [0.7, 0.85, 1.0, 0.0])!,
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: haloColors, locations: [0, 1]) {
            ctx.drawRadialGradient(g,
                startCenter: CGPoint(x: cx, y: cy), startRadius: 10,
                endCenter: CGPoint(x: cx, y: cy), endRadius: 140,
                options: [])
        }

        // small secondary stars
        let stars: [(CGFloat, CGFloat, CGFloat)] = [
            (0.72, 0.28, 20), (0.30, 0.70, 16), (0.80, 0.65, 12),
            (0.18, 0.35, 10), (0.65, 0.15, 8),
        ]
        for (sx, sy, sr) in stars {
            let starPath = CGMutablePath()
            let scx = s * sx, scy = s * sy
            for j in 0..<8 {
                let angle = CGFloat(j) * .pi / 4.0 - .pi / 2.0
                let r = (j % 2 == 0) ? sr : sr * 0.3
                let px = scx + cos(angle) * r
                let py = scy + sin(angle) * r
                if j == 0 { starPath.move(to: CGPoint(x: px, y: py)) }
                else { starPath.addLine(to: CGPoint(x: px, y: py)) }
            }
            starPath.closeSubpath()
            ctx.addPath(starPath)
            ctx.setFillColor(CGColor(colorSpace: cs, components: [1, 1, 1, 0.6])!)
            ctx.fillPath()
        }

        return true
    }
}

func savePNG(_ image: NSImage, size: Int, to path: String) {
    let resized = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
        image.draw(in: rect)
        return true
    }
    guard let tiff = resized.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let data = bitmap.representation(using: .png, properties: [:]) else {
        return
    }
    try! data.write(to: URL(fileURLWithPath: path))
}

let icon = generateIcon()

let iconsetDir = "AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

let sizes: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

for (name, px) in sizes {
    savePNG(icon, size: px, to: "\(iconsetDir)/\(name)")
    print("  \(name) (\(px)px)")
}

let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", iconsetDir, "-o", "Resources/AppIcon.icns"]
try! proc.run()
proc.waitUntilExit()

try? FileManager.default.removeItem(atPath: iconsetDir)
print("AppIcon.icns created")
