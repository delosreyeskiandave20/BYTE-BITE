// Loads the Firebase JS SDK here so FlutterFire does not inject inline
// scripts, which lets script-src in the CSP leave out 'unsafe-inline'.
// The SDK is served by this site: scripts/vendor_firebase.py copies it
// into web/firebasejs/. FIREBASE_JS_VERSION must equal
// supportedFirebaseJsSdkVersion in the firebase_core_web package that
// pubspec.lock pins, and the copied version.
const FIREBASE_JS_VERSION = '13.1.0';
const base = new URL(`firebasejs/${FIREBASE_JS_VERSION}/`, import.meta.url).href;

try {
  // firebase-app.js first: the other bundles import it.
  window.firebase_core = await import(base + 'firebase-app.js');
  const [auth, firestore, storage, appCheck] = await Promise.all([
    import(base + 'firebase-auth.js'),
    import(base + 'firebase-firestore-pipelines.js'),
    import(base + 'firebase-storage.js'),
    import(base + 'firebase-app-check.js'),
  ]);
  window.firebase_auth = auth;
  window.firebase_firestore = firestore;
  window.firebase_storage = storage;
  window.firebase_app_check = appCheck;
} catch (error) {
  console.warn('Firebase SDK did not load; the app starts without it.', error);
  delete window.firebase_core;
} finally {
  const flutter = document.createElement('script');
  flutter.src = 'flutter_bootstrap.js';
  flutter.async = true;
  document.body.append(flutter);
}
