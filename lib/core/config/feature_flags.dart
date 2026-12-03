/// Compile-time feature flags.
///
/// These are `const bool` on purpose: a flag flip is a one-line, one-commit,
/// fully reversible change, and the tree-shaker drops the disabled branch from
/// release builds. Use them to ship an experiment behind a switch that can be
/// reverted without touching the feature's code.
library;

/// The "Saldo seguro hoje" card on the dashboard — the reversible experiment
/// behind the product repositioning ("know how much you can spend today, without
/// asking your bank"). Flip to `false` to hide the card without removing its provider
/// or widget.
const bool kSafeToSpendToday = true;

