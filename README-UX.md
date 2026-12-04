# Casa Cuia: UX/UI, acessibilidade e refinamento visual

Este documento descreve a parte final do projeto: a experiência de uso, a acessibilidade e o acabamento visual da Casa Cuia (antes chamada Coolinary). A estrutura original continua igual: MVVM, TheMealDB, login no Supabase e o CRUD comunitário. As melhorias foram feitas em cima dela, sem mudar as regras de autenticação nem o acesso aos dados.

Para configurar e executar o projeto, siga o [README principal](README.md).

## Resumo

| Área | O que foi adicionado |
| --- | --- |
| Identidade visual | "Art Déco Brasil" em todas as telas: verde-mata, ouro e terracota, cantos retos com degrau, filete dourado duplo, fontes Poiret One e Josefin Sans. O nome do app passou a ser **Casa Cuia** |
| Login | Pôster "Art Déco Brasil": verde-mata e ouro, azulejos com cafezinho, filtro de barro e abacaxi, borda em ondas de Copacabana, botão de mostrar senha e status "Entrando..." |
| Início | "Museu holográfico": obras brasileiras em molduras douradas aparecendo e sumindo ao fundo; botões em forma de ladrilho Art Déco, com cantos retos e azulejo |
| Carregamento | Tela de espera com um GIF de mãe e filha cozinhando |
| Acessibilidade | Descrição das imagens, ditado por voz, leitura da receita em voz alta, suporte a "reduzir movimento", idioma pt-BR |
| Tradução | Receitas da TheMealDB traduzidas para o português, com opção "Ver original" |
| Usabilidade | As 10 heurísticas de Nielsen (ver abaixo) |
| Ajuda | Guia em forma de livrinho, disponível em todas as telas (marcador laranja na borda esquerda, ou F1) |

## Acessibilidade

- **Descrição das imagens:** as fotos dos pratos têm texto alternativo para leitores de tela (TalkBack, VoiceOver, NVDA). Imagens só decorativas, como fundos e ícones de enfeite, ficam ocultas para eles.
- **Ditado:** os campos de busca e o formulário de receitas têm um botão de microfone (`speech_to_text`). O texto falado é somado ao que já estava escrito, então dá para ditar em partes.
- **Ouvir receita:** na tela de detalhes, a receita é lida em voz alta: nome, ingredientes e modo de preparo (`flutter_tts`). Se o texto em inglês estiver na tela, a leitura também é em inglês.
- **Reduzir movimento:** se essa opção estiver ligada no sistema, o gradiente do login para e o GIF de carregamento vira um ícone parado.
- **Idioma:** o app usa `pt-BR` (Flutter e `web/index.html`), então os leitores de tela pronunciam o conteúdo em português.
- **Contraste e alvos de toque:** o laranja dos botões é `#B85600`, com contraste de 4,8:1 em texto branco (WCAG AA). Todos os botões têm pelo menos 48×48 px.
- **Avisos dinâmicos:** a contagem de resultados e as mensagens de erro ou de lista vazia usam `liveRegion`, para o leitor de tela anunciar quando mudam.

## Tradução das receitas

A TheMealDB só tem conteúdo em inglês. A tradução usa duas camadas:

1. **Glossário culinário local** ([culinary_glossary.dart](lib/models/culinary_glossary.dart)): traduz os nomes das categorias e das cozinhas, com descrições em português. Também converte a busca do usuário para o inglês antes de consultar a API. Por exemplo, "bolo de chocolate" vira "chocolate cake".
2. **API MyMemory** ([translation_service.dart](lib/services/translation_service.dart)): traduz nomes, ingredientes e o modo de preparo. As traduções ficam salvas no aparelho (`SharedPreferences`), então a mesma receita não é traduzida duas vezes.

Na tela de detalhes, um aviso informa que a tradução é automática. Os botões **Ver original** e **Ver em português** alternam entre os dois textos.

**Limites:** a MyMemory gratuita traduz cerca de 5 mil caracteres por dia em cada aparelho. Se esse limite acabar ou faltar internet, a receita aparece em inglês com um aviso, e o app continua funcionando normalmente.

## Heurísticas de Nielsen aplicadas

| # | Heurística | Onde aparece no app |
| --- | --- | --- |
| 1 | Visibilidade do status do sistema | Botões mudam para "Entrando...", "Cadastrando..." e "Salvando..."; contador "N receitas encontradas"; aviso "Ouvindo... pode falar" durante o ditado; tela de carregamento com mensagem |
| 2 | Correspondência com o mundo real | Busca em português, categorias com nomes e descrições em português, ícones culinários, linguagem do dia a dia |
| 3 | Controle e liberdade | **Desfazer** depois de excluir uma receita; botão Cancelar no formulário; confirmação antes de descartar alterações; X para limpar a busca; Ver original / Ver em português |
| 4 | Consistência e padrões | Mesma paleta, mesmos botões arredondados e mesma barra de busca em todas as telas (tema central em [app_theme.dart](lib/views/theme/app_theme.dart)) |
| 5 | Prevenção de erros | Validação do termo antes de buscar, limite de 80 caracteres no nome da receita, botão de excluir bloqueado enquanto apaga, botão de mostrar a senha |
| 6 | Reconhecer em vez de lembrar | Buscas recentes (até 6) em etiquetas clicáveis; listas de categorias para escolher, em vez de digitar |
| 7 | Flexibilidade e eficiência | Atalhos de teclado (tabela abaixo), filtros por categoria, ditado por voz |
| 8 | Estética e design minimalista | Fundo do login trocado por um gradiente discreto; telas com uma ação principal clara |
| 9 | Ajudar a reconhecer e corrigir erros | Mensagens em linguagem simples que dizem o que aconteceu, por que e o que fazer, sem códigos técnicos ([friendly_errors.dart](lib/viewmodels/friendly_errors.dart)) |
| 10 | Ajuda e documentação | Guia "livrinho" com 9 capítulos, aberto pelo marcador na borda esquerda ou por F1 ([help_guide.dart](lib/views/widgets/help_guide.dart)) |

### Atalhos de teclado

| Atalho | Ação |
| --- | --- |
| F1 | Abrir o guia (em qualquer tela) |
| ← / → | Virar as páginas do guia |
| Esc | Fechar janelas e o guia |
| Alt+1 / Alt+2 / Alt+3 | Na tela inicial: Categorias, Buscar receita, Receitas da comunidade |
| Ctrl+K | Ir para o campo de busca |
| Alt+N | Nova receita da comunidade |
| Ctrl+S | Salvar o formulário de receita |

Os atalhos usam teclas modificadoras (Ctrl/Alt) para não atrapalhar a digitação nos campos.

## Arquivos adicionados

| Arquivo | Função |
| --- | --- |
| `lib/views/theme/app_theme.dart` | Tema global Art Déco: campos, botões, cartões com borda em degrau (`DecoNotchBorder`), diálogos, menus, chips e avisos |
| `lib/views/theme/deco_brasil.dart` | Cores e fontes da identidade Art Déco Brasil |
| `lib/views/widgets/deco/deco_ornaments.dart` | Molduras, logotipo, leque de raios e fundos Art Déco |
| `lib/views/widgets/deco/azulejo_tile.dart` | Azulejos pintados (login) e o azulejo dos botões do início |
| `lib/views/widgets/deco/ladrilho_nav_button.dart` | Botões da tela inicial em forma de ladrilho |
| `lib/views/widgets/deco/museu_holografico.dart` | Fundo do início: galeria de obras que se renovam |
| `lib/views/widgets/deco/museu_acervo.dart` | Lista das obras do acervo (título da plaquinha e proporção) |
| `assets/museu/` | 38 obras em WebP de até 640 px (8,6 MB → 1,4 MB) |
| `assets/fonts/` | Poiret One e Josefin Sans (licença OFL) |
| `lib/views/widgets/help_guide.dart` | Marcador e guia "livrinho" (heurística 10) |
| `lib/views/widgets/deco/deco_search_panel.dart` | Painel de busca/filtro com moldura Art Déco e foco bem visível |
| `lib/views/widgets/responsive_safe_area.dart` | Museu ao fundo e coluna centralizada (máx. 760 px) em todas as telas internas |
| `lib/views/widgets/dictation_button.dart` | Botão de ditado por voz |
| `lib/views/widgets/read_aloud_button.dart` | Botão "Ouvir receita" |
| `lib/services/voice_service.dart` | Serviços de ditado e de leitura em voz alta |
| `lib/services/translation_service.dart` | Tradução com cache (MyMemory) |
| `lib/services/search_history_service.dart` | Histórico de buscas recentes |
| `lib/models/culinary_glossary.dart` | Glossário culinário português ↔ inglês |
| `lib/models/community_categories.dart` | Lista fixa de categorias da comunidade |
| `lib/models/recent_search.dart` | Modelo de uma busca recente |
| `lib/viewmodels/friendly_errors.dart` | Tradução de erros técnicos em mensagens amigáveis |
| `assets/loading_family_cooking.gif` | Animação da tela de carregamento |
| `test/culinary_glossary_test.dart` | Testes do glossário e da tradução |
| `test/home_layout_test.dart` | Garante que a tela inicial cabe em 360, 412 e 1920 px de largura |

As telas existentes (`lib/views/*.dart`) e os ViewModels também foram ajustados para usar esses componentes. A lógica de autenticação e o acesso ao Supabase não mudaram.

### O museu holográfico, sem pesar

- As 38 imagens da curadoria foram reduzidas para no máximo 640 px e convertidas para WebP: de 8,6 MB para 1,4 MB.
- Cada quadro decodifica a imagem só no tamanho em que aparece (`cacheWidth`).
- Só um quadro troca por vez, a cada 2,6 s. A nova obra é carregada antes do fade, então nenhum quadro fica vazio.
- No desktop, a coluna do meio fica sem quadros: os botões têm a parede livre atrás deles.
- O relógio para quando outra tela é aberta por cima e não liga quando o sistema pede "reduzir movimento".
- Os botões não carregam mais fotos da internet. Antes eram cerca de 24 imagens da TheMealDB só na tela inicial.

## Dependências e permissões

- `speech_to_text` (ditado) e `flutter_tts` (leitura em voz alta), declarados no `pubspec.yaml`.
- Android: permissão `RECORD_AUDIO` e as consultas aos serviços de reconhecimento de voz e de TTS, no `AndroidManifest.xml`.
- Web: o ditado funciona no Chrome e no Edge. Na primeira vez, o navegador pede permissão para usar o microfone.

## Como testar as melhorias

1. **Guia:** em qualquer tela, toque no marcador laranja na borda esquerda ou aperte F1.
2. **Busca em português:** em Buscar receita, procure "bolo de chocolate" e depois toque na etiqueta da busca recente.
3. **Tradução:** abra uma receita, toque em **Ver original** e depois em **Ver em português**.
4. **Voz:** toque no microfone de um campo e fale. Na receita, toque em **Ouvir receita**.
5. **Desfazer:** exclua uma receita da comunidade e toque em **Desfazer** no aviso.
6. **Proteção do formulário:** comece uma receita nova e tente voltar sem salvar.
7. **Reduzir movimento:** ative a opção no sistema e veja o fundo do login parar.

## Verificações

```powershell
flutter analyze --no-pub   # sem problemas
flutter test --no-pub      # 19 testes passando
```

---

Parte de UX/UI e acessibilidade: Paulo Fernando.
