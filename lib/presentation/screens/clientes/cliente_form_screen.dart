import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/cliente.dart';
import '../../providers/cliente_provider.dart';

/// Pantalla de formulario para crear/editar clientes
class ClienteFormScreen extends StatefulWidget {
  /// Cliente a editar (null si es creación)
  final Cliente? cliente;

  const ClienteFormScreen({super.key, this.cliente});

  @override
  State<ClienteFormScreen> createState() => _ClienteFormScreenState();
}

class _ClienteFormScreenState extends State<ClienteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _telefonoController;
  bool _isLoading = false;

  /// Indica si es modo edición
  bool get isEditing => widget.cliente != null;

  @override
  void initState() {
    super.initState();
    /// Inicializa los controladores con los datos del cliente si existe
    _nombreController = TextEditingController(text: widget.cliente?.nombre ?? '');
    _telefonoController = TextEditingController(text: widget.cliente?.telefono ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Cliente' : 'Nuevo Cliente'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /// Campo de nombre
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ingresa el nombre del cliente',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              
              /// Campo de teléfono
              TextFormField(
                controller: _telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  hintText: 'Ingresa el teléfono',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El teléfono es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              
              /// Botón de guardar
              FilledButton.icon(
                onPressed: _isLoading ? null : _saveCliente,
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

  /// Guarda o actualiza el cliente
  Future<void> _saveCliente() async {
    /// Valida el formulario
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    /// Crea el objeto cliente
    final cliente = Cliente(
      id: widget.cliente?.id,
      nombre: _nombreController.text.trim(),
      telefono: _telefonoController.text.trim(),
    );

    /// Llama al provider para guardar
    final provider = context.read<ClienteProvider>();
    final success = isEditing
        ? await provider.updateCliente(cliente)
        : await provider.createCliente(cliente);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      /// Muestra mensaje de éxito y cierra la pantalla
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Cliente actualizado exitosamente'
                : 'Cliente creado exitosamente',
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
