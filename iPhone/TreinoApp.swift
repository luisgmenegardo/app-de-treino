import SwiftUI

@main
struct TreinoApp: App {
    var body: some Scene {
        WindowGroup { InicioView() }
    }
}

/// O teste da etapa 1 acontece no relógio. Este app só existe para levá-lo até lá.
struct InicioView: View {
    private let fundo = Color(red: 0x0C / 255, green: 0x0D / 255, blue: 0x10 / 255)
    private let texto = Color(red: 0xF5 / 255, green: 0xF7 / 255, blue: 0xF2 / 255)
    private let texto2 = Color(red: 0xA3 / 255, green: 0xA9 / 255, blue: 0xA0 / 255)
    private let verde = Color(red: 0xC8 / 255, green: 0xF7 / 255, blue: 0x51 / 255)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "applewatch")
                .font(.largeTitle)
                .foregroundStyle(verde)
                .accessibilityHidden(true)
            Text("Abra o Treino no relógio").font(.title.bold())
            Text("Este teste mede os batimentos pelo Apple Watch. No iPhone não há nada para tocar.")
                .foregroundStyle(texto2)
        }
        .foregroundStyle(texto)
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(fundo)
        .preferredColorScheme(.dark)
    }
}
