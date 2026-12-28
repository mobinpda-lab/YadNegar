# سند جامع معماری زبان، تقویم و ساعت یادنگار

- شناسه: `YN-ARCH-LOCALIZATION-DATETIME-1405-10-06`
- تاریخ تصویب تصمیم‌های محصولی: ۱۴۰۵/۱۰/۰۶ (۲۰۲۶-۱۲-۲۷)
- دامنه: فقط محصول یادنگار
- وضعیت: **APPROVED — PRODUCT DECISIONS / IMPLEMENTATION AUDIT IN PROGRESS**
- مرجع کد: شاخه `main` مخزن `mobinpda-lab/YadNegar`
- اصل حاکم: یک قرارداد مرکزی، یک مسیر تبدیل، یک مسیر ورود/ویرایش؛ بدون سیستم موازی.

این سند تصمیم‌های قطعی محصول را از وضعیت واقعی کد جدا می‌کند. «تصویب‌شده» به معنی «پیاده‌سازی‌شده» نیست. هیچ قابلیت موجودی صرفاً به دلیل تدوین این سند دوباره ساخته نمی‌شود.

## 1. تصمیم‌های قطعی محصول

### 1.1 زبان و جهت رابط

1. زبان رابط یادنگار همیشه فارسی است و از زبان گوشی، صفحه‌کلید، زبان منطقه‌ای یا زبان ترجیحی سیستم تبعیت نمی‌کند.
2. همه سطوح رابط کاربری، پیام‌ها، عنوان‌ها، خطاها، منوها، تاریخ‌ها و اعداد نمایشی باید فارسی و RTL باشند.
3. اعداد نمایشی در رابط فارسی هستند: `۰۱۲۳۴۵۶۷۸۹`. ورودی باید ارقام فارسی، عربی و لاتین را به‌صورت معتبر بپذیرد و پیش از parse به نمایش/ذخیره‌سازی canonical تبدیل کند.
4. تغییر زبان دستگاه نباید زبان یا جهت یادنگار را تغییر دهد.
5. این تصمیم به معنی ترجمه داده‌های آزاد کاربر (عنوان، توضیح و یادداشت) نیست؛ محتوای کاربر عیناً حفظ می‌شود.
6. ترجمه‌های داخلی Flutter و متن‌های پیش‌فرض Material/Cupertino نیز باید با زبان فارسی سازگار باشند؛ صرفاً قراردادن یک `Directionality.rtl` جایگزین locale صحیح و delegateهای بومی‌سازی نیست.

### 1.2 منطقه زمانی و ساعت

1. بازار و محدوده پشتیبانی محصول فقط ایران است؛ منطقه زمانی عملیاتی مورد انتظار در استفاده عادی `Asia/Tehran` است. این تصمیم به معنی ساخت ساعت مستقل یا تحمیل یک ساعت مصنوعی درون برنامه نیست.
2. ساعت جاری از ساعت سیستم‌عامل خوانده می‌شود. یادنگار ساعت مستقل، ساعت شبکه‌ای یا ساعت ساختگی ایجاد نمی‌کند و تنظیم Automatic Date & Time یا Automatic Time Zone دستگاه را تغییر نمی‌دهد.
3. شناسه IANA دستگاه در startup/resume و رویدادهای تغییر زمان/تاریخ/منطقه زمانی دوباره خوانده می‌شود. برای دستگاهی که به‌درستی در ایران تنظیم شده، این شناسه باید `Asia/Tehran` باشد. برنامه منطقه زمانی خارجی را به‌عنوان بازار پشتیبانی‌شده ارائه نمی‌کند و انتخاب‌گر مستقل منطقه زمانی ندارد.
4. هر `TimelineItem` جدید شناسه IANA دستگاه را در `timeZoneId` نگه می‌دارد. این شناسه به همه مقادیر Planned همان رویداد (تاریخ موضوع ریشه، Next Action، Reminder و زمان برنامه‌ریزی‌شده رویداد فرزند) تعلق دارد؛ Actual و Created/Recorded همچنان UTC instant هستند.
5. تغییر zone دستگاه نباید Instantهای Actual/Created/Recorded را جابه‌جا کند. زمان‌بند برای رویدادهای دارای `timeZoneId` از همان zone استفاده می‌کند؛ رکوردهای قدیمی با `timeZoneId=null` رفتار device-local قبلی را حفظ می‌کنند. هیچ مهاجرت حدسی/انبوهی یا reschedule انبوه بدون آزمون حفظ داده انجام نمی‌شود.
6. آزمون `Europe/Berlin` صرفاً آزمون portability و صحت تبدیل Instant/device-local است؛ به معنی پشتیبانی محصول از بازار آلمان یا منطقه زمانی خارجی نیست.
7. قالب عمومی نمایش ساعت از ترجیح ۱۲/۲۴ ساعته دستگاه پیروی می‌کند؛ با این حال، انتخاب‌گر گرد ساعت یادنگار طبق تصمیم محصولی موجود، انتخاب‌گر ۲۴ساعته است و حلقه بیرونی ساعت‌های ۱ تا ۱۲ و حلقه داخلی ۱۳ تا ۲۳ و ۰۰ را ارائه می‌کند. این استثنا نباید به معنی تغییر ساعت ذخیره‌شده باشد.
8. دقت ورودی ساعت در مسیرهای فعلی دقیقه است؛ ثانیه و میلی‌ثانیه فقط در داده‌های واقعی موجود حفظ می‌شوند و نباید هنگام ویرایش بی‌دلیل صفر شوند.

### 1.3 نوع تقویم

1. اولویت انتخاب تقویم: «پیش‌فرض سیستم» در صورت وجود قابلیت معتبر و قابل اتکای تشخیص تقویم؛ در غیر این صورت، پیش‌فرض فارسی/هجری شمسی (جلالی).
2. کاربر باید بتواند نوع تقویم را دستی انتخاب کند: «پیش‌فرض سیستم»، «هجری شمسی» یا «میلادی».
3. انتخاب تقویم فقط شیوه نمایش و ورود تاریخ را تغییر می‌دهد؛ مقدار زمانی واقعی، ترتیب رویدادها، زمان یادآور و داده ذخیره‌شده نباید با تغییر تقویم تغییر معنایی پیدا کنند.
4. شروع هفته، مستقل از نوع تقویم است. تنظیم روز آغاز هفته نباید به‌عنوان انتخاب تقویم تعبیر شود.
5. اگر تشخیص تقویم سیستم پشتیبانی نشود یا مقدار نامعتبر برگرداند، fallback قطعی جلالی است؛ نه میلادی و نه locale تصادفی سیستم.

## 2. قرارداد داده و زمان

### 2.1 جداسازی مقدار از نمایش

- مقدار canonical تاریخ/زمان مستقل از رشته نمایشی است.
- رشته‌هایی مانند «شنبه ۶ دی ۱۴۰۵» یا «۰۹:۳۰» هرگز به‌عنوان منبع داده ذخیره نمی‌شوند.
- تبدیل Jalali/Gregorian فقط در مرز Presentation/Input انجام می‌شود و یک پیاده‌سازی مرکزی دارد.
- ذخیره و بازیابی باید رفت‌وبرگشت بدون اتلاف داشته باشد؛ تغییر زبان، تقویم، قالب ساعت یا منطقه زمانی دستگاه نباید داده تاریخی را بازنویسی کند.

### 2.2 سه معنای متفاوت زمانی

1. **Instant (لحظه واقعی):** لحظه‌ای یکتا روی خط زمان؛ برای زمان واقعی رخداد، ثبت واقعی مصرف دارو و رخدادهای انجام‌شده. نمایش محلی آن می‌تواند با تغییر منطقه زمانی دستگاه متفاوت شود، اما خود لحظه تغییر نمی‌کند.
2. **Local scheduled date-time (زمان برنامه‌ریزی‌شده محلی):** قصد کاربر برای انجام کاری در تاریخ/ساعت دیواری یک منطقه زمانی IANA مشخص. در مدل فعلی، شناسه zone در سطح `TimelineItem.timeZoneId` ذخیره می‌شود و برای همه مقادیر Planned همان رویداد مشترک است.
3. **Date-only (فقط تاریخ):** تاریخ تقویمی بدون ساعت. این مقدار نباید به یک Instant نیمه‌شب تبدیل یا به کاربر به‌صورت ساعت ۰۰:۰۰ نمایش داده شود. پرچم `hasTime=false` باید تا لایه نمایش، ویرایش، مرتب‌سازی و پشتیبان‌گیری حفظ شود. در صورت وجود یادآور date-only، ساعت اجرای اعلان در zone رویداد تفسیر می‌شود.

### 2.3 مفاهیم Universal Event Timing

این سند جایگزین قرارداد Universal Event Timing نیست؛ از آن استفاده می‌کند:

| مفهوم | معنا | قاعده |
|---|---|---|
| Planned | زمان برنامه‌ریزی‌شده | قصد آینده؛ با Actual یکی نیست |
| Actual | زمان واقعی وقوع/انجام | فقط با شواهد وقوع یا اقدام کاربر |
| Recorded | زمان ثبت رویداد در یادنگار | جایگزین Actual نمی‌شود |
| Created | زمان ایجاد موجودیت اصلی | برای موضوع اصلی؛ با زمان پیگیری فرزند مخلوط نشود |
| Next Action | اقدام بعدی | مستقل از زمان موضوع و یادآور |
| Reminder | زمان اعلان | مستقل از Planned و Actual |

برای رویداد فرزند Timeline، `createdAt` معنای زمان ثبت (Recorded) دارد؛ برای موضوع ریشه، معنای زمان ایجاد (Created) دارد. هیچ fallback نمایشی یا مرتب‌سازی نباید Recorded را Actual جا بزند.

### 2.4 ساعت‌های بدون تاریخ

زمان‌های روزانه مانند ساعت مصرف دارو (۰ تا ۱۴۳۹ دقیقه) «زمان روز» هستند، نه تاریخ‌وساعت کامل و نه Instant. آن‌ها باید با نوع/مدل جداگانه ذخیره و فقط هنگام نمایش به ساعت فارسی تبدیل شوند.

## 3. معماری لایه‌ای مورد انتظار

1. **Platform Adapter:** خواندن زبان/تقویم قابل تشخیص، منطقه زمانی IANA، ساعت محلی و ترجیح ۱۲/۲۴؛ فقط خواندن تنظیمات سیستم.
2. **Product Preferences:** ذخیره انتخاب دستی نوع تقویم و روز آغاز هفته. ترجیح زبان قابل تغییر نیست؛ فارسی ثابت است.
3. **Temporal Domain:** قواعد تبدیل، محاسبات تاریخ تقویمی، حفظ date-only، محاسبات DST و معناشناسی Instant در یک موتور دامنه مشترک.
4. **Presentation Formatters:** قالب فارسی اعداد، نام روز/ماه و ساعت؛ بدون منطق ذخیره‌سازی یا زمان‌بندی.
5. **Shared Selection Components:** انتخاب‌گر جلالی/میلادی بر اساس تقویم فعال، انتخاب‌گر گرد ۲۴ساعته و نتیجه‌های نوع‌دار Cancelled / Cleared / DateOnly / DateTimeWithTime.
6. **Persistence Adapter:** SQLite تنها منبع عملیاتی حقیقت؛ SQLite schema v4 شامل `time_zone_id` nullable است. JSON schema v22 فقط envelope پشتیبان/interchange است؛ v21 و قبل از آن با zone تهی خوانده می‌شوند.
7. **Scheduler Adapter:** تبدیل زمان Planned به اعلان در IANA zone رویداد؛ legacy-null با device zone و refresh معتبر؛ بازآشتی‌سازی در startup/resume و پس از تغییر timezone/system clock.
8. **Export/Widget/PDF:** مصرف‌کننده همان formatter و قرارداد زمان مرکزی؛ هیچ تبدیل جلالی، قالب ساعت یا منطق timezone موازی در Android/Kotlin، PDF یا Widget ساخته نشود.

## 4. وضعیت واقعی پیاده‌سازی — ممیزی ۱۴۰۵/۱۰/۰۶ با به‌روزرسانی ۱۴۰۵/۱۰/۰۷

| حوزه | شواهد موجود در main | وضعیت |
|---|---|---|
| زبان فارسی ثابت | `MaterialApp.locale = Locale('fa','IR')`، `supportedLocales` و delegateهای Material در `lib/main.dart` | فارسی و RTL در ریشه فعال است؛ ممیزی پیام‌های پیش‌فرض Widgets/Cupertino و خطاهای باقی‌مانده همچنان لازم است |
| RTL سراسری | `Directionality.rtl` در ریشه برنامه | موجود |
| ارقام فارسی | `PersianDateTimeFormatter.persianDigits` | موجود؛ ورودی ارقام فارسی/عربی در pickerها نیز موجود |
| تبدیل جلالی/میلادی | `PersianDateTimeFormatter` | موجود؛ آزمون مرزی کبیسه/نوروز و round-trip باید پوشش کامل داشته باشد |
| انتخاب‌گر تاریخ | `persian_date_picker.dart` و range picker | مسیر مشترک جلالی موجود |
| انتخاب‌گر ساعت | `persian_time_picker.dart` | انتخاب‌گر گرد ۲۴ساعته موجود |
| نتیجه نوع‌دار انتخاب | `persian_datetime_selection.dart` | Cancelled/Cleared/DateOnly/DateTimeWithTime موجود |
| منطقه زمانی و هویت رویداد | `local_timezone_initializer.dart`، `FlutterTimezone.getLocalTimezone()`، Android system-time EventChannel، `TimelineItem.timeZoneId`، SQLite v4 و JSON v22 | ثبت zone در ایجاد/ویرایش Planned و زمان‌بندی بر اساس zone رویداد پیاده‌سازی و روی ۶۵۳ آزمون + قرارداد Tehran/Berlin تأیید شده؛ انتخاب/نمایش دستی zone و پذیرش دستگاه واقعی باقی است |
| ترجیح ۱۲/۲۴ سیستم | formatter فعلی ساعت را به صورت ۲۴ساعته می‌سازد و picker نیز ۲۴ساعته است | تبعیت نمایش عمومی از ترجیح سیستم هنوز اثبات/پیاده‌سازی نشده |
| انتخاب نوع تقویم | `CalendarSystemPreference` و `YadNegarCalendarRuntime`؛ PR #2377 | System/Jalali/Gregorian پیاده‌سازی و در CI/UI/Android روی SHA دقیق تأیید شده؛ fallback جلالی هنگام unavailable/invalid |
| استقلال زمان از نمایش | SQLite رشته‌های ISO، پرچم‌های `hasTime` و `time_zone_id` را نگه می‌دارد | Instantهای Actual/Created از Planned wall-clock و IANA zone رویداد جدا هستند؛ legacy-null بدون backfill حفظ می‌شود |
| پشتیبان‌گیری | SQLite operational source؛ snapshot JSON interchange | SQLite schema v4 و JSON schema v22؛ v21 و قبل از آن همچنان خوانده می‌شود و legacy zone تهی باقی می‌ماند |
| تغییر timezone و اعلان | Android receiver برای تغییر ساعت، تاریخ و timezone؛ مسیر مشترک refresh و ReminderScheduler | CI/emulator install-launch-recovery موفق؛ تحویل broadcast روی دستگاه فیزیکی و refresh داده صفحات باز هنوز باقی است |

## 5. قیود غیرقابل نقض

- SQLite تنها منبع عملیاتی اطلاعات است؛ ایجاد JSON database یا مخزن دوم ممنوع است.
- JSON backup/interchange فقط snapshot قابل انتقال است و نباید در runtime به منبع موازی تبدیل شود.
- هیچ تبدیل انبوه تاریخ/ساعت یا تغییر schema تا پایان ممیزی داده‌های موجود، UTC/local، offset و رفتار scheduler مجاز نیست.
- تاریخ بدون ساعت نباید به نیمه‌شب ساختگی تبدیل شود.
- لغو انتخاب‌گر نباید به حذف مقدار تعبیر شود؛ فقط نتیجه Cleared حذف صریح است.
- Actual، Recorded، Created، Planned، Next Action و Reminder قابل جایگزینی با یکدیگر نیستند.
- تغییر تقویم/زبان/قالب ساعت صرفاً نمایش را تغییر می‌دهد، نه هویت یا معنای رویداد.
- تغییر منطقه زمانی نباید Instantهای ثبت‌شده را جابه‌جا کند؛ Planned جدید با `timeZoneId` رویداد در zone خودش باقی می‌ماند و رکوردهای legacy-null device-local می‌مانند.
- آزمون معتبر حذف/تضعیف نمی‌شود. هر اصلاح باید با regression test و شواهد همان SHA همراه باشد.
- قابلیت‌های موجود (picker، formatter، temporal engine، چهار الگوی صفحه جزئیات و SQLite repository) دوباره ساخته نمی‌شوند؛ فقط مصرف‌کنندگان ناقص به مسیر مشترک متصل می‌شوند.

## 6. برنامه ممیزی و تکمیل

### مرحله A — تکمیل قرارداد locale
- تعیین supportedLocales فارسی و delegateهای Material/Widgets/Cupertino.
- آزمون تغییر locale سیستم به زبان غیر فارسی و اطمینان از باقی‌ماندن locale برنامه روی فارسی و جهت RTL.
- بررسی تمام پیام‌های پیش‌فرض Flutter و خطاهای اعتبارسنجی.

### مرحله B — تقویم قابل انتخاب
- طراحی یک preference تایپ‌شده برای System Default / Jalali / Gregorian.
- تعریف Platform Adapter با خروجی قابل اعتماد و حالت unavailable/invalid.
- fallback جلالی در نبود قابلیت معتبر.
- استفاده از یک date adapter مشترک برای date picker، range picker، edit forms، PDF filters و هر مسیر تاریخ.
- آزمون تغییر تقویم بدون تغییر timestamp یا date-only intent.

### مرحله C — ساعت و timezone
- خواندن ترجیح ۱۲/۲۴ ساعت دستگاه برای قالب نمایش عمومی؛ نگه‌داشتن ساعت‌گرد ۲۴ساعته.
- بازخوانی IANA timezone در startup/resume و دریافت رویدادهای Android برای تغییر ساعت، تاریخ و timezone پیاده‌سازی شده؛ PR #2441 ادغام شده است.
- ثبت `TimelineItem.timeZoneId`، مهاجرت SQLite v3→v4، JSON v22 و زمان‌بندی بر اساس zone رویداد پیاده‌سازی و در PR #2445 ادغام شده است.
- آزمون‌های Tehran/Berlin و emulator install/launch/SQLite recovery روی SHA دقیق موفق‌اند.
- باقی‌مانده: نمایش zone در UI/PDF/Widget، انتخاب دستی zone در صورت نیاز محصول، refresh اطلاعات Home/Detail باز پس از تغییر zone، آزمون DST spring-forward/fall-back، سفر بین zoneها و پذیرش broadcast روی دستگاه فیزیکی.

### مرحله D — پوشش سراسری مصرف‌کنندگان
- ممیزی Home، چهار الگوی جزئیات، پیگیری، مصرف دارو، یادآورها، جست‌وجو، گزارش، PDF، Widget، backup/restore و اعلان.
- همه مصرف‌کنندگان باید به formatter، picker، temporal engine و persistence adapter مشترک متصل باشند.
- هر مورد تکمیل‌شده با کد و آزمون واقعی از فهرست باقی‌مانده خارج شود؛ مستندات به‌تنهایی تکمیل قابلیت محسوب نمی‌شوند.

### مرحله E — اعتبارسنجی و Checkpoint
- آزمون unit/domain برای تقویم، ارقام، date-only، DST، timezone و ساعت ۱۲/۲۴.
- آزمون widget/UI برای تغییر locale و calendar preference.
- آزمون SQLite migration و backup round-trip روی داده قدیمی؛ integrity و foreign-key check.
- آزمون زمان‌بندی و لغو اعلان، reboot/resume، رویدادهای سیستمی و مهاجرت zone با SHA دقیق؛ پذیرش دستگاه واقعی همچنان لازم است.
- ثبت SHA، تعداد آزمون، workflow run، artifact و digest فقط پس از دریافت نتیجه قطعی.

## 7. معیار پذیرش نهایی

1. زبان و RTL در تمام تنظیمات زبان دستگاه ثابت و فارسی باشد.
2. تقویم فعال طبق preference و fallback تعریف‌شده انتخاب شود؛ تبدیل تاریخ رفت‌وبرگشت بدون اتلاف باشد.
3. تاریخ بدون ساعت در همه صفحات و خروجی‌ها بدون ساعت باقی بماند.
4. ساعت عمومی مطابق ترجیح ۱۲/۲۴ دستگاه باشد و ساعت‌گرد انتخاب‌گر ۲۴ساعته بماند.
5. تغییر timezone/system clock اعلان‌ها را به‌درستی reconcile کند و Actual/Recorded را تغییر ندهد.
6. Planned/Actual/Recorded/Created/Next Action/Reminder و time-only دارو مستقل باقی بمانند.
7. SQLite تنها منبع عملیاتی باشد و backup/restore بدون از دست‌رفتن معنا انجام شود.
8. تمام مسیرهای ورود، نمایش، ویرایش و حذف از اجزای مشترک استفاده کنند.
9. CI، UI Evidence و Android Build روی یک SHA واحد موفق باشند؛ آزمون‌های دستگاه واقعی نیز جداگانه تأیید شوند.

## 8. منابع کد و سابقه تصمیم

- `lib/main.dart`
- `lib/core/time/local_timezone_initializer.dart`
- `lib/core/time/yadnegar_temporal_engine.dart`
- `lib/core/presentation/persian_datetime_formatter.dart`
- `lib/core/presentation/persian_datetime_selection.dart`
- `lib/core/presentation/persian_date_picker.dart`
- `lib/core/presentation/persian_date_range_picker.dart`
- `lib/core/presentation/persian_time_picker.dart`
- `lib/features/timeline/presentation/timeline_persian_pickers.dart`
- `lib/features/timeline/data/sqlite_timeline_repository.dart`
- `lib/features/timeline/data/android_local_timeline_reminder_scheduler.dart`
- `lib/features/timeline/domain/timeline_item.dart` (`timeZoneId`)
- `android/app/src/main/kotlin/com/mobinpda/lab/yadnegar/MainActivity.kt`
- Issue #126: قرارداد جلالی و ذخیره‌سازی مستقل از نمایش
- Checkpoint 241 و 242: ممیزی temporal engine، timezone، picker و وضعیت release/signing

**یادداشت وضعیت:** این سند مرجع تصمیم محصول است. موارد جدول وضعیت واقعی، مبنای کار بعدی هستند؛ تا وقتی کد و آزمون روی SHA مشخص وجود ندارد، موردی VERIFIED محسوب نمی‌شود.
