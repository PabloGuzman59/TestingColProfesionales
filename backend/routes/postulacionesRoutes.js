const express = require("express");
const router = express.Router();
const {
  getPostulaciones,
  getPostulacionesByProfesional,
  getPostulacionesByDefensa,
  createPostulacion,
  updatePostulacion,
  deletePostulacion,
} = require("../controllers/postulacionesController");

router.get("/", getPostulaciones);
router.get("/defensa/:defensaId", getPostulacionesByDefensa);
router.get("/profesional/:profesionalId", getPostulacionesByProfesional);
router.post("/", createPostulacion);
router.put("/:id", updatePostulacion);
router.delete("/:id", deletePostulacion);

module.exports = router;
