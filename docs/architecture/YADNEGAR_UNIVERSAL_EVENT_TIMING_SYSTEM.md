# سامانه یکپارچه زمان برنامه‌ریزی‌شده و زمان واقعی رویدادها در یادنگار

**نام فنی:** `YadNegar Universal Event Timing System`  
**وضعیت:** هسته Universal Event Timing، هویت منطقه زمانی IANA، چرخه وضعیت پیگیری و جداسازی زمان‌های برنامه‌ریزی‌شده/واقعی/ثبت/ایجاد در PRهای قبلی ادغام شده‌اند. PR #3015 با SHA `942f6e8f7f41f8cb8e06c7378fa45a7a69bb886e` ادغام شد و SQLite v9 اکنون روی `main` است؛ آزمون‌های exact-main آن موفق شدند و نسخه TEST-BETA منتشر شد، اما Production Signing به‌دلیل نبود چهار secret امضا fail-closed شد. PR #3364 با SHA `5da4cc62cde6e5ade088778fc020aee423a72a2c` نیز ادغام شد؛ آزمون‌های PR موفق بودند و CI/UI روی main جدید موفق شده‌اند، در حالی که Android Build پس از ادغام در حال اجراست. شاخه جاری، پیاده‌سازی چک‌لیست عمومی را با SQLite v10 و جدول رابطه‌ای `timeline_checklist_items` اضافه می‌کند؛ این تغییر معنای زمان‌های رویداد را تغییر نمی‌دهد و تا عبور exact-head CI، UI و آزمون بازیابی VERIFIED محسوب نمی‌شود. یادآورها از وضعیت پیگیری مستقل‌اند؛ یادآور غیرفعال در فهرست جزئیات باقی می‌ماند اما زمان‌بندی و اثر مرتب‌سازی فعال ندارد. امضای Production و انتشار پایدار فقط از مسیر امن انتشار مخزن مجاز است.  
**مرجع محصول:** `CENTRAL_PRODUCT_DESIGN_SYSTEM.md`

## 1. هدف و دامنه

این قابلیت برای همه رویدادها و پیگیری‌های وابسته به موضوع در یادنگار است؛ از جمله اقدام، تماس، جلسه، یادداشت/رویداد پیگیری و رویداد مصرف دارو. منطق زمانی عمومی است، اما جزئیات نمایش و سیاست‌های تخصصی هر نوع موضوع حفظ می‌شود.

این قابلیت برای تبدیل تاریخ موضوع اصلی به زمان واقعی یا یکی‌کردن زمان اقدام بعدی با زمان رویداد طراحی نشده است.

## 2. قرارداد زمان‌ها

| مفهوم محصولی | قرارداد موجود |
|---|---|
| زمان برنامه‌ریزی‌شده رویداد | `TimelineItem.plannedAt`؛ سازگاری ذخیره‌سازی با `scheduledAt` |
| زمان واقعی رویداد | `TimelineItem.actualAt`؛ در رویداد عادی از `occurredAt` و در مصرف دارو از `actualTakenAt` |
| زمان اقدام بعدی موضوع اصلی | `nextActionAt` |
| زمان اعلان | `reminderAt` |
| زمان ایجاد موضوع اصلی | `createdAt` در Root Subject |
| زمان ثبت رویداد وابسته | `createdAt` در Child Event/Follow-up؛ این زمان ثبت رکورد است، نه زمان وقوع واقعی |
| زمان آخرین ویرایش | در مدل فعلی فیلد پایدار ندارد؛ `updatedAt` نباید فرض یا بدون تصمیم جداگانه اضافه شود |

این مفاهیم قابل جایگزینی نیستند. ثبت شبانه یک اقدام قدیمی نباید زمان ایجاد رکورد را تغییر دهد یا زمان برنامه‌ریزی‌شده را به زمان واقعی تبدیل کند.

## 3. مثال ثبت اقدام پس از پایان کار

فرض کنیم تماس با مشتری برای ساعت ۱۰ صبح برنامه‌ریزی شده، اما تماس واقعاً ساعت ۹ شب انجام شده و کاربر ساعت ۹:۱۵ شب آن را در یادنگار ثبت می‌کند:

- `plannedAt`: ساعت ۱۰:۰۰
- `actualAt`: ساعت ۲۱:۰۰
- `createdAt`: ساعت ۲۱:۱۵

یادنگار باید زمان برنامه‌ریزی‌شده را حفظ کند، زمان واقعی را به‌عنوان زمان انجام‌شدن ثبت کند و زمان ایجاد رکورد را مستقل نگه دارد. نتیجه زمانی این مثال «دیرتر از موعد» است.

در ثبت معمولی یک اقدام، زمان واقعی به‌صورت پیش‌فرض زمان فعلی است؛ اگر کاربر اقدام قبلی را با تأخیر ثبت می‌کند، می‌تواند زمان واقعی گذشته را انتخاب کند.

## 4. موضوع اصلی و رویداد وابسته

- قابلیت عمومی در درجه اول روی Child Event/Follow-up کار می‌کند.
- برای Root Subject، `nextActionAt` همان زمان برنامه‌ریزی اقدام بعدی موضوع است؛ اختیاری و مستقل از `plannedAt` و `reminderAt` است.
- `nextActionAt` در قرارداد فعلی فقط متعلق به Root Subject است؛ Follow-up مالک این فیلد نیست و فیلد متنی مستقل `nextActionText` نیز در مدل فعلی تعریف نشده است.
- هر رویداد وابسته شناسه مستقل و زمان‌های مستقل دارد و به موضوع والد متصل می‌ماند.
- هیچ رویدادی صرفاً به‌دلیل رسیدن زمان برنامه‌ریزی‌شده Completed نمی‌شود.

## 5. دقت زمانی

فیلد `scheduledAtHasTime` مشخص می‌کند برنامه فقط تاریخ دارد یا تاریخ و ساعت:

- true: تاریخ و ساعت واقعی.
- false: فقط روز تقویمی؛ هیچ ساعت صفر/نیمه‌شب ساختگی معنا ندارد.
- داده‌های SQLite نسخه ۱ در مهاجرت به نسخه ۲ با مقدار true حفظ می‌شوند؛ مقدار نیمه‌شب قدیمی خودکار به date-only تعبیر نمی‌شود.
- هیچ قالب JSON برای ذخیره‌سازی، مهاجرت، پشتیبان‌گیری یا بازیابی داده‌های محصول وجود ندارد؛ دقت تاریخ و ساعت فقط در مدل و طرح‌واره SQLite نگهداری می‌شود.

در مقایسه دو timestamp، لحظه زمانی مقایسه می‌شود. اگر هر طرف date-only باشد، مقایسه در دقت مشترک روز تقویمی انجام می‌شود.

### 5.1. منطقه زمانی

محدوده پشتیبانی محصول فقط ایران است و منطقه زمانی مورد انتظار در استفاده عادی `Asia/Tehran` است. ساعت جاری همچنان از ساعت سیستم‌عامل خوانده می‌شود و یادنگار ساعت مستقل یا شبکه‌ای ایجاد نمی‌کند. شناسه IANA دستگاه برای هر Timeline item جدید در `TimelineItem.timeZoneId` ثبت می‌شود؛ روی دستگاهی که مطابق محل استفاده در ایران تنظیم شده باشد، این شناسه باید `Asia/Tehran` باشد. این شناسه زمینه زمانی مقادیر Planned همان رویداد است؛ Actual و Created/Recorded همچنان Instantهای UTC هستند و با تغییر zone دستگاه به لحظه دیگری تبدیل نمی‌شوند. اجرای آزمون `Europe/Berlin` صرفاً portability contract است و پشتیبانی بازار خارجی محسوب نمی‌شود.

مقدار `timeZoneId` در سطح هر Timeline item مشترک است و به فیلدهای برنامه‌ریزی‌شده همان item اعمال می‌شود: تاریخ موضوع ریشه (`occurredAt` در Root Subject)، `nextActionAt`، `reminderAt` و `scheduledAt` در رویداد فرزند. برای رویدادهای دارویی، رویداد مصرف اولیه منطقه زمانی برنامه را به ارث می‌برد تا زمان نوبت بعدی در همان منطقه محاسبه شود. ویرایش مقدار برنامه‌ریزی‌شده، منطقه زمانی را به شناسه فعلی دستگاه تغییر می‌دهد؛ ویرایش عنوان/توضیح به‌تنهایی آن را تغییر نمی‌دهد.

مهاجرت SQLite v3→v4 ستون nullable `time_zone_id` را اضافه می‌کند و رکوردهای قدیمی را با `NULL` نگه می‌دارد؛ هیچ منطقه تاریخی حدس زده یا به‌صورت انبوه پر نمی‌شود. سپس v4→v5 ستون nullable `response_target` و v5→v6 ستون‌های nullable `next_follow_up_at` و `next_follow_up_at_has_time` را اضافه می‌کنند؛ مقدار پیش‌فرض دقت برای رکوردهای قدیمی true است تا نیمه‌شب به‌اشتباه تاریخ‌تنها تفسیر نشود. مهاجرت v6→v7 جدول فراداده باقی‌مانده از سازگاری JSON را حذف می‌کند. SQLite schema v7 نسخه جاری است و تنها قالب پایدار پشتیبان‌گیری و بازیابی است.

ReminderScheduler موجود برای رویدادهای جدید از IANA zone ذخیره‌شده همان رویداد در اعلان‌های یک‌باره، date-only، روزانه و هفتگی استفاده می‌کند. در استفاده عادی محصول در ایران، zone دستگاه و رویدادهای جدید `Asia/Tehran` خواهد بود. رویدادهای قدیمی با zone تهی، رفتار device-local قبلی را حفظ می‌کنند و پیش از زمان‌بندی، timezone دستگاه تازه‌سازی می‌شود. شناسه نامعتبر منطقه زمانی باعث شکست امن می‌شود و اعلان‌های قبلی را حذف یا بازنویسی نمی‌کند. هیچ انتخاب‌گر منطقه زمانی خارجی یا موتور زمان‌بندی موازی ساخته نشده است.

آزمون‌های فعلی PR #2445 در `Asia/Tehran` و `Europe/Berlin` موفق‌اند؛ آزمون Berlin صرفاً portability است. چون بازار محصول فقط ایران است، انتخاب دستی zone و نمایش برچسب zone در UI نیاز محصول نیست؛ در استفاده عادی zone دستگاه و رویداد جدید `Asia/Tehran` است. refresh زمینه زمانی در resume و broadcastهای تغییر ساعت/تاریخ/zone با سیگنال مشترک پیاده‌سازی شده و Home/Timeline/Detail از SQLite بازخوانی می‌شوند. پذیرش دقیق DST و آزمون دستگاه فیزیکی باقی است. عبارت «Iran Standard Time» نباید به‌عنوان برچسب عمومی رابط کاربری نمایش داده شود.

### 5.2. شناسه منطقه زمانی رویداد

`timeZoneId` یک شناسه IANA اختیاری در مدل `TimelineItem` است؛ اختیاری‌بودن آن برای حفظ معنای رکوردهای تاریخی است، نه مجوزی برای حذف منطقه زمانی از رکوردهای جدید. مقدار null یعنی «رکورد قدیمی با رفتار device-local» و نباید با حدس به zone فعلی تبدیل شود.

این شناسه یک zone در سطح هر رویداد است، نه zone جداگانه برای هر property. تمام مقادیر Planned همان item در این zone تفسیر می‌شوند. `Actual` و `Created/Recorded` به‌صورت UTC instant ذخیره می‌شوند. هنگام ویرایش Planned، zone جدید همان zone دستگاه در لحظه ویرایش است؛ هنگام ویرایش صرفاً متن، zone حفظ می‌شود.

مهاجرت SQLite v3→v4 فقط ستون nullable را اضافه می‌کند. آزمون Snapshot بومی SQLite باید round-trip هر دو حالت zone مشخص و legacy-null را پوشش دهد.

## 6. وضعیت زمانی رویداد

`EventTimingPolicy` از چرخه عمر رویداد مستقل است:

- Early: زودتر از موعد
- On Time: به‌موقع
- Late: دیرتر از موعد
- Pending: برنامه در آینده است و زمان واقعی ثبت نشده
- Overdue: موعد گذشته و زمان واقعی ثبت نشده
- Unscheduled: رویداد واقعی ثبت شده اما برنامه‌ای نداشته
- Unknown: داده کافی برای تعیین وضعیت وجود ندارد

وضعیت‌هایی مانند لغو یا ردشدن، در صورت پشتیبانی، باید جدا از این طبقه‌بندی باقی بمانند. سیاست دقیقه‌ای دارو و قاعده لنگر اولین مصرف تغییر نمی‌کند.

## 7. معماری و مالکیت

- Domain: `TimelineItem` و `EventTimingPolicy`
- Temporal calculation: موتور زمانی موجود؛ سیاست تجاری رویداد در Temporal Engine انباشته نمی‌شود.
- Persistence and backup: SQLite only; schema v7 (v1→v2 date/time precision, v2→v3 archive metadata, v3→v4 nullable event IANA zone, v4→v5 `response_target`, v5→v6 `next_follow_up_at` and `next_follow_up_at_has_time`, v6→v7 removal of obsolete JSON migration metadata). Native SQLite database files are the only backup/restore format.
- Presentation: `FollowUpEditorScreen`، `TrackedSubjectDetail`، `TimelineScreen`، خروجی متنی و PDF.
- Notification: `reminderAt` و ReminderScheduler موجود مستقل می‌مانند؛ زمان برنامه‌ریزی‌شده رویداد خودکار اعلان ایجاد نمی‌کند.

## 8. پذیرش و آزمون

آزمون‌ها باید ثبت و ویرایش مستقل planned/actual، پاک‌کردن planned، تاریخ‌تنها، تاریخ‌وساعت، وضعیت‌های زمانی، حفظ زمان ایجاد، مهاجرت‌های SQLite v1→v7، پشتیبان‌گیری و بازیابی بومی SQLite، نمایش در Timeline و جزئیات، و خروجی PDF/متنی را پوشش دهند. آزمون‌های zone باید ثبت شناسه IANA جدید، تغییر zone هنگام ویرایش Planned، حفظ zone در ویرایش متنی، حفظ null برای legacy، مهاجرت SQLite v3→v4، snapshot round-trip، زمان‌بندی رویداد در zone متفاوت از دستگاه، رفتار امن در برابر zone نامعتبر و آزمون‌های DST را نیز پوشش دهند. در حال حاضر آزمون‌های Tehran/Berlin و zone نامعتبر موفق‌اند؛ DST و UI zone display/selection هنوز باقی است.

آزمون‌های دارو باید همچنان رفتار دقیقه‌ای، اولین مصرف واقعی، شناسه رویداد و استقلال سوابق مصرف را حفظ کنند.

## 9. معیار تأیید

این سند به‌تنهایی اثبات پیاده‌سازی نیست. وضعیت VERIFIED فقط زمانی ثبت می‌شود که آزمون‌ها، تحلیل، قالب‌بندی، ساخت Android و UI Evidence روی همان SHA نهایی موفق باشند و شواهد قابل بررسی داشته باشند.

## 10. مرز فیلد ویرایش

در مدل فعلی `TimelineItem` فیلد پایدار `updatedAt` وجود ندارد. این قابلیت فقط `createdAt` را حفظ می‌کند و فیلد جدید `updatedAt` را بدون تصمیم محصولی و مهاجرت جداگانه اضافه نمی‌کند.

## 11. مرتب‌سازی صفحه اصلی بر پایه نزدیک‌ترین زمان معتبر

قانون مرتب‌سازی صفحه اصلی از اولویت ثابت نوع تاریخ استفاده نمی‌کند. برای هر موضوع ریشه، فاصله مطلق تمام timestampهای معتبر و معنادار متعلق به آن موضوع تا زمان جاری دستگاه محاسبه می‌شود و کمترین فاصله، کلید مرتب‌سازی است:

- Created موضوع ریشه؛
- Planned موضوع ریشه؛
- Next Action؛
- Next Follow-up صریح و برنامه‌ریزی‌شده؛
- Planned و Actual رخدادهای فرزند خط زمانی؛
- Recorded رخداد فرزند (زمان ایجاد رکورد فرزند)؛
- Reminder؛
- زمان واقعی مصرف و زمان نوبت بعدی دارو از محاسبه canonical موجود.

Created ریشه و Recorded رخداد فرزند، هر دو نامزد مستقل مرتب‌سازی‌اند؛ اما معنای خود را حفظ می‌کنند و جای Actual یا Next Follow-up را نمی‌گیرند. ثبت رخداد خط زمانی به‌خودی‌خود Next Follow-up ایجاد نمی‌کند. تاریخچه Planned/Actual/Recorded نباید در مدل داده با Next Follow-up ادغام شود.

فرمول مفهومی:

`sortDistance(subject) = min(abs(candidateTimestamp - deviceNow))`

موضوعات از کمترین فاصله به بیشترین فاصله مرتب می‌شوند؛ زمان گذشته و آینده با یک قاعده سنجیده می‌شوند. در تساوی، شناسه پایدار موضوع ترتیب قطعی را تعیین می‌کند.

پیاده‌سازی canonical در `trackedSubjectHomeSortDistance` و `compareTrackedSubjectsForHome` در `lib/features/timeline/domain/timeline_item.dart` قرار دارد. صفحه اصلی و Android widget همان comparator را مصرف می‌کنند. `trackedSubjectHomeDate` همچنان projection نمایشی کارت است و نباید با کلید مرتب‌سازی یکی فرض شود.

دقت Date-only، منطقه زمانی IANA، DST و زمان‌های wall-clock برنامه‌ریزی‌شده باید از همان Temporal Resolver موجود استفاده کنند؛ موتور زمان‌بندی موازی ساخته نمی‌شود. محاسبه نوبت بعدی دارو نیز از منطق canonical فعلی دارو استفاده می‌کند.

استاندارد جزئیات محصول: `docs/product/HOME_TOPIC_SORTING_STANDARD_FA.md`.  
Checkpoint شواهد ادغام: `docs/checkpoints/CHECKPOINT_268_2026-12-29.md`.


## 12. Owner-approved activity/action lifecycle and nearest-time projections (2026-12-30)

The UI may expose separate Activity Timeline and Next Actions views, but both remain projections of the same TimelineItem/SQLite records.

- A real completed activity has an actual occurrence/completion timestamp.
- A future next action has a planned timestamp and no actual timestamp until it is completed.
- Passing plannedAt changes the action's temporal classification to overdue; it does not set actualAt, complete the action, or create a history event.
- Completing a planned action updates the same stable record ID, preserves plannedAt, sets actualAt/occurredAt and stores the result. It then appears in Activity Timeline and leaves the open Next Actions projection.
- Cancellation is not completion and must not enter the completed Activity Timeline.
- Repeating a completed action creates a new independent child record under the same root.
- The root-level nextActionAt remains a legacy/subject-level fallback when no explicit future child action exists. Do not auto-create a child action from this field and do not double-count it when an explicit child action is selected for display.
- Generic reminderAt remains independent from plannedAt, actualAt, lifecycle and next-follow-up classification. Medication reminder/consumption lifecycle remains specialized and is not routed through generic selectors.

### 12.1 Nearest eligible summary selector

Use a canonical domain/presentation projection over existing Timeline records:
- Home card next-action summary: select the globally nearest future open child action across all types; display all exact ties at that timestamp and no later action. If no eligible child action exists, fall back to valid root nextActionAt for display only. Never display generic reminders on Home cards.
- Detail reminder summary: independently select the globally nearest active generic reminder across all types and display all exact ties.
- Detail next-action summary: independently select the globally nearest future open action across all types and display all exact ties.
- Detail order: reminder summary first, next-action summary immediately after.
- An overdue open action remains in the full detail Next Actions list but is excluded from future summaries.
- Date-only precision, event IANA timezone and tie comparison must use the existing temporal resolver; do not manufacture 00:00.
- Home and widget must share the same selector and injected clock/timezone context.

These selectors are display projections only. They must not rewrite the approved global Home subject comparator, which continues to evaluate its own approved set of timestamp candidates (including reminders) for nearest-absolute-time subject ordering.

### 12.2 Acceptance tests

Cover nearest timestamp selection across mixed types, all exact ties, exclusion of later items, overdue/pending/completed/cancelled/disabled states, generic-vs-medication reminder separation, root nextActionAt fallback without synthetic child creation, reminder/action independence, date-only precision, timezone boundaries, Home/widget projection parity and preservation of the existing global Home comparator. Tests must run with an injected clock and stable fixtures.



## 13. تکمیل اقدام برنامه‌ریزی‌شده از طریق swipe

این تعامل از همان TimelineItem/SQLite canonical موجود استفاده می‌کند و مدل ذخیره‌سازی یا scheduler موازی نمی‌سازد.

1. Swipe چپ یا راست روی اقدام باز در فهرست اقدامات، پنجره فشرده تأیید و ثبت نتیجه را باز می‌کند؛ هر دو جهت یکسان‌اند.
2. پیش از تأیید، هیچ فیلد یا projectionی تغییر نمی‌کند. بستن پنجره نیز بدون تغییر است.
3. زمان واقعی انجام به‌صورت پیش‌فرض از device-now تزریق‌شده گرفته می‌شود و کاربر می‌تواند آن را ویرایش کند؛ نتیجه/شرح نیز قابل ثبت است.
4. تأیید، همان رکورد را درجا تکمیل می‌کند: stable ID و plannedAt حفظ؛ actualAt/occurredAt و result ثبت؛ وضعیت چرخه از open next action به completed activity تغییر می‌کند.
5. درج رکورد دوم ممنوع است؛ completion باید idempotent باشد.
6. overdue بودن به‌تنهایی completion نیست. cancelled نیز completed activity نیست.
7. medication consumption از این مسیر generic مستثنا و تابع چرخه اختصاصی خودش است.

پس از تکمیل/لغو/غیرفعال‌سازی/ویرایش مورد منتخب، projectionهای خلاصه باید از روی داده‌های باقی‌مانده دوباره محاسبه شوند؛ نزدیک‌ترین اقدام آینده و همه tieهای دقیق آن انتخاب شوند. اقدام overdue در فهرست کامل اقدامات باقی می‌ماند، اما در خلاصه آینده نیست. یادآور، زمان برنامه‌ریزی اقدام یا وضعیت تکمیل را تغییر نمی‌دهد. این باز‌محاسبه نباید comparator مرتب‌سازی کلی موضوعات Home را دستکاری کند.

آزمون‌های domain، repository/SQLite و UI باید هر دو جهت swipe، cancel/no-op، same-ID update، حفظ plannedAt، actualAt/result، idempotency، عدم duplicate، overdue/cancelled filtering، recomputation و tieها، reminder independence، medication isolation، SQLite reopen/backup/restore و Home/widget parity را پوشش دهند. اجرای focused tests، full CI، UI Evidence و Android Build باید روی یک candidate SHA واحد انجام شود.


## 14. طبقه‌بندی زمانی اقدام‌های عمومی پس از تکمیل — تصمیم مالک محصول (۲۰۲۶-۱۲-۳۱)

برای اقدام‌های عمومی، plannedAt و actualAt دو مقدار مستقل و هم‌زمان معتبرند. پس از ثبت تکمیل، سیاست canonical موجود یعنی EventTimingPolicy نسبت این دو را طبقه‌بندی می‌کند:

- early: انجام زودتر از موعد؛
- onTime: انجام به‌موقع؛
- late: انجام دیرتر از موعد؛
- overdue: هنوز انجام نشده و موعد گذشته است؛
- pending: هنوز انجام نشده و موعد نرسیده است؛
- unscheduled / unknown: بدون موعد معتبر یا با دقت ناکافی برای نتیجه‌گیری.

این طبقه‌بندی از lifecycle مستقل است. صرف overdue شدن اقدام را تکمیل نمی‌کند؛ تنها ثبت actual واقعی و تأیید کاربر، همان رکورد را به فعالیت انجام‌شده تبدیل می‌کند. وضعیت early/onTime/late فقط پس از وجود actual معتبر معنا دارد.

زمان واقعی در پنجره تأیید تکمیل از clock تزریق‌شده دستگاه مقدار اولیه می‌گیرد و قابل ویرایش است. اصلاح actual باید طبقه‌بندی را دوباره محاسبه کند، اما plannedAt اصلی را تغییر ندهد. اگر planned وجود نداشته باشد، نباید یکی از سه برچسب زودتر/به‌موقع/دیرتر جعل شود. Date-only و IANA event timezone باید با همان resolver و precision موجود تفسیر شوند.

این قاعده برای اقدام‌های عمومی است؛ مصرف دارو همچنان از policy اختصاصی خودش استفاده می‌کند و نباید به EventTimingPolicy عمومی هدایت یا با آن جایگزین شود.

### 14.1 قرارداد تست

- تست‌های event_timing_policy_test.dart باید early/onTime/late، pending/overdue، unscheduled/unknown، Date-only و Asia/Tehran را حفظ و پوشش دهند.
- تست‌های مرتب‌سازی tracked_subject_home_nearest_now_test.dart باید actualAt یک اقدام/فعالیت تکمیل‌شده را به‌عنوان نامزد زمانی مستقل پوشش دهند و اثبات کنند که comparator کلی همچنان minimum absolute distance است؛ برچسب زمانی نباید اولویت مرتب‌سازی تازه‌ای بسازد.
- تست‌های projection باید ثابت کنند تکمیل اقدام، زمان برنامه‌ریزی‌شده را حفظ می‌کند، زمان واقعی را ثبت می‌کند، وضعیت را از نو محاسبه می‌کند و خلاصه اقدام بعدی را از روی موارد باز واجد شرایط دوباره می‌سازد.
- تست‌های دارو باید استقلال policy اختصاصی دارو را حفظ کنند.
