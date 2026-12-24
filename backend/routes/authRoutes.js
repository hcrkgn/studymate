const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const { protect } = require('../middleware/auth');

const router = express.Router();

function createToken(user) {
  return jwt.sign(
    { id: user._id.toString(), role: user.role },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );
}

// POST /api/auth/register
router.post('/register', async (req, res, next) => {
  try {
    const { name, email, password, department } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({
        message: 'Name, email, and password are required.',
      });
    }

    if (typeof password !== 'string' || password.length < 6) {
      return res.status(400).json({
        message: 'Password must be at least 6 characters long.',
      });
    }

    const normalizedEmail = email.toString().trim().toLowerCase();
    const existing = await User.findOne({ email: normalizedEmail });
    if (existing) {
      return res.status(409).json({
        message: 'An account with this email already exists.',
      });
    }

    // Hash password with bcrypt (salt rounds = 10)
    const passwordHash = await bcrypt.hash(password, 10);

    const user = await User.create({
      name: name.toString().trim(),
      email: normalizedEmail,
      passwordHash,
      department: department ? department.toString().trim() : 'Computer Engineering',
      role: 'student',
    });

    const token = createToken(user);

    res.status(201).json({
      token,
      user: user.toJSON(),
    });
  } catch (err) {
    next(err);
  }
});

// POST /api/auth/login
router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        message: 'Email and password are required.',
      });
    }

    const normalizedEmail = email.toString().trim().toLowerCase();
    // Explicitly select passwordHash because it has select: false in schema
    const user = await User.findOne({ email: normalizedEmail }).select('+passwordHash');

    if (!user) {
      return res.status(401).json({
        message: 'Invalid email or password.',
      });
    }

    const isMatch = await bcrypt.compare(password.toString(), user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({
        message: 'Invalid email or password.',
      });
    }

    const token = createToken(user);

    res.json({
      token,
      user: user.toJSON(),
    });
  } catch (err) {
    next(err);
  }
});

// GET /api/auth/me (protected)
router.get('/me', protect, async (req, res) => {
  res.json({
    user: req.user.toJSON(),
  });
});

// PUT /api/auth/me (protected)
router.put('/me', protect, async (req, res, next) => {
  try {
    const { name, department } = req.body;

    if (name !== undefined) {
      const trimmed = name.toString().trim();
      if (trimmed.length < 2) {
        return res.status(400).json({
          message: 'Name must be at least 2 characters.',
        });
      }
      req.user.name = trimmed;
    }

    if (department !== undefined) {
      req.user.department = department.toString().trim();
    }

    await req.user.save();

    res.json({
      user: req.user.toJSON(),
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
