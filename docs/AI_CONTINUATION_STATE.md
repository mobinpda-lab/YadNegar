# وضعیت زندهٔ ادامهٔ پروژه یادنگار

**آخرین ممیزی:** 2026-12-23  
**مخزن:** mobinpda-lab/YadNegar  
**شاخه:** main  
**SHA تأییدشده:** ccdec19b3b64370f0eaafa213ff4e01d080d7729  
**دامنه:** Full-only

## منبع حقیقت
ترتیب اعتبار: GitHub زنده → قراردادهای تأییدشدهٔ محصول → سند اجرایی/معماری → این وضعیت زنده → حافظهٔ گفتگو. پیش از هر تغییر یا ادعای وضعیت، SHA و گردش‌کارهای جاری دوباره خوانده شوند. شواهد یک SHA هرگز به SHA دیگر منتقل نمی‌شود.

## شواهد تأییدشده روی main
- CI run 51387567021: SUCCESS؛ Flutter Analyze بدون خطا و 518 آزمون موفق.
- UI Evidence run 51387567108: SUCCESS؛ artifact 17686621105.
- Android Build run 51387566708: SUCCESS؛ هر پنج job ساخت، Smoke/Recovery، Readiness، Release Draft و Release Approval موفق.
- Full release-mode candidate artifact 17687375442؛ package com.mobinpda.lab.yadnegar؛ label یادنگار؛ version 0.1.0+1؛ debuggable=false.
- Emulator install/launch/recovery موفق؛ storage marker حفظ شده و staging cleanup موفق.
- candidate با debug key امضا شده است؛ production-signed نیست. هیچ tag یا GitHub Release یا انتشار فروشگاهی ساخته نشده است.

## معماری و قرارداد محصول
- مدل اصلی: موضوع ریشه‌ای + پیگیری‌های فرزند در یک Timeline مشترک.
- منبع یگانهٔ داده: TimelineItem / JsonFileTimelineRepository؛ schema جاری v19.
- هر مصرف دارو یک TimelineItem مستقل است؛ یادآور فعال تنها منبع برنامه و اعلان باقی می‌ماند.
- حالت‌های برنامهٔ دارو: floating-from-last، fixed-from-first، daily-times.
- زمان برنامه‌ریزی‌شده و زمان واقعی مصرف مستقل‌اند؛ وضعیت early/on-time/late با قاعدهٔ دقیقه‌ای محاسبه می‌شود.
- Home: آخرین رویداد ثبت‌شده، سپس اقدام بعدی، سپس تاریخ موضوع/برنامهٔ canonical دارو.
- تاریخ جلالی و ساعت عقربه‌ای ۲۴ساعته؛ حلقه بیرونی ۱–۱۲ و حلقه داخلی ۱۳–۲۳ و ۰۰.
- Search، Projects/Categories/Tags، Today/Next Action، Waiting، اعلان، Widget، PDF/Share/Print و Backup/Restore از foundationهای موجود استفاده می‌کنند.
- هیچ نسخه، Store، Repository، Scheduler یا جریان موازی Simple/Medication/Reminder ساخته نشود.

## پذیرش‌های باز
1. #1448 و #560 — بتای شخصی روی دستگاه واقعی: نصب candidate فعلی Full، ثبت مدل دستگاه و نسخه Android، مسیرهای CRUD، restart/force-close، اعلان و شواهد پاک‌سازی‌شده.
2. #1506 — ویرایش مستقل رویداد مصرف: چهار فیلد زمان برنامه، زمان واقعی، مقدار و واحد؛ شناسه و روابط ثابت؛ siblingها بدون تغییر؛ بازمحاسبهٔ برنامه و backup/restore روی دستگاه واقعی.
3. #224 — اعلان واقعی: تحویل، permission، لغو/جایگزینی، restart/reboot و reconcile پس از restore روی دستگاه واقعی.
4. #19 — Required Checks پلتفرمی: ابزار متصل read دارد ولی Ruleset write ندارد؛ این gap مانع مستقل و خارج از مسیر محصول است.
5. #185 — امضای Production: برای انتشار عمومی لازم است؛ بتای شخصی طبق #1448 به امضای Production وابسته نیست. هیچ credential در repo، Issue یا گفتگو ذخیره نشود.

## مسیر یگانهٔ اجرا
Fresh Audit → Reproduce → Root Cause → Minimal Code/Test Change → Exact-SHA CI/UI/Android → Evidence Review → Expected-Head Merge → Post-main Proof → Checkpoint.

- تست معتبر یا assertion حذف/ضعیف نمی‌شود.
- هیچ اجرای در جریان لغو نمی‌شود.
- فقط یک PR محدود برای هر defect واقعی نگه داشته شود.
- شاخه‌های قدیمی و واگرا بدون ممیزی و دلیل محصولی ادغام نشوند.
- گزارش یا commit مستنداتی به‌تنهایی پیشرفت محصول نیست.

## قدم بعدی
تمرکز بعدی، دریافت شواهد دستگاه واقعی برای #1448/#560، سپس سناریوهای دقیق #1506 و #224 است. هر FAIL باید با reproduction و root cause به تغییر کد/آزمون محدود تبدیل شود؛ اگر defect قابل بازتولید وجود نداشته باشد، کد حدسی تغییر نکند.

**وضعیت فعلی:** اتوماسیون exact-main VERIFIED؛ بتای فیزیکی و اعلان واقعی OPEN؛ انتشار عمومی NOT PUBLISHED.
