import AppKit
import Foundation

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon1024.png"
let size = 1024

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fatalError("Could not create bitmap")
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current?.imageInterpolation = .high

let rect = NSRect(x: 0, y: 0, width: size, height: size)
let gradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.09, green: 0.14, blue: 0.36, alpha: 1),
    NSColor(calibratedRed: 0.05, green: 0.43, blue: 0.56, alpha: 1),
])!
gradient.draw(in: rect, angle: -50)

NSColor(white: 1, alpha: 0.07).setFill()
NSBezierPath(ovalIn: NSRect(x: -180, y: 420, width: 900, height: 900)).fill()
NSColor(white: 0, alpha: 0.10).setFill()
NSBezierPath(ovalIn: NSRect(x: 480, y: -320, width: 820, height: 820)).fill()

// Slightly tilted wallet card
NSGraphicsContext.saveGraphicsState()
let transform = NSAffineTransform()
transform.translateX(by: 512, yBy: 512)
transform.rotate(byDegrees: -10)
transform.translateX(by: -512, yBy: -512)
transform.concat()

let cardRect = NSRect(x: 172, y: 300, width: 680, height: 430)
let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: 56, yRadius: 56)

NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor(white: 0, alpha: 0.35)
shadow.shadowBlurRadius = 44
shadow.shadowOffset = NSSize(width: 0, height: -18)
shadow.set()
NSColor(white: 1, alpha: 0.97).setFill()
cardPath.fill()
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.saveGraphicsState()
cardPath.addClip()
NSColor(calibratedRed: 0.11, green: 0.43, blue: 0.92, alpha: 0.95).setFill()
NSBezierPath(rect: NSRect(x: 172, y: 596, width: 680, height: 96)).fill()
NSColor(calibratedRed: 0.25, green: 0.62, blue: 0.98, alpha: 0.55).setFill()
NSBezierPath(rect: NSRect(x: 172, y: 300, width: 680, height: 42)).fill()
NSGraphicsContext.restoreGraphicsState()

// Chip
let chipRect = NSRect(x: 250, y: 444, width: 120, height: 90)
let chip = NSBezierPath(roundedRect: chipRect, xRadius: 16, yRadius: 16)
NSColor(calibratedRed: 0.97, green: 0.79, blue: 0.32, alpha: 1).setFill()
chip.fill()
NSColor(calibratedRed: 0.66, green: 0.48, blue: 0.11, alpha: 0.75).setStroke()
let chipLines = NSBezierPath()
chipLines.lineWidth = 6
chipLines.move(to: NSPoint(x: 250, y: 489))
chipLines.line(to: NSPoint(x: 370, y: 489))
chipLines.move(to: NSPoint(x: 310, y: 444))
chipLines.line(to: NSPoint(x: 310, y: 534))
chipLines.stroke()

// Contactless waves
NSColor(white: 0.12, alpha: 0.78).setStroke()
for index in 0..<3 {
    let radius = CGFloat(40 + index * 34)
    let arc = NSBezierPath()
    arc.lineWidth = 14
    arc.lineCapStyle = .round
    arc.appendArc(withCenter: NSPoint(x: 744, y: 482), radius: radius, startAngle: -42, endAngle: 42)
    arc.stroke()
}
NSGraphicsContext.restoreGraphicsState()

// Passcode dots under the card
for index in 0..<4 {
    let x = CGFloat(392 + index * 80)
    NSColor(white: 1, alpha: 0.88).setFill()
    NSBezierPath(ovalIn: NSRect(x: x, y: 150, width: 44, height: 44)).fill()
}

NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not encode PNG")
}
try png.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath)")
