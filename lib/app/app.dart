import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';
import '../models/task_item.dart';
import '../screens/home_page.dart';
import '../screens/calendar_page.dart';
import '../screens/tasks_page.dart';
import '../screens/new_task_page.dart' as nueva_tarea;

class MobileOrganizerApp extends StatelessWidget {
  const MobileOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tasky',
      theme: TemaApp.temaClaro,
      home: const PantallaPrincipal(),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _EstadoPantallaPrincipal();
}

class _EstadoPantallaPrincipal extends State<PantallaPrincipal> {
  int indiceSeleccionado = 0;

  late List<Tarea> tareas;

  @override
  void initState() {
    super.initState();

    tareas = [];
  }

  void alternarTarea(Tarea tarea) {
    setState(() {
      tarea.estaCompletada = !tarea.estaCompletada;
    });
  }

  void agregarTarea(Tarea tarea) {
    setState(() {
      tareas.add(tarea);
    });
  }

  void editarTarea(Tarea tareaOriginal, Tarea tareaActualizada) {
    final indice = tareas.indexOf(tareaOriginal);

    if (indice != -1) {
      setState(() {
        tareas[indice] = tareaActualizada;
      });
    }
  }

  void eliminarTarea(Tarea tarea) {
    setState(() {
      tareas.remove(tarea);
    });
  }

  void abrirNuevaTarea() {
    setState(() {
      indiceSeleccionado = 3;
    });
  }

  Widget obtenerPaginaActual() {
    switch (indiceSeleccionado) {
      case 0:
        return PaginaInicio(
          tareas: tareas,
          alAgregarTarea: abrirNuevaTarea,
          alAlternarTarea: alternarTarea,
          alVerMas: () {
            setState(() {
              indiceSeleccionado = 2;
            });
          },
        );

      case 1:
        return PaginaCalendario(tareas: tareas);

      case 2:
        return PaginaTareas(
          tareas: tareas,
          alAlternarTarea: alternarTarea,
          alAgregarTarea: abrirNuevaTarea,
          alEditarTarea: editarTarea,
          alEliminarTarea: eliminarTarea,
        );

      case 3:
        return nueva_tarea.PaginaNuevaTarea(
          alGuardar: (tarea) {
            agregarTarea(tarea);

            setState(() {
              indiceSeleccionado = 0;
            });
          },
        );

      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: obtenerPaginaActual(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: indiceSeleccionado,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.moradoClaro,
        onDestinationSelected: (indice) {
          setState(() {
            indiceSeleccionado = indice;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendario',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tareas',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Agregar',
          ),
        ],
      ),
    );
  }
}
