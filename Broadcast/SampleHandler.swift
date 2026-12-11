import ReplayKit
import UserNotifications
import CoreMedia
import AudioToolbox

class SampleHandler: RPBroadcastSampleHandler {
    private var appSum = 0.0, appCount = 0
    private var micSum = 0.0, micCount = 0
    private var lastReport = Date()
    private var reports = 0

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        send("Test başladı", "Şimdi Discord'a geçip aramada konuşturun.")
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        switch sampleBufferType {
        case .audioApp:
            if let e = energy(sampleBuffer) { appSum += e.sum; appCount += e.count }
        case .audioMic:
            if let e = energy(sampleBuffer) { micSum += e.sum; micCount += e.count }
        default:
            return
        }
        if Date().timeIntervalSince(lastReport) >= 4 {
            report()
        }
    }

    private func level(_ sum: Double, _ count: Int) -> (text: String, heard: Bool) {
        guard count > 0 else { return ("hiç parça gelmedi", false) }
        let rms = (sum / Double(count)).squareRoot()
        let db = 20 * log10(max(rms, 0.000_001))
        return (String(format: "%.0f dB", db), rms > 0.003)
    }

    private func report() {
        reports += 1
        let app = level(appSum, appCount)
        let mic = level(micSum, micCount)
        let verdict = app.heard ? "VAR" : "YOK"
        send("Uygulama sesi: \(verdict)",
             "Uygulama: \(app.text). Mikrofon: \(mic.text).")
        appSum = 0; appCount = 0; micSum = 0; micCount = 0
        lastReport = Date()
    }

    private func energy(_ buffer: CMSampleBuffer) -> (sum: Double, count: Int)? {
        guard let format = CMSampleBufferGetFormatDescription(buffer),
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee,
              let block = CMSampleBufferGetDataBuffer(buffer) else { return nil }
        var length = 0
        var pointer: UnsafeMutablePointer<Int8>?
        guard CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: nil,
                                          totalLengthOut: &length, dataPointerOut: &pointer) == kCMBlockBufferNoErr,
              let base = pointer else { return nil }
        let isFloat = (asbd.mFormatFlags & kAudioFormatFlagIsFloat) != 0
        var sum = 0.0
        if isFloat && asbd.mBitsPerChannel == 32 {
            let n = length / 4
            let p = UnsafeRawPointer(base).bindMemory(to: Float.self, capacity: n)
            for i in 0..<n { let v = Double(p[i]); sum += v * v }
            return (sum, n)
        } else if asbd.mBitsPerChannel == 16 {
            let n = length / 2
            let p = UnsafeRawPointer(base).bindMemory(to: Int16.self, capacity: n)
            for i in 0..<n { let v = Double(p[i]) / 32768.0; sum += v * v }
            return (sum, n)
        }
        return nil
    }

    private func send(_ title: String, _ body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        let request = UNNotificationRequest(identifier: "arama-test-\(reports)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
