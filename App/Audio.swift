import SwiftUI
import AVFoundation
import Speech

final class Voice: ObservableObject {
    @Published var heard = ""
    @Published var notice = ""
    @Published var busy = false
    private let speaker = AVSpeechSynthesizer()
    private let engine = AVAudioEngine()
    private let session = AVAudioSession.sharedInstance()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier:"de-DE"))
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var token = UUID()

    func clear() {
        token = UUID()
        speaker.stopSpeaking(at:.immediate)
        if request != nil {
            engine.stop()
            engine.inputNode.removeTap(onBus:0)
            request?.endAudio()
            request = nil
        }
        task?.cancel()
        task = nil
        try? session.setActive(false, options:.notifyOthersOnDeactivation)
        busy = false
        heard = ""
        notice = ""
    }
    func play(_ text: String) {
        clear()
        guard let voice = AVSpeechSynthesisVoice(language:"de-DE") else {
            notice = "Install a German system voice in Accessibility settings."
            return
        }
        do {
            try session.setCategory(.playback)
            try session.setActive(true)
            let line = AVSpeechUtterance(string:text)
            line.voice = voice
            line.rate = 0.43
            speaker.speak(line)
        } catch { notice = "Playback unavailable." }
    }
    func record() {
        clear()
        guard recognizer?.supportsOnDeviceRecognition == true else {
            notice = "Offline German recognition unavailable. Check installed German language support. No audio sent."
            return
        }
        busy = true
        let id = token
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                guard id == self.token else { return }
                guard status == .authorized else { self.denied(); return }
                AVAudioApplication.requestRecordPermission { ok in
                    DispatchQueue.main.async {
                        guard id == self.token else { return }
                        if ok { self.start(id) } else { self.denied() }
                    }
                }
            }
        }
    }
    private func denied() {
        clear()
        notice = "Enable microphone and speech recognition in Settings to practise speaking."
    }
    private func start(_ id: UUID) {
        guard let recognizer, recognizer.supportsOnDeviceRecognition else { denied(); return }
        do {
            try session.setCategory(.playAndRecord, mode:.measurement, options:.defaultToSpeaker)
            try session.setActive(true)
            let input = engine.inputNode
            let format = input.outputFormat(forBus:0)
            guard format.sampleRate > 0 && format.channelCount > 0 else {
                clear(); notice = "No microphone available."; return
            }
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.requiresOnDeviceRecognition = true
            req.shouldReportPartialResults = true
            request = req
            input.installTap(onBus:0, bufferSize:1024, format:format) { buffer,_ in req.append(buffer) }
            try engine.start()
            notice = "Listening… Tap Finish when done."
            task = recognizer.recognitionTask(with:req) { result,error in
                DispatchQueue.main.async {
                    guard self.token == id else { return }
                    if let result { self.heard = result.bestTranscription.formattedString }
                    if error != nil || result?.isFinal == true { self.finish() }
                }
            }
            DispatchQueue.main.asyncAfter(deadline:.now()+20) {
                if self.token == id { self.finish() }
            }
        } catch { clear(); notice = "Could not start microphone." }
    }
    func finish() {
        let last = heard
        clear()
        heard = last
        if last.isEmpty { notice = "No speech recognized. Try again." }
    }
}
