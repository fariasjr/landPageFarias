# Como apontar o domínio fariasjr.com.br para o GitHub Pages

O domínio está registrado, ativo e com DNS apontando para o GitHub Pages.
Este documento fica como referência da configuração e das verificações.

Lista pronta para copiar: `tools/zona-dns.txt`.

## 1. Configure o DNS no Registro.br

1. Acesse https://registro.br e faça login.
2. Vá em **Meus domínios** (ou Painel) e selecione **fariasjr.com.br**.
3. Na seção **DNS**, clique em **Configurar endereçamento**.
4. Role a página e clique em **Modo Avançado** → **Confirmar**.
5. Se aparecer a mensagem de que os servidores DNS estão em transição, aguarde
   algumas horas (domínio recém-registrado). Quando liberar, clique em
   **Configurar zona DNS**.
6. Clique em **Nova entrada** e adicione os registros abaixo (um por um):

| Tipo  | Nome | Valor |
|-------|------|-------|
| A     | @    | 185.199.108.153 |
| A     | @    | 185.199.109.153 |
| A     | @    | 185.199.110.153 |
| A     | @    | 185.199.111.153 |
| AAAA  | @    | 2606:50c0:8000::153 |
| AAAA  | @    | 2606:50c0:8001::153 |
| AAAA  | @    | 2606:50c0:8002::153 |
| AAAA  | @    | 2606:50c0:8003::153 |
| CNAME | www  | fariasjr.github.io |

> Se o painel já tiver registros antigos para `@` ou `www`, remova-os antes.
> O `CNAME` de `www` deve apontar para `fariasjr.github.io` **sem** barra no final.

7. Salve. A propagação costuma levar de alguns minutos a algumas horas.

## 2. Finalize no GitHub Pages

Depois que o DNS estiver apontando, rode na pasta do projeto:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\configurar-dominio.ps1
```

O script:

- confere se o DNS já aponta para o GitHub Pages;
- cria o arquivo `CNAME` com `fariasjr.com.br`;
- atualiza canonical, `og:url`, sitemap, robots e llms.txt;
- envia para o GitHub e configura o domínio no Pages;
- ativa HTTPS quando o certificado estiver pronto.

Se quiser forçar mesmo sem o DNS pronto (o site pode ficar fora do ar até propagar):

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\configurar-dominio.ps1 -Force
```

## 3. Confira

- https://fariasjr.com.br (URL canônica)
- https://www.fariasjr.com.br (redireciona para o domínio principal)

## Observações

- O certificado HTTPS é emitido automaticamente pelo GitHub depois que o DNS aponta. Pode levar até algumas horas.
- Em **Settings > Pages**, confira se **Enforce HTTPS** está marcado.
- O endereço antigo `https://fariasjr.github.io/landPageFarias/` continua acessível como
  fallback do GitHub Pages, mas a URL canônica do site é `https://fariasjr.com.br/`.
