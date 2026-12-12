# MUSIX iOS

App iOS fino (Swift, SwiftUI, iOS 15+) que mostra o cliente web do servidor MUSIX num `WKWebView`. Plano e decisões: cérebro, `projetos/musix-app-ios.md`. Irmão do `musix-android`, que é a referência de comportamento.

## Mapa rápido
- Preciso de... → Comece por
- Escolha de endereço → `Sources/ConnectionRules.swift` (regras puras, com teste) e `Sources/ConnectionManager.swift`
- WebView, cookies, links → `Sources/WebView.swift`
- Ajustes → `Sources/SettingsView.swift`
- Tela "sem servidor" com o mini-jogo (igual no desktop e Android) → `Sources/Resources/offline.html` e `Sources/OfflineView.swift`
- Versão → `project.yml` (`MARKETING_VERSION`, fonte única) e `CHANGELOG.md`
- Build, IPA, Release e `source.json` do SideStore → `.github/workflows/build.yml`

## Convenções
- **Nunca colocar endereço de servidor (casa ou VPN) no código, nos testes, no IPA ou em PR.** Eles são digitados nos ajustes e ficam só no aparelho. Nos testes use endereços de documentação (`192.0.2.x`, `example`).
- Não há Mac aqui: o código só compila no CI (macOS). Rode o workflow no PR antes de mergear.
- O projeto Xcode não vai para o git (XcodeGen). Mude `project.yml`.
- Branch + PR; nunca push em `main`. Toda mudança no contrato com o cliente web atualiza `projetos/musix-paridade.md` no cérebro.
- Toda entrega publicada sobe `MARKETING_VERSION` (o CI recusa versão menor que a última) e ganha seção no `CHANGELOG.md`.
- PRs e issues só neste repositório (`gh ... --repo app-musix/musix-ios`).
- O iOS não permite ligar VPN nem Bluetooth por app: não tentar.
