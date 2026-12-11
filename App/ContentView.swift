import SwiftUI
import ReplayKit
import UserNotifications

struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 90, height: 90))
        picker.preferredExtension = "com.white66bl.aramatest.broadcast"
        picker.showsMicrophoneButton = false
        return picker
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct ContentView: View {
    @State private var izin = "Henüz istenmedi"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Arama Ses Testi").font(.largeTitle).bold()
                Text("Amaç: Discord aramasında karşı tarafın sesi bu uygulamaya ulaşıyor mu?")

                Text("1) Bildirim izni").font(.headline)
                Button("Bildirim izni iste") {
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert]) { ok, _ in
                        DispatchQueue.main.async { izin = ok ? "Verildi ✓" : "Verilmedi ✗" }
                    }
                }.buttonStyle(.borderedProminent)
                Text("Durum: \(izin)")

                Text("2) Yayını başlat").font(.headline)
                Text("Aşağıdaki yayın simgesine dokun, açılan listeden \"Arama Test Yayini\" seç ve \"Yayını Başlat\"a bas.")
                BroadcastPicker().frame(width: 90, height: 90)

                Text("3) Discord'a geç").font(.headline)
                Text("Bir arkadaşınla Discord'da sesli arama yap. O konuşurken 4 saniyede bir bildirim gelecek: \"Uygulama sesi: VAR\" ya da \"YOK\".")

                Text("4) Bitir").font(.headline)
                Text("Kontrol Merkezi'ndeki kırmızı kayıt düğmesine dokunup yayını durdur.")
            }
            .padding(20)
        }
    }
}
