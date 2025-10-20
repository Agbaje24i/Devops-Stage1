// server.js
const express = require("express");
const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(express.json());

// Simple route
app.get("/", (req, res) => {
  res.send("🚀 DevOps Stage 1 Project is running successfully!");
});

// Start server
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});
