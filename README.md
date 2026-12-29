# app-de-treino

App pessoal de musculação para iPhone e Apple Watch.

**Etapa atual: teste mínimo.** O app do relógio inicia um treino de força e mostra a
frequência cardíaca ao vivo. As próximas etapas só começam se isso funcionar em aparelho real.

| Pasta | Conteúdo |
|---|---|
| `Relogio/` | App do Apple Watch (watchOS 10 ou mais recente) |
| `iPhone/` | App do iPhone, que leva o do relógio (iOS 17 ou mais recente) |
| `project.yml` | Projeto do Xcode, gerado pelo [XcodeGen](https://github.com/yonaskolb/XcodeGen) |
| `watchbridge/` | Correção para o [WatchBridge](https://github.com/AdminZachary/WatchBridge) pedir a permissão do HealthKit |

O GitHub Actions compila os dois lados: `Compilar app` gera o `Treino.ipa` sem assinatura e
`Compilar WatchBridge corrigido` gera o `WatchBridge.exe`.

O WatchBridge é um projeto independente, sob licença MIT, derivado do
[iLoader](https://github.com/nab138/iloader). Esta versão modificada não é oficial.

Repositório público: não colocar aqui Apple ID, senhas, dados de treino ou de saúde.
