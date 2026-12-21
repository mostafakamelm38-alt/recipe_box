# ابدأ من هنا (بالترتيب)

المشروع اسمه **Recipe Box**، وبيشتغل على DummyJSON. مفيش API key ومفيش secrets
خلاص: أي حد يفتح الكود أو الـ APK مش هيلاقي فيه حاجة تخصك.

1. نزّل Flutter واتأكد إنه شغال: `flutter --version` (3.22 أو أحدث).
2. فك ضغط `recipe_box.zip` وافتح فولدر `recipe_box` في VS Code.
3. جوه الفولدر، في التيرمنال، نفّذ **مرة واحدة بس**:

   ```
   flutter create .
   ```

   الأمر ده بيضيف فولدرات المنصات (`android/` و`web/` و`ios/`) اللي بتتولد
   حسب نسخة Flutter عندك. **مش بيلمس فولدر `lib/` ولا ملفات المشروع**، فالكود
   بتاعنا بيفضل زي ما هو. من غيره `flutter run` و`flutter build apk` مش هيشتغلوا.

4. نزّل الباكدجات:

   ```
   flutter pub get
   ```

5. شغّل التطبيق:

   ```
   flutter run -d chrome
   ```

   أو على موبايل/إيموليتر متوصل:

   ```
   flutter run
   ```

   أول حاجة هتظهر: شاشة splash، وبعدها login. اكتب أي اسم (3 حروف على الأقل)
   وأي باسورد (6 حروف على الأقل) واضغط **Sign in**.

6. جرّب بنفسك الحاجات اللي هيتسأل عنها:
   - انزل لتحت في الـ home: اللستة بتزيد لوحدها (pagination بـ skip/limit).
   - اضغط على tag من الشرائط اللي فوق: اللستة بتتفلتر.
   - اسحب لتحت: refresh.
   - اضغط على أي وصفة: صفحة التفاصيل (image + rating + ingredients + instructions).
   - اضغط على القلب: المفضلة. اقفل التطبيق وافتحه تاني: المفضلة موجودة.
   - جرّب البحث (اكتب pizza واستنى نص ثانية، فيه debounce).
   - زرار **Add recipe**: فورم كامل، وبيـPOST على `/recipes/add` وبيوريك الرد.
   - بدّل الوضع الليلي من الأيقونة فوق.

7. ابنِ الـ APK:

   ```
   flutter build apk --release
   ```

   الملف: `build/app/outputs/flutter-apk/app-release.apk`

8. اقرأ `EXPLANATION-AR.md` قبل المناقشة (فيه شرح كل ملف و15 سؤال متوقع).

## لو حصلت مشكلة

| الرسالة | الحل |
| --- | --- |
| `Error: No pubspec.yaml file found` | أنت في فولدر غلط. اعمل `cd recipe_box` الأول. |
| `Target file "lib/main.dart" not found` | نفس الحاجة: الفولدر غلط. |
| `Could not find a command named "create"` | Flutter مش متسطّب صح؛ جرّب `flutter doctor`. |
| صور الوصفات مش بتظهر | محتاج إنترنت؛ والصور من `cdn.dummyjson.com`. |
| `No internet connection...` جوه التطبيق | ده error state مقصود من الـ service، وفيه زر Try again. |
| `Gradle task assembleDebug failed` | جرّب `flutter clean` وبعدها `flutter pub get` وبعدها شغّل تاني. |

## ملاحظة مهمة عن التسليم

الـ APK بيتوزّع، فأي حاجة مكتوبة في الكود بتتقرا. المشروع ده مفيهوش أي مفتاح،
فمفيش مشكلة ترفعه على GitHub أو تبعت الـ APK للمصحح.
