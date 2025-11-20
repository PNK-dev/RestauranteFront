import 'package:flutter/material.dart';
import '../../data/datasources/api_client.dart';
import '../../data/repositories/plato_repository.dart';
import '../../domain/models/plato.dart';

/// Provider para gestión de estado de Platos
/// Maneja la lógica de presentación y estado de la UI
class PlatoProvider with ChangeNotifier {
  final PlatoRepository _repository;
  
  /// Lista de platos
  List<Plato> _platos = [];
  
  /// Estado de carga
  bool _isLoading = false;
  
  /// Mensaje de error
  String? _errorMessage;

  /// Constructor
  PlatoProvider({PlatoRepository? repository})
      : _repository = repository ?? PlatoRepository();

  /// Getters
  List<Plato> get platos => _platos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  /// Carga todos los platos desde el backend
  Future<void> loadPlatos() async {
    _setLoading(true);
    _clearError();
    
    try {
      _platos = await _repository.getAllPlatos();
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Error inesperado: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Crea un nuevo plato
  /// [plato] Plato a crear
  /// Retorna true si se creó exitosamente
  Future<bool> createPlato(Plato plato) async {
    _setLoading(true);
    _clearError();
    
    try {
      final createdPlato = await _repository.createPlato(plato);
      _platos.add(createdPlato);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Error inesperado: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Actualiza un plato existente
  /// [plato] Plato con los nuevos datos
  /// Retorna true si se actualizó exitosamente
  Future<bool> updatePlato(Plato plato) async {
    if (plato.id == null) return false;
    
    _setLoading(true);
    _clearError();
    
    try {
      final updatedPlato = await _repository.updatePlato(plato.id!, plato);
      final index = _platos.indexWhere((p) => p.id == plato.id);
      if (index != -1) {
        _platos[index] = updatedPlato;
        notifyListeners();
      }
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Error inesperado: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Elimina un plato
  /// [id] ID del plato a eliminar
  /// Retorna true si se eliminó exitosamente
  Future<bool> deletePlato(int id) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _repository.deletePlato(id);
      _platos.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Error inesperado: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Establece el estado de carga
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Establece un mensaje de error
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Limpia el mensaje de error
  void _clearError() {
    _errorMessage = null;
  }
}
