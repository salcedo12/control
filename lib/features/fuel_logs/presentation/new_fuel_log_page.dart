import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

import '../../auth/presentation/auth_bloc.dart';
import '../../auth/data/profile_repository.dart';
import '../data/fuel_logs_repository.dart';
import 'new_fuel_log_cubit.dart';

class NewFuelLogPage extends StatelessWidget {
  const NewFuelLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NewFuelLogCubit(
        context.read<FuelLogsRepository>(),
        context.read<ProfileRepository>(),
      ),
      child: const _NewFuelLogView(),
    );
  }
}

class _NewFuelLogView extends StatefulWidget {
  const _NewFuelLogView();

  @override
  State<_NewFuelLogView> createState() => _NewFuelLogViewState();
}

class _NewFuelLogViewState extends State<_NewFuelLogView> {
  final _plateCtrl = TextEditingController();
  final _picker = ImagePicker();
  final _sigKey = GlobalKey<SfSignaturePadState>();

  @override
  void dispose() {
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final xfile = await _picker.pickImage(source: ImageSource.camera);
    debugPrint('xfile: ${xfile?.path}');
    if (xfile == null) return;

    final f = File(xfile.path);
    debugPrint('file exists: ${f.existsSync()} path=${f.path}');
    context.read<NewFuelLogCubit>().setPhoto(f);
  }

  Future<Uint8List?> _signatureToPngBytes() async {
    final state = _sigKey.currentState;
    if (state == null) return null;

    final ui.Image img = await state.toImage(
      pixelRatio: 3.0,
    ); // ejemplo Syncfusion [web:355]
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _saveSignature() async {
    final bytes = await _signatureToPngBytes();
    if (bytes == null || bytes.isEmpty) return;
    context.read<NewFuelLogCubit>().setSignature(bytes);
  }

  void _clearSignaturePad() {
    _sigKey.currentState?.clear();
    context.read<NewFuelLogCubit>().clearSignature();
  }

  Future<void> _submit() async {
    final authState = context.read<AuthBloc>().state;
    final uid = authState.user?.uid;
    if (uid == null) return;

    await _saveSignature(); // guardamos la firma actual antes de enviar
    await context.read<NewFuelLogCubit>().submit(uid: uid);

    final st = context.read<NewFuelLogCubit>().state;
    if (mounted && st.successId != null) {
      Navigator.pop(context); // vuelve al home worker
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewFuelLogCubit, NewFuelLogState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text("Nuevo cargue")),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _plateCtrl,
                decoration: const InputDecoration(
                  labelText: "Placa",
                  border: OutlineInputBorder(),
                ),
                onChanged: context.read<NewFuelLogCubit>().setPlate,
              ),
              const SizedBox(height: 16),

              // Foto
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: state.loading ? null : _takePhoto,
                      child: const Text("Tomar foto"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (state.photoFile != null)
                    IconButton(
                      onPressed: state.loading
                          ? null
                          : () => context.read<NewFuelLogCubit>().clearPhoto(),
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (state.photoFile != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    state.photoFile!,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 16),

              // Firma
              Text(
                "Firma (trabajador)",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: SfSignaturePad(
                  key: _sigKey,
                  backgroundColor: Colors.white,
                  strokeColor: Colors.black,
                  minimumStrokeWidth: 2.0,
                  maximumStrokeWidth: 4.0,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: state.loading ? null : _clearSignaturePad,
                      child: const Text("Limpiar firma"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: state.loading ? null : _saveSignature,
                      child: const Text("Guardar firma"),
                    ),
                  ),
                ],
              ),
              if (state.signaturePng != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    "Firma capturada ✅ (${state.signaturePng!.length} bytes)",
                  ),
                ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: state.loading ? null : _submit,
                  child: state.loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Guardar cargue"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
