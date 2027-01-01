# استاندارد مرتب‌سازی موضوعات صفحه اصلی یادنگار

- تاریخ تصمیم مالک محصول: ۱۴۰۵/۱۰/۰۸ (۲۰۲۶-۱۲-۲۹)
- وضعیت تصمیم: **APPROVED**
- وضعیت پیاده‌سازی: **IMPLEMENTED IN MAIN — PR #3015 extends active-reminder filtering and adds regression coverage for enabled/disabled reminders**
- وضعیت راستی‌آزمایی: **PENDING — exact-head CI and post-merge SHA verification**
- دامنه: نسخه Full یادنگار؛ صفحه اصلی و هر خروجی هم‌ارز مانند ویجت اندروید

## ۱. قانون قطعی

موضوعات فعال صفحه اصلی بر اساس **کمترین فاصله زمانی مطلقِ نزدیک‌ترین تاریخ و ساعت معتبر هر موضوع تا زمان جاری دستگاه** مرتب می‌شوند.

برای هر موضوع، تمام تاریخ‌ها و ساعت‌های معتبر و معنادارِ محصولی که واقعاً به همان موضوع تعلق دارند بررسی می‌شوند؛ از جمله:

- زمان ایجاد موضوع ریشه (`Created` / `createdAt`)؛
- تاریخ و ساعت برنامه‌ریزی‌شده خود موضوع (`Planned`)؛
- تاریخ و ساعت اقدام بعدی (`Next Action`)؛
- تاریخ و ساعت صریح پیگیری بعدی؛
- زمان برنامه‌ریزی‌شده رویدادهای مستقل خط زمانی (`Planned`)؛
- زمان واقعی وقوع/انجام رویدادهای مستقل خط زمانی و مصرف‌های ثبت‌شده دارو (`Actual`)؛
- زمان ثبت هر رویداد فرزند/پیگیری (`Recorded` / `createdAt` فرزند)؛
- تاریخ و ساعت یادآور (`Reminder`)؛
- تاریخ و ساعت سررسید یا موعد انجام، در صورت وجود در مدل محصول؛
- سایر زمان‌های معتبر و معنادار متعلق به همان موضوع.

`Created` موضوع ریشه و `Recorded` رویداد فرزند، هر دو زمان‌های معتبر و مستقل برای محاسبه نزدیکی هستند؛ اما معنای متفاوت خود را حفظ می‌کنند. هیچ‌کدام جایگزین `Actual` یا `Next Follow-up` نمی‌شوند و نباید با آن‌ها ادغام شوند.

برای هر نامزد زمانی، فاصله مطلق آن تا زمان جاری محاسبه می‌شود. کمترین فاصله، کلید مرتب‌سازی آن موضوع است. سپس همه موضوعات فعال از کمترین فاصله تا بیشترین فاصله مرتب می‌شوند.

این قاعده **اولویت ثابت برای نوع تاریخ‌ها ندارد**؛ هر تاریخ معتبر می‌تواند برنده شود، به شرط آن‌که به زمان جاری نزدیک‌تر باشد.

## ۲. گذشته و آینده

نزدیکی زمانی در هر دو جهت یکسان محاسبه می‌شود:

- زمان گذشته و نزدیک به اکنون می‌تواند جلوتر از زمان آینده و دورتر قرار گیرد.
- زمان آینده و نزدیک به اکنون می‌تواند جلوتر از زمان گذشته و دورتر قرار گیرد.
- معیار، فاصله واقعی زمانی تا اکنون است؛ نه صرفاً قدیمی‌تر یا جدیدتر بودن تاریخ.

فرمول مفهومی:

`distance(subject) = min(abs(candidateDateTime - deviceNow))`

مرتب‌سازی صعودی بر اساس `distance(subject)` انجام می‌شود.

## ۳. تفکیک پیگیری بعدی از خط زمانی

این دو مفهوم مستقل‌اند و نباید با هم اشتباه شوند:

- **پیگیری بعدی:** زمان برنامه‌ریزی‌شده برای اقدام بعدی؛ یک نامزد معتبر برای مرتب‌سازی است.
- **پیگیری خط زمانی:** سابقه اقدام‌ها و اتفاق‌های ثبت‌شده؛ زمان‌های Planned، Actual و Recorded هر رخداد، نامزدهای مستقل تاریخ/ساعت برای محاسبه نزدیکی موضوع هستند، اما هیچ‌کدام به‌خودی‌خود «پیگیری بعدی» نیستند.

قواعد الزامی:

- زمان Planned، Actual یا Recorded یک رخداد خط زمانی می‌تواند مستقلاً در محاسبه نزدیک‌ترین زمان موضوع شرکت کند؛ اما نباید به‌عنوان پیگیری بعدی تفسیر یا ذخیره شود.
- زمان Created موضوع ریشه و Recorded رویداد فرزند نیز نامزدهای مستقل مرتب‌سازی هستند؛ این دو مفهوم ادغام نمی‌شوند.
- ثبت یک رویداد در خط زمانی، خودکار پیگیری بعدی ایجاد نمی‌کند.
- فقط مقدار صریح و معتبرِ پیگیری بعدی در فیلد مربوط به خودش به‌عنوان پیگیری بعدی ارزیابی می‌شود.
- تاریخ خود موضوع، پیگیری بعدی، یادآور و موعد انجام همچنان فیلدها و مفاهیم مستقل باقی می‌مانند؛ فقط برای محاسبه نزدیکی، نامزدهای زمانی آن‌ها با هم مقایسه می‌شوند.

## ۴. موضوعات بدون تاریخ و بایگانی

- اگر موضوع هیچ تاریخ/ساعت معتبر و قابل استفاده‌ای نداشته باشد، در انتهای فهرستِ موضوعات فعال قرار می‌گیرد.
- ترتیب موضوعات بدون تاریخ باید قطعی و پایدار باشد؛ شناسه پایدار موضوع معیار رفع تساوی است.
- موضوعات بایگانی‌شده در صفحه اصلی و ویجت فعال نمایش داده نمی‌شوند.
- برای مرتب‌سازی، از تاریخ ساخت موضوع به‌عنوان تاریخ جایگزین یا ساختگی استفاده نشود.

## ۵. دقت تاریخ و زمان

- از موتور زمانی، منطقه زمانی و قواعد تاریخ‌محور موجود در یادنگار استفاده شود؛ موتور زمان‌بندی موازی ساخته نشود.
- تاریخ بدون ساعت باید با همان دقت Date-only خودش تفسیر شود؛ ساعت نیمه‌شب به‌صورت مصنوعی به آن نسبت داده نشود.
- تبدیل منطقه زمانی، تغییر ساعت تابستانی (DST) و مرز روز باید مطابق قرارداد زمانی مرکزی انجام شود.
- زمان جاری از ساعت دستگاه در لحظه محاسبه مرتب‌سازی گرفته شود.

## ۶. یکپارچگی اجرا

- منطق انتخاب نزدیک‌ترین زمان و مقایسه موضوعات باید یک پیاده‌سازی canonical در لایه دامنه داشته باشد.
- صفحه اصلی و ویجت اندروید باید همان منطق را مصرف کنند و برای داده و زمان جاری یکسان، ترتیب یکسان بسازند.
- چند تاریخ متعلق به یک موضوع نباید باعث ایجاد چند کارت/ردیف برای آن موضوع شود.
- تغییر هر نامزد زمانی یا گذر زمان باید در محاسبه بعدی، جایگاه موضوع را به‌روز کند.
- هیچ اولویت ثابت نوع‌محور، رتبه‌بندی موازی یا فیلد مشتق‌شده ذخیره‌شده‌ای ایجاد نشود.

## ۷. آزمون‌های رگرسیون الزامی

Issue #2777 مجموعه آزمون‌های پیاده‌سازی را دنبال می‌کند. حداقل پوشش لازم:

1. زمان گذشته نزدیک‌تر در برابر زمان آینده دورتر؛
2. زمان آینده نزدیک‌تر در برابر زمان گذشته دورتر؛
3. مقایسه بین تاریخ موضوع، پیگیری بعدی، اقدام بعدی، یادآور و موعد؛
4. انتخاب کمترین فاصله از میان چند نامزد در یک موضوع، بدون اولویت ثابت؛
5. تساوی فاصله گذشته/آینده و رفع تساوی قطعی با شناسه پایدار؛
6. مشارکت مستقل زمان‌های Planned/Actual/Recorded رخدادهای خط زمانی و Created موضوع ریشه در محاسبه نزدیکی، بدون تبدیل آن‌ها به پیگیری بعدی؛
7. ثبت رویداد خط زمانی بدون ساخت پیگیری بعدی و با حفظ تمایز Created، Recorded و Actual؛
8. استفاده از تاریخ صریح پیگیری بعدی؛
9. حفظ دقت Date-only بدون ساخت ساعت نیمه‌شب؛
10. مرزهای منطقه زمانی و DST با موتور زمانی موجود؛
11. محاسبه زمان نوبت بعدی دارو از منطق canonical فعلی زمان‌بندی دارو؛
12. قرارگیری موضوعات بدون تاریخ معتبر در انتهای فهرست؛
13. حذف موضوعات بایگانی‌شده از صفحه اصلی و ویجت؛
14. یکسان بودن ترتیب صفحه اصلی و ویجت برای ورودی و زمان جاری یکسان؛
15. اطمینان از اینکه هر موضوع فقط یک‌بار نمایش داده می‌شود.

هیچ آزمون معتبر و نامرتبطی حذف یا تضعیف نشود.

## ۸. وضعیت و حاکمیت

این سند تصمیم محصول را ثبت می‌کند و به‌تنهایی اثبات پیاده‌سازی نیست.

- **APPROVED:** قانون مرتب‌سازی نزدیک‌ترین فاصله مطلق تا زمان جاری، در ۲۰۲۶-۱۲-۲۹ توسط مالک محصول تصویب شد.
- **IMPLEMENTED:** تا زمان ثبت شواهد کد و آزمون روی یک SHA مشخص، اعلام نمی‌شود.
- **VERIFIED:** فقط پس از موفقیت آزمون‌های مرتبط و CI/UI Evidence/Android Build روی همان SHA اعلام می‌شود.

پیگیری اجرایی و آزمون‌ها: Issue #2777.
قرارداد قدیمیِ انتخاب تاریخ با اولویت ثابت/short-circuit در Issue #1542 و checkpointهای قدیمی، از تاریخ این تصمیم برای رفتار جدید صفحه اصلی معتبر نیست.


---

## 9. Owner-approved Home card next-action display projection (2026-12-30)

This is a **display-selection rule**, not a replacement for the global Home subject-ordering rule in Sections 1–8.

For each Home root-subject card:
1. Consider all eligible open, non-cancelled, not-completed **future child actions** across every action type.
2. Select the minimum future planned timestamp across all types.
3. Display only the action(s) tied at that exact nearest planned time. Do not show one action per type.
4. If two or more actions have exactly the same canonical planned time, display all of them (for example, «جلسه بعدی: شنبه ۴ دی، ۱۶:۰۰» and «تماس بعدی: شنبه ۴ دی، ۱۶:۰۰»).
5. Do not display later actions in the compact Home card. They remain available in the full detail «خط زمانی اقدامات» list.
6. Overdue uncompleted actions remain in the detail Next Actions list, marked overdue, but are not eligible for the Home future-action summary.
7. Generic reminders are never displayed on Home cards. Reminder timestamps may continue to participate as independent candidates in the already-approved **global subject sorting** rule; this display rule must not remove them from or silently rewrite that comparator.
8. If no eligible future child action exists, use the legacy root `nextActionAt` only as the fallback subject-level next-action display when valid. Do not synthesize a child action from it.
9. If neither a future child action nor a valid fallback exists, omit the next-action summary rather than showing an empty placeholder.
10. Multiple simultaneous actions must not create duplicate Home subject cards or be counted multiple times in the subject-level global sort key.

The same canonical action selector and one injected device-now/timezone context must be reused by Home card and any equivalent widget projection. The selector is a display projection; the existing global Home comparator remains authoritative for ordering subjects.

## 10. Owner-approved detail summary selection and sorting regression matrix (2026-12-30)

The detail page uses the same nearest-time-and-all-ties rule independently for its Reminder and Next-action groups:
- Reminder group: globally nearest active generic reminder time; show every reminder tied at that time.
- Next-action group: globally nearest eligible future action time across all types; show every action tied at that time.
- Reminder and action groups are evaluated separately and rendered in this order: reminders first, next actions second.
- Medication reminders are excluded from generic reminder selection.
- Overdue open actions are excluded from the compact future-action summary but retained in the full detail action list.
- Date-only values preserve date-only precision; tie detection uses canonical temporal comparison and never invents a midnight instant.
- Recompute projections when an item is completed, cancelled, disabled, edited, when time passes across a due boundary, or when temporal context changes.

Required focused regression tests (add to the existing Home nearest-now/sorting suite and detail projection tests; do not weaken unrelated assertions):
1. Home shows only the globally nearest future action, even when later actions have different types.
2. Home shows all actions tied at the nearest timestamp, including different types.
3. Home does not show later non-tied actions.
4. Home excludes overdue-but-open actions from its compact next-action summary while retaining them in the detail Next Actions list.
5. Home does not display generic reminders in the card summary.
6. Reminder time may still affect global Home subject ordering but must not replace the displayed next-action value.
7. Detail reminder summary selects the globally nearest active generic reminder across all types and displays every exact tie.
8. Detail reminder summary excludes disabled/cancelled reminders and generic selection excludes medication reminders.
9. Detail action summary selects the globally nearest future open action across all types and displays every exact tie.
10. Detail action summary excludes overdue, completed and cancelled actions while full action history retains overdue records.
11. Completing/cancelling/disabling the nearest item reveals the next eligible timestamp and all ties at that timestamp.
12. Date-only and date+time ties follow canonical precision/timezone rules without fabricated midnight.
13. Equal-time actions remain individually identifiable and do not duplicate the root subject or sort candidate.
14. Home and Android widget projections show the same nearest-action summary for identical data and injected now.
15. Existing global nearest-absolute-time comparator tests remain intact: the new card/detail display selectors must not change the approved subject-ordering algorithm.



---

## 11. تکمیل اقدام با کشیدن به چپ یا راست — تصمیم مالک محصول (۲۰۲۶-۱۲-۳۱)

این تعامل بخشی از projection اقدامات و تکمیل فعالیت است و قانون مرتب‌سازی کلی موضوعات صفحه اصلی را تغییر نمی‌دهد.

- در فهرست «خط زمانی اقدامات» صفحه جزئیات، کشیدن یک اقدام باز به چپ یا راست، پنجره فشرده و یکسان «تأیید و ثبت نتیجه انجام» را باز می‌کند.
- هر دو جهت دقیقاً یک رفتار دارند. خود حرکت کشیدن به‌تنهایی نباید اقدام را تکمیل، حذف، بایگانی یا از فهرست خارج کند.
- زمان واقعی انجام در پنجره، به‌صورت پیش‌فرض زمان فعلی دستگاه است و قابل ویرایش خواهد بود.
- کاربر می‌تواند شرح یا نتیجه انجام را وارد یا ویرایش کند.
- فقط با تأیید صریح کاربر، همان رکورد canonical در Timeline/SQLite به‌روزرسانی می‌شود: شناسه پایدار و plannedAt اصلی حفظ می‌شوند؛ actualAt/occurredAt و نتیجه ثبت می‌شوند؛ رکورد از projection اقدامات باز به projection فعالیت‌های انجام‌شده منتقل می‌شود.
- هیچ TimelineItem دوم یا سابقه تکراری درج نمی‌شود؛ درخواست تکمیل تکراری باید idempotent باشد.
- بستن یا لغو پنجره هیچ تغییری در رکورد اصلی ایجاد نمی‌کند.
- اقدام عقب‌افتاده اما انجام‌نشده همچنان در فهرست کامل اقدامات باقی می‌ماند و هرگز صرفاً به‌دلیل عبور موعد به فعالیت انجام‌شده تبدیل نمی‌شود. لغو اقدام نیز تکمیل نیست.
- چرخه اختصاصی مصرف دارو از این تعامل عمومی مستثنا است.

### 11.1 اثر بر projection و مرتب‌سازی

پس از تکمیل، لغو، غیرفعال‌سازی یا ویرایش نزدیک‌ترین اقدام، خلاصه اقدامات صفحه جزئیات و نمایش اقدام روی کارت Home باید از روی رکوردهای واجد شرایط باقی‌مانده دوباره محاسبه شوند: نزدیک‌ترین زمان آینده در سطح همه انواع انتخاب شود و همه موارد دقیقاً هم‌زمان نمایش داده شوند؛ موارد دیرتر و غیرهم‌زمان در خلاصه فشرده نشان داده نشوند. اقدام عقب‌افتاده فقط در فهرست کامل اقدامات بماند. یادآورها هرگز به‌عنوان اقدام بعدی کارت Home نمایش داده نشوند.

این باز‌محاسبه یک projection نمایشی است و نباید comparator مرتب‌سازی کلی موضوعات Home را تغییر دهد؛ آن comparator همچنان بر اساس کمترین فاصله مطلق نامزدهای زمانی معتبر تا زمان جاری عمل می‌کند.

### 11.2 تست‌های رگرسیون الزامی

به مجموعه تست‌های موجود Issue #2777 و قرارداد چرخه عمر Issue #2956 اضافه شود:
1. کشیدن به چپ و راست، پنجره یکسان را باز کند.
2. کشیدن به‌تنهایی هیچ تغییر داده‌ای ندهد و کارت/اقدام را dismiss، حذف یا بایگانی نکند.
3. بستن یا لغو پنجره، رکورد را بدون تغییر باقی بگذارد.
4. تأیید، همان شناسه TimelineItem را حفظ کند و plannedAt اصلی را تغییر ندهد.
5. زمان actualAt/occurredAt به‌طور پیش‌فرض now تزریق‌شده باشد، قابل ویرایش باشد و مقدار تأییدشده همراه نتیجه ذخیره شود.
6. دقیقاً یک فعالیت تکمیل‌شده ظاهر شود؛ اقدام از projection اقدامات باز خارج شود؛ رکورد یا تاریخچه تکراری ایجاد نشود.
7. تکمیل تکراری idempotent باشد.
8. اقدام عقب‌افتاده و تکمیل‌نشده در فهرست کامل اقدامات بماند و وارد Activity Timeline یا خلاصه آینده نشود.
9. لغو اقدام هرگز فعالیت انجام‌شده نسازد.
10. پس از تکمیل/لغو/غیرفعال‌سازی/ویرایش نزدیک‌ترین اقدام، مورد واجد شرایط بعدی و تمام tieهای دقیق آن در خلاصه نمایان شوند.
11. زمان‌های یادآور در کارت Home به‌عنوان اقدام بعدی نمایش داده نشوند.
12. comparator کلی مرتب‌سازی موضوعات مستقل تست شود و بدون تغییر باقی بماند.
13. رفتار مصرف دارو، missed-dose، یادآور و first-dose anchor تغییر نکند.
14. ذخیره SQLite، بستن و بازگشایی دیتابیس، backup/restore و migration شناسه و زمان‌ها را حفظ کنند.
15. دقت Date-only، منطقه زمانی ایران و Temporal Resolver موجود حفظ شوند؛ نیمه‌شب ساختگی ایجاد نشود.
16. projection صفحه Home و ویجت Android برای داده و now یکسان، یکسان بماند.

این موارد باید با ساعت تزریق‌شده و fixtureهای پایدار در تست‌های domain/projection/UI پوشش داده شوند؛ هیچ assertion معتبر و نامرتبطی حذف یا تضعیف نشود.


## 12. وضعیت زمانی اقدام پس از ثبت انجام — تصمیم مالک محصول (۲۰۲۶-۱۲-۳۱)

این قاعده برای تمام اقدام‌های عمومی دارای موعد معتبر لازم‌الاجراست و از منطق اختصاصی مصرف دارو مستقل می‌ماند.

- هر اقدام دو زمان مستقل دارد: موعد/زمان برنامه‌ریزی‌شده (plannedAt) و زمان واقعی انجام (actualAt).
- پس از ثبت واقعی انجام، EventTimingPolicy باید وضعیت را نسبت به موعد اصلی به‌طور خودکار تعیین کند: **زودتر**، **به‌موقع** یا **دیرتر**.
- زمان واقعی پیش‌فرض پنجره تأیید تکمیل، زمان فعلی دستگاه است و کاربر می‌تواند آن را پیش از تأیید اصلاح کند. با اصلاح زمان واقعی، وضعیت زمانی نیز دوباره محاسبه می‌شود.
- ثبت زمان واقعی یا نتیجه نباید موعد برنامه‌ریزی‌شده را بازنویسی کند.
- اگر اقدام موعد معتبر ندارد، وضعیت زودتر/به‌موقع/دیرتر نباید جعل شود؛ سیاست موجود می‌تواند «بدون برنامه» یا «نامشخص» را برگرداند.
- اقدام باز با موعد گذشته «عقب‌افتاده» است؛ تا وقتی زمان واقعی انجام ثبت نشده، «دیرتر انجام‌شده» نیست و نباید وارد Activity Timeline شود.
- وضعیت زمانی، طبقه‌بندی زمان است و به‌تنهایی چرخه عمر اقدام را تغییر نمی‌دهد.
- دارو از این قاعده عمومی مستثناست و همچنان از سیاست اختصاصی زمان‌بندی و مصرف خود استفاده می‌کند.

### 12.1 مثال مرجع

موعد تماس با پزشک ۱۰:۰۰ است:
- زمان واقعی ۰۹:۳۰ ← زودتر
- زمان واقعی ۱۰:۰۰ ← به‌موقع
- زمان واقعی ۱۱:۱۵ ← دیرتر

در هر سه حالت موعد اصلی برابر ۱۰:۰۰ باقی می‌ماند. اگر تماس هنوز انجام نشده و ساعت از ۱۰:۰۰ گذشته باشد، وضعیت «عقب‌افتاده» است، نه «دیرتر».

### 12.2 آزمون‌های رگرسیون الزامی برای زمان‌بندی و مرتب‌سازی

به آزمون‌های EventTimingPolicy، مجموعه مرتب‌سازی نزدیک‌ترین زمان Home در test/features/timeline/domain/tracked_subject_home_nearest_now_test.dart و آزمون‌های projection جزئیات اضافه/حفظ شود:

1. اقدام عمومی تکمیل‌شده با زمان واقعی زودتر از موعد، وضعیت early/«زودتر» بگیرد.
2. زمان واقعی برابر موعد، وضعیت onTime/«به‌موقع» بگیرد.
3. زمان واقعی دیرتر از موعد، وضعیت late/«دیرتر» بگیرد.
4. تغییر زمان واقعی وضعیت را دوباره محاسبه کند، اما موعد اصلی ثابت بماند.
5. اقدام باز با موعد گذشته و زمان واقعی خالی، overdue/«عقب‌افتاده» بماند و activity نشود.
6. اقدام بدون موعد به‌زور early/onTime/late نشود.
7. دقت Date-only، منطقه زمانی رویداد و قواعد موتور زمانی موجود حفظ شوند.
8. زمان واقعی ثبت‌شده یک فعالیت، مانند سایر زمان‌های واقعی معتبر، در comparator کلی فاصله مطلق Home شرکت کند؛ این وضعیت برچسبی نباید الگوریتم مرتب‌سازی را تغییر دهد.
9. پس از تکمیل نزدیک‌ترین اقدام، Home و detail projection از روی اقدامات باز باقی‌مانده و همه tieهای دقیق دوباره محاسبه شوند.
10. یادآور مستقل بماند و در نقش موعد یا زمان واقعی انجام تفسیر نشود.
11. سیاست اختصاصی دارو، زمان‌بندی نوبت‌ها و نمایش زودتر/دیرتر مصرف بدون تغییر باقی بماند.
12. Home و Android widget برای داده و ساعت تزریق‌شده یکسان، ترتیب یکسان داشته باشند.

تست‌های مرتب‌سازی باید صریحاً ثابت کنند که اضافه‌شدن برچسب زودتر/به‌موقع/دیرتر، comparator سراسریِ «کمترین فاصله مطلق تا اکنون» را عوض نمی‌کند. آزمون معتبر موجود حذف یا تضعیف نشود.


## 13. YadNegar Signature UI — visual changes must not affect sorting or section semantics (2026-12-31)

The owner-approved visual style is **YadNegar Signature UI** (*Modern Material Design — Logic Preserving*). Its colors, cards, shadows, icon treatment, actionable rows, floating menus and motion may be adopted in Home/detail presentation, but visual grouping and widget/section order are never sorting inputs.

Regression invariants:
- The global Home subject comparator remains the canonical minimum absolute distance to device-now across all valid semantic timestamp candidates, followed by the existing stable subject-ID tie-break. No visual priority, section position, card style, activity/action grouping, or mockup order may add a sort priority.
- Reordering presentation lists or changing their visual grouping must not change trackedSubjectHomeSortDistance or compareTrackedSubjectsForHome results for the same records and injected clock.
- Completed child Actual, overdue-open child Planned, child Recorded, root Created, Reminder and other valid candidates retain their independent semantic roles; no candidate becomes a synthetic Next Follow-up.
- Home card next-action display and detail Reminder/Next-action summaries remain separate display selectors; their nearest-time/all-exact-ties rules do not replace or rewrite the global subject comparator.
- Activity Timeline remains completed-real-activity-only; overdue uncompleted actions remain in the separate Next Actions projection. A UI restyle must not transfer records between these projections.
- Home and Android widget continue to use the same canonical comparator and injected time context.

Additional mandatory tests in tracked_subject_home_nearest_now_test.dart and relevant projection suites:
1. Reordering the same child-event input list (or changing its visual grouping) leaves each subject's canonical sort distance and the final subject order unchanged.
2. An overdue open child action's Planned timestamp remains an independent valid candidate for the global subject sort while its Actual remains null; it is not treated as a completed activity or Next Follow-up.
3. Completed child Actual remains a valid independent sort candidate while original Planned is preserved.
4. Changing visual section/card order, colors, elevation, or menu placement cannot alter the comparator; tests must exercise the domain comparator/projection rather than snapshot-only styling.
5. The existing past/future proximity, all timestamp candidates, date-only, IANA/DST, medication timing, stable-ID tie-break and Home/widget parity tests remain intact.

Do not weaken or delete existing sorting assertions to accommodate the visual redesign. A change to product ordering requires a separate explicit owner decision and corresponding domain, projection, widget and regression-test updates.


## 12. Completed activity + optional next action — sorting non-regression (2027-01-01)

The shared «ثبت مورد جدید» form may save a completed activity together with an optional, independent pending next action. This is a paired user experience, **not a combined domain event** and not a new sorting rule.

Mandatory invariants:
- The completed activity's Actual timestamp and the next action's Planned timestamp remain separate valid semantic candidates under the existing global minimum-absolute-distance comparator.
- The new action must not overwrite the completed activity's Actual time, and the completed activity must not become the next action's Planned time.
- The optional next-action reminder remains an independent candidate under the existing contract; it must not be relabeled as Planned, Actual or Next Follow-up.
- Saving the pair must not add a visual/form-order priority, synthetic root timestamp, synthetic follow-up, or duplicate candidate/card.
- Activity Timeline membership and Next Actions membership remain lifecycle projections; neither presentation section order nor the visual grouping of the pair may affect global subject ordering.
- Home and Android widget continue to consume the same canonical comparator and injected clock.

Additional required tests in `test/features/timeline/domain/tracked_subject_home_nearest_now_test.dart` and the relevant shared-entry/persistence/projection suites:
1. A root with a completed child activity (Actual near now) and a separate pending child action (Planned independently near now) contributes both timestamps independently; the minimum valid distance wins regardless of child input/presentation order.
2. Removing or moving the completed activity's Actual timestamp changes only that candidate; it does not mutate the next action's Planned timestamp or identity.
3. Removing or moving the next action's Planned timestamp changes only that candidate; it does not mutate the completed activity's Actual timestamp or identity.
4. The completed activity is projected only to Activity Timeline; the pending action is projected only to Next Actions, including after the action becomes overdue.
5. Adding an optional reminder to the next action leaves both activity Actual and action Planned values unchanged; reminder remains an independent candidate.
6. Atomic pair-save/retry produces exactly one activity and one action, with stable distinct IDs and no duplicated sorting candidates.
7. Reversing child-event input order and changing visual section/card order leaves canonical sort distance and final subject order unchanged.
8. Existing date-only, timezone/DST, medication timing, stable-ID tie-break and Home/widget parity assertions remain unchanged and passing.

Do not replace, weaken or delete the existing nearest-now tests. This addition extends the regression matrix; it does not change the approved comparator.
