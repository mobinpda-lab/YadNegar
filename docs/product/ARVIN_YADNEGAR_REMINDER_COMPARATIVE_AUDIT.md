# ممیزی تطبیقی آلارم و یادآور آروین و یادنگار
تاریخ: 2026-12-07
مالک محصول: Mobin
وضعیت: ممیزی اولیه انجام شد؛ پذیرش دستگاه واقعی باز است
مخزن هدف: mobinpda-lab/YadNegar
شاخه: canonical-development
SHA مبنای بررسی: 9ed28ae502e2288d73c962fe96781bb78970272e
مخزن مرجع: mobinpda-lab/Arvin-clean (main، وضعیت زنده در 2026-12-07)

## 1. تصمیم مالک و مرز معماری
مالک با ممیزی تطبیقی و استفاده از تجربه آروین موافقت کرده است. تصمیم D-022 ثبت شد:
- منبع داده یادنگار همان TimelineItem / JsonFileTimelineRepository می‌ماند.
- فقط یک TimelineReminderScheduler در یادنگار وجود دارد.
- آروین مرجع الگو و تجربه است؛ انتقال مستقیم کد یا ایجاد Scheduler، Store، Notification Engine یا Repository دوم ممنوع است.
- این سند ممیزی اولیه است و به‌تنهایی مجوز تغییر زمان‌بندی، افزودن دسترسی ویژه Android یا انتشار نیست.

## 2. آنچه اکنون در یادنگار وجود دارد
بررسی فایل‌های واقعی در canonical-development:
- `lib/features/timeline/application/timeline_reminder_scheduler.dart`: قرارداد واحد schedule/cancel/reconcile.
- `lib/features/timeline/data/android_local_timeline_reminder_scheduler.dart`: پیاده‌سازی Android با flutter_local_notifications.
- داده زمان یادآوری روی TimelineItem و در همان JsonFileTimelineRepository ذخیره می‌شود.
- شناسایی اعلان با payload پایدار `yadnegar:timeline:<itemId>` انجام می‌شود؛ cancel اعلان‌های متعلق به همان TimelineItem را پیدا می‌کند.
- زمان‌بندی از `zonedSchedule` با `AndroidScheduleMode.inexactAllowWhileIdle` استفاده می‌کند؛ بنابراین نباید آن را «آلارم دقیق تضمین‌شده» معرفی کرد.
- تکرارهای فعلی daily/weekly هستند و زمان محلی دستگاه برای آن‌ها لازم است.
- `reconcileTimelineReminders` هنگام startup فراخوانی می‌شود؛ خطا را به‌صورت false برمی‌گرداند تا startup متوقف نشود.
- AndroidManifest مجوز RECEIVE_BOOT_COMPLETED و گیرنده‌های ScheduledNotificationReceiver و ScheduledNotificationBootReceiver را دارد؛ گیرنده boot به BOOT_COMPLETED و MY_PACKAGE_REPLACED گوش می‌دهد.
- `main.dart` پلاگین اعلان را initialize می‌کند، Scheduler را می‌سازد و reconciliation را در startup و چند مسیر restore فراخوانی می‌کند.

## 3. آنچه اکنون در آروین وجود دارد
بررسی فایل‌های واقعی روی main:
- `lib/android_follow_up_reminder_scheduler.dart`: یک alarm شناسه ثابت را با `AndroidAlarmManager.oneShotAt` تنظیم می‌کند؛ `exact: true`, `wakeup: true`, `rescheduleOnReboot: true`.
- پیش از تنظیم مجدد، همان alarm لغو می‌شود؛ نزدیک‌ترین Follow-up تحویل‌نشده از داده Taskها و delivery-state انتخاب می‌شود.
- callback پس‌زمینه runner اعلان را اجرا می‌کند و سپس نزدیک‌ترین مورد بعدی را زمان‌بندی می‌کند.
- delivery identityها در SharedPreferences نگهداری می‌شوند تا اعلان تکراری تحویل نشود.
- manifest فعلی آروین شامل SCHEDULE_EXACT_ALARM، POST_NOTIFICATIONS و RECEIVE_BOOT_COMPLETED است و RebootBroadcastReceiver با enabled=true ثبت شده است.
- مستند تاریخی `docs/ANDROID_ALARM_REBOOT_RUNTIME_2026-08-26.md` یک ناسازگاری قدیمی را ثبت کرده بود؛ بررسی manifest فعلی نشان داد آن گیرنده اکنون فعال است. سند تاریخی را نباید وضعیت فعلی تلقی کرد.
- آروین نیز برای Follow-upهای خودش پیاده‌سازی app-specific دارد؛ این موضوع اثبات نمی‌کند که تمام حالت‌های دستگاه و نسخه‌های Android بدون نقص کار می‌کنند.

## 4. تفاوت مهم و تصمیم فنی باز
| موضوع | یادنگار | آروین |
|---|---|---|
| منبع داده | TimelineItem / JSON repository | Task / TaskStore |
| زمان‌بندی | flutter_local_notifications zonedSchedule | android_alarm_manager_plus oneShotAt |
| دقت زمان | inexactAllowWhileIdle | exact=true |
| بازیابی پس از reboot | گیرنده boot پلاگین اعلان | AlarmManager RebootBroadcastReceiver |
| تکرار | daily/weekly با timezone | یک alarm نزدیک‌ترین موعد و reschedule پس از callback |
| جلوگیری از تکرار | payload پایدار و pending-request reconciliation | delivery identity ذخیره‌شده |
| UI زمان | Persian/Jalali pickers یادنگار | Universal Arvin Time Picker |

Exact alarm الزاماً انتخاب بهتر برای همه یادآورها نیست: ممکن است به مجوز/دسترسی ویژه Android، توضیح به کاربر و رفتار متفاوت در نسخه‌های مختلف نیاز داشته باشد. در مقابل، زمان‌بندی inexact می‌تواند تحت Doze و محدودیت‌های سیستم با تأخیر اجرا شود. انتخاب باید بر اساس نوع یادآور و آزمون واقعی باشد؛ نه صرفاً کپی پیاده‌سازی آروین.

## 5. چه چیزی از آروین قابل اقتباس است؟
1. الگوی «یک alarm برای نزدیک‌ترین موعد» در صورت نیاز به اجرای پس‌زمینه، پس از تحلیل هزینه/فایده و سازگاری با پلاگین موجود.
2. هویت پایدار تحویل و ثبت وضعیت تحویل برای جلوگیری از تکرار.
3. باززمان‌بندی پس از اجرای callback و پس از تغییر/حذف داده.
4. قرارداد manifest و آزمون regression برای reboot receiver.
5. طراحی انتخاب ساعت ۲۴ساعته فارسی و RTL به‌عنوان مرجع تجربه؛ نه کپی مستقیم Widget وابسته به رنگ‌ها و کلاس‌های آروین.
6. تفکیک planner خالص از اثرات جانبی زمان‌بندی و نمایش اعلان.

## 6. مواردی که هنوز باید در یادنگار ردیابی و آزموده شوند
- مجوز اعلان: زمان درخواست، رد مجوز، لغو مجوز از Settings و برگشت مجدد.
- مجوز exact alarm: آیا محصول به آن نیاز دارد یا نه؛ رفتار Android 12+ و بازگشت از صفحه تنظیمات.
- اعلان یک‌باره، daily، weekly، و موعدی که هنگام خاموش بودن گوشی گذشته است.
- ویرایش ساعت، تغییر recurrence، حذف موضوع/پیگیری و لغو اعلان قبلی.
- restart دستگاه، force-stop، app update، reboot receiver و محدودیت‌های سازنده گوشی.
- timezone و تغییر ساعت تابستانی/منطقه زمانی.
- restore پشتیبان و reconciliation بدون حذف همه اعلان‌های معتبر در صورت شکست میانی.
- تکرار اعلان، شناسه‌ها و برخورد hash.
- رفتار واقعی صدا، اهمیت کانال، نمایش روی صفحه قفل و تعامل کاربر.
- اعلان‌های دارو: ثبت مصرف باید اول در داده پایدار ذخیره شود؛ سپس فقط همان reminder فعال به موعد بعدی منتقل شود و تاریخچه append-only بماند.

## 7. معیار پذیرش فیزیکی
برای هر آزمون، مدل گوشی، نسخه Android، وضعیت battery optimization، وضعیت مجوزها، زمان برنامه‌ریزی‌شده، زمان واقعی تحویل و نتیجه ثبت شود:
1. نصب تازه و اعطای مجوز.
2. برنامه‌ریزی اعلان نزدیک (حداقل چند دقیقه جلوتر) و ثبت زمان واقعی تحویل.
3. رد مجوز و سپس اعطای آن از Settings.
4. ویرایش، لغو و reschedule؛ اثبات نبود اعلان قدیمی و duplicate.
5. daily/weekly recurrence و عبور از نیمه‌شب.
6. خاموش/روشن‌کردن دستگاه و بررسی اعلان بعدی.
7. به‌روزرسانی برنامه و بررسی حفظ زمان‌بندی.
8. restore پشتیبان و بررسی reconciliation.
9. ثبت مصرف دارو، حفظ تاریخچه و محاسبه موعد بعدی از actualTakenAt.
10. force-stop و محدودیت‌های OEM به‌صورت جداگانه مستند شود؛ نتیجه یک مدل گوشی به همه دستگاه‌ها تعمیم داده نشود.

## 8. وضعیت و گام بعد
- Runtime code در این ممیزی تغییر نکرده است.
- DEF-005: OPEN / NOT VERIFIED.
- A-09 و A-10: PARTIAL.
- A-16: BLOCKED تا پذیرش فیزیکی.
- Issue #224: باز می‌ماند.
- گام بعد: ممیزی کامل مسیر مجوز/initialization و همه write/restore paths یادنگار، سپس تعریف اصلاح حداقلی و اجرای exact-head Quality/UI/Android gates. هیچ تغییر در scheduler mode یا افزودن permission قبل از این بررسی انجام نشود.


## 9. بازبینی عمیق‌تر مسیر Reconciliation — یافته مهم

در بررسی بیشتر source یادنگار، یک ریسک مستقل از تفاوت exact/inexact تأیید شد:
- متد `reconcile()` ابتدا تمام اعلان‌های pending متعلق به prefix یادنگار را لغو می‌کند؛ سپس موارد ذخیره‌شده را یکی‌یکی دوباره زمان‌بندی می‌کند.
- مسیر `_scheduleWithoutPermission()` نیز پیش از ثبت زمان جدید، اعلان قبلی با همان payload را لغو می‌کند.
- اگر زمان‌بندی یکی از موارد در میانه عملیات خطا بدهد، wrapper نتیجه شکست را گزارش می‌کند، اما اعلان‌های قبلی ممکن است قبلاً حذف شده باشند و بخشی از اعلان‌های جدید نیز ثبت شده باشند.
- این یک ریسک قابل مشاهده در ترتیب عملیات source است؛ هنوز به‌عنوان رخداد قطعی روی دستگاه واقعی اثبات نشده است.

### اصلاح پیشنهادی برای مرحله بعد
1. ابتدا فهرست اعلان‌های موردنیاز را از داده canonical محاسبه و اعتبارسنجی کن.
2. برای هر reminder، زمان جدید را با همان شناسه پایدار ثبت/جایگزین کن؛ تا حد امکان اعلان قبلی تا موفقیت جایگزینی حفظ شود.
3. فقط پس از موفقیت زمان‌بندی تمام موارد مطلوب، اعلان‌های stale و duplicate حذف شوند.
4. اگر یکی از ثبت‌ها شکست خورد، اعلان‌های قبلی تا حد ممکن باقی بمانند و خطا به UI/گزارش برگردد؛ عملیات بعدی باید بتواند reconcile را دوباره اجرا کند.
5. برای رفتار جایگزینی notification با همان ID، duplicate cleanup و failure injection تست مشخص اضافه شود؛ سپس exact-head Quality/Android و آزمون گوشی واقعی.

این اصلاح هنوز اجرا نشده است؛ نباید به‌عنوان حل‌شده گزارش شود.
