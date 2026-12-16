// Draws the IcyGlobe app icon (a snow globe) at 1024x1024 and writes a PNG.
// Usage: scripts/make-icon.sh (writes every size into the asset catalog)
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let S: CGFloat = 1024
let args = CommandLine.arguments.dropFirst()
/// `--ios`: an opaque, full-bleed square. iOS rounds the corners itself and
/// rejects transparency, so the Mac's margin, rounded body and shadow go.
let ios = args.contains("--ios")
let out = args.first { !$0.hasPrefix("--") } ?? "icon-1024.png"

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func gradient(_ stops: [(CGFloat, CGColor)]) -> CGGradient {
    CGGradient(colorsSpace: space, colors: stops.map { $0.1 } as CFArray,
               locations: stops.map { $0.0 })!
}

let ctx = CGContext(data: nil, width: Int(S), height: Int(S), bitsPerComponent: 8,
                    bytesPerRow: 0, space: space,
                    bitmapInfo: (ios ? CGImageAlphaInfo.noneSkipLast : CGImageAlphaInfo.premultipliedLast).rawValue)!
// Work in top-down coordinates.
ctx.translateBy(x: 0, y: S)
ctx.scaleBy(x: 1, y: -1)
if ios {
    // Scale the Mac's 824-point body up to the whole canvas.
    let k = S / 824
    ctx.scaleBy(x: k, y: k)
    ctx.translateBy(x: -100, y: -100)
}

// MARK: Rounded-square background (macOS grid: 824pt body, 100pt margin)
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let bodyPath = ios ? CGPath(rect: body, transform: nil)
                  : CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)

ctx.saveGState()
if !ios { ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 28, color: rgb(0x000000, 0.35)) }
ctx.addPath(bodyPath); ctx.setFillColor(rgb(0x0A3766)); ctx.fillPath()
ctx.restoreGState()

ctx.saveGState()
ctx.addPath(bodyPath); ctx.clip()
ctx.drawLinearGradient(gradient([(0, rgb(0x1A5C9E)), (1, rgb(0x062546))]),
                       start: CGPoint(x: 512, y: 100), end: CGPoint(x: 512, y: 924), options: [])
ctx.drawRadialGradient(gradient([(0, rgb(0x6FB3EA, 0.45)), (1, rgb(0x6FB3EA, 0))]),
                       startCenter: CGPoint(x: 800, y: 180), startRadius: 0,
                       endCenter: CGPoint(x: 800, y: 180), endRadius: 520, options: [])
ctx.restoreGState()

// MARK: Snowflake
func snowflake(_ c: CGPoint, _ r: CGFloat, _ alpha: CGFloat = 1, color: UInt32 = 0xFFFFFF) {
    ctx.saveGState()
    ctx.translateBy(x: c.x, y: c.y)
    ctx.setStrokeColor(rgb(color, alpha))
    ctx.setLineWidth(max(2, r * 0.16))
    ctx.setLineCap(.round)
    for i in 0..<3 {
        ctx.saveGState()
        ctx.rotate(by: CGFloat(i) * .pi / 3)
        ctx.move(to: CGPoint(x: 0, y: -r)); ctx.addLine(to: CGPoint(x: 0, y: r))
        for s in [-1.0, 1.0] as [CGFloat] {
            let t = s * r * 0.55, b = r * 0.28
            ctx.move(to: CGPoint(x: -b, y: t + s * b)); ctx.addLine(to: CGPoint(x: 0, y: t))
            ctx.addLine(to: CGPoint(x: b, y: t + s * b))
        }
        ctx.strokePath()
        ctx.restoreGState()
    }
    ctx.restoreGState()
}

// MARK: Globe
let gc = CGPoint(x: 512, y: 470), gr: CGFloat = 290
let globe = CGPath(ellipseIn: CGRect(x: gc.x - gr, y: gc.y - gr, width: gr * 2, height: gr * 2), transform: nil)
let sky = gradient([(0, rgb(0x3A8AD6)), (1, rgb(0x0F3A6B))])
func drawSky() {
    ctx.drawRadialGradient(sky, startCenter: CGPoint(x: 470, y: 400), startRadius: 0,
                           endCenter: gc, endRadius: gr, options: [.drawsAfterEndLocation])
}

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 14), blur: 30, color: rgb(0x00142B, 0.45))
ctx.addPath(globe); ctx.setFillColor(rgb(0x123F70)); ctx.fillPath()
ctx.restoreGState()

// Night sky and a crescent moon (a full moon with the sky drawn over one side).
ctx.saveGState()
ctx.addPath(globe); ctx.clip()
drawSky()
ctx.setFillColor(rgb(0xF3F8FF)); ctx.fillEllipse(in: CGRect(x: 568, y: 268, width: 96, height: 96))
ctx.addEllipse(in: CGRect(x: 598, y: 250, width: 92, height: 92)); ctx.clip()
drawSky()
ctx.restoreGState()

func clippedHill(_ path: CGPath, _ top: UInt32, _ bottom: UInt32, from y0: CGFloat, to y1: CGFloat) {
    ctx.saveGState()
    ctx.addPath(globe); ctx.clip()
    ctx.addPath(path); ctx.clip()
    ctx.drawLinearGradient(gradient([(0, rgb(top)), (1, rgb(bottom))]),
                           start: CGPoint(x: 512, y: y0), end: CGPoint(x: 512, y: y1), options: [])
    ctx.restoreGState()
}

let back = CGMutablePath()
back.move(to: CGPoint(x: 180, y: 560))
back.addCurve(to: CGPoint(x: 560, y: 545), control1: CGPoint(x: 300, y: 500), control2: CGPoint(x: 450, y: 500))
back.addCurve(to: CGPoint(x: 860, y: 520), control1: CGPoint(x: 680, y: 590), control2: CGPoint(x: 780, y: 500))
back.addLine(to: CGPoint(x: 860, y: 800)); back.addLine(to: CGPoint(x: 180, y: 800)); back.closeSubpath()
clippedHill(back, 0xBBD8F4, 0x8DB8E4, from: 500, to: 760)

let front = CGMutablePath()
front.move(to: CGPoint(x: 180, y: 610))
front.addCurve(to: CGPoint(x: 520, y: 600), control1: CGPoint(x: 300, y: 560), control2: CGPoint(x: 420, y: 570))
front.addCurve(to: CGPoint(x: 860, y: 590), control1: CGPoint(x: 640, y: 635), control2: CGPoint(x: 760, y: 560))
front.addLine(to: CGPoint(x: 860, y: 800)); front.addLine(to: CGPoint(x: 180, y: 800)); front.closeSubpath()
clippedHill(front, 0xFFFFFF, 0xD6E8F9, from: 580, to: 760)

// Falling snow inside the glass.
ctx.saveGState()
ctx.addPath(globe); ctx.clip()
snowflake(CGPoint(x: 395, y: 330), 46)
snowflake(CGPoint(x: 520, y: 250), 26, 0.85)
snowflake(CGPoint(x: 330, y: 470), 22, 0.75)
snowflake(CGPoint(x: 640, y: 440), 30, 0.9)
snowflake(CGPoint(x: 500, y: 430), 16, 0.7)
for (x, y, r) in [(450.0, 520.0, 7.0), (700.0, 360.0, 6.0), (290.0, 380.0, 6.0), (590.0, 520.0, 6.0), (460.0, 200.0, 5.0)] {
    ctx.setFillColor(rgb(0xFFFFFF, 0.8))
    ctx.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
}
ctx.restoreGState()

// MARK: Glass rim and shine
ctx.addPath(globe); ctx.setStrokeColor(rgb(0xD4E9FC)); ctx.setLineWidth(16); ctx.strokePath()
ctx.saveGState()
ctx.setLineCap(.round)
ctx.setStrokeColor(rgb(0xFFFFFF, 0.55)); ctx.setLineWidth(22)
ctx.addArc(center: gc, radius: gr - 44, startAngle: .pi * 1.08, endAngle: .pi * 1.36, clockwise: false)
ctx.strokePath()
ctx.setStrokeColor(rgb(0xFFFFFF, 0.35)); ctx.setLineWidth(12)
ctx.addArc(center: gc, radius: gr - 44, startAngle: .pi * 1.42, endAngle: .pi * 1.48, clockwise: false)
ctx.strokePath()
ctx.restoreGState()

// MARK: Base
let base = CGMutablePath()
base.move(to: CGPoint(x: 328, y: 742))
base.addLine(to: CGPoint(x: 696, y: 742))
base.addLine(to: CGPoint(x: 750, y: 858))
base.addQuadCurve(to: CGPoint(x: 726, y: 878), control: CGPoint(x: 756, y: 878))
base.addLine(to: CGPoint(x: 298, y: 878))
base.addQuadCurve(to: CGPoint(x: 274, y: 858), control: CGPoint(x: 268, y: 878))
base.closeSubpath()
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 8), blur: 18, color: rgb(0x00142B, 0.4))
ctx.addPath(base); ctx.setFillColor(rgb(0xBFD9F2)); ctx.fillPath()
ctx.restoreGState()
ctx.saveGState()
ctx.addPath(base); ctx.clip()
ctx.drawLinearGradient(gradient([(0, rgb(0xEAF4FE)), (1, rgb(0x9CC2E8))]),
                       start: CGPoint(x: 512, y: 742), end: CGPoint(x: 512, y: 878), options: [])
ctx.setFillColor(rgb(0x0F3A6B, 0.85)); ctx.fill(CGRect(x: 250, y: 742, width: 524, height: 22))
ctx.restoreGState()

// MARK: Write PNG
let image = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL,
                                           UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, image, nil)
CGImageDestinationFinalize(dest)
print("wrote \(out)")
