const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendBookingPushNotification = onDocumentCreated(
  "notifications/{notificationId}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      return;
    }

    const notification = snapshot.data();
    const userUid = notification?.user_uid;
    if (!userUid) {
      logger.warn("Notification has no user_uid", { id: snapshot.id });
      return;
    }

    const [userDoc, providerDoc] = await Promise.all([
      admin.firestore().collection("users").doc(userUid).get(),
      admin.firestore().collection("providers").doc(userUid).get(),
    ]);

    const tokens = [
      ...(userDoc.data()?.fcm_tokens ?? []),
      ...(providerDoc.data()?.fcm_tokens ?? []),
    ].filter((token, index, all) => Boolean(token) && all.indexOf(token) === index);

    if (!tokens.length) {
      logger.info("No FCM tokens found for notification", {
        notificationId: snapshot.id,
        userUid,
      });
      return;
    }

    const title = notification.push_title || notification.title || "Auto Care";
    const body =
      notification.push_body ||
      notification.message ||
      "You have a new booking update.";

    const response = await admin.messaging().sendEachForMulticast({
      tokens,
      notification: { title, body },
      data: {
        bookingId: String(notification.booking_id || ""),
        providerUid: String(notification.provider_uid || ""),
        type: String(notification.type || "booking_update"),
        title,
        body,
        click_action: "FLUTTER_NOTIFICATION_CLICK",
      },
      android: {
        priority: "high",
        notification: {
          channelId: "auto_care_booking_updates",
          sound: "default",
        },
      },
      apns: {
        payload: {
          aps: {
            sound: "default",
          },
        },
      },
    });

    const invalidTokens = [];
    response.responses.forEach((result, index) => {
      if (!result.success) {
        const code = result.error?.code || "";
        logger.error("Failed to send push notification", {
          token: tokens[index],
          code,
          message: result.error?.message,
        });

        if (
          code === "messaging/registration-token-not-registered" ||
          code === "messaging/invalid-registration-token"
        ) {
          invalidTokens.push(tokens[index]);
        }
      }
    });

    if (invalidTokens.length) {
      await Promise.all([
        userDoc.ref.set(
          { fcm_tokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens) },
          { merge: true }
        ),
        providerDoc.exists
          ? providerDoc.ref.set(
              {
                fcm_tokens: admin.firestore.FieldValue.arrayRemove(
                  ...invalidTokens
                ),
              },
              { merge: true }
            )
          : Promise.resolve(),
      ]);
    }
  }
);
