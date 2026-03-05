import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/presentation/auth_bloc.dart';
import '../data/fuel_logs_repository.dart';
import 'new_fuel_log_page.dart';
import 'fuel_log_detail_page.dart';

class WorkerHomePage extends StatefulWidget {
  const WorkerHomePage({super.key});

  @override
  State<WorkerHomePage> createState() => _WorkerHomePageState();
}

class _WorkerHomePageState extends State<WorkerHomePage> {
  DateTimeRange? _range;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range,
    ); // picker de rango [web:907]
    if (picked != null) setState(() => _range = picked);
  }

  void _clearDateRange() => setState(() => _range = null);

  String _fmt(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  List<FuelLog> _applyDateFilter(List<FuelLog> logs) {
    if (_range == null) return logs;

    final start = DateTime(
      _range!.start.year,
      _range!.start.month,
      _range!.start.day,
    );
    final endExclusive = DateTime(
      _range!.end.year,
      _range!.end.month,
      _range!.end.day,
    ).add(const Duration(days: 1)); // incluir todo el último día [web:916]

    return logs.where((l) {
      final d = l.createdAt;
      if (d == null) return false;
      return !d.isBefore(start) && d.isBefore(endExclusive);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.select((AuthBloc b) => b.state.user?.uid);
    if (uid == null)
      return const Scaffold(body: Center(child: Text('No auth')));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis cargues'),
        actions: [
          IconButton(
            tooltip: 'Filtrar por fechas',
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range),
          ),
          if (_range != null)
            IconButton(
              tooltip: 'Quitar filtro de fechas',
              onPressed: _clearDateRange,
              icon: const Icon(Icons.clear),
            ),
          IconButton(
            tooltip: 'Salir',
            onPressed: () =>
                context.read<AuthBloc>().add(AuthLogoutRequested()),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const NewFuelLogPage())),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<FuelLog>>(
        stream: context.read<FuelLogsRepository>().watchMyFuelLogs(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final logs = _applyDateFilter(snapshot.data!);
          if (logs.isEmpty) {
            return const Center(child: Text('Aún no hay registros'));
          }

          return Column(
            children: [
              if (_range != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      label: Text(
                        'Fechas: ${_fmt(_range!.start)} – ${_fmt(_range!.end)}',
                      ),
                      onDeleted: _clearDateRange,
                    ),
                  ),
                ),
              const Divider(height: 0),
              Expanded(
                child: ListView.separated(
                  itemCount: logs.length,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (context, i) {
                    final l = logs[i];
                    final date = l.createdAt?.toString() ?? '...';
                    return ListTile(
                      title: Text(l.plate),
                      subtitle: Text('${l.projectName} • $date'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FuelLogDetailPage(log: l),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
