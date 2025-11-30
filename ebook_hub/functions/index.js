const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.getSignedPdfUrl = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "Sign in required",
    );
  }

  const {path, bookId} = data;
  if (!path) {
    throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing path",
    );
  }

  const db = admin.firestore();
  if (bookId) {
    const book = await db.collection("books").doc(bookId).get();
    if (!book.exists) {
      throw new functions.https.HttpsError(
          "not-found",
          "Book not found",
      );
    }

    const isFree = book.get("isFree");
    if (!isFree) {
      const q = await db
          .collection("rentals")
          .where("userId", "==", context.auth.uid)
          .where("bookId", "==", bookId)
          .where("status", "==", "active")
          .limit(1)
          .get();

      if (q.empty) {
        throw new functions.https.HttpsError(
            "permission-denied",
            "No active rental",
        );
      }

      const endAt = q.docs[0].get("endAt").toDate();
      if (new Date() > endAt) {
        await q.docs[0].ref.update({status: "expired"});
        throw new functions.https.HttpsError(
            "permission-denied",
            "Rental expired",
        );
      }
    }
  }

  const bucket = admin.storage().bucket();
  const [url] = await bucket
      .file(path)
      .getSignedUrl({
        action: "read",
        expires: Date.now() + 5 * 60 * 1000,
        contentType: "application/pdf",
      });

  return {url};
});
