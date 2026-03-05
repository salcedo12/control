import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/admin_users_repository.dart';

class CreateWorkerPage extends StatefulWidget {
  const CreateWorkerPage({super.key});

  @override
  State<CreateWorkerPage> createState() => _CreateWorkerPageState();
}

class _CreateWorkerPageState extends State<CreateWorkerPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _projectId = TextEditingController(text: 'rio_claro');

  bool loading = false;
  String? msg;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _projectId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      loading = true;
      msg = null;
    });
    try {
      final repo = context.read<AdminUsersRepository>();
      final uid = await repo.createWorker(
        name: _name.text,
        email: _email.text,
        password: _pass.text,
        projectId: _projectId.text,
      );
      setState(() => msg = 'Creado ✅ uid=$uid');
    } catch (e) {
      setState(() => msg = 'Error: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear trabajador')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Correo'),
            ),
            TextField(
              controller: _pass,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
            ),
            TextField(
              controller: _projectId,
              decoration: const InputDecoration(
                labelText: 'ProjectId (rio_claro, canon_arizona, laguna_mar)',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Crear'),
              ),
            ),
            if (msg != null) ...[const SizedBox(height: 12), Text(msg!)],
          ],
        ),
      ),
    );
  }
}
