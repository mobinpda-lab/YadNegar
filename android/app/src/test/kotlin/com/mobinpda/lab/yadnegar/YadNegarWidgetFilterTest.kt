package com.mobinpda.lab.yadnegar

import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class YadNegarWidgetFilterTest {
    @Test
    fun todayFilterUsesDeviceLocalDayBoundaries() {
        withTehranTimezone {
            val now = tehranCalendar(2026, Calendar.DECEMBER, 19, 12, 0, 0)
            assertTrue(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-19T00:00:00",
                    "today",
                    now,
                ),
            )
            assertTrue(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-19T23:59:59",
                    "today",
                    now,
                ),
            )
            assertFalse(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-20T00:00:00",
                    "today",
                    now,
                ),
            )
        }
    }

    @Test
    fun weekFilterIncludesSaturdayThroughFridayAndExcludesNextSaturday() {
        withTehranTimezone {
            val now = tehranCalendar(2026, Calendar.DECEMBER, 23, 12, 0, 0)
            assertTrue(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-19T00:00:00",
                    "week",
                    now,
                ),
            )
            assertTrue(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-25T23:59:59",
                    "week",
                    now,
                ),
            )
            assertFalse(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-26T00:00:00",
                    "week",
                    now,
                ),
            )
            assertFalse(
                YadNegarWidgetProvider.matchesTime(
                    "2026-12-18T23:59:59",
                    "week",
                    now,
                ),
            )
        }
    }

    @Test
    fun allFilterKeepsUndatedItemsAndInvalidDatedItemsAreExcludedFromToday() {
        val now = Calendar.getInstance()
        assertTrue(YadNegarWidgetProvider.matchesTime("", "all", now))
        assertFalse(YadNegarWidgetProvider.matchesTime("not-a-date", "today", now))
    }

    @Test
    fun taxonomyFiltersCombineProjectCategoryAndTagWithoutCrossMatches() {
        val itemTags = listOf("tag-a", "tag-b")
        assertTrue(
            YadNegarWidgetProvider.matchesTaxonomy(
                "project-a",
                "category-a",
                itemTags,
                "project-a",
                "category-a",
                "tag-b",
            ),
        )
        assertFalse(
            YadNegarWidgetProvider.matchesTaxonomy(
                "project-a",
                "category-a",
                itemTags,
                "project-b",
                "category-a",
                "tag-b",
            ),
        )
        assertFalse(
            YadNegarWidgetProvider.matchesTaxonomy(
                "project-a",
                "category-a",
                itemTags,
                "project-a",
                "category-b",
                "tag-b",
            ),
        )
        assertFalse(
            YadNegarWidgetProvider.matchesTaxonomy(
                "project-a",
                "category-a",
                itemTags,
                "project-a",
                "category-a",
                "tag-missing",
            ),
        )
        assertTrue(
            YadNegarWidgetProvider.matchesTaxonomy(
                "project-a",
                "category-a",
                itemTags,
                "",
                "",
                "",
            ),
        )
    }

    @Test
    fun deletedTaxonomyFiltersFallBackToAllWhileExistingSelectionsRemain() {
        val projection = org.json.JSONObject()
            .put(
                "projects",
                org.json.JSONArray().put(org.json.JSONObject().put("id", "project-live")),
            )
            .put(
                "categories",
                org.json.JSONArray().put(org.json.JSONObject().put("id", "category-live")),
            )
            .put(
                "tags",
                org.json.JSONArray().put(org.json.JSONObject().put("id", "tag-live")),
            )

        val resolved = YadNegarWidgetProvider.resolveTaxonomyFilters(
            projection,
            projectId = "project-deleted",
            categoryId = "category-live",
            tagId = "tag-deleted",
        )

        assertTrue(resolved.projectId.isEmpty())
        assertTrue(resolved.categoryId == "category-live")
        assertTrue(resolved.tagId.isEmpty())
    }

    @Test
    fun validTaxonomyFiltersAndExplicitAllSelectionsArePreserved() {
        val projection = org.json.JSONObject()
            .put(
                "projects",
                org.json.JSONArray().put(org.json.JSONObject().put("id", "project-live")),
            )
            .put("categories", org.json.JSONArray())
            .put("tags", org.json.JSONArray())

        val resolved = YadNegarWidgetProvider.resolveTaxonomyFilters(
            projection,
            projectId = "project-live",
            categoryId = "",
            tagId = "",
        )

        assertTrue(resolved.projectId == "project-live")
        assertTrue(resolved.categoryId.isEmpty())
        assertTrue(resolved.tagId.isEmpty())
    }

    @Test
    fun missingTaxonomySnapshotClearsStaleSelectionsInsteadOfKeepingDeadFilters() {
        val resolved = YadNegarWidgetProvider.resolveTaxonomyFilters(
            org.json.JSONObject(),
            projectId = "deleted-project",
            categoryId = "deleted-category",
            tagId = "deleted-tag",
        )

        assertTrue(resolved.projectId.isEmpty())
        assertTrue(resolved.categoryId.isEmpty())
        assertTrue(resolved.tagId.isEmpty())
    }

    private fun tehranCalendar(
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int,
    ): Calendar = Calendar.getInstance(TimeZone.getTimeZone("Asia/Tehran"), Locale.US).apply {
        set(year, month, day, hour, minute, second)
        set(Calendar.MILLISECOND, 0)
        firstDayOfWeek = Calendar.SATURDAY
    }

    private fun withTehranTimezone(block: () -> Unit) {
        val previous = TimeZone.getDefault()
        try {
            TimeZone.setDefault(TimeZone.getTimeZone("Asia/Tehran"))
            block()
        } finally {
            TimeZone.setDefault(previous)
        }
    }
}
