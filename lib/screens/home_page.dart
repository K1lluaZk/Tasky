import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../app/theme/app_colors.dart';
import '../widgets/activity_card.dart';

class PaginaInicio extends StatelessWidget {
  final List<Tarea> tareas;
  final VoidCallback alAgregarTarea;
  final Function(Tarea) alAlternarTarea;
  final VoidCallback alVerMas;

  const PaginaInicio({
    super.key,
    required this.tareas,
    required this.alAgregarTarea,
    required this.alAlternarTarea,
    required this.alVerMas,
  });

  void mostrarDetallesTarea(BuildContext context, Tarea tarea) {
    final textoPrioridad = tarea.prioridad.nombreVisible;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.fondo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            tarea.titulo,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: AppColors.oscuro,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fecha: ${tarea.fecha.day}/${tarea.fecha.month}/${tarea.fecha.year}',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 12),
              Text('Hora: ${tarea.hora}', style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 12),
              Text(
                'Prioridad: $textoPrioridad',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Text(
                    'Color de la tarea:',
                    style: TextStyle(fontSize: 15),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 25,
                    height: 25,
                    decoration: BoxDecoration(
                      color: tarea.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cerrar',
                style: TextStyle(color: AppColors.morado),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                alAlternarTarea(tarea);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.morado,
                foregroundColor: AppColors.blanco,
              ),
              child: const Text('Completar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tareasCompletadas = tareas
        .where((tarea) => tarea.estaCompletada)
        .length;

    final tareasPendientes = tareas
        .where((tarea) => !tarea.estaCompletada)
        .toList();

    final progreso = tareas.isEmpty ? 0.0 : tareasCompletadas / tareas.length;

    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola fulano ',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: AppColors.oscuro,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Organiza tu día y alcanza tus metas',
                    style: TextStyle(
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      color: AppColors.oscuro,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.inicioDegradado, AppColors.finDegradado],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 105,
                      height: 105,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: CircularProgressIndicator(
                              value: progreso,
                              strokeWidth: 10,
                              backgroundColor: Colors.white.withAlpha(130),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.morado,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          const Icon(
                            Icons.check,
                            color: AppColors.morado,
                            size: 53,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(progreso * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 43,
                              fontWeight: FontWeight.w300,
                              fontStyle: FontStyle.italic,
                              color: AppColors.oscuro,
                            ),
                          ),
                          const Text(
                            'DE TUS TAREAS',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.oscuro,
                            ),
                          ),
                          const Text(
                            'COMPLETADAS',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.oscuro,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.bar_chart_rounded,
                      size: 53,
                      color: AppColors.morado,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 55),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Próximas actividades',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: AppColors.oscuro,
                    ),
                  ),
                  TextButton(
                    onPressed: alAgregarTarea,
                    child: const Text(
                      'Añadir +',
                      style: TextStyle(
                        color: AppColors.morado,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (tareasPendientes.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: AppColors.blanco,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'No tienes tareas pendientes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.morado,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.blanco,
                    borderRadius: BorderRadius.circular(23),
                  ),
                  child: Column(
                    children: tareasPendientes.take(3).map((tarea) {
                      return TarjetaActividad(
                        tarea: tarea,
                        estilo: EstiloTarjetaActividad.inicio,
                        alTocar: () {
                          mostrarDetallesTarea(context, tarea);
                        },
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: alVerMas,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.morado,
                    foregroundColor: AppColors.blanco,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ver más tareas',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
