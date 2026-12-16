package com.tsubasa.caffeinerhythm.ui

import android.app.TimePickerDialog
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.annotation.StringRes
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatDelegate
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.KeyboardArrowRight
import androidx.compose.material.icons.filled.List
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.core.os.LocaleListCompat
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.tsubasa.caffeinerhythm.R
import com.tsubasa.caffeinerhythm.data.AppTheme
import com.tsubasa.caffeinerhythm.data.CaffeineStore
import com.tsubasa.caffeinerhythm.data.DrinkCatalog
import com.tsubasa.caffeinerhythm.data.DrinkPickerKeys
import com.tsubasa.caffeinerhythm.data.DrinkMarket
import com.tsubasa.caffeinerhythm.data.LocalizationPreference
import com.tsubasa.caffeinerhythm.model.CaffeineEngine
import com.tsubasa.caffeinerhythm.model.CaffeineExport
import com.tsubasa.caffeinerhythm.model.CaffeineEstimate
import com.tsubasa.caffeinerhythm.model.CaffeineIntake
import com.tsubasa.caffeinerhythm.model.CaffeineProfile
import com.tsubasa.caffeinerhythm.model.CaffeineTrendEngine
import com.tsubasa.caffeinerhythm.model.CaffeineTrendSummary
import com.tsubasa.caffeinerhythm.model.DailyStatus
import com.tsubasa.caffeinerhythm.model.DrinkPreset
import com.tsubasa.caffeinerhythm.model.IntakeTimeBand
import com.tsubasa.caffeinerhythm.model.ReproductiveStatus
import com.tsubasa.caffeinerhythm.model.SmokingLevel
import com.tsubasa.caffeinerhythm.model.TrendPeriod
import com.tsubasa.caffeinerhythm.ui.theme.LocalCaffeinePalette
import com.tsubasa.caffeinerhythm.ui.theme.palette
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.util.Locale
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.roundToInt

private enum class MainTab(@StringRes val title: Int) {
    TODAY(R.string.tab_today), TRENDS(R.string.tab_trends), HISTORY(R.string.tab_history), PROFILE(R.string.tab_profile)
}

@Composable
fun CaffeineRhythmApp(store: CaffeineStore) {
    LaunchedEffect(store) {
        store.refreshCalculations()
        while (true) {
            delay(60_000)
            store.refreshCalculations()
        }
    }
    var tab by remember { mutableStateOf(MainTab.TODAY) }
    Scaffold(
        modifier = Modifier.fillMaxSize(),
        containerColor = LocalCaffeinePalette.current.canvas,
        contentWindowInsets = WindowInsets.safeDrawing,
        bottomBar = {
            NavigationBar(containerColor = LocalCaffeinePalette.current.surface) {
                MainTab.entries.forEach { item ->
                    NavigationBarItem(
                        modifier = Modifier.testTag("tab.${item.name.lowercase()}"),
                        selected = tab == item,
                        onClick = { tab = item },
                        icon = {
                            Icon(
                                when (item) {
                                    MainTab.TODAY -> Icons.Default.Favorite
                                    MainTab.TRENDS -> Icons.Default.DateRange
                                    MainTab.HISTORY -> Icons.Default.List
                                    MainTab.PROFILE -> Icons.Default.Person
                                },
                                contentDescription = null,
                            )
                        },
                        label = { Text(stringResource(item.title)) },
                    )
                }
            }
        },
    ) { padding ->
        when (tab) {
            MainTab.TODAY -> TodayScreen(
                store,
                Modifier.padding(padding),
                onProfile = { tab = MainTab.PROFILE },
            )
            MainTab.TRENDS -> TrendsScreen(store, Modifier.padding(padding))
            MainTab.HISTORY -> HistoryScreen(store, Modifier.padding(padding))
            MainTab.PROFILE -> ProfileScreen(store, Modifier.padding(padding), onDataCleared = { tab = MainTab.TODAY })
        }
    }
}

private data class UiDecision(@StringRes val title: Int, @StringRes val body: Int, val warning: Boolean)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun TodayScreen(
    store: CaffeineStore,
    modifier: Modifier,
    onProfile: () -> Unit,
) {
    var selected by remember { mutableStateOf<DrinkPreset?>(null) }
    var showPicker by remember { mutableStateOf(false) }
    var showWarning by remember { mutableStateOf(false) }
    val now = store.calculationEpochMillis
    val palette = LocalCaffeinePalette.current
    val profile = store.profile
    val limits = CaffeineEngine.referenceLimits(profile)
    val today = store.todayRecords
    val recordedEstimate = CaffeineEngine.estimate(store.records, now, profile)
    val selectedDisplayName = selected?.let { displayName(it) }
    val previewIntakes = selected?.let {
        store.records + CaffeineIntake("preview", it.id, selectedDisplayName.orEmpty(), it.caffeineMg, it.volumeMl, now)
    } ?: store.records
    val bedtime = CaffeineEngine.nextBedtime(profile, now)
    val bedtimeEstimate = CaffeineEngine.estimate(previewIntakes, bedtime, profile)
    val afterTotal = CaffeineEngine.total(today) + (selected?.caffeineMg ?: 0.0)
    val decision = selected?.let { decisionFor(profile, it, afterTotal, limits.dailyMg, limits.singleDoseMg, bedtimeEstimate.slow) }

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = palette.canvas,
        bottomBar = {
            Column(
                Modifier.background(palette.canvas).navigationBarsPadding().padding(horizontal = 20.dp, vertical = 10.dp),
                verticalArrangement = Arrangement.spacedBy(7.dp),
            ) {
                if (selected == null) {
                    PrimaryButton(R.string.choose_drink, Modifier.testTag("today.choose"), onClick = { store.refreshCalculations(); showPicker = true })
                } else {
                    PrimaryButton(R.string.record_drink, Modifier.testTag("today.record"), onClick = {
                        if (decision?.warning == true) showWarning = true
                        else {
                            val drink = selected ?: return@PrimaryButton
                            store.add(drink, localizedName = selectedDisplayName)
                            selected = null
                        }
                    })
                    TextButton(onClick = { selected = null }, modifier = Modifier.fillMaxWidth().height(34.dp)) {
                        Text(stringResource(R.string.decline_drink), color = palette.danger)
                    }
                }
            }
        },
    ) { inner ->
        Column(
            Modifier.padding(inner).verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 12.dp),
            verticalArrangement = Arrangement.spacedBy(13.dp),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text(stringResource(R.string.tab_today), color = palette.inkSoft, fontWeight = FontWeight.Medium)
                    Text(
                        Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault()).toLocalDate().format(DateTimeFormatter.ofLocalizedDate(FormatStyle.MEDIUM)),
                        color = palette.ink,
                        fontWeight = FontWeight.Bold,
                        fontSize = 26.sp,
                    )
                }
                IconButton(
                    onClick = onProfile,
                    modifier = Modifier.size(52.dp).clip(CircleShape).background(palette.surfaceSoft),
                ) { Icon(Icons.Default.Person, contentDescription = stringResource(R.string.tab_profile), tint = palette.ink) }
            }

            SurfaceCard(modifier = Modifier.testTag("today.selection").clickable { store.refreshCalculations(); showPicker = true }, padding = 16.dp) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(Modifier.size(42.dp).clip(CircleShape).background(palette.accentSoft), contentAlignment = Alignment.Center) {
                        Icon(Icons.Default.Favorite, contentDescription = null, tint = palette.accentDark)
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(stringResource(if (selected == null) R.string.choose_first else R.string.prepare_record), color = palette.inkSoft, fontSize = 13.sp)
                        Text(
                            selectedDisplayName ?: stringResource(R.string.choose_drink),
                            color = palette.ink,
                            fontWeight = FontWeight.Bold,
                            fontSize = 18.sp,
                        )
                    }
                    selected?.let { Text(stringResource(R.string.mg_value, it.caffeineMg), modifier = Modifier.testTag("today.selectedDose"), color = palette.accentDark, fontWeight = FontWeight.Bold) }
                    Icon(Icons.Default.KeyboardArrowRight, contentDescription = null, tint = palette.inkSoft)
                }
            }

            if (decision != null) {
                DecisionCard(decision, bedtime, bedtimeEstimate, onCancel = { selected = null })
            }

            CurrentCaffeineCard(
                estimate = recordedEstimate,
                records = store.records,
                now = now,
                bedtime = bedtime,
                profile = profile,
                todayTotal = CaffeineEngine.total(today),
                todayCount = today.size,
            )

            if (selected != null) {
                TimeWindowCard(selected!!, afterTotal, limits.dailyMg, bedtime, profile)
                Text(stringResource(R.string.preview_note), color = palette.inkSoft, fontSize = 12.sp, modifier = Modifier.align(Alignment.CenterHorizontally))
            } else if (today.isEmpty()) {
                Text(stringResource(R.string.empty_preview_note), color = palette.inkSoft, fontSize = 12.sp, modifier = Modifier.align(Alignment.CenterHorizontally))
            }
        }
    }

    if (showPicker) {
        DrinkPickerSheet(store, onDismiss = { showPicker = false }) {
            store.refreshCalculations()
            selected = it
            showPicker = false
        }
    }
    if (showWarning && selected != null && decision != null) {
        AlertDialog(
            onDismissRequest = { showWarning = false },
            icon = { Icon(Icons.Default.Warning, contentDescription = null, tint = palette.danger) },
            title = { Text(stringResource(decision.title)) },
            text = { Text(stringResource(decision.body)) },
            confirmButton = {
                TextButton(onClick = {
                    val drink = selected ?: return@TextButton
                    store.add(drink, localizedName = selectedDisplayName)
                    selected = null
                    showWarning = false
                }) { Text(stringResource(R.string.record_anyway)) }
            },
            dismissButton = {
                TextButton(onClick = { selected = null; showWarning = false }) { Text(stringResource(R.string.decline_drink)) }
            },
        )
    }
}

private fun decisionFor(
    profile: CaffeineProfile,
    drink: DrinkPreset,
    totalAfter: Double,
    dailyLimit: Double,
    singleLimit: Double,
    bedtimeSlow: Double,
): UiDecision = when {
    profile.requiresProfessionalGuidance -> UiDecision(R.string.decision_professional, R.string.decision_professional_body, true)
    totalAfter >= dailyLimit -> UiDecision(R.string.decision_stop, R.string.decision_stop_body, true)
    drink.caffeineMg >= singleLimit -> UiDecision(R.string.decision_high_dose, R.string.decision_high_dose_body, true)
    totalAfter >= dailyLimit * 0.75 -> UiDecision(R.string.decision_small, R.string.decision_small_body, true)
    profile.reproductiveStatus.usesLowerDailyReference -> UiDecision(R.string.decision_pregnancy, R.string.decision_pregnancy_body, false)
    bedtimeSlow >= CaffeineEngine.BEDTIME_REFERENCE_MG -> UiDecision(R.string.decision_late, R.string.decision_late_body, false)
    else -> UiDecision(R.string.decision_clear, R.string.decision_clear_body, false)
}

@Composable
private fun DecisionCard(decision: UiDecision, bedtime: Long, estimate: CaffeineEstimate, onCancel: () -> Unit) {
    val palette = LocalCaffeinePalette.current
    Card(
        colors = CardDefaults.cardColors(containerColor = if (decision.warning) palette.dangerSoft else palette.decision),
        shape = RoundedCornerShape(25.dp),
    ) {
        Column(Modifier.padding(20.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Box(Modifier.size(9.dp).clip(CircleShape).background(if (decision.warning) palette.danger else palette.accentDark))
                Text(stringResource(R.string.decision_heading), color = if (decision.warning) palette.danger else palette.accentDark, fontWeight = FontWeight.Bold)
            }
            Text(stringResource(decision.title), color = palette.ink, fontWeight = FontWeight.Bold, fontSize = 28.sp)
            Text(stringResource(decision.body), color = palette.inkSoft, lineHeight = 20.sp)
            Text(
                stringResource(R.string.bedtime_residual, formatTime(bedtime), estimate.fast, estimate.slow),
                modifier = Modifier.testTag("today.previewBedtime"),
                color = palette.ink,
                fontWeight = FontWeight.SemiBold,
            )
            TextButton(onClick = onCancel, contentPadding = PaddingValues(0.dp)) {
                Text(stringResource(R.string.decline_drink), color = palette.danger)
            }
        }
    }
}

@Composable
private fun CurrentCaffeineCard(
    estimate: CaffeineEstimate,
    records: List<CaffeineIntake>,
    now: Long,
    bedtime: Long,
    profile: CaffeineProfile,
    todayTotal: Double,
    todayCount: Int,
) {
    val palette = LocalCaffeinePalette.current
    SurfaceCard {
        Text(stringResource(R.string.current_remaining), color = palette.inkSoft)
        Text(
            stringResource(R.string.mg_value, estimate.typical),
            modifier = Modifier.testTag("today.currentRemaining"),
            fontSize = 38.sp,
            fontWeight = FontWeight.Bold,
            color = palette.ink,
        )
        Text(
            stringResource(R.string.logged_today) + " · " + stringResource(R.string.total_value, todayTotal, CaffeineEngine.referenceLimits(profile).dailyMg),
            modifier = Modifier.testTag("today.recordedTotal"),
            color = palette.ink,
            fontWeight = FontWeight.SemiBold,
        )
        if (estimate.slow >= 0.5) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    stringResource(R.string.estimate_range, estimate.fast, estimate.slow),
                    modifier = Modifier.weight(1f).testTag("today.currentRange"),
                    fontSize = 24.sp,
                    fontWeight = FontWeight.Bold,
                    color = palette.ink,
                )
                Text(stringResource(R.string.updates_minutely), color = palette.accentDark, fontSize = 12.sp)
            }
        }
        if (estimate.slow < 0.5) {
            Box(
                Modifier.fillMaxWidth().height(116.dp).clip(RoundedCornerShape(18.dp)).background(palette.surfaceSoft),
                contentAlignment = Alignment.Center,
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(stringResource(R.string.empty_today_note), color = palette.inkSoft, fontSize = 12.sp)
                }
            }
        } else {
            Text(stringResource(R.string.remaining_chart), color = palette.ink, fontWeight = FontWeight.Bold)
            CaffeineChart(records, now, bedtime, profile)
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(stringResource(R.string.touch_chart), color = palette.inkSoft, fontSize = 11.sp)
                Text(stringResource(R.string.logged_today) + " $todayCount", modifier = Modifier.testTag("today.recordedCount"), color = palette.inkSoft, fontSize = 11.sp)
            }
            val bedtimeEstimate = CaffeineEngine.estimate(records, bedtime, profile)
            Text(
                stringResource(R.string.recorded_bedtime_residual, formatTime(bedtime), bedtimeEstimate.fast, bedtimeEstimate.slow),
                modifier = Modifier.testTag("today.recordedBedtime"),
                color = palette.inkSoft,
                fontSize = 12.sp,
            )
        }
    }
}

@Composable
private fun CaffeineChart(records: List<CaffeineIntake>, now: Long, bedtime: Long, profile: CaffeineProfile) {
    val palette = LocalCaffeinePalette.current
    val start = maxOf(now - 12 * 3_600_000L, records.filter { it.takenAtEpochMillis <= now }.minOfOrNull { it.takenAtEpochMillis } ?: now)
    val end = max(bedtime + 3_600_000L, now + 4 * 3_600_000L)
    val points = remember(records, now, bedtime, profile) { CaffeineEngine.curve(records, start, end, profile, 15, listOf(now, bedtime)) }
    val maxValue = max(100.0, points.maxOfOrNull { it.estimate.slow } ?: 100.0)
    var selectedIndex by remember(points) { mutableIntStateOf(points.indexOfFirst { it.epochMillis >= now }.coerceAtLeast(0)) }
    fun selectAt(x: Float, width: Float) {
        if (points.isEmpty() || width <= 0f) return
        val target = start + ((x / width).coerceIn(0f, 1f) * (end - start)).toLong()
        selectedIndex = points.indices.minBy { abs(points[it].epochMillis - target) }
    }
    val selected = points.getOrNull(selectedIndex)
    Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
        if (selected != null) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(formatTime(selected.epochMillis), color = palette.accentDark, fontWeight = FontWeight.Bold)
                Text(
                    stringResource(R.string.range_value, selected.estimate.fast, selected.estimate.slow),
                    modifier = Modifier.testTag("today.curveSelection"),
                    color = palette.ink,
                    fontWeight = FontWeight.Bold,
                )
            }
        }
        Row(Modifier.fillMaxWidth().height(190.dp)) {
            Box(Modifier.width(44.dp).fillMaxHeight().padding(vertical = 5.dp)) {
                Text("${maxValue.roundToInt()}", color = palette.inkSoft, fontSize = 10.sp, modifier = Modifier.align(Alignment.TopEnd))
                Text(
                    "50",
                    color = palette.warmText,
                    fontSize = 10.sp,
                    modifier = Modifier.align(Alignment.TopEnd)
                        .offset(y = (180.0 * (1.0 - CaffeineEngine.BEDTIME_REFERENCE_MG / maxValue)).dp),
                )
                Text("0 mg", color = palette.inkSoft, fontSize = 10.sp, modifier = Modifier.align(Alignment.BottomEnd))
            }
            Box(
                Modifier.weight(1f).fillMaxHeight()
                    .testTag("today.curve")
                    .pointerInput(points) { detectTapGestures { selectAt(it.x, size.width.toFloat()) } }
                    .pointerInput(points) { detectDragGestures { change, _ -> selectAt(change.position.x, size.width.toFloat()) } }
            ) {
                Canvas(Modifier.fillMaxSize()) {
                    if (points.size < 2) return@Canvas
                    val xFor: (Long) -> Float = { time -> ((time - start).toDouble() / (end - start).toDouble() * size.width).toFloat() }
                    val yFor: (Double) -> Float = { value -> size.height - (value / maxValue * size.height).toFloat() }
                    val referenceY = yFor(CaffeineEngine.BEDTIME_REFERENCE_MG)
                    drawLine(palette.warm.copy(alpha = .6f), Offset(0f, referenceY), Offset(size.width, referenceY), 2f)
                    val band = Path().apply {
                        moveTo(xFor(points.first().epochMillis), yFor(points.first().estimate.slow))
                        points.drop(1).forEach { lineTo(xFor(it.epochMillis), yFor(it.estimate.slow)) }
                        points.asReversed().forEach { lineTo(xFor(it.epochMillis), yFor(it.estimate.fast)) }
                        close()
                    }
                    drawPath(band, palette.accentSoft.copy(alpha = .75f))
                    val typical = Path().apply {
                        moveTo(xFor(points.first().epochMillis), yFor(points.first().estimate.typical))
                        points.drop(1).forEach { lineTo(xFor(it.epochMillis), yFor(it.estimate.typical)) }
                    }
                    drawPath(typical, palette.accentDark, style = Stroke(4f, cap = StrokeCap.Round))
                    val sleepX = xFor(bedtime).coerceIn(0f, size.width)
                    drawLine(palette.warm, Offset(sleepX, 0f), Offset(sleepX, size.height), 2f)
                    selected?.let {
                        val selectedX = xFor(it.epochMillis)
                        val selectedY = yFor(it.estimate.typical)
                        drawLine(palette.inkSoft.copy(alpha = .45f), Offset(selectedX, 0f), Offset(selectedX, size.height), 2f)
                        drawCircle(palette.surface, 8f, Offset(selectedX, selectedY))
                        drawCircle(palette.accentDark, 6f, Offset(selectedX, selectedY))
                    }
                }
            }
        }
        Row(Modifier.fillMaxWidth().padding(start = 44.dp), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(formatTime(start), color = palette.inkSoft, fontSize = 10.sp)
            Text(stringResource(R.string.planned_sleep) + " " + formatTime(bedtime), color = palette.warmText, fontSize = 10.sp, fontWeight = FontWeight.SemiBold)
            Text(formatTime(end), color = palette.inkSoft, fontSize = 10.sp)
        }
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            LegendDot(palette.accentDark, R.string.typical_estimate)
            LegendDot(palette.accentSoft, R.string.possible_range)
            LegendDot(palette.warm, R.string.bedtime_reference)
        }
        Text(stringResource(R.string.chart_disclaimer), color = palette.inkSoft, fontSize = 11.sp)
    }
}

@Composable
private fun LegendDot(color: Color, @StringRes label: Int) {
    val palette = LocalCaffeinePalette.current
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
        Box(Modifier.size(7.dp).clip(CircleShape).background(color))
        Text(stringResource(label), color = palette.inkSoft, fontSize = 10.sp)
    }
}

@Composable
private fun TimeWindowCard(drink: DrinkPreset, totalAfter: Double, dailyLimit: Double, bedtime: Long, profile: CaffeineProfile) {
    val palette = LocalCaffeinePalette.current
    val cutoff = CaffeineEngine.typicalCutoff(bedtime, drink.caffeineMg, profile)
    val status = CaffeineEngine.dailyStatus(totalAfter, dailyLimit)
    SurfaceCard {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Column {
                Text(stringResource(R.string.time_window), color = palette.inkSoft)
                Text(
                    stringResource(when (status) {
                        DailyStatus.BELOW -> R.string.within_reference
                        DailyStatus.APPROACHING -> R.string.approaching_reference
                        DailyStatus.REACHED -> R.string.reached_reference
                    }),
                    color = palette.ink,
                    fontSize = 19.sp,
                    fontWeight = FontWeight.Bold,
                )
            }
            Text(stringResource(R.string.estimate_badge), color = palette.accentDark, modifier = Modifier.clip(CircleShape).background(palette.accentSoft).padding(horizontal = 11.dp, vertical = 6.dp))
        }
        TimelineValue(R.string.current_drink, displayName(drink), stringResource(R.string.mg_value, drink.caffeineMg), palette.accent)
        TimelineValue(R.string.latest_time, null, formatTime(cutoff), palette.accentDark)
        TimelineValue(R.string.planned_sleep, null, formatTime(bedtime), palette.warm)
        HorizontalDivider(color = palette.line)
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(stringResource(R.string.after_total), color = palette.inkSoft)
            Text(stringResource(R.string.total_value, totalAfter, dailyLimit), modifier = Modifier.testTag("today.previewTotal"), color = palette.ink, fontWeight = FontWeight.Bold)
        }
        Box(Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(palette.line)) {
            Box(Modifier.fillMaxWidth((totalAfter / dailyLimit).toFloat().coerceIn(0f, 1f)).fillMaxHeight().background(if (status == DailyStatus.REACHED) palette.danger else palette.accentAction))
        }
    }
}

@Composable
private fun TimelineValue(@StringRes label: Int, detail: String?, value: String, color: Color) {
    val palette = LocalCaffeinePalette.current
    Row(verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(10.dp).clip(CircleShape).background(color))
        Spacer(Modifier.width(11.dp))
        Text(
            if (detail == null) stringResource(label) else stringResource(label, detail),
            color = palette.inkSoft,
            modifier = Modifier.weight(1f),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        Text(value, color = palette.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun DrinkPickerSheet(store: CaffeineStore, onDismiss: () -> Unit, onSelect: (DrinkPreset) -> Unit) {
    var customDialog by remember { mutableStateOf(false) }
    val palette = LocalCaffeinePalette.current
    val context = LocalContext.current
    val market = store.localization.market
    val commonPackagedDrinks = DrinkCatalog.commonPackagedDrinkPresets
    val countryPackagedDrinks = DrinkCatalog.countryPackagedDrinksFor(market)
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        containerColor = palette.canvas,
        modifier = Modifier.imePadding(),
    ) {
        Column(Modifier.fillMaxWidth().heightIn(max = 720.dp)) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(stringResource(R.string.choose_next_title), fontWeight = FontWeight.Bold, fontSize = 25.sp, color = palette.ink, modifier = Modifier.weight(1f))
                IconButton(onClick = onDismiss) { Icon(Icons.Default.Close, contentDescription = stringResource(R.string.close), tint = palette.ink) }
            }
            LazyColumn(modifier = Modifier.testTag("drink.picker"), contentPadding = PaddingValues(start = 18.dp, end = 18.dp, bottom = 30.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                val frequent = store.frequentDrinks(Int.MAX_VALUE)
                    .filter { DrinkCatalog.isVisibleInPicker(it, market) }
                    .take(5)
                if (frequent.isNotEmpty()) {
                    item { PickerHeader(R.string.frequent_drinks) }
                    items(frequent, key = { DrinkPickerKeys.frequent(it.id) }) { DrinkRow(it, false, null) { onSelect(it) } }
                    item { PickerFooter(R.string.frequent_footer) }
                }
                if (store.customDrinks.isNotEmpty()) {
                    item { PickerHeader(R.string.my_drinks) }
                    items(store.customDrinks, key = { DrinkPickerKeys.custom(it.id) }) { drink ->
                        DrinkRow(drink, false, { store.deleteCustomDrink(drink) }) { onSelect(drink) }
                    }
                }
                item { PickerHeader(R.string.choose_drink) }
                items(DrinkCatalog.presets, key = { DrinkPickerKeys.preset(it.id) }) { DrinkRow(it, false, null) { onSelect(it) } }
                item { PickerHeader(R.string.restaurant_cafe) }
                items(DrinkCatalog.quickEstimateFamilies, key = { DrinkPickerKeys.family(it.id) }) { family ->
                    SurfaceCard(padding = 13.dp) {
                        Text(stringResource(family.titleRes), color = palette.ink, fontWeight = FontWeight.Bold)
                        Row(horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                            family.options.forEach { option ->
                                FilledTonalButton(
                                    onClick = { onSelect(option.drink) },
                                    contentPadding = PaddingValues(horizontal = 8.dp, vertical = 6.dp),
                                    modifier = Modifier.weight(1f).testTag("drink.${option.drink.id}"),
                                ) {
                                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                        Text(cupSizeLabel(option.size, market), fontWeight = FontWeight.Bold)
                                        Text("${option.drink.volumeMl?.roundToInt()} ml", fontSize = 10.sp)
                                        Text(stringResource(R.string.estimated_mg_value, option.drink.caffeineMg), fontSize = 10.sp)
                                    }
                                }
                            }
                        }
                    }
                }
                item { PickerFooter(R.string.restaurant_footer) }
                item { PickerHeader(R.string.packaged_generic) }
                items(commonPackagedDrinks, key = { DrinkPickerKeys.packaged(it.id) }) {
                    DrinkRow(it, it.usesEstimatedCaffeine, null) { onSelect(it) }
                }
                item { PickerFooter(R.string.packaged_generic_footer) }
                if (countryPackagedDrinks.isNotEmpty()) {
                    item { PickerHeader(countryHeader(market)) }
                    items(countryPackagedDrinks, key = { DrinkPickerKeys.packaged(it.id) }) {
                        DrinkRow(it, it.usesEstimatedCaffeine, null) { onSelect(it) }
                    }
                    item {
                        PickerFooter(countryFooter(market))
                        if (market == DrinkMarket.CHINA) {
                            TextButton(onClick = { openExternal(context, "https://www.sohu.com/a/727389518_100661") }) { Text(stringResource(R.string.china_tea_source)) }
                            TextButton(onClick = { openExternal(context, "https://www.libaojian.cn/productKing2.html") }) { Text(stringResource(R.string.china_libaojian_source)) }
                        }
                    }
                }
                item {
                    OutlinedButton(onClick = { customDialog = true }, modifier = Modifier.fillMaxWidth().height(52.dp).testTag("drink.custom")) {
                        Icon(Icons.Default.Add, contentDescription = null)
                        Spacer(Modifier.width(7.dp))
                        Text(stringResource(R.string.custom_drink))
                    }
                }
                item { PickerFooter(R.string.custom_footer) }
            }
        }
    }
    if (customDialog) {
        CustomDrinkDialog(
            onDismiss = { customDialog = false },
            onSave = { name, mg ->
                store.saveCustomDrink(name, mg)?.let { onSelect(it) }
                customDialog = false
            },
        )
    }
}

@Composable
private fun DrinkRow(drink: DrinkPreset, estimated: Boolean, onDelete: (() -> Unit)?, onClick: () -> Unit) {
    val palette = LocalCaffeinePalette.current
    Row(
        Modifier.fillMaxWidth().testTag("drink.${drink.id}").clip(RoundedCornerShape(18.dp)).background(palette.surface).clickable(onClick = onClick)
            .padding(horizontal = 14.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(Modifier.size(36.dp).clip(CircleShape).background(palette.accentSoft), contentAlignment = Alignment.Center) {
            Icon(Icons.Default.Favorite, contentDescription = null, tint = palette.accentDark, modifier = Modifier.size(19.dp))
        }
        Spacer(Modifier.width(10.dp))
        Column(Modifier.weight(1f)) {
            Text(displayName(drink), color = palette.ink, fontWeight = FontWeight.SemiBold)
            drink.volumeMl?.let { Text(stringResource(R.string.ml_value, it), color = palette.inkSoft, fontSize = 11.sp) }
            if (drink.id.startsWith("estimate-cn-tea-")) Text(stringResource(R.string.china_sample_note), color = palette.inkSoft, fontSize = 10.sp)
        }
        Text(
            stringResource(if (estimated) R.string.estimated_mg_value else R.string.mg_value, drink.caffeineMg),
            color = palette.accentDark,
            fontWeight = FontWeight.Bold,
        )
        onDelete?.let {
            IconButton(onClick = it) { Icon(Icons.Default.Delete, contentDescription = stringResource(R.string.delete), tint = palette.danger) }
        }
    }
}

@Composable
private fun CustomDrinkDialog(onDismiss: () -> Unit, onSave: (String, Double) -> Unit) {
    var name by remember { mutableStateOf("") }
    var mg by remember { mutableStateOf("") }
    val valid = name.trim().isNotEmpty() && (mg.toDoubleOrNull() ?: 0.0) in 0.1..1_000.0
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.custom_drink)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(9.dp)) {
                OutlinedTextField(name, { name = it.take(40) }, modifier = Modifier.testTag("custom.name"), label = { Text(stringResource(R.string.drink_name)) }, singleLine = true)
                OutlinedTextField(
                    mg,
                    { mg = it.filter { c -> c.isDigit() || c == '.' }.take(6) },
                    label = { Text(stringResource(R.string.caffeine_mg)) },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                    modifier = Modifier.testTag("custom.dose"),
                )
            }
        },
        confirmButton = { TextButton(onClick = { onSave(name, mg.toDouble()) }, enabled = valid, modifier = Modifier.testTag("custom.save")) { Text(stringResource(R.string.save_and_use)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.cancel)) } },
    )
}

@Composable
private fun TrendsScreen(store: CaffeineStore, modifier: Modifier) {
    var period by remember { mutableStateOf(TrendPeriod.WEEK) }
    val palette = LocalCaffeinePalette.current
    val summary = remember(store.allRecords, store.profile, period, store.calculationEpochMillis) {
        CaffeineTrendEngine.summarize(store.allRecords.filter { it.takenAtEpochMillis <= store.calculationEpochMillis }, store.profile, period,
            Instant.ofEpochMilli(store.calculationEpochMillis).atZone(ZoneId.systemDefault()).toLocalDate())
    }
    val reference = CaffeineEngine.referenceLimits(store.profile).dailyMg

    LazyColumn(
        modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 20.dp, vertical = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        item {
            Text(stringResource(R.string.trend_title), fontWeight = FontWeight.Bold, fontSize = 28.sp, color = palette.ink)
            Spacer(Modifier.height(10.dp))
            Row(
                Modifier.fillMaxWidth().clip(RoundedCornerShape(15.dp)).background(palette.surfaceSoft).padding(4.dp),
                horizontalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                TrendPeriod.entries.forEach { option ->
                    val selected = option == period
                    TextButton(
                        onClick = { period = option },
                        modifier = Modifier.weight(1f).background(
                            if (selected) palette.surface else Color.Transparent,
                            RoundedCornerShape(12.dp),
                        ),
                    ) {
                        Text(
                            stringResource(if (option == TrendPeriod.WEEK) R.string.trend_week else R.string.trend_month),
                            color = if (selected) palette.ink else palette.inkSoft,
                            fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
                        )
                    }
                }
            }
        }

        if (summary.recordedDayCount == 0) {
            item {
                SurfaceCard {
                    Icon(Icons.Default.DateRange, contentDescription = null, tint = palette.accentDark, modifier = Modifier.size(38.dp))
                    Text(stringResource(R.string.trend_empty), color = palette.ink, fontWeight = FontWeight.Bold, fontSize = 20.sp)
                    Text(stringResource(R.string.trend_empty_body), color = palette.inkSoft)
                }
            }
        } else {
            item { TrendMetrics(summary) }
            item { DailyIntakeTrendCard(summary, reference) }
            item { BedtimeResidualTrendCard(summary) }
            item {
                Text(
                    stringResource(R.string.trend_method_note),
                    color = palette.inkSoft,
                    fontSize = 11.sp,
                    lineHeight = 16.sp,
                )
            }
        }
    }
}

@Composable
private fun TrendMetrics(summary: CaffeineTrendSummary) {
    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            TrendMetricCard(
                R.string.trend_average_daily,
                stringResource(R.string.mg_value, summary.averageDailyMg),
                Modifier.weight(1f),
            )
            TrendMetricCard(
                R.string.trend_common_time,
                summary.mostCommonTimeBand?.let { timeBandText(it) } ?: stringResource(R.string.no_data_value),
                Modifier.weight(1f),
            )
        }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            TrendMetricCard(
                R.string.trend_bedtime_average,
                stringResource(R.string.mg_value, summary.averageBedtimeResidualMg),
                Modifier.weight(1f),
                supporting = stringResource(R.string.trend_recorded_days, summary.recordedDayCount),
            )
            TrendMetricCard(
                R.string.trend_reference_days,
                stringResource(R.string.trend_days_value, summary.daysAtOrAboveReference, summary.period.dayCount),
                Modifier.weight(1f),
            )
        }
    }
}

@Composable
private fun TrendMetricCard(
    @StringRes title: Int,
    value: String,
    modifier: Modifier,
    supporting: String? = null,
) {
    val palette = LocalCaffeinePalette.current
    Card(modifier, colors = CardDefaults.cardColors(containerColor = palette.surface), shape = RoundedCornerShape(19.dp)) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Text(stringResource(title), color = palette.inkSoft, fontSize = 11.sp)
            Text(value, color = palette.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp, maxLines = 2)
            supporting?.let { Text(it, color = palette.inkSoft, fontSize = 9.sp) }
        }
    }
}

@Composable
private fun DailyIntakeTrendCard(summary: CaffeineTrendSummary, reference: Double) {
    val palette = LocalCaffeinePalette.current
    val chartMaximum = max(reference, summary.days.maxOfOrNull { it.totalMg } ?: reference).coerceAtLeast(1.0)
    SurfaceCard {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Text(stringResource(R.string.trend_intake_chart), color = palette.ink, fontWeight = FontWeight.Bold)
            Text(stringResource(R.string.trend_reference_line, reference), color = palette.inkSoft, fontSize = 10.sp)
        }
        Row(
            Modifier.fillMaxWidth().height(150.dp),
            horizontalArrangement = Arrangement.spacedBy(if (summary.period == TrendPeriod.WEEK) 8.dp else 2.dp),
            verticalAlignment = Alignment.Bottom,
        ) {
            summary.days.forEachIndexed { index, day ->
                val height = if (day.totalMg <= 0) 2.dp else (112 * (day.totalMg / chartMaximum).coerceIn(0.03, 1.0)).dp
                Column(
                    Modifier.weight(1f).fillMaxHeight(),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Bottom,
                ) {
                    Box(
                        Modifier.fillMaxWidth(if (summary.period == TrendPeriod.WEEK) 0.68f else 0.8f)
                            .height(height)
                            .clip(RoundedCornerShape(topStart = 5.dp, topEnd = 5.dp))
                            .background(
                                when {
                                    day.totalMg >= reference -> palette.danger
                                    day.totalMg > 0 -> palette.accentDark
                                    else -> palette.line
                                }
                            )
                    )
                    Spacer(Modifier.height(6.dp))
                    Text(
                        trendDayLabel(summary, index),
                        color = palette.inkSoft,
                        fontSize = if (summary.period == TrendPeriod.WEEK) 9.sp else 8.sp,
                        maxLines = 1,
                    )
                }
            }
        }
    }
}

@Composable
private fun BedtimeResidualTrendCard(summary: CaffeineTrendSummary) {
    val palette = LocalCaffeinePalette.current
    val maximum = max(CaffeineEngine.BEDTIME_REFERENCE_MG, summary.days.maxOfOrNull { it.bedtimeResidualMg } ?: 0.0).coerceAtLeast(1.0)
    SurfaceCard {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(stringResource(R.string.trend_bedtime_chart), color = palette.ink, fontWeight = FontWeight.Bold)
            Text("50 mg", color = palette.warmText, fontSize = 11.sp, fontWeight = FontWeight.SemiBold)
        }
        Canvas(Modifier.fillMaxWidth().height(126.dp)) {
            if (summary.days.isEmpty()) return@Canvas
            val lastIndex = (summary.days.size - 1).coerceAtLeast(1)
            fun point(index: Int): Offset {
                val x = size.width * index / lastIndex
                val y = size.height - (summary.days[index].bedtimeResidualMg / maximum).toFloat().coerceIn(0f, 1f) * size.height
                return Offset(x, y)
            }
            val referenceY = size.height - (CaffeineEngine.BEDTIME_REFERENCE_MG / maximum).toFloat().coerceIn(0f, 1f) * size.height
            drawLine(palette.warm, Offset(0f, referenceY), Offset(size.width, referenceY), strokeWidth = 2f)
            val path = Path().apply {
                val first = point(0)
                moveTo(first.x, first.y)
                for (index in 1 until summary.days.size) {
                    val next = point(index)
                    lineTo(next.x, next.y)
                }
            }
            drawPath(path, palette.accentDark, style = Stroke(width = 5f, cap = StrokeCap.Round))
            summary.days.forEachIndexed { index, day ->
                if (day.recordCount > 0) drawCircle(palette.accentDark, radius = 5f, center = point(index))
            }
        }
    }
}

@Composable
private fun timeBandText(band: IntakeTimeBand): String = stringResource(
    when (band) {
        IntakeTimeBand.MORNING -> R.string.time_band_morning
        IntakeTimeBand.LATE_MORNING -> R.string.time_band_late_morning
        IntakeTimeBand.AFTERNOON -> R.string.time_band_afternoon
        IntakeTimeBand.EVENING -> R.string.time_band_evening
        IntakeTimeBand.NIGHT -> R.string.time_band_night
    }
)

private fun trendDayLabel(summary: CaffeineTrendSummary, index: Int): String {
    val date = summary.days[index].date
    return if (summary.period == TrendPeriod.WEEK) {
        date.format(DateTimeFormatter.ofPattern("EEEEE", Locale.getDefault()))
    } else if (index == 0 || index == summary.days.lastIndex || index % 7 == 0) {
        date.dayOfMonth.toString()
    } else {
        ""
    }
}

@Composable
private fun HistoryScreen(store: CaffeineStore, modifier: Modifier) {
    val palette = LocalCaffeinePalette.current
    val snackbar = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()
    val context = LocalContext.current
    var pendingDeletion by remember { mutableStateOf<CaffeineIntake?>(null) }
    val now = store.calculationEpochMillis
    val grouped = store.allRecords.groupBy {
        it.takenAt.atZone(ZoneId.systemDefault()).toLocalDate()
    }.toSortedMap(compareByDescending { it })
    Scaffold(modifier = modifier, containerColor = palette.canvas, snackbarHost = { SnackbarHost(snackbar) }) { padding ->
        if (grouped.isEmpty()) {
            Column(
                Modifier.padding(padding).fillMaxSize().padding(28.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                Icon(Icons.Default.List, contentDescription = null, tint = palette.accentDark, modifier = Modifier.size(54.dp))
                Spacer(Modifier.height(16.dp))
                Text(stringResource(R.string.history_empty), color = palette.ink, fontWeight = FontWeight.Bold, fontSize = 24.sp)
                Text(stringResource(R.string.history_empty_body), color = palette.inkSoft)
            }
        } else {
            LazyColumn(
                Modifier.padding(padding),
                contentPadding = PaddingValues(horizontal = 20.dp, vertical = 18.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                item {
                    Text(stringResource(R.string.history_title), fontWeight = FontWeight.Bold, fontSize = 28.sp, color = palette.ink)
                    Text(stringResource(R.string.history_delete_note), color = palette.inkSoft, fontSize = 12.sp)
                }
                grouped.forEach { (date, records) ->
                    item(key = "date-$date") {
                        Text(date.format(DateTimeFormatter.ofLocalizedDate(FormatStyle.LONG)), color = palette.inkSoft, fontWeight = FontWeight.SemiBold)
                    }
                    items(records, key = { it.id }) { intake ->
                        Row(
                            Modifier.fillMaxWidth().testTag("history.record.${intake.id}").clip(RoundedCornerShape(18.dp)).background(palette.surface).padding(14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Column(Modifier.weight(1f)) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text(intake.name, color = palette.ink, fontWeight = FontWeight.Bold)
                                    if (intake.usesEstimatedCaffeine) {
                                        Spacer(Modifier.width(6.dp))
                                        Text(stringResource(R.string.estimated_badge), color = palette.accentDark, fontSize = 10.sp)
                                    }
                                }
                                Text(formatTime(intake.takenAtEpochMillis), color = palette.inkSoft, fontSize = 12.sp)
                            }
                            Text(stringResource(R.string.mg_value, intake.caffeineMg), color = palette.ink, fontWeight = FontWeight.Bold)
                            if (store.canDelete(intake, now)) {
                                TextButton(
                                    onClick = { pendingDeletion = intake },
                                    modifier = Modifier.testTag("history.delete.${intake.id}"),
                                ) { Text(stringResource(R.string.delete), color = palette.danger) }
                            }
                        }
                    }
                }
                item {
                    Text(stringResource(R.string.history_local), color = palette.inkSoft, fontSize = 12.sp, modifier = Modifier.fillMaxWidth(), textAlign = androidx.compose.ui.text.style.TextAlign.Center)
                }
            }
        }
    }
    pendingDeletion?.let { intake ->
        AlertDialog(
            onDismissRequest = { pendingDeletion = null },
            title = { Text(stringResource(R.string.delete_record_title)) },
            text = { Text(stringResource(R.string.delete_record_detail, intake.name, formatTime(intake.takenAtEpochMillis), intake.caffeineMg)) },
            confirmButton = {
                TextButton(
                    modifier = Modifier.testTag("history.confirmDelete"),
                    onClick = {
                        pendingDeletion = null
                        // The store rechecks the real record and clock at confirmation, not dialog opening.
                        val deleted = store.delete(intake)
                        scope.launch {
                            snackbar.currentSnackbarData?.dismiss()
                            if (deleted == null) {
                                snackbar.showSnackbar(context.getString(R.string.delete_record_expired))
                            } else {
                                val result = snackbar.showSnackbar(
                                    message = context.getString(R.string.record_deleted),
                                    actionLabel = context.getString(R.string.undo),
                                    duration = androidx.compose.material3.SnackbarDuration.Long,
                                )
                                if (result == androidx.compose.material3.SnackbarResult.ActionPerformed) store.restore(deleted)
                            }
                        }
                    },
                ) { Text(stringResource(R.string.delete), color = palette.danger) }
            },
            dismissButton = {
                TextButton(onClick = { pendingDeletion = null }, modifier = Modifier.testTag("history.cancelDelete")) { Text(stringResource(R.string.cancel)) }
            },
        )
    }
}

@Composable
private fun ProfileScreen(
    store: CaffeineStore,
    modifier: Modifier,
    onDataCleared: () -> Unit,
) {
    var profile by remember(store.profile) { mutableStateOf(store.profile) }
    var age by remember(store.profile) { mutableStateOf(store.profile.ageYears?.toString().orEmpty()) }
    var weight by remember(store.profile) { mutableStateOf(store.profile.weightKg?.toString()?.removeSuffix(".0").orEmpty()) }
    var saved by remember { mutableStateOf(false) }
    var invalid by remember { mutableStateOf(false) }
    var showPrivacy by remember { mutableStateOf(false) }
    var showDelete by remember { mutableStateOf(false) }
    val palette = LocalCaffeinePalette.current
    val context = LocalContext.current
    Column(
        modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 20.dp, vertical = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Text(stringResource(R.string.tab_profile), fontWeight = FontWeight.Bold, fontSize = 28.sp, color = palette.ink)
        SurfaceCard {
            SectionTitle(R.string.your_baseline)
            Text(stringResource(R.string.profile_reason), color = palette.inkSoft, fontSize = 12.sp, lineHeight = 17.sp)
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedTextField(age, { age = it.filter(Char::isDigit).take(3); saved = false }, label = { Text(stringResource(R.string.age)) }, suffix = { Text(stringResource(R.string.age_unit)) }, singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number), modifier = Modifier.weight(1f))
                OutlinedTextField(weight, { weight = it.filter { c -> c.isDigit() || c == '.' }.take(5); saved = false }, label = { Text(stringResource(R.string.weight)) }, suffix = { Text("kg") }, singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal), modifier = Modifier.weight(1f).testTag("profile.weight"))
            }
            TimeRow(R.string.usual_bedtime, profile.bedtimeHour, profile.bedtimeMinute) { h, m -> profile = profile.copy(bedtimeHour = h, bedtimeMinute = m); saved = false }
            TimeRow(R.string.usual_wake, profile.wakeHour, profile.wakeMinute) { h, m -> profile = profile.copy(wakeHour = h, wakeMinute = m); saved = false }
        }
        MetabolismEditor(profile) { profile = it; saved = false }
        PrimaryButton(R.string.save_profile, Modifier.testTag("profile.save")) {
            val next = profile.withMeasurements(age, weight)
            if (next != null) {
                store.updateProfile(next)
                saved = true
                invalid = false
            } else invalid = true
        }
        if (saved) Text(stringResource(R.string.profile_saved), color = palette.accentDark, fontWeight = FontWeight.SemiBold, modifier = Modifier.align(Alignment.CenterHorizontally).testTag("profile.saved"))
        if (invalid) Text(stringResource(R.string.invalid_profile), color = palette.danger)
        SurfaceCard {
            SectionTitle(R.string.language_region)
            LocalizationPreference.entries.forEach { preference ->
                Row(
                    Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(15.dp))
                        .clickable {
                            store.updateLocalizationPreference(preference)
                            val locales = if (preference == LocalizationPreference.SYSTEM) {
                                LocaleListCompat.getEmptyLocaleList()
                            } else {
                                LocaleListCompat.forLanguageTags(store.localization.languageTag)
                            }
                            AppCompatDelegate.setApplicationLocales(locales)
                        }
                        .padding(vertical = 10.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        stringResource(localizationPreferenceTitle(preference)),
                        color = palette.ink,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier.weight(1f),
                    )
                    if (store.localizationPreference == preference) {
                        Text("✓", color = palette.accentDark, fontWeight = FontWeight.Bold, fontSize = 20.sp)
                    }
                }
            }
            Text(stringResource(R.string.language_region_footer), color = palette.inkSoft, fontSize = 11.sp)
        }
        SurfaceCard {
            SectionTitle(R.string.appearance)
            AppTheme.entries.forEach { theme ->
                val (title, subtitle) = themeLabels(theme)
                Row(
                    Modifier.fillMaxWidth().clip(RoundedCornerShape(15.dp)).clickable { store.updateTheme(theme) }.padding(vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Row(horizontalArrangement = Arrangement.spacedBy(3.dp), modifier = Modifier.width(57.dp)) {
                        listOf(theme.palette.canvas, theme.palette.accentAction, theme.palette.warm).forEach { color ->
                            Box(Modifier.size(16.dp).clip(CircleShape).background(color).border(1.dp, palette.line, CircleShape))
                        }
                    }
                    Column(Modifier.weight(1f)) {
                        Text(stringResource(title), color = palette.ink, fontWeight = FontWeight.SemiBold)
                        Text(stringResource(subtitle), color = palette.inkSoft, fontSize = 11.sp)
                    }
                    if (store.theme == theme) Text("✓", color = palette.accentDark, fontWeight = FontWeight.Bold, fontSize = 20.sp)
                }
            }
            Text(stringResource(R.string.theme_footer), color = palette.inkSoft, fontSize = 11.sp)
        }
        SurfaceCard {
            SectionTitle(R.string.science_sources)
            LinkRow(R.string.efsa_source) { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.efsa.europa.eu/en/efsajournal/pub/4102"))) }
            LinkRow(R.string.pk_source) { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://pubmed.ncbi.nlm.nih.gov/35565880/"))) }
        }
        SurfaceCard {
            SectionTitle(R.string.privacy_data)
            CsvExportButton(store.allRecords)
            LinkRow(R.string.privacy_policy) { showPrivacy = true }
            TextButton(onClick = { showDelete = true }, modifier = Modifier.fillMaxWidth()) {
                Icon(Icons.Default.Delete, contentDescription = null, tint = palette.danger)
                Spacer(Modifier.width(7.dp))
                Text(stringResource(R.string.delete_all), color = palette.danger)
            }
            Text(stringResource(R.string.delete_all_note), color = palette.inkSoft, fontSize = 11.sp)
        }
        Spacer(Modifier.height(12.dp))
    }
    if (showPrivacy) PrivacyDialog { showPrivacy = false }
    if (showDelete) {
        AlertDialog(
            onDismissRequest = { showDelete = false },
            title = { Text(stringResource(R.string.delete_all_title)) },
            text = { Text(stringResource(R.string.delete_all_message)) },
            confirmButton = {
                TextButton(onClick = {
                    showDelete = false
                    store.deleteAllLocalData()
                    onDataCleared()
                }) { Text(stringResource(R.string.delete_forever), color = palette.danger) }
            },
            dismissButton = { TextButton(onClick = { showDelete = false }) { Text(stringResource(R.string.cancel)) } },
        )
    }
}

@Composable
private fun CsvExportButton(records: List<CaffeineIntake>) {
    val context = LocalContext.current
    val palette = LocalCaffeinePalette.current
    val export = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.CreateDocument("text/csv"),
    ) { uri ->
        if (uri != null) {
            runCatching {
                context.contentResolver.openOutputStream(uri)?.use { output ->
                    output.write(CaffeineExport.csv(records).toByteArray(Charsets.UTF_8))
                } ?: error("Unable to open export destination")
            }.onFailure {
                Toast.makeText(context, R.string.export_failed, Toast.LENGTH_LONG).show()
            }
        }
    }
    val filename = "caffeine-rhythm-${java.time.LocalDate.now()}.csv"
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).clickable {
            export.launch(filename)
        }.padding(vertical = 11.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(Icons.Default.Share, contentDescription = null, tint = palette.accentDark)
        Spacer(Modifier.width(9.dp))
        Text(stringResource(R.string.export_records), color = palette.ink, modifier = Modifier.weight(1f))
        Icon(Icons.Default.KeyboardArrowRight, contentDescription = null, tint = palette.inkSoft)
    }
}

@Composable
private fun MetabolismEditor(profile: CaffeineProfile, onChange: (CaffeineProfile) -> Unit) {
    val palette = LocalCaffeinePalette.current
    SurfaceCard {
        SectionTitle(R.string.evidence_factors)
        EnumMenuRow(R.string.smoking, profile.smokingLevel, SmokingLevel.entries, { stringResource(it.titleRes) }) {
            onChange(profile.copy(smokingLevel = it))
        }
        Text(stringResource(R.string.smoking_note), color = palette.inkSoft, fontSize = 11.sp)
        ToggleRow(R.string.estrogen_medication, profile.usesEstrogenMedication) { onChange(profile.copy(usesEstrogenMedication = it)) }
        EnumMenuRow(R.string.reproductive, profile.reproductiveStatus, ReproductiveStatus.entries, { stringResource(it.titleRes) }) {
            onChange(profile.copy(reproductiveStatus = it))
        }
        HorizontalDivider(color = palette.line)
        SectionTitle(R.string.model_boundary)
        ToggleRow(R.string.liver_condition, profile.hasLiverCondition) { onChange(profile.copy(hasLiverCondition = it)) }
        ToggleRow(R.string.interacting_medication, profile.usesKnownInteractingMedication) { onChange(profile.copy(usesKnownInteractingMedication = it)) }
        Text(stringResource(R.string.boundary_note), color = palette.inkSoft, fontSize = 11.sp)
    }
}

@Composable
private fun <T> EnumMenuRow(@StringRes title: Int, value: T, options: List<T>, label: @Composable (T) -> String, onSelect: (T) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    val palette = LocalCaffeinePalette.current
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).clickable { expanded = true }.padding(vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(stringResource(title), color = palette.ink, modifier = Modifier.weight(1f))
        Box {
            Text(label(value), color = palette.accentDark, fontWeight = FontWeight.SemiBold)
            DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                options.forEach { option ->
                    DropdownMenuItem(text = { Text(label(option)) }, onClick = { expanded = false; onSelect(option) })
                }
            }
        }
    }
}

@Composable
private fun ToggleRow(@StringRes title: Int, checked: Boolean, onChecked: (Boolean) -> Unit) {
    val palette = LocalCaffeinePalette.current
    Row(Modifier.fillMaxWidth().clickable { onChecked(!checked) }.padding(vertical = 6.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(stringResource(title), color = palette.ink, modifier = Modifier.weight(1f))
        Switch(checked, onChecked)
    }
}

@Composable
private fun TimeRow(@StringRes title: Int, hour: Int, minute: Int, onTime: (Int, Int) -> Unit) {
    val context = LocalContext.current
    val palette = LocalCaffeinePalette.current
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).clickable {
            TimePickerDialog(context, { _, h, m -> onTime(h, m) }, hour, minute, true).show()
        }.padding(vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(stringResource(title), color = palette.ink, modifier = Modifier.weight(1f))
        Text("%02d:%02d".format(hour, minute), color = palette.accentDark, fontWeight = FontWeight.Bold)
        Spacer(Modifier.width(4.dp))
        Icon(Icons.Default.KeyboardArrowRight, contentDescription = null, tint = palette.inkSoft)
    }
}

@Composable
private fun PrivacyDialog(onDismiss: () -> Unit) {
    val palette = LocalCaffeinePalette.current
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.privacy_policy)) },
        text = {
            Column(Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(stringResource(R.string.privacy_saved_title), fontWeight = FontWeight.Bold, color = palette.ink)
                Text(stringResource(R.string.privacy_saved_body), color = palette.inkSoft)
                Text(stringResource(R.string.privacy_usage_body), color = palette.inkSoft)
                Text(stringResource(R.string.privacy_processing), fontWeight = FontWeight.Bold, color = palette.ink)
                listOf(R.string.privacy_local, R.string.privacy_no_server, R.string.privacy_no_tracking, R.string.privacy_no_sale).forEach {
                    Text("• " + stringResource(it), color = palette.inkSoft)
                }
                Text(stringResource(R.string.privacy_storage), fontWeight = FontWeight.Bold, color = palette.ink)
                Text(stringResource(R.string.privacy_storage_body), color = palette.inkSoft)
                Text(stringResource(R.string.privacy_health), fontWeight = FontWeight.Bold, color = palette.ink)
                Text(stringResource(R.string.privacy_health_body), color = palette.inkSoft)
                Text(stringResource(R.string.privacy_date), color = palette.inkSoft, fontSize = 11.sp)
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.done)) } },
    )
}

@Composable
private fun LinkRow(@StringRes title: Int, onClick: () -> Unit) {
    val palette = LocalCaffeinePalette.current
    Row(Modifier.fillMaxWidth().clickable(onClick = onClick).padding(vertical = 11.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(Icons.Default.Info, contentDescription = null, tint = palette.accentDark)
        Spacer(Modifier.width(9.dp))
        Text(stringResource(title), color = palette.ink, modifier = Modifier.weight(1f))
        Icon(Icons.Default.KeyboardArrowRight, contentDescription = null, tint = palette.inkSoft)
    }
}

@Composable
private fun SurfaceCard(modifier: Modifier = Modifier, padding: androidx.compose.ui.unit.Dp = 17.dp, content: @Composable ColumnScope.() -> Unit) {
    val palette = LocalCaffeinePalette.current
    Card(modifier, colors = CardDefaults.cardColors(containerColor = palette.surface), shape = RoundedCornerShape(22.dp)) {
        Column(Modifier.padding(padding), verticalArrangement = Arrangement.spacedBy(11.dp), content = content)
    }
}

@Composable
private fun SectionTitle(@StringRes title: Int) {
    Text(stringResource(title), color = LocalCaffeinePalette.current.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp)
}

@Composable
private fun PickerHeader(@StringRes title: Int) {
    Text(stringResource(title), color = LocalCaffeinePalette.current.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp, modifier = Modifier.padding(top = 8.dp))
}

@Composable
private fun PickerFooter(@StringRes title: Int) {
    Text(stringResource(title), color = LocalCaffeinePalette.current.inkSoft, fontSize = 11.sp, lineHeight = 15.sp)
}

@Composable
private fun PrimaryButton(@StringRes title: Int, modifier: Modifier = Modifier, onClick: () -> Unit) {
    val palette = LocalCaffeinePalette.current
    Button(
        onClick = onClick,
        modifier = modifier.fillMaxWidth().height(54.dp),
        shape = RoundedCornerShape(18.dp),
        colors = ButtonDefaults.buttonColors(containerColor = palette.accentAction, contentColor = palette.actionInk),
    ) { Text(stringResource(title), fontWeight = FontWeight.Bold, fontSize = 17.sp) }
}

@Composable
private fun displayName(drink: DrinkPreset): String {
    val base = drink.nameRes?.let { stringResource(it) } ?: drink.customName.orEmpty()
    return drink.size?.let { "$base $it" } ?: base
}

private fun formatTime(epochMillis: Long): String = Instant.ofEpochMilli(epochMillis)
    .atZone(ZoneId.systemDefault())
    .format(DateTimeFormatter.ofPattern("HH:mm", Locale.getDefault()))

private fun openExternal(context: Context, url: String) {
    runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }
        .onFailure { Toast.makeText(context, R.string.link_unavailable, Toast.LENGTH_LONG).show() }
}

private fun themeLabels(theme: AppTheme): Pair<Int, Int> = when (theme) {
    AppTheme.PEACH_MILK -> R.string.theme_peach to R.string.theme_peach_sub
    AppTheme.GRAPEFRUIT -> R.string.theme_grapefruit to R.string.theme_grapefruit_sub
    AppTheme.APRICOT -> R.string.theme_apricot to R.string.theme_apricot_sub
    AppTheme.MIST_BLUE -> R.string.theme_mist to R.string.theme_mist_sub
    AppTheme.SAGE -> R.string.theme_sage to R.string.theme_sage_sub
}

@StringRes
private fun localizationPreferenceTitle(preference: LocalizationPreference): Int = when (preference) {
    LocalizationPreference.SYSTEM -> R.string.follow_system
    LocalizationPreference.CHINA -> R.string.language_china
    LocalizationPreference.JAPAN -> R.string.language_japan
    LocalizationPreference.UNITED_STATES -> R.string.language_united_states
    LocalizationPreference.INTERNATIONAL_ENGLISH -> R.string.language_international
}

@StringRes
private fun countryHeader(market: DrinkMarket): Int = when (market) {
    DrinkMarket.CHINA -> R.string.country_drinks_china
    DrinkMarket.JAPAN -> R.string.country_drinks_japan
    DrinkMarket.UNITED_STATES -> R.string.country_drinks_united_states
    DrinkMarket.INTERNATIONAL -> R.string.packaged_generic
}

@StringRes
private fun countryFooter(market: DrinkMarket): Int = when (market) {
    DrinkMarket.CHINA -> R.string.country_drinks_china_footer
    DrinkMarket.JAPAN -> R.string.country_drinks_japan_footer
    DrinkMarket.UNITED_STATES -> R.string.country_drinks_united_states_footer
    DrinkMarket.INTERNATIONAL -> R.string.packaged_generic_footer
}

private fun cupSizeLabel(size: String, market: DrinkMarket): String =
    if (market == DrinkMarket.CHINA) {
        when (size) {
            "S" -> "小"
            "M" -> "中"
            "L" -> "大"
            else -> size
        }
    } else {
        size
    }
