# Social login

| Provider | Code | Firebase (checked 29 Dec 2026) | Button |
|---|---|---|---|
| Google | ready | on; njia.keevana.com is an authorised domain | shown |
| Facebook | ready | not set up | hidden |
| Apple | ready | not set up | hidden |

Buttons come from the build flag `SOCIAL_LOGINS` (default `google`):
`flutter build web --dart-define=SOCIAL_LOGINS=google,facebook,apple`. Add a provider only after its Firebase set-up is
done, otherwise the button leads to an error.

## Switch on Facebook (Philipp)
1. developers.facebook.com → create an app with the use case "Authenticate and request data from users with Facebook Login".
2. Facebook Login → Settings → Valid OAuth redirect URIs: `https://njia-prod.firebaseapp.com/__/auth/handler`.
3. App settings → Basic: privacy policy `https://njia.keevana.com/privacy/`, data deletion `https://njia.keevana.com/delete-account/`.
4. Firebase console → Authentication → Sign-in method → Facebook: paste App ID and App secret there (never into the repo or a chat).
5. Set the Meta app to Live. Until then only people listed as testers can log in.

## Switch on Apple (Philipp or Zunair, needs the Apple Developer account)
1. Identifiers → App ID `com.revana.njia`: enable Sign in with Apple. Create a Services ID for the web with domain
   `njia-prod.firebaseapp.com` and return URL `https://njia-prod.firebaseapp.com/__/auth/handler`.
2. Create a Sign in with Apple key. Firebase console → Sign-in method → Apple: Services ID, team ID, key ID, key.
3. In Xcode add the capability "Sign in with Apple" to Runner.
The App Store rules (guideline 4.8) ask for a privacy-friendly login such as Apple when an app offers Google or Facebook,
so do this before the iOS release.

## Before the store builds
- Android: add the SHA-1 and SHA-256 of the signing key in Firebase → Project settings → Android app.
- iOS: the URL scheme for the login return is in `Info.plist`; test Google on a real iPhone. If the provider flow fails for
  Google, use the package `google_sign_in`.
- Add Facebook and Apple to `app/web/privacy/index.html` and to the Play data-safety answers when they go live.
- The Google button uses a plain icon; replace it with Google's official button asset before a brand review.

## Behaviour
- First social login creates the account and the profile (`ensureProfile`).
- One account per e-mail: if the e-mail already belongs to another login, the user is told to use that one.
- Accounts without a password do not see the password form in Profile.
