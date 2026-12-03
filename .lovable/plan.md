# Reativar jobsites da LM Services

## O que muda
Na empresa LM Services, dois jobsites voltam a ficar ativos:
- **Stonhard** (concluído em 03/11)
- **Epoxy Guy** (concluído em 26/08, onde está o ponto de 28/11 do Leonardo Dolotero)

Depois disso, os dois aparecem de novo para bater ponto, fazer relatórios e nas listas de jobsites ativos. Os pontos, relatórios e faturas que já existem continuam iguais.

## Verificação
- Conferir que os dois estão com status ativo.
- Conferir que o ponto de 28/11 do Leonardo (8:30–17:00, 8,5 h) continua no Epoxy Guy.
- Conferir que a mudança ficou registrada no histórico de alterações.

## Detalhes técnicos
- Atualizar `jobsites.status` de `completed` para `active` onde `company_id = 835de877-4f5d-47e3-85e0-f8d489a66521` e o id seja um destes:
  - `ca45a014-6778-4f13-b9ef-e6494d670060` (Stonhard)
  - `f6c3de03-c7a1-47b6-8a57-d4279558eecc` (Epoxy Guy)
- Só dados. Nenhuma mudança de código ou de estrutura do banco.
