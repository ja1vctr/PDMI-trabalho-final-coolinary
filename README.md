# Casa Cuia

Aplicativo Flutter de receitas com consumo da API pública TheMealDB, autenticação Google pelo Supabase e um catálogo colaborativo de receitas.

## Integrantes

<!-- Preencher com os nomes dos integrantes do grupo. -->

## Funcionalidades

- Filtro integrado na lista de categorias e busca de receitas por nome, ingrediente ou categoria diretamente na tela de resultados da TheMealDB.
- Login com conta Google e logout pelo Supabase.
- Cadastro, listagem, edição e exclusão de receitas comunitárias.
- Filtro por categoria aplicado diretamente na consulta ao Supabase com `ilike`.
- Dados comunitários compartilhados entre todos os usuários autenticados.
- Formulários com validação e estados de carregamento, sucesso, vazio e erro.
- RLS no Supabase permitindo acesso ao CRUD somente para usuários autenticados.
- Acessibilidade (ditado, leitura em voz alta, descrição de imagens), tradução das receitas, guia de ajuda e heurísticas de Nielsen: veja [README-UX.md](README-UX.md).

## Estrutura

O projeto segue MVVM:

- `models/`: modelos e conversão de dados.
- `services/`: comunicação com TheMealDB e Supabase.
- `repositories/`: conversão dos serviços em modelos para os ViewModels.
- `viewmodels/`: estados e regras das telas.
- `views/`: interface e navegação.

## Configuração do Supabase

1. Crie um projeto no Supabase.
2. Ative o provedor Google em **Authentication → Providers → Google** e informe o Client ID e Client Secret do Google Cloud.
3. Em **Authentication → URL Configuration**, cadastre:

   ```text
   br.edu.exemplo.auth://login-callback/
   http://localhost:3000/**
   ```

4. Defina `http://localhost:3000` como Site URL durante o desenvolvimento Web.
5. Abra o SQL Editor e execute todo o arquivo:

   ```text
   supabase/community_recipes.sql
   ```

   Esse script cria a tabela `community_recipes`, ativa a RLS e cria as políticas de `SELECT`, `INSERT`, `UPDATE` e `DELETE` exclusivas para a role `authenticated`.

## Configuração local

Não commite a Project URL nem a Publishable key reais. O arquivo `.env.json` está no `.gitignore`.

1. Copie o arquivo de exemplo:

   ```powershell
   Copy-Item .env.json.example .env.json
   ```

2. Preencha `.env.json` com os dados encontrados em **Project Settings → API** no Supabase:

   ```json
   {
     "SUPABASE_URL": "COLE_A_PROJECT_URL",
     "SUPABASE_PUBLISHABLE_KEY": "COLE_A_PUBLISHABLE_KEY"
   }
   ```

Nunca utilize `service_role` ou secret keys no aplicativo.

## Executar

Instale as dependências:

```powershell
flutter pub get
```

Chrome, usando a porta configurada nas Redirect URLs:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=.env.json
```

Android:

```powershell
flutter run --dart-define-from-file=.env.json
```

## Verificações

```powershell
flutter analyze --no-pub
flutter test --no-pub
```

## Teste do compartilhamento

1. Entre com uma conta Google e cadastre uma receita comunitária.
2. Entre com outra conta e abra **Receitas da comunidade**.
3. Confirme que a mesma receita aparece.
4. Edite o registro com a segunda conta e atualize a lista com a primeira.
5. Exclua uma receita e verifique que ela é removida do conjunto compartilhado.

## Prints das telas

<!-- Adicionar os prints antes da entrega no Classroom. -->
