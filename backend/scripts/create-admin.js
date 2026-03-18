const db = require("../config/db");
const bcrypt = require("bcrypt");

const ADMIN_CREDENTIALS = {
  nombre: "Admin",
  apellido: "Colegio",
  correo: "admin@colegio.com",
  password: "admin123456",
  telefono: "0000000000",
  rol: "direccion", // Cambiado de 'admin' a 'direccion'
  especialidad: "Administración"
};

async function createAdmin() {
  console.log("[INFO] Iniciando creación de usuario admin...\n");

  try {
    // Check if admin already exists
    db.query(
      "SELECT * FROM usuarios WHERE correo = ?",
      [ADMIN_CREDENTIALS.correo],
      async (err, result) => {
        if (err) {
          console.error("[ERROR] Error consultando base de datos:", err.message);
          process.exit(1);
        }

        if (result.length > 0) {
          console.log("[WARNING] ⚠️  El usuario admin ya existe en la base de datos");
          console.log("\n📋 Credenciales del admin existente:");
          console.log("   Correo: " + result[0].correo);
          console.log("   Rol: " + result[0].rol);
          console.log("\n💡 Si olvidaste la contraseña, ejecuta:");
          console.log("   node scripts/reset-admin.js\n");
          process.exit(0);
        }

        // Hash the password
        try {
          const hashedPassword = await bcrypt.hash(ADMIN_CREDENTIALS.password, 10);

          // Insert admin user - usando las columnas correctas
          const query = `INSERT INTO usuarios 
            (nombre, apellido, correo, telefono, password, rol, especialidad, estado, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, 'aprobado', NOW())`;

          db.query(
            query,
            [
              ADMIN_CREDENTIALS.nombre,
              ADMIN_CREDENTIALS.apellido,
              ADMIN_CREDENTIALS.correo,
              ADMIN_CREDENTIALS.telefono,
              hashedPassword,
              ADMIN_CREDENTIALS.rol, // Ahora es 'direccion'
              ADMIN_CREDENTIALS.especialidad
            ],
            (err, result) => {
              if (err) {
                console.error(
                  "[ERROR] Error al crear usuario admin:",
                  err.message
                );
                process.exit(1);
              }

              console.log("[SUCCESS] ✅ Usuario admin creado exitosamente!\n");
              console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
              console.log("📋 CREDENCIALES DEL ADMIN");
              console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
              console.log(`Correo:      ${ADMIN_CREDENTIALS.correo}`);
              console.log(`Contraseña:  ${ADMIN_CREDENTIALS.password}`);
              console.log(`Rol:         ${ADMIN_CREDENTIALS.rol}`);
              console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");

              process.exit(0);
            }
          );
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

createAdmin();