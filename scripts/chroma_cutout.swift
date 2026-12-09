#!/usr/bin/env swift
import AppKit
import Foundation

let args = CommandLine.arguments
guard args.count >= 4 else {
    fputs("Usage: chroma_cutout <chromakey|proof> <input...> <output> [maxDim]\n", stderr)
    exit(1)
}

func loadCG(_ path: String) -> CGImage {
    guard let img = NSImage(contentsOfFile: path),
          let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fputs("Cannot load \(path)\n", stderr)
        exit(2)
    }
    return cg
}

func savePNG(_ cg: CGImage, to path: String) {
    let rep = NSBitmapImageRep(cgImage: cg)
    guard let data = rep.representation(using: .png, properties: [:]) else { exit(3) }
    try? FileManager.default.createDirectory(at: URL(fileURLWithPath: path).deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: URL(fileURLWithPath: path))
}

func chromaKeyGreen(_ cg: CGImage, maxDim: Int) -> CGImage {
    let w = cg.width, h = cg.height
    let bpr = w * 4
    var px = [UInt8](repeating: 0, count: h * bpr)
    guard let ctx = CGContext(
        data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { exit(4) }
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))

    var alphaMap = [Float](repeating: 1.0, count: w * h)
    var out = [UInt8](repeating: 0, count: h * bpr)

    // Pass 1: Compute per-pixel chroma-green excess alpha matte
    let lowCut: Float = 0.045
    let highCut: Float = 0.20
    for i in 0..<(w * h) {
        let p = i * 4
        let r = Float(px[p]) / 255.0
        let g = Float(px[p + 1]) / 255.0
        let b = Float(px[p + 2]) / 255.0
        let maxRB = max(r, b)
        let excess = g - maxRB

        let a: Float
        if excess >= highCut {
            a = 0.0
        } else if excess <= lowCut {
            a = 1.0
        } else {
            let t = (highCut - excess) / (highCut - lowCut)
            a = t * t * (3.0 - 2.0 * t) // smoothstep
        }
        alphaMap[i] = a
    }

    // Pass 2: Slight 1px edge choke + aggressive green spill suppression for zero halo on black
    for y in 0..<h {
        for x in 0..<w {
            let i = y * w + x
            var a = alphaMap[i]
            if a <= 0.02 { continue }

            // Check 4-neighbors to detect silhouette boundary pixels
            var minNeighborA: Float = a
            if x > 0 { minNeighborA = min(minNeighborA, alphaMap[i - 1]) }
            if x + 1 < w { minNeighborA = min(minNeighborA, alphaMap[i + 1]) }
            if y > 0 { minNeighborA = min(minNeighborA, alphaMap[i - w]) }
            if y + 1 < h { minNeighborA = min(minNeighborA, alphaMap[i + w]) }

            let p = i * 4
            var r = Float(px[p]) / 255.0
            var g = Float(px[p + 1]) / 255.0
            var b = Float(px[p + 2]) / 255.0
            let maxRB = max(r, b)

            // Green despill: clamp green so zero neon green tint survives anywhere
            if g > maxRB {
                let spill = g - maxRB
                g = maxRB * 0.98
                // Darken edge pixels slightly when removing green fringe
                if minNeighborA < 0.5 {
                    let damp = max(0.35, 1.0 - spill * 2.2)
                    r *= damp; g *= damp; b *= damp
                    a *= max(0.0, (a - 0.15) / 0.85)
                }
            } else if minNeighborA < 0.05 && a < 0.85 {
                // Soften outer anti-aliased edge cleanly
                a *= 0.72
            }

            // Premultiply RGB by final alpha for CGContext premultipliedLast
            out[p] = UInt8(max(0, min(255, Int((r * a * 255.0).rounded()))))
            out[p + 1] = UInt8(max(0, min(255, Int((g * a * 255.0).rounded()))))
            out[p + 2] = UInt8(max(0, min(255, Int((b * a * 255.0).rounded()))))
            out[p + 3] = UInt8(max(0, min(255, Int((a * 255.0).rounded()))))
        }
    }

    // Trim transparent bounding box with clean padding
    var minX = w, minY = h, maxX = 0, maxY = 0
    for y in 0..<h {
        for x in 0..<w {
            if out[(y * w + x) * 4 + 3] > 20 {
                if x < minX { minX = x }; if x > maxX { maxX = x }
                if y < minY { minY = y }; if y > maxY { maxY = y }
            }
        }
    }

    guard let outCtx = CGContext(
        data: &out, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ), let fullImg = outCtx.makeImage() else { exit(5) }

    let pad = 10
    let cropped: CGImage
    if maxX > minX && maxY > minY {
        let rx = max(0, minX - pad), ry = max(0, minY - pad)
        let rw = min(w, maxX + pad) - rx, rh = min(h, maxY + pad) - ry
        cropped = fullImg.cropping(to: CGRect(x: rx, y: ry, width: rw, height: rh)) ?? fullImg
    } else {
        cropped = fullImg
    }

    let scale = min(Double(maxDim) / Double(cropped.width), Double(maxDim) / Double(cropped.height), 1.0)
    let nw = max(1, Int((Double(cropped.width) * scale).rounded()))
    let nh = max(1, Int((Double(cropped.height) * scale).rounded()))
    guard let resCtx = CGContext(
        data: nil, width: nw, height: nh, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { exit(6) }
    resCtx.interpolationQuality = .high
    resCtx.draw(cropped, in: CGRect(x: 0, y: 0, width: nw, height: nh))
    return resCtx.makeImage()!
}

func makeBlackProofSheet(inputs: [String], output: String) {
    let cols = min(4, max(1, inputs.count))
    let rows = (inputs.count + cols - 1) / cols
    let cell = 360
    let W = cols * cell, H = rows * cell
    guard let ctx = CGContext(
        data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { exit(7) }
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    ctx.interpolationQuality = .high

    for (idx, path) in inputs.enumerated() {
        let img = loadCG(path)
        let c = idx % cols
        let r = rows - 1 - (idx / cols)
        let pad: CGFloat = 18
        let box = CGFloat(cell) - pad * 2
        let sc = min(box / CGFloat(img.width), box / CGFloat(img.height))
        let dw = CGFloat(img.width) * sc, dh = CGFloat(img.height) * sc
        let rect = CGRect(x: CGFloat(c * cell) + (CGFloat(cell) - dw) / 2, y: CGFloat(r * cell) + (CGFloat(cell) - dh) / 2, width: dw, height: dh)
        ctx.draw(img, in: rect)
    }
    savePNG(ctx.makeImage()!, to: output)
}

if args[1] == "chromakey" {
    let maxDim = args.count >= 5 ? (Int(args[4]) ?? 640) : 640
    savePNG(chromaKeyGreen(loadCG(args[2]), maxDim: maxDim), to: args[3])
} else if args[1] == "proof" {
    let output = args.last!
    let inputs = Array(args[2..<(args.count - 1)])
    makeBlackProofSheet(inputs: inputs, output: output)
} else {
    fputs("Unknown mode\n", stderr)
    exit(1)
}
