const jwt = require('jsonwebtoken');
const User = require('../models/User');

/**
 * Extracts and verifies a Bearer JWT token from the Authorization header.
 */
function extractToken(req) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return null;
  }
  return authHeader.split(' ')[1];
}

/**
 * Middleware that requires a valid JWT token.
 * Attaches the authenticated user document to req.user.
 */
async function protect(req, res, next) {
  try {
    const token = extractToken(req);
    if (!token) {
      return res.status(401).json({
        message: 'Authentication required. Please log in.',
      });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await User.findById(decoded.id);

    if (!user) {
      return res.status(401).json({
        message: 'User associated with this session no longer exists.',
      });
    }

    req.user = user;
    next();
  } catch (err) {
    if (err.name === 'TokenExpiredError') {
      return res.status(401).json({
        message: 'Your session has expired. Please log in again.',
      });
    }
    return res.status(401).json({
      message: 'Invalid authentication token.',
    });
  }
}

/**
 * Optional auth middleware: attaches req.user if a valid token is present,
 * otherwise continues without failing.
 */
async function optionalAuth(req, _res, next) {
  try {
    const token = extractToken(req);
    if (token) {
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      const user = await User.findById(decoded.id);
      if (user) {
        req.user = user;
      }
    }
  } catch (_err) {
    // Ignore invalid/expired optional tokens so public reads still succeed
  }
  next();
}

module.exports = { protect, optionalAuth };
