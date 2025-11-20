import 'package:flutter/material.dart';

/// Tema de la aplicación usando Material Design 3
/// Define los colores y estilos globales
class AppTheme {
  /// ColorScheme personalizado con tonos verdes y azules
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF006B5A), // Verde oscuro
    onPrimary: Color(0xFFFFFFFF), // Blanco
    primaryContainer: Color(0xFF7FF8DD), // Verde claro
    onPrimaryContainer: Color(0xFF00201A), // Verde muy oscuro
    secondary: Color(0xFF4A635E), // Verde grisáceo
    onSecondary: Color(0xFFFFFFFF), // Blanco
    secondaryContainer: Color(0xFFCCE8E1), // Verde muy claro
    onSecondaryContainer: Color(0xFF05201C), // Verde oscuro
    tertiary: Color(0xFF426278), // Azul grisáceo
    onTertiary: Color(0xFFFFFFFF), // Blanco
    tertiaryContainer: Color(0xFFC6E7FF), // Azul claro
    onTertiaryContainer: Color(0xFF001E2F), // Azul oscuro
    error: Color(0xFFBA1A1A), // Rojo error
    onError: Color(0xFFFFFFFF), // Blanco
    errorContainer: Color(0xFFFFDAD6), // Rojo claro
    onErrorContainer: Color(0xFF410002), // Rojo oscuro
    surface: Color(0xFFFAFDFA), // Blanco verdoso
    onSurface: Color(0xFF191C1B), // Negro verdoso
    surfaceVariant: Color(0xFFDAE5E1), // Gris verdoso
    onSurfaceVariant: Color(0xFF3F4946), // Gris oscuro
    outline: Color(0xFF6F7976), // Gris medio
    outlineVariant: Color(0xFFBEC9C5), // Gris claro
    shadow: Color(0xFF000000), // Negro
    scrim: Color(0xFF000000), // Negro
    inverseSurface: Color(0xFF2E3130), // Gris muy oscuro
    onInverseSurface: Color(0xFFEFF1EF), // Blanco grisáceo
    inversePrimary: Color(0xFF5FDBC1), // Verde brillante
    surfaceTint: Color(0xFF006B5A), // Verde oscuro
  );

  /// Tema claro de la aplicación
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: lightColorScheme,
    
    /// Configuración de AppBar
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    
    /// Configuración de Cards
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    
    /// Configuración de botones elevados
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    
    /// Configuración de campos de texto
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    
    /// Configuración de FloatingActionButton
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 4,
    ),
  );
}
