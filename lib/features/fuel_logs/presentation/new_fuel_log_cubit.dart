import 'dart:io';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../auth/data/profile_repository.dart';
import '../data/fuel_logs_repository.dart';

part 'new_fuel_log_state.dart';

class NewFuelLogCubit extends Cubit<NewFuelLogState> {
  NewFuelLogCubit(this._repo, this._profileRepo)
    : super(const NewFuelLogState());

  final FuelLogsRepository _repo;
  final ProfileRepository _profileRepo;

  void setPlate(String v) => emit(state.copyWith(plate: v));

  void setPhoto(File file) => emit(state.copyWith(photoFile: file));

  void clearPhoto() => emit(state.copyWith(clearPhoto: true));
  void setSignature(Uint8List pngBytes) =>
      emit(state.copyWith(signaturePng: pngBytes));

  void clearSignature() => emit(state.copyWith(clearSignature: true));

  Future<void> submit({required String uid}) async {
    emit(state.copyWith(loading: true, error: null, successId: null));

    try {
      final profile = await _profileRepo.getProfile(uid);

      if (!profile.active) throw Exception("Cuenta desactivada");
      if (profile.role != "worker")
        throw Exception("Solo worker puede crear cargues");

      final plate = state.plate.trim();
      if (plate.isEmpty) throw Exception("Placa requerida");
      if (state.photoFile == null) throw Exception("Foto requerida");
      if (state.signaturePng == null) throw Exception("Firma requerida");

      final id = await _repo.createFuelLog(
        uid: uid,
        createdByName: profile.name,
        projectId: profile.projectId,
        projectName: _projectNameFromId(profile.projectId),
        plate: plate,
        photoFile: state.photoFile!,
        signaturePng: state.signaturePng!,
      );

      emit(state.copyWith(loading: false, successId: id));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  String _projectNameFromId(String projectId) {
    switch (projectId) {
      case "rio_claro":
        return "Río Claro";
      case "canon_arizona":
        return "Cañón de Arizona";
      case "laguna_mar":
        return "Laguna Mar";
      default:
        return projectId;
    }
  }
}
