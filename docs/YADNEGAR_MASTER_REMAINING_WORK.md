# یادنگار — سند مادر کارهای باقی‌مانده و مسیر تکمیل

**آخرین بازبینی زنده:** 2026-12-07  
**مخزن:** `mobinpda-lab/YadNegar`  
**شاخه توسعه یگانه:** `canonical-development`  
**مسیر رسمی ادغام:** PR #339 → main  
**SHA سورس/آزمون بررسی‌شده:** `11f6bdcb17b38132f882a2d25fae8e64b6cd229f`  
**وضعیت محصول:** NOT ACCEPTED / RELEASE BLOCKED  
**مالک محصول:** Mobin

این سند مرجع پایدار ادامه کار است. با تغییر گفتگو یا حساب ChatGPT، اجرای بعدی باید از همین سند، Acceptance Matrix، Defect Register و وضعیت زنده GitHub ادامه پیدا کند. این سند جایگزین تصمیم‌های مالک یا اسناد حاکمیتی نیست؛ خلاصه اجرایی و فهرست واحد کارهای باقی‌مانده است.

---

## 1. وضعیت تأییدشده در آخرین SHA

روی SHA دقیق `11f6bdcb17b38132f882a2d25fae8e64b6cd229f`:

| کنترل | شناسه اجرا | نتیجه |
|---|---:|---|
| YadNegar CI / Quality | `47802968041` | SUCCESS؛ Analyze و بررسی وابستگی‌ها موفق؛ 264 آزمون موفق |
| UI Evidence | `47802967645` | SUCCESS؛ تصاویر تولید و بارگذاری شدند |
| Android Build | `47802967514` | SUCCESS؛ Debug APK و Release-candidate APK ساخته و بررسی شدند |
| Android emulator smoke/recovery | job `146577624626` | SUCCESS؛ راه‌اندازی و بازیابی ذخیره‌سازی در شبیه‌ساز موفق |
| Release readiness / draft / approval evidence | jobs `146578700936`, `146578809731`, `146578939062` | بسته‌های شواهد تولید شدند؛ مجوز انتشار صادر نشد |

- کیفیت: 264 آزمون موفق؛ نتیجه از لاگ اجرای exact SHA استخراج شده است.
- Android: artifactهای Debug و Release-candidate موجودند؛ این خروجی‌ها به معنی امضای تولید نیستند.
- فایل تأیید انتشار صریحاً ثبت می‌کند: `production_signing=blocked`، `approval_state=blocked-production-signing`، علت `debug-key-release-mode-not-production-signed` و `mutation_performed=none`.
- شبیه‌ساز موفق است؛ پذیرش روی گوشی واقعی هنوز انجام نشده است.
- UI Evidence فعلی عمدتاً Home و تقویم جلالی را ثبت می‌کند؛ سبز بودن آن به معنی پذیرش تمام صفحه‌ها نیست.

**نقص بصری تازه و قطعی:** در اسکرین‌شات Home همین SHA، تعداد زیادی از آیکون‌ها به‌صورت مربع خالی/گلیف جایگزین دیده می‌شوند. کد از `Icons.*` استاندارد Flutter استفاده می‌کند و `uses-material-design: true` در pubspec ثبت است؛ علت ریشه‌ای هنوز اثبات نشده است. این نقص در Issue #398 ثبت شده و A-26 را مسدود می‌کند.

## 2. فهرست اولویت‌دار کارهای باقی‌مانده

### P0 — رفع موانع مستقیم پذیرش رابط کاربری

- [ ] **رفع ریشه‌ای آیکون‌های مربعی — Issue #398.** روی APK و شبیه‌ساز بازتولید شود؛ مسیر بارگذاری Material Icons، بسته‌بندی فونت آیکون، Theme/IconTheme، نشت font family و تفاوت renderer آزموده شود؛ علت با مدرک مشخص و اصلاح شود؛ Vazirmatn به‌عنوان فونت متن طبق D-021 حفظ شود؛ تست رگرسیون و screenshot واقعی Android اضافه شود.
- [ ] **تکمیل A-26 / D-020 در تمام برنامه، نه فقط Home.** موجودی و بازبینی تصویری جداگانه برای: پوسته و Navigation، موضوعات/Home، جزئیات موضوع و تاریخچه، ایجاد/ویرایش موضوع، افزودن/ویرایش Follow-up، Timeline، جست‌وجو و فیلترها، پروژه‌ها، دسته‌ها و برچسب‌ها، یادآورها و تاریخچه دارو، More/Tools/Settings، Backup/Restore، PDF/Export/Share، Dialog/BottomSheet/Snackbar و حالت‌های Loading/Empty/Error/Success.
- [ ] **شواهد کامل تصویری:** تمام خانواده‌های صفحه در Light و Dark، RTL، اندازه باریک (حداقل 320dp)، متن بلند، وضعیت‌های خالی/خطا/بارگذاری، focus/disabled، دسترس‌پذیری و اندازه لمس ثبت و واقعاً بازبینی شوند. UI Evidence فعلی به‌تنهایی این پوشش را ندارد.
- [ ] **یکپارچگی واقعی اجزا:** ردیف موضوع، ردیف تاریخچه و ردیف Timeline؛ AppBar، فیلدها، دکمه‌ها، چیپ‌ها، فیلترها، تأیید حذف و sheetها از اجزای مشترک استفاده کنند. پیش از ساخت جزء جدید، موجودی فعلی بررسی شود؛ تم دوم یا معماری UI موازی ساخته نشود.
- [ ] **Home:** بعد از رفع آیکون‌ها، سلسله‌مراتب عنوان، آخرین فعالیت و زمان نسبی، اقدام بعدی اختیاری، موضوع بدون پیگیری/بدون تاریخ، جست‌وجو و فیلترها با الگوی مینیمال TimeJot نهایی و تصویری تأیید شود. ساده‌سازی نباید اطلاعات یا رفتار مفید را حذف کند.

### P1 — پذیرش قابلیت‌ها و پایداری روی دستگاه واقعی

- [ ] **A-16 / آزمون گوشی واقعی:** نصب APK روی دستگاه Android واقعی؛ باز و بسته‌کردن و راه‌اندازی مجدد؛ حفظ داده؛ اعلان و مجوزها؛ یادآورها و تکرار؛ ویجت؛ بازیابی Backup؛ RTL و Jalali؛ مسیرهای روزمره ایجاد/ویرایش/حذف/Undo. شبیه‌ساز جای این پذیرش را نمی‌گیرد.
- [ ] **Issue #224 / یادآور مصرف دارو:** کد تاریخچه مصرف در Timeline/Schema v11 ادغام شده، اما Issue باز است. روی دستگاه واقعی زمان‌بندی پس از مصرف واقعی، اعلان، Restart، permission denial، بازیابی و جلوگیری از اعلان تکراری بررسی شود؛ زمان واقعی مصرف مبنای نوبت بعد باشد؛ هیچ توصیه یا تغییر دوز پزشکی انجام نشود.
- [ ] **A-09 / استقلال Reminder و Next Action:** بررسی شود یادآور اعلان و اقدام بعدی برنامه‌ریزی‌شده یکی نشوند؛ ذخیره قبل از زمان‌بندی انجام شود؛ شکست زمان‌بندی پیام موفقیت کاذب نسازد؛ یک Scheduler واحد بماند.
- [ ] **A-08 / معنای زمان:** زمان سپری‌شده از آخرین فعالیت، فاصله میان پیگیری‌ها، شمارش معکوس/گذشته‌بودن اقدام بعدی و رفتار موضوع بدون تاریخ با تست و تجربه واقعی تأیید شود؛ هیچ تاریخی از createdAt حدس زده نشود.
- [ ] **A-10 / تاریخچه دارو:** تاریخچه append-only، actualTakenAt، ویرایش، مهاجرت و Backup/Restore با سناریوهای دستگاه واقعی تأیید شوند؛ سابقه قدیمی بازنویسی یا جعل نشود.
- [ ] **A-11 / فارسی، RTL و دسترس‌پذیری:** خوانایی، ترتیب focus، semantics، screen reader، contrast، اندازه متن، اعداد و تاریخ جلالی، Light/Dark و اندازه صفحه بررسی شود.
- [ ] **A-12 / پروژه‌ها و Taxonomy:** روابط اختیاری، جلوگیری از orphan، حذف امن و حفظ روابط هنگام Backup/Restore و ویرایش در UI تأیید شوند.
- [ ] **A-13 / جست‌وجو و فیلتر:** جست‌وجوی عنوان/شرح/متن Follow-up، ترکیب با بازه تاریخ، پاک‌کردن مستقل هر فیلتر، نتایج خالی و عدم ساخت موتور جست‌وجوی دوم بررسی شوند.
- [ ] **A-14 / خروجی‌ها:** PDF، چاپ، اشتراک‌گذاری و خروجی انتخابی/کامل از نظر تاریخچه، RTL، فونت Vazirmatn، تاریخ جلالی و عدم حذف داده آزموده شوند.

### P1 — تصمیم‌های محصول و حاکمیت انتشار

- [x] **Issue #292 / تقویم Android:** خارج از محدوده فاز فعلی و DEFERRED طبق تصمیم مالک D-024. هیچ permission، adapter، mapping، Task entity، storage یا sync توسعه داده نشود. فقط با دستور صریح مالک در فاز آینده بازبینی شود.
- [ ] **Issue #19 / Required Checks:** ruleset فعلی main الزام PR و جلوگیری از حذف/force-push را دارد، اما Required CI Status Checks را enforce نمی‌کند. قابلیت نوشتن ruleset در ابزار متصل موجود نیست؛ این کار به دسترسی مدیریتی واقعی نیاز دارد. تا آن زمان operational gate دقیق و SHA-bound رعایت شود.
- [ ] **Issue #185 / امضای تولید:** مالک باید signing material را فقط در GitHub Secrets یا secret manager امن تنظیم کند. هیچ credential یا keystore نباید در گفتگو، Issue، PR یا سورس قرار گیرد. APK فعلی debug-key signed است و Production نیست.
- [ ] **DEF-001 / DEF-014 / پاک‌سازی شاخه‌ها:** آخرین inventory ثبت‌شده 219 ref، شامل 217 ref غیرcanonical است. دسته‌بندی تطبیق head با PR به‌تنهایی ancestry یا حفظ همه محتوای یکتا را ثابت نمی‌کند. هر شاخه باید از نظر ancestry و commitهای منحصربه‌فرد بررسی شود؛ سپس با مجوز و ابزار امن archive/delete شود. bulk-delete ممنوع؛ ابزار فعلی عملیات حذف شاخه را عرضه نمی‌کند.
- [ ] **A-01 / A-02:** یگانگی مسیر توسعه، یک مخزن داده، یک Scheduler، یک جست‌وجو و نبود سیستم موازی در ممیزی نهایی دوباره تأیید شود. معماری جاری یک TimelineItem/JsonFileTimelineRepository و Schema v11 است.
- [ ] **A-22 / انتشار و Rollback:** manifest، source SHA، version، application ID، checksum، اندازه artifact، یادداشت انتشار، rollback واقعی و پایش باید مستند و قابل اجرا باشند. هیچ tag یا GitHub Release پیش از عبور از تمام Gateها و مجوز مالک ساخته نشود.
- [ ] **A-23 / Post-main:** فقط بعد از ادغام مجاز، CI و Android روی SHA دقیق main جدید اجرا شود؛ این مرحله هنوز انجام نشده است.
- [ ] **A-24 / پذیرش مالک:** پس از تکمیل تمام Gateها، پذیرش صریح مالک در GitHub ثبت شود.

### P2 — نظم اسناد و کیفیت تحویل

- [ ] Acceptance Matrix با نتایج exact SHA جاری به‌روز شود؛ وضعیت‌های قدیمی RUNNING/NOT RUN نباید با نتایج جدید اشتباه شوند.
- [ ] Defect Register و Current State پس از هر تغییر مهم با SHA، run ID و نتیجه به‌روزرسانی شوند.
- [ ] مستندات قدیمی که وضعیت PRها، شاخه‌ها یا SHAهای پیشین را نشان می‌دهند با برچسب HISTORICAL مشخص شوند؛ سند قدیمی نباید مرجع ادامه کار تلقی شود.
- [ ] بعد از هر تغییر سورس/تست، Quality، UI Evidence و Android Build باید روی همان exact SHA اجرا و نتیجه همه jobها بررسی شود؛ هیچ نتیجه‌ای از SHA قبلی منتقل نشود.
- [ ] برای هر اصلاح شکست، علت ریشه‌ای رفع شود؛ assertion، timeout، تست یا gate برای سبز کردن مصنوعی تضعیف یا حذف نشود.

## 3. مواردی که انجام شده‌اند و نباید بی‌دلیل تکرار شوند

- [x] یک شاخه canonical-development و تنها PR رسمی #339 به main برقرار است؛ PR باز، Draft و ادغام‌نشده است.
- [x] مسیرهای ادغام PRهای staging قبلی در شاخه canonical تجمیع شده‌اند؛ PR #339 مسیر رسمی واحد باقی مانده است.
- [x] تم مرکزی در `lib/theme/app_theme.dart` و فونت متن Vazirmatn در `lib/theme/app_fonts.dart` وجود دارد؛ D-021 الزام‌آور است.
- [x] مسیر ایجاد Follow-up از Sheet مشترک استفاده می‌کند و کنترل تاریخ/ساعت کنار هم قرار دارد.
- [x] Home، Timeline، Subject Detail/Edit، Follow-up Editor، Tools، Taxonomy و Projects در موج‌های قبلی به سمت تم و ردیف‌های مشترک حرکت کرده‌اند؛ پذیرش کامل بصری هنوز انجام نشده است.
- [x] ذخیره‌سازی canonical بر پایه TimelineItem/JsonFileTimelineRepository و Schema v11 است؛ Follow-upها فرزند همان مدل‌اند؛ پروژه/دسته/برچسب در همان مخزن هستند.
- [x] کنترل هم‌زمانی تراکنش‌ها، اعتبارسنجی روابط و fail-closed در بازیابی schema پشتیبانی‌نشده در سورس/تست وجود دارند.
- [x] تاریخچه مصرف دارو در همان داده canonical پیاده‌سازی شده؛ پذیرش فیزیکی/نهایی اعلان و Restart هنوز باقی است.
- [x] picker جلالی پیش‌فرض Timeline و مسیرهای تاریخ/ساعت ثبت سریع پوشش تستی دارند.
- [x] رفع safe-area نوار پایین Home و آزمون رگرسیون آن در شواهد قبلی موفق بوده است.
- [x] در SHA جاری 264 تست، UI Evidence و زنجیره ساخت Android/emulator smoke-recovery موفق‌اند.

این موارد فقط با مدرک شکست جدید دوباره باز می‌شوند؛ بازنویسی یا ساخت نمونه موازی ممنوع است.

## 4. قواعد ادامه کار

1. قبل از هر اقدام، این سند، `docs/CANONICAL_GOVERNANCE.md`، `docs/DECISION_LOG.md`، `docs/DEFECT_REGISTER.md`، `docs/ACCEPTANCE_MATRIX.md`، `docs/RELEASE_PIPELINE.md`، PR #339 و head زنده شاخه خوانده شوند.
2. تنها شاخه توسعه `canonical-development` و تنها PR رسمی #339 است. PR یا branch موازی ساخته نشود.
3. توسعه محصول از Issue/defect ثبت‌شده شروع شود؛ تغییرات مستقل در یک بسته منسجم اجرا شوند، اما تست و بازبینی هر مسیر حفظ شود.
4. هیچ تغییر مستقیم روی main، ادغام، tag، انتشار یا دست‌کاری signing بدون عبور از gateها و مجوز لازم انجام نشود.
5. برای ادعای موفقیت، SHA و run ID دقیق ثبت شود. RUNNING هرگز PASS نیست.
6. تصمیم‌های باز محصولی، مخصوصاً mapping تقویم، حدس زده نشوند.
7. این سند باید پس از هر milestone واقعی به‌روز شود؛ تاریخچه قبلی حذف نشود.

## 5. ترتیب اجرایی پیشنهادی از این نقطه

1. Issue #398: بازتولید و رفع ریشه‌ای آیکون‌های مربعی؛ تست و شواهد Android.
2. A-26: تکمیل یکپارچگی UI در همه خانواده‌های صفحه و تهیه بسته تصویری کامل Light/Dark/RTL/Accessibility/narrow layouts.
3. A-16 و Issue #224: پذیرش واقعی روی گوشی Android برای اعلان، دارو، Restart، مجوز و Restore.
4. تکمیل A-08 تا A-14 و به‌روزرسانی ماتریس بر اساس شواهد.
5. تقویم Android در فاز فعلی DEFERRED است؛ هیچ mapping یا اجرای تقویمی انجام نشود.
6. تکمیل دسترسی مدیریتی Issue #19، تنظیم امضای تولید Issue #185 و ممیزی امن شاخه‌های قدیمی.
7. بازبینی نهایی PR #339، عبور از تمام gateها، پذیرش مالک، ادغام کنترل‌شده و Post-main proof؛ سپس انتشار فقط با مجوز جداگانه.

**معیار پایان:** یادنگار زمانی COMPLETE / ACCEPTED است که تمام ردیف‌های لازم Acceptance Matrix روی یک candidate SHA معتبر PASS باشند، پذیرش دستگاه واقعی و مالک ثبت شده باشد، و هیچ blocker انتشار/امنیتی باز نمانده باشد. موفقیت CI یا وجود APK به‌تنهایی معیار پایان نیست.


---

## Live continuation reconciliation — 2026-12-07 11:08 UTC

This addendum supersedes the older opening snapshot above where its SHA/status differs. It does not erase historical evidence.

- Canonical branch: `canonical-development`; sole official PR #339 → `main`, OPEN / DRAFT / UNMERGED with label `orchestrator:hold`.
- Latest documented branch checkpoint: `651c4bbde769ec40bd29593ab73f837fe1059395`, a documentation-only commit changing five canonical governance/acceptance documents. The validated source/test candidate remains `344fae412d8ed1ae855edb0b99b238d619990003`.
- Exact source/test SHA `344fae4...`: Quality run `47771094934` SUCCESS (260 tests, Analyze and dependency/security checks pass); UI Evidence `47771094927` SUCCESS; Android Build `47771094980` SUCCESS including release-mode candidate and emulator storage recovery. These exact-run results do not validate later source changes; no later source change is recorded in this checkpoint.
- Global Timeline vertical slice passed all seven diagnostic stages; DEF-022 was closed as a test-harness-only issue. Migration/relationship, concurrent-write, medication history, encrypted backup/restore and forward-schema preservation regressions passed on that exact source/test SHA.
- Release artifact `16038317169` is debug-key signed. Release approval explicitly blocks publication (`blocked-production-signing`); no tag, release, merge or publication.
- Branch inventory at checkpoint: 219 refs, 217 noncanonical; only PR #339 open. The inventory is provenance triage, not proof that all unique branch content has been preserved. Connected tools do not expose safe branch deletion; do not bulk-delete or force-move refs.
- Issue #398 remains OPEN / P1 and is the next source-level priority: reproduce the empty-square Material icon glyphs on Android, isolate whether the fault is icon font packaging, theme/font-family leakage, or evidence renderer, fix without changing D-021 Vazirmatn text typography, add regression coverage, then rerun Quality/UI Evidence/Android Build on the same corrected SHA and inspect the screenshots.
- After #398: complete A-26 full-app TimeJot-inspired UI acceptance across every screen family, Light/Dark, RTL, narrow layouts, accessibility and empty/error/loading states. Home-only evidence is insufficient.
- Physical-device acceptance A-16, medication reminder/restart acceptance #224, product decision for calendar Task mapping #292, production signing #185, Required Checks #19, safe branch retirement and explicit Owner acceptance remain outstanding.
- The previous master-register snapshot at `11f6bdc...` is historical for source/test evidence; do not carry its 264-test result forward to `344fae4...` or vice versa. Always bind claims to the exact SHA and run IDs above.
- No direct main write, merge, tag, release, publication or branch deletion is authorized by this checkpoint.


---

## Material icon evidence investigation — 2026-12-07

- Downloaded and inspected UI Evidence artifact from run `47771094927` (artifact `16037962806`). Empty-square glyphs are visibly present in Home and Jalali calendar screenshots.
- Source diagnosis: `tool/ui_evidence/yadnegar_ui_evidence.dart` loaded Vazirmatn but did not explicitly load the Flutter framework MaterialIcons font; screenshot scenarios also used generic ThemeData instead of canonical `YadNegarTheme`. Production `pubspec.yaml` already declares `uses-material-design: true`; app theme applies Vazirmatn as text font.
- Harness-only candidate correction committed on canonical-development: `66c17d4c12961da080e769d3c2d0f9500a707fb5`. It explicitly loads `packages/flutter/src/material/fonts/MaterialIcons-Regular.otf` as `MaterialIcons` and uses `YadNegarTheme.light()` in both screenshot scenarios. No production runtime source or data model changed.
- Verification is PENDING, not PASS: available GitHub workflow-run lookup currently returns no runs for this commit. Trigger/obtain UI Evidence, inspect regenerated PNGs, and run Quality + Android Build on the same candidate SHA. Keep Issue #398 OPEN until visual and exact-SHA checks prove the glyphs render correctly. Do not claim APK/runtime repair from a golden-test-only change.


---

## Owner UI request — Bismillah-only headers on both primary tabs — 2026-12-07

Product instruction: show `بسم الله الرحمن الرحیم` at the highest visible header area on both primary tabs (موضوعات and خط زمانی); remove the Home header title `یادنگار` and tagline `ثبت اتفاق‌ها و پیگیری موضوعات`, and remove the `یادنگار` title from the Timeline app bar. Preserve the existing menu/backup actions and all tab navigation/content.

Implemented on `canonical-development`:
- `lib/features/timeline/presentation/tracked_subject_home.dart`: retained the Bismillah line as the first Home content; removed product title/tagline from the header while retaining menu and backup controls.
- `lib/features/timeline/presentation/timeline_screen.dart`: app bar now contains only the Bismillah line; toolbar height reduced to 56dp.
- `test/widget_test.dart`: asserts Bismillah is visible and the old app-bar title is absent.
- `tool/ui_evidence/yadnegar_ui_evidence.dart`: asserts Home Bismillah is visible and both removed strings are absent.

Source commits in the same canonical branch: `2a465edf3d39d96d84516e63db368ffc4d8f65ac`, `6636a8ef708546ff3dd65b9098215dae1fd91589`, `cb433138c8cf3439ca3fe183ea4b99b2da65f96c`, `b1c140842734e1ef6ab87da9d66cf1e93a83da34`. Workflow verification for the latest candidate `b1c140842734e1ef6ab87da9d66cf1e93a83da34` is pending; available workflow-run lookup returned no runs. Golden images must be regenerated and visually inspected before acceptance. No merge or release performed.


## Header UI verification failure and harness path correction — 2026-12-07

- Exact candidate `b1c140842734e1ef6ab87da9d66cf1e93a83da34`: UI Evidence run `47808854336` failed during `setUpAll` before any screenshot test executed. The log proves the explicit asset key `packages/flutter/src/material/fonts/MaterialIcons-Regular.otf` is absent from the root asset bundle; this is a harness asset-key error, not evidence that the new Bismillah header layout failed.
- Corrected the loader to use Flutter's bundled app asset key `fonts/MaterialIcons-Regular.otf` in commit `c4199539849a94fbf253d2c49414e97dbc6606d5`. This remains a test/evidence harness change only; no runtime app code changed in this correction.
- Fresh exact-candidate CI/UI Evidence/Android Build results must be checked on the new commit. Do not mark the icon defect or header UI acceptance resolved until the screenshot workflow succeeds, screenshots are visually inspected, and Quality + Android Build pass on the same candidate SHA.


## Follow-up verification and obsolete header assertion — 2026-12-07

- After correcting the MaterialIcons asset key, UI Evidence run `47809182339` succeeded and produced artifact `16053877984` (`yadnegar-ui-evidence`). The Home screenshot was visually inspected: Bismillah appears at the top, the old title/tagline are absent, and the Material icons render as glyphs rather than empty squares. Calendar screenshot also rendered with icons. The latest-follow-up card image is present; its transparent background appears black in the preview viewer, so that preview alone is not a reliable background/color acceptance.
- Android Build run `47809182587` succeeded, including Android smoke/recovery and release-readiness/release-draft/release-approval workflow jobs. These are CI workflow outcomes only; they do not authorize or constitute an actual merge, production signing, or publication.
- Quality run `47809182400` failed with 263 tests passed and one failed: `tracked_subject_reference_home_test.dart` still expected the removed Home title and tagline. This was an obsolete test assertion contradicting the explicit owner UI decision, not a runtime failure.
- Updated that test to expect both strings absent while retaining Bismillah and the other Home behavior assertions. Commit: `3aef0f7abfdd390360f5a5b2424be97fe99f6648`.
- Re-run Quality, UI Evidence, and Android Build on the new exact head SHA. Timeline-tab Bismillah has source-level evidence in `timeline_screen.dart`; a dedicated Timeline-tab screenshot should be added/inspected before full two-tab visual acceptance. Issue #398 remains open pending full visual and same-SHA verification.


---

## Live continuation checkpoint — 2026-12-07 12:00 UTC

- Exact source/test candidate `3aef0f7abfdd390360f5a5b2424be97fe99f6648` completed all three required workflows successfully:
  - Quality `47812735055`: SUCCESS.
  - UI Evidence `47812735105`: SUCCESS; artifact `16055194338`.
  - Android Build `47812735094`: SUCCESS; Android smoke/recovery job `146611094252` SUCCESS.
- The UI artifact was downloaded and visually inspected. Home screenshot confirms the Bismillah-only header, removal of the old title/tagline, and visible Material icon glyphs. The Jalali calendar screenshot also renders icons correctly. The artifact contains Home, Jalali calendar, and latest-follow-up card images only; it does not contain a dedicated Timeline-tab screenshot.
- Android release approval artifact `16056667954` explicitly records source SHA `3aef0f7...`, `production_signing=blocked`, `approval_state=blocked-production-signing`, reason `debug-key-release-mode-not-production-signed`, and `mutation_performed=none`. No tag, release, signing mutation or publication occurred.
- Added a dedicated Timeline-tab visual evidence scenario to `tool/ui_evidence/yadnegar_ui_evidence.dart` in commit `faae6ce6b63490711d734ba42e2182e2ee54db15`. It asserts the Bismillah header, absence of the removed app title/tagline, and captures `yadnegar_timeline_tab.png`. This is a test/evidence-harness-only change; no runtime app code or data model changed.
- No workflow run was returned for `faae6ce6...` at the time of this checkpoint. The new Timeline screenshot is therefore PENDING and must not be described as visually verified. Re-run UI Evidence and inspect the new PNG; run Quality and Android Build on the exact candidate before using it as a promotion checkpoint.
- Issue #398 remains OPEN / P1. The Home and calendar screenshots in this artifact no longer show square fallback glyphs, but the original defect is not closed until the complete app's Material icon rendering path is reproduced/validated on Android and all required visual acceptance is complete.
- PR #339 remains OPEN / DRAFT / UNMERGED on `canonical-development`; no merge, tag, release, or publication.


## Timeline-tab visual evidence review — 2026-12-07 12:02 UTC

- UI Evidence run `47815125783` on evidence-harness candidate `faae6ce6b63490711d734ba42e2182e2ee54db15`: SUCCESS; artifact `16058175056`.
- Artifact now includes `yadnegar_timeline_tab.png` in addition to Home, Jalali calendar and latest-follow-up card.
- Timeline screenshot visually inspected: Bismillah is at the top; removed `یادنگار` app title and Home tagline are absent; Timeline items and Material icons render. This is a focused TimelineScreen scenario, not yet proof of the complete tab shell or all app-wide visual states.
- Exact-candidate Quality run `47815125693` and Android Build run `47815125710` are still running at this checkpoint. Do not mark the candidate gate complete until both conclude successfully.
- Issue #398 remains OPEN / P1, and A-26 full-app acceptance remains pending.


## Exact candidate gate update — 2026-12-07 12:03 UTC

- Candidate source/test/evidence-harness SHA: `faae6ce6b63490711d734ba42e2182e2ee54db15`.
- Quality run `47815125693`: SUCCESS.
- UI Evidence run `47815125783`: SUCCESS; artifact `16058175056`; Timeline screenshot visually inspected.
- Android Build run `47815125710`: still IN_PROGRESS. Debug APK build, verification and upload completed successfully. Release-candidate APK build is still running; artifact verification/upload remain pending.
- Therefore the three-workflow exact-SHA gate is not yet complete. Do not mark the candidate fully verified until Android Build concludes SUCCESS and its release-readiness evidence is reviewed.


## Release-candidate artifact inspection — 2026-12-07 12:06 UTC

- Exact candidate source SHA: `faae6ce6b63490711d734ba42e2182e2ee54db15`; Android Build run `47815125710` build job `146615224436` completed SUCCESS.
- Release-candidate artifact `16058082608` downloaded and inspected. It contains `app-release.apk` (57,092,711 bytes), `RELEASE_MANIFEST.txt`, `ARTIFACT_INFO.txt`, and `SHA256SUMS.txt`.
- Manifest binds the APK to source SHA `faae6ce...`, validation SHA `3b28c01d86535716bf0bb41ee9ff4f91297574fd`, version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, and APK SHA-256 `0cb792717c2ff98a437bb08a9a9542629b04f55c5ec3abb95a06c019a5d5f464`; independently recomputed SHA-256 matches.
- Signing is explicitly `debug-key-release-mode-not-production-signed`; this is a release-mode candidate only, not a production-signed release. Production signing remains blocked.
- Android emulator smoke/recovery job `146618891907` is still IN_PROGRESS at this checkpoint; emulator storage recovery step is running and evidence upload is pending. Therefore Android Build workflow overall is not complete yet.
- No merge, tag, production signing, release, or publication occurred. PR #339 remains OPEN / DRAFT / UNMERGED.


## Final Android candidate gate reconciliation — 2026-12-07 12:10 UTC

- Exact candidate source/test/evidence-harness SHA: `faae6ce6b63490711d734ba42e2182e2ee54db15`.
- Quality run `47815125693`: SUCCESS.
- UI Evidence run `47815125783`: SUCCESS; artifact `16058175056`; Home, Jalali calendar, latest-follow-up card and focused Timeline-tab screenshot were produced. Timeline screenshot visually reviewed. This is not full-app A-26 acceptance.
- Android Build run `47815125710`: all jobs SUCCESS: Android build `146615224436`, emulator smoke/recovery `146618891907`, release-readiness `146619994351`, release-draft `146620075914`, release-approval gate `146620283011`.
- Release candidate artifact `16058082608`; manifest binds version `0.1.0+1`, app ID `com.mobinpda.lab.yadnegar`, source SHA above, APK SHA-256 `0cb792717c2ff98a437bb08a9a9542629b04f55c5ec3abb95a06c019a5d5f464`; independent hash check matched.
- Emulator evidence artifact `16058571593`: RESULT.txt reports startup=passed, recovery=passed, storage_marker=preserved, staging_cleanup=passed; recovered synthetic marker is present after relaunch. This proves the workflow's emulator startup/storage-recovery scenario, not physical-device acceptance or a full user-data backup/restore test.
- Release approval artifact `16058246415` explicitly says `production_signing=blocked`, `approval_state=blocked-production-signing`, reason `debug-key-release-mode-not-production-signed`, and `mutation_performed=none`. No tag, release, signing mutation or publication occurred.
- PR #339 at reconciliation: OPEN / DRAFT / UNMERGED; head `66f10f477d03daf0216c802046328d40655404b5`, base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. Head is a documentation descendant; validated app/test candidate remains `faae6ce...`.
- Remaining promotion blockers: physical-device A-16, full-app UI A-26, medication notification/restart acceptance #224, production signing #185, required-check enforcement #19, safe branch provenance/retirement and explicit final owner acceptance. Calendar synchronization #292 is DEFERRED by D-024 and is not a blocker for this phase.
- No merge, tag, release, publication, branch deletion or data mutation was performed.


## Live exact-head reconciliation — 2026-12-07 15:00 UTC

- Canonical branch HEAD: `5ab04214de11008d26dc0d2045ca61dae8e0cf7d`; main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; compare: 303 commits ahead / 0 behind. PR #339 is OPEN / DRAFT / UNMERGED, head matches this SHA. No main write, merge, tag or release occurred.
- Exact-head Quality run `47843032621`: SUCCESS; 270 Flutter tests passed, Analyze clean, dependency/security scan passed. Exact-head UI Evidence `47843032619`: SUCCESS. Exact-head Android Build `47843032655`: SUCCESS; debug APK and release-mode candidate built and verified; emulator startup/storage-recovery job succeeded; release-readiness, release-draft and approval-evidence jobs succeeded.
- Exact-run artifacts: debug APK `16069433644`; release candidate `16071475569`; emulator evidence `16071387102`; release approval evidence `16071322410`. Approval evidence is a gate artifact only: production signing remains blocked because the candidate is debug-key signed. No production release is authorized.
- Scheduler source audit: the earlier destructive cancel-before-reschedule ordering has been corrected in canonical source. Reconciliation schedules desired notifications first and only then removes stale/duplicate YadNegar requests; a failed replacement does not pre-cancel the existing notification. Automated coverage is included in the 270-test exact-head pass. Actual notification delivery, permission-denied/granted behavior, reboot/restart and restore remain unaccepted until physical Android testing (Issue #224 / A-16).
- D-024 is authoritative: Android Calendar synchronization is deferred outside this phase. Issue #292 is future-scope only; no permission, adapter, mapping, Task entity or calendar storage is to be implemented now. Any older D-012 / Task-mapping / calendar-approval text in historical sections is superseded for the current phase.
- Current blockers: A-16 physical-device acceptance; A-26 full-app TimeJot-style visual/accessibility acceptance; Issue #185 production signing; Issue #19 required-check enforcement; safe provenance audit/retirement of noncanonical refs; explicit final Owner acceptance. Emulator proof is not physical-device proof.
- Important documentation debt found and corrected in this reconciliation: older checkpoint sections and the master remaining-work list contained stale candidate SHAs and pre-D-024 calendar instructions. This live block supersedes those historical snapshots. Keep PR #339 Draft/open/unmerged until all required gates pass.


## بازبینی جامع و اصلاح اولویت‌ها — 2026-12-07

این بخش وضعیت جاری را نسبت به متن تاریخی ابتدای سند اصلاح می‌کند.

### وضعیت دقیق
- Branch: `canonical-development`; PR یگانه #339 → `main`.
- PR #339: OPEN / DRAFT / UNMERGED؛ head `45c2d06b620c1c2853484bd19185c143f399178f`؛ base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; 330 commits؛ 65 changed files.
- Quality `47883785455` SUCCESS و UI Evidence `47883785390` SUCCESS روی head دقیق.
- Android Build `47883785533` هنوز IN_PROGRESS؛ job `146855257644` در Build debug APK. بنابراین gate سه‌گانه هنوز کامل نیست.
- Issue #398 بسته شده؛ آیکون مربعی دیگر blocker باز نیست، اما A-26 هنوز کامل نیست.
- D-024: تقویم Android در فاز فعلی DEFERRED؛ Issue #292 از کارهای اجرایی فعلی و gateهای پذیرش خارج است.
- A-26 full-app TimeJot UI = PARTIAL / NOT ACCEPTED.
- A-16/Issue #224 گوشی واقعی = BLOCKED.
- Issue #19 required checks = نیازمند اقدام مدیر.
- Issue #185 production signing = نیازمند اقدام امن مالک.
- ممیزی provenance تمام branch refهای قدیمی و پذیرش صریح مالک باقی است.

### تصمیمات ثابت؛ تکرار/بازطراحی ممنوع مگر defect جدید
- مدل داده یکپارچه TimelineItem و JsonFileTimelineRepository؛ یک TimelineReminderScheduler؛ بدون Task DB، repository، scheduler، search یا theme موازی.
- UI فارسی RTL با Vazirmatn؛ TimeJot فقط مرجع بصری/تعامل، نه کپی برند/دارایی/قابلیت.
- ناوبری موضوعات/خط زمانی/بیشتر؛ بدون تب مستقل تقویم.
- تاریخ جلالی و ساعت ۲۴ ساعته بر مبنای تجربه آروین، مستقل در معماری YadNegar.
- Reminder با Next Action یکی نیست.
- هیچ توسعه تقویم Android در این فاز.
- فقط canonical-development و PR #339؛ بدون main مستقیم یا PR موازی.
- هر ادعای PASS باید به همان SHA و run ID متصل باشد.

### فهرست کارهای باقی‌مانده با اولویت
**P0 — همین حالا**
1. صبر و بررسی نهایی تمام jobها و artifactهای Android Build `47883785533` روی SHA `45c2d06...`; ثبت نتیجه فقط پس از conclusion نهایی.
2. دانلود و بازبینی واقعی artifact UI Evidence `16087777883` و تکمیل بازبینی تصاویر screen familyها؛ تولید golden به‌تنهایی قبول نیست.
3. ریشه‌یابی outline مشکی ضخیم روی FAB و quick-capture؛ حفظ دسترس‌پذیری و focus indication.
4. تکمیل A-26: Home/موضوعات، جزئیات و ویرایش موضوع، Follow-up، Timeline، search/sort/filter، taxonomy/projects، reminder/medication، More/settings، backup/restore/export، همه dialog/sheet/menu/snackbar و loading/empty/error/success؛ Light/Dark، RTL، viewport باریک و screen reader/keyboard.

**P1 — پذیرش عملی**
5. اجرای سناریوهای A-16 روی گوشی واقعی، شامل permission grant/denial، اعلان و تأخیر، مصرف دارو با actualTakenAt، recurrence، edit/cancel، restart/reboot، app update، timezone و restore؛ Issue #224 تا آن زمان باز.
6. تأیید روزمره‌بودن جریان‌های CRUD، search/filter، پروژه/دسته/برچسب، تاریخچه و خروجی PDF/Share بر اساس Acceptance Matrix.

**P1 — موانع مدیریتی**
7. مدیر GitHub، required status checks را در ruleset main enforce کند (Issue #19).
8. مالک، signing را فقط از مسیر امن GitHub Secrets/secret manager تنظیم کند (Issue #185). هیچ secret در chat یا repo قرار نگیرد.

**P2 — حاکمیت و تحویل**
9. ممیزی ancestry و commitهای یکتای همه branch refهای غیرcanonical؛ فقط پس از اثبات حفظ محتوا و داشتن ابزار/مجوز امن archive/delete. inventory تاریخی 219/217 به‌روزرسانی تازه نشده و مبنای حذف نیست.
10. Acceptance Matrix، Defect Register، Current State و این سند را با exact-SHA evidence به‌روز نگه دارید.
11. پذیرش صریح مالک روی تمام ردیف‌های لازم ثبت شود.
12. فقط بعد از عبور تمام gateها: بازبینی base/head/mergeability، ادغام کنترل‌شده PR #339، Post-main Quality/Android روی SHA جدید main، سپس production signing، manifest/checksum و release فقط با مجوز.

### موارد خارج از محدوده فاز فعلی
- Android Calendar Sync / Issue #292: DEFERRED طبق D-024؛ هیچ permission، adapter، mapping، Task entity، persistence یا sync.
- Photos و typed numeric variables: تا تصمیم مستقل محصول/داده پیاده‌سازی نشوند.

### ضدفراموشی
با «ادامه یادنگار»، اول همین بخش و اسناد Canonical را بخوان، سپس head زنده GitHub و workflowها را تازه‌سازی کن؛ از روی snapshot قدیمی کدنویسی نکن. هیچ branch/PR موازی نساز، هیچ کار deferred را وارد scope نکن و گزارش را فقط بر اساس شواهد تازه بنویس.


## آخرین ممیزی اجرایی و بازبینی واقعی UI — 2026-12-07

### وضعیت معتبر جدید
- PR #339 همچنان تنها PR ادغام، OPEN / DRAFT / UNMERGED.
- آخرین head هنگام این ثبت: `2ee4f0a7233445f42c85dbe0e30abb07f50141f2`؛ commitهای اخیر مستنداتی هستند.
- آخرین candidate سورس/آزمون که UI و Quality آن بررسی شده: `87b0dee71e6dcc6eb35a1e826bf5a3cbd8da882f`.
- Quality run `47884823881` روی candidate `87b0dee...`: SUCCESS.
- UI Evidence run `47884823802`: SUCCESS؛ artifact `16090360069` دریافت و هر ۸ تصویر آن بازبینی شد.
- Android Build run `47884824363` روی `87b0dee...` در آخرین بررسی هنوز در حال اجرا بود.
- به‌دلیل تغییرات مستنداتی بعدی، سه workflow تازه روی head `2ee4f0a...` آغاز شده‌اند: UI Evidence `47885600326`، Quality `47885600357`، Android Build `47885600339`. همگی در مرحله آماده‌سازی Flutter بودند؛ نتیجه نهایی باید جداگانه poll شود.

### نتیجه بصری تازه
- هشت تصویر بررسی‌شده: Home، Subject Detail، latest-follow-up card، Timeline، Follow-up editor، Jalali calendar، Arvin date picker و 24-hour time picker.
- موارد مثبت: Vazirmatn/RTL، ناوبری سه‌گانه، ساختار تاریخچه و اقدام بعدی، Dialog جمع‌وجور پیگیری با تاریخ و ساعت کنار هم و کنترل‌های یادآور.
- defect بصری مشترک: outline مشکی ضخیم روی FAB در Home و Subject Detail و quick-capture در Timeline. کد هر سه از FloatingActionButton استاندارد استفاده می‌کند و theme مشترک floatingActionButtonTheme سفارشی ندارد. علت هنوز ثابت نشده؛ focus/highlight و رندر Android را بررسی کن و focus accessibility را کورکورانه حذف نکن.
- حاشیه مشکی اطراف بعضی dialog/picker captures احتمالاً مربوط به crop/alpha شواهد است؛ آن را به‌عنوان پس‌زمینه واقعی محصول فرض نکن.
- A-26 همچنان PARTIAL / NOT ACCEPTED؛ این artifact فقط چند نمونه را پوشش می‌دهد.

### ادامه اجرایی
1. Poll سه workflow جدید روی head `2ee4f0a...` تا terminal result و بررسی artifactها.
2. ریشه‌یابی FAB outline با یک آزمون تفکیکی focus/highlight در harness و مقایسه capture؛ سپس فقط در صورت اثبات علت، اصلاح کوچک و مشترک با regression test.
3. توسعه و بازبینی باقیمانده A-26 در دسته‌های صفحه‌ای، نه فقط تولید golden.
4. سپس A-16 و Issue #224 روی گوشی واقعی؛ Issue #19 و #185 نیازمند اقدام مدیر/مالک.
5. Issue #398 بسته است؛ D-024 همچنان Android Calendar Sync را از فاز جاری خارج می‌کند.

این بخش snapshot قبلی P0 را به‌روز می‌کند؛ هر SHA و run قدیمی‌تر صرفاً تاریخچه است و وضعیت زنده نیست.


## Live execution checkpoint — 2026-12-08 20:37 UTC

Latest product source/test SHA: d2f319453083d1f011678523a1ac5c214123cfcf  
Official PR: #339, OPEN / DRAFT / UNMERGED  
Product status: PARTIAL — do not label complete.

### Verified in this checkpoint
- Category labels are now visible in Home and Subject Detail, backed by existing ManageTaxonomy and covered by widget tests.
- Quality run 48155159292: Analyze clean; 287 tests passed, 0 failed; dependency/security scan passed.
- UI Evidence run 48155159318: eight screenshots generated and visually reviewed; dark FAB outline is absent in Home, Subject Detail and Timeline.
- Issue #521 closed as superseded; Issue #453 closed for the narrow FAB defect; Issue #451 updated to distinguish verified source/tests from still-open physical-device acceptance.

### Still required
1. Finish Android Build 48155159296 on this exact SHA, including debug/release-candidate artifact verification and emulator startup/storage-recovery chain.
2. Continue full TimeJot screen-family acceptance: all forms, dialogs, More/settings, backup/restore, export, dark theme, narrow layouts, accessibility and error/loading/empty states.
3. Perform real-device notification permission, delivery, reboot and restore acceptance.
4. Owner/admin action for main required-check enforcement (Issue #19) and secure production signing (Issue #185).
5. Owner final UX acceptance and explicit merge/release authorization.

Do not carry predecessor evidence forward to a newer source SHA. No merge, tag, release or direct main write.


## Owner command reconciliation — 2026-12-08
D-025 is now the binding scope boundary for the current phase. Do not implement record attachments, photo/image/document selection, Android Calendar synchronization, new Single/Range date-picker mode, Minutes/Seconds precision selector, or display “Iran Standard Time”. Preserve existing Timeline date-range filtering, Persian 24-hour hour/minute picker, and backup/import/export flows. Reuse the single TimelineItem/TimelineRepository and existing reminder scheduler. Keep occurredAt independent from reminderAt; new reminders default to now, clearing reminderAt cancels and stays cleared, and legacy null occurredAt stays null on edit.

Current exact product source/test SHA: `f11b039aeed1b4b40b2f186a284fb37a34a83183`. Quality `48160266152` PASS (288/0); UI Evidence `48160266223` PASS (eight sampled screenshots reviewed); Android Build `48160266178` RUNNING at this checkpoint. PR #339 remains OPEN/DRAFT/UNMERGED/hold; main remains unchanged. See `docs/CURRENT_STATE.md` and `docs/ACCEPTANCE_MATRIX.md` for exact evidence and remaining gates.


## Live execution continuation — 2026-12-09 00:48 Iran time

### Latest verified checkpoint
- Canonical branch HEAD at checkpoint start: `5bcb9135f9c8f33945d5d255b10263a6156e7f6e`; product source/test SHA: `f11b039aeed1b4b40b2f186a284fb37a34a83183` (docs-only descendants only).
- Quality `48161106503`: PASS, 288 tests passed / 0 failed, Analyze clean, dependency/security scan passed.
- UI Evidence `48161106487`: PASS as evidence generation; full-app UI acceptance remains open.
- Android Build `48161106492`: PASS, debug/release-candidate verification and emulator startup/storage-recovery proof passed.
- Release approval is explicitly BLOCKED by debug-key signing. Do not create tag/release or treat candidate APK as production artifact.
- PR #339 remains OPEN / DRAFT / UNMERGED; main unchanged.

### Next execution order
1. Continue A-26 by auditing and validating the remaining TimeJot-aligned screen families in grouped end-to-end flows: subject create/edit and category display; taxonomy/projects; More/settings; backup/restore; PDF/export; overlays; empty/loading/error states; narrow layouts; dark theme; accessibility. Reuse existing components and storage.
2. Run physical-device acceptance for notification permission grant/denial, actual delivery, clear/cancel, app resume, restart/reboot, recurrence and backup/restore reconciliation (A-16 / Issue #224).
3. Recheck branch inventory and ancestry/content provenance for every noncanonical ref; do not delete or force-move any branch without safe evidence and capability (DEF-014).
4. Owner/admin verifies required-check enforcement (Issue #19) and configures production signing securely (Issue #185); never request secret values in chat.
5. Obtain explicit Owner UX acceptance. Merge/release remain separately gated and unauthorized until the Owner explicitly approves them after all acceptance criteria pass.

### Product boundary reminders
No record attachments or file pickers; no Android Calendar sync; no parallel database/repository/scheduler/search/backup; no new Single/Range mode; no Minutes/Seconds precision; never display “Iran Standard Time”. Preserve D-025, existing Jalali/24-hour pickers, independent occurredAt/reminderAt and legacy-null behavior.

**Current disposition: PRODUCT PARTIAL; Quality PASS; UI full acceptance PARTIAL; Android candidate build PASS; physical device BLOCKED; production signing BLOCKED; PR #339 DRAFT/UNMERGED; release NOT AUTHORIZED.**


## 2026-12-09 next execution checkpoint
1. Complete exact-head CI run `48164722776` on `9c5024617763b35833f186aa2b8634e877701d42`; inspect the file-backed widget test result and extract real passed/failed/skipped counts.
2. Complete Android Build run `48164722736` on the same SHA; inspect APK verification, emulator startup/storage recovery and release-approval artifact. Keep production signing separate.
3. UI Evidence run `48164722786` passed and artifact `16220072646` was visually sampled (8 PNGs). Extend A-26 evidence to dark theme, narrow viewport and missing screen families; no full UI acceptance yet.
4. Preserve existing More actions: project management, plain backup, encrypted backup/restore and Tools are already reachable. Do not duplicate them. Plan the missing Settings/preferences surface only after selecting a storage approach compatible with one data core and owner constraints.
5. Continue file-backed Global Timeline end-to-end acceptance, backup/restore regression, and physical-device notification acceptance.


## Final checkpoint — 2026-12-09
- Exact source/test SHA `1e854a9b8cfda3b29a703b05fee581b1fe1ea497`: Quality PASS, 289/289; UI Evidence PASS (8 light-mode screenshots); Android debug/release candidate builds PASS; emulator startup/storage recovery PASS.
- Release gate successfully emitted candidate and rollback evidence but is explicitly BLOCKED by production signing. No tag, GitHub Release, store publication or ref mutation occurred.
- Current canonical branch includes documentation-only updates after the tested source SHA; PR #339 head must be read live before the next code change.
- Next work: (1) expand UI evidence/acceptance to dark mode, narrow widths, More/filter/taxonomy/project/backup/settings states and accessibility; (2) decide and implement a dedicated Settings/preferences surface without a parallel store; (3) close direct widget-to-file-backed repository acceptance using a deterministic app-level harness; (4) run real-device notification permission/delivery/reboot/restore tests; (5) complete branch provenance and required-check owner verification; (6) obtain production signing credentials securely and Owner UX approval.
- Do not merge, tag or release until all acceptance gates pass and Mobin explicitly authorizes publication.
