import 'package:flutter/material.dart';
import '../../data/datasources/api_client.dart';
import '../../data/repositories/pedido_repository.dart';
import '../../domain/models/pedido.dart';

/// Provider para gestión de estado de Pedidos
/// Maneja la lógica de presentación y estado de la UI
class PedidoProvider with ChangeNotifier {
  final PedidoRepository _repository;
  
  /// Lista de pedidos
  List<Pedido> _pedidos = [];
  
  /// Estado de carga
  bool _isLoading = false;
  
  /// Mensaje de error
  String? _errorMessage;

  /// Constructor
  PedidoProvider({PedidoRepository? repository})
      : _repository = repository ?? PedidoRepository();

  /// Getters
  List<Pedido> get pedidos => _pedidos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  /// Carga todos los pedidos desde el backend
  Future<void> loadPedidos() async {
    _setLoading(true);
    _clearError();
    
    try {
      _pedidos = await _repository.getAllPedidos();
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Error inesperado: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Crea un nuevo pedido
  /// [pedido] Pedido a crear
  /// Retorna true si se creó exitosamente
  Future<bool> createPedido(Pedido pedido) async {
    _setLoading(true);
    _clearError();
    
    try {
      final createdPedido = await _repository.createPedido(pedido);
      _pedidos.add(createdPedido);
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

  /// Actualiza un pedido existente
  /// [pedido] Pedido con los nuevos datos
  /// Retorna true si se actualizó exitosamente
  Future<bool> updatePedido(Pedido pedido) async {
    if (pedido.id == null) return false;
    
    _setLoading(true);
    _clearError();
    
    try {
      final updatedPedido = await _repository.updatePedido(pedido.id!, pedido);
      final index = _pedidos.indexWhere((p) => p.id == pedido.id);
      if (index != -1) {
        _pedidos[index] = updatedPedido;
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

  /// Elimina un pedido
  /// [id] ID del pedido a eliminar
  /// Retorna true si se eliminó exitosamente
  Future<bool> deletePedido(int id) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _repository.deletePedido(id);
      _pedidos.removeWhere((p) => p.id == id);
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
