import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/pedido.dart';
import '../../providers/pedido_provider.dart';
import 'pedido_form_screen.dart';

/// Pantalla de listado de pedidos
/// Muestra todos los pedidos con información de cliente y plato
class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  @override
  void initState() {
    super.initState();
    /// Carga los pedidos al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PedidoProvider>().loadPedidos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos'),
      ),
      
      /// FloatingActionButton para crear nuevo pedido
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Pedido'),
      ),
      
      body: Consumer<PedidoProvider>(
        builder: (context, provider, child) {
          /// Muestra indicador de carga
          if (provider.isLoading && provider.pedidos.isEmpty) {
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      provider.errorMessage ?? 'Error desconocido',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.loadPedidos(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          
          /// Muestra mensaje si no hay pedidos
          if (provider.pedidos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay pedidos registrados',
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
          
          /// Lista de pedidos
          return RefreshIndicator(
            onRefresh: () => provider.loadPedidos(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.pedidos.length,
              itemBuilder: (context, index) {
                final pedido = provider.pedidos[index];
                return _PedidoCard(
                  pedido: pedido,
                  onEdit: () => _navigateToForm(context, pedido: pedido),
                  onDelete: () => _confirmDelete(context, pedido),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Navega al formulario de pedido
  void _navigateToForm(BuildContext context, {Pedido? pedido}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PedidoFormScreen(pedido: pedido),
      ),
    );
  }

  /// Muestra diálogo de confirmación para eliminar
  Future<void> _confirmDelete(BuildContext context, Pedido pedido) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar el pedido de la mesa ${pedido.numeroMesa}?'),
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
      final success = await context.read<PedidoProvider>().deletePedido(pedido.id!);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido eliminado exitosamente')),
        );
      }
    }
  }
}

/// Widget de tarjeta de pedido
class _PedidoCard extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PedidoCard({
    required this.pedido,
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
            /// Encabezado con mesa
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.table_restaurant,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Mesa ${pedido.numeroMesa}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            
            /// Información del cliente
            _InfoRow(
              icon: Icons.person,
              label: 'Cliente',
              value: pedido.cliente?.nombre ?? 'N/A',
              color: colorScheme.primary,
            ),
            const SizedBox(height: 8),
            
            /// Información del plato
            _InfoRow(
              icon: Icons.restaurant,
              label: 'Plato',
              value: pedido.plato?.nombre ?? 'N/A',
              color: colorScheme.secondary,
            ),
            const SizedBox(height: 8),
            
            /// Precio del plato
            if (pedido.plato != null)
              _InfoRow(
                icon: Icons.attach_money,
                label: 'Precio',
                value: '\$${pedido.plato!.precio.toStringAsFixed(2)}',
                color: colorScheme.tertiary,
              ),
            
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

/// Widget para mostrar una fila de información
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
