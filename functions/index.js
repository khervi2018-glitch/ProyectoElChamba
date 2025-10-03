const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

// Función para enviar notificación cuando se crea un mensaje en la colección "messages"
exports.sendChatNotification = functions.firestore
  .document("messages/{messageId}")
  .onCreate(async (snap, context) => {
    const message = snap.data();
    const receiverId = message.receiverId;
    const senderName = message.senderName || "Nuevo mensaje";

    try {
      // Obtener el token del usuario receptor
      const userDoc = await admin.firestore().collection("users").doc(receiverId).get();
      const userData = userDoc.data();
      const token = userData?.fcmToken;

      if (!token) {
        console.log(`El usuario ${receiverId} no tiene token de notificación`);
        return null;
      }

      // Construir el payload de la notificación
      const payload = {
        notification: {
          title: senderName,
          body: message.text || "Nuevo mensaje recibido",
        },
        data: {
          senderId: message.senderId,
          receiverId: receiverId,
        },
      };

      // Enviar notificación
      await admin.messaging().sendToDevice(token, payload);
      console.log("Notificación enviada a", receiverId);

      return null;
    } catch (error) {
      console.error("Error al enviar notificación:", error);
      return null;
    }
  });
