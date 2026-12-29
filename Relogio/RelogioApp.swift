import SwiftUI

@main
struct RelogioApp: App {
    @StateObject private var treino = TreinoTeste()

    var body: some Scene {
        WindowGroup {
            TesteView().environmentObject(treino)
        }
    }
}

extension Color {
    static let accent = Color(red: 0xC8 / 255, green: 0xF7 / 255, blue: 0x51 / 255)
    static let onAccent = Color(red: 0x10 / 255, green: 0x13 / 255, blue: 0x0A / 255)
    static let text2 = Color(red: 0xA3 / 255, green: 0xA9 / 255, blue: 0xA0 / 255)
    static let warning = Color(red: 0xFF / 255, green: 0xC8 / 255, blue: 0x57 / 255)
}
