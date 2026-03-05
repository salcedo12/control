part of 'new_fuel_log_cubit.dart';

class NewFuelLogState extends Equatable {
  const NewFuelLogState({
    this.plate = "",
    this.photoFile,
    this.signaturePng,
    this.loading = false,
    this.error,
    this.successId,
  });

  final String plate;
  final File? photoFile;
  final Uint8List? signaturePng;
  final bool loading;
  final String? error;
  final String? successId;

  NewFuelLogState copyWith({
    String? plate,
    File? photoFile,
    Uint8List? signaturePng,
    bool? loading,
    String? error,
    String? successId,
    bool clearPhoto = false,
    bool clearSignature = false,
  }) {
    return NewFuelLogState(
      plate: plate ?? this.plate,
      photoFile: clearPhoto ? null : (photoFile ?? this.photoFile),
      signaturePng: clearSignature ? null : (signaturePng ?? this.signaturePng),
      loading: loading ?? this.loading,
      error: error,
      successId: successId,
    );
  }

  @override
  List<Object?> get props => [
    plate,
    photoFile?.path,
    signaturePng?.length,
    loading,
    error,
    successId,
  ];
}
