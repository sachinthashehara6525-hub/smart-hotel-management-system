const express = require("express");
const cors = require("cors");
require("dotenv").config();

const roomRoutes = require("./routes/roomRoutes");
const authRoutes = require("./routes/authRoutes");
const bookingRoutes = require("./routes/bookingRoutes");
const publicBookingRoutes = require("./routes/publicBookingRoutes");
const customerRoutes = require("./routes/customerRoutes");
const dashboardRoutes = require("./routes/dashboardRoutes");

const db = require("./config/db");

const { requireAuth, requireStaffOrAdmin } = require("./middleware/auth");

const createApp = () => {
    const app = express();

    // CORS configuration
    app.use(cors({
        origin: process.env.FRONTEND_ORIGIN || "http://localhost:5173",
        credentials: true
    }));

    // Parse JSON requests
    app.use(express.json());

    // API routes
    app.use("/api/rooms", requireAuth, requireStaffOrAdmin, roomRoutes);
    app.use("/api/auth", authRoutes);
    app.use("/api/public", publicBookingRoutes);
    app.use("/api/bookings", requireAuth, requireStaffOrAdmin, bookingRoutes);
    app.use("/api/customers", requireAuth, requireStaffOrAdmin, customerRoutes);
    app.use("/api/dashboard", requireAuth, requireStaffOrAdmin, dashboardRoutes);

    // Root endpoint
    app.get("/", (req, res) => {
        res.json({
            message: "Smart Hotel Management System API is running"
        });
    });

    // Health check endpoint
    app.get("/api/health", (req, res) => {
        res.json({
            status: "ok"
        });
    });

    return app;
};

// Start server
if (require.main === module) {
    const PORT = process.env.PORT || 5000;

    db.initializeAuthSchema()
        .then(() => {
            createApp().listen(PORT, () => {
                console.log(`Server running on port ${PORT}`);
            });
        })
        .catch((error) => {
            console.error("Unable to initialize authentication schema:", error);
            process.exitCode = 1;
        });
}

module.exports = { createApp };
