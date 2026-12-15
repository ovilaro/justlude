// iconkit — drawing guides, size sheets and measurements for the app icon.
//
//   swift tools/icon-kit/iconkit.swift guides <out.png> [ghost-glyph.png]
//   swift tools/icon-kit/iconkit.swift bench  <icon.png>   <out.png>
//   swift tools/icon-kit/iconkit.swift measure <image.png>
//
// Local macOS tool (Core Graphics and Core Text only). Not part of the build.

import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

func newCanvas(_ w: Int, _ h: Int, fill: CGColor? = nil, opaque: Bool = false) -> CGContext {
    let info = opaque ? CGImageAlphaInfo.noneSkipLast.rawValue
                      : CGImageAlphaInfo.premultipliedLast.rawValue
    guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                              bytesPerRow: 0, space: srgb,
                              bitmapInfo: info)
    else { fatalError("cannot create the canvas") }
    ctx.interpolationQuality = .high
    if let fill {
        ctx.setFillColor(fill)
        ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    }
    return ctx
}

func savePNG(_ ctx: CGContext, _ path: String) {
    guard let img = ctx.makeImage() else { fatalError("cannot rasterise") }
    let url = URL(fileURLWithPath: path)
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL,
                                                     UTType.png.identifier as CFString, 1, nil)
    else { fatalError("cannot write \(path)") }
    CGImageDestinationAddImage(dest, img, nil)
    guard CGImageDestinationFinalize(dest) else { fatalError("failed to write \(path)") }
    print("wrote \(path)  (\(img.width)×\(img.height))")
}

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: r / 255, green: g / 255, blue: b / 255, alpha: a)
}

func loadImage(_ path: String) -> CGImage {
    guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil)
    else { fatalError("cannot read \(path)") }
    return img
}

func squircle(_ rect: CGRect, exponent n: CGFloat = 5) -> CGPath {
    let path = CGMutablePath()
    let cx = rect.midX, cy = rect.midY, a = rect.width / 2, b = rect.height / 2
    let steps = 1440
    for i in 0...steps {
        let t = CGFloat(i) / CGFloat(steps) * 2 * .pi
        let c = cos(t), s = sin(t)
        let x = cx + a * (c < 0 ? -1 : 1) * pow(abs(c), 2 / n)
        let y = cy + b * (s < 0 ? -1 : 1) * pow(abs(s), 2 / n)
        if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
    }
    path.closeSubpath()
    return path
}

func draw(text: String, in ctx: CGContext, x: CGFloat, y: CGFloat,
          size: CGFloat, color: CGColor, bold: Bool = false) {
    let name = bold ? "HelveticaNeue-Medium" : "HelveticaNeue"
    let font = CTFontCreateWithName(name as CFString, size, nil)
    let attrs: [NSAttributedString.Key: Any] = [
        kCTFontAttributeName as NSAttributedString.Key: font,
        kCTForegroundColorAttributeName as NSAttributedString.Key: color,
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
    ctx.textPosition = CGPoint(x: x, y: y)
    CTLineDraw(line, ctx)
}

/// Bounding box of the non-transparent pixels, in image coordinates (top-left origin).
func alphaBounds(_ img: CGImage) -> CGRect? {
    let w = img.width, h = img.height
    guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                              bytesPerRow: w * 4, space: srgb,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { return nil }
    ctx.clear(CGRect(x: 0, y: 0, width: w, height: h))
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let data = ctx.data else { return nil }
    let px = data.bindMemory(to: UInt8.self, capacity: w * h * 4)
    var minX = w, maxX = -1, minY = h, maxY = -1
    for y in 0..<h {
        let row = y * w * 4
        for x in 0..<w where px[row + x * 4 + 3] > 8 {
            if x < minX { minX = x }
            if x > maxX { maxX = x }
            if y < minY { minY = y }
            if y > maxY { maxY = y }
        }
    }
    guard maxX >= 0 else { return nil }
    let top = h - 1 - maxY
    return CGRect(x: minX, y: top, width: maxX - minX + 1, height: maxY - minY + 1)
}

func drawMasked(_ ctx: CGContext, _ img: CGImage, in rect: CGRect) {
    ctx.saveGState()
    ctx.addPath(squircle(rect))
    ctx.clip()
    ctx.draw(img, in: rect)
    ctx.restoreGState()
}

// MARK: - comparison

func compare(_ a: String, _ b: String, out path: String) {
    let w: CGFloat = 1000, h: CGFloat = 760
    let ctx = newCanvas(Int(w), Int(h), fill: rgb(255, 255, 255))
    let rows: [(CGImage, String)] = [(loadImage(a), "Propuesta 1"), (loadImage(b), "Propuesta 2")]
    var y = h - 190
    for (img, name) in rows {
        drawMasked(ctx, img, in: CGRect(x: 40, y: y, width: 150, height: 150))
        draw(text: name, in: ctx, x: 40, y: y - 28, size: 20, color: rgb(60, 60, 67, 0.95), bold: true)
        var x: CGFloat = 250
        for side in [180, 120, 60, 40, 29] as [CGFloat] {
            drawMasked(ctx, img, in: CGRect(x: x, y: y + 150 - side, width: side, height: side))
            draw(text: "\(Int(side))", in: ctx, x: x, y: y - 28, size: 17, color: rgb(110, 110, 118, 0.95))
            x += side + 30
        }
        y -= 320
    }
    savePNG(ctx, path)
}

// MARK: - life size

func closeup(_ path: String, out: String) {
    let icon = loadImage(path)
    let w: CGFloat = 820, h: CGFloat = 940
    let ctx = newCanvas(Int(w), Int(h), fill: rgb(242, 242, 247))

    // what iOS actually renders: a 180 px render, then enlarged 4× without interpolation
    let off = newCanvas(180, 180)
    off.clear(CGRect(x: 0, y: 0, width: 180, height: 180))
    drawMasked(off, icon, in: CGRect(x: 0, y: 0, width: 180, height: 180))
    guard let real180 = off.makeImage() else { fatalError("render") }

    draw(text: "What iOS renders at 180 px, enlarged 4× without interpolation",
         in: ctx, x: 50, y: 908, size: 18, color: rgb(60, 60, 67, 0.95), bold: true)
    draw(text: "anything you cannot make out here does not exist on the phone",
         in: ctx, x: 50, y: 882, size: 16, color: rgb(110, 110, 118, 0.95))

    ctx.saveGState()
    ctx.interpolationQuality = .none
    ctx.draw(real180, in: CGRect(x: 50, y: 132, width: 720, height: 720))
    ctx.restoreGState()

    // 1:1, actual system sizes
    draw(text: "At actual size", in: ctx, x: 50, y: 92, size: 18,
         color: rgb(60, 60, 67, 0.95), bold: true)
    var x: CGFloat = 50
    for side in [180, 120, 60, 40, 29] as [CGFloat] {
        drawMasked(ctx, icon, in: CGRect(x: x, y: 48, width: side, height: side))
        draw(text: "\(Int(side))", in: ctx, x: x, y: 20, size: 15, color: rgb(110, 110, 118, 0.95))
        x += side + 26
    }

    savePNG(ctx, out)
}

// MARK: - guides

func guides(out: String, ghost: String?) {
    let side: CGFloat = 1024
    let full = CGRect(x: 0, y: 0, width: side, height: side)
    let ctx = newCanvas(1024, 1024)

    if let ghost {
        ctx.saveGState()
        ctx.draw(loadImage(ghost), in: full)
        ctx.setBlendMode(.sourceIn)
        ctx.setFillColor(rgb(60, 60, 67, 0.13))
        ctx.fill(full)
        ctx.restoreGState()
    }

    // 64 px grid
    ctx.saveGState()
    ctx.setStrokeColor(rgb(128, 128, 128, 0.09))
    ctx.setLineWidth(1)
    for g in stride(from: 64, to: 1024, by: 64) {
        let p = CGFloat(g)
        ctx.move(to: CGPoint(x: p, y: 0)); ctx.addLine(to: CGPoint(x: p, y: side))
        ctx.move(to: CGPoint(x: 0, y: p)); ctx.addLine(to: CGPoint(x: side, y: p))
    }
    ctx.strokePath()
    ctx.restoreGState()

    // iOS mask: shade what gets clipped
    let mask = squircle(full)
    ctx.saveGState()
    ctx.addRect(full)
    ctx.addPath(mask)
    ctx.setFillColor(rgb(255, 59, 48, 0.09))
    ctx.fillPath(using: .evenOdd)
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(mask)
    ctx.setStrokeColor(rgb(255, 59, 48, 0.7))
    ctx.setLineWidth(3)
    ctx.strokePath()
    ctx.restoreGState()

    // iOS safe area 80 % (824 px)
    let ios = CGRect(x: 100, y: 100, width: 824, height: 824)
    ctx.saveGState()
    ctx.setStrokeColor(rgb(59, 130, 246, 0.65))
    ctx.setLineWidth(2)
    ctx.setLineDash(phase: 0, lengths: [14, 10])
    ctx.stroke(ios)
    ctx.restoreGState()

    // Android safe area: 66 dp circle of 108 dp = 61 % (ø626)
    let r: CGFloat = 313
    ctx.saveGState()
    ctx.setStrokeColor(rgb(52, 199, 89, 0.7))
    ctx.setLineWidth(2)
    ctx.setLineDash(phase: 0, lengths: [14, 10])
    ctx.strokeEllipse(in: CGRect(x: 512 - r, y: 512 - r, width: r * 2, height: r * 2))
    ctx.restoreGState()

    // adaptive icon 72 dp box (683 px)
    ctx.saveGState()
    ctx.setStrokeColor(rgb(52, 199, 89, 0.28))
    ctx.setLineWidth(1.5)
    ctx.setLineDash(phase: 0, lengths: [4, 8])
    let box: CGFloat = 683
    ctx.stroke(CGRect(x: 512 - box / 2, y: 512 - box / 2, width: box, height: box))
    ctx.restoreGState()

    // centre cross
    ctx.saveGState()
    ctx.setStrokeColor(rgb(60, 60, 67, 0.45))
    ctx.setLineWidth(2)
    ctx.move(to: CGPoint(x: 512 - 40, y: 512)); ctx.addLine(to: CGPoint(x: 512 + 40, y: 512))
    ctx.move(to: CGPoint(x: 512, y: 512 - 40)); ctx.addLine(to: CGPoint(x: 512, y: 512 + 40))
    ctx.strokePath()
    ctx.restoreGState()

    // legend (bottom left, on an opaque plate so it always reads)
    let legendX: CGFloat = 44
    let plate = CGRect(x: 26, y: 96, width: 528, height: 210)
    ctx.setFillColor(rgb(255, 255, 255, 0.94))
    ctx.addPath(CGPath(roundedRect: plate, cornerWidth: 14, cornerHeight: 14, transform: nil))
    ctx.fillPath()
    ctx.setStrokeColor(rgb(0, 0, 0, 0.08))
    ctx.setLineWidth(1)
    ctx.addPath(CGPath(roundedRect: plate, cornerWidth: 14, cornerHeight: 14, transform: nil))
    ctx.strokePath()

    var legendY: CGFloat = 268
    let rows: [(CGColor, String)] = [
        (rgb(255, 59, 48, 0.9), "iOS mask — shaded area is clipped"),
        (rgb(59, 130, 246, 0.95), "iOS safe area — 824 px (80 %)"),
        (rgb(52, 199, 89, 0.95), "Android safe area — ø626 px (61 %)"),
        (rgb(52, 199, 89, 0.55), "Android 72 dp box — 683 px"),
        (rgb(60, 60, 67, 0.7), "64 px grid · centre cross"),
    ]
    for (c, label) in rows {
        ctx.setFillColor(c)
        ctx.fill(CGRect(x: legendX, y: legendY + 3, width: 20, height: 20))
        draw(text: label, in: ctx, x: legendX + 30, y: legendY + 3, size: 20,
             color: rgb(40, 40, 46, 0.95))
        legendY -= 31
    }
    draw(text: "Recreatium · icon guide 1024 × 1024 · sRGB · no alpha",
         in: ctx, x: legendX, y: legendY + 12, size: 17, color: rgb(110, 110, 118, 0.95))

    savePNG(ctx, out)
}

// MARK: - bench

func bench(icon path: String, out: String) {
    let icon = loadImage(path)
    let w: CGFloat = 1240, h: CGFloat = 1200
    let ctx = newCanvas(Int(w), Int(h), fill: rgb(255, 255, 255))

    func panel(rect: CGRect, background: CGColor, foreground: CGColor, caption: String) {
        ctx.setFillColor(background)
        ctx.fill(rect)

        let big: CGFloat = 300
        let bigRect = CGRect(x: rect.minX + 44, y: rect.midY - big / 2, width: big, height: big)
        drawMasked(ctx, icon, in: bigRect)
        draw(text: "1024", in: ctx, x: bigRect.minX, y: bigRect.minY - 26,
             size: 20, color: foreground)

        draw(text: caption, in: ctx, x: rect.minX + 44, y: rect.maxY - 44,
             size: 22, color: foreground, bold: true)
        draw(text: "side in px · iOS squircle mask", in: ctx,
             x: rect.minX + 44, y: rect.maxY - 72, size: 17, color: foreground)

        var x = bigRect.maxX + 64
        let baseline = rect.midY - 90
        for side in [180, 120, 60, 40, 29] as [CGFloat] {
            let r = CGRect(x: x, y: baseline, width: side, height: side)
            drawMasked(ctx, icon, in: r)
            draw(text: "\(Int(side))", in: ctx, x: x, y: baseline - 26, size: 17, color: foreground)
            x += side + 34
        }
    }

    panel(rect: CGRect(x: 0, y: 600, width: w, height: 600),
          background: rgb(11, 11, 11), foreground: rgb(200, 200, 205, 0.85),
          caption: "Dark mode")
    panel(rect: CGRect(x: 0, y: 0, width: w, height: 600),
          background: rgb(245, 245, 247), foreground: rgb(90, 90, 96, 0.9),
          caption: "Light mode")

    savePNG(ctx, out)
}

// MARK: - composition

func originTopHeight(_ top: CGFloat, _ height: CGFloat) -> CGFloat { top + height }

func compose(content: String, background: String, out: String,
             fraction: CGFloat, offsetY: CGFloat) {
    let side: CGFloat = 1024
    let canvas = newCanvas(1024, 1024, opaque: true)
    let full = CGRect(x: 0, y: 0, width: side, height: side)

    let bg = loadImage(background)
    canvas.draw(bg, in: full)

    let art = loadImage(content)
    let box = alphaBounds(art) ?? CGRect(x: 0, y: 0, width: art.width, height: art.height)

    // Scale and centre using the opaque bounding box, but draw the whole image:
    // cropping it truncated the shadow's falloff and made the icon look cut.
    let target = fraction * side
    let scale = target / max(box.width, box.height)
    let fullW = CGFloat(art.width) * scale
    let fullH = CGFloat(art.height) * scale
    let originX = side / 2 - box.midX * scale
    let originYTop = side / 2 + offsetY * side - box.midY * scale
    let rect = CGRect(x: originX, y: side - originTopHeight(originYTop, fullH),
                      width: fullW, height: fullH)
    canvas.draw(art, in: rect)

    savePNG(canvas, out)
}

// MARK: - measurement

func measure(_ path: String) {
    let img = loadImage(path)
    print("\(path): \(img.width)×\(img.height)")
    guard let b = alphaBounds(img) else { print("  no opaque pixels"); return }
    let wp = b.width / CGFloat(img.width) * 100
    let hp = b.height / CGFloat(img.height) * 100
    print("  content box: x \(Int(b.minX))…\(Int(b.maxX))  y \(Int(b.minY))…\(Int(b.maxY))")
    print("  occupies \(Int(b.width))×\(Int(b.height)) px → \(String(format: "%.1f", wp)) % × \(String(format: "%.1f", hp)) % of the canvas")
}

// MARK: - entry

let args = CommandLine.arguments
guard args.count >= 2 else {
    print("""
usage: swift tools/icon-kit/iconkit.swift <command> ...
  guides <out.png> [ghost-glyph.png]   safe-area and mask guides for iOS/Android
  bench <icon.png> <out.png>           icon at 1024/180/120/60/40/29 on light and dark panels
  sizes <out.png> "label:light.png:dark.png"...   comparison per proposal, light and dark
  sheet <out.png> <icon> <label> ...  contact sheet of masked icons at 240 px
  compose <content.png> <bg.png> <out.png> <fraction 0-1> [dy]   scale and centre without cropping
  overlay <bg.png> <fg.png> <out.png>  1:1, does not scale the figure
  opaque <in.png> <out.png>           drops the alpha channel
  crop <in.png> <out.png> <x> <y> <side> [zoom]   crop to a square region
  closeup <icon.png> <out.png>        180 px render enlarged 4x without interpolation
  compare <a.png> <b.png> <out.png>   two proposals side by side
  measure <image.png>                 opaque pixel box and percentage of the canvas
  mono <content.png> <out.png> <levels 2-5> <detail> [flat] [clean]   posterised mark
  sticker <in.png> <out.png>          two tones: light fills, transparent outlines
  dechecker <in.png> <out.png>        strips a baked transparency checkerboard
  neg <in.png> <out.png>              inverts colour keeping alpha
  bold <in.png> <out.png> <radius>    thickens dark strokes
""")
    exit(1)
}
switch args[1] {
case "guides":
    guides(out: args[2], ghost: args.count > 3 ? args[3] : nil)
case "bench":
    bench(icon: args[2], out: args[3])
case "compose":
    // compose <content.png> <bg.png> <out.png> <fraction> [dy]
    guard args.count >= 6 else {
        print("usage: compose <content.png> <bg.png> <out.png> <fraction 0–1> [dy]")
        exit(1)
    }
    compose(content: args[2], background: args[3], out: args[4],
            fraction: CGFloat(Double(args[5]) ?? 0.78),
            offsetY: CGFloat(Double(args.count > 6 ? args[6] : "0") ?? 0))
case "opaque":
    // opaque <in.png> <out.png> — redraws without an alpha channel (the App Store rejects icons that carry one)
    let img = loadImage(args[2])
    let w = img.width, h = img.height
    let out = newCanvas(w, h, opaque: true)
    out.setFillColor(rgb(255, 255, 255))
    out.fill(CGRect(x: 0, y: 0, width: w, height: h))
    out.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    savePNG(out, args[3])
case "overlay":
    // overlay <bg.png> <fg.png> <out.png> — 1:1, does not scale the figure
    let bg = loadImage(args[2]), fg = loadImage(args[3])
    let side: CGFloat = 1024
    let canvas = newCanvas(1024, 1024, opaque: true)
    canvas.draw(bg, in: CGRect(x: 0, y: 0, width: side, height: side))
    canvas.draw(fg, in: CGRect(x: 0, y: 0, width: side, height: side))
    savePNG(canvas, args[4])
case "sizes":
    // sizes <out.png> "label:light.png:dark.png" [more pairs]
    let specs = Array(args.dropFirst(3))
    let sizes: [CGFloat] = [180, 120, 60, 40, 29]
    let labelCol: CGFloat = 116
    let gap: CGFloat = 26
    let band: CGFloat = 180
    let rowGap: CGFloat = 34
    let pad: CGFloat = 34
    let rowW = sizes.reduce(0, +) + gap * CGFloat(sizes.count - 1)
    let W = pad * 2 + labelCol + rowW
    let rowH = band + 30
    let H = pad * 2 + CGFloat(specs.count) * (40 + rowH * 2 + rowGap)

    let ctx = newCanvas(Int(W), Int(H), fill: rgb(246, 246, 248))
    var top: CGFloat = pad
    for spec in specs {
        let parts = spec.components(separatedBy: ":")
        guard parts.count == 3 else { print("invalid spec: \(spec)"); exit(1) }
        draw(text: parts[0], in: ctx, x: pad, y: H - top - 26, size: 21,
             color: rgb(40, 40, 46, 0.95), bold: true)
        top += 40
        for (name, path) in [("light", parts[1]), ("dark", parts[2])] {
            let img = loadImage(path)
            draw(text: name, in: ctx, x: pad, y: H - top - band + band / 2 - 8, size: 17,
                 color: rgb(110, 110, 118, 0.95))
            var x = pad + labelCol
            for side in sizes {
                let r = CGRect(x: x, y: H - top - band, width: side, height: side)
                drawMasked(ctx, img, in: r)
                draw(text: "\(Int(side))", in: ctx, x: x, y: H - top - band - 20, size: 15,
                     color: rgb(120, 120, 128, 0.95))
                x += side + gap
            }
            top += rowH
        }
        top += rowGap
    }
    savePNG(ctx, args[2])
case "crop":
    // crop <image.png> <out.png> <x> <y> <side> [zoom]
    let img = loadImage(args[2])
    let x = CGFloat(Double(args[4]) ?? 0), y = CGFloat(Double(args[5]) ?? 0)
    let side = CGFloat(Double(args[6]) ?? 256)
    let zoom = args.count > 7 ? CGFloat(Double(args[7]) ?? 1) : 1
    guard let cropped = img.cropping(to: CGRect(x: x, y: y, width: side, height: side)) else { exit(1) }
    let out = newCanvas(Int(side * zoom), Int(side * zoom), fill: rgb(0, 0, 0))
    out.interpolationQuality = zoom > 1 ? .none : .high
    out.draw(cropped, in: CGRect(x: 0, y: 0, width: side * zoom, height: side * zoom))
    savePNG(out, args[3])
case "dechecker":
    // dechecker <in.png> <out.png> — strips a baked checkerboard: floods from the edges whatever is not drawing
    let img = loadImage(args[2])
    let w = img.width, h = img.height
    guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                            bytesPerRow: w * 4, space: srgb,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }
    c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let d = c.data else { exit(1) }
    let px = d.bindMemory(to: UInt8.self, capacity: w * h * 4)

    func isBackground(_ x: Int, _ y: Int) -> Bool {
        let i = (y * w + x) * 4
        let r = CGFloat(px[i]) / 255, g = CGFloat(px[i + 1]) / 255, b = CGFloat(px[i + 2]) / 255
        let maxC = max(r, g, b), minC = min(r, g, b)
        let l = 0.2126 * r + 0.7152 * g + 0.0722 * b
        let sat = maxC == 0 ? 0 : (maxC - minC) / maxC
        return l > 0.66 && sat < 0.22
    }

    var seen = [Bool](repeating: false, count: w * h)
    var stack: [Int] = []
    for x in 0..<w {
        if isBackground(x, 0) { seen[x] = true; stack.append(x) }
        if isBackground(x, h - 1) { seen[(h - 1) * w + x] = true; stack.append((h - 1) * w + x) }
    }
    for y in 0..<h {
        if isBackground(0, y) { seen[y * w] = true; stack.append(y * w) }
        if isBackground(w - 1, y) { seen[y * w + w - 1] = true; stack.append(y * w + w - 1) }
    }
    var cleared = 0
    while let idx = stack.popLast() {
        let x = idx % w, y = idx / w
        px[idx * 4 + 3] = 0
        cleared += 1
        for (dx, dy) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
            let nx = x + dx, ny = y + dy
            guard nx >= 0, nx < w, ny >= 0, ny < h else { continue }
            let n = ny * w + nx
            if !seen[n] && isBackground(nx, ny) { seen[n] = true; stack.append(n) }
        }
    }
    print("  checkerboard pixels removed: \(cleared)")
    let out = newCanvas(w, h)
    if let cleaned = c.makeImage() { out.draw(cleaned, in: CGRect(x: 0, y: 0, width: w, height: h)) }
    savePNG(out, args[3])
case "sticker":
    // sticker <in.png> <out.png> — two-tone for flat art: black outlines, white fills
    let img = loadImage(args[2])
    let w = img.width, h = img.height
    guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                            bytesPerRow: w * 4, space: srgb,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }
    c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let d = c.data else { exit(1) }
    let px = d.bindMemory(to: UInt8.self, capacity: w * h * 4)
    let out = newCanvas(w, h)
    out.clear(CGRect(x: 0, y: 0, width: w, height: h))
    for y in 0..<h {
        for x in 0..<w {
            let i = (y * w + x) * 4
            if px[i + 3] < 60 { continue }
            let l = (CGFloat(px[i]) * 0.2126 + CGFloat(px[i + 1]) * 0.7152 + CGFloat(px[i + 2]) * 0.0722) / 255
            // fills go light; black outlines stay transparent and show the background
            if l > 0.22 {
                out.setFillColor(rgb(244, 244, 248))
                out.fill(CGRect(x: x, y: h - 1 - y, width: 1, height: 1))
            }
        }
    }
    savePNG(out, args[3])
case "bold":
    // bold <in.png> <out.png> <radius px> — thickens dark strokes
    let img = loadImage(args[2])
    let r = max(1, Int(args[4]) ?? 8)
    let w = img.width, h = img.height
    guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                            bytesPerRow: w * 4, space: srgb,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }
    c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let d = c.data else { exit(1) }
    let px = d.bindMemory(to: UInt8.self, capacity: w * h * 4)
    var dark = [Bool](repeating: false, count: w * h)
    for y in 0..<h {
        for x in 0..<w {
            let i = (y * w + x) * 4
            if px[i + 3] > 40 { dark[y * w + x] = (Int(px[i]) + Int(px[i + 1]) + Int(px[i + 2])) / 3 < 110 }
        }
    }
    var grown = dark
    for y in 0..<h {
        for x in 0..<w where dark[y * w + x] {
            for dy in -r...r {
                let ny = y + dy
                if ny < 0 || ny >= h { continue }
                for dx in -r...r {
                    let nx = x + dx
                    if nx < 0 || nx >= w { continue }
                    if dx * dx + dy * dy <= r * r { grown[ny * w + nx] = true }
                }
            }
        }
    }
    let out = newCanvas(w, h)
    for y in 0..<h {
        for x in 0..<w {
            let i = (y * w + x) * 4
            let a = px[i + 3]
            if a < 8 { continue }
            if grown[y * w + x] {
                out.setFillColor(rgb(12, 12, 16))
            } else {
                out.setFillColor(rgb(255, 255, 255))
            }
            out.fill(CGRect(x: x, y: h - 1 - y, width: 1, height: 1))
        }
    }
    savePNG(out, args[3])
case "neg":
    // neg <in.png> <out.png> — inverts colour keeping alpha
    let img = loadImage(args[2])
    let w = img.width, h = img.height
    guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                            bytesPerRow: w * 4, space: srgb,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }
    c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let d = c.data else { exit(1) }
    let px = d.bindMemory(to: UInt8.self, capacity: w * h * 4)
    for i in stride(from: 0, to: w * h * 4, by: 4) {
        px[i] = 255 - px[i]; px[i + 1] = 255 - px[i + 1]; px[i + 2] = 255 - px[i + 2]
    }
    let out = newCanvas(w, h)
    if let inv = c.makeImage() { out.draw(inv, in: CGRect(x: 0, y: 0, width: w, height: h)) }
    savePNG(out, args[3])
case "mono":
    // mono <content.png> <out.png> <levels 2–5> <detail> [flat] [clean]
    let img = loadImage(args[2])
    let levels = max(2, min(5, Int(args[4]) ?? 3))
    let side = 1024
    let detail = args.count > 5 ? max(64, min(1024, Int(args[5]) ?? 320)) : 320
    let ctx = newCanvas(side, side, opaque: true)
    let ramp: [CGColor] = [rgb(22, 22, 26), rgb(74, 74, 84), rgb(150, 150, 162),
                           rgb(214, 214, 222), rgb(246, 246, 250)]
    ctx.setFillColor(ramp[0])
    ctx.fill(CGRect(x: 0, y: 0, width: side, height: side))

    // smoothing: downsample to `detail` px and back up, which erases fine detail
    let full = newCanvas(side, side)
    full.draw(img, in: CGRect(x: 0, y: 0, width: side, height: side))
    let small = newCanvas(detail, detail)
    if let big = full.makeImage() {
        small.draw(big, in: CGRect(x: 0, y: 0, width: detail, height: detail))
    }
    guard let sample = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8,
                                 bytesPerRow: side * 4, space: srgb,
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }
    sample.interpolationQuality = .high
    if let smooth = small.makeImage() {
        sample.draw(smooth, in: CGRect(x: 0, y: 0, width: side, height: side))
    }
    guard let d = sample.data else { exit(1) }
    let px = d.bindMemory(to: UInt8.self, capacity: side * side * 4)

    var map = [UInt8](repeating: 0, count: side * side)
    for y in 0..<side {
        for x in 0..<side {
            let i = (y * side + x) * 4
            if px[i + 3] < 6 { continue }
            let r = CGFloat(px[i]) / 255, g = CGFloat(px[i + 1]) / 255, b = CGFloat(px[i + 2]) / 255
            let l = 0.2126 * r + 0.7152 * g + 0.0722 * b
            map[y * side + x] = UInt8(min(levels - 1, max(1, Int(l * CGFloat(levels)))))
        }
    }

    // selective flatten (opt-in with "flat" as the last argument):
    // orange pawn and film reel body to a single flat tone, no shading
    if args.contains("flat") {
        let scale = CGFloat(side) / CGFloat(img.width)
        let reelCX = 1022 * scale, reelCY = CGFloat(side - 1) - 627 * scale
        let reelR = 185 * scale
        let pawnCX = 710 * scale, pawnCY = CGFloat(side - 1) - 650 * scale
        let pawnR = 215 * scale
        for y in 0..<side {
            for x in 0..<side {
                let i = (y * side + x) * 4
                if px[i + 3] < 6 { continue }
                let r = CGFloat(px[i]) / 255, g = CGFloat(px[i + 1]) / 255, b = CGFloat(px[i + 2]) / 255
                let maxC = max(r, g, b), minC = min(r, g, b)
                let v = maxC
                let sat = maxC == 0 ? 0 : (maxC - minC) / maxC
                var hue: CGFloat = 0
                if maxC != minC {
                    let d = maxC - minC
                    if maxC == r { hue = ((g - b) / d).truncatingRemainder(dividingBy: 6) }
                    else if maxC == g { hue = (b - r) / d + 2 }
                    else { hue = (r - g) / d + 4 }
                    hue *= 60
                    if hue < 0 { hue += 360 }
                }
                let dx = CGFloat(x) - reelCX, dy = CGFloat(y) - reelCY
                let inReel = dx * dx + dy * dy < reelR * reelR
                let pdx = CGFloat(x) - pawnCX, pdy = CGFloat(y) - pawnCY
                let inPawnArea = pdx * pdx + pdy * pdy < pawnR * pawnR
                let isPawn = inPawnArea && sat > 0.45 && hue > 18 && hue < 68 && v > 0.35
                let isReelBody = inReel && v > 0.45 && sat < 0.22
                if isPawn {
                    map[y * side + x] = UInt8(max(1, levels - 2)) // pawn: mid tone, no shading
                } else if isReelBody {
                    map[y * side + x] = UInt8(levels - 1)         // reel: light tone, no gradient
                }
            }
        }
    }

    // 3×3 majority filter (opt-in with a sixth argument: thickens the shapes)
    var clean = map
    if args.count > 6 {
    for y in 0..<side {
        for x in 0..<side {
            var counts = [Int](repeating: 0, count: levels)
            for dy in -1...1 {
                for dx in -1...1 {
                    let ny = y + dy, nx = x + dx
                    guard ny >= 0, ny < side, nx >= 0, nx < side else { continue }
                    counts[Int(map[ny * side + nx])] += 1
                }
            }
            var best = 0
            for k in 1..<levels where counts[k] > counts[best] { best = k }
            clean[y * side + x] = UInt8(best)
        }
    }
    }

    for y in 0..<side {
        for x in 0..<side {
            let v = clean[y * side + x]
            if v == 0 { continue }
            ctx.setFillColor(ramp[Int(v)])
            ctx.fill(CGRect(x: x, y: side - 1 - y, width: 1, height: 1))
        }
    }
    savePNG(ctx, args[3])
case "sheet":
    // sheet <out.png> <icon> <label> [<icon> <label> ...]
    let items: [(CGImage, String)] = stride(from: 3, to: args.count, by: 2).map {
        (loadImage(args[$0]), args[$0 + 1])
    }
    let cols = 3, side: CGFloat = 240, gapX: CGFloat = 40, gapY: CGFloat = 76
    let rows = (items.count + cols - 1) / cols
    let W = CGFloat(cols) * side + CGFloat(cols + 1) * gapX
    let H = CGFloat(rows) * (side + gapY) + 80
    let ctx = newCanvas(Int(W), Int(H), fill: rgb(245, 245, 247))
    for (i, item) in items.enumerated() {
        let c = i % cols, r = i / cols
        let x = gapX + CGFloat(c) * (side + gapX)
        let top = 60 + CGFloat(r) * (side + gapY)
        let y = H - top - side
        drawMasked(ctx, item.0, in: CGRect(x: x, y: y, width: side, height: side))
        draw(text: item.1, in: ctx, x: x, y: y - 30, size: 19,
             color: rgb(60, 60, 67, 0.95))
    }
    savePNG(ctx, args[2])
case "closeup":
    closeup(args[2], out: args[3])
case "compare":
    compare(args[2], args[3], out: args[4])
case "measure":
    measure(args[2])
default:
    print("unknown command: \(args[1])")
    exit(1)
}
