const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");
const midtransClient = require('midtrans-client');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const orderIdDoc = "E8rFSFUPuuw15IJ4c5U6"; // The document ID of the order we saw in print_last_order

async function run() {
  try {
    const orderRef = admin.firestore().collection('orders').doc(orderIdDoc);
    const orderDoc = await orderRef.get();

    if (!orderDoc.exists) {
      console.log('Order not found');
      return;
    }

    const orderData = orderDoc.data();

    // Inisialisasi Midtrans Client
    let snap = new midtransClient.Snap({
      isProduction: false,
      serverKey: process.env.MIDTRANS_SERVER_KEY || "YOUR_MIDTRANS_SERVER_KEY",
      clientKey: process.env.MIDTRANS_CLIENT_KEY || "YOUR_MIDTRANS_CLIENT_KEY"
    });

    let parameter = {
      "transaction_details": {
        "order_id": orderData.orderId,
        "gross_amount": orderData.total
      },
      "credit_card": {
        "secure": true
      },
      "customer_details": {
        "first_name": orderData.customerName,
        "email": null // test null email
      },
      "item_details": orderData.items.map(item => ({
        "id": item.productId,
        "price": item.price,
        "quantity": item.quantity,
        "name": item.productName
      }))
    };

    console.log("Parameter sent to Midtrans:", JSON.stringify(parameter, null, 2));

    const transaction = await snap.createTransaction(parameter);
    console.log("SUCCESS:", transaction);

  } catch (error) {
    console.error('Midtrans Full Error:', error.stack || error);
    console.error('Midtrans Error Message:', error.message);
    if (error.statusCode) console.error('Midtrans Status Code:', error.statusCode);
    if (error.ApiResponse) console.error('Midtrans ApiResponse:', JSON.stringify(error.ApiResponse));
  }
}

run();
