import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/cliente_provider.dart';
import 'presentation/providers/pedido_provider.dart';
import 'presentation/providers/plato_provider.dart';
import 'presentation/screens/home_screen.dart';

/// Punto de entrada de la aplicación
void main() {
  runApp(const MyApp());
}

/// Widget raíz de la aplicación
/// Configura los providers y el tema
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      /// Registra todos los providers de la aplicación
      providers: [
        /// Provider para gestión de clientes
        ChangeNotifierProvider(create: (_) => ClienteProvider()),
        
        /// Provider para gestión de platos
        ChangeNotifierProvider(create: (_) => PlatoProvider()),
        
        /// Provider para gestión de pedidos
        ChangeNotifierProvider(create: (_) => PedidoProvider()),
      ],
      child: MaterialApp(
        /// Configuración general
        title: 'Restaurante App',
        debugShowCheckedModeBanner: false,
        
        /// Tema con Material Design 3
        theme: AppTheme.lightTheme,
        
        /// Pantalla inicial
        home: const HomeScreen(),
      ),
    );
  }
}
