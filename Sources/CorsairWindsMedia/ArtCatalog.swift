import AppKit
import Foundation
import SpriteKit

public enum ArtCatalog {
    private static let resourceBundle: Bundle = {
        let bundleName = "CorsairWinds_CorsairWindsMedia.bundle"
        let candidates: [URL?] = [
            Bundle.main.resourceURL?.appendingPathComponent(bundleName),
            Bundle.main.bundleURL.appendingPathComponent(bundleName)
        ]
        for candidate in candidates.compactMap({ $0 }) {
            if let found = Bundle(url: candidate) {
                return found
            }
        }
        return Bundle.module
    }()

    public static func image(named key: String) -> NSImage? {
        if let url = resourceBundle.url(forResource: key, withExtension: "png", subdirectory: "Art"),
           let image = NSImage(contentsOf: url) {
            return image
        }
        if let url = resourceBundle.url(forResource: key, withExtension: "jpg", subdirectory: "Art"),
           let image = NSImage(contentsOf: url) {
            return image
        }
        return nil
    }

    public static func texture(named key: String) -> SKTexture? {
        guard let nsImage = image(named: key) else { return nil }
        let tex = SKTexture(image: nsImage)
        tex.filteringMode = .linear
        return tex
    }

    public static func hasArt(named key: String) -> Bool {
        resourceBundle.url(forResource: key, withExtension: "png", subdirectory: "Art") != nil
    }
}
