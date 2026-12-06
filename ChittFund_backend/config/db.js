const mongoose = require('mongoose');

const connectDB = async() => {
    try {
        await mongoose.connect(process.env.MONGO_URi);
        console.log("MongoDB atlas connected");
    } catch (e) {
        console.log('error: ',e.message);
        process.exit(1);
    }
}
module.exports = connectDB;