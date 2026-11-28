import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../app/theme/app_colors.dart';
import '../widgets/activity_card.dart';

class PaginaCalendario extends StatefulWidget {
  final List<Tarea> tareas;

  const PaginaCalendario({super.key, required this.tareas});

  @override
  State<PaginaCalendario> createState() => _EstadoPaginaCalendario();
}

class _EstadoPaginaCalendario extends State<PaginaCalendario> {
  DateTime fechaSeleccionada = DateTime.now();

  void cambiarMes(int cantidad) {
    setState(() {
      fechaSeleccionada = DateTime(
        fechaSeleccionada.year,
        fechaSeleccionada.month + cantidad,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final primerDia = DateTime(
      fechaSeleccionada.year,
      fechaSeleccionada.month,
      1,
    );

    final diasDelMes = DateTime(
      fechaSeleccionada.year,
      fechaSeleccionada.month + 1,
      0,
    ).day;

    final desplazamiento = primerDia.weekday - 1;

    final tareasSeleccionadas = widget.tareas.where((tarea) {
      return tarea.fecha.year == fechaSeleccionada.year &&
          tarea.fecha.month == fechaSeleccionada.month &&
          tarea.fecha.day == fechaSeleccionada.day;
    }).toList();

    const diasSemana = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];

    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.fondo,
        elevation: 0,
        title: const Text(
          'Calendario',
          style: TextStyle(
            color: AppColors.oscuro,
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.blanco,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.moradoClaro),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => cambiarMes(-1),
                        icon: const Icon(Icons.chevron_left),
                        color: AppColors.morado,
                      ),
                      Column(
                        children: [
                          Text(
                            meses[fechaSeleccionada.month - 1],
                            style: const TextStyle(
                              color: AppColors.oscuro,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${fechaSeleccionada.year}',
                            style: const TextStyle(
                              color: AppColors.textoSecundario,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => cambiarMes(1),
                        icon: const Icon(Icons.chevron_right),
                        color: AppColors.morado,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: diasSemana.map((dia) {
                      return Expanded(
                        child: Center(
                          child: Text(
                            dia,
                            style: const TextStyle(
                              color: AppColors.morado,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: desplazamiento + diasDelMes,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 4,
                          childAspectRatio: 0.85,
                        ),
                    itemBuilder: (context, indice) {
                      if (indice < desplazamiento) {
                        return const SizedBox();
                      }

                      final dia = indice - desplazamiento + 1;
                      final estaSeleccionado = fechaSeleccionada.day == dia;

                      final tieneTarea = widget.tareas.any((tarea) {
                        return tarea.fecha.year == fechaSeleccionada.year &&
                            tarea.fecha.month == fechaSeleccionada.month &&
                            tarea.fecha.day == dia;
                      });

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            fechaSeleccionada = DateTime(
                              fechaSeleccionada.year,
                              fechaSeleccionada.month,
                              dia,
                            );
                          });
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: estaSeleccionado
                                    ? AppColors.morado
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Text(
                                '$dia',
                                style: TextStyle(
                                  color: estaSeleccionado
                                      ? AppColors.blanco
                                      : AppColors.oscuro,
                                  fontWeight: estaSeleccionado
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: tieneTarea
                                    ? (estaSeleccionado
                                          ? AppColors.morado
                                          : AppColors.rosado)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Actividades del día',
                    style: const TextStyle(
                      color: AppColors.oscuro,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.moradoClaro,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${fechaSeleccionada.day} ${meses[fechaSeleccionada.month - 1]}',
                    style: const TextStyle(
                      color: AppColors.morado,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (tareasSeleccionadas.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.moradoSuave,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 34,
                      color: AppColors.morado,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'No hay tareas para este día',
                      style: TextStyle(
                        color: AppColors.oscuro,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Disfruta de tu tiempo libre.',
                      style: TextStyle(
                        color: AppColors.textoSecundario,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...tareasSeleccionadas.map(
                (tarea) => TarjetaActividad(
                  tarea: tarea,
                  estilo: EstiloTarjetaActividad.calendario,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
