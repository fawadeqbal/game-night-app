# Store listing and privacy answers

What to paste into Play Console and App Store Connect. The answers follow the [privacy policy](https://play.fawadiqbal.dev/privacy/): when one changes, change the other. Nothing here has been submitted.

## Listing

| | English | اردو |
|---|---|---|
| Name (30) | Game Night: Carrom & Dice | گیم نائٹ: کیرم اور ڈائس |
| Subtitle, App Store (30) | Board games with friends | دوستوں کے ساتھ بورڈ گیمز |
| Short description, Play (80) | Carrom, Snakes, dice and Kat with friends. Online, nearby or against the phone. | کیرم، سانپ سیڑھی، ڈائس اور کاٹ دوستوں کے ساتھ۔ آن لائن، پاس بیٹھ کر یا فون سے۔ |
| Keywords, App Store (100) | carrom,snakes,ladders,dice,morris,kat,friends,offline,multiplayer,board,family,room | |

**Full description, English**

> Four games for the people you like playing with.
>
> - Carrom, one on one or in teams of two. You pick your partner.
> - Snakes and ladders on a wooden board, with three levels of snakes.
> - Double six, a dice chase like cricket: set a target, chase it, settle ties in a super over.
> - Kat, the old game of three in a row (Nine Men's Morris).
>
> Send a link on WhatsApp and your friends are in the room. Sit together without internet and play over the same Wi-Fi or a hotspot. Or play against the phone, anywhere.
>
> Talk while you play, start a club, run a tournament, climb the season table. Every online roll happens on our server, so nobody can fake one, and you can check the dice yourself in Settings.
>
> Free, with no ads and nothing to buy for real money. Coins and gems only exist in the game and can't be turned into money. In English and Urdu.

**Full description, Urdu**

> چار گیمز، ان لوگوں کے لیے جن کے ساتھ کھیلنے کا مزہ آتا ہے۔
>
> - کیرم، ایک کے مقابلے میں ایک یا دو دو کی ٹیم۔ پارٹنر آپ خود چنیں۔
> - سانپ سیڑھی، لکڑی کے بورڈ پر، سانپوں کے تین لیول کے ساتھ۔
> - ڈبل سکس، کرکٹ کی طرح ڈائس کا چیز۔
> - کاٹ، تین ایک لائن میں لانے کا پرانا گیم۔
>
> واٹس ایپ پر لنک بھیجیں اور دوست روم میں آ جائیں۔ انٹرنیٹ نہ ہو تو ایک ہی وائی فائی یا ہاٹ اسپاٹ پر ساتھ بیٹھ کر کھیلیں۔ یا فون کے خلاف کھیلیں، کہیں بھی۔
>
> مفت، بغیر اشتہار کے۔ سکے اور جواہرات صرف گیم کے اندر ہیں، انہیں اصلی پیسوں میں نہیں بدلا جا سکتا۔

| | |
|---|---|
| Category | Games, Board |
| Privacy policy | https://play.fawadiqbal.dev/privacy/ |
| Delete account (Play asks for a page) | https://play.fawadiqbal.dev/delete-account/ |
| Support | https://play.fawadiqbal.dev/contact/ |
| Age | 13 and over. Not in the Play "Families" programme or the App Store "Kids" category |

## Age rating questions

| Question | Answer |
|---|---|
| Players talk to each other (text, voice), or share pictures | Yes: room chat, voice, profile photos |
| Ways to report and block | Yes: report, mute and block, on every profile and in the room |
| Real-money gambling | No |
| Simulated gambling | Yes, to be safe: rooms can have a stake of play coins, and lucky boxes and the wheel give play items by chance |
| Buying with real money, ads | No |
| Violence, sex, drugs, bad language | No |
| Location shared with others | No |

## What the app collects

Encrypted on the way: yes. Players can ask for deletion: yes, in the app (Settings, Delete account) and on the page above. Sold, or used for ads or tracking: no, so the App Store tracking question is **No**.

| Data | Play Data safety | App Store label | Linked to the player | Why | Required |
|---|---|---|---|---|---|
| Email | Personal info, Email | Contact Info, Email | Yes | Account | No, guests have none |
| Player name | Personal info, Name | User Content, Gameplay | Yes | App works | Yes |
| Account number | Personal info, User IDs | Identifiers, User ID | Yes | App works, account | Yes |
| Profile photo | Photos and videos, Photos | User Content, Photos | Yes | App works | No |
| Room chat | Messages, Other in-app messages | User Content, Other | Yes | App works | No |
| Voice | Not collected: goes between phones, or through a relay that keeps nothing | Not collected | | | |
| Games, scores, coins | App activity, Other actions | User Content, Gameplay | Yes | App works, fair play | Yes |
| Crashes | App info, Crash logs | Diagnostics, Crash Data | Yes, by account number | Fixing problems | Yes |
| Installation number (Crashlytics) | Device or other IDs | Identifiers, Device ID | Yes | Fixing problems | Yes |

Shared with other companies: no. Supabase, Google (crash reports), GitHub and the voice relay only work for us, which neither store counts as sharing.

## Permissions Play may ask about

| Permission | Why |
|---|---|
| Microphone | Voice in a room. Asked on the first tap on Join voice |
| Nearby devices, and Location up to Android 12 | Finding friends' phones for Play nearby. Asked when it is opened. The place itself is never read |
| Bluetooth on iPhone, Nearby devices on Android | Bump to play: seeing the phone held next to this one. Off until the player turns it on. The name goes only to a phone that is close |
| Camera, only on iPhone | Reading a friend's QR code. Asked on the first scan. No picture is kept. On Android, Google Play services show the camera, so the app needs no permission |

## Before submitting

- [ ] Migration 0080 is live, so Delete account works in the app.
- [ ] The privacy policy names the microphone (it says today that the app doesn't use it).
- [ ] A test account for the reviewers, with a friend and a room to look at.
- [ ] Screenshots per phone size, from the last build.
- [ ] A person whose first language is Urdu has read the Urdu text.
