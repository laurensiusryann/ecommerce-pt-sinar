const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function run() {
  try {
    const snapshot = await db.collection("orders").limit(10).get();
    console.log(`Total orders in snapshot: ${snapshot.size}`);
    snapshot.docs.forEach(doc => {
      const data = doc.data();
      console.log(`- ID: ${doc.id}, orderId: ${data.orderId}, customer: ${data.customerName}, total: ${data.total}, items: ${JSON.stringify(data.items)}`);
    });
  } catch (e) {
    console.error("ERROR:", e);
  }
}

run();
