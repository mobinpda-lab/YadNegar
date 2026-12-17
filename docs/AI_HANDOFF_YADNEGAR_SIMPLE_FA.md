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


---

## ممیزی و تصمیم‌های پایدار — 2026-12-11 (آخرین الحاقیه)

### مرجع و ترتیب اعتبار
- این الحاقیه تازه‌ترین جمع‌بندی ادامه کار است؛ در تعارض با وضعیت‌ها و next actionهای قدیمی همین سند، این بخش و شواهد زنده GitHub ملاک‌اند.
- تصمیم‌های محصول: Issue #562 و `docs/DECISION_LOG.md` (D-026 تا D-028).
- طراحی کادرها: Issue #723؛ پذیرش تصویری/دسترس‌پذیری: Issue #721.
- تنها مسیر توسعه: `canonical-development` → PR #339 → `main`؛ شاخه/PR موازی ممنوع.

### تصمیم‌های قطعی و مرز محصول
1. YadNegar Simple اپی مستقل در همان مخزن، با مدل فقط Event + Entry، شناسه `com.mobinpda.lab.yadnegar.simple`، داده/تنظیمات/چرخه عمر مستقل و نصب هم‌زمان با نسخه کامل است.
2. نسخه ساده فقط فهرست و CRUD موضوع، چند پیگیری برای هر موضوع، تاریخچه، جست‌وجوی ساده، تاریخ شمسی و ساعت ۲۴ساعته را دارد. شرح خالی پیگیری به «پیگیری» تبدیل می‌شود؛ پس از ذخیره فرم بسته می‌شود؛ swipe روی ردیف موضوع، ثبت سریع پیگیری را باز می‌کند؛ برچسب منطقه زمانی نمایش داده نمی‌شود.
3. Projects/centers/categories/tags/people/reminders/notifications/medication/recurrence/checklists/attachments/calendar sync/dashboards/advanced reports خارج از محدوده Simple هستند. تصمیم ظاهری جدید مجوز افزودن این قابلیت‌ها نیست.
4. نسخه کامل همچنان از یک TimelineItem/JsonFileTimelineRepository و مسیر داده اصلی خودش استفاده می‌کند؛ داده دو اپ هرگز مخلوط نمی‌شود.
5. تاریخچه پیگیری‌ها پیش‌فرض جدیدترین به قدیمی‌ترین است و امکان معکوس‌کردن دارد؛ آیکون مرتب‌سازی کنار جست‌وجوی تاریخچه قرار می‌گیرد. فاصله زمانی هر پیگیری با منطق محاسباتی مشترک و بدون موتور موازی نمایش داده می‌شود.
6. **D-028 / کادرها با اصلاح D-054:** همه محتوای وابسته به هر آیتم داخل یک کادر گوشه‌گرد با خط خنثی ۱ پیکسلی و شعاع حدود ۱۶ پیکسل، سطح آرام و بدون سایه سنگین باشد. زمان سپری‌شده و فاصله بین دو پیگیری هم داخل کادر بماند؛ هیچ برچسب فاصله زمانی شناور بیرون کادر نباشد. فاصله بیرونی کادرهای مجاور کم، متعادل و هماهنگ باشد؛ هیچ مقدار دقیق پیکسلی اجباری نیست. padding داخلی برای خوانایی حفظ شود. در همه صفحات مرتبط Simple و Full، Light/Dark و RTL یکسان باشد. این تغییر فقط presentation است.
7. دامنه اجرا باید به محل‌هایی محدود باشد که آن نوع آیتم واقعاً وجود دارد؛ بخش‌های داشبورد/Today و قابلیت‌های نسخه کامل را به Simple اضافه نکنید. تعارض احتمالی میان عبارت «در همه‌جا» و مرزبندی D-026 با همین تفسیر حل می‌شود: یکسان‌سازی ظاهر در هر دو اپ، نه انتقال قابلیت‌ها.

### وضعیت زنده تأییدشده در GitHub — 2026-12-11
- PR #339: OPEN / DRAFT / UNMERGED، base `main`، head `canonical-development`، HEAD `b906faaa7cbeaf8124c7f31325a444657d05f386`، برچسب `orchestrator:hold`؛ mergeable گزارش شده اما ادغام مجاز نیست.
- main SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- منبع/تست تأییدشده Simple: `a4c2ca79cba6872e9b673f68ded83ada5862f5c6`؛ سه workflow روی همین SHA موفق‌اند: CI `48711292755`، UI Evidence `48711292675`، Android Build `48711292637` (پنج job موفق). این SHA از HEAD مستندات جداست؛ شواهد به commitهای بعدی منتقل نمی‌شوند.
- شبیه‌ساز: نصب کنار هم، جداسازی داده، CRUD، توقف اجباری/اجرای مجدد و بازیابی storage بررسی شده‌اند. این شواهد جای گوشی فیزیکی را نمی‌گیرند.
- APKهای candidate با debug key هستند؛ production signing مسدود است. هیچ tag/release/publication انجام نشده.
- Issueهای باز: #719 گوشی واقعی، #720 پشتیبان‌گیری/بازیابی عملی، #721 پذیرش UX/accessibility، #722 ممیزی منشأ شاخه‌ها، #723 استاندارد کادرها، #19 required checks، #185 production signing.
- ممیزی شاخه‌ها در #722: ۲۲۰ ref در سه صفحه؛ ۱۹۳ tip یکتا، ۲۷ ref تکراری از نظر tip؛ ۵۶ tip در تاریخچه canonical موجود و ۱۳۵ tip دارای commitهای خارج از ancestry canonical. این مقایسه ancestry/file-level است، نه بازبینی معنایی کامل همه ۱۳۵ شاخه. هیچ شاخه‌ای حذف/ادغام/بازنویسی نشود.

### کارهای باقی‌مانده به ترتیب اجرایی
1. **UI کارت‌ها (#723):** فهرست تمام محل‌های نمایش آیتم در هر دو اپ؛ ساخت/استفاده از یک کامپوننت مشترک؛ انتقال متن، زمان، منو و فاصله زمانی به داخل کادر؛ فاصله بیرونی ۱px؛ تست widget و تصاویر Light/Dark/RTL/صفحه باریک؛ بررسی روی exact SHA و پذیرش مالک.
2. **گوشی واقعی (#719):** نصب APK دقیق با ثبت SHA/checksum، نصب هم‌زمان، CRUD، ماندگاری پس از restart، استقلال داده، تاریخ/ساعت، جست‌وجو، مرتب‌سازی و رفتارهای ثبت پیگیری؛ ثبت تصویر بدون اطلاعات خصوصی.
3. **Backup/Restore (#720):** export واقعی JSON، بررسی جدایی داده Simple، import معتبر، رد فایل خراب/ناسازگار و اثبات حفظ داده قبلی؛ آزمون روی گوشی واقعی.
4. **پذیرش UX و دسترس‌پذیری (#721):** همه صفحه‌ها/حالت‌ها، عرض کم، صفحه‌کلید، متن بلند، Light/Dark، بزرگ‌نمایی متن، RTL، کنتراست و screen reader؛ پذیرش صریح مالک.
5. **ممیزی شاخه‌ها (#722):** تکمیل بازبینی محتوایی ۱۳۵ tip واگرا، تطبیق کار مفید با Issueها و تعیین duplicate/superseded/unique؛ هیچ حذف بدون تأیید مالک.
6. **حفاظت main (#19):** مالک/مدیر، check context دقیق `YadNegar CI / quality` را در ruleset اجباری کند و با PR کنترل‌شده تأیید کند. ابزار فعلی نوشتن ruleset ندارد.
7. **امضای production (#185):** مالک/مدیر signing key را فقط در GitHub Secrets یا secret manager امن تنظیم کند؛ fingerprint و checksum artifact بررسی شود. هیچ secret در گفتگو/Issue/commit/log قرار نگیرد.
8. پس از رفع هر defect، Quality + UI Evidence + Android Build روی همان exact source/test SHA اجرا شوند؛ سپس artifact و تصاویر بازبینی شوند. فقط پس از همه Gateها، پذیرش مالک و مجوز صریح جداگانه، تصمیم ادغام/انتشار گرفته شود.

### ممنوعیت‌ها و محافظ‌ها
- تا اطلاع صریح جدید مالک، PR #339 را merge نکنید؛ Draft/open/hold باقی بماند.
- main را مستقیم تغییر ندهید؛ branch یا PR موازی نسازید.
- release/tag/publication انجام ندهید.
- branchها را بدون بررسی و تأیید مالک حذف نکنید.
- هیچ تستی را برای سبزکردن مصنوعی حذف یا تضعیف نکنید.
- ویژگی خارج از محدوده Simple اضافه نکنید؛ داده دو اپ را مخلوط نکنید.

### فرمان ادامه در گفتگوی جدید
با عبارت «ادامه یادنگار ساده»، ابتدا این الحاقیه، D-026 تا D-028، Issueهای #562 و #719–#723، #19 و #185 و وضعیت زنده PR #339 را بخوان؛ سپس exact HEAD و workflowها را تازه‌سازی کن. از کار انجام‌شده تکراری نساز؛ اولین کار مستقلِ قابل انجام را در canonical-development پیش ببر و نتیجه/مدرک را در GitHub ثبت کن.


---

## Owner decision D-029 — Full app Home + detail alignment with Simple (2026-12-11)

The owner explicitly approved applying the Simple app's Home information hierarchy and task-detail/follow-up presentation to the full YadNegar app wherever compatible. This expands the visual/UX alignment scope to the full app; it does **not** remove full-app features or transfer them into Simple.

### Full app Home
- Home is a simple chronological task/subject list inspired by TimeJot hierarchy, not a statistical dashboard.
- Remove statistical cards and redundant extra information from Home.
- Compact, consistent, scannable rows/cards; no oversized cards or unnecessary whitespace.
- Each row shows, when available: task/subject title; latest activity/follow-up; elapsed time since it; next action; reminder; date status. Undated subjects remain visible.
- Tap row opens its own detail page.
- Preserve all existing create/edit/delete/add-follow-up features. Preserve swipe-to-add-follow-up where compatible; explicitly resolve gesture conflicts.
- D-028 outlined rounded cards apply.

### Full app task detail
- Show reminder date and time distinctly.
- Remove the visible “آخرین ثبت” field/section; do not delete underlying data merely to remove the UI field.
- Follow-up timeline newest-to-oldest.
- Each follow-up uses the same presentation hierarchy/format as Simple.
- Elapsed-time label appears immediately below its associated follow-up date/time/content and inside the same card.
- Never conflate reminderAt with occurredAt/latest activity.

### Guardrails
- Preserve all full-app capabilities (projects, categories, tags, people, reminders, medication, recurrence and other approved scope).
- Simple remains constrained by D-026; do not add full-app-only features to it.
- Preserve data, repositories, persistence, reminder scheduling semantics and navigation unless a separately approved defect requires change.
- TimeJot is hierarchy/interaction reference only; no branding/assets copying.
- D-029 implementation and acceptance tracked in Issue #724: https://github.com/mobinpda-lab/YadNegar/issues/724
- Issue #723 remains the shared D-028 card component/style implementation; #721 acceptance must cover affected Simple and full-app screens.

### Remaining execution
1. Inventory current full-app Home/detail/reminder/timeline fields and map them to D-029; identify duplicates and potential behavior conflicts before editing.
2. Capture baseline screenshots and produce field mapping for owner review.
3. Implement compact chronological Home, row content order and undated visibility.
4. Remove visible “آخرین ثبت”; show reminder date/time separately.
5. Reorder detail timeline newest-first and render each follow-up in Simple format with elapsed time immediately below, inside the card.
6. Preserve all full-app flows and test create/edit/delete, follow-up, reminders, search/filter and navigation.
7. Verify D-028 cards across all affected screens: 1 px outline, ~16 px radius, small balanced consistent adjacent gap (no exact pixel requirement per D-054), readable internal padding, no floating interval labels/nested cards.
8. Run widget/integration tests and screenshot evidence on exact SHA for light/dark, RTL, narrow screens, long text and text scaling; obtain owner acceptance.

### Durable continuation instruction
When the user says «ادامه یادنگار ساده» or asks to continue YadNegar, refresh GitHub and read D-026–D-029, Issues #562 and #719–#724, #19/#185, PR #339 and the latest exact-SHA workflow evidence. D-029 is now binding for the full app. Do not treat older "Simple-only UI" statements as a reason to leave full-app Home/detail unchanged.


---

## Owner decision D-030 — Full app Add-button semantics + Simple form parity (2026-12-11)

This clarification is binding and complements D-029. The completed Simple app is the reference for the full app's UX and behavior, not merely its visual styling.

### Correct placement and meaning of + / Add
- On the full app **Topics** tab, the + button means **create a new topic** and opens the new-topic form.
- Audit the current misplaced/miswired actions: actions that belong to the Topics list/home but currently appear under the detail-page Add action must be moved to their correct Topics-tab location.
- On a topic's detail page, Add is scoped to that topic's contents—especially **add a follow-up**. It must not create a new topic or host actions belonging to the Topics home.
- Map every existing button/action to its intended destination before changing code; preserve approved capabilities and avoid duplicate entry points with conflicting meanings.

### Follow-up behavior copied from Simple
- In every follow-up creation path (detail form, quick-add/swipe, and any alternate route), an empty or whitespace-only description automatically saves as exactly «پیگیری».
- Saving closes/dismisses the form immediately after successful save.
- The follow-up remains attached to the selected topic and uses the Simple date/time, history ordering and elapsed-time presentation rules.
- Add widget tests for blank, whitespace-only and non-empty descriptions across all creation paths; verify the saved repository value, correct parent topic and form dismissal.

### New-topic dialog parity
- The full app's **Add new topic** dialog/sheet must match the corresponding Simple dialog in field order, base fields, RTL layout, date/time controls, validation, save behavior and dismissal behavior.
- Full-app-only fields may be added only when genuinely required; place them without disrupting the Simple-based hierarchy or overloading the dialog.
- Produce a field-by-field comparison/mapping before implementation and screenshot evidence after implementation.

### Execution checklist — Issue #724
- [ ] Inventory Topics-tab + button, detail-page Add menu/actions and every create-topic/add-follow-up entry point.
- [ ] Document current vs intended action mapping; move misplaced topic-level actions to Topics tab.
- [ ] Make Topics-tab + create a topic; make detail Add create content for that topic only.
- [ ] Compare Simple and Full new-topic dialogs; align field order, controls and behavior.
- [ ] Enforce «پیگیری» fallback for null/empty/whitespace descriptions in all follow-up paths.
- [ ] Verify successful save closes the form and the Entry belongs to the correct topic.
- [ ] Add regression tests for all paths and both app variants; capture before/after screenshots.
- [ ] Preserve full-app features, data/repository model and reminderAt/occurredAt semantics.

Decision D-030 is recorded in `docs/DECISION_LOG.md`. PR #339 remains the only integration route; no parallel PR/branch, direct main write, merge or release.


---

## Owner decision D-031 — Inline reminder add/edit on full-app task detail (2026-12-11)

On the full YadNegar task detail page, reminder must be addable/editable directly in place:
- No reminder: show **«یادآور: افزودن یادآور»**.
- Tapping «افزودن یادآور» opens the existing approved Jalali date + 24-hour time picker; save attaches the reminder to the current task.
- After save show **«یادآور: [Jalali date] - [24-hour time]»**, e.g. «یادآور: ۲۵ خرداد ۱۴۰۵ - ۱۲:۲۱».
- Tapping the existing date/time opens edit/reschedule. Clearing it cancels the prior notification and restores «یادآور: افزودن یادآور».
- This must work inline without opening the full task-edit form.
- Reuse the single existing reminder repository/scheduler; no parallel engine/store. Keep reminderAt independent from occurredAt/latest follow-up. No timezone label. Preserve current picker, permission, scheduling, clear/cancel and notification lifecycle semantics.

Acceptance tests: absent→add affordance; tap→picker; save→correct task/date/time and schedule; tap existing→edit; clear→prior notification cancelled and affordance restored; persistence after restart; follow-up timeline unchanged. Full details tracked in Issue #724. D-031 is recorded in `docs/DECISION_LOG.md`.


---

## Owner decision D-035 — پشتیبانی از هر دو الگوی برنامه مصرف دارو (2026-12-11)

**وضعیت: تصمیم طراحی مصوب؛ پیاده‌سازی و آزمون هنوز تأیید نشده‌اند.**

### تصمیم قطعی
برای هر موضوع از نوع «یادآور دارو»، کاربر در فرم «ویرایش موضوع/کار» بتواند الگوی برنامه را انتخاب کند. یادنگار باید هر دو الگو را پشتیبانی کند:

1. **فاصله زمانی ثابت:** مانند هر ۸ ساعت یک‌بار.
2. **ساعت‌های مشخص روزانه:** مانند هر روز ساعت ۰۸:۰۰، ۱۴:۰۰ و ۲۲:۰۰؛ امکان ثبت چند ساعت در یک روز وجود داشته باشد.

این تصمیم یعنی هر دو روش در محصول وجود داشته باشند و برای هر دارو روش مناسب انتخاب شود؛ به معنی اجرای هم‌زمان دو برنامه برای یک دارو نیست. اجرای هم‌زمان هر دو روش برای یک دارو، بدون تصمیم جداگانه مالک، در محدوده نیست.

### جایگاه در UI
- تنظیم برنامه فقط در فرم ویرایش موضوع و پس از انتخاب نوع «یادآور دارو» نمایش داده شود؛ فرم افزودن ساده موضوع دست‌نخورده بماند (D-033).
- کنترل انتخاب الگو دو گزینه واضح داشته باشد: «فاصله زمانی ثابت» و «ساعت‌های مشخص روزانه».
- با انتخاب فاصله ثابت، فیلد فاصله/مدت و واحد مناسب نمایش داده شود.
- با انتخاب ساعت‌های روزانه، فهرست ساعت‌های روزانه قابل افزودن/حذف/ویرایش باشد؛ ساعت‌ها با قالب ۲۴ساعته فارسی و کنترل ساعت موجود ثبت شوند.
- فقط فیلدهای مربوط به الگوی انتخاب‌شده نمایش داده شوند. تغییر الگو نباید بی‌صدا داده‌های قبلی برنامه را پاک کند؛ تا حد امکان مقدار قبلی هر الگو حفظ شود و هنگام ذخیره، برنامه فعال به‌صورت روشن مشخص باشد.
- صفحه جزئیات دارو، خلاصه الگوی فعال و نوبت بعدی را واضح نمایش دهد.

### قواعد محاسبه و داده
- **فاصله زمانی ثابت:** پس از ثبت مصرف، موعد بعدی بر اساس زمان واقعی مصرف یعنی actualTakenAt + interval محاسبه شود؛ این همان مبنای مصوب D-019 است.
- **ساعت‌های مشخص روزانه:** نوبت بعدی، نزدیک‌ترین ساعت تعریف‌شده در آینده بر اساس زمان جاری/زمان واقعی مصرف باشد. ثبت دیرهنگام مصرف نباید برنامه ثابت روزانه را به فاصله شناور تبدیل کند.
- اگر برنامه از ساعت‌های روزانه عبور کرد، نوبت بعدی از روز بعد انتخاب شود؛ محاسبه باید در مرز نیمه‌شب و تغییر تاریخ شمسی/میلادی درست بماند.
- scheduledAt (زمان برنامه‌ریزی‌شده مصرف)، actualTakenAt (زمان واقعی ثبت مصرف) و reminderAt (زمان اعلان) سه مفهوم مستقل‌اند و نباید در UI یا محاسبات جای هم استفاده شوند.
- تاریخچه مصرف append-only بماند؛ ثبت مصرف و محاسبه موعد بعدی طبق D-019 در یک تراکنش اتمیک انجام شود.
- از TimelineItem، مخزن داده و TimelineReminderScheduler یگانه موجود استفاده شود. مدل/مخزن/زمان‌بند موازی نسازید؛ پیش از تغییر schema، مدل فعلی و امکان ذخیره دو الگو را بررسی کنید و فقط تغییر سازگار و ضروری انجام دهید.

### معیارهای پذیرش
- [ ] هر دو گزینه در فرم ویرایش نوع دارویی موجود باشند.
- [ ] انتخاب، ذخیره، بازکردن مجدد و بازیابی هر الگو درست کار کند.
- [ ] فاصله ثابت پس از ثبت مصرف با actualTakenAt + interval محاسبه شود.
- [ ] چند ساعت ثابت روزانه قابل تعریف، ویرایش و حذف باشند.
- [ ] پس از ثبت مصرف زودهنگام/دیرهنگام، نزدیک‌ترین ساعت روزانه آینده درست انتخاب شود.
- [ ] عبور از نیمه‌شب و روز بعد به‌درستی محاسبه شود.
- [ ] تغییر الگو باعث حذف خاموش تنظیمات قبلی یا سوابق مصرف نشود.
- [ ] scheduledAt، actualTakenAt و reminderAt مستقل بمانند.
- [ ] اعلان بعدی از scheduler موجود زمان‌بندی و در صورت پاک‌کردن/تغییر برنامه، اعلان قبلی طبق lifecycle موجود لغو/جایگزین شود.
- [ ] آزمون‌های واحد/ویجت/یکپارچه برای محاسبه نوبت بعدی، ثبت اتمیک، restart/restore و حفظ تاریخچه اضافه شوند.
- [ ] CI، UI Evidence و Android Build روی exact SHA اجرا شوند؛ آزمون گوشی واقعی و اعلان واقعی طبق A-16/Issue #224 جداگانه بررسی شود.

D-035 به D-033/D-034 و مرز معماری D-019/D-022/D-025 اضافه می‌شود.


---

## Owner decision D-036 — مقدار مصرف دارو با واحد آماده و سفارشی (2026-12-11)

**وضعیت: تصمیم طراحی مصوب؛ پیاده‌سازی و آزمون هنوز تأیید نشده‌اند.**

### طراحی فیلد مقدار مصرف
در فرم ویرایش موضوع پس از انتخاب نوع «یادآور دارو»، مقدار مصرف به دو ورودی روشن و مستقل تقسیم شود:
- **مقدار عددی:** ورودی عددی برای مقدار مصرف (مثلاً ۱، ۲ یا ۵).
- **واحد:** انتخاب از فهرست آماده یا ورود دستی واحد دلخواه.

### واحدهای آماده
- عدد
- قرص
- میلی‌لیتر
- قاشق غذاخوری
- قاشق چای‌خوری

### رفتار انتخاب و ورود دستی
- واحد به‌صورت فهرست انتخابی ساده و قابل فهم نمایش داده شود.
- گزینه «واحد دیگر / ورود دستی» وجود داشته باشد؛ با انتخاب آن، ورودی متنی برای تایپ واحد دلخواه نمایش داده شود.
- کاربر بتواند واحدهای خاص خارج از فهرست را به فارسی یا لاتین وارد کند.
- پس از ذخیره و بازکردن مجدد فرم، مقدار عددی و واحد سفارشی دقیقاً حفظ شوند.
- واحد سفارشی در جزئیات دارو و سوابق مصرف نیز نمایش داده شود.
- واحدهای آماده و سفارشی نباید به یک متن آزاد مبهم تبدیل شوند؛ مقدار عددی و واحد جدا ذخیره و اعتبارسنجی شوند.
- اگر مقدار عددی خالی/نامعتبر است، خطای روشن نشان داده شود و داده ناقص به‌عنوان مقدار معتبر ذخیره نشود. واحد سفارشی نباید به‌دلیل نبودن در فهرست رد یا بی‌صدا به واحد دیگری تبدیل شود.

### محدوده و معماری
- این فیلدها فقط در فرم ویرایش موضوع دارویی نمایش داده شوند؛ فرم افزودن ساده موضوع بدون تغییر باقی بماند.
- مدل فعلی دارو و TimelineItem/repository موجود ابتدا بررسی شود؛ فقط حداقل تغییر سازگار و ضروری انجام شود. مدل/مخزن/ذخیره‌ساز موازی ممنوع.
- مقدار و واحد باید همراه تنظیمات دارو پایدار ذخیره شوند و در restart/backup/restore از بین نروند.

### معیارهای پذیرش
- [ ] فهرست شامل عدد، قرص، میلی‌لیتر، قاشق غذاخوری و قاشق چای‌خوری باشد.
- [ ] گزینه ورود دستی واحد دلخواه وجود داشته باشد.
- [ ] مقدار عددی از واحد جدا باشد.
- [ ] واحد سفارشی فارسی و لاتین ذخیره و بدون تغییر بازیابی شود.
- [ ] واحد سفارشی در صفحه جزئیات و سوابق مصرف درست نمایش داده شود.
- [ ] مقدار عددی نامعتبر یا خالی به‌درستی اعتبارسنجی شود.
- [ ] ویرایش و تغییر واحد باعث حذف خاموش اطلاعات قبلی نشود.
- [ ] restart/backup/restore داده مقدار و واحد را حفظ کند.
- [ ] فرم افزودن ساده موضوع بدون تغییر باقی بماند.

D-036 مکمل تصمیم‌های D-033 تا D-035 است.


---

## Durable handoff — Full YadNegar continuation, 2026-12-12 (D-041)

**Read first on every new chat/agent:** `docs/DECISION_LOG.md` (D-001 onward, especially D-026–D-041), `docs/ACCEPTANCE_MATRIX.md`, `docs/YADNEGAR_COMPLETION_CHECKPOINT.md`, Issues #724 and #1401, Issues #19/#185, DEF-014, and the live PR #339 / `canonical-development` HEAD. This handoff supplements, and must not overwrite, earlier decisions D-035/D-036 or D-038–D-040.

### Owner decisions carried forward
- Full Home subject cards need visible per-card **Edit** and **Delete** actions, matching Simple's discoverability. Preserve normal card tap → subject detail and swipe → quick follow-up/medication action. Reuse existing edit and deletion routes; do not create duplicate flows.
- Subject deletion must reuse D-040: explicit confirmation, accurate dependent follow-up/medication-history counts, reminder cancellation, atomic cascade deletion, no orphan records, and safe failure behavior.
- New-topic and edit forms must expose the subject type through an obvious **list-style/ListBox chooser**. Keep all seven existing types and default to «پیگیری». This clarifies the control presentation in D-039; it does not change the type taxonomy.
- For medication subjects, subject title and medication name must stay automatically synchronized while remaining editable. Persist/reopen/edit must not leave contradictory values or overwrite a deliberate edit unexpectedly.
- Full operation/detail UI and date/time/elapsed spacing must follow Simple's interaction and visual hierarchy while retaining every Full-only capability. Apply D-038: Home card stays a compact Simple-style summary; complete metadata stays on the subject detail; Timeline rows follow Simple history ordering/content.
- Add focused regression tests for menu actions, edit navigation, delete cancel/confirm and safe cascade, tap/swipe preservation, create/edit type chooser, medication title/name synchronization, persistence/reopen, and unchanged Simple behavior.

### Current verified GitHub checkpoint before this documentation-only handoff
- Repository: `mobinpda-lab/YadNegar`
- Canonical branch: `canonical-development`
- PR: #339, OPEN / DRAFT / UNMERGED / `orchestrator:hold`
- Source/test SHA before this handoff: `144ece24a2cd601f1460dd7a2c016c3f9d78141f`
- On that SHA, CI run `48972878264`, UI Evidence run `48972878274`, and Android Build run `48972878263` succeeded. Android jobs included APK build, emulator smoke/recovery, release readiness, release draft and approval-evidence generation.
- The release manifest explicitly says `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, and `release_status=candidate-ready-production-release-blocked`. Candidate is not production-signed.
- These green results apply only to SHA `144ece24...`. The documentation commit that adds this handoff changes HEAD; rerun Quality/CI, UI Evidence and Android Build on the new exact HEAD before claiming it validated. Never transfer green results across SHAs.

### Next execution
1. Refresh live PR #339 and branch HEAD; verify the handoff commit is on the canonical branch and PR remains open/Draft/unmerged/hold.
2. Inspect existing Simple card menu implementation and Full edit/delete routes; map callbacks before coding.
3. Implement D-041 as one cohesive change on `canonical-development`; preserve Simple source and all Full data/feature behavior.
4. Add the listed regression tests, then run exact-head Quality/CI, UI Evidence and Android Build.
5. Keep physical-device notification/restart/backup-restore acceptance, human full-screen visual acceptance, production signing (Issue #185), Required Checks administration (Issue #19), DEF-014 provenance audit and explicit Owner acceptance as separate outstanding gates.
6. No direct main write, parallel PR, merge, tag, public release or production signing without the required explicit Owner authorization and completed gates.

**Do not report D-041 implementation as complete:** this handoff records approved requirements; it does not claim source changes or tests for D-041 have been implemented.
