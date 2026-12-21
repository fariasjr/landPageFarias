# Domínio fariasjr.com.br — DNS e hospedagem (VPS + Caddy)

O site `https://fariasjr.com.br/` é estático e está publicado em uma **VPS**, servido por **Caddy** com HTTPS. O DNS fica no **Registro.br** e aponta para a VPS.

> **Atenção:** o site **não** é mais hospedado no GitHub Pages. Não use os IPs `185.199.108–111.153`, os IPv6 `2606:50c0:8000::153` etc. nem o `CNAME` para `fariasjr.github.io` em nenhuma configuração nova — isso derrubaria o site na VPS.

Este documento é só uma referência de operação. Ele fica em `tools/`, que não é publicado (responde 404 em produção).

## 1. DNS no Registro.br

1. Acesse https://registro.br e faça login.
2. Vá em **Meus domínios** → **fariasjr.com.br** → **DNS** → **Configurar endereçamento** (ou **Configurar zona DNS**).
3. Confirme os registros atuais antes de qualquer alteração:

| Tipo  | Nome | Valor |
|-------|------|-------|
| A     | @    | `<IP_DA_VPS>` (IPv4 atual da VPS) |
| A     | www  | `<IP_DA_VPS>` (ou `CNAME www → fariasjr.com.br.`) |

- O IPv4 da VPS **não é versionado neste repositório** (para não ficar desatualizado se o servidor mudar). Consulte o valor atual no painel do provedor da VPS ou com o responsável pela infraestrutura.
- As linhas de `SOA`/`NS` do Registro.br (`a.auto.dns.br`, `b.auto.dns.br`) devem ser mantidas.
- Se houver registros antigos apontando para o GitHub Pages (IPs `185.199.x.x`, IPv6 `2606:50c0:...` ou `CNAME` para `fariasjr.github.io`), **remova-os**.

Modelo de anotações: `tools/zona-dns.txt`.

## 2. Onde fica a configuração do servidor

- O **Caddyfile**, o firewall, o certificado TLS e o deploy ficam **na VPS**, fora deste repositório.
- Cabe ao Caddy (não ao repositório) enviar os cabeçalhos de segurança — incluindo a CSP por header, compatível com as fontes self-hosted (`style-src 'self'; font-src 'self'`) — e responder 404 para caminhos internos como `/tools/`, `/PLANO-DE-LANCAMENTO.md`, `/gbp-*.png` e `/.gitignore`.
- O `<meta http-equiv="Content-Security-Policy">` em `index.html` e `404.html` é apenas uma camada extra; mantenha-o alinhado com a política enviada pelo Caddy.
- Cópia versionada do vhost de produção: `tools/fariasjr.com.br.caddy` (também não é publicada). Ele é instalado em `/opt/edge/sites/fariasjr.com.br.caddy` na VPS e recarregado no container `edge-caddy-1`:
  - `docker exec edge-caddy-1 caddy validate --config /etc/caddy/Caddyfile`
  - `docker exec edge-caddy-1 caddy reload --config /etc/caddy/Caddyfile`
  - Sempre faça backup do arquivo atual antes de substituí-lo.

## 3. Publicar mudanças no site

1. Altere os arquivos estáticos neste repositório.
2. Faça commit na `main` (e `git push origin main`).
3. O envio para a VPS (deploy) é feito pelo responsável da infraestrutura, fora deste repositório: copie apenas os arquivos públicos (`index.html`, `404.html`, CSS, JS, imagens, fontes, `assets/`, `.well-known/`, `robots.txt`, `sitemap.xml`, `llms.txt`, `site.webmanifest` e a chave IndexNow) para `/srv/static/fariasjr.com.br/`, **preservando** `previa/` e `privacidade.html`.
4. Ao alterar CSS ou JS, suba o `?v=` correspondente em `index.html` **e** `404.html` (os arquivos versionados ficam em cache `immutable` por 1 ano).

> O antigo `tools/configurar-dominio.ps1` foi removido: ele automatizava `git push`, criava `CNAME` e chamava a API do GitHub Pages, o que não se aplica mais a esta hospedagem.

## 4. Conferir depois de qualquer mudança de DNS

- https://fariasjr.com.br/ responde 200 com o site atual.
- https://www.fariasjr.com.br/ redireciona para `https://fariasjr.com.br/`.
- Caminhos internos (`/tools/`, `/PLANO-DE-LANCAMENTO.md`, `/gbp-logo.png`, `/.gitignore`) continuam respondendo 404.
- O certificado HTTPS está válido (renovação automática pelo Caddy).
