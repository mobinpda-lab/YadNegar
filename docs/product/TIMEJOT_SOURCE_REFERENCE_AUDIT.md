# ممیزی مرجع رسمی TimeJot و وضعیت یکپارچگی رابط یادنگار

**وضعیت:** ممیزی مبتنی بر منبع و سورس؛ مبنای اجرای D-020  
**تاریخ:** 2026-12-07  
**مخزن:** mobinpda-lab/YadNegar  
**شاخه:** canonical-development  
**PR رسمی:** #339  
**SHA مبنای ممیزی:** 690d89d20f367f6227f5c5661c9eef71f455e85c

## 1. منابع مرجع TimeJot

منابع عمومی رسمی شناسایی‌شده:

- وب‌سایت محصول: https://timejot.app/
- صفحه رسمی دانلود و معرفی Google Play: https://timejot.app/download/
- تاریخچه رسمی انتشار: https://timejot.app/changelog/
- راهنمای رسمی: https://timejot.app/help/
- سیاست حریم خصوصی: https://timejot.app/privacypolicy/

توضیحات رسمی و changelog ویژگی‌های UX زیر را تأیید می‌کنند:

- رابط ساده و مینیمال با تم روشن و تاریک.
- فهرست Events و تاریخچه زمانی هر Event.
- نمایش فاصله زمانی بین ثبت‌ها و زمان سپری‌شده از آخرین ثبت؛ در صورت نیاز شمارش زنده بالا/پایین.
- جست‌وجوی متن و بازه تاریخ.
- دسته‌بندی و مرتب‌سازی بر اساس آخرین ثبت، نام و تاریخ ایجاد.
- نمایش فیلترهای Timeline به‌صورت Filter Chips.
- Bottom Sheet با شمارنده تعداد ثبت‌ها و Drag Handle واضح.
- انتقال عملیات کم‌تکرار به Overflow Menu.
- تعاملات Swipe و Predictive Back.
- تنظیمات و فرم‌های تاریخ/زمان با توجه به زمینه همان صفحه.

**محدودیت شواهد:** در منابع عمومی رسمی بررسی‌شده، مخزن عمومی سورس کامل اپلیکیشن TimeJot پیدا نشد. بنابراین این سند، مرجع رفتاری و بصری را از وب‌سایت، تصاویر رسمی فروشگاه و changelog استخراج می‌کند؛ نه از سورس داخلی منتشرنشده. مخزن عمومی kizitonwose/Time یک کتابخانه محاسبات زمان Kotlin است و سورس TimeJot محسوب نمی‌شود.

## 2. قرارداد طراحی یادنگار

D-020 همچنان مرجع الزام‌آور است: کل اپلیکیشن، نه فقط Home، باید یک زبان طراحی منسجم و الهام‌گرفته از TimeJot داشته باشد. هویت، داده و قابلیت‌های اختصاصی یادنگار حفظ می‌شوند.

قواعد قطعی:
- سه مقصد پایین صفحه: «موضوعات»، «خط زمانی»، «بیشتر».
- فیلتر تاریخ در Timeline و کنار جست‌وجو؛ نه تب مستقل تقویم.
- موضوع بدون تاریخ یا پیگیری باید قابل مشاهده و جست‌وجو بماند؛ تاریخ ساخت جایگزین تاریخ رویداد یا اقدام بعدی نمی‌شود.
- آخرین فعالیت تاریخی از اقدام بعدی برنامه‌ریزی‌شده جدا نمایش داده شود.
- تاریخچه FollowUpها جدید به قدیم و بر پایه TimelineItem/JsonFileTimelineRepository موجود باقی بماند.
- عبارت «بسم الله الرحمن الرحیم» در تجربه Home حذف یا مخفی نشود.
- فونت سراسری فقط Vazirmatn طبق D-021 است.
- قابلیت‌های موجود، تاریخچه دارو، یادآورها، پشتیبان‌گیری و خروجی نباید به‌خاطر ساده‌سازی بصری حذف شوند.
- هیچ مخزن داده، مدل موازی، موتور جست‌وجو یا زمان‌بند تکراری ساخته نشود.

## 3. یافته‌های ممیزی سورس یادنگار در SHA مبنا

فایل‌های اصلی بررسی‌شده:
- lib/features/timeline/presentation/tracked_subject_home.dart
- lib/features/timeline/presentation/timeline_screen.dart
- lib/features/timeline/presentation/tracked_subject_detail.dart
- lib/features/timeline/presentation/follow_up_editor_screen.dart
- lib/features/timeline/presentation/follow_up_editor_sheet.dart
- lib/features/timeline/presentation/tracked_subject_edit_screen.dart
- lib/theme/app_theme.dart
- lib/theme/app_fonts.dart

### Home / موضوعات
پایه فهرست‌محور موجود است و دیگر داشبورد آماریِ غالب نیست. بااین‌حال هر ردیف هنوز چندین لایه اطلاعات را هم‌زمان نمایش می‌دهد: آیکون نوع/پروژه، عنوان، نشان پروژه، اقدام بعدی، تعداد پیگیری، تاریخ آخرین پیگیری، وضعیت و زمان نسبی. این تراکم از الگوی مینیمال TimeJot فاصله دارد.

**جهت اصلاح پیشنهادی برای پیاده‌سازی:** عنوان موضوع و زمان نسبی آخرین فعالیت باید در اولویت دیداری باشند؛ اقدام بعدی فقط در صورت وجود و در ردیفی مستقل و ثانویه دیده شود. اطلاعات مدیریتی کم‌مصرف‌تر باید در جزئیات یا فیلترها باقی بمانند. این پالایش نباید قابلیت فیلتر، جست‌وجو، مشاهده پروژه یا موضوعات بدون تاریخ را حذف کند.

### Timeline / خط زمانی
ردیف‌های مستقل Card در تغییر اخیر حذف شده‌اند و ردیف‌های ساده با Divider استفاده می‌شوند. جست‌وجو، فیلتر تاریخ، نوع و یادآور وجود دارند. چیدمان فعلی چند کنترل فیلتر را در سطح صفحه نمایش می‌دهد؛ لازم است با حفظ ترکیب فیلترها و رفتار پاک‌کردن مستقل تاریخ/متن، سطح کنترل‌ها کم‌تراکم‌تر شود.

### Subject Detail و History
تاریخچه موضوع باید ادامه طبیعی Home باشد: عنوان و زمینه موضوع، تاریخچه جدیدبه‌قدیم، متن پیگیری، زمان نسبی و فاصله بین پیگیری‌ها. اقدام بعدی و یادآور باید از تاریخچه گذشته تفکیک شوند. ردیف‌های تاریخچه باید با ردیف‌های Global Timeline از یک زبان بصری مشترک استفاده کنند.

### Add/Edit Follow-up
یک مسیر مشترک Follow-up Editor Sheet از Home و جزئیات موضوع استفاده می‌شود. این پایه باید حفظ شود. جهت ارتقا: زمینه موضوع در بالا، تاریخ و ساعت گروه‌بندی‌شده، فیلد متن برجسته، گزینه‌های فرعی کم‌تأکید، و Save/Cancel واضح و پایدار. اعتبارسنجی، شناسه رکورد و تاریخچه دارو نباید تغییر رفتاری کنند.

### Theme و اجزای مشترک
تم مرکزی در app_theme.dart و فونت مرکزی Vazirmatn در app_fonts.dart وجود دارند. بااین‌حال، بخش زیادی از ردیف‌ها و فرم‌ها هنوز در فایل‌های Feature به‌صورت inline ساخته می‌شوند؛ بنابراین وجود Theme مرکزی به‌تنهایی به معنای یکپارچگی کامل اجزای UI نیست. پیش از ساخت هر کامپوننت تازه، الگوهای موجود باید استخراج و تجمیع شوند.

## 4. ترتیب اجرای پیشنهادی

1. **Home rows:** کاهش تراکم بصری ردیف‌ها، بدون حذف اطلاعات ضروری و بدون تغییر داده.
2. **Shared record row:** یکسان‌سازی زبان بصری ردیف‌های Home، تاریخچه موضوع و Global Timeline.
3. **Follow-up sheet:** تکمیل سلسله‌مراتب فرم مشترک افزودن/ویرایش.
4. **Subject detail/edit:** یکسان‌سازی عنوان، اطلاعات ثانویه، تاریخچه و عملیات.
5. **Search/filter:** انتقال کنترل‌های کم‌مصرف به سطح فیلتر مناسب؛ حفظ ترکیب و پاک‌کردن مستقل.
6. **Projects/Taxonomy:** فهرست، جزئیات، افزودن/ویرایش و منوها با همان ردیف‌ها و فرم‌ها.
7. **More/Settings/Backup/Export:** یکسان‌سازی AppBar، ردیف تنظیمات، تأیید عملیات مخرب و بازخوردها.
8. **Cross-app QA:** روشن/تاریک، RTL، فونت Vazirmatn، اندازه متن، صفحه باریک، دسترس‌پذیری، حالت خالی/خطا/بارگذاری و اسکرین‌شات همه خانواده‌های صفحه.

هر مرحله باید در همان شاخه canonical-development و PR #339 اجرا شود. پس از هر تغییر سورس، CI کامل، UI Evidence و Android Build باید روی SHA دقیق جدید موفق شوند. شواهد SHA قبلی قابل انتقال نیستند.

## 5. مرز استفاده از تجربه Arvin

از تجربه Arvin فقط اصول عمومی مانند کاهش تراکم، ثبات تعاملات، لمس‌پذیری مناسب، سلسله‌مراتب تایپوگرافی و QA سراسری قابل اقتباس است. پالت، معماری، نام‌گذاری و تصمیمات محصولی Arvin به YadNegar منتقل نمی‌شوند. قانون 48dp می‌تواند در ممیزی ارگونومی بررسی شود، اما هر تغییر الزام‌آور در اندازه کنترل‌ها باید با Theme و محدودیت‌های واقعی YadNegar سنجیده شود؛ این سند به‌تنهایی تصمیم جدیدی برای تغییر سراسری اندازه‌ها صادر نمی‌کند.

## 6. شواهد وضعیت شاخه در زمان ممیزی

PR #339 در زمان بررسی OPEN / DRAFT / UNMERGED و تنها مسیر رسمی ادغام بود. SHA فعلی شاخه: 690d89d20f367f6227f5c5661c9eef71f455e85c.

روی همین SHA:
- CI run 47797403985: SUCCESS؛ تمام مراحل Quality از جمله dependency/security scan، Analyze و Test موفق.
- UI Evidence run 47797403916: SUCCESS؛ تولید و بارگذاری شواهد تصویری موفق.
- Android Build run 47797404070: SUCCESS؛ ساخت و بررسی APK آزمایشی، emulator smoke/recovery و بسته‌بندی شواهد موفق.

موفقیت این اجراها، تأیید کامل UI در تمام صفحات، پذیرش دستگاه فیزیکی یا مجوز انتشار نیست. PR #339 همچنان Draft و تحت برچسب orchestrator:hold است. ادغام، انتشار، امضای تولید و تغییر main در این مأموریت انجام نشده‌اند.

## 7. معیار پایان D-020

D-020 فقط وقتی ACCEPTED می‌شود که تمام خانواده‌های صفحه و حالت‌های تعاملی در ماتریس پذیرش پوشش داده شوند؛ یکپارچگی Light/Dark و RTL تأیید شود؛ قابلیت‌های قبلی و داده‌ها حفظ شوند؛ و شواهد تصویری و آزمون‌ها برای یک SHA واحد موفق باشند. سبز بودن Build یا UI Evidence به‌تنهایی اثبات‌کننده تکمیل Enterprise UI نیست.


## 8. Live official-source refresh — 2026-12-08

Official sources rechecked:
- https://timejot.app/
- https://timejot.app/changelog/
- https://timejot.app/help/

The current official changelog shows TimeJot 2.10.2 as the latest release. Relevant recent UX patterns include:
- 2.10.1: periodic reminder type, clearer snooze-duration selection and weekday context in fixed-date reminder selection.
- 2.10.0: timeline filter chips, predictive-back transitions, entry count in the bottom sheet, and a more prominent bottom-sheet drag handle.
- 2.8.0: moving less-frequent actions into overflow menus.
- 2.1.0: a dedicated timeline page and persistent bottom sheet on the detail page.

The official product page continues to describe the core experience as a simple, minimal interface with light/dark themes, an event timeline, time-between/last-entry context, search and reminders. These are reference principles, not a mandate to clone every TimeJot feature.

### Owner constraints override the reference
The following TimeJot capabilities or UI patterns are explicitly NOT to be imported into YadNegar in this mission:
- Entry photos or attachments, file pickers or attachment storage.
- Android Calendar synchronization.
- Single/Range date mode.
- Minutes/Seconds precision selector.
- User-facing “Iran Standard Time” label.
- Any additional data store, scheduler or search engine.

### Current implementation mapping
- Keep the YadNegar Home list-first and focused on subjects; do not add a TimeJot-style dashboard merely because TimeJot has one.
- Use overflow for infrequent row actions such as edit/delete; the new Subject Detail row menu follows this principle.
- Keep the timeline filter chips and the existing Bottom Sheet selection flow; validate drag handle, entry count and narrow-screen behavior without adding unrelated controls.
- Preserve Persian RTL, Vazirmatn, local-only storage and YadNegar's own subject/follow-up model.
- The newly introduced reminder semantic discriminator and v12 storage schema are YadNegar-specific; they reuse TimelineItem/TimelineRepository and do not copy TimeJot's internal data model.

This refresh updates the reference evidence only; it does not accept D-020. D-020 remains PARTIAL until the complete screen-family, light/dark, narrow-screen, accessibility and physical-device checks pass on a single validated source SHA.


## Official TimeJot source refresh — 2026-12-08
Reviewed current official sources: https://timejot.app/ and https://timejot.app/changelog/ (latest listed version 2.10.2).

Newly confirmed interaction details relevant to YadNegar: filter chips on Timeline, entry count in the bottom sheet, a clearer/larger sheet drag handle, predictive Back, and moving low-frequency actions into overflow menus. Earlier versions also document persistent bottom sheets and search by date range or notes.

Adoption boundary: retain YadNegar's three-destination navigation, TimelineItem/TimelineRepository, Persian RTL/Vazirmatn, existing Jalali date and 24-hour hour/minute pickers, and its approved backup/export. TimeJot's photo entries, date-range event creation mode, precision controls, widgets, automation integrations and event schema are not copied. In particular, D-025 prohibits attachment/file/image/document selection for records, Single/Range picker-mode additions, Minutes/Seconds precision controls and Android Calendar sync. Existing Timeline date-range filtering remains; no new date mode selector is added.

This source refresh does not itself constitute full-app UI acceptance. A-26 remains PARTIAL pending all screen families, dark theme, narrow layouts, accessibility and behavior/state review.
