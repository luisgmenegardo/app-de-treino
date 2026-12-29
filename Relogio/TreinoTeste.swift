import Foundation
import HealthKit

/// Treino mínimo da etapa 1: prova que a permissão do Saúde sobrevive à assinatura
/// e que os batimentos continuam chegando com a tela apagada.
@MainActor
final class TreinoTeste: NSObject, ObservableObject {
    enum Fase { case parado, iniciando, ativo, salvando, concluido }

    @Published private(set) var fase = Fase.parado
    @Published private(set) var bpm: Int?
    @Published private(set) var calorias = 0
    @Published private(set) var leituras = 0
    /// Maior espera entre duas leituras. Se ficar em poucos segundos com o pulso
    /// abaixado, a medição não parou com a tela apagada.
    @Published private(set) var maiorIntervalo: TimeInterval = 0
    @Published private(set) var inicio: Date?
    @Published private(set) var erro: String?
    /// Gravado no relógio para conferir se os dados sobrevivem à reinstalação.
    @Published private(set) var testesConcluidos = UserDefaults.standard.integer(forKey: "testesConcluidos")

    private let saude = HKHealthStore()
    private var sessao: HKWorkoutSession?
    private var construtor: HKLiveWorkoutBuilder?
    private var ultimaLeitura: Date?

    private static let batimentos = HKQuantityType(.heartRate)
    private static let energia = HKQuantityType(.activeEnergyBurned)

    func iniciar() async {
        guard fase == .parado || fase == .concluido else { return }
        fase = .iniciando
        erro = nil
        bpm = nil
        calorias = 0
        leituras = 0
        maiorIntervalo = 0
        ultimaLeitura = nil
        inicio = nil

        do {
            try await saude.requestAuthorization(
                toShare: [.workoutType(), Self.energia],
                read: [Self.batimentos, Self.energia, .workoutType()]
            )
            guard saude.authorizationStatus(for: .workoutType()) == .sharingAuthorized else {
                falhar("Sem permissão para gravar treinos. Libere em Ajustes > Saúde > Apps no relógio.")
                return
            }

            let configuracao = HKWorkoutConfiguration()
            configuracao.activityType = .traditionalStrengthTraining
            configuracao.locationType = .indoor

            let sessao = try HKWorkoutSession(healthStore: saude, configuration: configuracao)
            let construtor = sessao.associatedWorkoutBuilder()
            construtor.dataSource = HKLiveWorkoutDataSource(
                healthStore: saude, workoutConfiguration: configuracao)
            sessao.delegate = self
            construtor.delegate = self
            self.sessao = sessao
            self.construtor = construtor

            let agora = Date()
            sessao.startActivity(with: agora)
            try await construtor.beginCollection(at: agora)
            // A sessão pode ter falhado enquanto a coleta começava.
            guard fase == .iniciando else { return }
            inicio = agora
            fase = .ativo
        } catch {
            falhar(Self.descrever(error))
        }
    }

    func terminar() async {
        guard fase == .ativo, let sessao, let construtor else { return }
        fase = .salvando
        let fim = Date()
        registrarIntervalo(ate: fim)
        sessao.end()
        do {
            try await construtor.endCollection(at: fim)
            guard try await construtor.finishWorkout() != nil else {
                falhar("O Saúde não confirmou a gravação do treino.")
                return
            }
            testesConcluidos += 1
            UserDefaults.standard.set(testesConcluidos, forKey: "testesConcluidos")
            fase = .concluido
        } catch {
            falhar(Self.descrever(error))
        }
        self.sessao = nil
        self.construtor = nil
    }

    private func falhar(_ mensagem: String) {
        sessao?.end()
        sessao = nil
        construtor = nil
        erro = mensagem
        fase = .parado
    }

    private func registrarIntervalo(ate data: Date) {
        if let anterior = ultimaLeitura ?? inicio {
            maiorIntervalo = max(maiorIntervalo, data.timeIntervalSince(anterior))
        }
    }

    private func receber(bpm novo: Int?, calorias novas: Int?) {
        if let novo {
            let agora = Date()
            registrarIntervalo(ate: agora)
            ultimaLeitura = agora
            leituras += 1
            bpm = novo
        }
        if let novas { calorias = novas }
    }

    nonisolated private static func descrever(_ error: Error) -> String {
        let ns = error as NSError
        return "\(ns.localizedDescription) (\(ns.domain) \(ns.code))"
    }
}

extension TreinoTeste: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilder(
        _ construtor: HKLiveWorkoutBuilder, didCollectDataOf tipos: Set<HKSampleType>
    ) {
        var bpm: Int?
        var calorias: Int?
        if tipos.contains(HKQuantityType(.heartRate)),
            let valor = construtor.statistics(for: HKQuantityType(.heartRate))?.mostRecentQuantity()
        {
            bpm = Int(valor.doubleValue(for: .count().unitDivided(by: .minute())).rounded())
        }
        if tipos.contains(HKQuantityType(.activeEnergyBurned)),
            let valor = construtor.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()
        {
            calorias = Int(valor.doubleValue(for: .kilocalorie()).rounded())
        }
        Task { @MainActor [bpm, calorias] in self.receber(bpm: bpm, calorias: calorias) }
    }

    nonisolated func workoutBuilderDidCollectEvent(_ construtor: HKLiveWorkoutBuilder) {}
}

extension TreinoTeste: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ sessao: HKWorkoutSession, didChangeTo novo: HKWorkoutSessionState,
        from antigo: HKWorkoutSessionState, date: Date
    ) {}

    nonisolated func workoutSession(_ sessao: HKWorkoutSession, didFailWithError error: Error) {
        let mensagem = Self.descrever(error)
        Task { @MainActor in self.falhar(mensagem) }
    }
}
