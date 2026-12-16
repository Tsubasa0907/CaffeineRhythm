package com.tsubasa.caffeinerhythm.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import com.tsubasa.caffeinerhythm.data.AppTheme

@Immutable
data class CaffeinePalette(
    val canvas: Color,
    val surface: Color,
    val surfaceSoft: Color,
    val decision: Color,
    val ink: Color,
    val inkSoft: Color,
    val line: Color,
    val accent: Color,
    val accentAction: Color,
    val accentPressed: Color,
    val accentDark: Color,
    val accentSoft: Color,
    val actionInk: Color,
    val warm: Color,
    val warmText: Color,
    val warmSoft: Color,
    val danger: Color,
    val dangerSoft: Color,
)

private fun hex(value: Int) = Color(
    red = ((value shr 16) and 0xff) / 255f,
    green = ((value shr 8) and 0xff) / 255f,
    blue = (value and 0xff) / 255f,
    alpha = 1f,
)

val AppTheme.palette: CaffeinePalette
    get() = when (this) {
        AppTheme.PEACH_MILK -> CaffeinePalette(
            hex(0xfffbf9), hex(0xfffefd), hex(0xfff5f0), hex(0xfff4f0),
            hex(0x292529), hex(0x766d70), hex(0xf5e7e2), hex(0xffc4b2),
            hex(0xffc2af), hex(0xf7ac96), hex(0xa34859), hex(0xffebe4),
            hex(0x75323f), hex(0xef8a98), hex(0xa84659), hex(0xfff2f4),
            hex(0xa94157), hex(0xfdebed),
        )
        AppTheme.GRAPEFRUIT -> CaffeinePalette(
            hex(0xfff8f5), hex(0xfffcfa), hex(0xfcefea), hex(0xfff0eb),
            hex(0x242124), hex(0x746a6d), hex(0xf0ddd7), hex(0xffb39b),
            hex(0xf08a72), hex(0xe97a62), hex(0xa94452), hex(0xffe6dd),
            hex(0x5d2630), hex(0xe87886), hex(0xa94e5c), hex(0xffe9ec),
            hex(0xa43c52), hex(0xfbe8eb),
        )
        AppTheme.APRICOT -> CaffeinePalette(
            hex(0xf7f1eb), hex(0xfbf7f3), hex(0xf3eae2), hex(0xf8e8de),
            hex(0x202124), hex(0x716965), hex(0xe7dad0), hex(0xf1ae8b),
            hex(0xe78a6a), hex(0xd87859), hex(0x9a4f3c), hex(0xfae4d8),
            hex(0x3f251f), hex(0xd49a46), hex(0x8b6228), hex(0xf9edcf),
            hex(0xa84c5a), hex(0xf7e5e7),
        )
        AppTheme.MIST_BLUE -> CaffeinePalette(
            hex(0xebedf1), hex(0xf2f3f5), hex(0xe4e8ed), hex(0xdfeaf5),
            hex(0x202124), hex(0x686a70), hex(0xd0d6dd), hex(0x72a9de),
            hex(0x72a9de), hex(0x5b96ce), hex(0x3b6593), hex(0xdbeaf7),
            hex(0x19324a), hex(0xc87962), hex(0x7b5146), hex(0xeeddd7),
            hex(0x9f4b55), hex(0xf0dfe1),
        )
        AppTheme.SAGE -> CaffeinePalette(
            hex(0xf2f7f4), hex(0xfbfdfb), hex(0xe8f2ee), hex(0xe4f1ec),
            hex(0x17352f), hex(0x596e68), hex(0xd5e2dd), hex(0x69aa9c),
            hex(0x8fc8bb), hex(0x74b7a8), hex(0x23665d), hex(0xd8ece6),
            hex(0x17352f), hex(0xc98069), hex(0x865646), hex(0xf3e6df),
            hex(0x954d44), hex(0xf2e3df),
        )
    }

val LocalCaffeinePalette = staticCompositionLocalOf { AppTheme.MIST_BLUE.palette }

@Composable
fun CaffeineRhythmTheme(theme: AppTheme, content: @Composable () -> Unit) {
    val palette = theme.palette
    val scheme = lightColorScheme(
        primary = palette.accentDark,
        onPrimary = palette.actionInk,
        primaryContainer = palette.accentSoft,
        onPrimaryContainer = palette.ink,
        background = palette.canvas,
        onBackground = palette.ink,
        surface = palette.surface,
        onSurface = palette.ink,
        surfaceVariant = palette.surfaceSoft,
        onSurfaceVariant = palette.inkSoft,
        error = palette.danger,
        onError = Color.White,
        outline = palette.line,
    )
    androidx.compose.runtime.CompositionLocalProvider(LocalCaffeinePalette provides palette) {
        MaterialTheme(colorScheme = scheme, typography = Typography(), content = content)
    }
}
