package com.mobinpda.lab.yadnegar

import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Test

class YadNegarWidgetProviderTest {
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
            assertEquals("دوشنبه ۳۰ آذر ۱۴۰۵", YadNegarWidgetProvider.formatPersianDateTime(parsed!!, false))
        } finally {
            TimeZone.setDefault(previous)
        }
    }
    @Test
    fun dateOnlyRelativeAgeUsesCalendarDaysAcrossSpringForward() {
        val zone = TimeZone.getTimeZone("Europe/Berlin")
        val previous = TimeZone.getDefault()
        try {
            TimeZone.setDefault(zone)
            val yesterday = Calendar.getInstance(zone, Locale.US).apply {
                clear()
                set(2026, Calendar.MARCH, 28, 12, 0, 0)
            }.time
            val now = Calendar.getInstance(zone, Locale.US).apply {
                clear()
                set(2026, Calendar.MARCH, 29, 12, 0, 0)
            }
            assertEquals(
                "دیروز",
                YadNegarWidgetProvider.formatRelativeAgo(yesterday, false, now),
            )
        } finally {
            TimeZone.setDefault(previous)
        }
    }

    @Test
    fun dateOnlyRelativeAgeUsesCalendarDaysAcrossFallBack() {
        val zone = TimeZone.getTimeZone("Europe/Berlin")
        val previous = TimeZone.getDefault()
        try {
            TimeZone.setDefault(zone)
            val yesterday = Calendar.getInstance(zone, Locale.US).apply {
                clear()
                set(2026, Calendar.OCTOBER, 24, 12, 0, 0)
            }.time
            val now = Calendar.getInstance(zone, Locale.US).apply {
                clear()
                set(2026, Calendar.OCTOBER, 25, 12, 0, 0)
            }
            assertEquals(
                "دیروز",
                YadNegarWidgetProvider.formatRelativeAgo(yesterday, false, now),
            )
        } finally {
            TimeZone.setDefault(previous)
        }
    }

}
