import '../../core/constants/api_constants.dart';
import '../../domain/models/pedido.dart';
import '../datasources/api_client.dart';

/// Repositorio para operaciones CRUD de Pedidos
/// Implementa la comunicación con el backend para la entidad Pedido
class PedidoRepository {
  final ApiClient _apiClient;

  /// Constructor
  PedidoRepository({ApiClient? apiClient}) 
      : _apiClient = apiClient ?? ApiClient();

  /// Obtiene todos los pedidos
  /// Retorna una lista de [Pedido] con información de cliente y plato
  /// Lanza [ApiException] en caso de error
  Future<List<Pedido>> getAllPedidos() async {
    try {
      final response = await _apiClient.get(ApiConstants.pedidosEndpoint);
      return (response as List)
          .map((json) => Pedido.fromJson(json))
          .toList();
    } catch (e) {
      throw ApiException('Error al obtener pedidos: ${e.toString()}');
    }
  }

  /// Obtiene un pedido por su ID
  /// [id] ID del pedido
  /// Retorna un [Pedido] con información completa
  /// Lanza [ApiException] en caso de error
  Future<Pedido> getPedidoById(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.pedidosEndpoint}/$id');
      return Pedido.fromJson(response);
    } catch (e) {
      throw ApiException('Error al obtener pedido: ${e.toString()}');
    }
  }

  /// Crea un nuevo pedido
  /// [pedido] Pedido a crear
  /// Retorna el [Pedido] creado con su ID
  /// Lanza [ApiException] en caso de error
  Future<Pedido> createPedido(Pedido pedido) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.pedidosEndpoint,
        pedido.toJson(),
      );
      return Pedido.fromJson(response);
    } catch (e) {
      throw ApiException('Error al crear pedido: ${e.toString()}');
    }
  }

  /// Actualiza un pedido existente
  /// [id] ID del pedido a actualizar
  /// [pedido] Nuevos datos del pedido
  /// Retorna el [Pedido] actualizado
  /// Lanza [ApiException] en caso de error
  Future<Pedido> updatePedido(int id, Pedido pedido) async {
    try {
      final response = await _apiClient.put(
        '${ApiConstants.pedidosEndpoint}/$id',
        pedido.toJson(),
      );
      return Pedido.fromJson(response);
    } catch (e) {
      throw ApiException('Error al actualizar pedido: ${e.toString()}');
    }
  }

  /// Elimina un pedido
  /// [id] ID del pedido a eliminar
  /// Lanza [ApiException] en caso de error
  Future<void> deletePedido(int id) async {
    try {
      await _apiClient.delete('${ApiConstants.pedidosEndpoint}/$id');
    } catch (e) {
      throw ApiException('Error al eliminar pedido: ${e.toString()}');
    }
  }
}
