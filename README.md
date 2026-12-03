# Minha Evolução

Aplicativo de acompanhamento pessoal com interface em português, autenticação Supabase e publicação Vercel.

## Funcionalidades

- Pesagens por data, edição, lixeira e restauração.
- Indicadores de peso, IMC, metas, gráficos e calendário.
- Aplicações, diário, apetite, ciclo menstrual e suplementos.
- Comparação de pesagens de sextas-feiras consecutivas, com referência pessoal de 500 g.
- CSV compatível com Excel, relatório por impressão em PDF e backup JSON.
- Importação atômica, salvamento automático com confirmação e controle de versão por registro.
- Sincronização Realtime, atualização periódica e ao retornar à página.

## Desenvolvimento

```sh
npm ci
cp .env.example .env.local
npm run dev
npm test
npm run build
```

Preencha apenas a URL e a chave pública do Supabase. Nunca use `service_role` no cliente. Aplique a migração de `supabase/migrations` uma vez no projeto vazio e configure a URL definitiva nos redirecionamentos de autenticação.

## Privacidade e confiabilidade

O banco utiliza Row Level Security vinculada a `auth.uid()`. Não há acesso anônimo às tabelas nem permissão de exclusão permanente para usuários. A aplicação mantém os dados de saúde em memória; somente a sessão de login permanece no navegador. Alterações sem conexão ficam nesta aba até serem confirmadas pelo servidor. Não feche a aba enquanto houver alterações não salvas.

Atualizações usam a versão lida para impedir sobrescritas silenciosas entre dispositivos. Um conflito exige revisar o rascunho e reabrir o registro. A importação mantém registros existentes, sem substituir pesagens na mesma data.

Este repositório público contém somente código e testes com dados fictícios. Backups e dados pessoais devem ser importados apenas na conta autenticada, nunca enviados ao GitHub. Revise cada alteração antes de publicar; `.gitignore` é apenas uma proteção auxiliar.

## Verificações

Os testes de domínio e a compilação passaram. No banco foram testados isolamento de leitura e escrita entre usuários, bloqueio anônimo, duplicação de datas, atualização com versão antiga e rollback de importação inválida, em transação revertida.

O dashboard utiliza a proposta visual aprovada, com menu lateral e indicadores organizados por prioridade. O login aprovado foi preservado. A publicação é feita pela Vercel em https://minha-evolucao-chi.vercel.app. A importação de backups é manual, em Relatórios, na conta autenticada.
