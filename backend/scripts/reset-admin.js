const db = require("../config/db");
const bcrypt = require("bcrypt");

const NEW_PASSWORD = "admin123456";
const ADMIN_EMAIL = "admin@colegio.com";

async function resetAdmin() {
  console.log("[INFO] Reseteando contraseña del admin...\n");

  try {
    // Check if admin exists
    db.query(
      "SELECT * FROM usuarios WHERE correo = ? AND rol = 'admin'",
      [ADMIN_EMAIL],
      async (err, result) => {
        if (err) {
          console.error("[ERROR] Error consultando base de datos:", err.message);
          process.exit(1);
        }

        if (result.length === 0) {
          console.log("[ERROR] ❌ No se encontró usuario admin");
          console.log("\n💡 Ejecuta primero: node scripts/create-admin.js\n");
          process.exit(1);
        }

        // Hash the new password
        try {
          const hashedPassword = await bcrypt.hash(NEW_PASSWORD, 10);

          // Update password
          const query = "UPDATE usuarios SET password = ? WHERE correo = ? AND rol = 'admin'";

          db.query(query, [hashedPassword, ADMIN_EMAIL], (err, result) => {
            if (err) {
              console.error(
                "[ERROR] Error al resetear contraseña:",
                err.message
              );
              process.exit(1);
            }

            console.log("[SUCCESS] ✅ Contraseña reseteada exitosamente!\n");
            console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
            console.log("📋 NUEVAS CREDENCIALES");
            console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
            console.log(`Correo:      ${ADMIN_EMAIL}`);
            console.log(`Contraseña:  ${NEW_PASSWORD}`);
            console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");

            process.exit(0);
          });
        } catch (error) {
          console.error("[ERROR] Error hasheando contraseña:", error.message);
          process.exit(1);
        }
      }
    );
  } catch (error) {
    console.error("[ERROR] Error inesperado:", error.message);
    process.exit(1);
  }
}

resetAdmin();
