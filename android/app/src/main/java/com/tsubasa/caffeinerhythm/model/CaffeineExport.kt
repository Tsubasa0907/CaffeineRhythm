package com.tsubasa.caffeinerhythm.model

import java.time.Instant
import java.util.Locale

object CaffeineExport {
    fun csv(records: List<CaffeineIntake>): String {
        val rows = records
            .sortedByDescending { it.takenAtEpochMillis }
            .map { intake ->
                listOf(
                    Instant.ofEpochMilli(intake.takenAtEpochMillis).toString(),
                    intake.name,
                    String.format(Locale.ROOT, "%.2f", intake.caffeineMg),
                    intake.volumeMl?.let { String.format(Locale.ROOT, "%.2f", it) }.orEmpty(),
                ).joinToString(",", transform = ::escape)
            }
        return buildString {
            append('\uFEFF')
            append("taken_at,name,caffeine_mg,volume_ml\n")
            if (rows.isNotEmpty()) {
                append(rows.joinToString("\n"))
                append('\n')
            }
        }
    }

    private fun escape(value: String): String {
        val escaped = value.replace("\"", "\"\"")
        return if (value.any { it == ',' || it == '\"' || it == '\n' || it == '\r' }) {
            "\"$escaped\""
        } else {
            escaped
        }
    }
}
