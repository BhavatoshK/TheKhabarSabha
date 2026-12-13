# The Khabar Sabha – Android App 📲

Flutter mein bana native news app. Khabrein seedha **thekhabarsabha.com** se aati hain,
isliye site par post publish hote hi woh app mein bhi dikh jaati hai. App ke liye alag
se kuch post nahi karna padta.

## App mein kya-kya hai
- **होम**: upar ghoomne wala "मुख्य खबर" slider, neeche tabs: ताज़ा, राष्ट्रीय, नौकरी, खेल, व्यापार, मनोरंजन, विज्ञान व तकनीक, धर्म
- **राज्य**: saare 24 rajyon ki alag list
- **नौकरी**: सरकारी नौकरी, प्राइवेट नौकरी, रिजल्ट व एडमिट कार्ड
- **🎧 खबर सुनें**: koi bhi khabar Hindi awaaz mein sun sakte hain. Phone ka Google TTS use hota hai, free hai aur offline bhi chalta hai. Settings mein awaaz ki speed set hoti hai.
- **अ- / अ+**: akshar chhote-bade karne ka option (80% se 160% tak)
- **डार्क मोड**: लाइट / डार्क / फ़ोन जैसा
- **🔖 सेव्ड**: khabar save karo, baad mein bina internet ke padho
- **वीडियो**: YouTube @thekhabarsabha ke naye videos, saath mein subscribe button
- **🔔 ब्रेकिंग न्यूज़ नोटिफिकेशन** (OneSignal free plan)
- Search, share (har share ke saath app ka link bhi jaata hai), "ये भी पढ़ें", pull-to-refresh, infinite scroll
- Internet na ho to aakhri baar load hui khabrein dikh jaati hain

---

## Step 1: GitHub par code daalna (free, ek baar ka kaam)
App GitHub ke free server par apne aap ban jaati hai. Computer par kuch install karne ki zaroorat nahi hai.

1. https://github.com par account banayein (agar pehle se nahi hai).
2. **New repository** banayein. Naam `tks-android-app` rakhein aur **Private** chunein.
3. Repo mein **Add file → Upload files** par jaayein. Is zip ke andar ke saare files aur folders drag karke daal dein (`.github` folder bhi zaroor daalna hai), phir **Commit** dabayein.
   - Dhyaan dein: `.github` folder hidden hota hai. Agar upload na ho to GitHub Desktop app se upload karein.
4. Repo mein **Settings → Secrets and variables → Actions** kholein. Wahan **New repository secret** se `GitHub-Secrets.txt` mein likhe 4 secrets banayein.
5. **Actions** tab mein jaakar "Build TKS Android App" chalayein (**Run workflow**). 10-15 minute mein build ho jaayega.
6. Build poora hone par neeche **Artifacts** mein do files milengi:
   - `TKS-APK` mein `.apk` file hai. Ise phone mein install karke pehle khud test karein.
   - `TKS-PlayStore-AAB` mein `.aab` file hai. Yahi Play Store par upload hoti hai.

Aage se jab bhi code mein badlav push karenge, nayi build apne aap ban jaayegi.

## Step 2: Push notifications (free)
1. https://onesignal.com par free account banayein. **New App** banayein aur platform mein **Google Android (FCM)** chunein.
2. OneSignal aapse Firebase ki service-account JSON maangega. Firebase Console (free) mein project banayein, phir **Project settings → Service accounts → Generate new private key** se JSON file download karke OneSignal mein upload karein. OneSignal ki screen par yahi steps likhe aate hain.
3. **OneSignal App ID** ko GitHub secret `ONESIGNAL_APP_ID` mein daalein aur build dobara chalayein.
4. WordPress mein **Plugins → Add New → Upload** se `tks-app-push.zip` upload karke Activate karein. Phir **Settings → TKS App Push** mein App ID aur REST API Key daalein, aur "Test notification" bhej kar check karein.
   - Har post par push **nahi** jaayega, kyunki din mein 100-150 posts aati hain aur itne push se log app uninstall kar dete hain. Default settings yeh hain: sirf राष्ट्रीय category aur "ब्रेकिंग" tag wali khabrein, do push ke beech kam se kam 30 minute, din mein zyada se zyada 12 push, aur raat 11 se subah 6 baje tak koi push nahi.
   - Kisi bhi post ke edit page par "📲 App par push bhejein" tick karke us khabar ka push turant bhej sakte hain.

## Step 3: Google Play Store
1. https://play.google.com/console par developer account banayein. Ek baar $25 (lagbhag ₹2,100) lagte hain.
   - Agar **Organization** account banayenge to D-U-N-S number chahiye hoga. **Personal** account mein naya account hone par production se pehle 12 testers ke saath 14 din ka closed test zaroori hai. Iske liye 12 dosto/reporters ko tester bana dein.
2. **Create app** par jaayein. Naam: `The Khabar Sabha – Hindi News`, Language: Hindi, App type: App, Free.
3. **App content** section bharein:
   - Privacy policy URL: https://thekhabarsabha.com/privacy-policy/
   - Ads: No (abhi app mein ads nahi hain)
   - Data safety: neeche wali table dekhein
   - Content rating: questionnaire bharein, category "News"
   - Target audience: 18+
   - News app declaration: **Yes, news app**
4. **Store listing**: `play-store-listing.md` se text copy karein. App icon ke liye `assets/icon/icon.png` (512x512 mein resize karein) use karein. Kam se kam 2 phone screenshots chahiye, jo APK install karke le sakte hain. Feature graphic 1024x500 ka chahiye.
5. **Testing → Closed testing** mein `.aab` upload karein, testers jodein, 14 din chalayein, phir **Production** mein bhejein.
6. **Play App Signing** ON rakhein (default yahi hota hai). Hamari key sirf "upload key" hai.

### Data safety form ke jawab
| Sawaal | Jawab |
|---|---|
| Kya app data collect karti hai? | Haan, sirf Device or other IDs (push notification ke liye, OneSignal) |
| Data share hota hai? | Nahi |
| Encrypted in transit? | Haan (HTTPS) |
| User data delete karne ka tareeka? | Haan: app uninstall karne par ya email karke |
| Location / contacts / photos? | Nahi |

## App mein badlav karna
- Categories ya sections badalne ke liye `lib/config.dart` mein badlav karein.
- Icon badalne ke liye `assets/icon/` mein apni 1024x1024 PNG files daalein.
- Version badhane ke liye `pubspec.yaml` mein `version: 1.0.1+2` jaisa karein. Build number GitHub apne aap badhata hai.

## Signing key (bahut zaroori)
`tks-upload-keystore.jks` aur `GitHub-Secrets.txt` ko safe jagah rakhein. Inhe GitHub par upload **na** karein, sirf Secrets mein daalein.
