# یادنگار نسخه ساده — مرجع قطعی ادامه کار

> این سند مرجع مستقل و پایدار ادامه مأموریت YadNegar Simple است. در شروع هر گفتگوی جدید، ابتدا همین سند، Issue #562، PR #339 و HEAD زنده شاخه بررسی شوند. گزارش‌های قدیمی فقط سابقه‌اند و نباید جای شواهد HEAD فعلی را بگیرند.

## 1) شناسه‌ها و مسیر رسمی

- مالک محصول: مبین
- مخزن: `mobinpda-lab/YadNegar`
- محصول: یادنگار نسخه ساده (YadNegar Simple)
- تصمیم پایه: D-026 در `docs/DECISION_LOG.md`
- Issue مرجع محصول و پذیرش: [#562](https://github.com/mobinpda-lab/YadNegar/issues/562)
- شاخه یگانه توسعه: `canonical-development`
- تنها PR رسمی ادغام: [#339](https://github.com/mobinpda-lab/YadNegar/pull/339) → `main`
- SHA مبنای main در آخرین ممیزی: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`
- HEAD زنده PR/شاخه در ممیزی 2026-12-11: `ebc57a9e95b31acd94110fafe093c512730ed5a8`
- PR #339: OPEN / DRAFT / UNMERGED؛ برچسب/نگه‌دارنده `orchestrator:hold` باید حفظ شود.
- هیچ شاخه ادغام یا PR موازی برای Simple ایجاد نشود.

## 2) تصمیم‌های قطعی محصول

### D-026 — اپ مستقل
1. «یادنگار نسخه ساده» اپلیکیشنی مستقل و جداگانه در همان مخزن است؛ نه حالت ساده‌شده یا جایگزین برنامه کامل.
2. شناسه Android آن `com.mobinpda.lab.yadnegar.simple` و شناسه برنامه کامل `com.mobinpda.lab.yadnegar` است.
3. هر دو برنامه باید هم‌زمان نصب شوند و نام، چرخه عمر، تنظیمات و فضای ذخیره‌سازی خصوصی مستقل داشته باشند.
4. مدل محصول Simple فقط Event (کار/موضوع) و Entry (پیگیری) است.
5. برنامه کامل، Issue #454، داده‌ها و رفتارهای آن نباید تغییر، حذف یا ساده‌سازی شوند.
6. فایل/مخزن محلی مستقل برای Simple مجاز است چون اپ جداست؛ این مجوز ایجاد ذخیره‌سازی موازی درون برنامه کامل نیست.
7. استفاده مجدد فقط از ابزارهای عمومی و خنثی مجاز است؛ مدل، مخزن داده، اعلان، مسیریابی و رفتار دو اپ به هم وابسته نشوند.

### دامنه و رفتارهای الزامی
- فهرست موضوع‌ها؛ ساخت، مشاهده، ویرایش و حذف Event.
- ثبت چند Entry برای هر Event؛ ویرایش و حذف Entry؛ تاریخچه متعلق به همان Event.
- Entry خالی هنگام ذخیره به‌صورت خودکار «پیگیری» شود.
- پس از ذخیره Entry، فرم ثبت پیگیری فوراً بسته شود.
- کشیدن ردیف Event به چپ یا راست، فرم ثبت سریع پیگیری همان Event را باز کند.
- تاریخ شمسی و ساعت ۲۴ساعته فارسی در ثبت، ویرایش و نمایش؛ کنترل تقویم و ساعت کنار هم.
- عبارت «Iran Standard Time» یا هر برچسب منطقه زمانی در UI نمایش داده نشود.
- جست‌وجوی ساده باید عنوان Event و متن Entryها را پوشش دهد.
- تاریخچه Entryها مرتب‌سازی زمانی داشته باشد؛ پیش‌فرض جدیدترین به قدیمی‌ترین و امکان تغییر به قدیمی‌ترین به جدیدترین.
- آیکون مرتب‌سازی در تب «تاریخچه» کنار جست‌وجو قرار گیرد.
- متن آخرین پیگیری در ردیف اصلی حداکثر دو خط با امکان باز/بسته‌شدن و سه‌نقطه باشد.
- فاصله زمانی از آخرین پیگیری در ردیف اصلی، زیر تاریخ/ساعت و با قلم کوچک‌تر نمایش داده شود؛ شمار پیگیری در ردیف اصلی نمایش داده نشود.
- واژه «گذشته» در برچسب فاصله زمانی ممنوع است.
- فاصله زمانی با ارقام فارسی و دقیقه/ساعت نمایش داده شود؛ برای بازه‌های طولانی‌تر، سال/ماه/روز بر اساس تقویم جلالی و سپس ساعت/دقیقه محاسبه شود.
- در جزئیات Event، فاصله زمانی هر Entry جداگانه و بر اساس زمان ثبت همان Entry، زیر تاریخ/ساعت خودش نمایش داده شود؛ از منطق مشترک موجود استفاده شود و موتور زمان موازی ساخته نشود.
- رابط تمام صفحات باید از سلسله‌مراتب و الگوی تعاملی TimeJot الهام بگیرد؛ نام و هویت YadNegar حفظ شود و برند یا دارایی اختصاصی TimeJot کپی نشود.
- فارسی، راست‌به‌چپ و فونت Vazirmatn.

### پشتیبان‌گیری و بازیابی
- رابط Simple از مسیر فعلی Export/Import استفاده کند؛ موتور پشتیبان‌گیری یا مخزن موازی ساخته نشود.
- خروجی JSON باید از داده‌های Simple باشد.
- انتخاب فایل بازیابی فقط برای فایل پشتیبان مجاز است؛ این مجوز افزودن پیوست به Event/Entry یا file picker پیوست نیست.
- فایل نامعتبر، خراب یا ناسازگار باید با پیام فارسی رد شود و داده موجود دست‌نخورده بماند.
- تأیید و انتخاب فایل در رابط و بازیابی موفق/ناموفق باید روی دستگاه واقعی نیز بررسی شود.

### خارج از محدوده
پروژه، مرکز، دسته‌بندی، برچسب، اشخاص، یادآور/اعلان، دارو، تکرار، چک‌لیست، پیوست، همگام‌سازی تقویم، داشبورد، گزارش پیشرفته و قابلیت‌های اختصاصی برنامه کامل. هیچ همگام‌سازی یا مهاجرت خودکار داده بین دو اپ انجام نشود.

## 3) تصمیم تکمیلی ثبت‌شده از درخواست‌های مالک

درخواست‌های ثبت‌شده در گفتگو و Issue #562 که باید به‌عنوان قرارداد UI نسخه Simple حفظ شوند:
- حذف کامل واژه «گذشته» از برچسب زمان سپری‌شده.
- نمایش فاصله زمانی تقویمی با سال/ماه/روز/ساعت/دقیقه و ماه‌های شمسی.
- نمایش فاصله مستقل هر پیگیری در صفحه جزئیات، نه یک مقدار مشترک برای همه.
- مرتب‌سازی تاریخچه با آیکون کنار جست‌وجو؛ پیش‌فرض جدیدترین اول.
- شمار پیگیری از ردیف خانه حذف بماند.
- کنترل‌های تاریخ و ساعت کنار هم بمانند.
- تاریخچه و ردیف اصلی، متن پیگیری و ترتیب زمانی را هنگام تغییر مرتب‌سازی/نمایش فاصله زمانی خراب نکنند.

## 4) آخرین ممیزی زنده — 2026-12-11

### وضعیت HEAD
- شاخه: `canonical-development`
- HEAD: `ebc57a9e95b31acd94110fafe093c512730ed5a8`
- عنوان آخرین commit: `Fix history sort test navigation to History tab`
- PR #339: OPEN / DRAFT / UNMERGED، base `main`، base SHA `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- تغییر آخرین commit فقط اصلاح مسیر آزمون برای بازکردن تب «تاریخچه» بود؛ این commit به‌تنهایی مشکل فعلی CI را حل نکرد.

### شواهد دقیق همین HEAD
| مورد | نتیجه | شناسه |
|---|---|---|
| CI / Quality | FAIL؛ 335 موفق، 1 ناموفق | [48678051420](https://github.com/mobinpda-lab/YadNegar/actions/runs/48678051420) |
| UI Evidence | SUCCESS | [48678051259](https://github.com/mobinpda-lab/YadNegar/actions/runs/48678051259) |
| Android Build | SUCCESS؛ تمام 5 job موفق | [48678051258](https://github.com/mobinpda-lab/YadNegar/actions/runs/48678051258) |
| Release readiness | candidate verified؛ production signing blocked | artifact `16471516189` |
| Android smoke/recovery | نصب هم‌زمان، جداسازی داده و smoke/recovery شبیه‌ساز موفق | artifact `16469763800` |

### علت دقیق شکست CI
- آزمون: `test/simple/simple_app_widget_test.dart`
- نام آزمون: `Entry history is newest-first and edit opens saved Jalali date and 24-hour time`
- خط شکست: 528
- انتظار فعلی: `find.text('۱۴۰۵/۰۹/۱۸'), findsOneWidget`
- نتیجه واقعی: دو ویجت با همین تاریخ پیدا شده‌اند؛ یک مورد در محتوای صفحه و یک مورد در فرم ویرایش.
- کل خروجی: 335 tests passed, 1 failed.
- این شواهد به‌تنهایی خرابی عملکرد ویرایش را ثابت نمی‌کند؛ فعلاً شکست assertion/locator آزمون است.
- اقدام اصلاحی: finder را به محدوده فرم ویرایش/کنترل تاریخ محدود کن یا به‌صورت معنایی مقدار انتخاب‌شده را بررسی کن؛ آزمون تاریخ شمسی و ساعت ذخیره‌شده را حذف یا ضعیف نکن. سپس تمام CI را روی SHA جدید اجرا کن.

### APK کاندید روی همین HEAD
اطلاعات از artifact آمادگی انتشار `16471516189`:
- version: `0.1.0+1`
- full application ID: `com.mobinpda.lab.yadnegar`
- Simple application ID: `com.mobinpda.lab.yadnegar.simple`
- full APK SHA-256: `e183f273f651b3f03cdb82fae937522768cf670f17ac33dbc231b0fd9430b24f`
- Simple APK SHA-256: `104ab451cd8edf54ae0d16e98682062fa7f64bcf81ec676d0d11b23a19dbd824`
- candidate verification: PASS
- side-by-side install: PASS
- Simple data isolation: PASS
- emulator smoke/recovery: PASS
- production signing: BLOCKED؛ کاندید release-mode با debug key امضا شده و تولیدی نیست.
- وضعیت: candidate-ready / production-release-blocked.
- این APK کاندید انتشار رسمی نیست. چون CI همین HEAD قرمز است، مجوز تحویل به‌عنوان نسخه نهایی یا انتشار ندارد.

### نتیجه دقیق
نسخه از نظر ساخت Android و آزمون شبیه‌ساز جلو رفته، اما HEAD فعلی هنوز Quality Gate را نگذرانده است. نتیجه سبز SHA قبلی `03f73f4aa474baecfaa87930dc095c7af2b21ac5` به HEAD جدید منتقل نمی‌شود.

## 5) کارهای باقی‌مانده — ترتیب اجرا

### P0 — رفع شکست فعلی Quality Gate
1. اصلاح finder آزمون خط 528 با scope دقیق فرم ویرایش.
2. حفظ assertهای تاریخ شمسی، ساعت ۲۴ساعته و بازشدن فرم با مقادیر ذخیره‌شده.
3. اجرای مجدد CI روی HEAD جدید؛ Analyze، dependency/security scan و کل Flutter Test باید سبز شوند.
4. اجرای UI Evidence و Android Build روی همان SHA جدید؛ نتایج SHAهای قبلی به آن منتقل نشوند.
5. بررسی artifact آمادگی انتشار و checksum جدید؛ اگر منبع تغییر کرد، APK قبلی دیگر کاندید همان HEAD نیست.

### P1 — آزمون روی گوشی فیزیکی
1. نصب هم‌زمان APK برنامه کامل و Simple؛ بررسی نام و شناسه نصب هر دو.
2. ساخت/ویرایش/حذف Event و Entry و اتصال صحیح Entry به Event.
3. بستن کامل فرایند و اجرای مجدد؛ بررسی ماندگاری داده.
4. بررسی تاریخ شمسی و ساعت ۲۴ساعته در ایجاد و ویرایش.
5. بررسی جست‌وجوی عنوان و متن پیگیری.
6. بررسی مرتب‌سازی تاریخچه، آیکون کنار جست‌وجو و ترتیب پیش‌فرض.
7. بررسی فاصله زمانی ردیف اصلی و فاصله مستقل هر Entry در جزئیات؛ بدون واژه «گذشته» و بدون شمار پیگیری.
8. بررسی متن خالی، بسته‌شدن فوری فرم و سوایپ چپ/راست.
9. آزمون Export و Import واقعی؛ فایل خراب/نامعتبر باید رد شود و داده موجود حفظ شود.
10. بررسی عرض باریک، صفحه‌های خالی، منوها و انتخابگرهای تاریخ/ساعت.

### P2 — پذیرش بصری و محصول
1. مقایسه صفحه خانه، تاریخچه، جزئیات، فرم Event، فرم Entry، حالت خالی، جست‌وجو و منوها با مرجع TimeJot.
2. بررسی حالت روشن/تاریک، فونت Vazirmatn، RTL، اندازه قلم و دسترس‌پذیری.
3. بررسی همه حالت‌های بارگذاری، خطا، تأیید حذف و بازیابی.
4. ثبت نتیجه و تأیید نهایی UX توسط مبین.

### P3 — امضای رسمی و انتشار
- Issue #185 باز است: مالک/مدیر مخزن باید keystore و اطلاعات امضا را فقط در GitHub Secrets یا سازوکار امن تأییدشده ثبت کند.
- هیچ رمز یا فایل کلید در گفتگو، Issue، commit یا log قرار نگیرد.
- ساخت production باید بدون secret معتبر fail-closed باشد و هرگز به debug key fallback نکند.
- پس از امضای تولیدی، fingerprint گواهی، SHA-256، نسخه، SHA منبع و rollback evidence بررسی شوند.

### P4 — حفاظت مخزن و ممیزی مسیر
- Issue #19 باز است: Required Status Checks در ruleset شاخه main باید توسط مالک/مدیر مخزن تنظیم و مجدداً خوانده/تأیید شود؛ ابزار متصل فعلی دسترسی نوشتن ruleset ندارد.
- ممیزی منشأ و محتوای شاخه‌های غیرCanonical (DEF-014) باز است؛ بدون بررسی ancestry و محتوا شاخه‌ها حذف نشوند.
- مسیر توسعه همچنان فقط canonical-development و PR #339 است.

### P5 — تأیید و ادغام
- پذیرش محصول، مجوز ادغام و مجوز انتشار سه تصمیم مستقل‌اند.
- فقط پس از Quality Gate سبز روی exact SHA، آزمون فیزیکی، پذیرش بصری، امضای تولیدی و بررسی governance، مبین می‌تواند مجوز صریح ادغام/انتشار بدهد.
- تا آن زمان PR #339 باید OPEN / DRAFT / UNMERGED و دارای `orchestrator:hold` بماند؛ هیچ merge، tag، GitHub Release یا انتشار عمومی انجام نشود.

## 6) موانع مالک/مدیر مخزن
| مرجع | وضعیت | اقدام لازم |
|---|---|---|
| Issue #19 | OPEN / ADMIN REQUIRED | فعال‌سازی و راستی‌آزمایی Required Checks در main ruleset |
| Issue #185 | OPEN / OWNER REQUIRED | فراهم‌کردن signing secrets امن و امضای production |
| آزمون گوشی واقعی | NOT RUN / NEEDS DEVICE | نصب و آزمون عملی نسخه کاندید |
| پذیرش نهایی UX | PENDING OWNER | تأیید مبین پس از دیدن نسخه روی دستگاه |

## 7) روش اجباری ادامه در هر گفتگوی جدید
1. ابتدا این سند را بخوان.
2. سپس Issue #562 و آخرین کامنت‌ها، PR #339 و وضعیت زنده شاخه را دوباره بخوان.
3. HEAD فعلی را با SHA داخل این سند مقایسه کن؛ اگر متفاوت است، این سند را صرفاً نقطه شروع بدان و شواهد را از نو بگیر.
4. وضعیت workflowها را فقط برای exact HEAD بررسی کن؛ CI قرمز را سبز گزارش نکن.
5. تصمیم‌های این سند و D-026 را حفظ کن؛ برای دامنه یا رفتار جدید حدس نزن.
6. فقط روی canonical-development کار کن و هر تغییر مهم، آزمون، مانع و SHA را در Issue #562 و این handoff ثبت کن.
7. گزارش کوتاه، فارسی و غیرتخصصی به مبین بده؛ نتیجه واقعی و کار بعدی را شفاف بگو.

## 8) آخرین اقدام بعدی
**رفع دقیق assertion تکراری تاریخ در آزمون و اجرای مجدد CI روی HEAD جدید.** تا سبز شدن CI، وضعیت Simple برابر PARTIAL / QUALITY GATE FAIL است؛ با وجود موفقیت ساخت APK و شبیه‌ساز، انتشار مسدود می‌ماند.


## 9) رفع ابهام شناسه پذیرش
در ممیزی `docs/ACCEPTANCE_MATRIX.md` مشخص شد شناسه `A-27` قبلاً برای همگام‌سازی تقویم اندروید (Deferred طبق D-024) استفاده شده و در الحاقیه Simple نیز دوباره برای اپ مستقل به‌کار رفته بود. برای جلوگیری از دو معنای متفاوت، معیارهای پذیرش اپ ساده با شناسه‌های `YS-01` تا `YS-09` ثبت شده‌اند؛ A-27 همان مورد تقویمِ Deferred باقی می‌ماند. مرجع جاری، ردیف‌های YS در Acceptance Matrix است.


## Live exact-SHA checkpoint — 2026-12-11 — YadNegar Simple — `a4c2ca79cba6872e9b673f68ded83ada5862f5c6`

This checkpoint supersedes older status rows above that describe the Simple CI as failing on `ebc57a9` or `d091e08`. Historical failures remain history only.

- **Quality / CI:** SUCCESS, PR run `48711292755`; push run `48711283927` also SUCCESS.
- **UI Evidence:** SUCCESS, PR run `48711292675`; artifact `16486775334`.
- **Android Build:** SUCCESS, PR run `48711292637`; all five jobs passed: APK build, emulator smoke/recovery, release readiness, release draft evidence, release approval evidence.
- **Emulator proof:** artifact `16486273488`; full-app startup and storage recovery passed with marker preserved; Simple app installed and launched side-by-side; data isolation passed. Simple CRUD smoke passed: Event create, two Entry creates, process force-stop/relaunch persistence, Event rename and delete.
- **Release readiness artifact:** `16486193607`; version `0.1.0+1`; full app ID `com.mobinpda.lab.yadnegar`; Simple ID `com.mobinpda.lab.yadnegar.simple`; both candidates verified; side-by-side install, Simple data isolation and smoke/recovery verified. Simple candidate SHA-256: `2654fb9bd93bd1f8a8b3b6bed402e68e0d7be40fddf8a96ad6242a4aee4714d2`; full app candidate SHA-256: `5461b7ebc9669eb765f79f256bafc739b370f0e9cd79ffd7439d683000b8a3af`.
- **Release approval artifact:** `16487395284`; `production_signing=blocked`, `approval_state=blocked-production-signing`; candidate remains debug-key signed. No tag, GitHub Release, publication or repository ref mutation was performed.
- **Still open:** physical-device acceptance; hands-on backup export/import and invalid-file preservation; owner UX/accessibility acceptance; production signing provisioned by owner/admin (Issue #185); Required Checks administration (Issue #19); DEF-014 noncanonical branch provenance audit.
- **Governance:** PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag or release is authorized.

Overall Simple status: **AUTOMATED QUALITY + UI + EMULATOR GATES PASS; PRODUCT ACCEPTANCE PARTIAL; PRODUCTION RELEASE BLOCKED.** CI emulator evidence does not equal physical-device acceptance.
