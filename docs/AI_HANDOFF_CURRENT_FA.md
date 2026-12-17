
## Latest continuation handoff — 2026-12-09 — `b6fbc19d00175b5d137f045e4fa8da68db6dec97`

- Widget Add Entry test restored to known-good in-memory UI harness. Experimental real JSON I/O in widget tests timed out at pumpAndSettle; commits/runs and failure evidence are in PR #339 comments. Do not reintroduce without a reliable real-async test harness.
- Separate file-backed use-case integration test remains and covers all seven semantic types with fresh repository reconstruction, edit/delete/restore. Production main wiring uses the same canonical JSON repository. A-06 direct widget-to-file proof remains PARTIAL.
- Fresh exact-head CI `48253799891` was QUEUED at last read; prior known-good source/test baseline SHA `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468` passed 293 tests.
- UI Evidence `48253161408` success, artifact `16258379773`, 15 PNGs.
- Android source SHA `989d70e247cbdc41ed736f95d8e03954db107bba`: debug/release-candidate builds and emulator recovery pass; release readiness explicitly blocked by debug-key signing. Candidate SHA-256 `db6f37f11573d27debcb31fceb34b4ff915f0a4613f8e83916d216e025d34716`.
- Theme preference exists and persists system/light/dark; broader Settings/A-26 remains partial. Main ruleset has no required checks (Issue #19); signing Issue #185 open; A-16 physical-device and DEF-014 provenance audit open.
- PR #339 is sole open PR, draft, unmerged, hold. Product remains PARTIAL. No merge/tag/release.

## Latest continuation handoff — 2026-12-09 — source/test SHA `385c6ea6f1371f7c5c58e47c0d2f3637001d466c`

- A-06 widget test uses `JsonFileTimelineRepository` via a test adapter that routes file I/O through `WidgetTester.runAsync`; no production architecture or schema changed.
- CI `48252675193`: Analyze PASS; Test still running at last read. Android `48252675545`: debug build running. UI Evidence `48252675224`: PASS, artifact `16259776911`, 15 PNGs.
- Prior SHA `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468`: 293 tests passed; Android candidate and emulator recovery passed; release gate blocked by debug signing. Do not carry that result forward as exact-head evidence.
- Persistent system/light/dark preference exists in TimelineToolsHub and is covered by tests. Broader settings and A-26 remain partial.
- Ruleset protects main only and has no required checks; Issue #19 open. Issue #185 signing open. A-16 device acceptance and DEF-014 provenance audit open.
- PR #339 remains sole open PR, draft, unmerged, hold. Product remains PARTIAL. No merge/tag/release.

## Latest continuation handoff — 2026-12-09 07:26 UTC

- Canonical HEAD: `e4171615c30e337d8d33386b648ac74daa4ef021`; sole PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- A-06 widget flow was upgraded from memory fake to `JsonFileTimelineRepository` in `8e174f5ae25f38f5251c796e30e6d798a67ffdbb`; latest descendant `e4171615c30e337d8d33386b648ac74daa4ef021` is test formatting only. It checks all seven entry choices, save/edit, clearing reminder, delete/undo, and fresh-repository reads.
- CI exact latest head: run `48251676113`; Analyze passed, full Test still running at checkpoint. Do not reuse the previous SHA's 293 test count.
- UI Evidence exact latest head: run `48251676126` success, artifact `16259371253`, 459,079 bytes. Fifteen images reviewed; narrow home, dark mode, subject detail, Add Entry chooser, editor, More sheet and Jalali pickers are captured. A-26 still partial.
- Android Build exact latest head: run `48251676086` in progress; debug APK step not complete at last read.
- File picker source spot-check: only JSON/YDB backup restore; no subject attachments implementation found in main app composition.
- A-16 device acceptance, A-19 admin required checks, A-20 production signing, A-26 complete UX/accessibility and DEF-014 branch provenance audit remain open.
- Product remains PARTIAL. No merge, tag, release or publication. Continue only on canonical-development and keep PR #339 as sole integration PR.

> ## آخرین وضعیت زنده — ۹ دسامبر ۲۰۲۶، ساعت ۱۰:۴۷ آلمان
> این بخش بر وضعیت زنده GitHub اولویت دارد و جایگزین شواهد قدیمی‌تر پایین سند است.
> - HEAD پیش از همین به‌روزرسانی handoff: `cca797d491acbe90b2af1d216cbfb6e5617404fc`؛ این commit نیز فقط مستندات را تغییر می‌دهد. برای SHA جاری، همیشه ref زنده `canonical-development` را از GitHub بخوانید.
> - SHA منبع/کد و تست تأییدشده: `ab99330ef08690205fa28577a905da3374a67944`; PR #339 در زمان بررسی روی `14d55153ca66b80b3cc4c6ce9c98a145913e7717` بود که commit مستندات صرفاً فرزند همان SHA منبع است.
> - CI روی PR head: run `48250334548` موفق؛ Analyze، Test، اسکن اسرار و اسکن وابستگی‌ها موفق. تعداد دقیق تست‌ها از فراداده قابل دسترس این اجرا استخراج نشد؛ عدد ۲۹۳ مربوط به SHA قبلی است و به این اجرا نسبت داده نشود.
> - UI Evidence: run `48250334513` موفق؛ artifact `16258900440` با حجم 459,079 بایت ایجاد شد. تولید تصویر به معنی تأیید کامل همه صفحات و دسترس‌پذیری نیست.
> - Android Build: run `48250334571` در آخرین بررسی هنوز در حال اجرا بود؛ هیچ نتیجه موفق یا APK برای این SHA ادعا نشود تا اجرای Workflow دوباره بررسی شود.
> - جریان هفت‌گانه Add Entry و تست اصلاح‌شده انتخاب نوع پیگیری موجود است. تست JSON جداگانه، هر هفت نوع را با Repository تازه، ویرایش، حذف و بازیابی بررسی می‌کند؛ اما تست UI با Repository حافظه‌ای است و یکپارچگی مستقیم Widget-to-File هنوز PARTIAL است.
> - A-16 دستگاه واقعی و اعلان واقعی؛ A-19 حفاظت/Required Checks با دسترسی مدیر؛ A-20 امضای تولیدی با اسرار مالک؛ A-26 پذیرش کامل UI/دسترس‌پذیری همچنان باز هستند. DEF-014 ممیزی منشأ شاخه‌های غیرCanonical نیز باز است.
> - PR #339 باز، Draft، ادغام‌نشده و دارای `orchestrator:hold` است. `canonical-development` محافظت‌نشده است. هیچ Merge، Tag، Release یا انتشار عمومی انجام نشده است.
> - وضعیت محصول: **PARTIAL**؛ محصول تکمیل‌شده یا آماده انتشار اعلام نمی‌شود.

# یادنگار — Current AI Handoff

**آخرین تطبیق زنده:** ۱۸ آذر ۱۴۰۵ / 2026-12-09  
**مالک محصول:** مبین  
**مخزن رسمی:** `mobinpda-lab/YadNegar`  
**شاخه توسعه Canonical:** `canonical-development`  
**تنها PR رسمی:** [#339](https://github.com/mobinpda-lab/YadNegar/pull/339) → `main`  
**شناسه مأموریت:** `YADNEGAR-FINALIZATION-001`

## وضعیت جاری

**محصول: PARTIAL — شواهد کد، تست، UI و ساخت اندروید سبز؛ انتشار تولیدی مسدود.**

- Source SHA تأییدشده: `ab99330ef08690205fa28577a905da3374a67944`
- Main SHA هنگام تطبیق: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`
- شاخه نسبت به main: 509 جلو / 0 عقب
- PR #339: باز، Draft، ادغام‌نشده، دارای برچسب `orchestrator:hold`
- تنها PR باز مخزن همین #339 است.
- `main` محافظت‌شده است؛ `canonical-development` محافظت‌نشده است. تغییرات همچنان فقط روی شاخه Canonical انجام شود؛ برای حفاظت و Required Checks اقدام مدیر مخزن لازم است.

## شواهد دقیق آخرین SHA

- CI run `48248595317`: موفق؛ Flutter Analyze موفق؛ 293 تست موفق، صفر ناموفق، صفر ردشده؛ اسکن اسرار و وابستگی‌ها موفق.
- UI Evidence run `48248595374`: موفق؛ 14 تست تصویری/رابط کاربری؛ 15 تصویر در artifact `16258305465`. فرم موضوع جدید، انتخابگر هفت‌گانه Add Entry، Home، جزئیات، Timeline، فرم ثبت، تاریخ/ساعت شمسی، تم تاریک و صفحه باریک پوشش دارند.
- Android Build run `48248595325`: هر پنج job موفق — build، emulator smoke/recovery، release readiness، release draft، release approval evidence.
- Emulator: startup، recovery، حفظ storage marker و staging cleanup موفق. این آزمون CI emulator است، نه دستگاه فیزیکی.
- Release Candidate: نسخه `0.1.0+1`، شناسه `com.mobinpda.lab.yadnegar`، حجم 56,864,455 بایت، SHA-256 `5544094d9ae917a1887ba2f197531f1f937b88ce513a024432cf7e23368befeb`.
- Candidate با debug key امضا شده است؛ وضعیت رسمی `candidate-ready-production-release-blocked`. تگ پیشنهادی `v0.1.0` ایجاد نشده؛ GitHub Release یا انتشار عمومی انجام نشده است.

## اصلاحات اخیر

1. Bottom Sheet انتخاب نوع ثبت برای صفحه‌های کوچک اصلاح شد؛ اسکرول در ارتفاع محدود و آزمون 320×640 موفق.
2. تست تنظیم تم از I/O واقعی فایل در fake-async widget tests جدا شد.
3. تست JSON واقعی برای هفت نوع ثبت، بازخوانی با Repository تازه، ویرایش، حذف و بازگردانی اضافه شد.
4. 14 آزمون UI و 15 تصویر شواهد به‌روزرسانی شد.

## موارد باز و غیرقابل ادعای تکمیل

- **A-06 — PARTIAL:** UI flow و JSON persistence هر دو تست شده‌اند، اما تست واحد مستقیم widget-to-file هنوز کامل نیست.
- **A-16 — NEEDS OWNER/DEVICE:** تست روی گوشی واقعی و اعلان واقعی (تحویل، لغو، راه‌اندازی مجدد) انجام نشده است.
- **A-19 — BLOCKED / ADMIN:** Required Checks و حفاظت شاخه Canonical نیازمند دسترسی مدیر مخزن است؛ شاخه Canonical فعلاً محافظت‌نشده است.
- **A-20 — BLOCKED / OWNER:** کلیدها و اسرار امضای تولیدی ارائه نشده؛ APK فعلی انتشار رسمی نیست.
- **A-26 — PARTIAL:** بررسی کامل Settings، Search/Filter، Backup/Restore، وضعیت‌های خالی/خطا/بارگذاری، دسترس‌پذیری و تأیید نهایی UX باقی است.
- **DEF-014:** ممیزی منشأ و استخراج تغییرات شاخه‌های غیرCanonical باز است.

## محدودیت‌های قطعی مالک

- بدون پیوست/فایل مرتبط با موضوع و بدون file picker برای پیوست.
- بدون همگام‌سازی تقویم اندروید.
- بدون DB، Repository، Scheduler یا موتور جست‌وجوی موازی.
- بدون انتخابگر Single/Range یا Minutes/Seconds.
- عبارت «Iran Standard Time» در UI ممنوع.
- بدون Migration یا تغییر Schema غیرضروری؛ Schema جاری v12 است.
- فونت سراسری Vazirmatn؛ رابط فارسی و RTL.

## گام بعدی

1. تکمیل A-06 و ممیزی باقی صفحات/حالت‌های UI.
2. دریافت تأیید و دسترسی مالک برای آزمون فیزیکی، Required Checks و امضای تولیدی.
3. فقط پس از تکمیل معیارهای پذیرش و مجوز صریح مالک، بازبینی PR #339 برای merge و انتشار.

**قانون:** محصول کامل، تأیید مالک و آمادگی انتشار سه وضعیت مستقل‌اند. تا رفع موانع بالا هیچ merge، tag، release یا انتشار عمومی انجام نشود.

## ادامه

عبارت ادامه پروژه: **ادامه یادنگار**


## آخرین وضعیت اجرایی — ۹ دسامبر ۲۰۲۶

- HEAD شاخه Canonical: `226117732e4554cdc731c7fb4db922ea1cda114d`؛ PR #339 همان HEAD را دارد، OPEN / DRAFT / UNMERGED و دارای `orchestrator:hold` است. main روی `bc97f20525d56dfadd5bb17914b728c11d3fdc30` مانده است.
- اصلاحات تازه: خطای بارگذاری دسته‌بندی‌ها با پیام فارسی و تلاش مجدد؛ اصلاح چرخه عمر ورودی فرم‌های ویرایش دسته‌بندی/پروژه و پیش‌پرکردن عنوان قبلی؛ آزمون‌های تعاملی CRUD و جلوگیری از حذف دسته‌بندی/پروژه در حال استفاده.
- UI Evidence روی HEAD جاری: run `48256678865` موفق، ۱۷ تست؛ artifact `16261261663` شامل شواهد تصویری از مدیریت پروژه‌ها نیز هست.
- CI روی SHA والد `e4351e619e2461a918227968874c5fa181933b14`: Analyze موفق و ۲۹۹ تست موفق. CI روی HEAD جاری `226117732e4554cdc731c7fb4db922ea1cda114d` با run `48256678821` هنوز در حال اجراست؛ عدد ۲۹۹ را تا پایان اجرای دقیق HEAD جاری به آن نسبت نده.
- Android Build روی HEAD جاری با run `48256678745` هنوز در حال اجراست؛ APK یا هش جدید را موفق اعلام نکن.
- A-06 هنوز PARTIAL است؛ آزمون مستقیم واحد Widget-to-Production-File تأیید نشده. A-16 دستگاه واقعی، A-19 Required Checks، A-20 امضای تولیدی، A-26 پذیرش کامل UI/دسترس‌پذیری و DEF-014 ممیزی شاخه‌های غیرCanonical باز هستند.
- وضعیت محصول PARTIAL است. هیچ merge، tag، release یا انتشار عمومی انجام نشده است.

**ادامه اجرا فقط روی `canonical-development` و از طریق PR #339 انجام شود.**


## وضعیت اجرایی جدید — ۹ دسامبر ۲۰۲۶ — HEAD `28613d49b41249a6a3bcbfbaa2259ff3c1673d29`

- تنها مسیر توسعه `canonical-development` و تنها PR باز #339 است؛ PR باز، Draft، ادغام‌نشده و دارای `orchestrator:hold` است. ۵۴۲ کامیت جلوتر از main و بدون عقب‌ماندگی است.
- UI Evidence روی HEAD جاری: run `48257128257` موفق، ۱۷ تست تصویری؛ artifact `16261371883`.
- آزمون جدید مستقیم Widget → JSON واقعی اضافه شد: هر هفت نوع ثبت از فرم واقعی به فایل ذخیره می‌شود و پس از بازگشایی مخزن بررسی می‌شود. تا سبزشدن CI دقیق HEAD، A-06 را تکمیل‌شده اعلام نکن.
- CI دقیق HEAD با run `48257128351` در حال اجرای تست‌هاست. SHA والد `226117732e4554cdc731c7fb4db922ea1cda114d` با run `48256678821`، ۲۹۹ تست موفق و Analyze پاک داشته؛ این عدد هنوز برای HEAD جدید تأیید نشده است.
- Android Build دقیق HEAD با run `48257128543` در حال اجراست؛ APK یا هش ساخت ادعا نشود.
- موانع باز: A-16 آزمون دستگاه و اعلان واقعی؛ A-19 Required Checks؛ A-20 امضای تولیدی؛ A-26 پذیرش کامل تجربه کاربری و دسترس‌پذیری؛ DEF-014 ممیزی منشأ شاخه‌های غیرCanonical.
- وضعیت محصول PARTIAL است. ادغام، Tag، انتشار عمومی و انتشار تولیدی انجام نشده است.

**ادامه توسعه فقط روی canonical-development و PR #339.**

 
## نقطه ادامه زنده — ۹ دسامبر ۲۰۲۶ — SHA کد و تست: `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`
- شاخه مجاز: `canonical-development`؛ تنها PR رسمی #339 به main، باز / Draft / ادغام‌نشده و دارای `orchestrator:hold`.
- CI دقیق همین SHA، run `48257645820`: کنترل محرمانگی، اسکن وابستگی و Analyze موفق؛ تست کامل هنوز در حال اجراست. تعداد تست موفق/ناموفق هنوز قابل اعلام نیست.
- UI Evidence دقیق همین SHA، run `48257645803`: موفق؛ artifact `16261277755` با ۱۷ تصویر؛ صفحات اصلی، جزئیات، فرم‌ها، انتخابگر ثبت، ابزارهای فارسی تاریخ/ساعت و حالت روشن/تاریک در نمونه‌ها دیده شدند.
- Android Build run `48257645796`: job ساخت APK موفق و دو artifact ثبت شده‌اند؛ job شبیه‌ساز برای راه‌اندازی/بازیابی هنوز در حال اجراست.
- APK کاندید: نسخه `0.1.0+1`، شناسه `com.mobinpda.lab.yadnegar`، SHA-256 `3b5726041468fbd96bae3ddccf7cbda04f9250b833ece8a05de406a29f16bc96`؛ امضای debug دارد و تولیدی نیست.
- تست Widget → JSON واقعی برای هر هفت نوع ثبت اضافه شده؛ A-06 تا سبزشدن CI دقیق همین SHA بسته نشود.
- موانع باز: A-16 آزمون دستگاه و اعلان واقعی؛ A-19 تنظیم Required Checks؛ A-20 امضای تولیدی (Issue #185)؛ A-26 پذیرش کامل UX و دسترس‌پذیری؛ DEF-014 ممیزی منشأ شاخه‌های غیرCanonical.
- وضعیت محصول PARTIAL است. ادغام، Tag، انتشار و انتشار عمومی مجاز نیستند.

 
## تکمیل شواهد شبیه‌ساز — ۹ دسامبر ۲۰۲۶
- روی SHA کد/تست `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`، ساخت APK، بررسی artifact و آزمون راه‌اندازی/بازیابی ذخیره‌سازی شبیه‌ساز CI موفق شدند (Android run `48257645796`).
- job آمادگی کاندید انتشار موفق است؛ jobهای پیش‌نویس/شواهد تأیید انتشار هنگام آخرین بررسی هنوز در حال اجرا بودند.
- APK کاندید همچنان امضای debug دارد؛ انتشار تولیدی مسدود است.
- تست کامل Flutter در CI `48257645820` هنوز در حال اجراست و تعداد تست‌ها اعلام نشده.
- شبیه‌ساز CI جایگزین تست دستگاه واقعی و اعلان واقعی نیست.

 
## نتیجه نهایی Workflow اندروید — ۹ دسامبر ۲۰۲۶
- Workflow اندروید `48257645796` روی SHA `d24b01ee3d9e29583ef1ceeec3bad518c2c71912` با وضعیت SUCCESS و هر پنج job موفق پایان یافت.
- ساخت APK، شبیه‌ساز، بازیابی ذخیره‌سازی، شواهد آمادگی، پیش‌نویس و بسته شواهد تأیید انتشار همگی موفق شدند.
- این فقط شواهد CI است؛ هیچ Tag، GitHub Release یا انتشار عمومی ساخته نشد.
- APK کاندید debug-key signed است و امضای تولیدی ندارد.
- تست کامل Flutter در CI `48257645820` هنوز در حال اجراست؛ تعداد تست‌ها هنوز اعلام نشود.
- تست شبیه‌ساز جایگزین تست دستگاه فیزیکی و اعلان واقعی نیست.


## مسیر ادامه یادنگار نسخه ساده — 2026-12-11

برای هر کاری روی اپ مستقل «یادنگار نسخه ساده» ابتدا سند `docs/AI_HANDOFF_YADNEGAR_SIMPLE_FA.md` را بخوان. مرجع دامنه Issue #562، تصمیم پایه D-026 و تصمیم تکمیلی D-027، و معیارهای پذیرش YS-01 تا YS-09 در `docs/ACCEPTANCE_MATRIX.md` است.

آخرین source/test HEAD ممیزی‌شده `ebc57a9e95b31acd94110fafe093c512730ed5a8` است: UI Evidence و Android Build موفق‌اند، اما CI با 335 تست موفق و یک شکست در finder تاریخ آزمون ویرایش ناموفق است. پس از ثبت اسناد، چند commit مستنداتی روی canonical-development اضافه شده‌اند؛ این تغییرات source/test را تغییر نداده‌اند. در شروع ادامه، HEAD واقعی را دوباره بخوان و هیچ نتیجه‌ای را به SHA جدید نسبت نده مگر با شواهد همان SHA.

اولویت بعدی: اصلاح scope آزمون تاریخ در `test/simple/simple_app_widget_test.dart:528`، سپس اجرای مجدد CI/UI Evidence/Android Build روی source/test SHA جدید. PR #339 باید Draft/Unmerged و `orchestrator:hold` بماند؛ Issue #19 و #185 و آزمون فیزیکی/پذیرش مالک باز هستند.


## تصمیم مالک D-032 — منوی افزودن دوگزینه‌ای — ۱۱ دسامبر ۲۰۲۶

در صفحه اصلی، دکمه «افزودن» یا «+» فقط دو گزینه دارد: «یادآور کار» و «یادآور دارو». انتخاب هر گزینه فرم متناسب را باز می‌کند. فرم دارای فیلد «موضوع» است و نوع پیش‌فرض «یادآور کار» است؛ با انتخاب «یادآور دارو»، فیلدها/گزینه‌های اختصاصی دارو نمایش داده می‌شوند. نوع ذخیره‌شده موضوع باید صفحه مشخصات را تعیین کند: موضوع دارویی گزینه‌های دارویی و موضوع کاری گزینه‌های یادآور کار را نشان دهد.

گزینه‌های یادداشت، پیگیری، یادآور عمومی، تماس، رویداد/جلسه و ایده از همین منوی افزودن صفحه اصلی حذف می‌شوند. افزودن پیگیری و محتوای وابسته باید از داخل مشخصات موضوع انجام شود. این تصمیم حذف داده‌های قدیمی یا حذف قابلیت‌های ذخیره‌شده از مدل را مجاز نمی‌کند؛ قبل از کدنویسی، مدل فعلی TimelineItem و مسیرهای دارو/یادآور بررسی شوند و از ایجاد مدل، repository یا scheduler موازی خودداری شود.

مرجع تصمیم: D-032 در `docs/DECISION_LOG.md`؛ اجرای فنی/معیارهای پذیرش: Issue #724؛ ثبت والد: #562. وضعیت: تصمیم مصوب، پیاده‌سازی هنوز با شواهد دقیق تأیید نشده است.


## اجرای اولیه تصمیم D-032 — نقطه ادامه ۱۱ دسامبر ۲۰۲۶

- دکمه + صفحه اصلی اکنون chooser دوگزینه‌ای «یادآور کار» و «یادآور دارو» را باز می‌کند؛ انتخاب نوع ذخیره می‌شود و انتخابگر قدیمی نوع عمومی حذف شده است.
- نوع انتخاب‌شده از فیلد موجود `TimelineItem.reminderKind` عبور می‌کند؛ مدل/مخزن/زمان‌بند جدید ساخته نشده است.
- دکمه + در مشخصات موضوع دیگر منوی هفت‌گزینه‌ای نشان نمی‌دهد؛ برای موضوع کاری فرم پیگیری معمول و برای موضوع دارویی فرم پیگیری مصرف دارو را باز می‌کند.
- آزمون Widget برای هر دو انتخاب و ماندگاری نوع موضوع اضافه شده است.
- SHA دقیق کد/تست: `92b393a11a99021c8442c9798544a23da204cb7b`. CI: `48777215277`؛ UI Evidence: `48777215464`؛ Android Build: `48777215264`. هر سه هنگام ثبت این checkpoint در حال اجرا بودند؛ تا سبزشدن هر سه، تکمیل فنی تأیید نشود.
- فرم ایجاد موضوع دارویی فعلاً نوع موضوع را ثبت می‌کند؛ ورود نام/مقدار/واحد/فاصله مصرف روی خود موضوع اصلی هنوز اضافه نشده است. فرم پیگیری دارویی موجود در صفحه مشخصات همچنان فیلدهای دارویی را ارائه می‌کند. پیش از گسترش فرم اصلی باید روشن باشد که مالک این فیلدها را در زمان ایجاد موضوع هم می‌خواهد یا خیر.
- PR #339 باز، Draft، ادغام‌نشده و در حالت hold باقی می‌ماند.


## ادامه D-032 — تکمیل فرم و مشخصات دارو — ۱۱ دسامبر ۲۰۲۶

- در فرم ایجاد موضوع دارویی، فیلدهای نام دارو، میزان مصرف، واحد و فاصله مصرف نمایش داده می‌شوند و اطلاعات ناقص پذیرفته نمی‌شود.
- داده‌ها با QuickCapture موجود در فیلدهای دارویی TimelineItem اصلی ذخیره می‌شوند؛ ساخت مخزن یا مدل موازی انجام نشده است.
- صفحه مشخصات موضوع دارویی اکنون خلاصه اطلاعات دارو را نشان می‌دهد و دکمه + همچنان فرم موجود ثبت پیگیری/مصرف دارو را باز می‌کند.
- آزمون‌های Widget و QuickCapture برای انتخاب نوع، ذخیره اطلاعات دارو و رد اطلاعات ناقص اضافه/به‌روزرسانی شده‌اند.
- SHAهای مرتبط: `94b8a4dfe36f896c7411d034f58fa2f9ba842eb9`, `85bc9a2c30815edb8032d45f620ecbf847af248d`, `93240be7c9425d57a203a1a8a3c1e6d225abc622`, `cce8e180b7bfd8b151a6ef9791d3b5cbac4da241`, `446a42c1f43dc6c245fe825dafad9946e347dbe8`, `ed7bfe9fb3022776e0c304e8c804c02259cd1915`, `5f55b851e96ec70cb5c85920e682178e7b142165`.
- شش بررسی GitHub روی SHA `ed7bfe9fb3022776e0c304e8c804c02259cd1915` در آخرین بررسی در صف بودند؛ اجرای قبلی UI Evidence برای SHA قدیمی‌تر شکست خورده بود. تا سبزشدن بررسی‌های جدید، تأیید نهایی نداریم.
- PR #339 باز، Draft، ادغام‌نشده و در حالت hold می‌ماند.



## D-033 owner correction — authoritative workflow for creating/editing subjects (2026-12-11)

D-033 supersedes D-032 and the inline reminder edit portion of D-031.

- Home + in Full must match Simple: create one plain subject using the Simple base form only. No multi-choice Add sheet, type selection, medication fields, category/project/tag, reminder or advanced settings in create.
- All subject configuration belongs in subject Edit: type selector, category, project, tags, description, next action, reminder and type-specific fields.
- New subject type defaults to «یادآور کار» in Edit; existing subject type is retained when editing. User can select/change the type there.
- Medication type reveals medication setup fields in Edit; detail, timeline and follow-up/consumption flow become medication-specific. Other types reveal their own matching configuration/entry behavior.
- Detail + adds content only to that subject (normal follow-up, medication-consumption entry, or matching type-specific entry); it never creates another subject and must not show the generic seven-option sheet.
- Reminder settings are changed in subject Edit; detail may display the reminder. The inline date-picker edit behavior specified in D-031 is superseded by D-033. Preserve reminderAt / occurredAt / actualTakenAt separation.
- Preserve historical data and reuse current model/repository/scheduler. No parallel stores or destructive migrations.

### Audit finding and next implementation sequence
Current TrackedSubjectEditScreen has title, description, category, next action, reminder and project controls, but lacks the subject-type selector and medication setup fields. Recent D-032 commits placed type/medication setup in Home create/QuickCapture instead. This is incorrect placement and must be refactored. Move selector and conditional medication setup into Edit; restore Home create to the Simple-style base form; rework QuickCapture to remain a plain create operation; connect type-specific detail and follow-up behavior; then test type changes, legacy records, medication timeline, reminders and persistence.

Audit baseline at D-033: PR #339 HEAD ad702c28e1c220a06b0625ced4f6be38d287c341; Home 38a7b8aff5bb4a04a93a8397f7bd80e91ddcf544; detail f584eb0fe3edae729ad7e17d4c23a0cf8b3bcc37; subject Edit f76fea886e43ae2935f7ac9e0a8ea680a8b647c2; QuickCapture 30245d45f5c1bc423135c2265dbcbc2a07cdccd7; TimelineItem d34496d981266f45ce22b1bc6d9fae4d0f2abf32.

Only canonical-development and PR #339; remain OPEN/DRAFT/UNMERGED/hold. Do not merge, tag or release.


## D-034 — seven-way subject type and filtering continuation (2026-12-11)

D-034 extends D-033. Do not bring the old multi-choice Home Add sheet back.

Seven subject types (chosen only in Edit Subject): پیگیری (default), یادآور دارو، یادداشت، یادآور، تماس، رویداد/جلسه، ایده. These are root subject classifications, not necessarily the same as child TimelineItemType or ReminderKind. The current model enums are TimelineItemType {note,event,call,idea,activity} and TimelineReminderKind {standard,medicationConsumption,general}; audit root-vs-entry persistence and add a compatible explicit root classification mapping rather than repurposing enums blindly or creating a parallel repository.

- Edit form displays only fields relevant to selected type; detail/Add/timeline use matching behavior.
- Medication edit exposes medication setup; blank medication-consumption description becomes exactly «مصرف کردم». Ordinary blank follow-up keeps «پیگیری». No type requires manual entry of follow-up/description text; all types accept blank text and use an appropriate system fallback.
- Medication timeline shows consumption events, time of latest consumption, and elapsed time since it; apply existing interval/next-due medication rules. Keep reminderAt, scheduledAt and actualTakenAt separate.
- Topics tab: a subject-type filter button sits immediately LEFT of search, following the Simple control pattern; options are all + the seven root subject types.
- Timeline tab: remove type dropdown and reminder-presence dropdown. Keep the existing date-range filter button immediately LEFT of search. Date filtering remains based on timeline event dates; subject type filter applies only to root subjects.
- Preserve old records and provide deterministic legacy mapping. No destructive migration.

Implementation and acceptance: seven-way type persistence/default; conditional Edit fields; detail and Add behavior for all types; blank-text behavior; medication interval/elapsed timeline; Topics type filter; remove two Timeline filters but retain date-range control; tests for legacy mapping and all type flows; RTL/light/dark UI evidence. PR #339 remains held.


## Full app implementation progress — 2026-12-11

- Scope: Full YadNegar only. The Simple app is outside this mission and its source was not changed.
- Canonical branch: `canonical-development`; official PR: #339 → `main`.
- Current audited PR head at this update: `fe4428e9bd21a2e4a3e5c3912ff8f712dc4d26e2`.
- Root subject type is now a separate persisted semantic field with deterministic legacy mapping. Seven types: follow-up (default), medication reminder, note, reminder, contact, event/meeting, idea.
- JSON storage schema advanced to v14 for medication schedule mode and daily clock-time list; existing schema migration, backup and restore paths were extended and regression tests added.
- Home + creates a plain follow-up subject only. Type, description, category, tags, project, next action, reminder, occurrence and medication configuration are edited in the Full Edit flow.
- Edit now includes the seven-type selector, conditional fields, category/project/tag configuration, medication amount/unit (including custom unit), fixed-interval or daily clock-time schedules, and contact/event occurrence date/time.
- Detail/Home Add routes to the entry type appropriate to the root subject; blank follow-up text is exactly `پیگیری`, blank medication consumption text exactly `مصرف کردم`. Medication setup is inherited from the root subject rather than re-entered in every consumption entry.
- Medication schedule, planned dose (`scheduledAt`), notification (`reminderAt`) and actual consumption (`actualTakenAt`) remain separate. Consumption advances the planned next dose and only reschedules notifications when notifications were enabled.
- Timeline tab no longer filters by entry type or reminder presence; the date-range filter remains. Topics tab filters by root subject type, not child entry type.
- Tests were updated to the new D-033/D-034 behavior and new coverage was added for root type mapping, migration/backup, custom Persian numeric input, medication daily scheduling, actual-consumption history, tag assignment and type-specific Add/Edit behavior.
- **Verification status at this update:** CI, UI Evidence and Android Build for the current head are queued; no pass claim is made yet. Previous baseline at `1f122f842aea9ce256c6739d691cf8168c9ae3c1` had 334 passed / 5 failed Flutter tests, 18 passed / 2 failed UI evidence tests, and a successful Android build. Those old results do not validate this new head.
- PR #339 remains OPEN / DRAFT / UNMERGED. No merge, tag, production signing or release has been performed. Next gate is to obtain current-head workflow results, fix all real failures, then verify backup/restore, device behavior and production signing before any release decision.


## نقطه تحویل پایدار برای نشست بعدی — 2026-12-11

- مخزن: `mobinpda-lab/YadNegar`؛ شاخه کانونی: `canonical-development`؛ تنها PR رسمی: #339؛ تصمیمات/پذیرش: Issue #724؛ مرجع محدوده Simple: Issue #562.
- آخرین SHA مشاهده‌شده در این ادامه: `dc5464cf0ac225f336c39d4b54a9704a469ff9c6`. این فقط checkpoint است؛ پیش از هر اقدام SHA زنده را دوباره بخوان.
- شش اجرای کیفیت مربوط به همین SHA هنگام بررسی در صف بودند: PR: CI شماره 48830086693، UI Evidence شماره 48830086887، Android Build شماره 48830086784؛ Push: CI شماره 48830073839، UI Evidence شماره 48830073797، Android Build شماره 48830074026. تا خواندن نتیجه نهایی و log هیچ‌کدام را موفق اعلام نکن.
- اجراهای مکرر و لغوشده Factory/Autonomous Recovery روی SHA دیگری (`bc97f20525d56dfadd5bb17914b728c11d3fdc30`) معیار کیفیت اپ نیستند؛ workflowها را بررسی کن تا اجرای تکراری/نویزآلود گیت‌های اصلی را مخدوش نکند.
- کد فعلی شامل کارهای ثبت‌شده برای D-033/D-034 است: نوع مستقل موضوع، فرم ویرایش شرطی، رفتار افزودن متناسب با نوع، فیلتر نوع موضوع در Home، فیلتر تاریخ خط زمانی، برنامه مصرف دارو، ورودی عدد فارسی/عربی، برچسب‌ها و آزمون‌های migration/backup/UI. همه را تا عبور آزمون‌های همین SHA «پیاده‌سازی‌شده اما تأییدنشده» بدان.
- D-035: برنامه دارو با فاصله ثابت یا ساعت‌های روزانه مشخص. D-036: واحدهای آماده مقدار به‌علاوه ورود واحد سفارشی. متن کامل تصمیم‌ها در DECISION_LOG و Issue #724 است.
- محدوده فقط نسخه Full است؛ Simple خارج از توسعه است. فقط شاخه canonical و PR #339؛ PR موازی و دور زدن branch protection ممنوع.
- PR #339 باید OPEN / DRAFT / UNMERGED بماند. هیچ merge، tag، امضای production یا release تا عبور واقعی تمام گیت‌ها و تأیید نهایی مالک انجام نشود.
- داده‌های کاربران، پیگیری‌ها و تاریخچه مصرف دارو باید حفظ شوند. migration سازگار، backup/restore round-trip، اعلان‌ها و تفکیک `scheduledAt`، `reminderAt` و `actualTakenAt` الزامی‌اند.
- اقدام بعدی دقیق: شش اجرای بالا را تازه‌خوانی کن، log همه شکست‌ها را بررسی کن، علت ریشه‌ای را در همان شاخه اصلاح کن و گیت‌ها را دوباره اجرا کن. نتیجه pending را pass گزارش نکن.
- در گفتگوی جدید ابتدا این handoff، CURRENT_STATE، DECISION_LOG، Issue #724، Issue #562 و PR #339 را بخوان؛ هیچ تصمیم یا وضعیت قبلی را صرفاً از حافظه حدس نزن.


---

# قانون ضدفراموشی اجباری مالک — D-037 / Issue #961 (2026-12-11)

این تصمیم یک قید جاری و الزام‌آور است و نباید به‌عنوان یادداشت تاریخی تلقی شود:
- در YadNegar Simple و YadNegar Full، «کار» و «موضوع» یک مفهوم و همان موجودیت اصلی قابل پیگیری‌اند؛ دو نوع/مدل/جدول/شناسه/repository/چرخه عمر/جریان جداگانه نیستند. نام‌های فنی Subject/Event/Task/TimelineItem همگی باید به همان مفهوم canonical نگاشت شوند. پیگیری/رویداد وابسته، محتوای فرزند همان آیتم اصلی است.
- قاب مورد تأیید Simple باید در محل‌های متناظر Full با همان ظاهر اجرا شود: border خنثی ۱px، radius حدود ۱۶px، سطح نزدیک پس‌زمینه، بدون سایه سنگین/قاب تو در تو و فاصله ۱px. جایگاه محتوا طبق اصلاح الزام‌آور D-038 است: کارت Home نسخه کامل فقط عنوان موضوع، آخرین متن پیگیری، تاریخ، کپسول ساعت و مدت سپری‌شده (یا دعوت افزودن پیگیری در حالت خالی) را مانند کارت Home نسخه ساده نشان می‌دهد. پروژه/دسته/برچسب/یادآور/اقدام بعدی/اطلاعات دارو از کارت Home خارج و فقط در صفحه اختصاصی موضوع نمایش داده می‌شوند؛ داده/قابلیت حذف نمی‌شود. ردیف‌های History در Simple و Timeline در Full نیز متن پیگیری، عنوان موضوع والد، مدت سپری‌شده، تاریخ و کپسول ساعت را به همین ترتیب نشان می‌دهند.
- الزام تکمیلی مالک برای صفحه اختصاصی هر کار/موضوع Full: قاب اصلی همان موضوع باید تمام قابلیت‌ها و metadata اختصاص‌یافته را یکجا در خود داشته باشد: پروژه، دسته‌بندی، تمام برچسب‌ها، اقدام بعدی، یادآور و تکرار؛ برای موضوع دارویی نیز نام دارو، مقدار/واحد، الگوی برنامه/فاصله مصرف، نوبت بعدی، آخرین مصرف و فاصله از آخرین مصرف. هیچ‌کدام بیرون قاب یا در قاب تو در تو پخش نشوند؛ فقط مقادیر مرتبط نمایش داده شوند و وضعیت خالی واضح باشد. پیگیری‌های فرزند کارت مستقل دارند و اطلاعات هر پیگیری داخل کارت خودش می‌ماند.
- یکپارچگی در تمام screen familyها، Light/Dark، RTL، صفحه باریک، متن بلند و text scaling الزامی است. وجود Theme/Card یا تست ساختاری به‌تنهایی اثبات بصری نیست؛ تصاویر UI روی SHA دقیق باید بررسی شوند.
- این تصمیم قابلیت‌های Full یا استقلال داده/نصب Simple را تغییر نمی‌دهد و مجوز حذف داده/قابلیت، migration مخرب یا ساخت store/repository/scheduler موازی نیست.
- اصلاح الزام‌آور مالک D-038 (2026-12-12): کارت موضوع در صفحه اصلی Full باید از نظر محتوا/ترتیب عین کارت Home در Simple باشد: عنوان، آخرین متن پیگیری، تاریخ، کپسول ساعت و مدت سپری‌شده؛ در نبود پیگیری، دعوت کوتاه افزودن پیگیری. پروژه/دسته/برچسب/یادآور/اقدام بعدی/اطلاعات دارو از کارت Home حذف می‌شوند (نه از محصول/داده) و فقط در صفحه اختصاصی موضوع نمایش داده می‌شوند. ردیف‌های History در Simple و Timeline در Full نیز یک الگوی مشترک دارند: متن پیگیری، عنوان موضوع والد، مدت سپری‌شده، تاریخ و کپسول ساعت. جزئیات کامل موضوع در صفحه اختصاصی Full می‌ماند. D-038 صریحاً برداشت قبلی D-037 درباره چسباندن همه metadata به کارت فهرست را اصلاح می‌کند و از این پس حاکم است.
- در هر نشست/عامل جدید، قبل از کدنویسی D-037 در Decision Log، این بخش، Issue #961، Issues #723/#724، Current State و PR #339 را بخوان. هر متن/کد مغایر هنگام لمس اصلاح شود؛ تنها دستور صریح و بعدی مالک می‌تواند تصمیم را تغییر دهد.
- تنها مسیر توسعه: `canonical-development` → PR #339 → `main`؛ بدون شاخه/PR موازی، direct main، merge یا release زودهنگام.

مرجع الزام‌آور: https://github.com/mobinpda-lab/YadNegar/issues/961


## Owner decision D-042 — subject type control (2026-12-12)

مالک با پیشنهاد حفظ Dropdown موافقت کرده است. در فرم ایجاد و ویرایش نسخه Full، انتخاب نوع موضوع باید Dropdown استاندارد و واضح باشد؛ ListBox/RadioListTile آشکار برای انتخاب نوع استفاده نشود. D-042 فقط بخش نوع کنترل در D-041 را supersede می‌کند. هفت نوع فعلی حفظ شوند، پیش‌فرض «پیگیری» باشد، انتخاب دارو فیلدهای دارویی را نشان دهد و تغییر نوع باعث حذف ناخواسته ورودی‌ها نشود. هماهنگی عنوان موضوع و نام دارو پابرجاست. Simple نباید تغییر کند. سایر الزامات D-041 از جمله منوی کارت، حذف امن D-040، حفظ tap/swipe و فاصله‌گذاری باقی است. اقدام بعدی: فرم create و edit و تست‌های وابسته را به Dropdown تغییر بده؛ آزمون RTL/عرض کم و حفظ داده هنگام تغییر نوع را اضافه/اجرا کن. فقط canonical-development و PR #339؛ PR باید OPEN/DRAFT/UNMERGED و hold بماند.

## D-044 — medication next-dose card and global Primary Blue (2026-12-12)
- در جزئیات موضوع دارویی، داخل «اطلاعات دارو» سوابق «آخرین مصرف» و «از آخرین مصرف» نمایش داده نشوند؛ داده‌ها حفظ شوند.
- به‌جای آن، کادر تاریخ/ساعت «مصرف بعدی» با پس‌زمینه Primary Blue (#4169A1) نمایش یابد؛ محاسبه از آخرین مصرف واقعی و روش برنامه‌ریزی D-035 استفاده کند. در نبود زمان معتبر، زمان ساختگی نشان داده نشود.
- رنگ اصلی Theme مشترک کل یادنگار (Full و Simple) دقیقاً #4169A1 با نام Primary Blue است؛ هویت آبی/سفید با راهنمای ۷۰٪ سفید، ۲۰٪ آبی یخی/خنثی و ۱۰٪ آبی اصلی. فیروزه‌ای رنگ اصلی نیست؛ نارنجی دفترچه و رنگ‌های آیزنهاور مستقل می‌مانند.
- تغییرات اختصاصی UI کادر نوبت بعدی فقط در Full است؛ در Simple فقط رنگ‌بندی مشترک تغییر می‌کند و هیچ رفتار/داده/قابلیتی دستکاری نمی‌شود.
- کد اولیه در tracked_subject_detail.dart و app_theme.dart اعمال و تست‌های رنگ/کادر افزوده شده‌اند؛ آزمون exact-HEAD هنوز باید کامل شود.


## D-045 — نمایش شرطی یادآور/اقدام بعدی و رفتار ویژه دارو (2026-12-12)
- تصمیم مالک: اگر موضوع یادآور ندارد، کل ردیف/عنوان/گزینه یادآور نمایش داده نشود؛ اگر اقدام بعدی ندارد، کل ردیف/عنوان/گزینه اقدام بعدی نمایش داده نشود. عنوان خالی، خط تیره یا placeholder ممنوع.
- قالب تاریخ/ساعت: شمسی و ۲۴ساعته؛ نمونه «یادآور: ۱۴۰۱/۰۹/۲۲ - ۱۲:۱۶» و «اقدام بعدی: ۱۴۰۱/۰۹/۰۶ - ۱۲:۲۴».
- برای اقدام بعدی معتبر، مدت نسبی مانند «تا اقدام بعدی: ۲ ساعت و ۱۵ دقیقه» نمایش داده و به‌روز شود؛ برای زمان گذشته، مدت سپری‌شده با عبارت روشن نمایش داده شود، نه عدد منفی.
- موضوع دارویی: «اقدام بعدی» و شمارش معکوس جداگانه آن حذف است؛ اقدام بعدی همان «مصرف بعدی» طبق D-044 است. فقط زمان/فاصله تا مصرف بعدی از منطق برنامه دارو نمایش داده شود. یادآور واقعی، در صورت وجود، مستقل می‌ماند و با زمان مصرف بعدی یکی فرض نمی‌شود.
- تصمیم presentation-only است؛ داده‌ها، برنامه دارو، reminderAt، scheduledAt و actualTakenAt حذف یا بازنویسی نشوند. زمان نامعتبر/ساختگی نمایش داده نشود.
- پذیرش لازم: آزمون عدم نمایش ردیف‌های خالی، نمایش تاریخ/ساعت شمسی، مدت باقی‌مانده و گذشته، موضوع دارویی بدون ردیف اقدام بعدی، استقلال یادآور از نوبت مصرف، RTL/عرض کم/Light/Dark و عدم تغییر Simple.
- سند تصمیمات در D-045 به‌روزرسانی شد. Commit مستندات: aaabb670cebb9f2540e93842dd296c99141f0052. این commit به‌تنهایی به معنی پیاده‌سازی یا عبور آزمون‌ها نیست.


## نقطه تحویل زنده — ادامه گفتگو — 2026-12-12 / 21 آذر 1405

**مخزن:** `mobinpda-lab/YadNegar`  
**شاخه:** `canonical-development`  
**PR رسمی:** [#339](https://github.com/mobinpda-lab/YadNegar/pull/339) — OPEN / DRAFT / UNMERGED / `orchestrator:hold`  
**آخرین SHA بررسی‌شده:** `343defeaddae83df3e12a6d6437ee743ae70d12b`

### نتیجه واقعی آخرین Workflowها روی همین SHA
- CI: run `49013518253` — SUCCESS؛ Analyze پاک؛ 389 تست Full و 38 تست Simple موفق.
- UI Evidence: run `49013518270` — SUCCESS؛ 22 تست موفق؛ artifact تصویری `16633207617` (700,172 bytes).
- Android Build: run `49013518267` — SUCCESS؛ شش job موفق: `simple-apk`, `android-build`, `android-smoke-recovery`, `release-readiness`, `release-draft`, `release-approval`.
- artifactهای قابل بررسی: debug APKها `16633718055`؛ Android release candidates `16633951801`؛ smoke/recovery evidence `16633792374`؛ release readiness `16634575202`. لینک Artifactها در صفحه Workflow اندروید: https://github.com/mobinpda-lab/YadNegar/actions/runs/49013518267
- این‌ها موفقیت CI و candidate هستند؛ تست گوشی واقعی، امضای production، انتشار عمومی یا پذیرش نهایی مالک را اثبات نمی‌کنند.

### قواعد قطعی که نباید فراموش شوند
1. D-043/D-044: سابقه مصرف فقط در خط زمانی موضوع دارویی و پنجره مصرف دارو/مصرف کردم؛ در بخش «اطلاعات دارو» صفحه جزئیات، «آخرین مصرف» و «از آخرین مصرف» نمایش داده نشوند. داده‌های تاریخچه حفظ شوند.
2. D-044: کارت «مصرف بعدی» طبق برنامه و آخرین مصرف واقعی؛ زمان ساختگی ممنوع؛ زمان‌های `scheduledAt`, `actualTakenAt`, `reminderAt` مستقل بمانند؛ Primary Blue سراسری `#4169A1`.
3. D-045: ردیف یادآور فقط با یادآور واقعی؛ اقدام بعدی فقط وقتی تعریف شده؛ موضوع دارویی ردیف اقدام بعدی عمومی ندارد و از کارت مصرف بعدی استفاده می‌کند؛ یادآور واقعی دارو همچنان مستقل است؛ تاریخ شمسی/ساعت ۲۴ساعته و مدت نسبی آینده/گذشته.
4. آزمون‌های منسوخ که انتظار نمایش `tracked-subject-medication-last-taken` یا `tracked-subject-medication-elapsed` در خلاصه جزئیات دارند نباید UI حذف‌شده را برگردانند؛ انتظار صحیح، عدم نمایش آن‌هاست. این اصلاح آزمون به معنی حذف داده‌های مصرف نیست.
5. کد فعلی `tracked_subject_detail.dart` در SHA بررسی‌شده، اقدام بعدی را فقط برای غیر دارو و با `nextActionAt != null` نمایش می‌دهد؛ یادآور را با `reminderAt != null` محدود می‌کند؛ کادر مصرف بعدی مستقل است. با این حال، سناریوهای کامل D-045 و تأیید بصری/گوشی واقعی هنوز باید جداگانه بررسی شوند.
6. نسخه Simple از نظر رفتار/داده خارج از محدوده است؛ فقط Theme مشترک طبق D-044 تغییر می‌کند. هیچ داده‌ای پاک نشود و هیچ store/repository/scheduler موازی ساخته نشود.

### Merge / Release Gate
- مجوز قبلی کاربر برای merge ثبت است، اما PR فعلاً hold می‌ماند: حفاظت شاخه و Required Checks باید با دسترسی مدیریتی بررسی/فعال شوند؛ تست فیزیکی و اعلان واقعی، Backup/Restore و گیت امضای تولیدی هنوز مستقل‌اند.
- خواندن branch protection در این نشست با 403 رد شد؛ به هیچ‌وجه ادعا نکن شاخه اکنون محافظت‌شده یا محافظت‌نشده است، مگر بررسی تازه و مجاز انجام شود.
- هیچ merge، tag، production signing یا انتشار عمومی در این مرحله انجام نشده است. در صورت نبود دسترسی مدیریتی، مانع را شفاف گزارش کن و از دورزدن protection خودداری کن.
- قبل از هر ادامه، HEAD زنده، PR #339، labels و Workflowهای دقیق همان SHA را دوباره بخوان. SHA بالا فقط checkpoint این نشست است، نه مقدار ثابت آینده.

**عبارت ادامه:** «ادامه یادنگار کامل»


---

## جدول زنده وضعیت موانع باقی‌مانده — 2026-12-12 / 21 آذر 1405

**مبنای ارزیابی:** شاخه `canonical-development` و HEAD دقیق `d39f68a18ee9fae43f1de775e9ad8e28eee094e7`. هر سه Workflow زیر روی همین SHA پایان یافته و موفق‌اند؛ این موفقیت‌ها فقط گیت‌های خودکار را پوشش می‌دهند.

| مانع / گیت | وضعیت زنده | شواهد و اقدام لازم برای بستن |
|---|---|---|
| CI دقیق HEAD | **رفع‌شده برای این SHA** | [Run 49016475226](https://github.com/mobinpda-lab/YadNegar/actions/runs/49016475226) — SUCCESS. با هر commit جدید باید دوباره روی HEAD جدید بررسی شود. |
| UI Evidence دقیق HEAD | **رفع‌شده برای این SHA** | [Run 49016475171](https://github.com/mobinpda-lab/YadNegar/actions/runs/49016475171) — SUCCESS. نتیجه خودکار جایگزین بازبینی انسانی همه صفحه‌ها و حالت‌ها نیست. |
| Android Build دقیق HEAD | **رفع‌شده برای این SHA** | [Run 49016475379](https://github.com/mobinpda-lab/YadNegar/actions/runs/49016475379) — SUCCESS. candidate/build موفق، امضای تولیدی یا پذیرش گوشی واقعی را ثابت نمی‌کند. |
| پذیرش روی گوشی واقعی | **باز / نیازمند اقدام انسانی** | نصب و راه‌اندازی مجدد؛ اعلان واقعی و لغو/زمان‌بندی؛ ثبت و ماندگاری تاریخچه دارو؛ Backup/Restore و حفظ داده‌های موجود باید روی دستگاه فیزیکی آزموده و شواهد ثبت شود. |
| بازبینی نهایی UX و دسترس‌پذیری | **باز / نیازمند تأیید مالک** | بررسی دستی RTL، عرض کم، Light/Dark، اندازه متن، حالت‌های خالی/خطا/بارگذاری و جریان‌های تأیید و حذف؛ سپس ثبت پذیرش مالک. |
| حفاظت شاخه و Required Checks — Issue #19 | **باز / مانع مدیریتی** | خواندن زنده شاخه در GitHub نشان می‌دهد `protected=false` و `required_status_checks.enforcement_level=off`. Issue [#19](https://github.com/mobinpda-lab/YadNegar/issues/19) باز است. مالک/مدیر باید ruleset و check دقیق را فعال و با PR آزمایشی تأیید کند؛ اتصال فعلی امکان نوشتن Ruleset ندارد. |
| امضای تولیدی Android — Issue #185 | **باز / نیازمند اقدام مالک** | Issue [#185](https://github.com/mobinpda-lab/YadNegar/issues/185) باز است. کلید و رمز فقط در GitHub Secrets یا secret manager امن ثبت شوند؛ سپس امضای APK/AAB و fingerprint، checksum و SHA منبع تأیید شود. هیچ credential در چت یا مخزن قرار نگیرد. |
| ممیزی منشأ شاخه‌ها — DEF-014 | **باز / نیازمند ممیزی** | منشأ و محتوای شاخه‌های غیرکانونی باید بررسی و نتیجه مستند شود؛ حذف ref یا شاخه بدون بررسی ancestry و محتوا ممنوع است. |
| وضعیت PR و مجوز ادغام | **عمداً متوقف / در انتظار رفع گیت‌ها** | [PR #339](https://github.com/mobinpda-lab/YadNegar/pull/339) هنوز OPEN / DRAFT / UNMERGED و دارای `orchestrator:hold` است؛ مقصد `main`. تا رفع گیت‌های لازم و تأیید وضعیت نهایی، hold حذف و ادغام انجام نشود. |
| انتشار عمومی | **مسدود** | پس از پذیرش گوشی واقعی، UX، حفاظت شاخه، امضای تولیدی، ممیزی و تأیید مالک؛ مجوز انتشار مستقل لازم است. هیچ انتشار عمومی در این checkpoint انجام نشده است. |

### جمع‌بندی وضعیت
- **۳ گیت خودکار روی SHA فعلی موفق‌اند:** CI، UI Evidence و Android Build.
- **موانع اصلی باقی‌مانده:** پذیرش گوشی واقعی، تأیید دستی UX، فعال‌سازی Required Checks با دسترسی مالک/مدیر، امضای تولیدی، ممیزی DEF-014 و تکمیل گیت‌های ادغام/انتشار.
- وضعیت حفاظت شاخه از API زنده خوانده شده و در این snapshot غیرفعال است؛ این موضوع نباید به‌عنوان حفاظت فعال یا Required Checks اجباری گزارش شود.
- این جدول وضعیت همین checkpoint است و باید پس از هر تغییر SHA یا بسته‌شدن Issueها به‌روزرسانی شود.


## تصمیم جدید لازم‌الاجرا — D-047 — 2026-12-13

- اگر موضوع دارویی هنوز هیچ رکورد نوبت/مصرفی ندارد، نخستین کلیک «مصرف کردم» باید مستقیماً پنجره canonical «ثبت مصرف دارو» را باز کند؛ دکمه/مرحله «تنظیم نوبت اول» حذف شود.
- قبل از تأیید پنجره، هیچ رکورد یا سابقه مصرفی ذخیره نشود؛ لغو پنجره بدون تغییر داده باشد.
- بعد از تأیید، اولین رکورد دارویی به‌صورت خودکار ساخته و همان لحظه مصرف واقعی آن ثبت شود. actualTakenAt زمان انتخاب/تأییدشده کاربر است. اگر روی موضوع اصلی scheduledAt صریح وجود دارد، آن موعد در سابقه نخست حفظ شود؛ در غیر این صورت scheduledAt=null بماند و موعد ساختگی نساز.
- موعد بعدی با الگوی ثابت یا ساعت‌های مشخص روزانه از actualTakenAt محاسبه شود؛ اعلان بعدی با TimelineReminderScheduler canonical همگام شود. scheduledAt، actualTakenAt و reminderAt مستقل بمانند.
- در Home و Detail دقیقاً یک جریان؛ ثبت دوباره idempotent؛ داده‌های قدیمی حفظ شوند. چند رکورد مبهم همچنان fail-closed است.
- این تصمیم فقط مسیر «بدون رکورد دارویی» در D-046 را supersede می‌کند؛ پنجره تأیید، عنوان «ثبت مصرف دارو»، لغو بدون تغییر و محل مجاز نمایش تاریخچه طبق D-043 پابرجا هستند.
- پیاده‌سازی D-047 روی canonical-development انجام شد: در نبود رکورد دارویی، Home و Detail پنجره «ثبت مصرف دارو» را باز می‌کنند؛ پس از تأیید، رکورد اول ساخته و همان لحظه مصرف واقعی ثبت می‌شود. «تنظیم نوبت اول» از اقدام‌های Home/Detail حذف شد. موعد صریح موجود روی موضوع حفظ می‌شود و در نبود آن scheduledAt سابقه اول null می‌ماند. آزمون‌های Widget برای لغو/تأیید و هر دو مسیر افزوده/به‌روزرسانی شده‌اند؛ وضعیت PASS فقط پس از تکمیل Workflowهای Exact Head اعلام شود.

## وضعیت زنده GitHub در 2026-12-13

- PR رسمی #339 در canonical-development → main، HEAD برابر 371737e0e87f96dae7da1ecd5363c3a9274cd436، OPEN / DRAFT / UNMERGED / mergeable=true؛ hold باید حفظ شود.
- روی همین SHA سه Workflow موفق‌اند: Android Build #49067596672، CI #49067596676 و UI Evidence #49067596711.
- این نتایج پیش از اعمال کد D-047 هستند و پذیرش D-047 را ثابت نمی‌کنند. هر تغییر کد SHA را عوض می‌کند و هر سه Workflow باید روی SHA جدید دوباره موفق شوند.
- گیت‌های باز مستقل: پذیرش گوشی واقعی/اعلان/Restart/Backup-Restore، UX دستی و دسترس‌پذیری، production signing (Issue #185)، required checks/ruleset (Issue #19)، ممیزی شاخه‌های غیرکانونی DEF-014 و تأیید مالک.
- هیچ merge، tag، GitHub Release یا انتشار عمومی در این checkpoint مجاز/انجام‌شده نیست.

**گام اجرایی بعدی:** پیاده‌سازی D-047 در use case و دو نقطه ورود Home/Detail، حذف مسیر «تنظیم نوبت اول»، افزودن آزمون‌های لغو/تأیید/تکرار و سپس اجرای CI، UI Evidence و Android Build روی Exact Head جدید.


---

## نقطه تحویل زنده و معتبر — 2026-12-13 / ۲۲ آذر ۱۴۰۵

**این بخش جدیدترین checkpoint این سند است و بر تمام وضعیت‌های قدیمی‌تر همین فایل اولویت دارد.**

- مخزن: `mobinpda-lab/YadNegar`
- شاخه canonical: `canonical-development`
- HEAD زنده هنگام ثبت این checkpoint: `72296a1d7bf1e8ecd22a398af81f70fb840a8660`
- تنها PR رسمی: #339 → `main`؛ OPEN / DRAFT / UNMERGED؛ برچسب `orchestrator:hold` فعال.
- وضعیت کلی محصول: **PARTIAL — گیت‌های خودکار روی HEAD جاری موفق‌اند؛ پذیرش فیزیکی و گیت‌های مالک/مدیر هنوز باز هستند.**

### شواهد دقیق روی HEAD جاری

- **CI:** run [49088949561](https://github.com/mobinpda-lab/YadNegar/actions/runs/49088949561) — SUCCESS. Flutter Analyze نسخه Full و Simple پاک؛ 408 تست Full و 38 تست Simple موفق؛ اسکن محرمانگی و وابستگی‌ها نیز موفق.
- **UI Evidence:** run [49088949556](https://github.com/mobinpda-lab/YadNegar/actions/runs/49088949556) — SUCCESS؛ 22 تست موفق؛ artifact تصویری [16665073361](https://github.com/mobinpda-lab/YadNegar/actions/runs/49088949556).
- **Android Build:** run [49088949534](https://github.com/mobinpda-lab/YadNegar/actions/runs/49088949534) — SUCCESS؛ هر شش job موفق: ساخت APKهای Full و Simple، ساخت candidateها، نصب هم‌زمان و smoke/recovery شبیه‌ساز، release readiness، release draft و approval/rollback evidence.
- artifactهای همان اجرای Android: debug APKها `16665384102`؛ candidateهای Android `16666077615`؛ شواهد smoke/recovery `16665977255`؛ readiness `16666176875`؛ release draft `16665719134`؛ approval `16666296948`.
- شواهد UI و APKها فقط به همین اجرای workflow و SHA بالا تعلق دارند؛ از آن‌ها امضای تولیدی، تست گوشی واقعی یا انتشار عمومی نتیجه‌گیری نشود.

### خطای قبلی و رفع آن

- روی SHA قدیمی‌تر `ff17323a6358d07768e5943aac73ecb5ed0a8ffb` در 2026-12-11، CI، UI Evidence و Android Build شکست خوردند.
- علت مشترک اصلی compile: فراخوانی تعریف‌نشده `listEquals` در `tracked_subject_detail.dart:290`. در CI همان SHA، دو خطای constant در تست مصرف دارو نیز گزارش شد.
- شکست UI و Android پیامد همان خطای compile بود؛ سه نقص مستقل UI/Android فرض نشود.
- HEAD جاری بعدی `72296a1d7bf1e8ecd22a398af81f70fb840a8660` است و هر سه workflow دقیق همین HEAD موفق شده‌اند. نتایج شکست SHA قدیمی را به HEAD جاری نسبت نده و نتایج موفق HEAD جاری را نیز به SHAهای بعدی منتقل نکن.

### تصمیمات و محدوده محصول

- تصمیم D-047 لازم‌الاجرا است: اولین مصرف دارو از همان پنجره «ثبت مصرف دارو» انجام می‌شود؛ لغو بدون تغییر داده؛ تأیید اولین رکورد را می‌سازد و مصرف واقعی را ثبت می‌کند؛ در نبود موعد صریح، scheduledAt سابقه اول null است؛ زمان ساختگی ممنوع.
- زمان‌های `scheduledAt`، `actualTakenAt` و `reminderAt` مستقل‌اند. تاریخچه append-only و داده‌های قبلی باید حفظ شوند.
- سابقه مصرف فقط در خط زمانی موضوع دارویی و جریان ثبت مصرف مجاز است؛ در خلاصه «اطلاعات دارو» نمایش داده نشود.
- کادر «مصرف بعدی» با Primary Blue `#4169A1` و منطق برنامه دارو حفظ شود؛ رنگ زودتر از موعد زرد، به‌موقع سبز و دیرتر قرمز.
- فقط نسخه Full در محدوده توسعه فعلی است؛ نسخه Simple جز برای Theme مشترک مصوب، از تغییر رفتاری/داده‌ای خارج است.
- فقط `canonical-development` و PR #339؛ شاخه/PR موازی، direct main و موتور ذخیره‌سازی/زمان‌بندی موازی ممنوع.

### موانع باقیمانده — هنوز بسته نشده‌اند

1. **گوشی واقعی:** نصب، cold restart، اعلان واقعی، زمان‌بندی/لغو، مصرف دارو و حفظ تاریخچه، Backup/Restore و حفظ داده‌های موجود باید روی دستگاه فیزیکی آزموده شوند.
2. **UX و دسترس‌پذیری:** بازبینی دستی تمام جریان‌ها، RTL، صفحه باریک، Light/Dark، حالت‌های خالی/خطا/بارگذاری و دسترس‌پذیری؛ سپس تأیید مالک.
3. **Issue #19:** Required Checks و حفاظت شاخه با دسترسی مدیر مخزن تنظیم و عملاً آزمایش شوند؛ موفقیت workflow به معنی فعال بودن branch protection نیست.
4. **Issue #185:** امضای تولیدی فقط با اسرار امن مالک؛ APKهای debug/release-candidate فعلی، امضای تولیدی محسوب نمی‌شوند.
5. **DEF-014:** ممیزی منشأ و محتوای شاخه‌های غیرCanonical تکمیل و مستند شود.
6. **تأیید و مجوز انتشار:** پذیرش محصول، اجازه merge و اجازه انتشار سه تصمیم جداگانه‌اند.

### دستور ادامه

ابتدا ref زنده `canonical-development`، وضعیت PR #339 و workflowهای exact HEAD را دوباره بخوان. سپس موانع را یکی‌یکی با شواهد ببند؛ از تکرار اصلاحات سبزشده یا ساخت commit بی‌دلیل خودداری کن. تا بسته‌شدن گیت‌های لازم و تأیید صریح مالک، `orchestrator:hold` را حفظ کن و هیچ merge، tag، GitHub Release یا انتشار عمومی انجام نده.

**عبارت ادامه:** «ادامه یادنگار کامل»


---

## نقطه تحویل زنده — 2026-12-13 — Exact candidate `3ccb2614d65868382daee63dda88a42423ca1d71`

این بخش از وضعیت‌های قدیمی‌تر همین فایل جدیدتر است. این SHA آخرین Source/Test candidate تأییدشده در checkpoint جاری است؛ اگر commit جدیدی روی شاخه آمد، workflowها باید برای همان SHA دوباره بررسی شوند.

### گیت‌های خودکار دقیق همین SHA
- CI [49092036657](https://github.com/mobinpda-lab/YadNegar/actions/runs/49092036657): SUCCESS؛ 408 تست Full و 38 تست Simple؛ Analyze و اسکن وابستگی/امنیت موفق.
- UI Evidence [49092036661](https://github.com/mobinpda-lab/YadNegar/actions/runs/49092036661): SUCCESS؛ 22 تست.
- Android Build [49092036660](https://github.com/mobinpda-lab/YadNegar/actions/runs/49092036660): SUCCESS؛ تمام jobها، ساخت candidateهای Full/Simple، emulator smoke/recovery، نصب هم‌زمان و جداسازی داده موفق.
- اصلاح Quickstep فقط در harness آزمون، با اجرای موفق smoke/recovery روی همین SHA تأیید شد؛ این نتیجه آزمون گوشی واقعی نیست.

### D-047 — اولین مصرف دارو
- Home و Detail از یک عملیات application-level مشترک برای ساخت اولین رکورد استفاده می‌کنند.
- draft مصرف قبل از ذخیره ساخته/نهایی می‌شود؛ رویداد actualTakenAt و تاریخچه append-only پیش از نوشتن مخزن قرار می‌گیرند.
- Repository تشخیص تکرار، اعتبارسنجی و نوشتن snapshot را در یک storage lock و یک write انجام می‌دهد.
- آزمون‌های failure injection و تأیید هم‌زمان تکراری در CI هستند؛ در شکست ذخیره‌سازی، child ناقص نباید باقی بماند.
- scheduledAt صریح حفظ می‌شود و در نبود موعد null می‌ماند؛ actualTakenAt و reminderAt مستقل‌اند.
- Issue #224 و #1401 با شواهد exact-head به‌روزرسانی شدند؛ هر دو همچنان OPEN به‌دلیل پذیرش فیزیکی/مالک.

### شواهد APK candidate
- Artifact candidate: `16667277752`.
- Full APK SHA-256: `2d3f8ad9254420c465ad49155a0403a017ff6a546ac2081d63560d6246b6795f`.
- Simple APK SHA-256: `3ecd5915499fa90f6330aaa9ea663681bf65e4ebcce3ae6243d816520a5dd28e`.
- هر دو checksum با manifest همان artifact تطابق دارند؛ هر دو با debug key امضا شده‌اند و production-signed نیستند.

### گیت‌های باز
1. آزمون روی گوشی واقعی: اعلان واقعی، زمان‌بندی/لغو، restart، مصرف دارو و حفظ تاریخچه، Backup/Restore و حفظ داده.
2. بازبینی دستی UX و accessibility و تأیید مالک.
3. Issue #19: فعال‌سازی و آزمایش Required Checks توسط owner/admin؛ سبز بودن CI به‌معنی فعال بودن ruleset نیست.
4. Issue #185: امضای تولیدی با اسرار امن owner/admin و بررسی fingerprint.
5. DEF-014 / Issue #722: ممیزی محتوایی 135 tip دارای commit خارج از ancestry شاخه canonical؛ هیچ شاخه‌ای بدون بررسی و تأیید مالک حذف/بازنویسی نشود.
6. پذیرش محصول، اجازه merge و اجازه انتشار تصمیم‌های جداگانه‌اند.

### وضعیت حاکمیتی
- تنها PR رسمی #339؛ OPEN / DRAFT / UNMERGED و `orchestrator:hold` فعال.
- هیچ merge، tag، GitHub Release، production signing یا انتشار عمومی انجام نشده است.
- نسخه Simple خارج از محدوده تغییر رفتاری این مأموریت Full است؛ فقط Theme مشترک مصوب مجاز است.
- وضعیت کلی: **PARTIAL — automated gates pass; physical-device and owner/admin gates remain open.**

**گام بعدی:** اجرای پذیرش فیزیکی و مالک/مدیر؛ از تغییر کد یا ساخت commit تکراری بدون نقص قابل اثبات خودداری شود.


## Live continuation checkpoint — 2026-12-14 (Iran time)

- Continue only on `canonical-development` through the sole integration PR #339 → `main`. PR #339 is OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Audited candidate SHA: `982553d8c360303552c1b149ee3e6f296cd0eff6`. Exact-head UI Evidence #49239897567 SUCCESS; Android Build #49239897554 SUCCESS; CI #49239897968 FAILURE (Full quality: 414 passed / 1 failed; Simple quality: SUCCESS).
- Failure: `test/features/timeline/presentation/tracked_subject_reference_home_test.dart` searched for the obsolete `tracked-subject-scroll-subject-*` key. Actual production card wrapper key is `tracked-subject-swipe-*` in `lib/features/timeline/presentation/tracked_subject_home.dart`. The test failed before a gesture began; do not infer a production scroll defect.
- Test-only correction committed: `c189059ac3dd26430aa0faf39693488d3c5bc455`; finder now searches hit-testable `tracked-subject-swipe-scroll-subject-$index` cards. No app/runtime behavior changed.
- Exact-head workflows for this corrective commit are not yet visible in the workflow-run lookup. Status is FIX COMMITTED / VALIDATION PENDING, not PASS.
- Checkpoint was also appended to `docs/CURRENT_STATE.md` in commit `24fa827129f9b6cfe6be17b6e6661b88bf279c73`; this documentation commit follows the code/test repair. Reconcile actual PR head before assigning test results to it.
- D-047 medication-first-use behavior remains binding. Preserve existing medication event history, scheduledAt/actualTakenAt/reminderAt separation, encrypted backup integrity, and no duplicate scheduler/store/model.
- No merge, tag, release or public publication until exact-head validation, physical-device acceptance, required repository gates, production signing, branch audit and owner product acceptance are all evidenced. Broad owner authorization permits actions but does not make missing evidence pass.

### Next actions
1. Read live PR #339 head; reconcile it against the code/test commit and documentation commit.
2. Fetch exact-head CI, UI Evidence and Android Build; if absent, investigate workflow trigger/permissions without adding speculative commits.
3. Fix any new failing assertion at its root and validate all three workflows on the final same SHA.
4. Continue remaining acceptance only through the canonical branch and PR #339; update this handoff and CURRENT_STATE with exact evidence.

## Live handoff — 2026-12-15 — current PR-head reconciliation

- Canonical branch HEAD / PR #339 head: 7d42d7102fd18f404695dc2e7ea57e572f6320ea; validated source/test SHA immediately before documentation-only commits: 8c8ae6dd7955de443c52fabb583ba616158ea680.
- Exact current PR-head runs: CI #49486938378 SUCCESS (Full + Simple), UI Evidence #49486938348 SUCCESS, Android Build #49486938361 SUCCESS (all jobs, including emulator side-by-side install/recovery and readiness evidence).
- No active Actions runs were found in the latest 100 branch runs. Do not cancel or duplicate tests.
- Full shared form/editor refactor commit: 06886b6145546c1d0f61a6f124a6846a32217d04; duplicate Widget-key root fix: 8c8ae6dd7955de443c52fabb583ba616158ea680. Both are validated by the current exact-head workflow set. Do not recreate forms or key infrastructure.
- PR #339 remains OPEN / DRAFT / UNMERGED with orchestrator:hold. Issues #1401 and #1448 remain OPEN for physical-device acceptance, real notifications/restart, safe backup/restore, owner UX/accessibility review and seven-day personal-use evidence.
- No source changes are warranted from the green automated runs alone. Continue by closing evidence-based acceptance gates and fixing only reproduced defects. Preserve the single Timeline source of truth, Full/Simple isolation and all medication history/time semantics.
- No merge, tag, GitHub Release or public release. Production signing remains deferred for personal beta.

## تصمیم لازم‌الاجرا D-053 — سه روش برنامه‌ریزی مصرف دارو — 2026-12-15

مرجع پایدار مالک: Issue #1460. سند تصمیم: docs/DECISION_LOG.md / D-053.

1. ساعت‌های مشخص روزانه: یک یا چند ساعت دقیق و قابل‌تنظیم؛ تأخیر/تعجیل یک نوبت ساعات بعدی را تغییر نمی‌دهد. یک/دو/سه نوبت و صبح/ظهر/شب مثال‌اند؛ این عبارت‌ها نباید به ساعت‌های ثابت اجباری تبدیل شوند.
2. فاصله زمانی ثابت از اولین مصرف واقعی: اولین تأیید واقعی «مصرف کردم» anchor ثابت است؛ همه موعدها از همان مبدأ اولیه محاسبه می‌شوند.
3. فاصله زمانی شناور بر اساس آخرین مصرف واقعی: هر تأیید مصرف جدید، anchor نوبت بعدی را به زمان واقعی جدید منتقل می‌کند.

قواعد: زمان ایجاد یادآور، زمان اولین مصرف نیست؛ لغو پنجره ثبت مصرف بدون نوشتن داده است. scheduledAt، actualTakenAt و reminderAt مستقل بمانند و history planned/actual حفظ شود. انتخاب روش در فرم ایجاد و ویرایش موجود باشد. مسیر افزودن موضوع تغییر نکند: «موضوع جدید ← انتخاب یادآور دارو». دکمه مستقل Home اضافه نشود. هیچ فرم، مدل، store/repository، scheduler یا موتور موازی ساخته نشود. ابتدا مسیر canonical و همه serialization/persistence/migration/backup/restore و notification ممیزی شوند. D-053 فقط معنای روش‌ها و anchor را نسبت به D-035 تکمیل/اصلاح می‌کند؛ بقیه قواعد D-035 معتبرند. تست‌ها حذف/تضعیف نشوند؛ سناریوهای first-anchor ثابت، شناور، daily wall-clock، early/late، نیمه‌شب، ویرایش روش، legacy data، restart، backup/restore و اعلان پوشش داده شوند. هیچ workflow فعالی لغو نشود؛ قبل از هر commit وضعیت Actions بررسی شود. CI، UI Evidence و Android Build باید روی یک SHA واحد موفق شوند.

### ممیزی اولیه کد — فقط SHA 67b8e60
- Enum فعلی فقط fixedInterval و dailyTimes دارد.
- fixedInterval در use case ثبت مصرف با anchor زمان واقعی همان مصرف فراخوانی می‌شود؛ پس رفتار موجود در عمل شناور است، نه ثابت از اولین مصرف.
- فرم «موضوع جدید» برای دارو فقط فاصله ساعت را می‌گیرد و روش برنامه‌ریزی انتخاب نمی‌کند؛ فرم ویرایش فقط دو گزینه فعلی دارد.
- این یافته‌ها پیش از تغییر باید روی HEAD جاری دوباره تأیید شوند؛ SHA قدیمی مبنای نوشتن کد نیست.
- وضعیت فنی D-053: NOT IMPLEMENTED / NOT VERIFIED تا زمان تغییر و شواهد exact-SHA. هیچ نتیجه موفق workflow قبلی به این قابلیت نسبت داده نشود.

### ادامه کار ضدتکرار
ابتدا HEAD/PR/Actions را تازه بخوان؛ run فعال را حفظ کن. سپس تمام مسیرهای مدل، serialization، storage، backup/restore، ایجاد/ویرایش، ثبت مصرف، تاریخچه، محاسبه موعد و زمان‌بند اعلان را از یک source of truth ردیابی کن. قبل از افزودن فیلد جدید بررسی کن آیا تاریخچه موجود می‌تواند anchor اولیه را با اطمینان و سازگاری legacy بازسازی کند. فقط یک طراحی کم‌تغییر و سازگار انتخاب کن؛ regression tests کامل؛ سپس exact-head CI/UI/Android. PR #339 همچنان OPEN/DRAFT/UNMERGED/hold تا تکمیل گیت‌های پذیرش.


---

## Live handoff — 2026-12-15 — Android gates completed and D-053 exact-HEAD re-audit

- Canonical branch HEAD and PR #339 head: `a78896e1616cfad37330236cc7fcc65e64d96387`.
- Exact-head CI run `49550059516`: SUCCESS (Full + Simple quality jobs).
- Exact-head UI Evidence run `49550059518`: SUCCESS (screenshots).
- Exact-head Android Build run `49550059510`: SUCCESS; all six jobs passed, including Full/Simple APKs, candidate verification, emulator side-by-side install/recovery, readiness, release draft and approval/rollback evidence. Eight unexpired artifacts were produced.
- No active/queued Actions runs remain in the latest branch inventory. No workflow was cancelled.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- D-053 was re-audited against this exact source SHA. Enum still has only `fixedInterval` and `dailyTimes`; consumption currently computes next due from each actual `takenAt`, so legacy `fixedInterval` is floating in behavior. Create dialog and QuickCapture only accept interval hours; edit only offers two modes. JSON schema remains v14.
- Root/child ownership: root is the medication configuration template and mirrors reminder settings; active medication child holds consumption history and active schedule. Any fixed-first anchor must persist on the active canonical child and survive every reconstruction/edit/restore path. Never derive a frozen anchor repeatedly from mutable/editable history.
- Scheduler separation remains correct: it schedules `reminderAt`; domain/application computes medication due times.
- Exact findings and implementation constraints were added to Issue #1460 (comment `7737063211`).
- No source/test change for D-053 was made in this audit. Its implementation remains NOT IMPLEMENTED / NOT VERIFIED. The green workflows validate SHA `a78896e...`, not the missing three-mode feature.
- Next: complete constructor/reconstruction/serialization/migration audit; implement explicit daily / fixed-from-first / floating semantics with backward-compatible legacy mapping and a persisted active-child anchor; extend create/edit forms through the existing create path; add regression and restore tests; then run all exact-head gates.
- Physical-device, real-notification/restart, practical backup/restore and owner UX/accessibility acceptance remain open. PR #339 remains held; no merge or public release.

**Continue phrase:** «ادامه یادنگار کامل»


---

## Live handoff — 2026-12-15 — exact SHA 515e7ba audit

- Current branch HEAD: `515e7ba796c0cfef08cad3be76557595cddbe927` (documentation-only commit after source SHA `a78896e...`).
- Exact SHA workflows all SUCCESS:
  - CI `49554761567`: quality + simple-quality pass.
  - UI Evidence `49554761751`: screenshots pass.
  - Android Build `49554761807`: all six jobs pass (android-build, simple-apk, android-smoke-recovery, release-readiness, release-draft, release-approval); eight unexpired artifacts.
- No active/queued runs in latest inventory. No workflow cancelled.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- New exact-HEAD D-053 root cause: Home create dialog only captures interval hours; `_createSubject` passes no mode/daily times; `QuickCapture.capture` also lacks mode/daily-time args and requires positive interval. Existing AddTimelineFollowUp daily-time support does not cover root subject creation.
- New anchor propagation points: `EditTimelineItem.update`, `RecordMedicationConsumption.updateConsumptionRecord`, `RecordMedicationConsumption.updatedAfterConsumption`, JSON parser/serializer and detail schedule-change path all reconstruct or calculate schedule state and must preserve anchor.
- Detail schedule change currently probes using `widget.clock()`; this is not the first actual consumption.
- JSON v14; repository snapshot bytes power backup/restore. Extend canonical JSON migration; do not add a second backup codec.
- Implementation contract recorded in Issue #1460 comment `7738534794`: preserve legacy `fixedInterval` floating behavior; add explicit fixed-from-first and floating-from-last modes; persist nullable active-child anchor; freeze oldest known actual dose once when changing into fixed-first; fixed cadence uses next future slot from anchor; floating uses last actual + interval; dailyTimes independent; root create/edit both expose three modes; no new Home button; keep reminderAt/scheduledAt/actualTakenAt independent.
- No source/test changes in this audit. D-053 remains NOT IMPLEMENTED / NOT VERIFIED.
- Next implementation must be atomic across domain, application, create/edit UI, serialization/migration, all reconstruction paths and regression/restore tests. Do not push partial anchor-only patches.
- Physical-device, real notification/restart, practical backup/restore and owner acceptance remain open. PR #339 held.

**Continue phrase:** «ادامه یادنگار کامل»

## Live handoff — 2026-12-15 — Checkpoint SHA c20b7f94

- Canonical branch: `canonical-development`; PR #339 → `main` remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Current HEAD: `c20b7f94a9b1c4eb82ee43a0ee4d85902cb330ff`. This commit is documentation-only; source/test baseline remains `a78896e1616cfad37330236cc7fcc65e64d96387`.
- Exact-head CI `49565104896`: SUCCESS (quality + simple-quality).
- Exact-head UI Evidence `49565104920`: SUCCESS.
- Exact-head Android Build `49565104847`: SUCCESS; all six jobs passed, including Full/Simple APK and release-candidate builds, emulator install/recovery smoke, readiness, release draft and approval evidence. Eight non-expired artifacts were listed at audit time.
- No active/queued run from this validation set remains. No workflow was cancelled.
- D-053 remains NOT IMPLEMENTED / NOT VERIFIED. Current code still has only legacy `fixedInterval` and `dailyTimes`; Home create boundary does not accept mode/daily times; edit UI has only two options; JSON schema is v14; no independent first-consumption anchor exists.
- Required next engineering change is atomic across model, active-child anchor, record-consumption logic, QuickCapture, create/edit UI, JSON migration, every TimelineItem reconstruction path, and normal/encrypted backup/restore tests. Keep legacy `fixedInterval` floating. Do not patch only the UI or only the model.
- Keep scheduler limited to `reminderAt`; keep `scheduledAt`, `actualTakenAt`, and `reminderAt` distinct. Never use creation time or notification-enable time as first consumption.
- Do not cancel active Actions. Recheck all runs before every HEAD mutation. Keep PR #339 held until physical-device and owner acceptance gates are closed.
- Continue phrase: «ادامه یادنگار کامل»

## Live handoff update — 2026-12-15 — SHA `33564f82dc5d671efdf5781d8d82fd3d2bde74d2`

- CI `49571942159`, UI Evidence `49571942286`, Android Build `49571942323`: all COMPLETED / SUCCESS on this exact SHA. Android had six successful jobs and eight non-expired artifacts at audit time.
- No active run from this validation set remains; no run was cancelled.
- D-053 remains NOT IMPLEMENTED / NOT VERIFIED. Do not claim code completion. Root cause spans model, QuickCapture, create/edit UI, anchor persistence/migration, reconstruction paths, and tests. Implement atomically; preserve legacy `fixedInterval` as floating behavior.
- PR #339 stays OPEN / DRAFT / UNMERGED / HOLD. Physical-device and owner acceptance gates remain open.


## Live handoff update — 2026-12-15 — exact SHA 35d94caa

- Canonical branch and PR #339 head: `35d94caaabb9503aace2c824be41ec3b277ccfa2`.
- CI `49585405119`: SUCCESS; `quality` and `simple-quality`.
- UI Evidence `49585405099`: SUCCESS; `screenshots`.
- Android Build `49585405143`: SUCCESS; all six jobs including APK builds, emulator smoke/recovery, readiness, release draft and approval evidence.
- Ten artifacts across the three runs (1 CI, 1 UI, 8 Android) were present and unexpired at audit time.
- All reported steps completed successfully; none of these runs was cancelled.
- D-053 remains NOT IMPLEMENTED / NOT VERIFIED; no source or test change was made in this checkpoint-only continuation. Keep the approved atomic implementation contract and legacy `fixedInterval` floating compatibility.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. Physical-device, real-notification/restart, practical backup/restore and owner UX/accessibility gates remain open.
- No merge, tag, GitHub Release or public publication.
- Continue phrase: «ادامه یادنگار کامل»

## Live handoff — 2026-12-15 — D-053 implemented on code SHA `b26ce025bbda43005bb04b239343f132ebebcecd`

- Continue from canonical branch `canonical-development`, current code SHA `b26ce025bbda43005bb04b239343f132ebebcecd`, PR #339.
- D-053 is implemented atomically across Timeline model, actual-consumption logic, QuickCapture, create/edit forms, JSON Schema v15, all identified reconstruction paths, normal snapshot restore and encrypted backup/restore tests.
- Schedule modes: fixed from first actual consumption; floating from latest actual consumption; daily wall-clock times. Preserve legacy `fixedInterval` as floating; never reinterpret old records.
- `medicationScheduleAnchorAt` is set only from actual-consumption evidence. Never derive it from creation time or `reminderAt`. Keep `scheduledAt`, `actualTakenAt`, and `reminderAt` separate.
- CI `49608554668`: SUCCESS, Analyze clean, 427 Full tests passed / 0 failed, Simple quality passed. UI Evidence `49608554699`: SUCCESS, both on code SHA b26.
- Android Build `49608554692` was PENDING at checkpoint write. Earlier Android run `49606923997` on SHA `108bee8e` completed all jobs successfully, including APK/release-candidate builds and emulator side-by-side install/recovery, but do not attribute that result to b26.
- Do not cancel active Actions. The three workflows now set `cancel-in-progress: false`; queued pending runs may be superseded by a newer pending head, but active runs must be allowed to finish.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD. Do not merge or publish until physical-device, actual notification after restart, practical device backup/restore, and owner UX/accessibility acceptance are evidenced.
- After Android run `49608554692` completes, record its exact result/artifacts in the Checkpoint. Continue phrase: «ادامه یادنگار کامل»

## Active Android handoff — 2026-12-15

- Keep Android Build run `49608554692` alive. It validates exact code SHA `b26ce025bbda43005bb04b239343f132ebebcecd`.
- Jobs `android-build` and `simple-apk` are active, last observed at Debug APK build. Do not claim Android pass until the full workflow and smoke/recovery jobs complete.
- CI has 427 passing tests and UI Evidence passes on b26. PR #339 remains on hold; no merge or release.
- When run `49608554692` completes, record exact conclusion and artifacts in the Checkpoint before any further release decision.

## Live handoff — 2026-12-15 — exact-head D-053 validation complete

- Continue from `canonical-development`; latest validated PR head before this documentation commit: `aa306582daccea0e8d90a8e62eb484b89b268d8b`. Code implementation SHA remains `b26ce025bbda43005bb04b239343f132ebebcecd`; only docs changed between them.
- Exact-head CI `49611544820`: SUCCESS, Analyze clean, 427 Full tests pass, Simple quality pass. UI Evidence `49611544846`: SUCCESS. Android `49611544841`: SUCCESS, all six jobs pass, eight artifacts available at audit time.
- Smoke/recovery evidence confirms startup, full recovery, storage marker preserved, staging cleanup, Simple install/launch and data isolation.
- Keep production release blocked: release candidates are debug-key-signed. Issue #185 requires owner-provisioned GitHub secrets `YADNEGAR_KEYSTORE_B64`, `YADNEGAR_STORE_PASSWORD`, `YADNEGAR_KEY_ALIAS`, `YADNEGAR_KEY_PASSWORD`; never request or paste their values into chat.
- Issue #1460 comment `7745486840` records D-053 implementation/evidence; keep issue open until physical-device, actual notification after restart, practical backup/restore and owner UX/accessibility gates are accepted.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. Do not merge or publish while these gates remain open, even though GitHub reports mergeable state clean.
- Android concurrency uses `cancel-in-progress: false`; a superseded pending run had no jobs, while active runs were allowed to finish. Do not cancel any future in-progress Actions.
- After this docs commit, re-check Actions because PR-wide changed paths may start another validation set. Let any active run complete and update the checkpoint with its exact IDs/results.
- Continue phrase: «ادامه یادنگار کامل»


## Latest continuation handoff — 2026-12-15

- Exact source/test SHA `83d612c5b371b53bddf2441a575b20f807ccd7d8` passed CI (427 Full + 38 Simple tests), UI Evidence and all six Android Build jobs, including emulator smoke/recovery and release-readiness evidence.
- Smoke assertions: full startup/recovery, storage marker preservation, staging cleanup, Simple install/launch/CRUD/relaunch/persistence and app-data isolation all passed. Artifacts and remaining gates are recorded in `docs/CURRENT_STATE.md`.
- This is emulator proof only. Physical-device real-notification/restart and practical encrypted backup/restore/data-preservation acceptance remain open. Production signing (Issue #185), required checks (Issue #19), DEF-014 branch audit, owner UX/accessibility acceptance and explicit release authorization remain open.
- PR #339 stays OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge, tag or public release. Do not cancel any in-progress Actions. Check exact-head runs after documentation updates.
- Continue phrase: «ادامه یادنگار کامل»


## Latest continuation handoff — 2026-12-15 — Checkpoint 84

- Continue on canonical-development, official PR #339. Source/test SHA 99f68333b29e1e1daeee7f22cea06c619cafba25; PR remains OPEN / DRAFT / UNMERGED / orchestrator:hold.
- Exact source-SHA evidence: CI 49635481601 SUCCESS (429 Full + 38 Simple tests), UI 49635481640 SUCCESS, Android 49635481608 SUCCESS (all six jobs). Persian Full/Simple launcher labels verified in Debug and Release candidates.
- Child medication edit validation root cause fixed in 99f6833; explicit child medication edits now validate amount/unit before persistence. Older e80290e failures are historical.
- D-052: each consumption record is already rendered as a separately keyed, chronological card alongside ordinary follow-ups and edited by stable record ID. Keep the existing nested MedicationConsumptionRecord within the canonical Timeline store. Do not create a new persisted TimelineItem, repository or scheduler without explicit owner approval. Remaining work is shared subject/follow-up form redesign, responsive paired date/time and planned/reminder grouping.
- A-29 duplicate fixed by renaming Home inset row to A-33; A-29 stays D-053; A-34 covers Persian launcher labels.
- Release approval remains blocked for production signing; artifacts are debug-key signed. No tag or release. Real-device notifications/restart, backup/restore, UX/accessibility and owner acceptance remain open; Issue #19 and DEF-014 remain open.
- Never cancel in-progress Actions. Keep cancel-in-progress false. Continue phrase: «ادامه یادنگار کامل»


## Latest continuation handoff — 2026-12-16 — Checkpoint 86
- PR #339 → `main`, canonical branch `canonical-development`; PR remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`.
- Latest validated source/test SHA: `df3808f3e1f715c23b1633aaf2ac97cf2a95baa3`. Exact runs: CI 49644024557 SUCCESS; UI Evidence 49644024492 SUCCESS; Android Build 49644024510 SUCCESS (all six jobs).
- Root cause of intermediate `b1da77e` failure: responsive date/time Row cross-axis stretch and forced infinite width inside unbounded bottom-sheet constraints. Fixed in `df3808f` using bounded-width >=340dp gating, no vertical stretch, no forced infinite width and safe vertical fallback.
- Recovery escalations #1464, #1465, #1466 have resolution evidence and are closed; historical failed runs remain visible.
- D-052 medication timeline cards and stable-ID edit already exist; do not duplicate. Responsive paired date/time component is automated-verified. Remaining: broader shared form hierarchy, planned-time/reminder grouping, visual consistency and physical-device/owner acceptance.
- Issue #1457 P1–P4 is implemented and exact-SHA automated validation passed on `665e27b2c6359da1f364305f23b01e556f63339a` (CI #2281, UI Evidence #1657, Android Build #1846). A-36 is PARTIAL only for remaining manual/device/owner acceptance, RTL/narrow-width, semantic independence and backup/restore edge-case proof. Do not reimplement or create parallel model/theme/storage. Full-only; Simple remains isolated.
- A-35 tracks responsive editor; partial until broader D-052 and device gates close.
- No active Actions were cancelled. PR remains held; no merge/tag/release/publication. Physical-device notifications/restart, practical encrypted backup/restore, owner UX/accessibility and seven-day personal use remain open.
- Continue phrase: «ادامه یادنگار کامل»


## Continuation handoff — 2026-12-16 — Checkpoint 87 (validation in progress)
- Canonical branch `canonical-development`; official PR #339 → `main`, OPEN / DRAFT / UNMERGED / `orchestrator:hold`.
- Candidate source/test SHA: `a233738667f6af62df5a15dd2cef2ddaff6f9b74`.
- Root-cause correction: `TimelineReminderFieldGroup` now accepts an explicit `sectionKey` and assigns it to the nested `TimelineEditorSection`; both Full subject and follow-up editor call sites and the widget test were updated. Do not duplicate the reminder control implementation.
- UI Evidence #49651107520 SUCCESS. CI #49651107475 was still running (Simple quality passed; Full quality in Analyze). Android Build #49651107543 was still running (Full and Simple APK debug builds underway). No run was cancelled. Re-read natural completion before claiming current-SHA pass.
- Full launcher name is `یادنگار`, Simple is `یادنگار نسخه ساده`; distinct app IDs remain `com.mobinpda.lab.yadnegar` and `com.mobinpda.lab.yadnegar.simple`. Gradle flavor config and workflow checks for Debug + Release metadata are present. Current-SHA APK metadata verification is pending Android Build completion.
- Do not commit application source while these exact-head workflows are active. Preserve `cancel-in-progress: false`. Update checkpoint after results.
- Physical-device acceptance, encrypted backup/restore, owner UX/accessibility, Issue #19, DEF-014 and production signing for public release remain separate open gates. No merge/tag/release/publication.
- Continue phrase: «ادامه یادنگار کامل»


## Continuation handoff — 2026-12-16 — Checkpoint 88
- PR #339 → main remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; canonical branch `canonical-development`.
- Current branch head `e18d1871e294b507385e8817eb27af851401ad1e` is documentation-only. Candidate application source/test SHA remains `a233738667f6af62df5a15dd2cef2ddaff6f9b74`.
- Re-audited `TimelineReminderFieldGroup`, both Full editor callers and widget test: explicit `sectionKey` is correctly assigned to nested `TimelineEditorSection`; test asserts section identity and action/recurrence behavior. No further source change made.
- UI Evidence #49651107520 SUCCESS. CI #49651107475 attempt 3 remained IN PROGRESS (Simple quality passed; Full quality post-test evidence upload/cleanup). Android Build #49651107543 attempt 1 remained IN PROGRESS (Full/Simple debug APK build step). No failure conclusion reported. Log download returned BlobNotFound, so no guessed failure diagnosis.
- No Actions cancelled or rerun; do not cancel or supersede. Keep `cancel-in-progress: false`. Re-read natural completion before any new source commit or new validation.
- Full launcher is `یادنگار` / `com.mobinpda.lab.yadnegar`; Simple remains `یادنگار نسخه ساده` / `com.mobinpda.lab.yadnegar.simple`. Workflow asserts metadata in Debug and Release candidate APKs; current SHA artifact proof is pending Android completion.
- Physical-device notification/restart, encrypted backup/restore, owner UX/accessibility/beta, Issue #19, DEF-014 and production signing remain open. No merge/tag/release/publication.
- Continue phrase: «ادامه یادنگار کامل»


## Checkpoint 88 addendum — CI analyzer failure
- CI #49651107475 completed FAILURE on `a233738667f6af62df5a15dd2cef2ddaff6f9b74`; Simple quality SUCCESS; Full quality failed `flutter analyze` with exactly one issue: `timeline_editor_fields.dart:200:9 use_key_in_widget_constructors`.
- Cause: `TimelineReminderFieldGroup` constructor removed optional `super.key` when adding required `sectionKey`. Fix: restore `super.key` and keep `sectionKey`; do not suppress/relax lint.
- Android Build #49651107543 remains active on that SHA (Full + Simple debug APK jobs). Do not cancel. Wait for natural completion before source commit, then fix lint and validate exact successor SHA.


## Continuation handoff — 2026-12-16 — Checkpoint 89
- Canonical branch `canonical-development`; PR #339 → main OPEN / DRAFT / UNMERGED / merge hold.
- Fixed source SHA `41415627baa50821e578e9a537c9cf87c1e541a5`.
- Root cause: `use_key_in_widget_constructors` on shared `TimelineReminderFieldGroup`; fixed by restoring `super.key` and retaining required `sectionKey`. No lint suppression. Re-read source confirmed both fields; existing widget test still checks sectionKey.
- Prior CI #49651107475 failed on old SHA `a233738...`; addressed fix committed. Old Android #49651107543 remained active on old SHA and was not cancelled.
- New exact-head CI #49652222155 IN PROGRESS; UI Evidence #49652222251 IN PROGRESS; Android #49652222170 PENDING behind previous Android run. Both Android/CI concurrency settings use `cancel-in-progress: false`; preserve runs, do not cancel/rerun. Re-read exact-head results.
- Full launcher `یادنگار` / `com.mobinpda.lab.yadnegar`; Simple `یادنگار نسخه ساده` / `com.mobinpda.lab.yadnegar.simple`. Fixed-SHA APK metadata pending Android.
- Device notification/restart, encrypted backup/restore, UX/accessibility/beta, Issue #19, DEF-014 and production signing remain open. No merge/tag/release/publication.
- Continue phrase: «ادامه یادنگار کامل»


## Handoff — Checkpoint 90 (2026-12-16)
- Fixed source SHA `41415627baa50821e578e9a537c9cf87c1e541a5`: CI #49652222155 quality + simple-quality SUCCESS; UI Evidence #49652222251 screenshots SUCCESS.
- Previous Android run #49651107543 on old SHA `a233738...`: Full + Simple APK build jobs SUCCESS, but android-smoke-recovery job #152931697971 remains IN_PROGRESS at side-by-side install/full-app recovery proof. Do not cancel.
- Fixed-SHA Android run #49652222170 remains PENDING behind the older Android concurrency group. Do not cancel/rerun or commit source while active/queued.
- Previous Android artifacts exist: yadnegar-android-release-candidates, yadnegar-simple-apk-candidate, yadnegar-debug-apks. Existence alone does not prove fixed-SHA APK metadata or device smoke.
- PR #339 OPEN/DRAFT/UNMERGED/HOLD. No release. Remaining gates: notification/restart, encrypted backup/restore/data preservation, UX/accessibility + owner beta, Issue #19, DEF-014, production signing.
- Next: re-read old Android smoke job/run; allow completion; then verify fixed-SHA Android run and inspect artifacts/identity. Update Checkpoint after evidence. Avoid source commits while workflows are active/queued.


## Handoff — Checkpoint 91 (2026-12-16)
- Fixed source SHA `41415627baa50821e578e9a537c9cf87c1e541a5`: CI #49652222155 SUCCESS (quality + simple-quality); UI Evidence #49652222251 SUCCESS.
- Previous Android run #49651107543 on old SHA `a233738...` COMPLETED / SUCCESS across all six jobs: simple-apk, android-build, android-smoke-recovery, release-readiness, release-draft, release-approval.
- Prior smoke log: startup/recovery passed; storage marker preserved; staging cleanup passed; Simple install/launch/data isolation passed; Simple UI create/entries, process relaunch, persistence, rename/delete passed.
- Prior release-readiness records Full ID `com.mobinpda.lab.yadnegar`, Simple ID `com.mobinpda.lab.yadnegar.simple` (old SHA only).
- Important: prior release-approval workflow job is successful as a gate evaluation but its output explicitly says `candidate-ready-production-release-blocked`, `production_signing=blocked`, debug-key not production-signed, mutation_performed=none. No production approval/release.
- Fixed-SHA Android run #49652222170 now IN_PROGRESS on `41415627baa50821e578e9a537c9cf87c1e541a5`; both Full and Simple jobs active at Flutter setup. Do not cancel or supersede.
- PR #339 remains OPEN/DRAFT/UNMERGED/HOLD. No source commits while Android jobs active. Next: monitor exact-SHA build and any downstream smoke/recovery jobs, inspect artifacts and metadata, then checkpoint. Remaining: production signing, real-device notification/restart, encrypted backup/restore/data preservation, UX/accessibility + owner beta, Issue #19 governance, DEF-014 provenance.


## Handoff — Checkpoint 92 (2026-12-16)
- Source SHA `41415627baa50821e578e9a537c9cf87c1e541a5`: CI #49652222155 SUCCESS; UI Evidence #49652222251 SUCCESS.
- Android run #49652222170 still IN_PROGRESS at latest poll; never cancel it. Job #152934791941 simple-apk FAILED at Gradle dependency resolution: Maven Central HTTP 429 Too Many Requests for Kotlin 2.0.21 artifacts; Flutter pub get succeeded; Gradle retried once and got 429 again. Immediate root cause is upstream rate limiting, not a confirmed source-code error. Do not alter app code or Kotlin/Gradle versions.
- In combined android-build job #152934791383, Full debug APK build passed; Simple debug build was still active at last poll. Await final result/artifacts/downstream smoke.
- Likely contributing trigger: concurrent separate Simple and combined Android jobs both resolve same Gradle artifacts; this is a hypothesis, not confirmed. If repeat 429 after completion, consider workflow-only reliability mitigation with cache/backoff/serialization, preserving lockfile and checks.
- Old SHA Android #49651107543 succeeded including smoke/recovery, but does not validate fixed SHA. Old release approval output explicitly production_signing=blocked; debug-key only; no mutation.
- PR #339 remains OPEN/DRAFT/UNMERGED/HOLD. No source commit while run active; no merge/tag/release. Next: monitor run #49652222170; after complete inspect logs/artifacts; rerun only failed job if external 429 persists; update checkpoint with final results. Remaining real-device notification/restart, encrypted backup/restore, UX/accessibility/owner beta, Issue #19, DEF-014, production signing.


## Handoff — Checkpoint 93 (2026-12-16)
- Fixed source SHA `41415627baa50821e578e9a537c9cf87c1e541a5`: CI #49652222155 SUCCESS; UI Evidence #49652222251 SUCCESS.
- Android run #49652222170 still IN_PROGRESS. Combined job #152934791383: Full debug build SUCCESS; Simple debug build SUCCESS; package IDs + Persian launcher labels verification SUCCESS; debug APK upload SUCCESS. Artifact `yadnegar-debug-apks` ID `16933372660`, non-expired, 150,424,720 bytes.
- Separate simple-apk job #152934791941 failed due Maven Central HTTP 429 on Kotlin plugin artifacts, but combined job built both debug variants successfully without source changes. Treat as transient upstream rate-limit; no source defect confirmed. Parallel resolution is only a hypothesis. Do not alter versions/lockfile or weaken checks.
- Combined job is active at `Build full-app release candidate`; Simple release build, manifests, release artifact upload and downstream smoke/recovery still pending/unverified. Continue monitoring; never cancel.
- Old SHA Android run #49651107543 passed smoke/recovery, but does not validate fixed SHA. Old release approval explicitly production signing blocked.
- No source changes. Checkpoint docs updated using [skip ci] so active workflow was not superseded. PR #339 OPEN/DRAFT/UNMERGED/HOLD. No merge/tag/release.
- Next: monitor exact-SHA Android run; verify release builds/manifests/artifacts and downstream recovery; diagnose only evidenced failures. Remaining device notification/restart, encrypted backup/restore, UX/accessibility/owner beta, Issue #19, DEF-014, production signing.


## Handoff — Checkpoint 94 (2026-12-16)
- Android run #49652222170 attempt 2: SUCCESS, all 6 jobs. Full and Simple Release Candidate APKs, manifest, readiness, smoke/recovery, release draft and blocked approval artifacts inspected.
- Full release APK hash verified: `731d55a7ac144b710199fb8dda5a439eda4bb1ed09376286feeb8f6d9f05b38c`; combined-manifest Simple hash: `55b6deafb46f1f058e8bceed89b7aa29cfa9a850abb892b2ef13f4dd31d61857`.
- Separate Simple job had rebuilt the same variant and produced a different hash `b052fb14f631eb667cb0914733fe22e23938b14e17b5ec069d3ae3107c0a680e`. Duplicate build confirmed; parallel Gradle as a contributor to earlier Maven HTTP 429 remains a hypothesis.
- Workflow-only fix commit `acfdee0153829ea392c5d3b98c0db4be35596bf5`: simple-apk now depends on android-build, downloads the exact canonical APK, verifies package/label and hash against main manifest, then packages the same binary. No app source/dependency/test weakening.
- Fresh validation still active at checkpoint: Android #49659058736 (android-build active at Full debug APK); CI #49659058717 (Simple quality passed, Full Test active); UI Evidence #49659058729 SUCCESS. Do not cancel or commit source/workflow changes. When complete, verify standalone Simple artifact hash matches the canonical combined manifest and append final results.
- Release remains BLOCKED: debug-key signing only; approval artifact explicitly says blocked-production-signing and mutation_performed=none. No tag/release/publication.
- PR #339 remains OPEN/DRAFT/UNMERGED with orchestrator:hold.
- Open acceptance/gov gates: #719 physical device; #720 real backup/restore; #721 UX/accessibility owner acceptance; #722 DEF-014 provenance; #723 card system; #724 Full UX alignment; #19 required checks; #185 production signing; #1457 Full-only priority.



## ادامه کار UI/UX — ۱۶ دسامبر ۲۰۲۶

- مرجع جامع: D-020 + سند `TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md` برای تمام صفحات/حالت‌ها؛ D-021 برای Vazirmatn؛ D-028/#723 برای کارت‌ها؛ D-029/#724 برای Home/Detail نسخه کامل؛ D-052 برای فرم‌های موضوع و پیگیری با الهام از Microsoft To Do.
- D-052 از قبل تصویب شده بود؛ دوباره از مالک تصمیم‌گیری نخواه. چیدمان RTL یک‌ستونی و منظم، گروه‌بندی روشن، تاریخ/ساعت/یادآور استاندارد و رنگ‌های معنایی را اجرا کن. Microsoft To Do مرجع فرم است؛ TimeJot مرجع زبان بصری کل اپ؛ هویت و قابلیت‌های یادنگار حفظ شود.
- تغییرات کد Full-only: commit `d1f9765af1f0925c77c5a754bdf3d6e25444d387` (گروه‌بندی متن و وضعیت فرم پیگیری) و `502ca2d2a005ef0c6460227c00b2257db7a1e1ad` (گروه‌بندی مشخصات و شرح موضوع). Simple دست‌نخورده است.
- Exact candidate SHA: `502ca2d2a005ef0c6460227c00b2257db7a1e1ad`. Runs: CI `49676723391`, UI Evidence `49676723411`, Android `49676723378`؛ در زمان ثبت PENDING. قبل از هر source commit وضعیت دقیق را دوباره بخوان و نتیجه را فقط به همین SHA نسبت بده.
- بعد از تکمیل runها، خطاها را ریشه‌ای رفع کن؛ سپس ادامه D-052 (گروه‌بندی زمان برنامه‌ریزی‌شده/یادآور و انسجام فرم‌ها)، ممیزی تمام صفحات D-020، کارت‌های D-028 و Home/Detail D-029 را انجام بده. UI Evidence واقعی و تست‌های Light/Dark/RTL/عرض باریک/متن بلند/دسترس‌پذیری الزامی است.
- PR #339 باز، Draft، ادغام‌نشده و HOLD؛ هیچ merge/tag/release انجام نده.


## ادامه از Checkpoint 100 — ۱۶ دسامبر ۲۰۲۶

- Repo: `mobinpda-lab/YadNegar`; branch: `canonical-development`; only integration PR: #339 → main.
- Exact validated code/test SHA: `abbbe9eaf38a7e81db8348187ccac18ee2a7f6d8`.
- Exact runs all terminal SUCCESS: CI #49683285738; UI Evidence #49683285744 (22 tests / 25 screenshots); Android Build #49683285764 (all six jobs).
- Android exact-SHA evidence includes Full/Simple debug and release candidates, package IDs and Persian launcher labels, side-by-side installation, emulator smoke/recovery and readiness/draft/approval evidence artifacts. Emulator evidence is not physical-device acceptance.
- No in-progress run was cancelled. No test was weakened. No merge/tag/release/publication.
- Source change on this candidate: compact next-medication-dose row replaces the heavy nested blue panel while preserving content and widget keys.
- D-054 supersedes the older exact 1px card-gap clause. Shared card default is 6dp, not a binding exact-gap requirement.
- Current UI audit: `docs/product/YADNEGAR_UI_AUDIT_2026-12-16.md`. Full D-020/A-26 and D-052 remain PARTIAL. Next: finish route-by-route screen/state inventory, then implement coherent Full-only vertical slices using existing theme, card, form sections and pickers.
- Keep planned `scheduledAt`, actual `actualTakenAt` and notification `reminderAt` distinct. Keep canonical Timeline store/repository/scheduler. Do not duplicate medication event model or modify Simple unintentionally.
- Issue #1457 P1–P4 remains approved but not implemented/verified. Physical device, real notification/cancel/restart, practical encrypted backup/restore, owner UX/accessibility acceptance, Issue #19 and DEF-014 remain open.
- PR #339 stays OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge, tag or release.


## ادامه از Checkpoint 101 — اولویت P1 تا P4

- Branch: `canonical-development`; PR #339 only; do not create a parallel PR.
- Current code SHA: `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`.
- Domain enum `TrackedSubjectPriority` and `TimelineItem.rootSubjectPriority`: P1/P2/P3/P4, P3 default, root-only.
- JSON schema v16: legacy snapshots default to P3 without rewriting until next normal write; explicit unknown enum values fail closed; follow-up priority is rejected; backup/restore retains priority.
- Edit use case and Full subject edit form persist priority. Full home has priority filter and card badge. Shared theme extension contains Light/Dark semantic colors. Simple was not changed.
- Added repository tests for schema migration through v16, P3 legacy default, backup/restore round-trip, and child ownership rejection.
- Exact run state:
  - `520bdda37eca9f21cd74f621343a2392455dc6ac`: UI #49692447357 SUCCESS; CI #49692447525 IN_PROGRESS; Android #49692447618 IN_PROGRESS.
  - `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`: UI #49692579647 SUCCESS; CI #49692579382 PENDING; Android #49692579354 PENDING.
- Preserve active runs; don't push code until the in-progress/pending validation set is terminal, because branch push concurrency can supersede queued attempts.
- Remaining priority work: create dialog + QuickCapture parameter; detail display; shared reusable badge; widget tests for create/edit/filter and Light/Dark colors. Fix actual failures, do not weaken tests.
- Do not claim #1457 complete yet. PR #339 stays OPEN/DRAFT/UNMERGED/HOLD. No merge/tag/release.

## Checkpoint 102 — Root-cause correction

CI logs for #49692447525 identified: schema v15 was dropped from the accepted-version set after bump to v16, plus a hard-coded test expectation of 15. Fixed in one atomic commit `7f1eae45c08e5c8cf4bb9752f42707cc134fb77b`: add `medicationScheduleAnchorSchemaVersion` to accepted versions, update expected current version to 16, update migration test wording. Do not weaken tests.

Fix SHA validation pending: CI #49693204670; Android #49693204646. UI evidence #49692579647 passed on parent SHA `5ca452a`; no UI changed in fix commit. Older Android run #49692447618 on `520bdda` remains active and must be allowed to finish; debug APKs and metadata verification succeeded, release candidates are building. No active run was manually cancelled. Do not push further code until these runs are terminal.


## Checkpoint 103 — 2026-12-16 — exact-SHA validation completed

- Validated application/source/test SHA: `7f1eae45c08e5c8cf4bb9752f42707cc134fb77b`. The current PR head is later because of documentation-only checkpoint commits; no application source changed after this validated SHA.
- Exact-SHA workflows all reached terminal SUCCESS:
  - CI #49693204670 — Full quality and Simple quality both SUCCESS.
  - UI Evidence #49693204616 — SUCCESS.
  - Android Build #49693204646 — SUCCESS across all six jobs: android-build, simple-apk, android-smoke-recovery, release-readiness, release-draft and release-approval.
- Android exact-run evidence: Full and Simple APK builds and metadata checks passed; emulator side-by-side installation passed; startup/recovery passed; storage marker preserved; staging cleanup passed; Simple install/launch and data isolation passed. Smoke evidence and readiness artifacts were uploaded.
- Emulator output contained graphics-driver warnings (ColorBuffer/texture binding) after the functional smoke assertions had passed. They did not fail the job; retain as environment warnings, not as an app defect. A Python Element truth-value deprecation warning also appeared in the job output; no failing assertion resulted.
- Release readiness explicitly reports candidate verified, side-by-side install verified, Simple data isolation verified and smoke/recovery verified. Production signing remains BLOCKED: release-mode APKs are debug-key signed, not production-signed. Approval evidence says `approval_state=blocked-production-signing`, `mutation_performed=none`, and tag proposal only. No tag, GitHub Release or publication was created.
- Earlier Android run #49692447618 on predecessor SHA `520bdda` also completed SUCCESS; it is historical and not used instead of the exact-SHA evidence above. No active run was manually cancelled.
- Schema compatibility root cause remains corrected in `7f1eae4`: schema v15 remains readable after schema v16, and current-version tests assert v16. No tests were removed or weakened.
- Issue #1457 is NOT complete yet. Remaining approved scope: priority selection in the Full create-subject dialog and QuickCapture application path (only for root subjects, not arbitrary child entries), shared reusable priority badge, display in subject detail, and focused create/edit/filter + Light/Dark widget tests. P3 remains the default; child follow-ups must not own priority. Avoid duplicating priority logic or storage.
- Next execution: implement the remaining root-subject priority UI as one coherent Full-only slice, then validate its exact new SHA with CI, UI Evidence and Android Build. Do not modify Simple or change schema again unless a demonstrated migration need exists.
- Separate acceptance gates remain open: physical-device notification/cancel/restart; hands-on encrypted backup/restore and data preservation; owner UX/accessibility acceptance; Issue #19 required-check governance; DEF-014 branch provenance; Issue #185 production signing.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD with `orchestrator:hold`. No merge, tag, release or publication.


## Checkpoint 104 — 2026-12-16 — root subject priority UI slice (validation pending)

- Canonical branch: `canonical-development`; official integration PR #339 → `main`; PR remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Exact application/source/test SHA: `1f6c86fe580a6065ba4580825ca31650200c24c6`.
- Full-only implementation:
  - Added P1–P4 selection to the Full create-subject dialog; P3 is the default.
  - Passed priority through QuickCapture only when an explicit tracked root subject type is supplied. Passing priority without a root subject type is rejected; generic capture paths do not receive a priority value.
  - Added one reusable `TrackedSubjectPriorityBadge`, used by Full Home and Subject Detail.
  - Subject Detail displays priority only for a recognized root subject.
  - No schema change and no duplicate storage/model introduced. Simple source/tests were not edited.
- Regression coverage added/updated:
  - Create dialog selects P1 and verifies persisted root priority.
  - Medication subject creation keeps default P3.
  - QuickCapture tests explicit priority, P3 default and rejection without root subject type.
  - Edit test verifies priority selection persists.
  - Detail test verifies the shared badge.
  - Light/Dark tests verify semantic priority foreground/background/border colors.
- Exact-SHA validation:
  - UI Evidence run #49701639280: SUCCESS; artifact `yadnegar-ui-evidence` ID `16954179716` (868,136 bytes).
  - CI run #49701639228, attempt 2: IN_PROGRESS at last read. Simple quality job SUCCESS; Full Analyze SUCCESS; Full Test IN_PROGRESS. Do not claim full CI pass until terminal.
  - Android Build run #49701639226, attempt 2: IN_PROGRESS at last read. The previous attempt failed while resolving Kotlin 2.0.21 artifacts because Maven Central returned HTTP 429 Too Many Requests. This is an upstream dependency-fetch failure, not evidence of a source compile defect. The current attempt is allowed to continue; do not cancel it.
  - No in-progress workflow was cancelled. No code/workflow commit was pushed after this source SHA.
- Continue by allowing CI and Android attempt 2 to finish. Inspect any failing test/build logs and fix only demonstrated root causes; do not weaken or remove tests. Re-run exact-SHA gates only when required and preserve all active runs.
- Release remains blocked: production signing is not established. No merge, tag, GitHub Release or publication.
- Other open gates remain: physical-device notification/cancel/restart; hands-on encrypted backup/restore and data preservation; owner UX/accessibility acceptance; Issue #19 required-check governance; DEF-014 branch provenance; Issue #185 production signing.
- This checkpoint update is documentation-only and does not alter application source. Validation is PENDING, not complete.


## Checkpoint 105 — 2026-12-16 — priority regression test root causes corrected; exact-SHA validation pending

- Continued from Checkpoint 104 on `canonical-development`; official PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Source/test SHA reviewed: `1f6c86fe580a6065ba4580825ca31650200c24c6`.
- Exact-SHA workflow outcomes after the previous checkpoint:
  - CI #49701639228: FAILURE in Full `quality` test step; 437 tests passed and 2 failed. Simple quality passed; Full Analyze passed.
  - UI Evidence #49701639280: SUCCESS.
  - Android Build #49701639226: SUCCESS across all six jobs, including Full/Simple APK candidates, metadata checks, emulator smoke/recovery, readiness and release evidence.
- Root causes isolated from CI logs in `tracked_subject_priority_test.dart`:
  1. Edit-priority test called `ensureVisible` before the keyed control had been materialized in the scrollable form. Updated the test to use `scrollUntilVisible` against the form's keyed ListView for both priority and save controls; assertions and product behavior remain unchanged.
  2. Light/Dark badge test supplied a dark ThemeData only through `MaterialApp.theme`, without selecting a dark theme mode. Updated the fixture to supply explicit light and dark themes and set `themeMode` for each case. This preserves and correctly tests the intended production theme extension values.
- Test-only correction committed as `d8452c1ea052f670f9c2d6ebc9c14715b7ed9ec3` (`test(priority): exercise lazy edit form and explicit dark theme`). No production source, schema, persistence, Simple app, or product behavior was changed in this fix.
- Live workflow lookup for exact fix SHA `d8452c1` returned no push or pull_request runs and combined status returned no checks. Therefore the fix is committed but NOT yet validated by CI; do not mark #1457 complete or claim a pass. UI/Android evidence from parent SHA `1f6c86f` does not transfer to the new test SHA.
- All workflows inspected for the parent SHA were terminal; no active workflow was cancelled or rerun. Preserve any newly appearing run on `d8452c1`; do not create extra commits while its validation is pending.
- Next: obtain exact-SHA CI, UI Evidence and Android Build for `d8452c1`; inspect any remaining failure and fix the demonstrated cause only. Keep all tests and assertions. If the workflow trigger does not start automatically, use an authorized repository workflow-dispatch path rather than rewriting application files to force runs.
- Release remains blocked by production signing and separate owner/device/governance gates: physical-device notification/cancel/restart; hands-on encrypted backup/restore and data preservation; owner UX/accessibility acceptance; Issue #19 required-check governance; DEF-014 branch provenance; Issue #185 production signing.
- No merge, tag, GitHub Release or publication. Preserve `orchestrator:hold`.


## Handoff — Checkpoint 106 / 2026-12-16

- Start from validated source/test SHA: `665e27b2c6359da1f364305f23b01e556f63339a`.
- Exact-head CI #2281 / run `49735240952`, UI Evidence #1657 / run `49735240946`, Android Build #1846 / run `49735240986`: all completed SUCCESS. CI Full+Simple passed; UI screenshots rendered/uploaded; Android Full+Simple APK candidates, emulator side-by-side install/recovery, readiness, release draft and approval/rollback evidence passed.
- The only code delta for this wave was test-only `pumpAndSettle()` before the Light/Dark priority badge color assertion. No product source/schema/Simple behavior changed; no test weakened.
- Do not claim production-ready/publicly released. First resolve Issue #185 production signing, Issue #19 required-check enforcement, physical-device notification/restart, hands-on encrypted backup/restore/data preservation, UX/accessibility owner acceptance and DEF-014 provenance. Then obtain explicit owner acceptance and separately reconcile/authorize PR #339.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, release or publication. No workflow was cancelled.
- Documentation updates are not the validated application SHA; preserve `665e27b2c6359da1f364305f23b01e556f63339a` as the exact tested source/test reference.


## Handoff — Checkpoint 107 / 2026-12-16

- Continue from validated source/test SHA `665e27b2c6359da1f364305f23b01e556f63339a`; exact-SHA CI #2281, UI Evidence #1657 and Android Build #1846 passed.
- Checkpoint 107 corrected stale A-36 status in `docs/ACCEPTANCE_MATRIX.md` (docs-only commit `4fcbe754f537aad1993daea03233f7a43d792f7c`). P1–P4 is implemented and automated validation passed, but A-36/Issue #1457 remains PARTIAL for manual/device/owner acceptance and explicit RTL/narrow-width, independence and backup/restore edge-case audit.
- Do not close Issue #1457 or claim full acceptance until those remaining criteria have evidence. Simple remains untouched. No application source/test change was made in Checkpoint 107.
- PR #339 stays OPEN/DRAFT/UNMERGED with `orchestrator:hold`. Production signing #185, ruleset enforcement #19, device proof, encrypted backup/restore and owner acceptance remain open. No merge, tag or release.


## Handoff — Checkpoint 110 / 2026-12-16

- Continue monitoring exact test SHA `d41e8c83afd27025211103ded23ce662fca95747`.
- UI Evidence #1658 / `49752771095` SUCCESS. CI #2282 / `49752771019` QUEUED. Android Build #1847 / `49752771208` IN_PROGRESS at Full debug APK build. Do not claim complete validation until CI and Android are terminal.
- Root cause addressed in test fixture only: explicit Light/Dark ThemeData and matching ThemeMode. Keep all assertions and production code unchanged.
- Do not cancel active runs or add more source commits while they are running. PR #339 remains OPEN/DRAFT/UNMERGED/HOLD; no merge/release.


## Handoff — Checkpoint 111 / 2026-12-16

- Latest exact validated source/test SHA: `d41e8c83afd27025211103ded23ce662fca95747`.
- Exact-SHA workflows are now all terminal SUCCESS: UI Evidence #1658 / `49752771095`; CI #2282 / `49752771019` (Simple + Full quality); Android Build #1847 / `49752771208` (Android build, Simple APK, recovery smoke, release readiness/draft/approval jobs).
- This supersedes the pending status in Handoff/Checkpoint 110. Do not cancel or rerun these completed workflows. No tests were removed or weakened; the correction was test-fixture-only and did not change production behavior.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD on `canonical-development`. Keep `orchestrator:hold`; do not merge, tag, or release while the remaining gates are open.
- Continue with evidence-led work on the remaining A-36 / Issue #1457 acceptance: semantic independence, RTL/narrow-width, backup/restore edge cases, physical-device and owner UX/accessibility acceptance. Separately resolve Issue #185 signing, Issue #19 required-check governance, DEF-014 provenance and explicit owner release authorization.
- No workflow was cancelled or rerun. The checkpoint/handoff updates are documentation-only with `[skip ci]`.


## Handoff — Checkpoint 112 / 2026-12-16

- Current test commit: `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`.
- Regression tests now explicitly cover medication schedule edits preserving root priority and waiting-for-response child state remaining independent from parent priority.
- Exact-SHA UI Evidence #1659 / `49786746525` SUCCESS; CI #2283 / `49786746142` IN_PROGRESS; Android Build #1848 / `49786746073` IN_PROGRESS. Preserve existing runs; no cancellation/rerun. Inspect final results before further source/test edits.
- PR #339 stays OPEN/DRAFT/UNMERGED/HOLD. Do not close #1457 until RTL/narrow-width, backup/restore and device/owner acceptance are evidenced. Issue #560 physical device, #19 required-check enforcement, #185 production signing, and DEF-014 provenance remain open. No merge/tag/release.
- This checkpoint/handoff update is documentation-only with `[skip ci]`.


## Handoff — Checkpoint 113 / 2026-12-16

- Continue monitoring exact test SHA `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`.
- UI Evidence #1659 / `49786746525` SUCCESS; CI #2283 / `49786746142` SUCCESS (Full + Simple quality).
- Android Build #1848 / `49786746073` is still active: `android-build` and `simple-apk` passed; `android-smoke-recovery` job `153388370173` remains IN_PROGRESS. Preserve and poll this same job; do not cancel, rerun, or add source/test commits until it finishes.
- The docs-only Checkpoint 113 update uses `[skip ci]`; no source/test change. PR #339 remains OPEN/DRAFT/UNMERGED/HOLD; no merge/tag/release. Physical-device/owner acceptance, signing #185, required checks #19, DEF-014 and UX acceptance remain open.


## تحویل ادامه کار — Checkpoint 123 / 2026-12-17

- شاخه canonical: `canonical-development`؛ PR رسمی #339 همچنان OPEN / DRAFT / UNMERGED / `orchestrator:hold` است.
- HEAD ممیزی‌شده پیش از ثبت این checkpoint: `522ed5d4da41c7552eb9f59ea507e97cbff3ab4e`؛ نامزد معتبر سورس/تست: `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`.
- فاصله ۲۸ commit صرفاً مستنداتی است؛ هیچ فایل app/test/workflow/dependency/schema تغییر نکرده. روی SHA نامزد: CI #49812315620 با ۴۴۳ تست Full و Simple Quality موفق؛ UI #49812315693 موفق؛ Android #49812315794 با هر شش job موفق.
- برای HEAD مستنداتی فعلی اجرای تازه‌ای ثبت نشده؛ هیچ اجرای فعالی لغو یا تکرار نشده است. خطای سورس تازه‌ای در این ممیزی اثبات نشد.
- گیت‌های باز: تست گوشی واقعی و اعلان‌ها (#560)، خروج بتای شخصی/پشتیبان‌گیری و UX مالک (#1448)، پذیرش دستی اولویت و زمان‌بندی دارو (#1457/#1460)، required checks (#19)، امضای تولیدی مالک‌محور (#185)، ممیزی DEF-014.
- main طبق آخرین ممیزی Checkpoint 122 روی `a0216630646237452e74168b38e60eecd264c0cc` بود؛ CI push موفق است اما مدرک orchestrator از نوع workflow_dispatch و Android exact-main موجود نیست و ابزار متصل dispatch مجاز ارائه نمی‌کند.
- تغییر این checkpoint فقط مستنداتی و `[skip ci]` است؛ PR را merge نکن، انتشار نده و تا تکمیل گیت‌های مالک/دستگاه/حاکمیتی HOLD را حفظ کن.
- گزارش کامل: `docs/checkpoints/CHECKPOINT_123_2026-12-17.md`.


## تحویل ادامه کار — Checkpoint 124 / 2026-12-17

- مقایسه تازه نشان داد `main` فقط یک کامیت جلوتر از `canonical-development` است؛ کامیت جدید فایل `.github/workflows/test-beta-release.yml` را اضافه کرده است. این Workflow روی main است، نه روی HEAD فعلی canonical.
- Workflow بتای آزمایشی فقط با `workflow_dispatch` اجرا می‌شود و PR #339، SHA دقیق، CI/UI/Android موفق روی همان SHA و Artifactهای exact-run را بررسی می‌کند؛ خروجی آن فقط TEST/BETA با امضای debug است، نه production.
- ابزارهای GitHub متصل در این نشست عملیات dispatch ندارند؛ بنابراین اجرا/انتشار بتا انجام نشده و نباید ادعای آن ثبت شود. برای HEAD فعلی run جدید PR/push دیده نشد؛ هیچ اجرای فعالی لغو یا تکرار نشد.
- شواهد نامزد سورس `fcbf2d77...` هنوز CI #49812315620، UI #49812315693 و Android #49812315794 موفق هستند؛ اما exact-current-head نیستند و گیت جدید بتا را پاس نمی‌کنند.
- هیچ تغییر سورس/تست، merge، tag یا release انجام نشده. PR #339 در HOLD بماند. گیت‌های #560/#1448/#1457/#1460، #19، #185 و DEF-014 باز هستند.
- ابتدا یک‌کامیت جدید main و اثرش بر base/PR را ایمن reconcile کن؛ سپس exact-head CI/UI/Android بگیر و با run ID واقعی، TEST-BETA را از GitHub Actions اجرا کن، وقتی dispatch مجاز در دسترس باشد.
- گزارش کامل: `docs/checkpoints/CHECKPOINT_124_2026-12-17.md`.


## تحویل ادامه کار — Checkpoint 125 / 2026-12-17

- PR #339 به `main` باز، Draft و Unmerged است. canonical پیش از این checkpoint روی `79d8e0fa...` و main روی `a0216630...` است؛ main یک کامیت جلوتر و فقط شامل Workflow انتشار TEST-BETA است.
- شواهد معتبر کد/تست روی `fcbf2d77...`: CI #49812315620 موفق (۴۴۳ تست Full + Simple Quality)، UI #49812315693 موفق، Android #49812315794 موفق. روی HEAD فعلی canonical اجرای تازه‌ای برای push/PR دیده نشد؛ هیچ اجرای فعالی لغو یا تکرار نشد.
- تطبیق ایستا: نام Artifactها و فیلدهای smoke با Android Build سازگارند؛ نسخه فعلی pubspec یعنی `0.1.0+1` با guard نسخه در TEST-BETA یکسان است.
- گپ مهم: TEST-BETA فقط روی main است و فقط `workflow_dispatch` دارد. CI برای PR بدون path filter اجرا می‌شود، اما path filterهای Android و UI فایل `.github/workflows/test-beta-release.yml` را شامل نمی‌شوند؛ افزودن تنها فایل بتا به canonical برای گرفتن شواهد exact-head کافی نیست. هر دو workflow اندروید و UI از `workflow_dispatch` پشتیبانی می‌کنند، ولی ابزار متصل در این نشست dispatch ندارد.
- اقدام بعدی: Workflow main را از مسیر PR و با بازبینی triggerها به canonical وارد کن؛ برای CI/UI/Android exact-head مسیر dispatch مجاز یا اصلاح path filter در base و canonical را با طرح آزمون روشن فراهم کن؛ سپس سه اجرای موفق روی SHA واحد و Android run ID دقیق بگیر و TEST-BETA را اجرا کن.
- نسخه hardcode شده در publisher در حال حاضر با pubspec یکی است، اما برای نسخه‌های آینده باید از manifest همان run استخراج شود یا با contract test نگه‌داری شود.
- PR #339 در HOLD بماند؛ پذیرش دستگاه/مالک #560/#1448/#1457/#1460، governance #19، signing #185 و DEF-014 باز هستند. هیچ merge/tag/release انجام نشده.
- گزارش کامل: `docs/checkpoints/CHECKPOINT_125_2026-12-17.md`.


## تحویل ادامه کار — Checkpoint 126 / 2026-12-17

- SHA کانونی پیش از مستندسازی: `dbe57ddeee8e6985308bbe61f37dcf6e0330cf55`.
- اصلاحات workflow: publisher بتا به canonical اضافه شد؛ path آن در فیلترهای PR/push مربوط Android و UI اضافه شد؛ version/tag/title از `RELEASE_MANIFEST.txt` همان اجرای Android استخراج می‌شوند.
- اجرای exact-SHA برای push و pull_request هنوز پیدا نشد؛ status خالی است؛ هیچ تستی لغو، rerun یا dispatch نشده. این تغییرات هنوز اعتبارسنجی CI ندارند.
- یافته حیاتی: PR #339، OPEN/DRAFT/UNMERGED ولی `mergeable=false`, `mergeable_state=dirty`؛ ۱۴۷۴ کامیت، ۱۳۳ فایل، ۳۳۰۸۳ افزودن و ۳۱۴۹ حذف. مقایسه مستقیم main با PR diverged است (head جلو ۱۴۷۴، عقب ۱). برداشت «فقط مستندات» در Checkpoint 125 برای اختلاف کل PR صحیح نبود؛ مقایسه candidate تا head با مقایسه PR تا main یکی نیست.
- PR #339 را ادغام نکن. شاخه پاک از tip فعلی main بساز و فقط تغییرات ضروری و بازبینی‌شده را دسته‌ای منتقل کن؛ هیچ تستی حذف یا ضعیف نشود. ابزار متصل dispatch workflow ندارد؛ اجرای TEST-BETA نیازمند dispatch مجاز از GitHub Actions است.
- نامزد سبز قبلی همچنان `fcbf2d77...`: CI #49812315620 (۴۴۳ تست Full + Simple Quality)، UI #49812315693، Android #49812315794؛ این نتایج به SHA جدید تعمیم داده نمی‌شوند.
- پذیرش‌های باز: #560/#1448/#1457/#1460، governance #19، signing #185، DEF-014. هیچ merge/tag/release انجام نشده.
- جزئیات: `docs/checkpoints/CHECKPOINT_126_2026-12-17.md`.


## تحویل ادامه کار — Checkpoint 127 / 2026-12-17

- HEAD کانونی: `be967385278185b046ce91706785163d5a1c113c`. PR #339 باز، Draft، ادغام‌نشده و در HOLD است؛ GitHub وضعیت `dirty` و غیرقابل ادغام گزارش می‌کند.
- اختلاف مستقیم با main: شاخه ۱۴۷۸ کامیت جلو و یک کامیت عقب است؛ PR شامل ۱۳۴ فایل، ۳۳۱۹۲ افزودن و ۳۱۴۹ حذف است.
- چهار کامیت پس از Checkpoint 126 فقط مستندات را تغییر داده‌اند؛ کد برنامه، تست، workflow، وابستگی و schema تغییر نکرده است.
- استعلام زنده Actions تعداد اجرای درحال‌اجرا را صفر گزارش کرد؛ برای HEAD فعلی اجرای push/PR پیدا نشد. هیچ اجرایی لغو یا دوباره اجرا نشده است.
- آخرین نامزد سبز کد و تست همچنان `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` است: CI با ۴۴۳ تست Full و Simple، UI و Android موفق؛ این شواهد به HEAD جدید یا ادغام workflow بتا تعمیم داده نمی‌شود.
- PR #339 ادغام نشود. مسیر امن: شاخه تمیز از main فعلی، بررسی مالکیت و انتقال انتخابی تغییرات لازم به ترتیب وابستگی، حفظ تمام تست‌ها و اعتبارسنجی یک SHA واحد. ابزار متصل عملیات امن rebase/cherry-pick یا dispatch ندارد.
- در این ممیزی خطای کد بازتولید نشد و هیچ کد/تستی تغییر نکرد. هیچ merge/tag/release انجام نشد. پذیرش‌های #560/#1448/#1457/#1460، حاکمیت #19، امضای تولیدی #185 و DEF-014 باز هستند.
- جزئیات: `docs/checkpoints/CHECKPOINT_127_2026-12-17.md`.


## تحویل ادامه کار — Checkpoint 128 / 2026-12-17

- شاخه تمیز `fix/clean-integration-from-main-2026-12-17` از main فعلی `a0216630646237452e74168b38e60eecd264c0cc` ساخته شد. PR #1480 با SHA `0adfd9adde9637293d9b66080c4173d9cf24918d` باز و Draft است؛ در بررسی اولیه mergeable=true / unstable بود.
- ۱۰۶ مسیر غیرمستنداتی از نامزد سبز قبلی `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` منتقل شد؛ ۲۰ مسیر مستندات/README عمداً کنار گذاشته شد؛ workflow انتشار TEST-BETA موجود در main حفظ شد.
- اعتبارسنجی تازه روی SHA دقیق در جریان است: CI #50026265105، UI #50026265112، Android #50026265107. هر سه در آخرین بررسی در حال اجرا بودند. هیچ آزمایشی لغو یا دستی دوباره اجرا نشده و پس از شروع اجراها HEAD تغییر نکرده است.
- موفقیت‌های قبلی CI/UI/Android روی SHA قبلی هستند و جایگزین نتیجه اجراهای جدید نیستند. تا سبز شدن هر سه اجرای جدید و بسته شدن پذیرش‌های دستگاه/مالک، ادغام نکن.
- PR قدیمی #339 در HOLD و dirty باقی می‌ماند. گیت‌های باز: #560/#1448/#1457/#1460، #19، #185 و DEF-014. هیچ merge/tag/release انجام نشده.
- جزئیات: `docs/checkpoints/CHECKPOINT_128_2026-12-17.md`.


### به‌روزرسانی نتایج Checkpoint 128
- UI Evidence #50026265112 روی SHA دقیق `0adfd9adde9637293d9b66080c4173d9cf24918d` موفق شد.
- CI #50026265105: Simple Quality موفق؛ اسکن امنیتی وابستگی‌ها و Flutter Analyze موفق؛ Full Flutter Test هنوز در حال اجراست.
- Android Build #50026265107: ساخت APK نسخه Full در جریان است؛ مراحل بعدی ساخت/بررسی APK و release candidate هنوز انجام نشده‌اند.
- تا آخرین بررسی خطای ناموفق مشاهده نشده؛ نتیجه کامل CI و Android هنوز صادر نشده است. هیچ اجرایی لغو یا دوباره اجرا نشده و HEAD مربوط به PR #1480 تغییر نکرده است.
