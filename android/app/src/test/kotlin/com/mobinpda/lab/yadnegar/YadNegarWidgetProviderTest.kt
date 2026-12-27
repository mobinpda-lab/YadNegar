package com.mobinpda.lab.yadnegar

import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Test

class YadNegarWidgetProviderTest {
    @Test
    fun legacyProjectionReusesCachedWidgetLabelsUntilCanonicalProjectionArrives() {
        val cached = YadNegarWidgetProvider.parseCachedRenderLabels(
            """[{"id":"subject-1","whenText":"۲۷ آذر","lastActionText":"تماس گرفتم","elapsedText":"دیروز"}]""",
        )
        val oldProjection = org.json.JSONObject("""{"id":"subject-1"}""")
        val labels = cached.getValue("subject-1")

        assertEquals(
            "۲۷ آذر",
            YadNegarWidgetProvider.resolveProjectedLabel(
                oldProjection,
                "homeDateText",
                labels.whenText,
            ),
        )
        assertEquals(
            "دیروز",
            YadNegarWidgetProvider.resolveProjectedLabel(
                oldProjection,
                "lastActionElapsedText",
                labels.elapsedText,
            ),
        )
        assertEquals(
            "تماس گرفتم",
            YadNegarWidgetProvider.resolveProjectedLabel(
                oldProjection,
                "lastActionText",
                labels.lastActionText,
            ),
        )
    }

    @Test
    fun canonicalProjectionLabelsOverrideCachedLabelsIncludingIntentionalEmptyValues() {
        val cached = YadNegarWidgetProvider.parseCachedRenderLabels(
            """[{"id":"subject-1","whenText":"تاریخ قدیمی","elapsedText":"دیروز"}]""",
        ).getValue("subject-1")
        val projection = org.json.JSONObject(
            """{"homeDateText":"۲۸ آذر","lastActionElapsedText":""}""",
        )

        assertEquals(
            "۲۸ آذر",
            YadNegarWidgetProvider.resolveProjectedLabel(
                projection,
                "homeDateText",
                cached.whenText,
            ),
        )
        assertEquals(
            "",
            YadNegarWidgetProvider.resolveProjectedLabel(
                projection,
                "lastActionElapsedText",
                cached.elapsedText,
            ),
        )
    }

    @Test
    fun localIsoWithoutZoneIsInterpretedAsDeviceWallTime() {
        val previous = TimeZone.getDefault()
        try {
            TimeZone.setDefault(TimeZone.getTimeZone("Asia/Tehran"))
            val parsed = YadNegarWidgetProvider.parseIsoDate("2026-12-19T14:35:12.123456")
            assertNotNull(parsed)
            val calendar = Calendar.getInstance(TimeZone.getTimeZone("Asia/Tehran"), Locale.US)
                .apply { time = parsed!! }
            assertEquals(2026, calendar.get(Calendar.YEAR))
            assertEquals(Calendar.DECEMBER, calendar.get(Calendar.MONTH))
            assertEquals(19, calendar.get(Calendar.DAY_OF_MONTH))
            assertEquals(14, calendar.get(Calendar.HOUR_OF_DAY))
            assertEquals(35, calendar.get(Calendar.MINUTE))
            assertEquals(12, calendar.get(Calendar.SECOND))
            assertEquals(123, calendar.get(Calendar.MILLISECOND))
        } finally {
            TimeZone.setDefault(previous)
        }
    }

    @Test
    fun explicitUtcAndOffsetRepresentTheSameInstant() {
        val utc = YadNegarWidgetProvider.parseIsoDate("2026-12-19T14:35:12.123456Z")
        val offset = YadNegarWidgetProvider.parseIsoDate("2026-12-19T18:05:12.123456+03:30")
        assertNotNull(utc)
        assertNotNull(offset)
        assertEquals(utc!!.time, offset!!.time)
        assertEquals(123, utc.time % 1000)
    }

    @Test
    fun dateOnlyProjectionUsesLocalCalendarDateWithoutSyntheticClock() {
        val previous = TimeZone.getDefault()
        try {
            TimeZone.setDefault(TimeZone.getTimeZone("Asia/Tehran"))
            val parsed = YadNegarWidgetProvider.parseIsoDate("2026-12-21")
            assertNotNull(parsed)
            val calendar = Calendar.getInstance(TimeZone.getTimeZone("Asia/Tehran"), Locale.US)
                .apply { time = parsed!! }
            assertEquals(2026, calendar.get(Calendar.YEAR))
            assertEquals(Calendar.DECEMBER, calendar.get(Calendar.MONTH))
            assertEquals(21, calendar.get(Calendar.DAY_OF_MONTH))
        } finally {
            TimeZone.setDefault(previous)
        }
    }

}
