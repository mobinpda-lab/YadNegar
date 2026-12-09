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
