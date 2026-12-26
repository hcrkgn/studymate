require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const connectDB = require('./config/db');
const authRoutes = require('./routes/authRoutes');
const groupRoutes = require('./routes/groupRoutes');
const { notFoundHandler, errorHandler } = require('./middleware/errorHandler');

const app = express();
const PORT = process.env.PORT || 5000;

if (!process.env.JWT_SECRET) {
  console.error('FATAL ERROR: JWT_SECRET is not defined in backend/.env');
  process.exit(1);
}

// Security headers & CORS
app.use(helmet());
app.use(
  cors({
    origin: process.env.CORS_ORIGIN === '*' ? true : process.env.CORS_ORIGIN?.split(','),
    credentials: true,
  })
);
app.use(express.json({ limit: '1mb' }));

// Root info endpoint so opening the Render URL directly does not return 404
app.get('/', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'StudyMate API',
    message:
      'StudyMate REST API is running. Use the Flutter app to access the interface.',
    health: '/api/health',
    endpoints: {
      auth: '/api/auth',
      groups: '/api/groups',
    },
  });
});

// Health check endpoint (useful during live demo & debugging)
app.get('/api/health', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'StudyMate API',
    timestamp: new Date().toISOString(),
  });
});

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/groups', groupRoutes);

// Error handlers
app.use(notFoundHandler);
app.use(errorHandler);

// Connect to MongoDB then start listening
async function startServer() {
  try {
    await connectDB();
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`StudyMate API running on http://localhost:${PORT}`);
      console.log(`Health check: http://localhost:${PORT}/api/health`);
    });
  } catch (err) {
    console.error('Failed to start server:', err.message);
    process.exit(1);
  }
}

startServer();
