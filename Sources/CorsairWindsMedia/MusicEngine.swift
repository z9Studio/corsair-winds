import AVFoundation
import Foundation

@MainActor
public final class MusicEngine {
    public static let shared = MusicEngine()

    public var isMusicMuted: Bool = false {
        didSet { updateMasterGain() }
    }

    private let volume: Float = 0.65

    private static let dlsSoundBankURL = URL(
        fileURLWithPath: "/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls"
    )

    private let engine = AVAudioEngine()
    private let musicMixer = AVAudioMixerNode()
    private let reverb = AVAudioUnitReverb()
    private var samplers: [OrchestralVoice: AVAudioUnitSampler] = [:]
    private var activeNotes: [(offStep: Int, voice: OrchestralVoice, midi: UInt8)] = []
    private var stepTimer: DispatchSourceTimer?
    private var currentScore: MusicScore?
    private var currentTrack: MusicTrack?
    private var currentStep: Int = 0
    private var isEngineReady = false
    private var hasSoundBank = false
    private var loadedPrograms: [OrchestralVoice: UInt8] = [:]

    private init() {
        setupAudioGraph()
    }

    public func play(track: MusicTrack) {
        if currentTrack == track, stepTimer != nil { return }
        guard isEngineReady, hasSoundBank else { return }
        if !engine.isRunning {
            try? engine.start()
        }

        stopAllVoices()
        currentTrack = track
        let score = MusicScores.score(for: track)
        currentScore = score
        currentStep = 0
        loadPrograms(score.programs)
        startStepSequencer(bpm: score.bpm)
    }

    private func setupAudioGraph() {
        hasSoundBank = FileManager.default.fileExists(atPath: Self.dlsSoundBankURL.path)
        guard hasSoundBank else { return }

        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = 26
        engine.attach(musicMixer)
        engine.attach(reverb)

        for voice in OrchestralVoice.allCases {
            let sampler = AVAudioUnitSampler()
            engine.attach(sampler)
            engine.connect(sampler, to: musicMixer, format: nil)
            samplers[voice] = sampler
        }
        engine.connect(musicMixer, to: reverb, format: nil)
        engine.connect(reverb, to: engine.mainMixerNode, format: nil)
        updateMasterGain()

        do {
            try engine.start()
            isEngineReady = true
        } catch {
            isEngineReady = false
        }
    }

    private func loadPrograms(_ set: TrackProgramSet) {
        for voice in OrchestralVoice.allCases {
            guard let sampler = samplers[voice],
                  let program = set.programs[voice] else { continue }
            // Loading a DLS instrument blocks the main thread, so skip voices that already hold this program.
            if loadedPrograms[voice] == program {
                sampler.volume = set.volumes[voice] ?? 0.6
                continue
            }
            do {
                try sampler.loadSoundBankInstrument(
                    at: Self.dlsSoundBankURL,
                    program: program,
                    bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                    bankLSB: UInt8(kAUSampler_DefaultBankLSB)
                )
                loadedPrograms[voice] = program
                sampler.volume = set.volumes[voice] ?? 0.6
            } catch {
                // Keep previous instrument if loading fails.
            }
        }
    }

    private func startStepSequencer(bpm: Double) {
        stepTimer?.cancel()
        let stepSeconds = (60.0 / bpm) / 2.0
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: stepSeconds, leeway: .milliseconds(4))
        timer.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.advanceStep()
            }
        }
        stepTimer = timer
        timer.resume()
    }

    private func advanceStep() {
        guard let score = currentScore else { return }

        // Release notes whose duration finished on this step
        var remaining: [(offStep: Int, voice: OrchestralVoice, midi: UInt8)] = []
        for active in activeNotes {
            if active.offStep == currentStep {
                samplers[active.voice]?.stopNote(active.midi, onChannel: 0)
            } else {
                remaining.append(active)
            }
        }
        activeNotes = remaining

        // Trigger scheduled notes with subtle velocity humanization
        if let events = score.eventsByStep[currentStep] {
            for ev in events {
                // Replace any overlapping active note on the same voice/pitch so an older note-off cannot clip the new note
                activeNotes.removeAll { $0.voice == ev.voice && $0.midi == ev.midi }
                let jitter = Int.random(in: -5...5)
                let vel = UInt8(max(20, min(122, Int(ev.velocity) + jitter)))
                samplers[ev.voice]?.startNote(ev.midi, withVelocity: vel, onChannel: 0)
                let offStep = (currentStep + max(1, ev.duration)) % score.totalSteps
                activeNotes.append((offStep: offStep, voice: ev.voice, midi: ev.midi))
            }
        }

        currentStep = (currentStep + 1) % score.totalSteps
    }

    private func stopAllVoices() {
        for active in activeNotes {
            samplers[active.voice]?.stopNote(active.midi, onChannel: 0)
        }
        activeNotes.removeAll()
        for sampler in samplers.values {
            for note: UInt8 in 24...108 {
                sampler.stopNote(note, onChannel: 0)
            }
        }
    }

    private func updateMasterGain() {
        musicMixer.outputVolume = isMusicMuted ? 0.0 : volume
    }
}
