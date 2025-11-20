import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../../core/constants/api_constants.dart';

/// Cliente HTTP para comunicación con la API REST
/// Maneja todas las peticiones HTTP y errores de red
class ApiClient {
  final http.Client _client;
  final Logger _logger = Logger();

  /// Constructor
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  /// Realiza una petición GET
  /// [endpoint] URL del endpoint
  /// Retorna el cuerpo de la respuesta decodificado
  /// Lanza [ApiException] en caso de error
  Future<dynamic> get(String endpoint) async {
    try {
      _logger.d('GET Request: $endpoint');
      
      final response = await _client
          .get(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      _logger.d('GET Response: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _logger.e('GET Error: $e');
      throw ApiException('Error de conexión: ${e.toString()}');
    }
  }

  /// Realiza una petición POST
  /// [endpoint] URL del endpoint
  /// [body] Cuerpo de la petición
  /// Retorna el cuerpo de la respuesta decodificado
  /// Lanza [ApiException] en caso de error
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      _logger.d('POST Request: $endpoint');
      _logger.d('POST Body: $body');
      
      final response = await _client
          .post(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      _logger.d('POST Response: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _logger.e('POST Error: $e');
      throw ApiException('Error de conexión: ${e.toString()}');
    }
  }

  /// Realiza una petición PUT
  /// [endpoint] URL del endpoint
  /// [body] Cuerpo de la petición
  /// Retorna el cuerpo de la respuesta decodificado
  /// Lanza [ApiException] en caso de error
  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      _logger.d('PUT Request: $endpoint');
      _logger.d('PUT Body: $body');
      
      final response = await _client
          .put(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      _logger.d('PUT Response: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _logger.e('PUT Error: $e');
      throw ApiException('Error de conexión: ${e.toString()}');
    }
  }

  /// Realiza una petición DELETE
  /// [endpoint] URL del endpoint
  /// Lanza [ApiException] en caso de error
  Future<void> delete(String endpoint) async {
    try {
      _logger.d('DELETE Request: $endpoint');
      
      final response = await _client
          .delete(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      _logger.d('DELETE Response: ${response.statusCode}');
      
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException('Error al eliminar: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('DELETE Error: $e');
      throw ApiException('Error de conexión: ${e.toString()}');
    }
  }

  /// Maneja la respuesta HTTP y extrae el cuerpo
  /// Lanza [ApiException] si el código de estado indica error
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return json.decode(response.body);
    } else {
      // Intenta extraer el mensaje de error del servidor
      String errorMessage = 'Error del servidor';
      try {
        final errorBody = json.decode(response.body);
        errorMessage = errorBody['message'] ?? errorMessage;
      } catch (_) {
        errorMessage = 'Error ${response.statusCode}';
      }
      throw ApiException(errorMessage);
    }
  }

  /// Cierra el cliente HTTP
  void dispose() {
    _client.close();
  }
}

/// Excepción personalizada para errores de API
class ApiException implements Exception {
  final String message;
  
  ApiException(this.message);
  
  @override
  String toString() => message;
}
