import 'cliente.dart';
import 'plato.dart';

/// Modelo de dominio para Pedido
/// Representa un pedido realizado por un cliente
class Pedido {
  /// ID único del pedido
  final int? id;
  
  /// Número de mesa
  final String numeroMesa;
  
  /// ID del cliente que realizó el pedido
  final int clienteId;
  
  /// ID del plato solicitado
  final int platoId;
  
  /// Información completa del cliente (opcional, para visualización)
  final Cliente? cliente;
  
  /// Información completa del plato (opcional, para visualización)
  final Plato? plato;

  /// Constructor
  Pedido({
    this.id,
    required this.numeroMesa,
    required this.clienteId,
    required this.platoId,
    this.cliente,
    this.plato,
  });

  /// Crea una instancia desde JSON
  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      numeroMesa: json['numeroMesa'],
      clienteId: json['clienteId'],
      platoId: json['platoId'],
      cliente: json['cliente'] != null 
          ? Cliente.fromJson(json['cliente']) 
          : null,
      plato: json['plato'] != null 
          ? Plato.fromJson(json['plato']) 
          : null,
    );
  }

  /// Convierte la instancia a JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'numeroMesa': numeroMesa,
      'clienteId': clienteId,
      'platoId': platoId,
    };
  }

  /// Crea una copia con campos modificados
  Pedido copyWith({
    int? id,
    String? numeroMesa,
    int? clienteId,
    int? platoId,
    Cliente? cliente,
    Plato? plato,
  }) {
    return Pedido(
      id: id ?? this.id,
      numeroMesa: numeroMesa ?? this.numeroMesa,
      clienteId: clienteId ?? this.clienteId,
      platoId: platoId ?? this.platoId,
      cliente: cliente ?? this.cliente,
      plato: plato ?? this.plato,
    );
  }
}
