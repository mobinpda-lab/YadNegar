# برنامه اجرایی رفع موانع و تحویل یادنگار
**تاریخ مبنا:** 2026-12-08  
**مخزن:** `mobinpda-lab/YadNegar`  
**شاخه توسعه:** `canonical-development`  
**SHA مبنا:** `2a9538a782ca9f56fd144235591f036fa34ca3d1`  
**شاخه مقصد:** `main` — `bc97f20525d56dfadd5bb17914b728c11d3fdc30`  
**مسیر ادغام یگانه:** PR #339 — OPEN / DRAFT / UNMERGED

این سند برنامه اجرایی و معیار عبور است، نه ادعای تکمیل. هر PASS باید به SHA و run یا مدرک دستگاه مشخص متصل شود.

## وضعیت شواهد مبنا
- Quality / YadNegar CI: run `47886767091` — SUCCESS روی SHA مبنا.
- Android Build: run `47886767025` — SUCCESS روی SHA مبنا.
- UI Evidence: run `47886767105` — FAILURE روی SHA مبنا. Job `146867422101`: چهار سناریو موفق و سه سناریو ناموفق.
- علت سه شکست UI Evidence: assertionهای FocusScope در capture مربوط به Home، Subject Detail و Timeline؛ کنترل/Modal scope در وضعیت primary focus باقی مانده است. این شکست به‌تنهایی نقص UI محصول را ثابت نمی‌کند؛ harness باید focus را به‌صورت معتبر و بدون حذف رفتار دسترس‌پذیری مدیریت کند.
- Issue #398 بسته است؛ defect آیکون مربعیِ ثبت‌شده در آن، blocker باز محسوب نمی‌شود. هر تکرار جدید باید با artifact تازه اثبات شود.
- Issue #224 باز است؛ مدل رخداد مصرف دارو در Timeline و Schema v11 وجود دارد، اما پذیرش انتها‌به‌انتها و گوشی واقعی هنوز اثبات نشده است.
- Issue #19 باز است؛ required checks در ruleset نیازمند اختیار مدیریتی GitHub است.
- Issue #185 باز است؛ امضای Production نیازمند credential معتبر از مسیر امن GitHub Secrets/secret manager است.
- PR #339 باز، Draft و ادغام‌نشده است. هیچ Merge یا Release انجام نشده است.

## ترتیب اجرا و معیار خروج

### مرحله 0 — تثبیت خط مبنای CI و رفع شکست واقعی UI Evidence
**اولویت: P0 | مسئول اجرا: شاخه canonical-development**
1. کد `tool/ui_evidence/yadnegar_ui_evidence.dart` در نقاط شکست خطوط 180، 257 و 310 بررسی شود.
2. ریشه FocusScope مشخص شود؛ capture باید بدون فوکوس ناخواسته روی ورودی/Modal انجام شود، اما focus indicator و semantics محصول حذف یا تضعیف نشوند.
3. برای Home، Subject Detail و Timeline تست رگرسیون اضافه/اصلاح شود؛ تست باید ثابت کند focus مورد انتظار به حالت capture رسیده است.
4. UI Evidence، Quality و Android Build روی یک SHA دقیق اجرا شوند.
5. همه تصاویر artifact واقعاً باز و بررسی شوند.

**خروج:** هر سه workflow روی همان SHA موفق؛ artifact UI بررسی شده؛ هیچ تستی حذف یا شُل نشده است.

### مرحله 1 — بستن ریسک داده: مهاجرت، Backup و Restore
**اولویت: P0 | بدون تغییر مخزن موازی**
1. مسیرهای Schema v1 تا v11 در `JsonFileTimelineRepository` ممیزی شوند.
2. سناریوهای مهاجرت با شمارش رکورد، شناسه، parentId، project/category/tag، reminder و medication history آزموده شوند.
3. اجرای دوباره مهاجرت، داده ناقص/خراب، شناسه تکراری و ارجاع یتیم آزموده شوند.
4. Backup ساده و رمزگذاری‌شده با Restore کامل بررسی شود.
5. رمز اشتباه، envelope/nonce/MAC نامعتبر، ciphertext دستکاری‌شده و فایل ناقص باید بدون تغییر مقصد رد شوند.
6. Restore تکراری نباید رکورد تکراری ایجاد کند؛ فایل backup قدیمیِ پشتیبانی‌شده باید به Schema جاری مهاجرت کند.
7. تست restart/reopen repository و حفظ یادآورها و تاریخچه اضافه/اجرا شود.

**خروج:** مجموعه تست‌های migration/repository/backup سبز روی SHA مشخص؛ داده مقصد در تمام ورودی‌های نامعتبر بدون تغییر بماند؛ شمارش و روابط قبل/بعد یکسان و مستند باشند.

### مرحله 2 — پذیرش انتها‌به‌انتهای یادآور مصرف دارو
**اولویت: P1 | Issue #224**
1. همان `TimelineItem`، `JsonFileTimelineRepository` و `TimelineReminderScheduler` حفظ شوند؛ هیچ Store یا Scheduler جدید ساخته نشود.
2. مسیر «ایجاد یادآور مصرف» → اعلان → «مصرف کردم» → ثبت رخداد مستقل → زمان‌بندی مجدد آزموده شود.
3. قانون قطعی: `nextDueAt = actualTakenAt + intervalDuration`.
4. `scheduledAt` و `actualTakenAt` جداگانه بمانند؛ هر رخداد شناسه مستقل داشته باشد و ارسال تکراری idempotent باشد.
5. ویرایش، لغو، تأخیر/Overdue، رد مجوز اعلان، تغییر timezone/ساعت، reboot و restart پوشش داده شوند.
6. Overdue نباید دوز جبرانی بسازد؛ مقدار یا فاصله مصرف نباید توسط برنامه تغییر کند.
7. Backup/Restore باید رخدادها و reminder فعال را حفظ کند.

**خروج خودکار:** Unit، Repository، Scheduler، Integration و UI tests سبز.  
**خروج دستگاه واقعی:** اعلان واقعی، action مصرف، restart/reboot، و restore روی Android فیزیکی ثبت و بازبینی شود. تا آن زمان Issue #224 و A-16 بسته نشوند.

### مرحله 3 — پذیرش کامل رابط کاربری (A-26)
**اولویت: P1**
بازبینی بر اساس قرارداد `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md` و حفظ تصمیم‌های D-020 تا D-024.
گروه‌های اجباری:
1. Home/Events: جست‌وجو، sort، overflow، ردیف‌ها، افزودن و navigation.
2. Timeline: گروه‌بندی تاریخ، فیلتر، metadata و حالت‌های empty/loading/error.
3. Subject detail و edit: تاریخچه، آخرین پیگیری، تفکیک Next Action از Reminder و عملیات.
4. Follow-up create/edit: تاریخ/ساعت شمسی، status، reminder و حالت‌های دارویی.
5. Search، sort، filter، archive و مدیریت project/category/tag؛ شامل حفاظت از موارد در حال استفاده.
6. Reminder و medication history؛ حالت‌های pending/saved/error.
7. More/settings/help، Backup/Restore، export/PDF/share/print و confirmation/progress/result.
8. تمام dialog/sheet/menu/snackbar، keyboard/scroll، RTL، اندازه باریک، accessibility و Light/Dark در صورت پشتیبانی.

هر خانواده باید artifact متناظر داشته باشد؛ تصاویر باید باز شوند و در viewport مشابه با مرجع مقایسه شوند. تولید screenshot به‌تنهایی پذیرش نیست.

**خروج:** تمام خانواده‌ها و حالت‌های لازم در Acceptance Matrix به PASS تبدیل شوند و هر defect تازه با artifact و مسیر بازتولید ثبت شود.

### مرحله 4 — آزمون گوشی واقعی (A-16)
**اولویت: P1 | وابسته به دسترسی فیزیکی**
سناریوهای اجباری:
- نصب تازه و ارتقا؛ grant/deny مجوز اعلان.
- تحویل اعلان در حالت foreground/background و پس از force-stop/reboot طبق محدودیت‌های Android.
- مصرف دارو و جلوگیری از duplicate event.
- ویرایش/لغو reminder و تغییر ساعت/timezone.
- restart/reboot و بازیابی backup روی دستگاه.
- ثبت مدل دستگاه، نسخه Android، SHA APK، نتیجه هر سناریو و artifact/log.

**خروج:** شواهد دستگاه واقعی بازبینی‌شده؛ emulator به‌جای این مرحله پذیرفته نیست.

### مرحله 5 — موانع نیازمند اختیار مالک/مدیر
**قابل اجرا به‌صورت موازی، اما خارج از اختیار کدنویسی عادی**
- **Issue #19:** مدیر مخزن required status check واقعی را در ruleset شاخه main فعال کند؛ ابتدا check context جاری را بخواند و سپس فقط gateهای لازم را enforce کند. تا آن زمان enforcement پلتفرمی ادعا نشود.
- **Issue #185:** مالک/مدیر credential امضای Production را فقط از GitHub Secrets یا secret manager امن فراهم کند. keystore/password هرگز در چت، Issue، commit یا log قرار نگیرد. اگر credential فراهم نشد، انتشار متوقف بماند.
- هیچ fallback به debug signing برای Production مجاز نیست.

### مرحله 6 — ممیزی شاخه‌ها و آماده‌سازی ادغام
**اولویت: P2**
1. ancestry و commitهای یکتای شاخه‌های غیرcanonical با main و canonical-development تطبیق داده شوند.
2. هیچ شاخه‌ای صرفاً به‌خاطر قدیمی بودن حذف نشود؛ حفظ commitهای یکتا و امکان بازیابی باید اثبات شود.
3. PR #339 از نظر diff، base SHA، head SHA، mergeability، review و تمام gateهای exact-head دوباره بررسی شود.
4. تغییرات تقویم Android طبق D-024 خارج از فاز باقی بماند.

**خروج:** ممیزی branch ثبت‌شده؛ PR واحد آماده Merge؛ تمام gateهای محصول و CI روی SHA دقیق موفق.

### مرحله 7 — Merge، Production Release و تحویل
1. main و PR #339 درست پیش از Merge دوباره خوانده شوند.
2. فقط در صورت عبور تمام شروط، PR #339 ادغام شود.
3. Quality و Android Build پس از Merge روی SHA جدید main اجرا شوند.
4. نسخه Release با production signing ساخته و امضا/گواهی آن verify شود.
5. checksum، version، source SHA، release notes و rollback metadata ثبت شوند.
6. نصب و smoke test نسخه امضاشده انجام شود.
7. GitHub Release فقط پس از عبور تمام gates ایجاد شود.

**خروج نهایی:** APK/AAB معتبر Production-signed، checksum و SHA قابل تطبیق، Release واقعی، شواهد نصب و آزمون، و Checkpoint نهایی.

## قواعد توقف امن
- شکست migration/restore یا احتمال حذف داده: توقف همان مسیر؛ هیچ جایگزینی روی داده کاربر انجام نشود.
- نبود credential امضا یا دستگاه واقعی: فقط همان gate BLOCKED بماند؛ از جعل مدرک یا debug signing استفاده نشود.
- تست ناموفق/لغوشده: تا تعیین تکلیف، gate مربوطه PASS نیست.
- هیچ تغییر مستقیم روی main، PR موازی، Scheduler/Repository موازی یا توسعه Android Calendar در این فاز انجام نشود.

## آخرین وضعیت اجرا — 2026-12-08

- اصلاح FocusScope در UI Evidence قبلاً انجام شده و شواهد تصویری روی SHAهای بعدی موفق بوده است؛ این مورد دیگر اقدام بعدی نیست.
- نقص جدید مسیر بازگشت برنامه از تنظیمات Android به‌عنوان Issue #451 ثبت و در کد رفع شده است.
- SHA کد/آزمون تأییدشده: 54bcc6b29fac09614a3e0ec472c6fba6b6dbe06b.
- Quality run 48008160090: SUCCESS؛ 274 تست موفق و Analyze بدون خطا.
- UI Evidence run 48008160004: SUCCESS.
- Android Build run 48008159969: SUCCESS؛ هر پنج job از جمله emulator startup/storage recovery موفق.
- این شواهد به همان SHA کد/آزمون تعلق دارند. ثبت مستندات بعدی SHA جدید می‌سازد و گیت‌های HEAD جدید باید جداگانه بررسی شوند.
- PR #339 همچنان OPEN / DRAFT / UNMERGED است؛ main دست‌نخورده است. Issue #451 و #224 تا پذیرش گوشی واقعی باز می‌مانند. #19 و #185 نیازمند اقدام مدیر/مالک هستند.

## اقدام اجرایی بعدی
**اولویت بعدی:** آزمون گوشی Android واقعی برای مسیر تغییر مجوز اعلان در Settings، بازگشت به برنامه و reconcile، تحویل اعلان، مصرف، restart/reboot و Backup/Restore؛ سپس ثبت مدل گوشی، نسخه Android، SHA APK و نتیجه هر سناریو در Acceptance Matrix. هم‌زمان بازبینی کامل خانواده‌های UI مطابق ماتریس پذیرش ادامه یابد. تا تکمیل پذیرش دستگاه واقعی و رفع موانع #19 و #185، Merge/Tag/Release ممنوع است.
