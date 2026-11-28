import 'package:flutter/material.dart';

enum PrioridadTarea { alta, media, baja }

extension ExtensionPrioridadTarea on PrioridadTarea {
  String get nombreVisible {
    switch (this) {
      case PrioridadTarea.baja:
        return 'Baja';
      case PrioridadTarea.media:
        return 'Media';
      case PrioridadTarea.alta:
        return 'Alta';
    }
  }
}

class Tarea {
  final String titulo;
  final DateTime fecha;
  final String hora;
  final PrioridadTarea prioridad;
  final Color color;
  final String descripcion;
  bool estaCompletada;

  Tarea({
    required this.titulo,
    required this.fecha,
    required this.hora,
    required this.prioridad,
    required this.color,
    this.descripcion = '',
    this.estaCompletada = false,
  });
}
