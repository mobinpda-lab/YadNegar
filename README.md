# YadNegar / یادنگار

یادنگار یک اپلیکیشن فارسی و RTL برای ثبت سریع و مرور زمانی یادداشت‌ها، رویدادها، تماس‌ها، ایده‌ها و فعالیت‌های روزانه است.

## تصمیم‌های الزام‌آور سراسری محصول — D-037 و اصلاح D-038

اصلاح مالک در D-038: کارت Home نسخه کامل از نظر محتوا/ترتیب مانند کارت Home نسخه ساده باشد؛ metadata کامل (پروژه، دسته، برچسب، یادآور، اقدام بعدی و دارو) فقط در صفحه اختصاصی موضوع نمایش داده شود. ردیف‌های Timeline نسخه کامل نیز همان ترتیب ردیف History نسخه ساده را دنبال کنند: متن پیگیری، عنوان موضوع والد، مدت سپری‌شده، تاریخ و کپسول ساعت. هیچ قابلیت یا داده‌ای حذف نمی‌شود. D-038 عبارت قبلی D-037 درباره نمایش همه metadata در کارت فهرست را اصلاح می‌کند. جزئیات در Decision Log و Issue #961.
## تصمیم الزام‌آور سراسری محصول — D-037 (Issue #961)

- در هر دو نسخه ساده و کامل، «کار» و «موضوع» یک مفهوم و یک موجودیت اصلی هستند؛ دو نوع جداگانه نیستند. نام‌های فنی Subject/Event/Task/TimelineItem همگی به همین مفهوم نگاشت می‌شوند.
- قاب تأییدشده یادنگار ساده در محل‌های متناظر نسخه کامل نیز با خط خنثی ۱px، شعاع حدود ۱۶px، سطح آرام، بدون سایه سنگین/قاب تو در تو و فاصله بیرونی ۱px اعمال می‌شود. طبق اصلاح مالک D-038، کارت Home نسخه کامل فقط عنوان، آخرین پیگیری، تاریخ، کپسول ساعت و مدت سپری‌شده را مانند کارت Home ساده نمایش می‌دهد؛ جزئیات پروژه/دسته/برچسب/یادآور/اقدام بعدی/دارو فقط در صفحه اختصاصی موضوع قرار دارند. ردیف‌های Timeline نسخه کامل نیز از ترتیب ردیف History ساده پیروی می‌کنند: متن پیگیری، عنوان موضوع والد، مدت سپری‌شده، تاریخ و کپسول ساعت. هیچ داده یا قابلیتی حذف نمی‌شود.
- این تصمیم برای همه توسعه‌ها الزام‌آور است و فقط با دستور صریح بعدی مالک تغییر می‌کند. پیش از هر نشست توسعه، D-037، [Issue #961](https://github.com/mobinpda-lab/YadNegar/issues/961)، [Issue #723](https://github.com/mobinpda-lab/YadNegar/issues/723) و [Issue #724](https://github.com/mobinpda-lab/YadNegar/issues/724) را بخوانید.

## وضعیت فعلی
مرجع واقعیت، GitHub زنده است؛ SHA و وضعیت Workflowها قبل از هر Merge باید Fresh Audit شوند.

محصول روی `main` اکنون یک Flow واقعی و مشترک دارد:

`Quick Capture → JSON Persistence → Timeline → Search/Filter → View/Edit → Delete → Undo`

قابلیت‌های موجود:
- Note / Event / Call / Idea / Activity روی یک `TimelineItem`
- فارسی و RTL-first
- Quick Capture واقعی
- JSON persistence واقعی، schema-versioned و crash-recoverable
- Timeline با زمان ثبت/رخداد
- Search + Type + Date Range
- ثبت و ویرایش `occurredAt` برای Event/Activity
- اصلاح Type در Edit flow موجود
- حذف با تأیید فارسی
- بازگردانی بعد از حذف با محافظت در برابر overwrite آیتم جدیدتر
- Fast CI: `flutter analyze + flutter test`
- Android debug APK build + verify + artifact upload

Foundation موازی برای Timeline Model / Repository / Storage / App Shell وجود ندارد و نباید بدون نیاز معماری ساخته شود.

## معماری
- Flutter / Dart
- Clean Architecture + Feature-Based Architecture به‌صورت incremental
- Persian RTL-first UI
- Timeline-oriented experience
- یک Repository/Storage مشترک برای Timeline

## GitHub Automation
قاعده Merge محصول:

`exact current head → Fast CI Green → Android Green → live mergeability → expected_head_sha lock → post-main proof`

Ruleset فعلی Pull Request را الزام می‌کند، اما required status check هنوز Platform-level فعال نشده است؛ Issue #19 این Gap را دنبال می‌کند.

## Canonical governance — مرجع واحد و لازم‌الاجرا
- `docs/CANONICAL_GOVERNANCE.md` — تنها مرجع معماری و قواعد توسعه
- `docs/DECISION_LOG.md` — تنها دفتر تصمیمات
- `docs/DEFECT_REGISTER.md` — تنها فهرست عیب‌ها و موانع
- `docs/ACCEPTANCE_MATRIX.md` — تنها ماتریس پذیرش
- `docs/RELEASE_PIPELINE.md` — تنها خط لوله انتشار
- `docs/CURRENT_STATE.md` — نقطه ادامه زنده با SHA و شواهد دقیق
- مسیر رسمی توسعه: `canonical-development` → [PR #339](https://github.com/mobinpda-lab/YadNegar/pull/339) → `main`

اسناد قدیمی‌تر زیر فقط برای تاریخچه/جزئیات تکمیلی هستند و در تعارض با مرجع Canonical اعتبار ندارند:
- `docs/YADNEGAR_PROJECT_OPERATING_PACKAGE.md`
- `docs/YADNEGAR_OPERATION_PLAN.md`
- `docs/AI_CONTINUATION_STATE.md`
- `docs/AI_HANDOFF_CURRENT_FA.md`
- `docs/YADNEGAR_COMPREHENSIVE_PROJECT_DOCUMENT_FA.md`
- `PROJECT_DOCUMENTATION_FA.md`

## مدل توسعه
`Audit → Reuse → Decompose → Parallelize → Execute → Validate → Document → Integrate → Report`

هدف تولید نرم‌افزار Verify‌شده در چند ساعت به‌جای چند روز است؛ با کار موازی هماهنگ، Automation، PRهای کوچک، تست واقعی و مستندسازی هم‌زمان—not با حذف کنترل کیفیت.

## موج بعدی محصول
طبق سند جامع، پس از Search/Reliability وارد Wave 6 می‌شویم:
- Reminder
- Backup
- Export

قبل از شروع هرکدام، Fresh Gap Audit انجام می‌شود و کوچک‌ترین Vertical Slice واقعی انتخاب می‌شود؛ Foundation حدسی ساخته نمی‌شود.

## ادامه پروژه
Trigger استاندارد:

`ادامه یادنگار`
