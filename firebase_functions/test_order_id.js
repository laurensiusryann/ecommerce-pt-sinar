const midtransClient = require('midtrans-client');

let snap = new midtransClient.Snap({
  isProduction: false,
  serverKey: process.env.MIDTRANS_SERVER_KEY || "YOUR_MIDTRANS_SERVER_KEY",
  clientKey: process.env.MIDTRANS_CLIENT_KEY || "YOUR_MIDTRANS_CLIENT_KEY"
});

let parameter = {
  "transaction_details": {
    "order_id": "ORD-00099",
    "gross_amount": 30000
  }
};

snap.createTransaction(parameter)
  .then((t) => {
    console.log("SUCCESS:", t);
  })
  .catch((e) => {
    console.error("ERROR STATUS CODE:", e.statusCode);
    console.error("ERROR MESSAGE:", e.message);
    console.error("ERROR DETAILS:", e.ApiResponse);
  });
