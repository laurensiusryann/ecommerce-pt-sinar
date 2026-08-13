const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

async function getUser() {
  try {
    const user = await admin.auth().getUser("qiHQrIXMeqR7c9ydGPNOQfSQ6Vq2");
    console.log("USER:", JSON.stringify(user, null, 2));
  } catch (e) {
    console.error("ERROR:", e);
  }
}

getUser();
