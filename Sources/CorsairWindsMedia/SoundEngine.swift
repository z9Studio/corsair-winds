import AVFoundation
import Foundation

public enum SoundEffect: Sendable {
    case coinTrade
    case cannonFire
    case cannonImpact
    case waterSplash
    case idolExplosion
    case shipBell
    case victoryFanfare
    case stormThunder
    case errorBuzz
}

@MainActor
public final class SoundEngine {
    public static let shared = SoundEngine()

    public var isMuted: Bool = false {
        didSet {
            ambientPlayer.volume = isMuted ? 0.0 : 0.055
            sfxPlayer.volume = isMuted ? 0.0 : 0.48
            typePlayer.volume = isMuted ? 0.0 : 0.095
        }
    }

    private let engine = AVAudioEngine()
    private let sfxPlayer = AVAudioPlayerNode()
    private let typePlayer = AVAudioPlayerNode()
    private let ambientPlayer = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var isStarted = false
    private var cachedBuffers: [SoundEffect: AVAudioPCMBuffer] = [:]
    private var typeTickBuffer: AVAudioPCMBuffer?

    private init() {
        self.format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        engine.attach(sfxPlayer)
        engine.attach(typePlayer)
        engine.attach(ambientPlayer)
        engine.connect(sfxPlayer, to: engine.mainMixerNode, format: format)
        engine.connect(typePlayer, to: engine.mainMixerNode, format: format)
        engine.connect(ambientPlayer, to: engine.mainMixerNode, format: format)
        sfxPlayer.volume = 0.48
        typePlayer.volume = 0.095
        ambientPlayer.volume = 0.055
    }

    public func startAmbientOcean() {
        guard !isStarted else { return }
        do {
            try engine.start()
            isStarted = true
            let waveBuffer = makeOceanWaveBuffer()
            ambientPlayer.scheduleBuffer(waveBuffer, at: nil, options: .loops)
            ambientPlayer.play()
        } catch {
            // Audio hardware unavailable (e.g., headless CI); fail silently.
        }
    }

    public func play(_ effect: SoundEffect) {
        guard !isMuted else { return }
        if !isStarted { startAmbientOcean() }
        guard isStarted else { return }
        let buffer = cachedBuffers[effect] ?? buildBuffer(for: effect)
        cachedBuffers[effect] = buffer
        sfxPlayer.scheduleBuffer(buffer, at: nil, options: [])
        if !sfxPlayer.isPlaying { sfxPlayer.play() }
    }

    /// Subtle crisp mechanical typewriter tick on a dedicated channel so rapid letters never queue behind SFX.
    public func playTypeTick() {
        guard !isMuted else { return }
        if !isStarted { startAmbientOcean() }
        guard isStarted else { return }
        let buffer = typeTickBuffer ?? makeTypeTickBuffer()
        typeTickBuffer = buffer
        typePlayer.scheduleBuffer(buffer, at: nil, options: [.interrupts])
        if !typePlayer.isPlaying { typePlayer.play() }
    }

    private func makeTypeTickBuffer() -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(44_100 * 0.014)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        guard let ch = buffer.floatChannelData?[0] else { return buffer }
        for i in 0..<Int(frames) {
            let t = Double(i) / 44_100.0
            let env = exp(-t * 280.0)
            let click = sin(2.0 * .pi * 940.0 * t) * 0.55 + sin(2.0 * .pi * 2180.0 * t) * 0.30 + Double.random(in: -0.15...0.15)
            ch[i] = Float(click * env * 0.65)
        }
        return buffer
    }

    private func buildBuffer(for effect: SoundEffect) -> AVAudioPCMBuffer {
        switch effect {
        case .coinTrade:
            return synthesizeArpeggio(notes: [1318.5, 1568.0, 2093.0], noteDuration: 0.055)
        case .cannonFire:
            return synthesizeBoom(startFreq: 120, endFreq: 32, duration: 0.48, noiseMix: 0.68)
        case .cannonImpact:
            return synthesizeBoom(startFreq: 185, endFreq: 46, duration: 0.36, noiseMix: 0.74)
        case .waterSplash:
            return synthesizeBoom(startFreq: 310, endFreq: 105, duration: 0.32, noiseMix: 0.88)
        case .idolExplosion:
            return synthesizeBoom(startFreq: 150, endFreq: 24, duration: 0.90, noiseMix: 0.80)
        case .shipBell:
            return synthesizeHarborBell()
        case .victoryFanfare:
            return synthesizeArpeggio(notes: [587.33, 739.99, 880.0, 1174.66], noteDuration: 0.13)
        case .stormThunder:
            return synthesizeBoom(startFreq: 95, endFreq: 24, duration: 1.0, noiseMix: 0.82)
        case .errorBuzz:
            return synthesizeChord(freqs: [185.0, 174.6], duration: 0.18, decay: 7.0, noiseMix: 0.05)
        }
    }

    private func makeOceanWaveBuffer() -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(44_100 * 4.0)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        guard let ch = buffer.floatChannelData?[0] else { return buffer }
        var lp: Float = 0
        for i in 0..<Int(frames) {
            let t = Float(i) / 44_100.0
            let swell = 0.45 + 0.40 * sin(2.0 * .pi * t / 4.0)
            let white = Float.random(in: -1...1)
            lp = lp * 0.965 + white * 0.035
            ch[i] = lp * swell * 0.65
        }
        return buffer
    }

    private func synthesizeBoom(startFreq: Double, endFreq: Double, duration: Double, noiseMix: Double) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(44_100 * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        guard let ch = buffer.floatChannelData?[0] else { return buffer }
        var phase = 0.0
        var lp: Double = 0
        for i in 0..<Int(frames) {
            let progress = Double(i) / Double(frames)
            let freq = startFreq + (endFreq - startFreq) * progress
            phase += 2.0 * .pi * freq / 44_100.0
            let env = exp(-progress * 5.2)
            let white = Double.random(in: -1...1)
            lp = lp * 0.84 + white * 0.16
            let sample = (sin(phase) * (1.0 - noiseMix) + lp * noiseMix * 2.2) * env
            ch[i] = Float(max(-0.95, min(0.95, sample)))
        }
        return buffer
    }

    private func synthesizeChord(freqs: [Double], duration: Double, decay: Double, noiseMix: Double) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(44_100 * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        guard let ch = buffer.floatChannelData?[0] else { return buffer }
        for i in 0..<Int(frames) {
            let t = Double(i) / 44_100.0
            let env = exp(-t * decay)
            var tone = 0.0
            for f in freqs { tone += sin(2.0 * .pi * f * t) }
            tone /= Double(max(1, freqs.count))
            let sample = (tone * (1.0 - noiseMix) + Double.random(in: -1...1) * noiseMix) * env * 0.75
            ch[i] = Float(sample)
        }
        return buffer
    }

    private func synthesizeArpeggio(notes: [Double], noteDuration: Double) -> AVAudioPCMBuffer {
        let totalDur = Double(notes.count) * noteDuration + 0.25
        let frames = AVAudioFrameCount(44_100 * totalDur)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        guard let ch = buffer.floatChannelData?[0] else { return buffer }
        for i in 0..<Int(frames) {
            let t = Double(i) / 44_100.0
            let idx = min(notes.count - 1, Int(t / noteDuration))
            let localT = t - Double(idx) * noteDuration
            let env = exp(-localT * 5.5)
            let freq = notes[idx]
            let sample = (sin(2.0 * .pi * freq * t) * 0.65 + sin(4.0 * .pi * freq * t) * 0.25) * env * 0.7
            ch[i] = Float(sample)
        }
        return buffer
    }

    /// Authentic double-strike brass ship's watch bell ("Ding-Ding!") rung when mooring at a new harbor.
    private func synthesizeHarborBell() -> AVAudioPCMBuffer {
        let duration = 1.45
        let frames = AVAudioFrameCount(44_100 * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        guard let ch = buffer.floatChannelData?[0] else { return buffer }

        let base = 1046.5 // C6 resonant bronze bell fundamental
        let partials: [(mult: Double, amp: Double, decay: Double)] = [
            (0.50, 0.24, 2.2),  // warm bronze hum octave
            (1.00, 0.52, 2.8),  // prime strike tone
            (1.20, 0.30, 3.6),  // minor-third bell tierce
            (2.00, 0.28, 4.8),  // bright octave shimmer
            (2.42, 0.18, 6.5),  // metallic bronze overtone
            (3.01, 0.12, 8.5)   // crisp clapper ring
        ]
        let strikes = [0.0, 0.23]

        for i in 0..<Int(frames) {
            let t = Double(i) / 44_100.0
            var sample = 0.0
            for strikeTime in strikes where t >= strikeTime {
                let lt = t - strikeTime
                for p in partials {
                    sample += sin(2.0 * .pi * (base * p.mult) * lt) * p.amp * exp(-lt * p.decay)
                }
                // Crisp brass clapper impact transient
                let clapper = sin(2.0 * .pi * 3650.0 * lt) * exp(-lt * 85.0) * 0.25
                sample += clapper
            }
            ch[i] = Float(max(-0.92, min(0.92, sample * 0.62)))
        }
        return buffer
    }
}
