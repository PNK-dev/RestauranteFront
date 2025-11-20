/// Constantes de configuración de la API
/// Define las URLs base y endpoints del backend
class ApiConstants {
  /// URL base del servidor backend
  /// Para emulador Android usa: http://10.0.2.2:8080/api
  /// Para dispositivo físico usa: http://TU_IP:8080/api (ej: http://192.168.1.100:8080/api)
  /// Para iOS Simulator usa: http://localhost:8080/api
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  
  /// Endpoints de la API
  static const String clientesEndpoint = '$baseUrl/clientes';
  static const String platosEndpoint = '$baseUrl/platos';
  static const String pedidosEndpoint = '$baseUrl/pedidos';
  
  /// Timeout para las peticiones HTTP (en segundos)
  static const int timeoutSeconds = 30;
}
