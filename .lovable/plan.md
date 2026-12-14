# Invoices da Isa (7 Star Family): descobrir o que aconteceu e reenviar os em aberto

## O que já verifiquei
- A 7 Star Family tem 30 invoices em aberto ("pending"), 26 criados nos últimos 30 dias. Os mais recentes: INV-0158 a INV-0163 (11 e 12/12), quase todos para Invoicing@wpmb.ca.
- A data de "enviado" desses invoices é exatamente o momento em que foram criados. Ou seja, o app marca como enviado ao salvar, mesmo que o e-mail nunca tenha saído. Por isso parece enviado quando não foi.
- Não há nenhum registro guardado de e-mails enviados, e o histórico do servidor de e-mail só cobre hoje. Não consigo provar se os e-mails de 11 e 12/12 saíram ou falharam.

## Passos
1. **Achar a causa:** testar um envio real para um e-mail interno (seu) e ver a resposta do serviço de e-mail. Se der erro (chave do serviço vencida, limite atingido, anexo grande demais), corrigir isso primeiro.
2. **Registro de envio:** cada e-mail de invoice passa a ficar gravado (para quem, quando, se deu certo ou o erro). O invoice mostra "Enviado em ..." só quando o e-mail realmente sai, e "Falhou o envio" com botão de reenviar quando não sai.
3. **Reenviar os invoices em aberto:** reenviar o mesmo e-mail com o PDF e o botão "Pay Invoice Now" para cada cliente. Escopo padrão: os 26 em aberto dos últimos 30 dias (Invoicing@wpmb.ca recebe vários de uma vez). Confirmo com você antes de disparar.
4. **Conferir:** checar no registro que todos saíram sem erro e te passar a lista.

## Detalhes técnicos
- Nova tabela `invoice_email_log` (invoice_id, company_id, to_email, status, error, provider_id, sent_at) com RLS por empresa; `invoices.last_emailed_at` + `last_email_status`.
- `send-email` passa a devolver o id do Resend/erro real; `InvoiceEmailSender` grava o log e só atualiza `last_emailed_at` em sucesso.
- Reenvio em lote via ação "Reenviar em aberto" no Invoice Tracker (gera o PDF no navegador, um por vez, com pausa entre envios), para não depender de envio manual.
