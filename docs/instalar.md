# Instalar o MUSIX no iPhone (SideStore, Apple ID gratuito)

Uma vez só, com o iPhone ligado no PC por cabo. Depois disso tudo acontece no próprio iPhone.
Os passos do SideStore mudam com as versões do iOS: em caso de dúvida, siga a documentação oficial (<https://docs.sidestore.io>) e o iloader (<https://github.com/nab138/iloader>).

## 1. Preparar
- iPhone com iOS 15 ou mais novo (o MUSIX exige; o SideStore também).
- No iPhone, instale o **LocalDevVPN** pela App Store.
- No PC (Windows), instale o **iTunes** (da Apple, não da Microsoft Store) e o **iloader** (só pelo GitHub oficial ou iloader.app).
- No iOS 16 ou mais novo: Ajustes > Privacidade e Segurança > **Modo de Desenvolvedor** (o iPhone reinicia). Pode aparecer só depois do passo 2.

## 2. Instalar o SideStore
1. Ligue o iPhone no PC por cabo, desbloqueie e toque em "Confiar".
2. Abra o iloader, entre com o seu Apple ID gratuito e instale o **SideStore**. O próprio iloader gera e importa o **arquivo de pareamento**.
3. No iPhone: Ajustes > Geral > VPN e Gerenciamento de Dispositivo > toque no seu Apple ID > **Confiar**.

## 3. Instalar o MUSIX
1. Ligue o **LocalDevVPN** (ele precisa estar ligado sempre que o SideStore instala ou renova apps).
2. No SideStore, aba Fontes (Sources), adicione:
   `https://github.com/app-musix/musix-ios/releases/latest/download/source.json`
3. Instale o MUSIX pela fonte. Versões novas aparecem ali para atualizar.
4. Abra o MUSIX, digite o endereço de casa e o da VPN. Ficam só no aparelho.

## 4. Tailscale (para funcionar fora de casa)
No app do Tailscale, ligue o **VPN On Demand** com o Wi-Fi de casa como exceção: desliga em casa, liga fora. O MUSIX testa os dois endereços e usa o que responde.

## 5. Renovar a cada 7 dias (automático)
Com Apple ID gratuito a assinatura vence em 7 dias. Para renovar sozinho, crie uma automação no app **Atalhos** (por exemplo, todo dia às 3h, ou ao chegar em casa):
1. LocalDevVPN: conectar.
2. SideStore: **Atualizar todos os apps** (Refresh All Apps).
3. LocalDevVPN: desconectar.

Em casa o Tailscale fica desligado (On Demand), então não briga com o LocalDevVPN (o iOS só aceita uma VPN por vez). Se a automação falhar, abra o SideStore em casa e toque em "Atualizar todos". Se o app vencer, ele não abre até renovar, mas nada se perde.
