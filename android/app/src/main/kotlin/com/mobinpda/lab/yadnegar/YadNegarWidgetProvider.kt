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
                    val cachedLabels = parseCachedRenderLabels(
                        prefs.getString("render_tasks_$widgetId", null),
                    )
                    val items = projection.optJSONArray("items") ?: return@runCatching
                    for (index in 0 until items.length()) {
                        val item = items.optJSONObject(index) ?: continue
                        if (!matchesTime(item, mode)) continue
                        if (!matchesTaxonomy(item, projectId, categoryId, tagId)) continue
                        val id = item.optString("id").trim()
                        val text = item.optString("text").trim()
                        val cached = cachedLabels[id]
                        val whenText = resolveProjectedLabel(
                            item,
                            "homeDateText",
                            cached?.whenText.orEmpty(),
                        )
                        val lastActionText = resolveProjectedLabel(
                            item,
                            "lastActionText",
                            cached?.lastActionText.orEmpty(),
                        )
                        val elapsedText = resolveProjectedLabel(
                            item,
                            "lastActionElapsedText",
                            cached?.elapsedText.orEmpty(),
                        )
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

        internal data class CachedRenderLabels(
            val whenText: String,
            val lastActionText: String,
            val elapsedText: String,
        )

        /**
         * Older persisted widget projections predate canonical presentation labels.
         * Reuse their last rendered strings until Flutter writes a new projection.
         * A present-but-empty canonical field is intentional and must not revive stale text.
         */
        internal fun resolveProjectedLabel(
            item: JSONObject,
            key: String,
            cachedValue: String,
        ): String = if (item.has(key)) item.optString(key).trim() else cachedValue.trim()

        internal fun parseCachedRenderLabels(raw: String?): Map<String, CachedRenderLabels> {
            if (raw.isNullOrBlank()) return emptyMap()
            return runCatching {
                val rows = JSONArray(raw)
                buildMap {
                    for (index in 0 until rows.length()) {
                        val row = rows.optJSONObject(index) ?: continue
                        val id = row.optString("id").trim()
                        if (id.isEmpty()) continue
                        put(
                            id,
                            CachedRenderLabels(
                                whenText = row.optString("whenText").trim(),
                                lastActionText = row.optString("lastActionText").trim(),
                                elapsedText = row.optString("elapsedText").trim(),
                            ),
                        )
                    }
                }
            }.getOrDefault(emptyMap())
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

        private data class WidgetTask(
            val id: String,
            val text: String,
            val whenText: String,
            val lastActionText: String,
            val elapsedText: String,
        )
    }
}
