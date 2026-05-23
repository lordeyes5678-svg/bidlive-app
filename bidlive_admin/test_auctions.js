const https = require('https');

https.get('https://firestore.googleapis.com/v1/projects/bidlive-b3e11/databases/(default)/documents/auctions', (res) => {
  let data = '';
  res.on('data', chunk => data += chunk);
  res.on('end', () => {
    try {
      const json = JSON.parse(data);
      if (json.documents) {
        json.documents.forEach(doc => {
          const fields = doc.fields || {};
          const title = fields.title ? fields.title.stringValue : 'N/A';
          const status = fields.status ? fields.status.stringValue : 'N/A';
          const bidCount = fields.bidCount ? fields.bidCount.integerValue : '0';
          const currentBid = fields.currentBid ? fields.currentBid.doubleValue || fields.currentBid.integerValue : '0';
          const path = doc.name;
          const id = path.substring(path.lastIndexOf('/') + 1);
          console.log(`ID: ${id} | Title: ${title} | Status: ${status} | Bids: ${bidCount} | Current Bid: ${currentBid}`);
        });
      } else {
        console.log('No auctions found or error:', json);
      }
    } catch(e) {
      console.error('Parse error:', e);
      console.log('Raw data:', data);
    }
  });
}).on('error', err => console.error(err));
