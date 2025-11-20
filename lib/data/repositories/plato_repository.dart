import '../../core/constants/api_constants.dart';
import '../../domain/models/plato.dart';
import '../datasources/api_client.dart';

/// Repositorio para operaciones CRUD de Platos
/// Implementa la comunicación con el backend para la entidad Plato
class PlatoRepository {
  final ApiClient _apiClient;

  /// Constructor
  PlatoRepository({ApiClient? apiClient}) 
      : _apiClient = apiClient ?? ApiClient();

  /// Obtiene todos los platos
  /// Retorna una lista de [Plato]
  /// Lanza [ApiException] en caso de error
  Future<List<Plato>> getAllPlatos() async {
    try {
      final response = await _apiClient.get(ApiConstants.platosEndpoint);
      return (response as List)
          .map((json) => Plato.fromJson(json))
          .toList();
    } catch (e) {
      throw ApiException('Error al obtener platos: ${e.toString()}');
    }
  }

  /// Obtiene un plato por su ID
  /// [id] ID del plato
  /// Retorna un [Plato]
  /// Lanza [ApiException] en caso de error
  Future<Plato> getPlatoById(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.platosEndpoint}/$id');
      return Plato.fromJson(response);
    } catch (e) {
      throw ApiException('Error al obtener plato: ${e.toString()}');
    }
  }

  /// Crea un nuevo plato
  /// [plato] Plato a crear
  /// Retorna el [Plato] creado con su ID
  /// Lanza [ApiException] en caso de error
  Future<Plato> createPlato(Plato plato) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.platosEndpoint,
        plato.toJson(),
      );
      return Plato.fromJson(response);
    } catch (e) {
      throw ApiException('Error al crear plato: ${e.toString()}');
    }
  }

  /// Actualiza un plato existente
  /// [id] ID del plato a actualizar
  /// [plato] Nuevos datos del plato
  /// Retorna el [Plato] actualizado
  /// Lanza [ApiException] en caso de error
  Future<Plato> updatePlato(int id, Plato plato) async {
    try {
      final response = await _apiClient.put(
        '${ApiConstants.platosEndpoint}/$id',
        plato.toJson(),
      );
      return Plato.fromJson(response);
    } catch (e) {
      throw ApiException('Error al actualizar plato: ${e.toString()}');
    }
  }

  /// Elimina un plato
  /// [id] ID del plato a eliminar
  /// Lanza [ApiException] en caso de error
  Future<void> deletePlato(int id) async {
    try {
      await _apiClient.delete('${ApiConstants.platosEndpoint}/$id');
    } catch (e) {
      throw ApiException('Error al eliminar plato: ${e.toString()}');
    }
  }
}
