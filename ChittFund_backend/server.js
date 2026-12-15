require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');

const app = express();
app.use(cors());
app.use(express.json());

connectDB();
app.use('/api/ledger', require('./routes/ledgerRoutes'));

app.listen(process.env.PORT || 5000, '0.0.0.0', () =>
  console.log(`Server running on port ${process.env.PORT || 5000}`)
);