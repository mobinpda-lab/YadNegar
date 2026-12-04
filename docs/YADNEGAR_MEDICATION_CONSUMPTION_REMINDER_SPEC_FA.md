# YadNegar — مشخصات مرجع قابلیت «یادآور مصرف دارو»

**نسخه:** MCR-1.0  
**وضعیت:** Canonical / Implemented in PR #302 — pending final acceptance  
**دسته:** یادآور پیگیری  
**نوع:** یادآور مصرف  
**نام فنی:** Medication Consumption Reminder / Medication Interval Scheduling

## 1. تصمیم محصول

«یادآور مصرف دارو» یک سیستم Reminder مستقل نیست؛ بلکه زیرمجموعه «یادآور پیگیری» و متصل به زیرساخت موجود Reminder/Notification است.

ساختار:

- یادآور معمولی
- یادآور پیگیری
  - پیگیری عادی
  - یادآور مصرف
    - مصرف دارو

Action اصلی کاربر: **«مصرف کردم»**.

## 2. هدف

کاربر هنگام ایجاد یادآور مصرف، نام دارو، میزان مصرف، واحد، فاصله مصرف و زمان اولین نوبت را وارد می‌کند. هر بار که واقعاً دارو را مصرف کرد، «مصرف کردم» را انتخاب می‌کند. هر نوبت باید به‌عنوان یک رویداد مستقل و ماندگار در همان Timeline canonical storage ثبت شود؛ زمان واقعی مصرف ثبت می‌شود و در حالت فاصله‌ای، نوبت بعدی از همان زمان محاسبه می‌شود. هیچ نوبت قبلی نباید با مصرف جدید overwrite شود.

### قانون اصلی

`nextDueAt = actualTakenAt + intervalDuration`

مثال: اگر فاصله ۶ ساعت و زمان واقعی مصرف ۰۸:۳۷ باشد، نوبت بعدی ۱۴:۳۷ است؛ حتی اگر نوبت اولیه ۰۸:۰۰ بوده باشد.

## 3. فرم ایجاد

فیلدها:

- نام دارو
- میزان مصرف
- واحد
- فاصله مصرف
- زمان اولین نوبت
- توضیحات اختیاری

فاصله‌های سریع پیشنهادی: ۴، ۶، ۸، ۱۲ و ۲۴ ساعت؛ همراه با امکان فاصله سفارشی در صورت پشتیبانی نسخه اجرا.

میزان مصرف باید دستی توسط کاربر وارد شود. نمونه: ۱ قرص، ۲ کپسول، ۵ میلی‌لیتر، ۲۰ قطره یا ۵۰۰ میلی‌گرم.

YadNegar مقدار یا فاصله تجویزی را تعیین، اصلاح یا پیشنهاد پزشکی نمی‌کند.

## 4. مدل داده معتبر در پیاده‌سازی فعلی

یادنگار برای این قابلیت موجودیت مستقل MedicationSchedule یا DoseRecord و Repository جداگانه ایجاد نمی‌کند.

مرجع یگانه داده، همان `TimelineItem` در `JsonFileTimelineRepository` است. اطلاعات برنامه و آخرین وضعیت یادآور روی همان TimelineItem نگهداری می‌شود و رخدادهای مصرف در فهرست مستقل و append-only زیر همان Aggregate ذخیره می‌شوند:

### TimelineItem
- `reminderKind`
- `medicationName`
- `medicationAmount`
- `medicationUnit`
- `medicationInterval`
- `scheduledAt`
- `actualTakenAt`
- `reminderAt` برای نوبت بعد
- `medicationConsumptionHistory`

### MedicationConsumptionRecord
- `id` پایدار و یکتا در تاریخچه همان یادآور
- `scheduledAt` زمان برنامه‌ریزی‌شده، در صورت معلوم بودن
- `actualTakenAt` زمان واقعی ثبت‌شده
- `medicationName`
- `medicationAmount`، در صورت معلوم بودن
- `medicationUnit`، در صورت معلوم بودن

هر رخداد مصرف جدید به تاریخچه افزوده می‌شود؛ رخدادهای قبلی بازنویسی نمی‌شوند. آخرین زمان مصرف روی TimelineItem نیز برای سازگاری و محاسبه نوبت بعد به‌روز می‌شود.

### مهاجرت داده‌های قدیمی
Schema نسخه ۱۰ فقط آخرین `actualTakenAt` را در اختیار داشت. مهاجرت به Schema نسخه ۱۱ همان یک رخداد قابل بازیابی را حفظ می‌کند. زمان برنامه‌ریزی، مقدار یا واحدی که در داده قدیمی وجود ندارد، `null` باقی می‌ماند و هرگز حدس زده نمی‌شود. مصرف‌های قدیمی‌تری که پیش‌تر بازنویسی شده‌اند از داده موجود قابل بازیابی نیستند.

## 5. معماری

Clean Architecture + Feature-Based.

لایه Domain مالک قانون فاصله است؛ UI و Notification Scheduler نباید مالک Business Rule باشند.

Feature باید از زیرساخت موجود YadNegar برای Reminder، Persistence، Notification Scheduler، Reconciliation و Backup/Restore استفاده کند.

**ممنوع:** ایجاد Medication Scheduler، Notification Engine یا Reminder Store موازی.

اصل معماری: **ONE REMINDER ENGINE**.

## 6. جریان کار

Create Reminder → Follow-up Reminder → Consumption Reminder → Persist → Schedule Initial Reminder → Notification → «مصرف کردم» → Append immutable DoseRecord to the same Timeline aggregate → Calculate nextDueAt → Update the one active Reminder → Reschedule Existing Reminder → Next Notification.

ثبت مصرف باید ابتدا پایدار شود و سپس Scheduler به‌روزرسانی گردد؛ شکست Scheduler نباید DoseRecord را از بین ببرد.

## 7. UI

کارت نمونه:

> 💊 نام دارو  
> یادآور مصرف  
> میزان مصرف: ۱ کپسول  
> فاصله مصرف: هر ۶ ساعت  
> آخرین مصرف: ۰۸:۳۷  
> نوبت بعدی: ۱۴:۳۷  
> **[ مصرف کردم ]**

برای نوبت گذشته، وضعیت «عقب افتاده» نمایش داده می‌شود؛ اما سیستم دوز جبرانی ایجاد یا پیشنهاد نمی‌کند.

## 8. رفتار زمانی

- مصرف دیرتر از برنامه: نوبت بعد از زمان واقعی مصرف محاسبه می‌شود.
- مصرف زودتر از برنامه: نوبت بعد نیز از زمان واقعی مصرف محاسبه می‌شود.
- نوبت گذشته: فقط وضعیت Overdue؛ بدون Catch-up Dose خودکار.
- Restart: وضعیت و زمان‌بندی پایدار باقی می‌ماند.
- Restore: داده‌ها بازیابی و Reminder Reconciliation اجرا می‌شود.
- Timezone: محاسبات با زمان محلی دستگاه سازگار هستند.

## 9. Acceptance Criteria

- [ ] گزینه «یادآور مصرف» زیر «یادآور پیگیری» وجود دارد.
- [ ] نام دارو قابل ثبت است.
- [ ] میزان مصرف دستی قابل ثبت است.
- [ ] واحد قابل انتخاب/ثبت است.
- [ ] فاصله مصرف قابل تعیین است.
- [ ] زمان اولین نوبت قابل تعیین است.
- [ ] Action اصلی «مصرف کردم» است.
- [ ] actualTakenAt هنگام ثبت مصرف ذخیره می‌شود.
- [ ] scheduledAt و actualTakenAt جداگانه حفظ می‌شوند.
- [ ] nextDueAt از actualTakenAt + intervalDuration محاسبه می‌شود.
- [ ] Reminder موجود پس از ثبت مصرف به زمان جدید تنظیم می‌شود.
- [ ] Duplicate Reminder ایجاد نمی‌شود.
- [ ] Restart داده‌ها را حفظ می‌کند.
- [ ] Backup/Restore تاریخچه و برنامه را حفظ می‌کند.
- [ ] Overdue باعث ایجاد دوز جبرانی نمی‌شود.
- [ ] سیستم مقدار یا فاصله مصرف را تغییر نمی‌دهد.
- [ ] UI فارسی و RTL است.
- [ ] قابلیت‌های موجود Reminder/Recurrence/Task/Follow-up دچار Regression نمی‌شوند.
- [ ] CI Quality Gate سبز است.

## 10. تست‌ها

### Domain

- ۶ ساعت + ۰۸:۰۰ = ۱۴:۰۰
- ۶ ساعت + ۰۸:۳۷ = ۱۴:۳۷
- ۱۲ ساعت + ۲۱:۱۵ = ۰۹:۱۵ روز بعد
- ۲۴ ساعت + ۲۳:۳۰ = ۲۳:۳۰ روز بعد
- Late dose و Early dose هر دو زمان بعدی را از actualTakenAt محاسبه کنند.
- فاصله صفر یا منفی رد شود.
- Dose بدون actualTakenAt نتواند TAKEN شود.
- scheduledAt و actualTakenAt مستقل بمانند.

### Persistence

Create/Read/Update/Delete برای Schedule، ایجاد و بازیابی DoseRecord، حفظ تاریخچه، nextDueAt و Backup/Restore.

### Scheduler

Initial scheduling، reschedule، cancel/update، جلوگیری از Duplicate، Startup Reconciliation و Restore Reconciliation.

### UI

ایجاد مسیر یادآور پیگیری، انتخاب یادآور مصرف، ورود میزان و واحد، فاصله، نمایش آخرین مصرف/نوبت بعد، Action «مصرف کردم»، حالت Overdue، RTL و Accessibility.

### Integration

سناریوی مرجع: فاصله ۶ ساعت، برنامه ۰۸:۰۰، مصرف واقعی ۰۸:۴۲ → nextDueAt=۱۴:۴۲؛ مصرف بعدی ۱۴:۵۰ → nextDueAt=۲۰:۵۰.

## 11. Non-Goals و مرز ایمنی

این Feature سیستم تصمیم‌گیری پزشکی نیست و شامل موارد زیر نیست:

- تشخیص بیماری
- توصیه یا محاسبه دوز
- تغییر مقدار مصرف
- تغییر فاصله تجویزی
- پیشنهاد دوز جبرانی
- بررسی تداخل دارویی
- Drug Database
- OCR نسخه
- AI Medical Advisor
- تحلیل بالینی

YadNegar فقط داده واردشده توسط کاربر را ثبت، پیگیری و یادآوری می‌کند.

## 12. وضعیت اجرا و Definition of Done

- مدل تاریخچه و مهاجرت Schema v11 در PR #302 پیاده‌سازی شده‌اند.
- تاریخچه در همان Timeline Aggregate و Repository موجود ذخیره می‌شود؛ Store یا Scheduler موازی ایجاد نشده است.
- تست‌های مهاجرت، persistence، ویرایش، UI و encrypted backup/restore به PR افزوده شده‌اند.
- وضعیت نهایی این قابلیت تا موفقیت تمام Gateها و بررسی دستگاه واقعی، ACCEPTED نیست.

Feature فقط پس از تکمیل اتصال به Reminder Scheduler موجود، UI، تاریخچه، Backup/Restore، تست‌های Unit/Repository/Scheduler/UI/Integration، Regression، RTL، مستندسازی و CI Quality Gate سبز، آماده Merge است. تست دستگاه واقعی، اعلان پس از Restart و Restore نیز باید جداگانه ثبت و تأیید شوند.

هیچ تغییر مستقیمی در `main` برای اجرای Feature مجاز نیست؛ توسعه باید روی Branch و از مسیر Issue/PR انجام شود.


## Checkpoint اجرایی ۱۴۰۵/۰۹/۱۳

- زیرساخت وابستگی و Java 17 در PR #294 ادغام شده است؛ main فعلی در زمان این ثبت `d7085d76b130ced4d0373f7ba1602db7a1506c8d` بود.
- تغییرات تاریخچه مصرف روی شاخه جاری PR #302 بازپایه‌گذاری شده‌اند؛ base دقیقاً main و behind=0 است.
- شکست آخرین CI پیش از rebase در تست UI، هنگام `ensureVisible` روی فرزند ListView تنبل رخ داد؛ ۲۳۰ تست موفق و یک تست شکست‌خورده بود.
- تست با اسکرول هدفمند به عنصر اصلاح شد؛ هیچ assertion حذف نشده است.
- آخرین head بازپایه‌گذاری‌شده: `4de4498a52e696756184004608c62abf2b1d5568`.
- این head هنوز نیازمند اجرای کامل CI، UI Evidence و Android Build است؛ تا پایان آن‌ها وضعیت پذیرش نهایی اعلام نمی‌شود.
- بازیابی پس از Restart و آزمون روی گوشی واقعی همچنان جداگانه لازم است.


## Checkpoint بازپایه‌گذاری نهایی ۱۴۰۵/۰۹/۱۳
- PR #301 اسناد استمرار را در main ادغام کرد؛ main جدید `e07b74495d1e3002ebffb82d2a3ef0a02f6cdba9` است.
- PR #302 مجدداً روی main جدید بازپایه‌گذاری شد؛ head پایه `11c2e0705106128469c7a5b1ccedf5601e240d70`، ahead=22 و behind=0، با 22 فایل در Scope.
- ممیزی رابطه پروژه یک نقص واقعی پیدا کرد: حذف Project با وجود Rootهای وابسته قبلاً مجاز بود و می‌توانست projectId یتیم بسازد. اکنون `deleteProjectById` در صورت وجود Root وابسته false برمی‌گرداند و تست بقای Project و projectId اضافه شده است.
- این اصلاح در همان PR #302 و همان Repository canonical است؛ Store یا دیتابیس موازی ایجاد نشده است.
- CI/Android exact-head پس از این rebase و اصلاح باید مجدداً اجرا شوند؛ شواهد headهای قبلی قابل استفاده نیستند.
