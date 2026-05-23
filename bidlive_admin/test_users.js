const https = require('https');

https.get('https://firestore.googleapis.com/v1/projects/bidlive-b3e11/databases/(default)/documents/users', (res) => {
  let data = '';
  res.on('data', chunk => data += chunk);
  res.on('end', () => {
    try {
      const json = JSON.parse(data);
      if (json.documents) {
        json.documents.forEach(doc => {
          const fields = doc.fields || {};
          const email = fields.email ? fields.email.stringValue : 'N/A';
          const name = fields.name ? fields.name.stringValue : 'N/A';
          const role = fields.role ? fields.role.stringValue : 'N/A';
          const path = doc.name;
          const uid = path.substring(path.lastIndexOf('/') + 1);
          console.log(`UID: ${uid} | Name: ${name} | Email: ${email} | Role: ${role}`);
        });
      } else {
        console.log('No documents found or error:', json);
      }
    } catch(e) {
      console.error('Parse error:', e);
      console.log('Raw data:', data);
    }
  });
}).on('error', err => console.error(err));
