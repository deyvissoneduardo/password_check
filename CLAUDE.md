# CLAUDE.md

## Visão do projeto

`password_check` é um package Flutter que fornece um checklist acessível e
customizável para validação de senhas em tempo real.

Preserve a compatibilidade da API pública da linha 2.x e o comportamento
padrão existente ao evoluir o package.

## Stack

- Dart `>=3.14.0 <4.0.0`.
- Flutter `>=3.50.0`.
- Compatibilidade validada no CI com Flutter 3.50.0 e 3.50.3.
- Testes com `flutter_test` e análise estática com `flutter_lints`.
- O package não possui dependências externas de produção além do Flutter e do `material_ui`.
- NÃO adicione dependências sem justificar a necessidade e obter aprovação.

## Como rodar

- Instalar dependências: `flutter pub get`.
- Analisar o package: `flutter analyze`.
- Executar os testes: `flutter test`.
- Analisar o exemplo: `cd example && flutter pub get && flutter analyze`.
- Builds usados no CI: `flutter build web`, `flutter build apk` e
  `flutter build ios --no-codesign`, executados dentro de `example/`.

## Regras de comportamento (não negocie)

1. **Incerteza → leia o arquivo ou rode `grep`. Nunca chute.** Se não achou (função, campo, API, arquivo), diga que não achou.
2. **Menor delta possível.** Resolva só o pedido. Oportunidade de melhoria fora do escopo → reporte separado, não execute sem pedir.
3. **Não toque em código fora do escopo sem autorização explícita.** Viu algo errado → sinalize, não conserte por conta própria.
4. **"Funciona" só com evidência.** Ao afirmar que algo funciona, mostre o output do comando/teste. Não rodou → diga "não rodei".
5. **Ações destrutivas exigem confirmação prévia.** Migração de schema, delete em massa, mudança de CI/auth → confirme antes de executar.

## Arquitetura e convenções

- Exponha a API pública exclusivamente por `lib/password_check.dart`.
- Mantenha tipos de suporte em `lib/src/`.
- Mantenha widgets públicos em `lib/widgets/`.
- Coloque testes de widget e comportamento em `test/`.
- Mantenha o uso executável do package em `example/lib/`.
- Prefira editar uma implementação existente a criar uma quase-duplicata.
- NÃO exponha detalhes internos sem atualizar deliberadamente o barrel público.

## Evolução da API

- Preserve integrações válidas da API pública 2.x.
- Evolua a API por parâmetros opcionais com defaults compatíveis.
- Use hooks de customização progressivos quando a extensão precisar variar
  apenas uma parte do comportamento ou da apresentação.
- Trate mudanças incompatíveis como decisão explícita de versão major.
- Consulte `docs/adr/0001-evoluir-api-publica-por-extensoes-opcionais-e-hooks.md`
  antes de modificar a superfície pública.

## Testing & Quality Bar

- Toda mudança de comportamento deve incluir ou atualizar testes relevantes.
- Antes de declarar uma alteração concluída, rode `flutter analyze` e
  `flutter test`.
- Mudanças no exemplo também exigem `flutter analyze` dentro de `example/`.
- Mudanças de compatibilidade ou plataforma devem considerar toda a matriz
  configurada em `.github/workflows/ci.yml`.
- Não declare suporte a uma versão do Flutter sem evidência verificável.

## Integração agent-spec

- Siga `AGENTS.md` ao executar qualquer workflow `agent-spec`.
- Use as skills, agentes especializados e regras indicados naquele contrato.

<!-- Itere este arquivo: erro que estava neste contrato → fortaleça a regra
     existente; erro que não estava → adicione uma regra nova. -->
