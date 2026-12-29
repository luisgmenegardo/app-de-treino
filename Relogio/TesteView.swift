import SwiftUI

struct TesteView: View {
    @EnvironmentObject private var treino: TreinoTeste

    var body: some View {
        switch treino.fase {
        case .parado: inicio
        case .iniciando: ProgressView("Iniciando")
        case .ativo: ativo
        case .salvando: ProgressView("Salvando")
        case .concluido: resumo
        }
    }

    private var inicio: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Teste de batimentos").font(.headline)
                if let erro = treino.erro {
                    Label(erro, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.warning)
                }
                botaoIniciar("Iniciar treino")
                Text("Testes concluídos: \(treino.testesConcluidos)")
                    .font(.caption)
                    .foregroundStyle(Color.text2)
            }
        }
    }

    private var ativo: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(treino.bpm.map(String.init) ?? "--")
                        .font(.system(size: 56, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(Color.accent)
                    Text("bpm").font(.caption).foregroundStyle(Color.text2)
                }
                .accessibilityElement(children: .combine)
                if let inicio = treino.inicio {
                    Text(inicio, style: .timer).font(.headline).monospacedDigit()
                }
                Text("\(treino.calorias) kcal · \(treino.leituras) leituras")
                    .font(.caption)
                    .foregroundStyle(Color.text2)
                Button("Terminar") { Task { await treino.terminar() } }
            }
        }
    }

    private var resumo: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Label("Treino salvo", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(Color.accent)
                Text("Último: \(treino.bpm.map { "\($0) bpm" } ?? "sem leitura")")
                Text("Leituras: \(treino.leituras)")
                Text("Maior intervalo: \(Int(treino.maiorIntervalo.rounded())) s")
                Text("Testes concluídos: \(treino.testesConcluidos)")
                botaoIniciar("Testar de novo")
            }
            .font(.body)
        }
    }

    private func botaoIniciar(_ titulo: String) -> some View {
        Button(titulo) { Task { await treino.iniciar() } }
            .buttonStyle(.borderedProminent)
            .tint(.accent)
            .foregroundStyle(Color.onAccent)
    }
}
