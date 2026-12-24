/**
 * Handles requests to unknown routes.
 */
function notFoundHandler(req, res) {
  res.status(404).json({
    message: `Route not found: ${req.method} ${req.originalUrl}`,
  });
}

/**
 * Centralized Express error handler.
 * Translates Mongoose errors into clean, user-friendly HTTP responses
 * without leaking sensitive stack traces.
 */
function errorHandler(err, _req, res, _next) {
  console.error('API Error:', err.message);

  // Invalid MongoDB ObjectId format
  if (err.name === 'CastError') {
    return res.status(400).json({
      message: 'Invalid resource ID format.',
    });
  }

  // Mongoose schema validation error
  if (err.name === 'ValidationError') {
    const messages = Object.values(err.errors).map((e) => e.message);
    return res.status(400).json({
      message: messages[0] || 'Validation failed.',
      errors: messages,
    });
  }

  // Duplicate unique field (e.g. email already registered)
  if (err.code === 11000) {
    const field = Object.keys(err.keyValue || {})[0] || 'field';
    return res.status(409).json({
      message: `This ${field} is already in use.`,
    });
  }

  // Malformed JSON body
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({
      message: 'Invalid JSON request body.',
    });
  }

  const statusCode = err.statusCode || 500;
  res.status(statusCode).json({
    message:
      statusCode === 500
        ? 'An unexpected server error occurred.'
        : err.message,
  });
}

module.exports = { notFoundHandler, errorHandler };
