const fs = require('fs');
const path = require('path');

// Create uploads directories if they don't exist
const uploadsDir = path.join(__dirname, 'uploads');
const constanciasDir = path.join(uploadsDir, 'constancias');
const comprobantesDir = path.join(uploadsDir, 'comprobantes');

try {
  if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir, { recursive: true });
    console.log('[v0] Created uploads directory');
  }

  if (!fs.existsSync(constanciasDir)) {
    fs.mkdirSync(constanciasDir, { recursive: true });
    console.log('[v0] Created uploads/constancias directory');
  }

  if (!fs.existsSync(comprobantesDir)) {
    fs.mkdirSync(comprobantesDir, { recursive: true });
    console.log('[v0] Created uploads/comprobantes directory');
  }
} catch (err) {
  console.error('[ERROR] Failed to create upload directories:', err);
  process.exit(1);
}
