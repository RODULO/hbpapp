const { onSchedule } = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();
const storage = admin.storage();

exports.deleteOldRecords = onSchedule("every 24 hours", async (event) => {
  const dias = 10;
  const ahora = new Date();
  const limite = new Date(ahora.getTime() - dias * 24 * 60 * 60 * 1000);

  const snapshot = await db
    .collection("registros")
    .where("timestamp", "<", admin.firestore.Timestamp.fromDate(limite))
    .get();

  if (snapshot.empty) {
    console.log("No hay registros para eliminar.");
    return;
  }

  const promises = [];

  snapshot.docs.forEach((doc) => {
    const data = doc.data();

    // Eliminar imágenes del Storage
    if (Array.isArray(data.imagenes)) {
      data.imagenes.forEach((url) => {
        try {
          const decodedUrl = decodeURIComponent(url.split("/o/")[1].split("?")[0]);
          const deletePromise = storage.bucket().file(decodedUrl).delete().catch((e) => {
            console.log("Error eliminando imagen:", e.message);
          });
          promises.push(deletePromise);
        } catch (e) {
          console.log("Error procesando URL:", e.message);
        }
      });
    }

    // Eliminar documento de Firestore
    const deleteDoc = doc.ref.delete().then(() => {
      console.log(`Registro eliminado: ${doc.id}`);
    });

    promises.push(deleteDoc);
  });

  await Promise.all(promises);
});
