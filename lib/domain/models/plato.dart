/// Modelo de dominio para Plato
/// Representa un plato del menú del restaurante
class Plato {
  /// ID único del plato
  final int? id;
  
  /// Nombre del plato
  final String nombre;
  
  /// Descripción del plato
  final String? descripcion;
  
  /// Precio del plato
  final double precio;

  /// Constructor
  Plato({
    this.id,
    required this.nombre,
    this.descripcion,
    required this.precio,
  });

  /// Crea una instancia desde JSON
  factory Plato.fromJson(Map<String, dynamic> json) {
    return Plato(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      precio: (json['precio'] as num).toDouble(),
    );
  }

  /// Convierte la instancia a JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
    };
  }

  /// Crea una copia con campos modificados
  Plato copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    double? precio,
  }) {
    return Plato(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
    );
  }
}
