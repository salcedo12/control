import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/presentation/auth_bloc.dart';
import '../data/fuel_logs_repository.dart';
import 'fuel_log_detail_page.dart';

class AdminFuelLogsPage extends StatefulWidget {
  const AdminFuelLogsPage({super.key});

  @override
  State<AdminFuelLogsPage> createState() => _AdminFuelLogsPageState();
}

class _AdminFuelLogsPageState extends State<AdminFuelLogsPage> {
  final _plateCtrl = TextEditingController();

  String? _projectId; // null = todos
  String? _plate; // null/empty = sin filtro
  DateTimeRange? _range; // null = sin filtro

  @override
  void dispose() {
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range,
    ); // devuelve DateTimeRange? [web:907]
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
    final endExclusive =
        DateTime(_range!.end.year, _range!.end.month, _range!.end.day).add(
          const Duration(days: 1),
        ); // rango inclusivo por día final (endExclusive) [web:916]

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

    final repo = context.read<FuelLogsRepository>();

    final stream =
        (_projectId == null && (_plate == null || _plate!.trim().isEmpty))
        ? repo.watchAllFuelLogs()
        : repo.watchFuelLogsFiltered(projectId: _projectId, plate: _plate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cargues (Admin)'),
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                DropdownButtonFormField<String?>(
                  value: _projectId,
                  decoration: const InputDecoration(
                    labelText: 'Proyecto',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Todos')),
                    DropdownMenuItem(
                      value: 'rio_claro',
                      child: Text('Río Claro'),
                    ),
                    DropdownMenuItem(
                      value: 'canon_arizona',
                      child: Text('Cañón de Arizona'),
                    ),
                    DropdownMenuItem(
                      value: 'laguna_mar',
                      child: Text('Laguna Mar'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _projectId = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _plateCtrl,
                  decoration: InputDecoration(
                    labelText: 'Placa (exacta)',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Buscar',
                      onPressed: () =>
                          setState(() => _plate = _plateCtrl.text.trim()),
                      icon: const Icon(Icons.search),
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) =>
                      setState(() => _plate = _plateCtrl.text.trim()),
                ),

                const SizedBox(height: 10),
                if (_range != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          label: Text(
                            'Fechas: ${_fmt(_range!.start)} – ${_fmt(_range!.end)}',
                          ),
                          onDeleted: _clearDateRange,
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _projectId = null;
                        _plate = null;
                        _plateCtrl.clear();
                        _range = null;
                      });
                    },
                    child: const Text('Limpiar filtros'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          Expanded(
            child: StreamBuilder<List<FuelLog>>(
              stream: stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Falta un índice de Firestore para este filtro.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Solución: abre el link que sale en el Logcat y crea el índice (Create).',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final logs = _applyDateFilter(snapshot.data!);
                if (logs.isEmpty) {
                  return const Center(child: Text('No hay resultados'));
                }

                return ListView.separated(
                  itemCount: logs.length,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (context, i) {
                    final l = logs[i];
                    final date = l.createdAt?.toString() ?? '...';
                    return ListTile(
                      title: Text(l.plate),
                      subtitle: Text(
                        '${l.projectName} • $date\nUID: ${l.createdByUid}',
                      ),
                      isThreeLine: true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FuelLogDetailPage(log: l),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
