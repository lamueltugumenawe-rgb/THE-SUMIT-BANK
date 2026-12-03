const path = require('path');
const express = require('express');
const pool = require('./config/db');
require('dotenv').config();

const app = express();

app.set('trust proxy', 1);

const PORT = process.env.PORT || 3000;

// Body parsing middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Session configuration
const sessionConfig = require('./config/session');
app.use(sessionConfig);

// Serve frontend static assets
app.use(express.static(path.join(__dirname, 'public')));

// API Routes
const authRoutes = require('./routes/auth');
const operationsRoutes = require('./routes/operations');
const reportsRoutes = require('./routes/reports');

app.use('/api/auth', authRoutes);
app.use('/api/operations', operationsRoutes);
app.use('/api/reports', reportsRoutes);

// Root route redirects to dashboard or login
app.get('/', (req, res) => {
    if (req.session && req.session.user) {
        res.redirect('/dashboard.html');
    } else {
        res.redirect('/login.html');
    }
});

// Database & System Health Check
app.get('/api/health', async (req, res) => {
    try {
        const [dbRows] = await pool.query('SELECT DATABASE() AS database_name, VERSION() AS mysql_version');
        const [tableRows] = await pool.query('SHOW TABLES');

        res.json({
            status: 'success',
            system: 'THE SUMIT BANK MANAGEMENT SYSTEM',
            version: '2.0.0 (Enterprise UCU Edition)',
            database: dbRows[0].database_name,
            mysql_version: dbRows[0].mysql_version,
            table_count: tableRows.length,
            session_active: Boolean(req.session && req.session.user)
        });
    } catch (error) {
        console.error('Health check error:', error.message);
        res.status(500).json({
            status: 'error',
            message: 'Database health check failed',
            details: error.message
        });
    }
});

// Start web server
app.listen(PORT, () => {
    console.log(`============================================================`);
    console.log(`THE SUMIT BANK MANAGEMENT SYSTEM is running`);
    console.log(`URL: http://localhost:${PORT}`);
    console.log(`Database: ${process.env.DB_NAME} on ${process.env.DB_HOST}:${process.env.DB_PORT}`);
    console.log(`============================================================`);
});
