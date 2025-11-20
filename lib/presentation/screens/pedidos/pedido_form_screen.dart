import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/pedido.dart';
import '../../../domain/models/plato.dart';
import '../../providers/cliente_provider.dart';
import '../../providers/pedido_provider.dart';
import '../../providers/plato_provider.dart';

/// Pantalla de formulario para crear/editar pedidos
class PedidoFormScreen extends StatefulWidget {
  /// Pedido a editar (null si es creación)
  final Pedido? pedido;

  const PedidoFormScreen({super.key, this.pedido});

  @override
  State<PedidoFormScreen> createState() => _PedidoFormScreenState();
}

class _PedidoFormScreenState extends State<PedidoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numeroMesaController;
  int? _selectedClienteId;
  int? _selectedPlatoId;
  bool _isLoading = false;

  /// Indica si es modo edición
  bool get isEditing => widget.pedido != null;

  @override
  void initState() {
    super.initState();
    /// Inicializa el controlador con el número de mesa si existe
    _numeroMesaController = TextEditingController(
      text: widget.pedido?.numeroMesa ?? '',
    );
    
    /// Si es edición, guarda los IDs seleccionados
    if (isEditing) {
      _selectedClienteId = widget.pedido!.clienteId;
      _selectedPlatoId = widget.pedido!.platoId;
    }
    
    /// Carga clientes y platos
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClienteProvider>().loadClientes();
      context.read<PlatoProvider>().loadPlatos();
    });
  }

  @override
  void dispose() {
    _numeroMesaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Pedido' : 'Nuevo Pedido'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /// Campo de número de mesa
              TextFormField(
                controller: _numeroMesaController,
                decoration: const InputDecoration(
                  labelText: 'Número de Mesa',
                  hintText: 'Ej: 1, 2, A1, etc.',
                  prefixIcon: Icon(Icons.table_restaurant),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El número de mesa es obligatorio';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 16),
              
              /// Selector de cliente
              Consumer<ClienteProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  if (provider.clientes.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No hay clientes disponibles. Crea uno primero.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    );
                  }
                  
                  return DropdownButtonFormField<int>(
                    value: _selectedClienteId,
                    decoration: const InputDecoration(
                      labelText: 'Cliente',
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: provider.clientes.map((cliente) {
                      return DropdownMenuItem(
                        value: cliente.id,
                        child: Text('${cliente.nombre} - ${cliente.telefono}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedClienteId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona un cliente';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              
              /// Selector de plato
              Consumer<PlatoProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  if (provider.platos.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No hay platos disponibles. Crea uno primero.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    );
                  }
                  
                  return DropdownButtonFormField<int>(
                    value: _selectedPlatoId,
                    decoration: const InputDecoration(
                      labelText: 'Plato',
                      prefixIcon: Icon(Icons.restaurant_menu),
                    ),
                    items: provider.platos.map((plato) {
                      return DropdownMenuItem(
                        value: plato.id,
                        child: Text('${plato.nombre} - \$${plato.precio.toStringAsFixed(2)}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedPlatoId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona un plato';
                      }
                      return null;
                    },
                  );
                },
              ),
              
              /// Muestra información del plato seleccionado
              if (_selectedPlatoId != null)
                Consumer<PlatoProvider>(
                  builder: (context, provider, child) {
                    final plato = provider.platos.where((p) => p.id == _selectedPlatoId).firstOrNull;
                    
                    if (plato == null) return const SizedBox.shrink();
                    
                    return Column(
                      children: [
                        const SizedBox(height: 16),
                        Card(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Detalle del Plato',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Nombre: ${plato.nombre}'),
                                if (plato.descripcion != null && plato.descripcion!.isNotEmpty)
                                  Text('Descripción: ${plato.descripcion}'),
                                Text(
                                  'Precio: \$${plato.precio.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              
              const SizedBox(height: 32),
              
              /// Botón de guardar
              FilledButton.icon(
                onPressed: _isLoading ? null : _savePedido,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Guarda o actualiza el pedido
  Future<void> _savePedido() async {
    /// Valida el formulario
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    /// Crea el objeto pedido
    final pedido = Pedido(
      id: widget.pedido?.id,
      numeroMesa: _numeroMesaController.text.trim(),
      clienteId: _selectedClienteId!,
      platoId: _selectedPlatoId!,
    );

    /// Llama al provider para guardar
    final provider = context.read<PedidoProvider>();
    final success = isEditing
        ? await provider.updatePedido(pedido)
        : await provider.createPedido(pedido);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      /// Muestra mensaje de éxito y cierra la pantalla
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Pedido actualizado exitosamente'
                : 'Pedido creado exitosamente',
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
      Navigator.pop(context);
    } else {
      /// Muestra mensaje de error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al guardar'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
