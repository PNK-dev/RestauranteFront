import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/cliente.dart';
import '../../providers/cliente_provider.dart';
import 'cliente_form_screen.dart';

/// Pantalla de listado de clientes
/// Muestra todos los clientes con opciones de crear, editar y eliminar
class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  @override
  void initState() {
    super.initState();
    /// Carga los clientes al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClienteProvider>().loadClientes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
      ),
      
      /// FloatingActionButton para crear nuevo cliente
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Cliente'),
      ),
      
      body: Consumer<ClienteProvider>(
        builder: (context, provider, child) {
          /// Muestra indicador de carga
          if (provider.isLoading && provider.clientes.isEmpty) {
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
                    onPressed: () => provider.loadClientes(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          
          /// Muestra mensaje si no hay clientes
          if (provider.clientes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay clientes registrados',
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
          
          /// Lista de clientes
          return RefreshIndicator(
            onRefresh: () => provider.loadClientes(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.clientes.length,
              itemBuilder: (context, index) {
                final cliente = provider.clientes[index];
                return _ClienteCard(
                  cliente: cliente,
                  onEdit: () => _navigateToForm(context, cliente: cliente),
                  onDelete: () => _confirmDelete(context, cliente),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Navega al formulario de cliente
  void _navigateToForm(BuildContext context, {Cliente? cliente}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClienteFormScreen(cliente: cliente),
      ),
    );
  }

  /// Muestra diálogo de confirmación para eliminar
  Future<void> _confirmDelete(BuildContext context, Cliente cliente) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar a ${cliente.nombre}?'),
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
      final success = await context.read<ClienteProvider>().deleteCliente(cliente.id!);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cliente eliminado exitosamente')),
        );
      }
    }
  }
}

/// Widget de tarjeta de cliente
class _ClienteCard extends StatelessWidget {
  final Cliente cliente;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ClienteCard({
    required this.cliente,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        
        /// Icono de avatar
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(
            Icons.person,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        
        /// Información del cliente
        title: Text(
          cliente.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Icon(Icons.phone, size: 16, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(cliente.telefono),
          ],
        ),
        
        /// Botones de acción
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Botón editar
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: onEdit,
              tooltip: 'Editar',
            ),
            /// Botón eliminar
            IconButton(
              icon: Icon(Icons.delete, color: colorScheme.error),
              onPressed: onDelete,
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
  }
}
