import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/plato.dart';
import '../../providers/plato_provider.dart';
import 'plato_form_screen.dart';

/// Pantalla de listado de platos
/// Muestra todos los platos con opciones de crear, editar y eliminar
class PlatosScreen extends StatefulWidget {
  const PlatosScreen({super.key});

  @override
  State<PlatosScreen> createState() => _PlatosScreenState();
}

class _PlatosScreenState extends State<PlatosScreen> {
  @override
  void initState() {
    super.initState();
    /// Carga los platos al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlatoProvider>().loadPlatos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Platos'),
      ),
      
      /// FloatingActionButton para crear nuevo plato
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Plato'),
      ),
      
      body: Consumer<PlatoProvider>(
        builder: (context, provider, child) {
          /// Muestra indicador de carga
          if (provider.isLoading && provider.platos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          
          /// Muestra mensaje de error si existe
          if (provider.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage ?? 'Error desconocido',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.loadPlatos(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          
          /// Muestra mensaje si no hay platos
          if (provider.platos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.restaurant_menu_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay platos registrados',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Presiona el botón + para agregar uno',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
          
          /// Lista de platos
          return RefreshIndicator(
            onRefresh: () => provider.loadPlatos(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.platos.length,
              itemBuilder: (context, index) {
                final plato = provider.platos[index];
                return _PlatoCard(
                  plato: plato,
                  onEdit: () => _navigateToForm(context, plato: plato),
                  onDelete: () => _confirmDelete(context, plato),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Navega al formulario de plato
  void _navigateToForm(BuildContext context, {Plato? plato}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlatoFormScreen(plato: plato),
      ),
    );
  }

  /// Muestra diálogo de confirmación para eliminar
  Future<void> _confirmDelete(BuildContext context, Plato plato) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar ${plato.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await context.read<PlatoProvider>().deletePlato(plato.id!);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plato eliminado exitosamente')),
        );
      }
    }
  }
}

/// Widget de tarjeta de plato
class _PlatoCard extends StatelessWidget {
  final Plato plato;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PlatoCard({
    required this.plato,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Encabezado con nombre y precio
            Row(
              children: [
                /// Icono
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                
                /// Nombre
                Expanded(
                  child: Text(
                    plato.nombre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                /// Precio
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '\$${plato.precio.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            /// Descripción si existe
            if (plato.descripcion != null && plato.descripcion!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                plato.descripcion!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            
            const SizedBox(height: 12),
            
            /// Botones de acción
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete),
                  label: const Text('Eliminar'),
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
