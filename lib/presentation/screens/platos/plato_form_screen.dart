import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/plato.dart';
import '../../providers/plato_provider.dart';

/// Pantalla de formulario para crear/editar platos
class PlatoFormScreen extends StatefulWidget {
  /// Plato a editar (null si es creación)
  final Plato? plato;

  const PlatoFormScreen({super.key, this.plato});

  @override
  State<PlatoFormScreen> createState() => _PlatoFormScreenState();
}

class _PlatoFormScreenState extends State<PlatoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _precioController;
  bool _isLoading = false;

  /// Indica si es modo edición
  bool get isEditing => widget.plato != null;

  @override
  void initState() {
    super.initState();
    /// Inicializa los controladores con los datos del plato si existe
    _nombreController = TextEditingController(text: widget.plato?.nombre ?? '');
    _descripcionController = TextEditingController(text: widget.plato?.descripcion ?? '');
    _precioController = TextEditingController(
      text: widget.plato?.precio.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Plato' : 'Nuevo Plato'),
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
                  hintText: 'Ingresa el nombre del plato',
                  prefixIcon: Icon(Icons.restaurant_menu),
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
              
              /// Campo de descripción
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Describe el plato (opcional)',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              
              /// Campo de precio
              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  hintText: 'Ingresa el precio',
                  prefixIcon: Icon(Icons.attach_money),
                  suffixText: 'USD',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El precio es obligatorio';
                  }
                  final precio = double.tryParse(value);
                  if (precio == null || precio <= 0) {
                    return 'Ingresa un precio válido mayor a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              
              /// Botón de guardar
              FilledButton.icon(
                onPressed: _isLoading ? null : _savePlato,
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

  /// Guarda o actualiza el plato
  Future<void> _savePlato() async {
    /// Valida el formulario
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    /// Crea el objeto plato
    final plato = Plato(
      id: widget.plato?.id,
      nombre: _nombreController.text.trim(),
      descripcion: _descripcionController.text.trim().isEmpty 
          ? null 
          : _descripcionController.text.trim(),
      precio: double.parse(_precioController.text.trim()),
    );

    /// Llama al provider para guardar
    final provider = context.read<PlatoProvider>();
    final success = isEditing
        ? await provider.updatePlato(plato)
        : await provider.createPlato(plato);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      /// Muestra mensaje de éxito y cierra la pantalla
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Plato actualizado exitosamente'
                : 'Plato creado exitosamente',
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
