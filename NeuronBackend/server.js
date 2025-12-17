const express = require('express');
const bcrypt = require('bcrypt');
const app = express();
const PORT = 3000;

//базові налаштування
app.use(express.json()); // парсинг JSON-запитів
const HOST = '0.0.0.0';  // доступ із зовнішніх клієнтів

//масив з кількістю користувачів
const users = []; 

//масив з обраного контенту
const favoritesData = []; 

//вхід за токеном
const authenticateToken = (req) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) return null;

    const userIdMatch = token.match(/NEURON_USER_TOKEN_(\d+)/);
    if (!userIdMatch) return null;

    const userId = parseInt(userIdMatch[1]);
    return users.find(u => u.id === userId);
};

//реєстрація акаунту
app.post('/api/auth/register', async (req, res) => {
    const { username, password } = req.body;

    //перевірка вхідних даних
    if (!username || !password || password.length < 6) {
        return res.status(400).send({
            message: "Необхідно вказати логін та пароль (мінімум 6 символів)."
        });
    }

    //перевірка унікальності логіна
    if (users.find(u => u.username === username)) {
        return res.status(409).send({
            message: "Користувач з таким логіном вже існує."
        });
    }

    try {
        const hashedPassword = await bcrypt.hash(password, 10);

        const newUser = {
            id: users.length + 1,
            username: username,
            password: hashedPassword,
            token: "NEURON_USER_TOKEN_" + (users.length + 1)
        };

        users.push(newUser);

        return res.status(201).send({
            message: "Реєстрація успішна",
            username: newUser.username,
            token: newUser.token
        });

    } catch (error) {
        return res.status(500).send({
            message: "Помилка сервера."
        });
    }
});

//вхід
app.post('/api/auth/login', async (req, res) => {
    const { username, password } = req.body;

    if (!username || !password) {
        return res.status(400).send({
            message: "Необхідно вказати логін та пароль."
        });
    }

    const user = users.find(u => u.username === username);
    if (!user) {
        return res.status(401).send({
            message: "Невірний логін або пароль."
        });
    }

    try {
        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) {
            return res.status(401).send({
                message: "Невірний логін або пароль."
            });
        }

        return res.status(200).send({
            message: "Вхід успішний",
            username: user.username,
            token: user.token
        });

    } catch (error) {
        return res.status(500).send({
            message: "Помилка сервера."
        });
    }
});

//отримання обраного
app.post('/api/favorites/get', (req, res) => {
    const user = authenticateToken(req);

    if (!user) {
        return res.status(401).send({
            message: "Потрібна авторизація."
        });
    }

    const userFavorites = favoritesData.find(f => f.userId === user.id);
    const items = userFavorites ? userFavorites.items : [];

    return res.status(200).send({ favorites: items });
});

//додати або видалити обране
app.post('/api/favorites/toggle', (req, res) => {
    const user = authenticateToken(req);
    const { item, isFavorite } = req.body;

    if (!user) {
        return res.status(401).send({
            message: "Потрібна авторизація."
        });
    }

    let userFavorites = favoritesData.find(f => f.userId === user.id);

    if (!userFavorites) {
        userFavorites = { userId: user.id, items: [] };
        favoritesData.push(userFavorites);
    }

    const index = userFavorites.items.findIndex(
        i => i.type === item.type && i.content === item.content
    );

    if (isFavorite && index === -1) {
        userFavorites.items.push(item);
    }

    if (!isFavorite && index !== -1) {
        userFavorites.items.splice(index, 1);
    }

    return res.status(200).send({
        message: "Список оновлено",
        favorites: userFavorites.items
    });
});

//запуск сервера
app.listen(PORT, HOST, () => {
    console.log(`Server running on http://${HOST}:${PORT}`);
});
