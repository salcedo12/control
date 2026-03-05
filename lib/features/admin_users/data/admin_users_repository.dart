import 'package:cloud_functions/cloud_functions.dart';

class AdminUsersRepository {
  AdminUsersRepository(this._functions);

  final FirebaseFunctions _functions;

  Future<String> createWorker({
    required String name,
    required String email,
    required String password,
    required String projectId,
  }) async {
    final callable = _functions.httpsCallable('createWorker');
    final res = await callable.call(<String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'projectId': projectId.trim(),
    });

    final data = Map<String, dynamic>.from(res.data as Map);
    return data['uid'] as String;
  }

  Future<void> setWorkerProject({
    required String uid,
    required String projectId,
  }) async {
    final callable = _functions.httpsCallable('setWorkerProject');
    await callable.call(<String, dynamic>{
      'uid': uid,
      'projectId': projectId.trim(),
    });
  }
}
