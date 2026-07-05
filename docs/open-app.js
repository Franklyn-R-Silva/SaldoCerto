// Best-effort deep link back into the SaldoCerto app after the user confirms
// their e-mail. On mobile it reopens the app via the custom scheme; on desktop
// it does nothing (the visible "Abrir o SaldoCerto" button is the fallback).
(function () {
  var deepLink = 'com.franklyn.saldocerto://login-callback';
  var isMobile = /Android|iPhone|iPad|iPod/i.test(navigator.userAgent);
  if (isMobile) {
    // Small delay so the confirmation message is visible before the app opens.
    setTimeout(function () {
      window.location.href = deepLink;
    }, 800);
  }
})();
