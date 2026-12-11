-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 11-12-2026 a las 07:37:30
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `k9control`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_hospedaje` (IN `id` INT, IN `ini` DATE, IN `fin` DATE, IN `idmas` INT)   BEGIN
UPDATE hospedaje
SET fecha_inicio=ini, fecha_fin=fin, id_mascota=idmas WHERE id_hospedaje=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_mascota` (IN `id` INT, IN `nom` VARCHAR(100), IN `raz` VARCHAR(100), IN `eda` VARCHAR(100), IN `preca` VARCHAR(300), IN `idusu` INT)   BEGIN
UPDATE mascota 
 SET nombre=nom, raza=raz, edad=eda, precauciones=preca, id_usuarios=idusu WHERE id_mascota=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_novedad` (IN `id` INT, IN `tipo` VARCHAR(100), IN `des` VARCHAR(1000), IN `fecha` DATE, IN `idmas` INT)   BEGIN
UPDATE novedades
SET tipo_novedad=tipo, descripcion=des, fecha=fecha, id_mascota=idmas WHERE id_novedad=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_procedimiento` (IN `id` INT, IN `feini` DATE, IN `fefin` DATE, IN `est` ENUM('Pendiente','En Proceso','Realizado','Cancelado'), IN `idser` INT, IN `idmas` INT)   BEGIN
UPDATE procedimientos 
SET fecha_inicio=feini, fecha_fin=fefin, estado=est, id_servicio=idser, id_mascota=idmas WHERE id_procedimiento=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_rol` (IN `id` INT, IN `nom` VARCHAR(50))   BEGIN
UPDATE rol 
SET nombre_rol=nom  WHERE id_rol=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_servicio` (IN `id` INT, IN `nom` VARCHAR(100), IN `des` VARCHAR(500))   BEGIN
UPDATE servicios 
SET nombre_servicio=nom, descripcion=des WHERE id_servicio=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Actualizar_usuario` (IN `id` INT, IN `nom` VARCHAR(100), IN `ape` VARCHAR(100), IN `corr` VARCHAR(50), IN `dir` VARCHAR(50), IN `tel` BIGINT, IN `idrol` INT)   BEGIN
UPDATE usuarios
SET nombre=nom, apellidos=ape, correo=corr, direccion=dir, telefono=tel, id_rol=idrol WHERE id_usuarios=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_hospedaje` (IN `p_id` INT)   BEGIN
SELECT * FROM hospedaje WHERE id_hospedaje=p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_mascota` (IN `id` INT)   BEGIN
SELECT * FROM mascota WHERE id_mascota=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_novedades` (IN `p_id` INT)   BEGIN
SELECT * FROM novedades WHERE id_novedad=p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_procedimiento` (IN `id` INT)   BEGIN
SELECT * FROM procedimientos WHERE id_procedimiento=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_rol` (IN `p_id` INT)   BEGIN
SELECT * FROM rol WHERE id_rol=p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_servicio` (IN `id` INT)   BEGIN
SELECT * FROM servicios WHERE id_servicio=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultarcategoria_usuarios` (IN `p_id` INT)   BEGIN
SELECT * FROM usuarios WHERE id_usuarios=p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_hospedaje` ()   BEGIN
SELECT * FROM hospedaje;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_mascota` ()   BEGIN
SELECT * FROM mascota;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_novedades` ()   BEGIN
SELECT * FROM novedades;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_procedimiento` ()   BEGIN
SELECT * FROM procedimientos;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_rol` ()   BEGIN
SELECT * FROM rol;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_servicio` ()   BEGIN
SELECT * FROM servicios;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Consultar_usuarios` ()   BEGIN
SELECT * FROM usuarios;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_hospedaje` (IN `id` INT)   BEGIN
DELETE FROM hospedaje WHERE id_hospedaje=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_mascota` (IN `id` INT)   BEGIN
DELETE FROM mascota WHERE id_mascota=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_novedad` (IN `id` INT)   BEGIN
DELETE FROM novedades WHERE id_novedad=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_procedimiento` (IN `id` INT)   BEGIN
DELETE FROM procedimientos WHERE id_procedimiento=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_rol` (IN `id` INT)   BEGIN
DELETE FROM rol WHERE id_rol=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_servicio` (IN `id` INT)   BEGIN
DELETE FROM servicios WHERE id_servicio=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `eliminar_usuario` (IN `id` INT)   BEGIN
DELETE FROM usuarios WHERE id_usuarios=id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_hospedaje` (IN `ini` DATE, IN `fin` DATE, IN `idmas` INT)   BEGIN
INSERT INTO hospedaje (fecha_inicio, fecha_fin, id_mascota) VALUES (ini, fin, idmas);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_mascota` (IN `nom` VARCHAR(100), IN `raz` VARCHAR(100), IN `eda` VARCHAR(100), IN `preca` VARCHAR(300), IN `idusu` INT)   BEGIN
INSERT INTO mascota (nombre, raza, edad, precauciones, id_usuarios) VALUES (nom, raz, eda, preca, idusu);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_novedad` (IN `tipo` VARCHAR(100), IN `des` VARCHAR(1000), IN `fecha` DATE, IN `idmas` INT)   BEGIN
INSERT INTO novedades (tipo_novedad, descripcion, fecha, id_mascota) VALUES (tipo, des, fecha, idmas);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_procedimiento` (IN `feini` DATE, IN `fefin` DATE, IN `est` ENUM('Pendiente','En Proceso','Realizado','Cancelado'), IN `idser` INT, IN `idmas` INT)   BEGIN
INSERT INTO procedimientos (fecha_inicio, fecha_fin, estado, id_servicio, id_mascota) VALUES (feini, fefin, est, idser, idmas);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_rol` (IN `nom` VARCHAR(50))   BEGIN
INSERT INTO rol (nombre_rol) VALUES (nom);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_servicio` (IN `nom` VARCHAR(100), IN `des` VARCHAR(500))   BEGIN
INSERT INTO servicios (nombre_servicio, descripcion) VALUES (nom, des);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insertar_usuario` (IN `nom` VARCHAR(100), IN `ape` VARCHAR(100), IN `corr` VARCHAR(50), IN `dir` VARCHAR(50), IN `tel` BIGINT, IN `idrol` INT)   BEGIN
INSERT INTO usuarios (nombre, apellidos, correo, direccion, telefono, id_rol) VALUES (nom, ape, corr, dir, tel, idrol);
END$$

--
-- Funciones
--
CREATE DEFINER=`root`@`localhost` FUNCTION `noches_por_hospedaje` (`n_id_hospedaje` INT) RETURNS INT(11) DETERMINISTIC READS SQL DATA BEGIN
DECLARE h_noches INT;
SELECT DATEDIFF(fecha_fin, fecha_inicio)
INTO h_noches
FROM hospedaje
WHERE id_hospedaje = n_id_hospedaje;
RETURN h_noches;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `servicios_activos_mascota` (`p_id_mascota` INT) RETURNS INT(11) READS SQL DATA BEGIN
DECLARE servicios_total INT;
SELECT COUNT(*)
INTO servicios_total
FROM procedimientos
WHERE id_mascota = p_id_mascota
AND estado in ('Pendiente','En Proceso');
RETURN servicios_total; 
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('3acdc57d27497895bb33c163d8297ba0724b8b63', 'i:1;', 1796968439),
('3acdc57d27497895bb33c163d8297ba0724b8b63:timer', 'i:1796968439;', 1796968439);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hospedaje`
--

CREATE TABLE `hospedaje` (
  `id_hospedaje` int(11) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `id_mascota` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `hospedaje`
--

INSERT INTO `hospedaje` (`id_hospedaje`, `fecha_inicio`, `fecha_fin`, `id_mascota`) VALUES
(1, '2026-07-13', '2026-07-17', 1),
(2, '2026-10-26', '2026-10-30', 1),
(3, '2026-09-07', '2026-09-18', 2),
(4, '2026-11-02', '2026-11-06', 3);

--
-- Disparadores `hospedaje`
--
DELIMITER $$
CREATE TRIGGER `comprobar_fechas` BEFORE INSERT ON `hospedaje` FOR EACH ROW BEGIN
IF EXISTS (SELECT 1
FROM hospedaje h
WHERE h.id_mascota   = NEW.id_mascota
AND NEW.fecha_inicio <= h.fecha_fin
AND NEW.fecha_fin    >= h.fecha_inicio) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'La mascota ya tiene un hospedaje en esas fechas.';
END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `mascota`
--

CREATE TABLE `mascota` (
  `id_mascota` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `raza` varchar(100) NOT NULL,
  `edad` varchar(11) NOT NULL,
  `precauciones` varchar(300) DEFAULT NULL,
  `id_usuarios` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `mascota`
--

INSERT INTO `mascota` (`id_mascota`, `nombre`, `raza`, `edad`, `precauciones`, `id_usuarios`) VALUES
(1, 'Nova', 'Husky', '1 Año', NULL, 6),
(2, 'Max', 'Beagle', '7 Años', 'Huesos debiles', 5),
(3, 'Snout', 'Samoyedo', '2 Años', 'Estomago sensible', 1),
(4, 'Rocky', 'Pincher', '1 mes', 'Huesos Fragiles', 1),
(5, 'Toby', 'Pomerania', '4 Años', 'Pata derecha delantera fracturada', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_11_29_000001_add_auth_and_schedule_fields_to_k9_tables', 1),
(5, '2026_12_05_073656_create_personal_access_tokens_table', 2),
(6, '2026_12_11_000001_add_activo_to_usuarios', 3);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `novedades`
--

CREATE TABLE `novedades` (
  `id_novedad` int(11) NOT NULL,
  `tipo_novedad` varchar(100) NOT NULL,
  `descripcion` varchar(1000) NOT NULL,
  `fecha` date NOT NULL,
  `id_mascota` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `novedades`
--

INSERT INTO `novedades` (`id_novedad`, `tipo_novedad`, `descripcion`, `fecha`, `id_mascota`) VALUES
(1, 'Cambio de estado', 'El servicio ´Baño´ cambio de estado de Pendiente a Cancelado.', '2026-10-23', 1),
(2, 'Cambio de estado', 'El servicio ´Baño´ cambio de estado de Pendiente a En Proceso.', '2026-11-29', 4),
(3, 'Cambio de estado', 'El servicio ´Baño´ cambio de estado de Pendiente a En Proceso.', '2026-12-11', 4),
(4, 'Cambio de estado', 'El servicio ´Baño´ cambio de estado de Pendiente a Cancelado.', '2026-12-11', 4),
(5, 'Cambio de estado', 'El servicio ´Baño´ cambio de estado de En Proceso a Realizado.', '2026-12-11', 4);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\Usuario', 1, 'K9 Control Flutter', 'faab624aad56e6134426f60918e2fd1e66d56969216622bfe33b82410c6c2bcd', '[\"*\"]', NULL, NULL, '2026-12-05 12:37:32', '2026-12-05 12:37:32'),
(2, 'App\\Models\\Usuario', 3, 'K9 Control Flutter', '50c95ab237399b29e0de21105c6d10321224b177cd72df9330777c6a6c1deeab', '[\"*\"]', NULL, NULL, '2026-12-05 12:38:29', '2026-12-05 12:38:29'),
(7, 'App\\Models\\Usuario', 3, 'K9 Control Flutter', '7c9b91ba83e8b464ecc03f0211e1f8702e2f324b82e5cb02ae27643a7c60ae33', '[\"*\"]', '2026-12-11 10:48:38', NULL, '2026-12-11 10:41:38', '2026-12-11 10:48:38'),
(8, 'App\\Models\\Usuario', 3, 'K9 Control Flutter', '3b840b37f012c76a28da2bfa5c4707da9ca93f407d568447b02d04b5c5c41857', '[\"*\"]', '2026-12-11 10:53:06', NULL, '2026-12-11 10:52:59', '2026-12-11 10:53:06');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `procedimientos`
--

CREATE TABLE `procedimientos` (
  `id_procedimiento` int(11) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('Pendiente','En Proceso','Realizado','Cancelado') NOT NULL,
  `id_servicio` int(11) NOT NULL,
  `id_mascota` int(11) NOT NULL,
  `hora_inicio` time DEFAULT NULL,
  `hora_fin` time DEFAULT NULL,
  `id_especialista` int(10) UNSIGNED DEFAULT NULL,
  `notas` varchar(500) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `procedimientos`
--

INSERT INTO `procedimientos` (`id_procedimiento`, `fecha_inicio`, `fecha_fin`, `estado`, `id_servicio`, `id_mascota`, `hora_inicio`, `hora_fin`, `id_especialista`, `notas`) VALUES
(1, '2026-10-26', '2026-10-30', 'Cancelado', 2, 1, NULL, NULL, 4, NULL),
(2, '2026-10-26', '2026-10-30', 'En Proceso', 1, 1, NULL, NULL, 2, NULL),
(3, '2026-07-13', '2026-07-17', 'Realizado', 2, 1, NULL, NULL, 4, NULL),
(4, '2026-11-02', '2026-11-06', 'Pendiente', 1, 3, NULL, NULL, 2, NULL),
(5, '2026-09-14', '2026-09-18', 'Realizado', 2, 2, NULL, NULL, 4, NULL),
(6, '2026-10-19', '2026-10-23', 'Cancelado', 1, 2, NULL, NULL, 4, NULL),
(7, '2026-11-30', '2026-11-30', 'En Proceso', 2, 4, '12:59:00', NULL, 2, ''),
(8, '2026-12-11', '2026-12-11', 'Realizado', 2, 4, '08:00:00', NULL, 2, 'Cuidado con herida en la pata derecha delantera'),
(9, '2026-12-11', '2026-12-11', 'Cancelado', 2, 4, '08:00:00', NULL, NULL, '');

--
-- Disparadores `procedimientos`
--
DELIMITER $$
CREATE TRIGGER `novedad_por_estado` AFTER UPDATE ON `procedimientos` FOR EACH ROW BEGIN
DECLARE servicio_p varchar(100);
IF NEW.estado <> OLD.estado THEN
SELECT nombre_servicio
INTO servicio_p
FROM servicios
WHERE id_servicio = NEW.id_servicio;

INSERT INTO novedades (tipo_novedad, descripcion, fecha, id_mascota)
VALUES
("Cambio de estado", CONCAT("El servicio ´", servicio_p, "´ cambio de estado de ", OLD.estado, " a ", NEW.estado, "."),
 CURDATE(),
 NEW.id_mascota);
END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol`
--

CREATE TABLE `rol` (
  `id_rol` int(11) NOT NULL,
  `nombre_rol` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rol`
--

INSERT INTO `rol` (`id_rol`, `nombre_rol`) VALUES
(1, 'Cliente'),
(2, 'Administrador'),
(3, 'Especialista');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `servicios`
--

CREATE TABLE `servicios` (
  `id_servicio` int(11) NOT NULL,
  `nombre_servicio` varchar(100) NOT NULL,
  `descripcion` varchar(500) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `servicios`
--

INSERT INTO `servicios` (`id_servicio`, `nombre_servicio`, `descripcion`) VALUES
(1, 'Peluqueria', 'Servicio profesional de peluquería canina enfocado en el diseño, corte y mantenimiento estética del pelaje de tu mascota. Se encargo de realizar cortes adaptados a su raza, arreglos a tijera o máquina y un cepillado profundo para que luzca un manto impecable, estilizado y libre de nudos.'),
(2, 'Baño', 'El servicio de baño canina consiste en la limpieza profunda e higienización del pelaje y la piel del perro. Este proceso incluye el uso de champús y acondicionadores específicos según el tipo de pelo, un enjuague minucioso, la eliminación de suciedad acumulada y un secado completo para retirar la humedad y evitar problemas dermatológicos.');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('00AmkEACGwrcbtXodX9ITZgIK9tx0xWcLLzGS07F', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiSHhVMXZGbmFYVVdxQXhiR1p0eGhERm5vY2tkamIzUzVqWU9sSGNWaCI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6Mjc6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAwMC9sb2dpbiI7czo1OiJyb3V0ZSI7czo1OiJsb2dpbiI7fX0=', 1796011707),
('HwT4I5AcZOeRcK25U1xVEE2r0eNQsBP9iKN2v04j', 3, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0', 'YTo1OntzOjY6Il90b2tlbiI7czo0MDoiTmVzS2tFZGdydGdyQWNaSG90M0lobkxHbzJHbkU1OFlCOHQzSm9iNCI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MzY6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAwMC9hZG1pbi9wcm9jZXNvcyI7czo1OiJyb3V0ZSI7czoxNDoiYWRtaW4ucHJvY2Vzb3MiO31zOjUwOiJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI7aTozO3M6MTc6InBhc3N3b3JkX2hhc2hfd2ViIjtzOjY0OiJiZTBjNDQ0NWM0MGMxYmVhOTkzYzk2N2Y5NTY4ZTg4Mzc5ZGI2MmQyMjRiMWRmNmRiYzI1ODVkNDEzOTZkODA5Ijt9', 1796458470),
('L0qDTILnnYfrdDNQUbWk3jEIAeNf1uy5ITx95l6y', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiTUt5azBkcUVYdEJhc2hoSnlmTUFOMFU1R1kyU2RqMTVUSlU4QkdBTiI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMCI7czo1OiJyb3V0ZSI7czo0OiJob21lIjt9fQ==', 1796010160),
('Roq7LDFzJZ4DPV1HSkuQuCf8dzKFgzvMWOMSVVLf', 3, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0', 'YTo1OntzOjY6Il90b2tlbiI7czo0MDoiM1I1ajJJek1lSVJza1RkekRmRGIwdEVoaDVrazdUN3JMTnhkZ1d6ZCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MzY6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAwMC9hZG1pbi9yZXBvcnRlcyI7czo1OiJyb3V0ZSI7czoxNDoiYWRtaW4ucmVwb3J0ZXMiO31zOjY6Il9mbGFzaCI7YToyOntzOjM6Im9sZCI7YTowOnt9czozOiJuZXciO2E6MDp7fX1zOjUwOiJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI7aTozO3M6MTc6InBhc3N3b3JkX2hhc2hfd2ViIjtzOjY0OiJiZTBjNDQ0NWM0MGMxYmVhOTkzYzk2N2Y5NTY4ZTg4Mzc5ZGI2MmQyMjRiMWRmNmRiYzI1ODVkNDEzOTZkODA5Ijt9', 1796541834),
('utiAZWBslzJx7JqYtx2ENk1OgyGyO9DCqDImO4Nm', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiSzJ5THhDdjh1cXV6UnYwQkdyMWlJTlVwa1JiQVJWRnpoYXI3VHFDbSI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAwMCI7czo1OiJyb3V0ZSI7czo0OiJob21lIjt9fQ==', 1796968527),
('vERx70vwePOKbomJuibUQ9IPDZggrq1Qw0ZAOPRk', NULL, '192.168.1.61', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoialc1b2w1S2IzRWlRSnNsQWJnSG5IUXFQeTNXYXR5RUZyUXlCOE8zYSI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjQ6Imh0dHA6Ly8xOTIuMTY4LjEuMjM6ODAwMCI7czo1OiJyb3V0ZSI7czo0OiJob21lIjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1796455569);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuarios` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `apellidos` varchar(100) NOT NULL,
  `correo` varchar(50) DEFAULT NULL,
  `direccion` varchar(50) NOT NULL,
  `telefono` bigint(11) NOT NULL,
  `id_rol` int(11) NOT NULL,
  `password` varchar(255) DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuarios`, `nombre`, `apellidos`, `correo`, `direccion`, `telefono`, `id_rol`, `password`, `remember_token`, `activo`) VALUES
(1, 'Danna', 'Bedoya', 'danna.bedoya@gmail.com', 'Calle1d53', 3120257896, 1, '$2y$12$biwsNQQqMdMgJJiRFl928eUmHffzLCVHtH8WCyznqPSiUDQbN6Pi6', NULL, 1),
(2, 'Andres', 'Zapata', 'andres.zapata@gmail.com', 'Cra 52 #46', 3261548959, 3, '$2y$12$LGqS.Q4FavkgxoAvLV1sueiYk763tbwUWdE1op.q1ToV/FUG1bQte', NULL, 1),
(3, 'David', 'Florez', 'admin@k9control.com', 'Cra 12 D 45', 3054642828, 2, '$2y$12$MMKoH.vWkmY.yjYpNYB2Vus5XQ0/mlXDs0u2f6NzPaTRuy.chf9ha', NULL, 1),
(4, 'Angeline', 'Correa', 'angeline.correa@gmail.com', 'Transversal 57 norte', 3251688526, 3, '$2y$12$KU.hLPSZT3O5/iz158jVd.GzpzJpSsAdewmnOq9OYlZ8KwUrb8Sfi', NULL, 1),
(5, 'Andres', 'Roa', 'andres.roa@gmail.com', 'Calle 5 d # 56 este', 3692541857, 1, '$2y$12$pND9hnnl5ddM2N8HyVoE8eL0qr6HnSa6WgJeqRunfqSmEFwIe23nK', NULL, 1),
(6, 'Sandra ', 'Prado', 'sandra.prado@gmail.com', 'Cll 1 c #4 ', 3125478393, 1, '$2y$12$LaD9y2mv.Mtu7W2ScJ0.CeYuVh7InKUtlapxs7FuaQnahRQRzyfO2', NULL, 1);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indices de la tabla `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indices de la tabla `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indices de la tabla `hospedaje`
--
ALTER TABLE `hospedaje`
  ADD PRIMARY KEY (`id_hospedaje`),
  ADD KEY `fk_mascota_hospedaje` (`id_mascota`);

--
-- Indices de la tabla `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indices de la tabla `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `mascota`
--
ALTER TABLE `mascota`
  ADD PRIMARY KEY (`id_mascota`),
  ADD KEY `fk_usuario_mascota` (`id_usuarios`);

--
-- Indices de la tabla `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `novedades`
--
ALTER TABLE `novedades`
  ADD PRIMARY KEY (`id_novedad`),
  ADD KEY `fk_mascota_novedad` (`id_mascota`);

--
-- Indices de la tabla `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indices de la tabla `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indices de la tabla `procedimientos`
--
ALTER TABLE `procedimientos`
  ADD PRIMARY KEY (`id_procedimiento`),
  ADD KEY `fk_servicio_procedimiento` (`id_servicio`),
  ADD KEY `fk_mascota_procedimiento` (`id_mascota`),
  ADD KEY `procedimientos_id_especialista_index` (`id_especialista`);

--
-- Indices de la tabla `rol`
--
ALTER TABLE `rol`
  ADD PRIMARY KEY (`id_rol`);

--
-- Indices de la tabla `servicios`
--
ALTER TABLE `servicios`
  ADD PRIMARY KEY (`id_servicio`);

--
-- Indices de la tabla `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indices de la tabla `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuarios`),
  ADD KEY `fk_rol_usuario` (`id_rol`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `hospedaje`
--
ALTER TABLE `hospedaje`
  MODIFY `id_hospedaje` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `mascota`
--
ALTER TABLE `mascota`
  MODIFY `id_mascota` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `novedades`
--
ALTER TABLE `novedades`
  MODIFY `id_novedad` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `procedimientos`
--
ALTER TABLE `procedimientos`
  MODIFY `id_procedimiento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `rol`
--
ALTER TABLE `rol`
  MODIFY `id_rol` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `servicios`
--
ALTER TABLE `servicios`
  MODIFY `id_servicio` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuarios` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `hospedaje`
--
ALTER TABLE `hospedaje`
  ADD CONSTRAINT `fk_mascota_hospedaje` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `mascota`
--
ALTER TABLE `mascota`
  ADD CONSTRAINT `fk_usuario_mascota` FOREIGN KEY (`id_usuarios`) REFERENCES `usuarios` (`id_usuarios`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `novedades`
--
ALTER TABLE `novedades`
  ADD CONSTRAINT `fk_mascota_novedad` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `procedimientos`
--
ALTER TABLE `procedimientos`
  ADD CONSTRAINT `fk_mascota_procedimiento` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_servicio_procedimiento` FOREIGN KEY (`id_servicio`) REFERENCES `servicios` (`id_servicio`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_rol_usuario` FOREIGN KEY (`id_rol`) REFERENCES `rol` (`id_rol`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
