const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function getRecentOrder() {
  try {
    const snapshot = await db.collection("orders").orderBy("createdAt", "desc").limit(1).get();
    if (snapshot.empty) {
      console.log("No orders found");
      return;
    }
    const doc = snapshot.docs[0];
    console.log("DOCUMENT ID:", doc.id);
    console.log("ORDER DATA:", JSON.stringify(doc.data(), null, 2));
  } catch (e) {
    console.error("ERROR:", e);
  }
}

getRecentOrder();
