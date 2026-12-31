# YadNegar / یادنگار

یادنگار یک اپلیکیشن فارسی، راست‌به‌چپ و مبتنی بر Timeline برای مدیریت موضوعات، رویدادها، پیگیری‌ها، یادآورها و سوابق است. محصول فعال فقط **Full** است.

## وضعیت واقعی محصول — ۳۰ دسامبر ۲۰۲۶

- شاخه مرجع: `main`
- ادغام SQLite-only: PR #2833
- SHA ادغام کد: `83d9059afca7f29324167e147e1584061b278835`
- SHA نامزد آزموده‌شده: `47fa0ea60979d978e2c9643937e3d768da266db9`
- PR #2833 با موفقیت Merge شده است.
- CI، UI Evidence و Android Build روی همان SHA نامزد موفق شده‌اند.
- نامزد Android نصب، اجرا و بازیابی شده؛ SQLite schema v7 و بررسی integrity / foreign keys موفق بوده‌اند.
- نامزد انتشار با Debug key ساخته شده است؛ **نسخه Production-signed یا انتشار عمومی نیست**.

جزئیات شواهد و موانع در `docs/checkpoints/CHECKPOINT_276_2026-12-30.md` ثبت شده است.

## معماری و داده

- Flutter / Dart، فارسی RTL-first، فونت Vazirmatn و تم روشن/تاریک.
- یک Timeline و یک هویت ریشه برای هر موضوع؛ پیگیری‌ها و رخدادهای مصرف دارو شناسه و تاریخچه مستقل دارند.
- **SQLite تنها منبع حقیقت داده‌های پایدار محصول و تنها قالب پشتیبان‌گیری/بازیابی است.**
- پشتیبان عادی، فایل native با پسوند `.sqlite3` است.
- پشتیبان رمزگذاری‌شده، محتوای SQLite را در ظرف باینری احرازاصالت‌شده نگه می‌دارد.
- هیچ JSON storage، import، export، migration یا backup/restore در قرارداد جاری محصول وجود ندارد.
- تنظیمات محلیِ خارج از Timeline، مانند برخی ترجیحات رابط، الزاماً بخشی از پشتیبان دیتابیس نیستند.

## استانداردهای مرکزی

- Central Product Design System: مالک یگانه رنگ، تایپوگرافی، فاصله‌ها، تم و اجزای مشترک.
- Four-Pattern Detail View: صفحه تک‌ستونه، فهرست خطی اقدامی، presetهای زمینه‌ای و الگوی Floating مشترک.
- Universal Event Timing: تفکیک Planned، Actual، Recorded/Created، Next Action و Reminder.
- تاریخ جلالی پیش‌فرض؛ میلادی تنها گزینه جایگزین؛ دقت date-only و منطقه زمانی IANA حفظ می‌شوند.
- Grouped Action List with In-Place Value Replacement (State-Morphing Rows): استاندارد اجباری فرم‌های مشمول؛ مهاجرت سراسری هنوز کامل نشده است.

## قابلیت‌های تأییدشده و شکاف‌های باز

هسته SQLite-only، پشتیبان native، رمزگذاری باینری، اعتبارسنجی بازیابی، Add Entry SQLite widget flow و Android emulator recovery در SHA نامزد بالا آزموده شده‌اند.

موارد باز و مصوب:
- #2802 — تکمیل مهاجرت State-Morphing Rows در تمام فرم‌های مشمول.
- #2775 — هویت و چرخه مستقل Occurrence برای تکرار موضوع.
- #2727 — تکرار سفارشی در مدل، SQLite، زمان‌بند و رابط.
- #2706 — چک‌لیست پایدار عمومی موضوع.
- #2701 — الگوی چک‌لیست و snapshot مستقل هر نوبت تکرار.
- #454 — تکمیل parity تمام انواع Add Event / Add Entry.
- #560 — پذیرش روی دستگاه فیزیکی Android.
- #1448 — معیارهای خروج از بتای شخصی.
- #185 — امضای Production با کلید تحت کنترل مالک.
- #19 — اعمال Required Checks در ruleset شاخه main.

## انتشار

نامزد `0.1.0+1` آماده بررسی فنی است، اما انتشار عمومی همچنان مسدود است تا امضای معتبر Production و پذیرش دستگاه فیزیکی تکمیل شوند. هیچ کلید یا امضای ساختگی، bypass یا ادعای انتشار انجام نمی‌شود.

## مستندات مرجع

- `docs/architecture/CENTRAL_PRODUCT_DESIGN_SYSTEM.md`
- `docs/architecture/YADNEGAR_UNIVERSAL_EVENT_TIMING_SYSTEM.md`
- `docs/architecture/YADNEGAR_STABLE_SUBJECT_RECURRENCE_EXECUTION.md`
- `docs/product/YADNEGAR_FOUR_PATTERN_DETAIL_VIEW_STANDARD_FA.md`
- `docs/YADNEGAR_PROJECT_OPERATING_PACKAGE.md`
- `docs/AI_CONTINUATION_STATE.md`
- `docs/checkpoints/CHECKPOINT_276_2026-12-30.md`

## قانون ادامه

`Audit → Root Cause → Code/Test Fix → Exact-SHA CI/UI/Android → Artifact Inspection → Merge → Post-Main Proof → Checkpoint`

گزارش یا مستندات جایگزین تغییر واقعی کد و آزمون نیستند. تست معتبر حذف یا تضعیف نمی‌شود و اجرای در جریان متوقف نمی‌شود.

- `docs/product/YADNEGAR_SIGNATURE_UI_STANDARD_FA.md` — owner-approved YadNegar Signature UI; visual unification without product logic regression.
