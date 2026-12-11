# Histórico de versões

A versão fica em `project.yml` (`MARKETING_VERSION`), fonte única. Toda entrega publicada sobe a versão.

## 0.2.0 (2026-12-11)

- Os ajustes também aparecem dentro das configurações do MUSIX (aba "iPhone app"), pela ponte `window.webkit.messageHandlers.musix`. A tela nativa continua para a primeira configuração e quando o servidor não responde. Exige o servidor 3.42.0 ou mais novo para mostrar a aba.

## 0.1.0 (2026-12-11)

Primeira versão: casca do MUSIX para iPhone (iOS 15 ou mais novo), instalada pelo SideStore.

- Abre o cliente web do servidor em tela cheia, com som em segundo plano e com a tela bloqueada.
- Dois endereços digitados no aparelho (casa e VPN). O app testa os dois, usa o que responde e copia o login entre eles.
- A VPN fica por conta do VPN On Demand do Tailscale (o iOS não deixa um app ligar a VPN).
