# Changelog

All notable changes to this project will be documented in this file.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o
projeto adota [Versionamento Semântico](https://semver.org/lang/pt-BR/). A partir
daqui, o [Release Please](https://github.com/googleapis/release-please) escreve as
seções `## [X.Y.Z]` automaticamente a partir dos Conventional Commits — não edite
este arquivo à mão.

## [1.1.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.0.0...v1.1.0) (2026-07-01)


### Features

* add structured logging with the logger package ([7873006](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/7873006668da248e0bebb7ae4a1e70ee3131f6d7))
* automatic versioning with release-please and in-app version ([0c1b2e3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0c1b2e374ede8d5d4435ce1a714c3bdffc9675cc))
* load runtime config from .env via flutter_dotenv ([223d507](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/223d5073d20f691296294124df0d15e9de742ed4))


### Bug Fixes

* prevent keyboard overflow in bottom-sheet forms ([fbd4c83](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fbd4c83cca09d02c757ef61f4806f75b9670ad76))

## [1.0.0] - 2026-07-01

### Features

- App inicial SaldoCerto (Flutter + Supabase).
- Autenticação por e-mail/senha e Google (Supabase OAuth).
- Onboarding: definição de salário mensal + categorias iniciais.
- Orçamento por categorias personalizadas com limite mensal.
- Lançamentos (despesas/receitas) por mês, com exclusão.
- Contas fixas mensais (recorrentes).
- Painel com saldo, gráfico de gastos por categoria e progresso do orçamento.
