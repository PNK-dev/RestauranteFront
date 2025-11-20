import 'package:flutter/material.dart';
import '../../data/datasources/api_client.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../domain/models/cliente.dart';

/// Provider para gestión de estado de Clientes
/// Maneja la lógica de presentación y estado de la UI
class ClienteProvider with ChangeNotifier {
  final ClienteRepository _repository;
  
  /// Lista de clientes
  List<Cliente> _clientes = [];
  
  /// Estado de carga
  bool _isLoading = false;
  
  /// Mensaje de error
  String? _errorMessage;

  /// Constructor
  ClienteProvider({ClienteRepository? repository})
      : _repository = repository ?? ClienteRepository();

  /// Getters
  List<Cliente> get clientes => _clientes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  /// Carga todos los clientes desde el backend
  Future<void> loadClientes() async {
    _setLoading(true);
    _clearError();
    
    try {
      _clientes = await _repository.getAllClientes();
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Error inesperado: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Crea un nuevo cliente
  /// [cliente] Cliente a crear
  /// Retorna true si se creó exitosamente
  Future<bool> createCliente(Cliente cliente) async {
    _setLoading(true);
    _clearError();
    
    try {
      final createdCliente = await _repository.createCliente(cliente);
      _clientes.add(createdCliente);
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

  /// Actualiza un cliente existente
  /// [cliente] Cliente con los nuevos datos
  /// Retorna true si se actualizó exitosamente
  Future<bool> updateCliente(Cliente cliente) async {
    if (cliente.id == null) return false;
    
    _setLoading(true);
    _clearError();
    
    try {
      final updatedCliente = await _repository.updateCliente(cliente.id!, cliente);
      final index = _clientes.indexWhere((c) => c.id == cliente.id);
      if (index != -1) {
        _clientes[index] = updatedCliente;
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

  /// Elimina un cliente
  /// [id] ID del cliente a eliminar
  /// Retorna true si se eliminó exitosamente
  Future<bool> deleteCliente(int id) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _repository.deleteCliente(id);
      _clientes.removeWhere((c) => c.id == id);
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
