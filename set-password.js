
const readline = require('readline');
const bcrypt = require('bcryptjs');
const pool = require('./config/db');

const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
});

async function setPassword() {
    try {
       const username = (await new Promise(resolve => {
    rl.question('Enter bank username: ', resolve);
})).trim(); 

        const password = await new Promise(resolve => {
            rl.question('Enter new password (minimum 8 characters): ', resolve);
        });

        if (password.length < 8) {
            console.log('Password must contain at least 8 characters.');
            return;
        }

        const [users] = await pool.execute(
            'SELECT user_id FROM users WHERE username = ?',
            [username]
        );

        if (users.length === 0) {
            console.log('User not found.');
            return;
        }

        const hash = await bcrypt.hash(password, 12);

        await pool.execute(
            'UPDATE users SET password_hash = ? WHERE user_id = ?',
            [hash, users[0].user_id]
        );

        console.log(`Password successfully secured for ${username}.`);

    } catch (error) {
        console.error('Password setup failed:', error.message);
    } finally {
        rl.close();
        await pool.end();
    }
}

setPassword();
