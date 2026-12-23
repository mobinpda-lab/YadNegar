package com.mobinpda.lab.yadnegar

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.ParsePosition
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class YadNegarWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, it) }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        val prefs = context.getSharedPreferences(YadNegarWidgetConfigureActivity.PREFS, Context.MODE_PRIVATE)
        val editor = prefs.edit()
        appWidgetIds.forEach { widgetId ->
            editor.remove("time_filter_$widgetId")
            editor.remove("project_filter_$widgetId")
            editor.remove("category_filter_$widgetId")
            editor.remove("tag_filter_$widgetId")
            editor.remove("item_count_$widgetId")
            editor.remove("render_tasks_$widgetId")
        }
        editor.apply()
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, YadNegarWidgetProvider::class.java))
            ids.forEach { update(context, it) }
        }

        fun update(context: Context, widgetId: Int) {
            val manager = AppWidgetManager.getInstance(context)
            val views = RemoteViews(context.packageName, R.layout.yadnegar_widget)
            val prefs = context.getSharedPreferences(YadNegarWidgetConfigureActivity.PREFS, Context.MODE_PRIVATE)
            val mode = prefs.getString("time_filter_$widgetId", "week")
            var projectId = prefs.getString("project_filter_$widgetId", "").orEmpty()
            var categoryId = prefs.getString("category_filter_$widgetId", "").orEmpty()
            var tagId = prefs.getString("tag_filter_$widgetId", "").orEmpty()
            val count = prefs.getInt("item_count_$widgetId", 6).coerceIn(3, 15)
            val label = when (mode) {
                "week" -> "۷ روز آینده"
                "all" -> "همه کارها"
                else -> "امروز"
            }
            views.setTextViewText(R.id.widget_header, label)

            val projectionRaw = context.getSharedPreferences(MainActivity.PROJECTION_PREFS, Context.MODE_PRIVATE)
                .getString(MainActivity.PROJECTION_JSON, null)
            val tasks = mutableListOf<WidgetTask>()
            if (!projectionRaw.isNullOrBlank()) {
                runCatching {
                    val projection = JSONObject(projectionRaw)
                    val validFilters = resolveTaxonomyFilters(
                        projection,
                        projectId,
                        categoryId,
                        tagId,
                    )
                    if (
                        validFilters.projectId != projectId ||
                        validFilters.categoryId != categoryId ||
                        validFilters.tagId != tagId
                    ) {
                        // A deleted taxonomy entry must not leave a stale native
                        // widget filter that hides every otherwise valid task.
                        prefs.edit()
                            .putString("project_filter_$widgetId", validFilters.projectId)
                            .putString("category_filter_$widgetId", validFilters.categoryId)
                            .putString("tag_filter_$widgetId", validFilters.tagId)
                            .apply()
                        projectId = validFilters.projectId
                        categoryId = validFilters.categoryId
                        tagId = validFilters.tagId
                    }
                    val items = projection.optJSONArray("items") ?: return@runCatching
                    for (index in 0 until items.length()) {
                        val item = items.optJSONObject(index) ?: continue
                        if (!matchesTime(item, mode)) continue
                        if (!matchesTaxonomy(item, projectId, categoryId, tagId)) continue
                        val id = item.optString("id").trim()
                        val text = item.optString("text").trim()
                        val rawDate = canonicalHomeDate(item)
                        val whenText = parseIsoDate(rawDate)?.let {
                            formatPersianDateTime(it, canonicalHomeDateHasTime(item))
                        }.orEmpty()
                        val lastActionText = item.optString("lastActionText").trim()
                        val elapsedText = parseIsoDate(item.optString("lastActionAt"))
                            ?.let { formatRelativeAgo(it, item.optBoolean("lastActionAtHasTime", true)) }
                            .orEmpty()
                        if (id.isNotEmpty() && text.isNotEmpty()) {
                            tasks.add(WidgetTask(id, text, whenText, lastActionText, elapsedText))
                        }
                        if (tasks.size >= count) break
                    }
                }
            }

            val renderRows = JSONArray()
            tasks.forEach { task ->
                renderRows.put(
                    JSONObject()
                        .put("id", task.id)
                        .put("text", task.text)
                        .put("whenText", task.whenText)
                        .put("lastActionText", task.lastActionText)
                        .put("elapsedText", task.elapsedText),
                )
            }
            prefs.edit().putString("render_tasks_$widgetId", renderRows.toString()).apply()

            val serviceIntent = Intent(context, YadNegarWidgetRemoteViewsService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                data = Uri.parse("yadnegar://widget/$widgetId/tasks")
            }
            views.setRemoteAdapter(R.id.widget_tasks, serviceIntent)
            views.setEmptyView(R.id.widget_tasks, R.id.widget_empty)

            val taskTemplate = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            views.setPendingIntentTemplate(
                R.id.widget_tasks,
                PendingIntent.getActivity(
                    context,
                    widgetId + 10000,
                    taskTemplate,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
                ),
            )

            if (tasks.isEmpty()) {
                views.setViewVisibility(R.id.widget_tasks, View.GONE)
                views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
                views.setTextViewText(R.id.widget_empty, "کاری برای $label نیست")
            } else {
                views.setViewVisibility(R.id.widget_tasks, View.VISIBLE)
                views.setViewVisibility(R.id.widget_empty, View.GONE)
            }

            val openApp = Intent(context, MainActivity::class.java)
            val openIntent = PendingIntent.getActivity(
                    context,
                    widgetId,
                    openApp,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
            views.setOnClickPendingIntent(R.id.widget_open, openIntent)
            views.setOnClickPendingIntent(R.id.widget_header, openIntent)
            manager.updateAppWidget(widgetId, views)
            manager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_tasks)
        }

        private fun canonicalHomeDate(item: JSONObject): String {
            // New projections carry the exact canonical Home date. The fallback
            // keeps previously persisted projections readable during upgrade.
            return item.optString("homeDate").ifBlank {
                item.optString("nextActionAt").ifBlank {
                    item.optString("timelineAt")
                }
            }
        }

        private fun canonicalHomeDateHasTime(item: JSONObject): Boolean {
            if (item.optString("homeDate").isNotBlank()) {
                return item.optBoolean("homeDateHasTime", true)
            }
            if (item.optString("nextActionAt").isNotBlank()) {
                return item.optBoolean("nextActionAtHasTime", true)
            }
            return item.optBoolean("timelineAtHasTime", true)
        }

        /**
         * Resolve persisted widget filters against the current taxonomy snapshot.
         * Empty IDs mean "all"; deleted IDs are cleared so stale filters cannot
         * hide every item after a project/category/tag is removed.
         */
        internal fun resolveTaxonomyFilters(
            projection: JSONObject,
            projectId: String,
            categoryId: String,
            tagId: String,
        ): TaxonomyFilters {
            fun validIds(key: String): Set<String> {
                val values = projection.optJSONArray(key) ?: return emptySet()
                return buildSet {
                    for (index in 0 until values.length()) {
                        val id = values.optJSONObject(index)?.optString("id")?.trim().orEmpty()
                        if (id.isNotEmpty()) add(id)
                    }
                }
            }

            return resolveTaxonomyFilters(
                validProjects = validIds("projects"),
                validCategories = validIds("categories"),
                validTags = validIds("tags"),
                projectId = projectId,
                categoryId = categoryId,
                tagId = tagId,
            )
        }

        /**
         * Pure filter reconciliation. Keeping this rule independent of Android's
         * org.json implementation makes the behavior directly unit-testable on the JVM.
         */
        internal fun resolveTaxonomyFilters(
            validProjects: Set<String>,
            validCategories: Set<String>,
            validTags: Set<String>,
            projectId: String,
            categoryId: String,
            tagId: String,
        ): TaxonomyFilters = TaxonomyFilters(
            projectId = projectId.takeIf { it.isEmpty() || it in validProjects }.orEmpty(),
            categoryId = categoryId.takeIf { it.isEmpty() || it in validCategories }.orEmpty(),
            tagId = tagId.takeIf { it.isEmpty() || it in validTags }.orEmpty(),
        )

        internal data class TaxonomyFilters(
            val projectId: String,
            val categoryId: String,
            val tagId: String,
        )

        private fun matchesTaxonomy(item: JSONObject, projectId: String, categoryId: String, tagId: String): Boolean {
            val tags = item.optJSONArray("tagIds")
            val tagIds = buildList {
                if (tags != null) {
                    for (index in 0 until tags.length()) add(tags.optString(index))
                }
            }
            return matchesTaxonomy(
                item.optString("projectId"),
                item.optString("categoryId"),
                tagIds,
                projectId,
                categoryId,
                tagId,
            )
        }

        /** Pure taxonomy rule so project/category/tag combinations are testable. */
        internal fun matchesTaxonomy(
            itemProjectId: String,
            itemCategoryId: String,
            itemTagIds: Collection<String>,
            projectId: String,
            categoryId: String,
            tagId: String,
        ): Boolean {
            if (projectId.isNotEmpty() && itemProjectId != projectId) return false
            if (categoryId.isNotEmpty() && itemCategoryId != categoryId) return false
            if (tagId.isNotEmpty() && tagId !in itemTagIds) return false
            return true
        }

        private fun matchesTime(item: JSONObject, mode: String?): Boolean =
            matchesTime(canonicalHomeDate(item), mode)

        /**
         * Shared, deterministic date-filter rule used by the widget and its
         * local unit tests. The seven-day window is a rolling interval from
         * the current device-local instant, not a calendar-week boundary.
         */
        internal fun matchesTime(
            rawDate: String,
            mode: String?,
            now: Calendar = Calendar.getInstance(),
        ): Boolean {
            if (mode == "all") return true
            val instant = parseIsoDate(rawDate) ?: return false
            val target = Calendar.getInstance(now.timeZone).apply { time = instant }
            val today = now.clone() as Calendar
            if (mode == "today") {
                return target.get(Calendar.ERA) == today.get(Calendar.ERA) &&
                    target.get(Calendar.YEAR) == today.get(Calendar.YEAR) &&
                    target.get(Calendar.DAY_OF_YEAR) == today.get(Calendar.DAY_OF_YEAR)
            }
            val firstInstant = today.clone() as Calendar
            val lastInstant = firstInstant.clone() as Calendar
            lastInstant.add(Calendar.DAY_OF_YEAR, 7)
            return !target.before(firstInstant) && target.before(lastInstant)
        }

        internal fun parseIsoDate(raw: String): Date? {
            if (raw.isBlank()) return null
            if (Regex("^\\d{4}-\\d{2}-\\d{2}$").matches(raw)) {
                return runCatching {
                    val formatter = SimpleDateFormat("yyyy-MM-dd", Locale.US).apply {
                        isLenient = false
                        timeZone = TimeZone.getDefault()
                    }
                    val position = ParsePosition(0)
                    val value = formatter.parse(raw, position)
                    if (value != null && position.index == raw.length) value else null
                }.getOrNull()
            }
            val withMillisPrecision = raw.replace(Regex("\\.(\\d{1,6})")) { match ->
                "." + match.groupValues[1].padEnd(3, '0').take(3)
            }
            val normalized = withMillisPrecision.replace(Regex("([+-]\\d{2}):(\\d{2})$"), "$1$2")
            val hasExplicitZone = normalized.endsWith("Z") ||
                Regex("[+-]\\d{4}$").containsMatchIn(normalized)
            val patterns = if (hasExplicitZone) {
                listOf(
                    "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'",
                    "yyyy-MM-dd'T'HH:mm:ss'Z'",
                    "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
                    "yyyy-MM-dd'T'HH:mm:ssZ",
                )
            } else {
                listOf(
                    "yyyy-MM-dd'T'HH:mm:ss.SSS",
                    "yyyy-MM-dd'T'HH:mm:ss",
                )
            }
            for (pattern in patterns) {
                val parsed = runCatching {
                    val formatter = SimpleDateFormat(pattern, Locale.US).apply {
                        isLenient = false
                        timeZone = if (hasExplicitZone) TimeZone.getTimeZone("UTC") else TimeZone.getDefault()
                    }
                    val position = ParsePosition(0)
                    val value = formatter.parse(normalized, position)
                    if (value != null && position.index == normalized.length) value else null
                }.getOrNull()
                if (parsed != null) return parsed
            }
            return null
        }

        internal fun formatRelativeAgo(
            date: Date,
            hasTime: Boolean,
            now: Calendar = Calendar.getInstance(),
        ): String {
            val then = Calendar.getInstance(now.timeZone, Locale.US).apply { time = date }
            val days = if (hasTime) {
                val difference = now.timeInMillis - date.time
                if (difference < 0) return "آینده"
                (difference / 86_400_000L).toInt()
            } else {
                // A local calendar day is not always 24 hours: DST transitions
                // create 23-hour and 25-hour days. Compare date ordinals in UTC
                // after extracting each device-local year/month/day instead.
                val todayOrdinal = localCalendarDayOrdinal(now)
                val thenOrdinal = localCalendarDayOrdinal(then)
                val difference = todayOrdinal - thenOrdinal
                if (difference < 0) return "آینده"
                difference.toInt()
            }
            val label = when {
                days == 0 -> "امروز"
                days == 1 -> "دیروز"
                else -> "${days} روز قبل"
            }
            return toPersianDigits(label)
        }

        private fun localCalendarDayOrdinal(calendar: Calendar): Long {
            val utc = Calendar.getInstance(TimeZone.getTimeZone("UTC"), Locale.US).apply {
                clear()
                set(
                    calendar.get(Calendar.YEAR),
                    calendar.get(Calendar.MONTH),
                    calendar.get(Calendar.DAY_OF_MONTH),
                )
            }
            return utc.timeInMillis / 86_400_000L
        }

        internal fun formatPersianDateTime(date: Date, hasTime: Boolean): String {
            val calendar = Calendar.getInstance().apply { time = date }
            val (jy, jm, jd) = gregorianToJalali(
                calendar.get(Calendar.YEAR),
                calendar.get(Calendar.MONTH) + 1,
                calendar.get(Calendar.DAY_OF_MONTH),
            )
            val months = arrayOf(
                "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
                "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند",
            )
            val weekday = when (calendar.get(Calendar.DAY_OF_WEEK)) {
                Calendar.SATURDAY -> "شنبه"
                Calendar.SUNDAY -> "یکشنبه"
                Calendar.MONDAY -> "دوشنبه"
                Calendar.TUESDAY -> "سه‌شنبه"
                Calendar.WEDNESDAY -> "چهارشنبه"
                Calendar.THURSDAY -> "پنجشنبه"
                else -> "جمعه"
            }
            val dateText = "$weekday $jd ${months[jm - 1]} $jy"
            if (!hasTime) return toPersianDigits(dateText)
            val hour = calendar.get(Calendar.HOUR_OF_DAY).toString().padStart(2, '0')
            val minute = calendar.get(Calendar.MINUTE).toString().padStart(2, '0')
            return toPersianDigits("$dateText _ $hour:$minute")
        }

        private fun gregorianToJalali(gyInput: Int, gm: Int, gd: Int): Triple<Int, Int, Int> {
            val gy = gyInput - 1600
            val gdm = intArrayOf(0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334)
            var days = 365 * gy + (gy + 3) / 4 - (gy + 99) / 100 + (gy + 399) / 400
            days += gdm[gm - 1] + gd - 1
            if (gm > 2 && ((gyInput % 4 == 0 && gyInput % 100 != 0) || gyInput % 400 == 0)) days += 1

            var jDays = days - 79
            val jNp = jDays / 12053
            jDays %= 12053
            var jy = 979 + 33 * jNp + 4 * (jDays / 1461)
            jDays %= 1461
            if (jDays >= 366) {
                jy += (jDays - 1) / 365
                jDays = (jDays - 1) % 365
            }
            val jm: Int
            val jd: Int
            if (jDays < 186) {
                jm = 1 + jDays / 31
                jd = 1 + jDays % 31
            } else {
                jm = 7 + (jDays - 186) / 30
                jd = 1 + (jDays - 186) % 30
            }
            return Triple(jy, jm, jd)
        }

        private fun toPersianDigits(value: String): String {
            val latin = "0123456789"
            val persian = "۰۱۲۳۴۵۶۷۸۹"
            return value.map { digit ->
                val index = latin.indexOf(digit)
                if (index >= 0) persian[index] else digit
            }.joinToString("")
        }

        private data class WidgetTask(
            val id: String,
            val text: String,
            val whenText: String,
            val lastActionText: String,
            val elapsedText: String,
        )
    }
}
