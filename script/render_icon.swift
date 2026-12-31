// Run from the project root with swift script/render_icon.swift.
import Cocoa

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ rgb: Int, _ alpha: CGFloat = 1) -> CGColor {
    let channels = [16,8,0].map { CGFloat((rgb >> $0) & 255) / 255 }
    return CGColor(colorSpace: space, components: channels + [alpha])!
}
func render(_ size: Int) -> Data {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                        bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.translateBy(x: 0, y: CGFloat(size))
    ctx.scaleBy(x: CGFloat(size)/1024, y: -CGFloat(size)/1024)
    let tile = CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824),
                      cornerWidth: 186, cornerHeight: 186, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: CGFloat(size)*0.025, color: color(0x00112a, 0.32))
    ctx.setFillColor(color(0x071934))
    ctx.addPath(tile)
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(tile)
    ctx.clip()
    let blue = CGGradient(colorsSpace: space, colors: [color(0x1b4883), color(0x0c2c5e), color(0x051633)] as CFArray, locations: [0,0.52,1])!
    ctx.drawLinearGradient(blue, start: CGPoint(x: 310,y: 100), end: CGPoint(x: 680,y: 924), options: [.drawsBeforeStartLocation,.drawsAfterEndLocation])
    ctx.addPath(tile)
    ctx.setStrokeColor(color(0xcce6ff,0.23))
    ctx.setLineWidth(7)
    ctx.strokePath()
    ctx.restoreGState()

    // Same eighth-note silhouette as the None indicator, without the prohibition mark.
    ctx.translateBy(x: 512, y: 512)
    ctx.scaleBy(x: 47, y: 47)
    ctx.translateBy(x: -9.65, y: -9.8)
    let note = CGMutablePath()
    let tilt = CGAffineTransform(translationX: 7.8,y: 13.5).rotated(by: -0.35)
    note.addEllipse(in: CGRect(x: -2.7,y: -1.998,width: 5.4,height: 3.996), transform: tilt)
    note.move(to: CGPoint(x: 8.7, y: 13.1))
    note.addLine(to: CGPoint(x: 8.7, y: 4))
    note.addLine(to: CGPoint(x: 10.4, y: 4))
    note.addCurve(to: CGPoint(x: 14.1, y: 10.8), control1: CGPoint(x: 10.8, y: 6.5), control2: CGPoint(x: 16, y: 6.5))
    note.addQuadCurve(to: CGPoint(x: 10.4, y: 7.5), control: CGPoint(x: 13.1, y: 8.6))
    note.addLine(to: CGPoint(x: 10.4, y: 13.1))
    note.closeSubpath()
    ctx.setFillColor(color(0xffffff))
    ctx.addPath(note)
    ctx.fillPath()
    return NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
}
for points in [16,32,128,256,512] {
    for scale in [1,2] {
        let suffix = scale == 2 ? "@2x" : ""
        let path = "PlayKey/Assets.xcassets/AppIcon.appiconset/AppIcon-\(points)\(suffix).png"
        try render(points * scale).write(to: URL(fileURLWithPath: path), options: .atomic)
    }
}
