/// Modelo de dominio para Cliente
/// Representa un cliente del restaurante
class Cliente {
  /// ID único del cliente
  final int? id;
  
  /// Nombre del cliente
  final String nombre;
  
  /// Teléfono del cliente
  final String telefono;

  /// Constructor
  Cliente({
    this.id,
    required this.nombre,
    required this.telefono,
  });

  /// Crea una instancia desde JSON
  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nombre: json['nombre'],
      telefono: json['telefono'],
    );
  }

  /// Convierte la instancia a JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'telefono': telefono,
    };
  }

  /// Crea una copia con campos modificados
  Cliente copyWith({
    int? id,
    String? nombre,
    String? telefono,
  }) {
    return Cliente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
    );
  }
}
