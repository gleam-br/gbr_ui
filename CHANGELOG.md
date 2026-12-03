# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.1] - 2026-12-03

### Added
- Suporte a javascript, localstorage, setTimeout, darkmode e outros by @salespaulo
- Lustre small e strong by @salespaulo
- Add from_classes helper for UITheme(UILustre) (ADR-0008) by @salespaulo
- UIInput with_id by @salespaulo
- Inclusão do sr_only no input.Checkbox by @salespaulo
- Optgroup p/ o lustre module by @salespaulo
- Lustre thead e tbody by @salespaulo
- Add: GEMINI.md by @salespaulo

### Changed
- Merge pull request #5 from gleam-br/vrn/1.1.1 by @salespaulo in [#5](https://github.com/gleam-br/gbr_ui/pull/5)
- Ajustes javascript/gleam.toml by @salespaulo
- Ajustes no core/gleam.toml by @salespaulo
- Limpeza e ajustes by @salespaulo
- Finalizando refatoração geral, testada a solução em produção tudo OK by @salespaulo
- Merge branch 'main' into vrn/1.1.1 by @salespaulo
- Finalize submodule [gti-pdv-mvp-001] by @salespaulo
- Refatoração para seguir padrões de codigo 80 colunas e máx. 600 linhas por arquivo by @salespaulo
- Controle input p/ números max e min, além de tratamento do valor vazio requerido deve ser maior que zero by @salespaulo
- Doc by @salespaulo
- Removido gleam.toml na raiz errado e melhoria na doc by @salespaulo
- Refatorando estrutura dos diretorios do gbr_ui(core) by @salespaulo
- Refatorando estrutura de diretórios (namespaces) by @salespaulo
- AGENT.md by @salespaulo
- Rename agent.md by @salespaulo
- Bump vite-plugin-gleam by @salespaulo
- Update by @salespaulo
- Update by @salespaulo
- Implementação da precedencia dos tokens tailwind by @salespaulo
- Ajustes no token tailwind by @salespaulo
- Movido docs dir e add: debito tecnicos by @salespaulo
- Publicação no hexpm como biblioteca by @salespaulo
- Atualizando roadmap by @salespaulo
- Melhorando a doc readme e do theme.gleam by @salespaulo
- V1.1.1 Storybook deve ser uma biblioteca hex e npm by @salespaulo
- Update changelog by @github-actions[bot]

### Fixed
- Tamanho dos textos by @salespaulo
- Correção do proporção do tamanho dos textos by @salespaulo
- Critical: Removido a duplicação de classes tailwindcss nos elementos by @salespaulo
- Fix by @salespaulo
- A11y retornando lustre.Attribute by @salespaulo
- Setando input vazio value='' by @salespaulo

### Removed
- Del: removendo arquivos não utilizados by @salespaulo
- Removendo attribute role do button by @salespaulo
- Remove unused files by @salespaulo

## [1.1.0] - 2026-09-30

### Added
- Add: CD do gbr_ui no hex.pm by @salespaulo
- Add: doc readme e melhorias no codigo e docs by @salespaulo
- Melhorias no codigo e is_valid no input by @salespaulo
- Tailwindcss button, checkbox, input, loader by @salespaulo
- Light/dark mode via css com tailwindcss variants para o modo administrador by @salespaulo
- Tailwindcss/image e estilos base e admin(default) by @salespaulo
- Tailwindcss/theme e ajustes no engine.gleam by @salespaulo
- Doc ADR e button/group by @salespaulo
- Comentário no codigo by @salespaulo
- Add: theme, control, typo, svg, img, a11y modules by @salespaulo
- More modal styles and fix typo element by @salespaulo
- Add el.class_append and fixes by @salespaulo
- Add more svg icons and fixes in select checkbox and more by @salespaulo
- Add modal element and fix core.el and core.render set fields by @salespaulo
- Add button icon refresh by @salespaulo
- Add typo pre element and working in input states by @salespaulo
- Add el.att_del to remove attributes like disabled by @salespaulo
- Add new alpha vrn by @salespaulo
- Add pages home, login and modules web and security jwt native support by @salespaulo
- Add modules pages, api, env and security to help make admin ui by @salespaulo
- Add textarea element and refactory when render elements by @salespaulo
- Add GEMINI file by @salespaulo
- Add table component and more by @salespaulo
- Add new typos h1, h2 and h3 by @salespaulo
- Add badge and card elements by @salespaulo
- Add badge element wip add icons plus by @salespaulo
- Add dropdown element by @salespaulo
- Add input admin password with eye icon and more refact by @salespaulo
- Add multi select element with icon to remove and more by @salespaulo
- Add doc readme to repo demo gbr-ui-demo by @salespaulo

### Changed
- Nome da env var para HEXPM_API_KEY no publish by @salespaulo
- Update changelog by @github-actions[bot]
- Paleta dos botoes com cores oficiais do Gleam by @salespaulo
- Trigger changelog somente p/ tags by @salespaulo
- Merge branch 'main' of github.com:gleam-br/gbr_ui by @salespaulo
- Update changelog by @github-actions[bot]
- Core: rename function p/ seguir padrao by @salespaulo
- Feat: showcase melhorado by @salespaulo
- Merge branch 'main' of github.com:gleam-br/gbr_ui by @salespaulo
- Update changelog by @github-actions[bot]
- Diretorio de saida do wrangler no deploy-showcase by @salespaulo
- Merge branch 'main' of github.com:gleam-br/gbr_ui by @salespaulo
- Update changelog by @github-actions[bot]
- Config vitest e playwright no showcase CI by @salespaulo
- Update manifest.toml showcase e remove warnings by @salespaulo
- Update node 22 storybook execa union bug by @salespaulo
- Update changelog by @github-actions[bot]
- Merge pull request #4 from gleam-br/vrn/1.1.0 by @salespaulo in [#4](https://github.com/gleam-br/gbr_ui/pull/4)
- Feat(ci,cd): Github actions CI/CD e doc README by @salespaulo
- V1.1.0 by @salespaulo
- Feat(core): Melhorias na documentação e inclusão de testes unitários by @salespaulo
- Melhorando o tema base e as historias do storybook by @salespaulo
- Format: Formatando os arquivos by @salespaulo
- Feat(showcase): Melhoria no showcase storybook usando UITheme by @salespaulo
- #12 #10: feat(showcase): Build ok, server executando showcase base wip by @salespaulo
- Feat(storybook): Versionando o gbr_ui_storybook p/ v1.0.0 by @salespaulo
- #3 #2: feat(storybook): Nova ferramenta para trabalhar com gleam, lustre e storybook by @salespaulo
- Feat(storybook): Removida a configuração do viteConfigPath no .storybook/main.ts by @salespaulo
- Feat(storybook): Melhoria no typo_stories.gleam by @salespaulo
- Chore: Pequenos ajustes by @salespaulo
- #2 #3: feat(storybook): Nova estrutura de monorepo e novos projetos showcase e storybook by @salespaulo
- #2 #3: feat(layout, tokens): Criação de layout tokens e funções auxiliares para conversão de UITheme em tailwind tokens by @salespaulo
- Merge branch 'main' into vrn/2.0.0 by @salespaulo
- Update changelog by @github-actions[bot]
- Update stdlib by @salespaulo
- #2 #3: Limpeza geral, refatoração e criação de novos componentes seguindo nova estrutura de theme.gleam by @salespaulo
- #2 #3: Melhorando o compmonente typo.gleam, e implementação lustre usando novo UILustre by @salespaulo
- #2 #3: feat(gbr_ui): Melhorando a nomenclatura dos tipos em theme.gleam, UIThemeBuilder -> UITheme e UITheme -> UIPainter, faz mais sentido by @salespaulo
- #2 #3: Criado tipo UILustre, representando os tokens p/ conversão em atributos lustre (que serão convertidos em HTML no final pelo lustre). Agora podemos incluir outros desing tokens alem de #(String, Bool), contrato lustre a.classes, segue: by @salespaulo
- #2 #3: Deixando os tipos UITheme e UIBuilder privados e tipo UIBuilderTheme opaco, protegendo assim nossos ADTs e contratos (API) by @salespaulo
- #2 #3: Fix no button by @salespaulo
- #2 #3: Melhorando nosso theme.gleam, tipo genérico de Tokens em engine.gleam, UIThemeBuilder e construtores adequados para pipe operator, escondendo a engine genérica em internal, no futuro iremos criar design tokens específicos tailwindcss, css, desk, etc, e.g. Layout(Background(Color.Amber(600))), algo assim hehe by @salespaulo
- Update gleam version no gh workflow test by @salespaulo
- Refatorando o componente de input p/ representar a AST by @salespaulo
- Update changelog by @github-actions[bot]
- Merge branch 'main' of https://github.com/gleam-br/gbr_ui by @salespaulo
- Update changelog by @github-actions[bot]
- Ajusts and docs by @salespaulo
- Upgrade gh action/checkout@6 by @salespaulo
- Improve elements to disabled styles and more by @salespaulo
- Using el.UIEl att to set value and do two-way data bind by @salespaulo
- Refactory in elements to fix issues by @salespaulo
- Refactory to improve layout and functions by @salespaulo
- Format gleam.toml deps, targets and metadata by @salespaulo
- Bump vrn by @salespaulo
- Decrease height for input, button and selects by @salespaulo
- Change button to uses core.render module by @salespaulo
- Improve input admin, using stateless controls by @salespaulo
- Change form to uses core.render module by @salespaulo
- Change input to uses core.render module by @salespaulo
- Update readme by @salespaulo
- Up version by @salespaulo
- Change select onselected to return id of select and value selected by @salespaulo
- Refactory in multi select and select element by @salespaulo
- Rename funcs at, at_ to render... and rename funcs render to view name by @salespaulo
- Todo improve by @salespaulo
- Update changelog by @github-actions[bot]

### Fixed
- Removendo a formatação, temos que criar um git-hook antes do commit ou ao add os arquivos pra formatar o codigo by @salespaulo
- Test.yml formatando o codigo agora by @salespaulo
- Fix(ci): Correção do test.yml gh action by @salespaulo
- Typo text-content e ajustes no design system light/dark no gbr_ui_admin.css by @salespaulo
- O módulo tailwindcss/theme foi renomeado para tailwindcss/engine by @salespaulo
- Fix onclick option by @salespaulo
- Fix select call event more than once by @salespaulo
- Fix and ajusts in checkbox, select, table, textarea, api by @salespaulo
- Fix input note icon margin, fix button justify-center and sidebar reticences icon hidden by @salespaulo
- Fix input note text and svg and modal ajusts by @salespaulo
- Fix page layout and content layout by @salespaulo
- Fix header user dropdown z index by @salespaulo
- Fix web security setting user and user dropdown by @salespaulo
- Fix textarea label for id ref by @salespaulo
- Fix alert module by @salespaulo
- Fix set core.el attributes using fold and list.key_set by @salespaulo
- Fix precedence set svg class by @salespaulo
- Fix el.att_key set attributes with list.key_set also list.append by @salespaulo
- Fix elements after testing by @salespaulo
- Fix pages load and others by @salespaulo
- Fix button primary and secondary styles by @salespaulo
- Fix alert ui by @salespaulo
- Fix checkbox ui and event onclick more refactory and improves by @salespaulo
- Fix checkbox render function, render label and inner then input and decorator by @salespaulo
- Fix issues in multi select element by @salespaulo
- Fix issues in multi select element by @salespaulo
- Fix and working on select element by @salespaulo
- Fix user dropdown cursor and add sidebar menu helper funcs by @salespaulo

### Removed
- Remove manager.js do storybook devido a pacotes não resolvidos by @salespaulo
- Master branch do gh workflow test by @salespaulo
- Rsvp dependency e update lustre p/ 5.6 by @salespaulo
- Remove: input types inválidos (button,submit,checkbox,radio,etc) by @salespaulo
- Remove: Todos arquivos da v1.x e inclusão dos arquivos novos by @salespaulo
- Remove sensitive data by @salespaulo
- Remove echos by @salespaulo
- Remove textarea.is_empty by @salespaulo
- Remove web.onsecurity add button.disabled cursor-not-allowed and modal refact by @salespaulo
- Remove echos by @salespaulo
- Remove gbr/ui/alert only has gbr/ui/admin/alert by @salespaulo

## [1.0.1] - 2025-11-26

### Changed
- Update changelog by @github-actions[bot]

### Removed
- Remove echos by @salespaulo

## [1.0.0] - 2025-11-26

### Added
- Add readme check tasks by @salespaulo
- Add usage section to README by @salespaulo
- Add logo element text with typos by @salespaulo
- Add sidebar selected logic by @salespaulo
- Add doc readme about issue tailwindcss v4 and gleam libraries using tailwind by @salespaulo
- Add sidebar super element, now we can group layout sidebar, header and content by @salespaulo
- Add header super element wip by @salespaulo
- Add box layout super element by @salespaulo
- Add notify super element by @salespaulo
- Add login user super element wip by @salespaulo
- Add input search super element by @salespaulo
- Add readme config to gleam.toml typescript_declarations by @salespaulo
- Add optional type attributes to logo module by @salespaulo
- Add login basic form element by @salespaulo
- Add login provider signin button element by @salespaulo
- Add link element by @salespaulo
- Add separator element by @salespaulo
- Add breadcrumb, form and logotype elements by @salespaulo
- Add private aliases types to help in rename types by @salespaulo
- Add ui/core to_id function with lib prefix and random int by @salespaulo
- Add select element by @salespaulo
- Add button element by @salespaulo
- Add module core uilabel function and refactory code to use types of core module by @salespaulo
- Add checkbox element by @salespaulo
- Add input element by @salespaulo
- Add typo element and rename svg/model to svg/core by @salespaulo
- Add alert element by @salespaulo
- Add ui grid layout by @salespaulo
- Add icon title by @salespaulo
- Add new version 1.0.0 by @salespaulo
- Add module attr by @salespaulo

### Changed
- Enhance README with light and dark mode visuals by @salespaulo
- Refactoringgggg by @salespaulo
- More refactory by @salespaulo
- Refactoring by @salespaulo
- Refactoring all with el.UIEl element like base type to ui elements by @salespaulo
- Super refactory wip by @salespaulo
- Refact sidebar element by @salespaulo
- Refact header element to use inner elements only in render type by @salespaulo
- Work with inner elements only into render type element by @salespaulo
- Modeling new classes.gleam module to work with class attribute by @salespaulo
- Fix and tests, style not work resolving this by @salespaulo
- Improve user element and move gbr/ui/login/user to gbr/ui/user by @salespaulo
- Doc add design section and doc button module improve by @salespaulo
- Improve login basic element and add placeholder in select by @salespaulo
- Doc add roadmap check :) by @salespaulo
- Doc add roadmap check :) by @salespaulo
- Rename gbr/ui/attr to gbr/ui/core and put UIRender.. threre by @salespaulo
- Merge branch 'main' of github.com:gleam-br/gbr_ui by @salespaulo
- Update changelog by @github-actions[bot]
- Doc add roadmap check :) by @salespaulo

### Fixed
- Fix sidebar toggle hidden text by @salespaulo
- Fix header user dropdown and fix sidebar menu icons and more by @salespaulo
- Fix sidebar issues by @salespaulo
- Fix svg styles by @salespaulo
- Fix issues and improve components by @salespaulo
- Fix and improve readme by @salespaulo
- Fix doc readme by @salespaulo

### Removed
- Remove unused import by @salespaulo
- Remove echo code by @salespaulo
- Remove unused import by @salespaulo
- Remove svg/util module to svg/core by @salespaulo
- Remove unused imports by @salespaulo

## New Contributors
* @github-actions[bot] made their first contribution
## [0.0.1] - 2025-11-13

### Changed
- First commit by @salespaulo

### Fixed
- Fix version 0.0.1 by @salespaulo

## New Contributors
* @salespaulo made their first contribution
[1.1.1]: https://github.com/gleam-br/gbr_ui/compare/v1.1.0..v1.1.1
[1.1.0]: https://github.com/gleam-br/gbr_ui/compare/v1.0.1..v1.1.0
[1.0.1]: https://github.com/gleam-br/gbr_ui/compare/v1.0.0..v1.0.1
[1.0.0]: https://github.com/gleam-br/gbr_ui/compare/v0.0.1..v1.0.0

<!-- generated by git-cliff -->
