/// Compile-time feature flags.
///
/// These are `const bool` on purpose: a flag flip is a one-line, one-commit,
/// fully reversible change, and the tree-shaker drops the disabled branch from
/// release builds. Use them to ship an experiment behind a switch that can be
/// reverted without touching the feature's code.
library;

/// The "Saldo seguro hoje" card on the dashboard — the reversible experiment
/// behind the product repositioning ("saiba quanto pode gastar hoje, sem pedir
/// seu banco"). Flip to `false` to hide the card without removing its provider
/// or widget.
const bool kSafeToSpendToday = true;

/// Master switch for AdMob banners. The Council rejected ads unanimously (they
/// betray a save-money app's context), so they're off. Flip to `true` to bring
/// the banner + upsell card back.
const bool kAdsEnabled = false;
