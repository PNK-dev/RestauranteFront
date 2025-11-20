import '../../core/constants/api_constants.dart';
import '../../domain/models/cliente.dart';
import '../datasources/api_client.dart';

/// Repositorio para operaciones CRUD de Clientes
/// Implementa la comunicación con el backend para la entidad Cliente
class ClienteRepository {
  final ApiClient _apiClient;

  /// Constructor
  ClienteRepository({ApiClient? apiClient}) 
      : _apiClient = apiClient ?? ApiClient();

  /// Obtiene todos los clientes
  /// Retorna una lista de [Cliente]
  /// Lanza [ApiException] en caso de error
  Future<List<Cliente>> getAllClientes() async {
    try {
      final response = await _apiClient.get(ApiConstants.clientesEndpoint);
      return (response as List)
          .map((json) => Cliente.fromJson(json))
          .toList();
    } catch (e) {
      throw ApiException('Error al obtener clientes: ${e.toString()}');
    }
  }

  /// Obtiene un cliente por su ID
  /// [id] ID del cliente
  /// Retorna un [Cliente]
  /// Lanza [ApiException] en caso de error
  Future<Cliente> getClienteById(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.clientesEndpoint}/$id');
      return Cliente.fromJson(response);
    } catch (e) {
      throw ApiException('Error al obtener cliente: ${e.toString()}');
    }
  }

  /// Crea un nuevo cliente
  /// [cliente] Cliente a crear
  /// Retorna el [Cliente] creado con su ID
  /// Lanza [ApiException] en caso de error
  Future<Cliente> createCliente(Cliente cliente) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.clientesEndpoint,
        cliente.toJson(),
      );
      return Cliente.fromJson(response);
    } catch (e) {
      throw ApiException('Error al crear cliente: ${e.toString()}');
    }
  }

  /// Actualiza un cliente existente
  /// [id] ID del cliente a actualizar
  /// [cliente] Nuevos datos del cliente
  /// Retorna el [Cliente] actualizado
  /// Lanza [ApiException] en caso de error
  Future<Cliente> updateCliente(int id, Cliente cliente) async {
    try {
      final response = await _apiClient.put(
        '${ApiConstants.clientesEndpoint}/$id',
        cliente.toJson(),
      );
      return Cliente.fromJson(response);
    } catch (e) {
      throw ApiException('Error al actualizar cliente: ${e.toString()}');
    }
  }

  /// Elimina un cliente
  /// [id] ID del cliente a eliminar
  /// Lanza [ApiException] en caso de error
  Future<void> deleteCliente(int id) async {
    try {
      await _apiClient.delete('${ApiConstants.clientesEndpoint}/$id');
    } catch (e) {
      throw ApiException('Error al eliminar cliente: ${e.toString()}');
    }
  }
}
