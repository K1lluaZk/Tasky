import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../app/theme/app_colors.dart';

enum EstiloTarjetaActividad { inicio, calendario, tareas }

class TarjetaActividad extends StatelessWidget {
  final Tarea tarea;
  final EstiloTarjetaActividad estilo;
  final VoidCallback? alTocar;
  final VoidCallback? alAlternar;
  final VoidCallback? alVer;
  final VoidCallback? alEditar;
  final VoidCallback? alEliminar;

  const TarjetaActividad({
    super.key,
    required this.tarea,
    this.estilo = EstiloTarjetaActividad.tareas,
    this.alTocar,
    this.alAlternar,
    this.alVer,
    this.alEditar,
    this.alEliminar,
  });

  @override
  Widget build(BuildContext context) {
    switch (estilo) {
      case EstiloTarjetaActividad.inicio:
        return _tarjetaInicio();
      case EstiloTarjetaActividad.calendario:
        return _tarjetaCalendario();
      case EstiloTarjetaActividad.tareas:
        return _tarjetaTareas();
    }
  }

  Widget _tarjetaInicio() {
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.moradoClaro, width: 1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: tarea.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tarea.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: AppColors.oscuro,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Día ${tarea.fecha.day}/${tarea.fecha.month} · ${tarea.hora}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.morado, size: 27),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaCalendario() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.blanco,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.moradoClaro),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.moradoClaro,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.event_note, color: AppColors.morado),
        ),
        title: Text(
          tarea.titulo,
          style: const TextStyle(
            color: AppColors.oscuro,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          tarea.hora,
          style: const TextStyle(
            color: AppColors.textoSecundario,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _tarjetaTareas() {
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.blanco,
        border: Border(
          bottom: BorderSide(color: AppColors.moradoClaro, width: 2),
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: tarea.estaCompletada,
            activeColor: AppColors.morado,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            onChanged: alAlternar == null ? null : (_) => alAlternar!(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tarea.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: AppColors.oscuro,
                    decoration: tarea.estaCompletada
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Día · ${tarea.hora}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.morado,
              size: 27,
            ),
            color: AppColors.fondo,
            onSelected: (opcion) {
              if (opcion == 'ver') {
                alVer?.call();
              } else if (opcion == 'editar') {
                alEditar?.call();
              } else if (opcion == 'eliminar') {
                alEliminar?.call();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'ver',
                child: Row(
                  children: [
                    Icon(Icons.visibility, color: AppColors.morado),
                    SizedBox(width: 10),
                    Text('Ver más'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'editar',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: AppColors.morado),
                    SizedBox(width: 10),
                    Text('Editar'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'eliminar',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: AppColors.morado),
                    SizedBox(width: 10),
                    Text('Eliminar'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
