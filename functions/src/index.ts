import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

admin.initializeApp();

async function assertAdmin(uid: string) {
  const snap = await admin.firestore().collection("users").doc(uid).get();

  if (!snap.exists) {
    throw new HttpsError("permission-denied", "Perfil admin no existe");
  }

  const role = snap.get("role");
  const active = snap.get("active");

  if (active === false) {
    throw new HttpsError("permission-denied", "Admin desactivado");
  }
  if (role !== "admin") {
    throw new HttpsError("permission-denied", "No eres admin");
  }
}

export const createWorker = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Debes iniciar sesión");
  }
  await assertAdmin(request.auth.uid);

  const data = request.data as {
    name?: string;
    email?: string;
    password?: string;
    projectId?: string;
  };

  const name = String(data.name ?? "").trim();
  const email = String(data.email ?? "").trim();
  const password = String(data.password ?? "");
  const projectId = String(data.projectId ?? "").trim();

  if (!name || !email || password.length < 6 || !projectId) {
    throw new HttpsError("invalid-argument", "Datos incompletos");
  }

  const userRecord = await admin.auth().createUser({
    email,
    password,
    displayName: name,
  });

  await admin.firestore().collection("users").doc(userRecord.uid).set({
    name,
    email,
    role: "worker",
    projectId,
    active: true,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { uid: userRecord.uid };
});

export const setWorkerProject = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Debes iniciar sesión");
  }
  await assertAdmin(request.auth.uid);

  const data = request.data as { uid?: string; projectId?: string };

  const uid = String(data.uid ?? "").trim();
  const projectId = String(data.projectId ?? "").trim();

  if (!uid || !projectId) {
    throw new HttpsError("invalid-argument", "Datos incompletos");
  }

  await admin.firestore().collection("users").doc(uid).update({ projectId });
  return { ok: true };
});
