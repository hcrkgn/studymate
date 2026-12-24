const mongoose = require('mongoose');

/**
 * Connects to MongoDB using the MONGO_URI defined in backend/.env.
 */
async function connectDB() {
  const uri = process.env.MONGO_URI;

  if (!uri || uri.includes('PASTE_YOUR_MONGODB_URI_HERE') || uri.includes('<password>')) {
    throw new Error(
      'MONGO_URI is not configured in backend/.env. Please paste your MongoDB connection string.'
    );
  }

  mongoose.set('strictQuery', true);
  console.log('Connecting to MongoDB...');

  const conn = await mongoose.connect(uri, {
    serverSelectionTimeoutMS: 10000,
  });
  console.log(`MongoDB connected: ${conn.connection.host}/${conn.connection.name}`);
  return conn;
}

module.exports = connectDB;
