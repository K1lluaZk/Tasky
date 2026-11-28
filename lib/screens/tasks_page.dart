import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../app/theme/app_colors.dart';
import '../widgets/activity_card.dart';

class PaginaTareas extends StatefulWidget {
  final List<Tarea> tareas;
  final Function(Tarea) alAlternarTarea;
  final VoidCallback alAgregarTarea;
  final Function(Tarea, Tarea) alEditarTarea;
  final Function(Tarea) alEliminarTarea;

  const PaginaTareas({
    super.key,
    required this.tareas,
    required this.alAlternarTarea,
    required this.alAgregarTarea,
    required this.alEditarTarea,
    required this.alEliminarTarea,
  });

  @override
  State<PaginaTareas> createState() => _EstadoPaginaTareas();
}

class _EstadoPaginaTareas extends State<PaginaTareas> {
  String filtroSeleccionado = 'Pendientes';

  Color obtenerColorPrioridad(PrioridadTarea prioridad) {
    switch (prioridad) {
      case PrioridadTarea.baja:
        return AppColors.tareasPrioridadBaja;
      case PrioridadTarea.media:
        return AppColors.tareasPrioridadMedia;
      case PrioridadTarea.alta:
        return AppColors.tareasPrioridadAlta;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tareasPendientes = widget.tareas
        .where((tarea) => !tarea.estaCompletada)
        .toList();
    final tareasCompletadas = widget.tareas
        .where((tarea) => tarea.estaCompletada)
        .toList();

    final List<Tarea> tareasVisibles;

    if (filtroSeleccionado == 'Pendientes') {
      tareasVisibles = tareasPendientes;
    } else if (filtroSeleccionado == 'Completadas') {
      tareasVisibles = tareasCompletadas;
    } else {
      tareasVisibles = widget.tareas;
    }

    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              const Text(
                'Mis tareas',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.oscuro,
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(child: _botonFiltro('Ver todo', 'Todas', null)),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _botonFiltro(
                      'Pendientes',
                      'Pendientes',
                      tareasPendientes.length,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _botonFiltro(
                      'Completadas',
                      'Completadas',
                      tareasCompletadas.length,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 55),
              Expanded(
                child: tareasVisibles.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay tareas para mostrar',
                          style: TextStyle(
                            color: AppColors.textoSecundario,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: tareasVisibles.length,
                        itemBuilder: (context, indice) {
                          final tarea = tareasVisibles[indice];
                          return _tarjetaTarea(tarea);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.alAgregarTarea,
        backgroundColor: AppColors.morado,
        foregroundColor: AppColors.blanco,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  Widget _botonFiltro(String etiqueta, String filtro, int? cantidad) {
    final estaSeleccionado = filtroSeleccionado == filtro;

    return GestureDetector(
      onTap: () {
        setState(() {
          filtroSeleccionado = filtro;
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
        decoration: BoxDecoration(
          color: estaSeleccionado
              ? AppColors.moradoClaro
              : AppColors.fondoBoton,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          cantidad == null ? etiqueta : '$etiqueta ($cantidad)',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: estaSeleccionado ? FontWeight.bold : FontWeight.normal,
            color: AppColors.oscuro,
          ),
        ),
      ),
    );
  }

  void mostrarDetallesTarea(Tarea tarea) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.fondo,
          title: const Text(
            'Detalles de la tarea',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.oscuro,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tarea.titulo,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.oscuro,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Fecha: ${tarea.fecha.day}/${tarea.fecha.month}/${tarea.fecha.year}',
                ),
                const SizedBox(height: 10),
                Text('Hora: ${tarea.hora}'),
                const SizedBox(height: 10),
                Text('Prioridad: ${tarea.prioridad.nombreVisible}'),
                const SizedBox(height: 10),
                Text(
                  'Estado: ${tarea.estaCompletada ? "Completada" : "Pendiente"}',
                ),
                if (tarea.descripcion.trim().isNotEmpty) ...[
                  const SizedBox(height: 15),
                  const Text(
                    'Descripción:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(tarea.descripcion),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cerrar',
                style: TextStyle(color: AppColors.morado),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> editarTarea(Tarea tarea) async {
    String tituloEditado = tarea.titulo;
    String horaEditada = tarea.hora;
    String descripcionEditada = tarea.descripcion;
    PrioridadTarea prioridadEditada = tarea.prioridad;

    final tareaActualizada = await showDialog<Tarea>(
      context: context,
      builder: (contextDialogo) {
        return StatefulBuilder(
          builder: (context, actualizarEstadoDialogo) {
            return AlertDialog(
              backgroundColor: AppColors.fondo,
              title: const Text(
                'Editar tarea',
                style: TextStyle(color: AppColors.oscuro),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: tituloEditado,
                      onChanged: (valor) {
                        tituloEditado = valor;
                      },
                      decoration: _decoracionEntrada('Título'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: horaEditada,
                      onChanged: (valor) {
                        horaEditada = valor;
                      },
                      decoration: _decoracionEntrada('Hora'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: descripcionEditada,
                      maxLines: 3,
                      onChanged: (valor) {
                        descripcionEditada = valor;
                      },
                      decoration: _decoracionEntrada(
                        'Descripción',
                        ayuda: 'Escribe una descripción (opcional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PrioridadTarea>(
                      initialValue: prioridadEditada,
                      decoration: _decoracionEntrada('Prioridad'),
                      items: PrioridadTarea.values.map((prioridad) {
                        return DropdownMenuItem(
                          value: prioridad,
                          child: Row(
                            children: [
                              Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: obtenerColorPrioridad(prioridad),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(prioridad.nombreVisible),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (valor) {
                        if (valor != null) {
                          actualizarEstadoDialogo(() {
                            prioridadEditada = valor;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(contextDialogo),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: AppColors.textoSecundario),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.morado,
                    foregroundColor: AppColors.blanco,
                  ),
                  onPressed: () {
                    if (tituloEditado.trim().isEmpty) {
                      return;
                    }

                    Navigator.pop(
                      contextDialogo,
                      Tarea(
                        titulo: tituloEditado.trim(),
                        descripcion: descripcionEditada.trim(),
                        fecha: tarea.fecha,
                        hora: horaEditada.trim(),
                        prioridad: prioridadEditada,
                        color: obtenerColorPrioridad(prioridadEditada),
                        estaCompletada: tarea.estaCompletada,
                      ),
                    );
                  },
                  child: const Text('Guardar cambios'),
                ),
              ],
            );
          },
        );
      },
    );

    if (tareaActualizada != null && mounted) {
      widget.alEditarTarea(tarea, tareaActualizada);
    }
  }

  InputDecoration _decoracionEntrada(String etiqueta, {String? ayuda}) {
    return InputDecoration(labelText: etiqueta, hintText: ayuda);
  }

  Future<void> eliminarTarea(Tarea tarea) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.fondo,
          title: const Text(
            'Eliminar tarea',
            style: TextStyle(color: AppColors.oscuro),
          ),
          content: const Text(
            '¿Estás seguro de que deseas eliminar esta tarea?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: AppColors.textoSecundario),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.morado,
                foregroundColor: AppColors.blanco,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true && mounted) {
      widget.alEliminarTarea(tarea);
    }
  }

  Widget _tarjetaTarea(Tarea tarea) {
    return TarjetaActividad(
      tarea: tarea,
      estilo: EstiloTarjetaActividad.tareas,
      alAlternar: () {
        widget.alAlternarTarea(tarea);
      },
      alVer: () {
        mostrarDetallesTarea(tarea);
      },
      alEditar: () {
        editarTarea(tarea);
      },
      alEliminar: () {
        eliminarTarea(tarea);
      },
    );
  }
}
