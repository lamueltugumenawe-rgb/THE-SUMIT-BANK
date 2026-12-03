
const express = require('express');
const bcrypt = require('bcryptjs');
const pool = require('../config/db');

const router = express.Router();

// LOGIN
router.post('/login', async (req, res) => {
    try {
        const { username, password } = req.body;

        if (!username || !password) {
            return res.status(400).json({
                status: 'error',
                message: 'Username and password are required'
            });
        }

        const [users] = await pool.execute(
            `SELECT user_id, username, password_hash, role
             FROM users
             WHERE username = ?`,
            [username.trim()]
        );

        if (users.length === 0) {
            return res.status(401).json({
                status: 'error',
                message: 'Invalid username or password'
            });
        }

        const user = users[0];

        const validPassword = await bcrypt.compare(
            password,
            user.password_hash
        );

        if (!validPassword) {
            return res.status(401).json({
                status: 'error',
                message: 'Invalid username or password'
            });
        }

        req.session.user = {
            user_id: user.user_id,
            username: user.username,
            role: user.role
        };

        res.json({
            status: 'success',
            message: 'Login successful',
            user: req.session.user
        });

    } catch (error) {
        console.error('Login error:', error.message);

        res.status(500).json({
            status: 'error',
            message: 'Login failed'
        });
    }
});

// GET CURRENT USER SESSION
router.get('/me', (req, res) => {
    if (!req.session.user) {
        return res.status(401).json({
            status: 'error',
            message: 'Not authenticated'
        });
    }

    res.json({
        status: 'success',
        user: req.session.user
    });
});

// LOGOUT
router.post('/logout', (req, res) => {
    req.session.destroy((error) => {
        if (error) {
            return res.status(500).json({
                status: 'error',
                message: 'Logout failed'
            });
        }

        res.clearCookie('connect.sid');

        res.json({
            status: 'success',
            message: 'Logged out successfully'
        });
    });
});

module.exports = router;
