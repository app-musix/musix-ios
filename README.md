# musix-ios

App do MUSIX para iPhone: mostra o cliente web do seu servidor MUSIX e escolhe sozinho entre o endereço de casa e o da VPN. Instala fora da App Store, pelo [SideStore](https://sidestore.io).

## Instalar
1. Instale o SideStore no iPhone (uma vez; passo a passo em [docs/instalar.md](docs/instalar.md)).
2. No SideStore, adicione a fonte `https://github.com/app-musix/musix-ios/releases/latest/download/source.json` e instale o MUSIX. Ou baixe o `.ipa` do [último Release](https://github.com/app-musix/musix-ios/releases/latest) e abra no SideStore.
3. Abra o MUSIX e digite o endereço de casa e o da VPN (Tailscale). Eles ficam só no aparelho.

Requer iOS 15 ou mais novo. Com Apple ID gratuito o SideStore precisa renovar a assinatura a cada 7 dias.

## VPN
O iOS não deixa um app ligar a VPN. No app do Tailscale, ligue o *VPN On Demand* (desligado no Wi-Fi de casa, ligado fora). O MUSIX testa os dois endereços e usa o que responde.

## Desenvolver
O projeto é gerado pelo [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`xcodegen generate`); o build acontece no GitHub Actions (macOS). Veja `CLAUDE.md`.
