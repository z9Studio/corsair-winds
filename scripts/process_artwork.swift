#!/usr/bin/env swift
import AppKit
import CoreImage
import Foundation
import Vision

let args = CommandLine.arguments
guard args.count >= 4 else {
    fputs("Usage: process_artwork.swift <mode:resize|cutout|iconset> <input> <output> [maxWidth] [maxHeight]\n", stderr)
    exit(1)
}

let mode = args[1]
let inputURL = URL(fileURLWithPath: args[2])
let outputURL = URL(fileURLWithPath: args[3])
let targetW = args.count >= 5 ? Int(args[4]) ?? 512 : 512
let targetH = args.count >= 6 ? Int(args[5]) ?? targetW : targetW

func loadCGImage(from url: URL) -> CGImage {
    guard let img = NSImage(contentsOf: url),
          let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fputs("Failed to load image: \(url.path)\n", stderr)
        exit(2)
    }
    return cg
}

func savePNG(_ cgImage: CGImage, to url: URL) {
    let rep = NSBitmapImageRep(cgImage: cgImage)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        fputs("Failed to encode PNG: \(url.path)\n", stderr)
        exit(3)
    }
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    do {
        try data.write(to: url)
    } catch {
        fputs("Failed to write PNG: \(error)\n", stderr)
        exit(4)
    }
}

func resizeAspectFit(_ cg: CGImage, maxW: Int, maxH: Int) -> CGImage {
    let scale = min(Double(maxW) / Double(cg.width), Double(maxH) / Double(cg.height), 1.0)
    let newW = max(1, Int((Double(cg.width) * scale).rounded()))
    let newH = max(1, Int((Double(cg.height) * scale).rounded()))
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil, width: newW, height: newH, bitsPerComponent: 8, bytesPerRow: 0,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { exit(5) }
    ctx.interpolationQuality = .high
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: newW, height: newH))
    guard let out = ctx.makeImage() else { exit(6) }
    return out
}

func resizeExact(_ cg: CGImage, width: Int, height: Int) -> CGImage {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { exit(5) }
    ctx.interpolationQuality = .high
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    guard let out = ctx.makeImage() else { exit(6) }
    return out
}

func trimTransparent(_ cg: CGImage, padding: Int = 8) -> CGImage {
    let w = cg.width, h = cg.height
    let bpp = 4
    let bpr = w * bpp
    var pixels = [UInt8](repeating: 0, count: h * bpr)
    guard let ctx = CGContext(
        data: &pixels, width: w, height: h, bitsPerComponent: 8, bytesPerRow: bpr,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return cg }
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
    var minX = w, minY = h, maxX = 0, maxY = 0
    for y in 0..<h {
        let row = y * bpr
        for x in 0..<w {
            if pixels[row + x * 4 + 3] > 16 {
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
            }
        }
    }
    guard maxX > minX, maxY > minY else { return cg }
    let crop = CGRect(
        x: max(0, minX - padding),
        y: max(0, minY - padding),
        width: min(w, maxX + padding) - max(0, minX - padding),
        height: min(h, maxY + padding) - max(0, minY - padding)
    )
    return cg.cropping(to: crop) ?? cg
}

func removeBackgroundVision(_ cg: CGImage) -> CGImage {
    let handler = VNImageRequestHandler(cgImage: cg, options: [:])
    let request = VNGenerateForegroundInstanceMaskRequest()
    do {
        try handler.perform([request])
        guard let result = request.results?.first else {
            fputs("Vision returned no foreground mask; falling back to original.\n", stderr)
            return cg
        }
        let buffer = try result.generateMaskedImage(
            ofInstances: result.allInstances,
            from: handler,
            croppedToInstancesExtent: true
        )
        let ciImage = CIImage(cvPixelBuffer: buffer)
        let ciContext = CIContext()
        guard let masked = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return cg }
        return trimTransparent(masked, padding: 12)
    } catch {
        fputs("Vision mask failed: \(error)\n", stderr)
        return cg
    }
}

let source = loadCGImage(from: inputURL)
switch mode {
case "resize":
    savePNG(resizeAspectFit(source, maxW: targetW, maxH: targetH), to: outputURL)
case "cutout":
    let cut = removeBackgroundVision(source)
    savePNG(resizeAspectFit(cut, maxW: targetW, maxH: targetH), to: outputURL)
case "iconset":
    try? FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)
    let sizes = [
        ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024)
    ]
    for (name, dim) in sizes {
        savePNG(resizeExact(source, width: dim, height: dim), to: outputURL.appendingPathComponent(name))
    }
default:
    fputs("Unknown mode: \(mode)\n", stderr)
    exit(1)
}
