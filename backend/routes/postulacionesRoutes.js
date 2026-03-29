const express = require("express");
const router = express.Router();
const multer = require("multer");
const path = require("path");
const {
  getPostulaciones,
  getPostulacionesByProfesional,
  getPostulacionesByDefensa,
  createPostulacion,
  updatePostulacion,
  deletePostulacion,
  uploadAttendanceCertificate,
} = require("../controllers/postulacionesController");

// Configure multer for certificate uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(__dirname, '../uploads/constancias'));
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});

const upload = multer({
  storage: storage,
  fileFilter: (req, file, cb) => {
    const allowedExtensions = ['.pdf', '.doc', '.docx', '.jpg', '.jpeg', '.png'];
    const extname = path.extname(file.originalname).toLowerCase();
    if (allowedExtensions.includes(extname)) {
      cb(null, true);
    } else {
      cb(new Error(`Solo se permiten archivos: PDF, DOC, DOCX, JPG, PNG. Recibido: ${extname}`));
    }
  },
  limits: { fileSize: 5 * 1024 * 1024 } // 5MB
});

// Middleware wrapper for certificate upload
const uploadCertificate = (req, res, next) => {
  upload.single('certificate')(req, res, (err) => {
    if (err instanceof multer.MulterError) {
      console.error('[v0] Multer error:', err.code, err.message);
      return res.status(400).json({
        success: false,
        error: `Upload error: ${err.message}`,
      });
    } else if (err) {
      console.error('[v0] Upload error:', err.message);
      return res.status(400).json({
        success: false,
        error: err.message,
      });
    }
    // If file exists, add filename to body
    if (req.file) {
      req.body.constancia_asistencia = req.file.filename;
    }
    next();
  });
};

router.get("/", getPostulaciones);
router.get("/defensa/:defensaId", getPostulacionesByDefensa);
router.get("/profesional/:profesionalId", getPostulacionesByProfesional);
router.post("/", createPostulacion);
router.put("/:id", updatePostulacion);
router.post("/:id/certificate", uploadCertificate, uploadAttendanceCertificate);
router.delete("/:id", deletePostulacion);

module.exports = router;
