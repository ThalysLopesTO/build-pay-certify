# Restaurar a conta LM Services (lazarus group)

## O que os registros mostram
- **Dados da empresa:** as Configurações da Empresa foram salvas pela última vez em **30 de nov., às 6:17 AM (Toronto)**. Os campos Nome, Telefone, Endereço e Número HST ficaram todos como "lazarus group". Nesse horário, a única conta de admin conectada era **"Teste Teste" (annemedeiro@hotmail.com)**, que entrou às 5:31 AM e estava ativa até depois de 6:11 AM. O "TT" da sua foto é essa mesma conta.
- **Ponto de sábado, 28 de nov.:** não existe nenhum registro de ponto da LM Services nesse dia, nem apagado, nem em outra empresa. Leonardo Dolotero abriu o app no sábado por volta das 5 PM (Toronto), mas o ponto não foi salvo. O motivo mais provável: naquele momento não havia nenhum jobsite ativo para escolher. O último ponto salvo é de Luiz Vinicius no "Deen", em 26 de nov.
- **Jobsites:** os 65 jobsites ainda existem, mas estão todos como "Completed". Nada foi apagado.
- O app não guarda um histórico dos valores antigos da empresa nem de quem mudou o status de um jobsite. Por isso, não dá para "desfazer" automaticamente: os valores corretos precisam vir do cliente.

## O que vou fazer
1. **Voltar os jobsites para Ativo:** Deen, HBF Group, Fabiano - Lolita e William, que foram fechados entre 19 e 28 de nov. Se o cliente usar outros, eles entram na mesma lista.
2. **Corrigir os dados da empresa** com os valores reais que o cliente informar: nome, telefone, endereço, e-mail e número HST.
3. **Lançar o ponto de sábado, 28 de nov.,** para cada funcionário que trabalhou, com o jobsite e os horários de entrada e saída que o cliente informar. Ele vai aparecer no Live Punch Monitor e nas folhas de horas.
4. **Para não acontecer de novo:**
   - O app passa a registrar quem marca um jobsite como concluído e quem salva os dados da empresa, com os valores de antes e depois.
   - Quando um funcionário tentar bater ponto e não houver nenhum jobsite ativo, ele verá um aviso claro, em vez de o ponto falhar sem explicação.

## O que preciso do cliente
- Os dados corretos da empresa.
- Quem trabalhou no sábado, 28 de nov., em qual jobsite e em que horário.
- Se há outros jobsites que devem voltar a ficar ativos.

## Detalhes técnicos
- Passo 1: alterar o status em `jobsites` para `active` nos 4 IDs da empresa `835de877-…`.
- Passo 2: alterar os campos em `company_settings` com os valores informados.
- Passo 3: criar os registros em `timesheets` com `company_id`, `user_id` e `jobsite_id`, mais os horários de Toronto convertidos para UTC.
- Passo 4: uma migração cria a tabela de auditoria com trigger em `jobsites.status` e em `company_settings`. Também é preciso ajustar a tela de ponto para quando não houver jobsites ativos.
