# Prototype v9 (28 December 2026)

Requested by Philipp on 28 December 2026. File: `app/prototype/njia.html`, live at https://claude.ai/artifact/X1ZHUwPKPKV7CEtbBizSMZ.
The Flutter app still shows v8. Port after Philipp's OK.

## What changed

| Area | v9 behaviour |
| --- | --- |
| Access | `tier`: guest (one goal, cockpit only) · free (one goal, all pages except Jobs and goal comparison) · plus ($5 a month: Jobs, up to 5 goals, `#compare`). Locked pages show one gate screen. |
| Start guide | Six steps before any account: about you, education, dream job, country (three wishes → three matches), languages and experience, money and time. Creates profile + goal; the plan starts from the student's stage (`school`, `done`, `uni`, `grad`) and graduation year. |
| Origin | Sierra Leone or Zimbabwe (`profile.origin`); changes embassy, exams, example universities. Destinations are the ten countries only, no home-country goals. |
| Cockpit | "This week" removed; "Keep this plan" card for guests. |
| Ask Njia | Once closed it never opens by itself again, on any page or after a reload (`botOff`). The round button still opens it. |
| Next milestone | 14 essentials as one short list ordered by date (`CRUC`); everything else under "Good to know and do" (closed). Items can be handed to Njia (`HANDTO` maps item → service), one by one or all. |
| Big picture | Each percentage is the sum of listed items with points (`poolItems`); items can be ticked there. Background information is under "Good to know". |
| Finances | Tabs My budget · Close the gap · Scholarships. The student sets savings, monthly saving, family money and work hours (capped at the legal limit of the country), can try another study country and set single years. Line chart with values and their origin per year (hover, touch, arrow keys). "Get help from a coach". |
| Countries (new) | `#countries`: ten countries, sort, detail page, comparison of two, planned partner universities. The fit score never uses partner status. |
| Visa | Both origins × ten countries: where to apply, fee, money to show, requirements, source links, "Checked" or "Estimate" per fact. |
| Jobs | Only the ten countries. |
| Njia Assist (new) | `#assist`: paid services and bundles, what Njia cannot do, how the visa file service works. Requests only, no payment. |
| Phone | Roadmap as a list below 700 px, map drawn for portrait, chart details below the chart, dialogs as bottom sheets, larger touch targets. Tested at 360, 390, 760 and 1440 px. |

## Facts for the seed (verify in the review queue)

- Read on official pages on 28 Dec 2026: UK £558 fee, £1,203 / £1,570 a month for up to 9 months, 28 days; Germany €11,904, €75; Norway NOK 15,488 a month, NOK 170,368 a year (2026/27); Italy €50 study visa (embassy Harare); submission places marked `"o"` in `APPLY`.
- Everything marked `"e"` in `APPLY` / `VI` and all of `CD` (living costs, wages, salaries, ratings) is an estimate → `trust: "estimate"`.
- The seed still has older values for the UK (£10,224, £524), Norway (NOK 151,690), the Netherlands and Finland.
- `PART` lists universities that publish that they work with recruitment partners. **No agreement is signed.** Keep the label "Planned partner" until there is one, and keep the commission notice.

## Tasks for the port

1. Schema: `profile.origin`, `profile.stage`, `profile.tier` (server-written only), goal `money`, `handedOver`, `serviceRequests`; country overview fields; corridors `ZW-*`.
2. Firestore rules: goal count and `jobs` read depend on the tier. Set the tier only from a payment webhook.
3. Engine: start from stage and graduation year; money model per goal (JS first, then Dart, then the fixture).
4. Guest mode: anonymous sign-in or local goal, linked to the account on sign-up.
5. Payments: store billing for Plus on iOS and Android; services are requests first, invoice after a written offer.
6. Jobs feed: Adzuna for GB, DE, NL, FR, IT, AT; Jooble key for IE, HU, FI; NAV feed token for NO.
7. Screens as in the table above; keep the phone layouts.

## Update 29 December 2026
Proof of money corrected: France EUR 877.50 a month (EUR 10,530 a year, was 615 a month), Italy EUR 10,179.85 a year plus about EUR 500 for the return (was about 6,100). Sources: settlebuddy.io (citing Service-Public.fr and the Italian consulates), lifesetoverseas.com (linking Campus France). Still marked as estimate: older pages give the lower amounts, confirm with the embassies. The seed files and the live app still hold the old values.

## Hosting layout since 29 December 2026
- `njia.keevana.com/` shows prototype v9 (copy of `app/prototype/njia.html`; "I have an account" links to `/app/`; not indexed by search engines).
- `njia.keevana.com/app/` is the Flutter app. Build it with `flutter build web --release --base-href /app/` and place it in `app/build/web/app/` on branch `web-build`.
- `/privacy/` and `/delete-account/` stay at the top level. `/v9/` is the earlier preview link.
- When v9 is ported to Flutter, move the app back to `/`.

## Phone menu and install (29 December 2026)
- Phone: "More" opens a side drawer from the right (`menuOn`, `menuOff`, `.mnav`) with the same groups as the desktop navigation. It closes with the cross, a tap beside it, a swipe to the right, Escape or the phone's back button.
- `njia.keevana.com/` can be installed as an app from the browser (web app, no store). Files: `app/prototype/site/` (manifest, `sw.js`, Apple icon). "Install the app" is in the phone menu and on the start screen; it only shows on the hosted site and while the app is not installed.
- `sw.js` handles only `/`, the icons and the fonts, never `/app/`. The page comes from the network first and from the cache when offline or slower than 4 seconds.
- Build the hosted page: `node app/prototype/build-site.mjs <folder>` (e.g. `app/build/web` on branch `web-build`). Don't edit `index.html` there by hand.
