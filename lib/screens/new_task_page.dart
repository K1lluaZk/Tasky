import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../app/theme/app_colors.dart';

class PaginaNuevaTarea extends StatefulWidget {
  final Function(Tarea) alGuardar;

  const PaginaNuevaTarea({super.key, required this.alGuardar});

  @override
  State<PaginaNuevaTarea> createState() => _EstadoPaginaNuevaTarea();
}

class _EstadoPaginaNuevaTarea extends State<PaginaNuevaTarea> {
  final controladorTitulo = TextEditingController();
  final controladorDescripcion = TextEditingController();

  DateTime fechaSeleccionada = DateTime.now();
  TimeOfDay horaSeleccionada = TimeOfDay.now();
  PrioridadTarea prioridadSeleccionada = PrioridadTarea.baja;

  Color obtenerColorPrioridad(PrioridadTarea prioridad) {
    switch (prioridad) {
      case PrioridadTarea.baja:
        return AppColors.nuevaTareaPrioridadBaja;
      case PrioridadTarea.media:
        return AppColors.nuevaTareaPrioridadMedia;
      case PrioridadTarea.alta:
        return AppColors.nuevaTareaPrioridadAlta;
    }
  }

  @override
  void dispose() {
    controladorTitulo.dispose();
    controladorDescripcion.dispose();
    super.dispose();
  }

  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (fecha != null) {
      setState(() {
        fechaSeleccionada = fecha;
      });
    }
  }

  Future<void> seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: horaSeleccionada,
    );

    if (hora != null) {
      setState(() {
        horaSeleccionada = hora;
      });
    }
  }

  void guardarTarea() {
    if (controladorTitulo.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa el título de la tarea.')),
      );
      return;
    }

    final tarea = Tarea(
      titulo: controladorTitulo.text.trim(),
      fecha: fechaSeleccionada,
      hora: horaSeleccionada.format(context),
      prioridad: prioridadSeleccionada,
      color: obtenerColorPrioridad(prioridadSeleccionada),
      descripcion: controladorDescripcion.text.trim(),
    );

    widget.alGuardar(tarea);
  }

  Widget tituloSeccion(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.oscuro,
        ),
      ),
    );
  }

  Widget botonPrioridad(
    String etiqueta,
    PrioridadTarea prioridad,
    Color fondo,
    Color colorIcono,
  ) {
    final estaSeleccionada = prioridadSeleccionada == prioridad;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            prioridadSeleccionada = prioridad;
          });
        },
        child: Container(
          height: 55,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: fondo,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: estaSeleccionada ? colorIcono : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: colorIcono,
                child: const Icon(
                  Icons.priority_high,
                  color: AppColors.blanco,
                  size: 19,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  etiqueta,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.oscuro,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration decoracionEntrada(String textoAyuda) {
    return InputDecoration(hintText: textoAyuda);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 35, 20, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nueva tarea',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: AppColors.oscuro,
                    ),
                  ),
                  GestureDetector(
                    onTap: guardarTarea,
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: const BoxDecoration(
                        color: AppColors.morado,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: AppColors.blanco,
                        size: 35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: controladorTitulo,
                decoration: decoracionEntrada('Para ingresar tarea...'),
              ),
              const SizedBox(height: 40),
              tituloSeccion('Prioridad:'),
              Row(
                children: [
                  botonPrioridad(
                    'Baja',
                    PrioridadTarea.baja,
                    AppColors.fondoPrioridadBaja,
                    AppColors.nuevaTareaPrioridadBaja,
                  ),
                  botonPrioridad(
                    'Media',
                    PrioridadTarea.media,
                    AppColors.fondoPrioridadMedia,
                    AppColors.nuevaTareaPrioridadMedia,
                  ),
                  botonPrioridad(
                    'Alta',
                    PrioridadTarea.alta,
                    AppColors.fondoPrioridadAlta,
                    AppColors.nuevaTareaPrioridadAlta,
                  ),
                ],
              ),
              const SizedBox(height: 35),
              tituloSeccion('Fecha límite:'),
              GestureDetector(
                onTap: seleccionarFecha,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.fondoEntrada,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: AppColors.morado,
                        size: 27,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${fechaSeleccionada.day}/${fechaSeleccionada.month}/${fechaSeleccionada.year}',
                          style: const TextStyle(
                            fontSize: 17,
                            color: AppColors.oscuro,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.edit_outlined,
                        color: AppColors.morado,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: seleccionarHora,
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: AppColors.morado),
                    const SizedBox(width: 10),
                    Text(
                      horaSeleccionada.format(context),
                      style: const TextStyle(
                        fontSize: 17,
                        color: AppColors.oscuro,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.edit_outlined,
                      color: AppColors.morado,
                      size: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              tituloSeccion('Descripción:'),
              TextField(
                controller: controladorDescripcion,
                maxLines: 3,
                textAlign: TextAlign.center,
                decoration: decoracionEntrada('Para ingresar detalle...'),
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
