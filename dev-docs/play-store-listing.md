# Ficha da Play Store — SaldoCerto (rascunho)

Textos e recursos para a ficha na Google Play Console. Limites: **título** ≤ 30
caracteres, **descrição curta** ≤ 80, **descrição completa** ≤ 4000. Idioma
padrão sugerido: **pt-BR**; en/es como traduções.

---

## Português (pt-BR) — idioma padrão

**Título** (≤30)
```
SaldoCerto: Gastos e Orçamento
```

**Descrição curta** (≤80)
```
Organize seu salário, controle gastos e veja quanto realmente sobra no mês.
```

**Descrição completa** (≤4000)
```
O SaldoCerto ajuda você a saber, a qualquer momento, quanto ainda pode gastar no mês — sem planilhas.

Comece pelo seu salário, distribua em categorias de orçamento e registre despesas e contas fixas. O app calcula automaticamente o seu “saldo certo”: o que sobra depois dos compromissos do mês.

RECURSOS
• Saldo do mês em destaque: salário + receitas − despesas − contas fixas.
• Orçamento por categoria, com limite, cor e ícone — e alerta ao passar do limite.
• Contas fixas (aluguel, assinaturas) com lembretes antes do vencimento.
• Parcelas: divida uma compra em vezes e acompanhe cada parcela por mês.
• Carteiras e cartões: separe seu dinheiro por conta e veja o saldo real.
• Transferências entre carteiras, sem inflar seus gastos.
• Metas de economia: defina objetivos e acompanhe o progresso.
• Relatórios e gráficos: gastos por categoria e tendência dos últimos meses.
• Calendário financeiro e insights automáticos sobre seus hábitos.
• Funciona offline: registre sem internet e sincronize depois.
• Bloqueio por biometria e modo privado para ocultar valores.
• Sem anúncios com uma compra única (opcional).
• Disponível em português, inglês e espanhol.

Seus dados ficam protegidos com autenticação e regras de acesso por usuário (Row Level Security). Você pode excluir sua conta e todos os dados a qualquer momento, direto no app.

Baixe o SaldoCerto e assuma o controle do seu dinheiro.
```

---

## English (en)

**Title**
```
SaldoCerto: Budget & Expenses
```

**Short description**
```
Organize your salary, track spending, and see what's really left this month.
```

**Full description**
```
SaldoCerto helps you know, at any moment, how much you can still spend this month — no spreadsheets.

Start from your salary, split it into budget categories, and log expenses and fixed bills. The app automatically computes your balance: what's left after the month's commitments.

FEATURES
• Month balance front and center: salary + income − expenses − fixed bills.
• Budget by category, with limit, color and icon — plus an alert when you go over.
• Fixed bills (rent, subscriptions) with reminders before the due date.
• Installments: split a purchase and track each parcel month by month.
• Wallets and cards: separate your money by account and see the real balance.
• Transfers between wallets, without inflating your spending.
• Savings goals: set targets and track progress.
• Reports and charts: spending by category and a multi-month trend.
• Financial calendar and automatic insights about your habits.
• Works offline: log without a connection and sync later.
• Biometric lock and private mode to hide amounts.
• Ad-free with a one-time purchase (optional).
• Available in Portuguese, English and Spanish.

Your data is protected with authentication and per-user access rules (Row Level Security). You can delete your account and all data anytime, right in the app.

Download SaldoCerto and take control of your money.
```

---

## Español (es)

**Título**
```
SaldoCerto: Gastos y Presupuesto
```

**Descripción corta**
```
Organiza tu salario, controla gastos y mira cuánto te queda realmente al mes.
```

**Descripción completa**
```
SaldoCerto te ayuda a saber, en cualquier momento, cuánto puedes gastar este mes — sin hojas de cálculo.

Empieza por tu salario, repártelo en categorías de presupuesto y registra gastos y cuentas fijas. La app calcula automáticamente tu saldo: lo que queda tras los compromisos del mes.

FUNCIONES
• Saldo del mes destacado: salario + ingresos − gastos − cuentas fijas.
• Presupuesto por categoría, con límite, color e icono — y alerta al pasarte.
• Cuentas fijas (alquiler, suscripciones) con recordatorios antes del vencimiento.
• Cuotas: divide una compra y sigue cada cuota mes a mes.
• Carteras y tarjetas: separa tu dinero por cuenta y mira el saldo real.
• Transferencias entre carteras, sin inflar tus gastos.
• Metas de ahorro: define objetivos y sigue el progreso.
• Informes y gráficos: gastos por categoría y tendencia de varios meses.
• Calendario financiero e insights automáticos sobre tus hábitos.
• Funciona sin conexión: registra sin internet y sincroniza después.
• Bloqueo biométrico y modo privado para ocultar importes.
• Sin anuncios con una compra única (opcional).
• Disponible en portugués, inglés y español.

Tus datos están protegidos con autenticación y reglas de acceso por usuario (Row Level Security). Puedes eliminar tu cuenta y todos los datos cuando quieras, desde la app.

Descarga SaldoCerto y toma el control de tu dinero.
```

---

## Recursos gráficos necessários (Play Console)

| Recurso | Especificação | Status |
|---|---|---|
| Ícone do app | PNG 512×512, 32-bit | Gerar a partir de `assets/images/` |
| Feature graphic | PNG/JPG 1024×500 | **Falta criar** |
| Screenshots de celular | 2 a 8, PNG/JPG, min. 320px, proporção 16:9 ou 9:16 | Capturar (Dashboard, Transações, Orçamento, Relatórios, Metas) |
| Screenshots de tablet (opcional) | 7" e 10" | Opcional |

> Dica: capture os screenshots com dados de exemplo representativos (não vazios) e
> com o **modo privado desligado** para os valores aparecerem.

## Categorização e formulários

- **Categoria**: Finanças.
- **Tags**: orçamento, controle financeiro, gastos, despesas, economia.
- **Público-alvo / anúncios**: sem anúncios; público adulto geral.
- **Classificação de conteúdo**: responda o questionário (app financeiro, sem
  conteúdo sensível → tende a "Livre / Everyone").

## Segurança dos dados (Data Safety) — o que declarar

- **Dados coletados**: e-mail (autenticação); informações financeiras inseridas
  pelo usuário (salário, transações, orçamentos, metas).
- **ID de publicidade (Advertising ID)**: **sim** — o AdMob usa para exibir
  anúncios (a permissão `AD_ID` está no manifest). Declare em "IDs de dispositivo
  ou outros".
- **Finalidade**: funcionalidade do app / conta; e **publicidade/marketing** para
  o advertising ID.
- **Compartilhamento com terceiros**: o AdMob (Google) recebe o advertising ID
  para anúncios; se o Firebase Crashlytics estiver ativo, relatórios de erro — sem
  dados financeiros — vão para o Google (declarar "diagnósticos/crash logs"). Os
  dados financeiros ficam no Supabase do desenvolvedor.
- **Criptografia em trânsito**: sim (HTTPS/Supabase).
- **Exclusão de dados**: o usuário pode excluir a conta e os dados no próprio app
  (Configurações → Conta → Excluir conta) — informe também o link/rota no
  formulário de exclusão de dados.
- **Política de Privacidade**: URL pública de `docs/privacy-policy.html` — **precisa
  mencionar anúncios (AdMob) e a compra dentro do app**.

## Compra dentro do app

- **`premium_remove_ads`** — não consumível — **R$ 4,99** (remove os anúncios).
- **`premium_pro`** — não consumível — **R$ 9,99** (remove os anúncios + recursos
  futuros).
- Criar em **Play Console → Monetização → Produtos no app**; testar numa faixa
  interna com testador de licença.
