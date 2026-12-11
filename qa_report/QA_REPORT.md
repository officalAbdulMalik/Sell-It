# Merkat app: end-to-end verification (iOS simulator, guest + logged in)

Date: 11 Dec 2026 · Device: iPhone 16e simulator · Branch `abdulmalik` with the uncommitted changes in place.
Checked against `Sell_It_Full_App_Test_Cases.xlsx` (303 cases: 163 Done, 130 Pending, 11 Error).
No code was changed. Screenshots are in this folder.

**Not tested yet (needs a login):** Sell / create ad, Chat, My Ads, Account settings, change password, notifications, Contact Support. These all stop at the Login sheet in guest mode. Items below marked "code" were confirmed by reading the code, not by running them.

## Fixed (from the Error list)
| Case | Result |
|---|---|
| HOME-06 location lost after app kill | Fixed. Location survives kill and relaunch (03) |
| HOME-10 See All only filters phones | Fixed. Electronics See All shows electronics (05) |
| SRCH-15 Nearest doesn't ask permission | Fixed. Permission prompt shows (06) |
| ACC-50 wrong current password logs out | Fix is in the uncommitted changes (401 from change-password no longer logs out). Code only, not run |
| ACC-02 Increase ad limit error | Hidden from the profile, not fixed. Promote Ad is hidden too |

## Still broken (from the Error / Pending list)
| Case | What's wrong |
|---|---|
| AUTH-09, AUTH-37 Google sign-in | Account picker opens, but the Google client IDs in `social_auth_service.dart` and `Info.plist` belong to the old Firebase project (497495101884). The new `GoogleService-Info.plist` (merkat-5a09c) has no CLIENT_ID / REVERSED_CLIENT_ID, and Android `google-services.json` has no Android OAuth client / SHA. Sign-in can't complete until these are regenerated. The service also prints Google/Firebase tokens to the log |
| CREATE-03 shutter starts video | Confirmed in the app: step 1/4 shows only a red record button, and on the simulator it says "Error: Camera not available" (14) |
| CREATE-05 choose from library | Confirmed in the app: no gallery/library option on mobile, so an ad can't be created without a camera (14) |
| CREATE-06 max 5 media | Code: `pickMultiImage` has no limit |
| CREATE-15 price in words / thousands | Code: price edits use the generic text dialog, no number keyboard, no Rs or separators, no words |
| ACC-38, ACC-42 current location in addresses | Confirmed in the app: "Detected: Brooklyn, New York" while the simulator is in Islamabad; results are Brooklyn / Downtown Dubai / Austin; search hint says "United States" (17). Code: "Use my current location" is hardcoded to "Brooklyn, New York" and the city list is fake (Brooklyn, Dubai, Austin) in `city_search_bottom_sheet.dart` and `address_dialogs.dart` |

## New issues found
1. **Red error inside a search result card**: "A VideoPlayerController was used after being disposed", after going back from an ad's details (12). Shared video cache disposes a controller another card still uses.
2. **Raw server error shown**: Nearest sort + location "Anywhere" shows "Invalid Request: sortBy=nearest requires lat and lng query parameters." (09)
3. **Nearest returns 0 results** with no hint; it behaves like a radius filter (07).
4. **Filters**: no live "Show N results" count (SRCH-23/24), badge shows "2" with nothing visibly selected, filter location says Peshawar while home says Lahore, "Rs0" missing a space (08).
5. **See All ignores the home location** (Lahore selected, Peshawar ads shown) (05).
6. **Splash still says "Sell it"** instead of Merkat (01), hardcoded in `splash_screen.dart`.
7. **Home**: "Welcome back, User" in guest mode; black bands at top and bottom on home/search; category labels wrap ("Electronic s"); category grid clipped on the right (02).
8. **Broken media**: Lahore ads (e.g. HP Laptop) show broken-image placeholders, and ad details says "Could not load video" (04, 10).
9. **Ad details has no Photos tab**, only Overview / Details (AD-08) (10).
10. **Open in Maps** opens maps.apple.com in an in-app browser, not the Maps app; the sheet uses a radio button labelled "Cancel" plus Continue (11).
11. **Help Center FAQs are placeholder text** about "AI products" (13). "No result → Contact Support" requires login.
12. **Locations sheet shows "Detected: Select Location"** placeholder text.
13. **Login sheet shows the title "Login" twice.**
14. **Video compression is turned off** in `media_pipeline_service.dart` (raw files uploaded), although `CREATE_AD_MEDIA_PIPELINE_PLAN.md` says it's implemented.
15. **Notification permission prompt** appears over a blank grey screen before the splash.
16. Home scroll position isn't always kept after coming back from an ad.

## Logged-in checks (account signed in on the simulator)
Fixed / working:
- **ACC-50 wrong current password**: shows "Incorrect current password" and the user stays logged in (19). Minor: the message keeps the raw prefix "Unauthorized Request:".
- Notification settings toggles are saved after leaving and coming back.
- Favourite (heart) works from search results and shows on the ad page.
- Change password, Help & Support, Notifications ("No notifications yet") all open.

New issues:
17. **Manage Account: "Show phone number in ads" has no switch on mobile**; it's just text (tablet has it) (18). `manage_account_screen.dart`.
18. **Greeting mismatch**: My Ads says "Good Morning 👋" while Chat says "Good afternoon 👋" at the same time, with different capitalisation (15, 16).
19. **My Ads empty state** ("No Ads Yet") has no "Post an ad" button; Conv. Rate flips from "0%" to "0.0%" after loading (15).
20. **Help Center sheet from Account can't be scrolled to the end**: the last FAQs and the Contact Support buttons sit under the bottom nav bar. It is opened without `useRootNavigator: true` (the home "i" button uses it) (20). `help_and_support_screen.dart`.
21. **Tab screens show a black status bar with no clock** (Home, Chat, My Ads, Account); pushed screens show the normal one. Account profile card also touches that band.
22. **Security: the login token is printed to the log** at startup (`=== AUTH_TOKEN ===`), plus full API responses including phone numbers.

Couldn't test: editing/deleting/promoting an ad and My Ads details (the account has 0 ads and ads can't be created on the simulator), chat threads (no conversations; I didn't message any sellers).

`flutter analyze`: 0 errors, 267 warnings/infos (mostly unused imports).
