// Tekent de lagen van het icoon van Redlight: een gloeiend rood lampje. De donkere tegel, de
// afgeronde hoeken en de lichtrand voegt macOS zelf toe (zie Redlight.icon/icon.json).
// Gebruik: icon/build.sh
import AppKit

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func rgb(_ hex: Int, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [CGFloat(hex >> 16 & 255) / 255, CGFloat(hex >> 8 & 255) / 255, CGFloat(hex & 255) / 255, a])!
}
func gradient(_ stops: [(CGFloat, CGColor)]) -> CGGradient {
    CGGradient(colorsSpace: space, colors: stops.map(\.1) as CFArray, locations: stops.map(\.0))!
}

func draw(_ g: CGContext, glow: Bool) {
    let mid = CGPoint(x: 512, y: 512)
    let all: CGGradientDrawingOptions = [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    func circle(_ r: CGFloat) -> CGRect { CGRect(x: mid.x - r, y: mid.y - r, width: 2 * r, height: 2 * r) }
    func radial(_ stops: [(CGFloat, CGColor)], _ c: CGPoint, _ r: CGFloat) {
        g.drawRadialGradient(gradient(stops), startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [])
    }
    func vertical(_ top: CGColor, _ bottom: CGColor, _ y1: CGFloat, _ y0: CGFloat) {
        g.drawLinearGradient(gradient([(0, top), (1, bottom)]), start: CGPoint(x: 512, y: y1), end: CGPoint(x: 512, y: y0), options: all)
    }

    if glow {
        radial([(0, rgb(0xff2a1f, 0.95)), (0.55, rgb(0xff2a1f, 0.55)), (0.78, rgb(0xff2a1f, 0.16)), (1, rgb(0xff2a1f, 0))], mid, 580)
        return
    }
    // Vanaf hier in de maten van het lampje zelf; de tegel vult het hele vel.
    g.translateBy(x: 512, y: 512); g.scaleBy(x: 1.22, y: 1.22); g.translateBy(x: -512, y: -512)

    // Metalen ring
    g.saveGState()
    g.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: rgb(0, 0.6))
    g.setFillColor(rgb(0x222225)); g.fillEllipse(in: circle(256))
    g.restoreGState()
    g.saveGState()
    g.addEllipse(in: circle(256)); g.clip()
    vertical(rgb(0x77777f), rgb(0x1d1d20), 774, 250)
    g.restoreGState()
    g.setFillColor(rgb(0x120405)); g.fillEllipse(in: circle(238))

    // Lampje
    g.saveGState()
    g.addEllipse(in: circle(230)); g.clip()
    g.setFillColor(rgb(0x8c0508)); g.fill(circle(230))
    radial([(0, rgb(0xffb199)), (0.18, rgb(0xff6a52)), (0.5, rgb(0xff2b22)), (0.8, rgb(0xd90f14)), (1, rgb(0xa8080c))], CGPoint(x: 512, y: 480), 290)
    // Zachte glans die naar onderen wegvloeit, en een dun lichtrandje van het glas
    radial([(0, rgb(0xffffff, 0.5)), (0.45, rgb(0xffe0da, 0.2)), (1, rgb(0xffffff, 0))], CGPoint(x: 512, y: 720), 190)
    g.addEllipse(in: circle(230)); g.setLineWidth(7); g.replacePathWithStrokedPath(); g.clip()
    vertical(rgb(0xffffff, 0.6), rgb(0xffffff, 0.04), 742, 400)
    g.restoreGState()
}

// De gloed is zo zacht dat 256 beeldpunten genoeg zijn; icon.json vergroot hem vier keer.
for (name, glow, size) in [("gloed", true, 256), ("lampje", false, 1024)] {
    let g = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    g.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    draw(g, glow: glow)
    try NSBitmapImageRep(cgImage: g.makeImage()!).representation(using: .png, properties: [:])!
        .write(to: URL(fileURLWithPath: "\(CommandLine.arguments[1])/\(name).png"))
}
