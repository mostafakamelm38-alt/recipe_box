# شرح مشروع Recipe Box بالعربي (قبل المناقشة)

الملف ده مكتوب علشان تجاوب على أي سؤال في الكود. اقرأه مرة كاملة، وبعدها افتح كل
ملف وأنت شايف الشرح بتاعه.

فكرة المشروع في سطرين: تطبيق وصفات بيجيب الداتا من DummyJSON، فيه تسجيل دخول محلي،
قائمة وصفات بصفحات (pagination)، فلترة بالـ tags، بحث، صفحة تفاصيل، مفضلة محفوظة على
الجهاز، فورم لإضافة وصفة بـ POST، ووضع ليلي.

---

## 1) خطوات التشغيل بالترتيب

1. `flutter --version` (3.22 أو أحدث).
2. فك ضغط المشروع، وافتح فولدر `recipe_box` في VS Code.
3. مرة واحدة: `flutter create .` (بيضيف فولدرات `android/` و`web/` حسب نسخة
   Flutter عندك، ومش بيلمس `lib/`).
4. `flutter pub get`.
5. `flutter run -d chrome` أو `flutter run` على موبايل.
6. `flutter build apk --release` → الملف في
   `build/app/outputs/flutter-apk/app-release.apk`.

أول ما يفتح: splash، وبعدها login. أي اسم 3 حروف وأي باسورد 6 حروف.

---

## 2) الشرح الكبير: العميل والسيرفر (Client / Server)

التطبيق بتاعنا **client** (عميل)، و DummyJSON **server** (سيرفر).

- العميل بيبعت **request**، والسيرفر بيرد بـ **response**.
- كل request فيه: **method** + **URL** (+ أحيانًا **body** و**headers**).
- الـ response فيه: **status code** (200 تمام، 404 مش موجود، 401 مش مسموح،
  500 مشكلة سيرفر) + **body** (غالبًا JSON).

**الـ HTTP methods اللي استخدمناها:**

| Method | معناه | فين في المشروع |
| --- | --- | --- |
| GET | هاتلي داتا | كل قوايم الوصفات والتفاصيل والـ tags |
| POST | ابعت داتا جديدة | `POST /recipes/add` |

**الـ URL والـ query parameters:**

- `https://dummyjson.com/recipes` → الـ base URL + المسار (path).
- `?limit=10&skip=20` → دول **query parameters**، بتيجي بعد علامة `?` ومفصولة بـ
  `&`. `limit` = عدد العناصر، `skip` = نتخطى كام عنصر من الأول.
- `/recipes/tag/Main%20course` → هنا القيمة جوه **المسار** نفسه (path parameter)،
  وعلشان فيها مسافة لازم تتحول لـ `%20` (ده اسمه URL encoding)، وبنعملها بـ
  `Uri.encodeComponent`.

**JSON / Map / List:**

- JSON هو نص فيه `{ "key": value }` (object) و`[ ... ]` (array).
- في Dart: الـ object بيتقري `Map<String, dynamic>`، والـ array بتتقري `List`.
- `jsonDecode` بيحوّل النص لـ Map/List، و`jsonEncode` بيعمل العكس.
- `dynamic` يعني "النوع مش معروف وقت الكتابة"، فبنتحقق منه بـ `is` قبل ما نستخدمه.

مثال من رد DummyJSON:

```json
{ "recipes": [ { "id": 1, "name": "Classic Margherita Pizza" } ], "total": 50, "skip": 0, "limit": 10 }
```

ده Map فيه key اسمه `recipes` قيمته List، وكل عنصر جواه Map.

---

## 3) شرح كل ملف

### `lib/main.dart`

- `WidgetsFlutterBinding.ensureInitialized()` لازم قبل أي حاجة async قبل `runApp`.
- `SharedPreferences.getInstance()` بتتقري مرة واحدة قبل أول frame، وبعدها بتتحقن
  في `ProviderScope` بـ `overrides`، علشان أي provider يستخدمها بشكل synchronous.
- `RecipeBoxApp` هو `ConsumerWidget`: `ref.watch(routerProvider)` بيجيب الراوتر،
  و`ref.watch(themeModeProvider)` بيجيب الوضع (فاتح/غامق)، وبيرجع `MaterialApp.router`.

### `lib/core/constants.dart`

كل الثوابت: `baseUrl` و`pageSize` (عدد الوصفات في الصفحة)، مفاتيح
`shared_preferences`، ومسارات الراوتس. الفايدة: مفيش string مكرر، ولو غيّرت مسار
بتغيّره في مكان واحد.

### `lib/core/app_exception.dart`

كلاس صغير شايل `message` مقروء للمستخدم. الـ service بيحوّل أي خطأ شبكة ليه، فالـ UI
مش عارف حاجة عن Dio ولا عن status codes.

### `lib/core/app_theme.dart`

`AppTheme.light` و`AppTheme.dark` بيرجعوا `ThemeData`. اللون الأساسي واحد
(`_seed`)، و`ColorScheme.fromSeed` بيولّد منه بالِت كاملة (ألوان أساسية، خلفية،
ألوان نص، ألوان أخطاء). كمان فيه `textTheme` و`inputDecorationTheme` و
`elevatedButtonTheme` و`snackBarTheme`. علشان كده مفيش `Color(0xFF...)` جوه أي
widget: كل widget بياخد لونه من `Theme.of(context).colorScheme`.

### `lib/models/recipe.dart`

موديل الوصفة: `id, name, image, cuisine, rating, reviewCount, ingredients,
instructions, tags, prepTimeMinutes, cookTimeMinutes, servings, difficulty,
caloriesPerServing, mealType`.

- `fromJson` بيقرأ الـ Map اللي راجع من السيرفر ويحوّله لكائن `Recipe`. كل حقل
  بيتقري بحذر (`as num?` و`?? 0`) علشان حقل ناقص ميوقعش التطبيق.
- `toJson` مطلوب علشان نحفظ المفضلة كنص JSON في `shared_preferences`.
- `ratingText` بترجع `4.6` بدل `4.634`، و`totalTimeMinutes` بترجع مجموع الوقت.

### `lib/models/recipe_page.dart`

صفحة واحدة من الوصفات: `recipes` (اللستة) + `total` (السيرفر عنده كام وصفة
إجمالًا) + `skip` + `limit`. `total` هي اللي بتقولنا فيه صفحة تانية ولا خلصنا.

### `lib/services/recipe_service.dart`

- الكلاس الوحيد اللي بيتكلم مع الشبكة. الـ constructor بياخد `Dio` اختياري (للاختبار)
  وإلا بيعمل واحد بـ `BaseOptions`.
- `BaseOptions` فيها الحاجات المشتركة بين كل request: `baseUrl`، `connectTimeout`،
  `receiveTimeout`، والـ headers. علشان كده مبنكررش اسم السيرفر في كل دالة.
- الدوال: `fetchRecipes(limit, skip)`، `searchRecipes(query)`،
  `fetchRecipesByTag(tag)`، `fetchRecipeById(id)`، `fetchTags()`، `addRecipe(body)`.
- `_get` و`_post` هما المكان الوحيد اللي فيه `try/catch` على `DioException`، وبيحوّلوه
  لـ `AppException` برسالة مفهومة.
- `_messageFor` بيفرّق بين أنواع الخطأ:
  - `connectionError` → "No internet connection"
  - `connectionTimeout / receiveTimeout / sendTimeout` → "The request timed out"
  - `badResponse` مع 404 → "We could not find that recipe"، 401/403 → "not allowed"،
    500+ → "server problem"، غير كده → "request failed (code)"
  - `cancel` و`badCertificate` → رسائل مناسبة
  - و`default` في آخر الـ switch بيمسك أي نوع جديد (زي `unknown`) فمستحيل يوقع التطبيق.
- `_parsePage` بيتأكد إن الرد Map فعلاً قبل ما يقرأ منه.

### `lib/providers/auth_provider.dart`

- `sharedPreferencesProvider` بترمي `UnimplementedError` لو محدش عمل override، وده
  مقصود: بيجبرك تحقنها في `main`.
- `AuthState` (immutable): `isReady` (اتقريت من الديسك ولا لأ)، `isLoggedIn`،
  `username`، وفيه `copyWith`.
- `AuthNotifier` بيقرا الحالة المحفوظة جوه الـ initializer
  (`super(_readSession(_prefs))`)، يعني أول state صح من أول لحظة. `login` بيحفظ
  الاسم والفلاج، و`logout` بيشيل الفلاج.

### `lib/providers/theme_provider.dart`

`ThemeModeNotifier` بيقرا الوضع المحفوظ، و`toggle()` بيبدّل بين light و dark،
و`setMode` بيحفظ الاختيار بـ `mode.name`.

### `lib/providers/favorites_provider.dart`

`FavoritesNotifier` بيقرا اللستة من `getStringList`، كل عنصر `jsonDecode` لـ
`Recipe`. `toggle` بيضيف أو يشيل، `remove` بيشيل، و`_save` بيكتب اللستة تاني
`setStringList`. أي عنصر تالف بيتجاهل بدل ما التطبيق يقع.

### `lib/providers/recipes_provider.dart`

- `recipeServiceProvider` بيوفّر instance واحد من الـ service للكل.
- `RecipesState`: `recipes`, `tags`, `isLoading` (أول صفحة), `isLoadingMore` (صفحة
  إضافية), `hasMore`, `total`, `selectedTag`, `error`، و`copyWith` فيه
  `clearError` و`clearSelectedTag` علشان نقدر نفضيهم.
- الـ constructor بيبدأ بـ `isLoading: true` وبيشغّل `loadFirstPage()` في
  `Future.microtask` علشان أول request يبدأ بعد البناء (مش أثناءه).
- `loadFirstPage()` بتستبدل اللستة، و`selectTag(tag)` بتفضّي اللستة وتبدأ من الأول
  بالفلتر الجديد (أو `null` = كل حاجة)، و`loadMore()` بترجع فورًا لو فيه تحميل شغال
  أو مفيش صفحات، وإلا بتجيب `skip = عدد اللي عندنا` وبتضيف على اللستة.
- `hasMore = merged.length < page.total` → لما عدد اللي عندنا يوصل `total` بنوقف.
- `_loadTagsOnce` بتجيب الـ tags مرة واحدة؛ لو فشلت مفيش مشكلة، اللستة بتشتغل عادي.

### `lib/providers/search_provider.dart`

- `SearchState`: `query`, `results`, `isLoading`, `hasSearched`, `error`.
- `onQueryChanged` هي الـ **debounce**: كل حرف بيلغي التايمر القديم ويبدأ تايمر
  400ms؛ لو المستخدم سكت 400ms بيتنفذ `search`. يعني "pizza" = request واحد مش 5.
- `_requestId` بيزيد مع كل بحث، ولو الرد القديم وصل بعد ما بحث جديد بدأ بيتشال
  (علشان نتيجة قديمة متغطّيش على أحدث نتيجة).
- `hasSearched` بتفرّق بين "لسه محدش بحث" و"بحث ومفيش نتايج".

### `lib/router/app_router.dart`

- `routerProvider` بيرجع `GoRouter` مرة واحدة.
- `refreshListenable` = `ValueNotifier` بيتغيّر كل ما `authProvider` يتغيّر
  (`ref.listen`)، فالجارد بيعيد الحساب لوحده.
- **الجارد** هو `redirect`:
  1. `!isReady` → خليك على `/splash`.
  2. `!isLoggedIn` → روح `/login` ومتسيبش أي صفحة تانية.
  3. داخل ومكانه splash أو login → روح `/home`.
  4. غير كده `null` = التنقل مسموح.
- المسارات: splash, login, home, `/recipe/:id`, favorites, search, add-recipe.
- **تمرير البيانات**: الـ id في المسار (`state.pathParameters['id']`)، والوصفة كاملة
  في `state.extra` كـ `Recipe` علشان التفاصيل متحتاجش request. لو الشاشة اتفتحت
  بالـ id بس، بتجيبها من `fetchRecipeById`.
- `errorBuilder` بيعرض "Page not found" مع زر يرجعك للـ home.

### `lib/screens/splash_screen.dart`

لوجو `Image.asset` + سبينر. مش بتعمل تنقل بنفسها: الجارد هو اللي بيحرّكك.

### `lib/screens/login_screen.dart`

- `ConsumerStatefulWidget` علشان فيه `TextEditingController` وحالة محلية.
- `GlobalKey<FormState> _formKey` بيوصلنا لـ `_formKey.currentState.validate()`.
- `_validateName` و`_validatePassword` بيرجعوا رسالة خطأ أو `null` (يعني صح).
- `dispose` بيقفل الكنترولرز.
- `_submit`: بيفكّ الفوكس، بيتحقق من الفورم، بيحط `_isSubmitting`، بينادي `login`،
  وبعدها **مش بيعمل تنقل**: الجارد بيلاحظ التغيير ويوديه `/home`.
- `SingleChildScrollView` علشان مفيش overflow لما الكيبورد يفتح.

### `lib/screens/home_screen.dart`

- `ConsumerStatefulWidget` علشان `ScrollController`.
- `_onScroll`: لو `pixels >= maxScrollExtent - 300` بينادي `loadMore()` → ده الـ
  pagination. الـ notifier نفسه بيحمي من الطلبات الزيادة.
- الـ AppBar فيه: لوجو، ترحيب بالاسم، أيقونات بحث/مفضلة/تبديل الوضع/خروج.
  و`FloatingActionButton` لإضافة وصفة.
- الحالات: تحميل → `LoadingView`، خطأ → `ErrorView` مع زر إعادة المحاولة، فاضي →
  `EmptyView`، بيانات → `RefreshIndicator` + `ListView.separated`.
- `itemCount = recipes.length + 1` (آخر صف footer: لودينج / زر retry / "خلصت").
- كل صف: `RecipeCard(key: ValueKey<int>(recipe.id))` → **الـ keys**.

### `lib/screens/search_screen.dart`

`Form` تاني فيه `TextFormField` وvalidation ("Type something to search for" و"Use
at least 2 characters")، و`onChanged` بينادي `onQueryChanged` (الـ debounce)،
وزرار Go بينادي `search` فورًا. الحالات: لودينج، خطأ مع retry، "لسه مبعتش بحث"،
"مفيش نتايج"، نتايج.

### `lib/screens/recipe_details_screen.dart`

- بياخد `recipeId` و`initialRecipe` (ممكن يكون null).
- في `initState`: لو مفيش `initialRecipe` بينادي `_load()` اللي بيجيب الوصفة بالـ id.
- المحتوى: صورة كبيرة + الاسم + التقييم + عدد المراجعات + الـ cuisine + شرائح صغيرة
  (prep/cook/servings/calories/difficulty) + زر المفضلة (بيقرأ `favoritesProvider`
  بـ `select`) + الـ tags + **Ingredients** (نقط) + **Instructions** (مرقّمة) +
  صفوف معلومات (`_InfoRow`).
- بيتأكد من `mounted` بعد كل `await` قبل `setState`.

### `lib/screens/add_recipe_screen.dart`

- فورم كامل: name (3 حروف على الأقل)، cuisine (إجباري)، difficulty (شرائح)،
  servings و prep و cook (أرقام في مدى معين)، ingredients و instructions (سطر لكل
  عنصر)، tags (اختياري مفصول بفواصل).
- `_submit`: `validate()` الأول، بعدها بيبني `Map<String, dynamic>` (الـ body) ويبعت
  `POST /recipes/add`، وبعدها `AlertDialog` فيه الرد، ولما تدوس "Back to home"
  بيرجع بـ `context.pop()`.
- لو حصل خطأ: `SnackBar` بالرسالة الجاهزة من الـ service.

### `lib/screens/favorites_screen.dart`

`ConsumerWidget` بيـ`watch` لـ `favoritesProvider`. فاضي → `EmptyView`، وإلا
`ListView.separated` فيه `RecipeCard(onRemove: ...)`.

### `lib/widgets/recipe_image.dart`

`Image.network` مع `loadingBuilder` (سبينر صغير) و`errorBuilder` (أيقونة بديلة)،
ملفوف في `ClipRRect` + `SizedBox` علشان المقاس والزوايا.

### `lib/widgets/recipe_card.dart`

الصف الواحد: `Card` + `InkWell` (التنقل للتفاصيل) + صورة + اسم + تقييم + وقت +
servings + tags + زر القلب (أو زر حذف في المفضلة). بيستخدم
`ref.watch(...select(...))` علشان يعيد البناء لما حالة الوصفة دي بس تتغير.

### `lib/widgets/tag_filter_bar.dart`

صف أفقي من `ChoiceChip`: أول واحدة "All" (بترجع `null`) وكل واحدة بعدها tag.

### `lib/widgets/state_views.dart`

`LoadingView` و`ErrorView(message, onRetry)` و`EmptyView(message, icon)`: widgets
صغيرة قابلة لإعادة الاستخدام بدل تكرار نفس الكود في كل شاشة.

---

## 4) الحاجات اللي لازم تعرف تقولها بجملة واحدة

- **Client / Server**: التطبيق بيبعت request والسيرفر بيرد بـ JSON + status code.
- **Service layer**: أي كود شبكة في `RecipeService` بس؛ الشاشات بتطلب داتا أو بتاخد
  رسالة خطأ جاهزة.
- **Model**: كلاس بيطابق الـ JSON، و`fromJson` / `toJson` بيمشوا في الاتجاهين.
- **Dio + BaseOptions**: `BaseOptions` فيها baseUrl و timeouts والـ headers مرة واحدة.
- **DioException vs AppException**: `DioException` خطأ تقني بأنواع (timeout /
  connection / badResponse)، و`AppException` رسالة مفهومة للمستخدم. التحويل بيحصل
  في `_messageFor` جوه الـ service.
- **Riverpod**: `Provider` للثوابت والخدمات، `StateNotifierProvider` للحالة اللي
  بتتغير. الـ UI بيـ`watch`، والأكشنز بتـ`read`.
- **التلات حالات**: loading / error / data (وخليها أربعة لو حسبت "فاضي").
- **Pagination**: `limit` و`skip`، والوقوف عند `total`.
- **Keys**: `ValueKey(recipe.id)` على كل صف علشان Flutter يربط الـ widget الصح
  بالعنصر الصح.
- **shared_preferences**: تخزين صغير على الجهاز (bool / string / list of strings).
- **Form validation**: `GlobalKey<FormState>` + `validator` لكل حقل.
- **Route guard**: الفلاج `isLoggedIn` هو مصدر الحقيقة، مش الشاشة اللي أنت فيها.

---

## 5) 15 سؤال متوقع وإجابته

**1. ليه استخدمت Riverpod؟**
علشان أفصل الـ state والمنطق عن الـ UI: الشاشة بتقرأ الحالة وبتعرضها، والمنطق في
الـ notifier. كمان المفضلة واللوجين والوضع محتاجينهم في أكتر من شاشة، وRiverpod
بيخلي كل شاشة تطلب الجزء اللي محتاجاه بس، و`select` بيعيد بناء الجزء الصغير ده فقط.

**2. إيه الفرق بين `ref.watch` و`ref.read`؟**
`watch` جوه `build` علشان تعيد البناء لما الحالة تتغير. `read` جوه الأكشنز
(`onPressed`، `onScroll`) علشان تقرا مرة واحدة من غير ما تسمع للتغييرات.

**3. يعني إيه `StateNotifier`؟**
كلاس بيحمل حالة immutable (`state`) وبيغيّرها بـ `state = ...`. Riverpod بيسمع
التغيير وبيعيد بناء اللي بيـ`watch` بس.

**4. الجارد بيشتغل إزاي بالظبط؟**
`GoRouter.redirect` بيشتغل قبل كل تنقل، بيقرأ `authProvider` ويرجع مسار أو `null`.
`refreshListenable` مربوط بـ `ValueNotifier` بيتغيّر كل ما الحالة تتغير، فالراوتر
بيعيد التقييم تلقائيًا بعد login أو logout.

**5. بتنقل داتا بين الشاشات إزاي؟**
الـ id في المسار: `/recipe/:id` وبيتقري بـ `state.pathParameters['id']`، والوصفة
كاملة في `state.extra` علشان صفحة التفاصيل متحتاجش request. ولو الشاشة اتفتحت
بالـ id بس (deep link)، بتجيب التفاصيل من `fetchRecipeById`.

**6. ليه dio مش http؟ وإزاي بتفرّق بين الأعطال؟**
dio فيه timeouts و`DioException` بنوع واضح (`connectionError` = مفيش نت،
`badResponse` = السيرفر رد بكود، `connectionTimeout` = بطء). في `_messageFor` بحوّل
كل نوع لرسالة مختلفة، و404 و401 ليهم رسائل مخصوصة.

**7. الـ pagination شغالة إزاي؟**
`ScrollController` بيراقب `position`، ولما نوصل قريب من الآخر (300 بكسل) بينادي
`loadMore()`، اللي بيبعت `skip = عدد اللي عندنا` و`limit = 10` وبيضيف الجديد على
اللستة. فيه فلاجين: `isLoadingMore` علشان ميبعتش أكتر من request، و`hasMore`
علشان يوقف لما `عدد اللي عندنا = total`.

**8. المفضلة بتتحفظ إزاي؟**
كل وصفة بتتحول لـ JSON (`jsonEncode(recipe.toJson())`) وبتتخزن كـ `List<String>` في
`shared_preferences`. عند البداية بنقراها بـ `jsonDecode` ونرجع `Recipe`.

**9. الوضع الليلي بيتحفظ ويتطبق إزاي؟**
`themeModeProvider` بيحفظ `mode.name` كنص، و`MaterialApp.router` بيـ`watch` القيمة
ويحطها في `themeMode`، مع `theme` و`darkTheme` من `AppTheme`.

**10. ليه مفيش ألوان مكتوبة في الـ widgets؟**
علشان الوضعين يشتغلوا من غير تكرار، وتغيير الهوية يبقى في مكان واحد:
`Theme.of(context).colorScheme` و`textTheme` بس.

**11. يعني إيه debounce وليه عملته؟**
إننا نستنى شوية (400ms) بعد آخر حرف قبل ما نبعت. من غيرها كل حرف = request، فده
بهدلة للسيرفر ونتايج بتوصل بترتيب غلط. عملتها بـ `Timer` بيتلغي مع كل حرف جديد.

**12. ليه `ValueKey(recipe.id)` على كل صف؟**
الـ key بيعرّف Flutter هوية العنصر. لما عنصر يتشال من اللستة (زي الحذف من المفضلة)،
من غير key ممكن Flutter يعيد استخدام widget مكان عنصر تاني فتظهر بيانات غلط في الصف.

**13. ليه `dispose` للكنترولرز؟**
`TextEditingController` و`ScrollController` بيمسكوا resources؛ لو مقفلناهمش بيحصل
memory leak ورسائل خطأ بعد ما الشاشة تتقفل.

**14. بتتعامل مع الحالات إزاي؟**
كل شاشة عندها: لودينج، خطأ (مع زر Try again بينادي نفس الطلب)، فاضي، وداتا. الأدوات
دي في `widgets/state_views.dart` علشان متتكررش.

**15. إضافة الوصفة بتشتغل صح؟**
الفورم بيتحقق الأول، بعدها بنبني `Map` بالداتا ونبعته `POST /recipes/add`. DummyJSON
بيحاكي الطلب ويرد بالوصفة + id جديد، ومش بيخزنها على السيرفر (بيقول كده في الـ
AlertDialog). عندي `try/catch` فلو الشبكة وقعت بيظهر SnackBar بالرسالة.

**زيادة (ممكن يتسألوا): إيه الفرق بين `Map<String, dynamic>` و `Map`؟**
`Map<String, dynamic>` بيحدد إن الـ keys نصوص والقيم أي نوع؛ ده اللي `jsonDecode`
بيرجعه. لما الداتا تيجي `Map` عام (زي في `_asMap` في نسخ قديمة)، بنحوّلها الأول.

---

## 6) ملاحظات صريحة

- الكود ده مكتوب ومتراجع يدويًا، لكن **مفيش Flutter في بيئة الكتابة**، فمحتاج
  `flutter pub get` و`flutter create .` قبل أول تشغيل. لو ظهرت مشكلة في نسخة قديمة
  من Flutter (أقدم من 3.22) ممكن `surfaceContainerHighest` تكون مش موجودة، ووقتها
  بتتحول لـ `surfaceVariant` في `app_theme.dart` و`recipe_card.dart` و
  `recipe_details_screen.dart`.
- مفيش API key في المشروع خالص، فمفيش أي حاجة تتشال قبل الرفع على GitHub.
- الصور من `cdn.dummyjson.com`، فمحتاج إنترنت. لو الصورة فشلت بيظهر أيقونة بديلة
  (ده `errorBuilder`).
