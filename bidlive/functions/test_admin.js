const admin = require('firebase-admin');

async function seed() {
  try {
    admin.initializeApp();
    const db = admin.firestore();
    console.log("Connected to Firestore.");
    process.exit(0);
  } catch (e) {
    console.error("Error:", e.message);
    process.exit(1);
  }
}
seed();
