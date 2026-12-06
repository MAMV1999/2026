-- phpMyAdmin SQL Dump
-- version 4.7.9
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 06-12-2026 a las 01:48:25
-- Versión del servidor: 10.1.31-MariaDB
-- Versión de PHP: 7.2.3

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `2026`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `ObtenerDetallesMatricula` (`p_id` INT)  BEGIN
    -- Declaraciones para manejar el cursor y los datos
    DECLARE done INT DEFAULT FALSE;
    DECLARE documentoNombre VARCHAR(255);
    DECLARE documentosCursor CURSOR FOR SELECT nombre FROM documento;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    -- Construcción inicial del SQL dinámico
    SET @sql = 'SELECT 
            md.id AS matricula_detalle_id,
            ins.nombre AS institucion_nombre,
            ins.telefono AS institucion_telefono,
            ins.correo AS institucion_correo,
            ins.ruc AS institucion_ruc,
            ins.razon_social AS institucion_razon_social,
            ins.direccion AS institucion_direccion,
            il.nombre AS institucion_lectivo,
            niv.nombre AS institucion_nivel, 
            ig.nombre AS institucion_grado,
            isec.nombre AS institucion_seccion,
            a.id AS apoderado_id,
            at.nombre AS apoderado_tipo,
            ad.nombre AS apoderado_documento_tipo,
            a.numerodocumento AS apoderado_numerodocumento,
            a.nombreyapellido AS apoderado_nombre,
            a.telefono AS apoderado_telefono,
            al.id AS alumno_id,
            ald.nombre AS alumno_documento_tipo,
            al.numerodocumento AS alumno_numerodocumento,
            al.nombreyapellido AS alumno_nombre';

    -- Abrir el cursor para recorrer los nombres de los documentos
    OPEN documentosCursor;

    -- Bucle para agregar las columnas dinámicas al SQL
    read_loop: LOOP
        FETCH documentosCursor INTO documentoNombre;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- Añadir columnas dinámicas para los documentos
        SET @sql = CONCAT(@sql, 
            ', MAX(CASE WHEN d.nombre = ''', documentoNombre, ''' THEN 
                CASE 
                    WHEN IFNULL(dd.entregado, 0) = 1 THEN ''SI'' 
                    ELSE ''NO'' 
                END 
            ELSE ''NO'' END) AS `', documentoNombre, '`',
            ', MAX(CASE WHEN d.nombre = ''', documentoNombre, ''' THEN dd.observaciones ELSE \'\' END) AS `', documentoNombre, '_observaciones`'
        );
    END LOOP;

    -- Cerrar el cursor
    CLOSE documentosCursor;

    -- Completar el SQL dinámico con las cláusulas FROM, WHERE, GROUP BY y ORDER BY
    SET @sql = CONCAT(@sql, '
        FROM 
            matricula_detalle md
        JOIN 
            matricula m ON md.id_matricula = m.id
        JOIN 
            institucion_seccion isec ON m.id_institucion_seccion = isec.id
        JOIN 
            institucion_grado ig ON isec.id_institucion_grado = ig.id
        JOIN 
            institucion_nivel niv ON ig.id_institucion_nivel = niv.id
        JOIN 
            institucion_lectivo il ON niv.id_institucion_lectivo = il.id
        JOIN 
            institucion ins ON il.id_institucion = ins.id
        JOIN 
            usuario_apoderado a ON md.id_usuario_apoderado = a.id
        JOIN 
            usuario_apoderado_tipo at ON a.id_apoderado_tipo = at.id
        JOIN 
            usuario_documento ad ON a.id_documento = ad.id
        JOIN 
            usuario_alumno al ON md.id_usuario_alumno = al.id
        JOIN 
            usuario_documento ald ON al.id_documento = ald.id
        LEFT JOIN 
            documento_detalle dd ON md.id = dd.id_matricula_detalle
        LEFT JOIN 
            documento d ON dd.id_documento = d.id
        WHERE
            md.id = ', p_id, '
        GROUP BY 
            md.id, ins.nombre, ins.telefono, ins.correo, ins.ruc, ins.razon_social, ins.direccion, il.nombre, niv.nombre, ig.nombre, isec.nombre, 
            a.id, at.nombre, ad.nombre, a.numerodocumento, a.nombreyapellido, a.telefono, 
            al.id, ald.nombre, al.numerodocumento, al.nombreyapellido
        ORDER BY 
            ins.nombre ASC, niv.nombre ASC, ig.nombre ASC, isec.nombre ASC, al.nombreyapellido ASC
    ');

    -- Preparar y ejecutar la consulta dinámica
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `ObtenerDetallesMatriculaTodos` ()  BEGIN
    -- Declaraciones para manejar el cursor y los datos
    DECLARE done INT DEFAULT FALSE;
    DECLARE documentoNombre VARCHAR(255);
    DECLARE documentosCursor CURSOR FOR SELECT nombre FROM documento;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    -- Construcción inicial del SQL dinámico
    SET @sql = 'SELECT 
            md.id AS matricula_detalle_id,
            ins.nombre AS institucion_nombre,
            ins.telefono AS institucion_telefono,
            ins.correo AS institucion_correo,
            ins.ruc AS institucion_ruc,
            ins.razon_social AS institucion_razon_social,
            ins.direccion AS institucion_direccion,
            il.nombre AS institucion_lectivo,
            niv.nombre AS institucion_nivel, 
            ig.nombre AS institucion_grado,
            isec.nombre AS institucion_seccion,
            mc.nombre AS matricula_categoria,
            a.id AS apoderado_id,
            at.nombre AS apoderado_tipo,
            ad.nombre AS apoderado_documento_tipo,
            a.numerodocumento AS apoderado_numerodocumento,
            a.nombreyapellido AS apoderado_nombre,
            a.telefono AS apoderado_telefono,
            al.id AS alumno_id,
            ald.nombre AS alumno_documento_tipo,
            al.numerodocumento AS alumno_numerodocumento,
            al.nombreyapellido AS alumno_nombre';

    -- Abrir el cursor para recorrer los nombres de los documentos
    OPEN documentosCursor;

    -- Bucle para agregar las columnas dinámicas al SQL
    read_loop: LOOP
        FETCH documentosCursor INTO documentoNombre;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- Añadir columnas dinámicas para los documentos
        SET @sql = CONCAT(@sql, 
            ', MAX(CASE WHEN d.nombre = ''', documentoNombre, ''' THEN 
                CASE 
                    WHEN IFNULL(dd.entregado, 0) = 1 THEN ''SI'' 
                    ELSE ''NO'' 
                END 
            ELSE ''NO'' END) AS `', documentoNombre, '`',
            ', MAX(CASE WHEN d.nombre = ''', documentoNombre, ''' THEN dd.observaciones ELSE \'\' END) AS `', documentoNombre, '_observaciones`'
        );
    END LOOP;

    -- Cerrar el cursor
    CLOSE documentosCursor;

    -- Completar el SQL dinámico con las cláusulas FROM, WHERE, GROUP BY y ORDER BY
    SET @sql = CONCAT(@sql, '
        FROM matricula_detalle md
        JOIN matricula m ON md.id_matricula = m.id
        JOIN institucion_seccion isec ON m.id_institucion_seccion = isec.id
        JOIN institucion_grado ig ON isec.id_institucion_grado = ig.id
        JOIN institucion_nivel niv ON ig.id_institucion_nivel = niv.id
        JOIN institucion_lectivo il ON niv.id_institucion_lectivo = il.id
        JOIN institucion ins ON il.id_institucion = ins.id
        JOIN usuario_apoderado a ON md.id_usuario_apoderado = a.id
        JOIN usuario_apoderado_tipo at ON a.id_apoderado_tipo = at.id
        JOIN usuario_documento ad ON a.id_documento = ad.id
        JOIN usuario_alumno al ON md.id_usuario_alumno = al.id
        JOIN usuario_documento ald ON al.id_documento = ald.id
        JOIN matricula_categoria mc ON md.id_matricula_categoria = mc.id
        LEFT JOIN documento_detalle dd ON md.id = dd.id_matricula_detalle
        LEFT JOIN documento d ON dd.id_documento = d.id
        GROUP BY md.id, ins.nombre, ins.telefono, ins.correo, ins.ruc, ins.razon_social, ins.direccion, il.nombre, niv.nombre, ig.nombre, isec.nombre, mc.nombre,
        a.id, at.nombre, ad.nombre, a.numerodocumento, a.nombreyapellido, a.telefono, al.id, ald.nombre, al.numerodocumento, al.nombreyapellido
        ORDER BY ins.nombre ASC, niv.nombre ASC, ig.nombre ASC, isec.nombre ASC, al.nombreyapellido ASC
    ');

    -- Preparar y ejecutar la consulta dinámica
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_matricula_listar_pivot` ()  BEGIN
    DECLARE cols LONGTEXT DEFAULT '';

    SET SESSION group_concat_max_len = 1000000;

    SELECT
        GROUP_CONCAT(
            DISTINCT CONCAT(
                'SUM(CASE WHEN mc.nombre = ''',
                REPLACE(mc.nombre, '''', '\\'''),
                ''' THEN mm.monto ELSE NULL END) AS `',
                REPLACE(mc.nombre, '`', ''),
                '`'
            )
            ORDER BY mc.nombre
            SEPARATOR ', '
        )
    INTO cols
    FROM matricula_cobro mc
    WHERE mc.estado = 1;

    SET @sql = CONCAT(
    'SELECT
        m.id AS matricula_id,
        il.nombre AS lectivo,
        iniv.nombre AS nivel,
        ig.nombre AS grado,
        isec.nombre AS seccion,
        ud.nombreyapellido AS docente,
        m.aforo AS aforo,
        (SELECT COUNT(*) FROM matricula_detalle md WHERE md.id_matricula = m.id AND md.estado = 1) AS matriculados,
        m.observaciones AS observaciones,
        ', IFNULL(cols, ''), '
     FROM matricula m
     INNER JOIN institucion_seccion isec ON isec.id = m.id_institucion_seccion AND isec.estado = 1
     INNER JOIN institucion_grado ig ON ig.id = isec.id_institucion_grado AND ig.estado = 1
     INNER JOIN institucion_nivel iniv ON iniv.id = ig.id_institucion_nivel AND iniv.estado = 1
     INNER JOIN institucion_lectivo il ON il.id = iniv.id_institucion_lectivo AND il.estado = 1
     INNER JOIN usuario_docente ud ON ud.id = m.id_usuario_docente AND ud.estado = 1
     LEFT JOIN matricula_monto mm ON mm.matricula_id = m.id AND mm.estado = 1
     LEFT JOIN matricula_cobro mc ON mc.id = mm.matricula_cobro_id AND mc.estado = 1
     WHERE m.estado = 1
     GROUP BY m.id, il.nombre, iniv.nombre, ig.nombre, isec.nombre, ud.nombreyapellido, m.aforo, m.observaciones
     ORDER BY m.id'
    );

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pivot_matricula_mes_cobros` (IN `p_matricula_id` INT)  BEGIN
    DECLARE v_cols  LONGTEXT;
    DECLARE v_total LONGTEXT;
    DECLARE v_sql   LONGTEXT;

    SET SESSION group_concat_max_len = 1000000;

    /* =========================
       Columnas dinámicas
       ========================= */
    SELECT GROUP_CONCAT(DISTINCT
        CONCAT(
            'IFNULL(MAX(CASE ',
                'WHEN mcd.aplica = 1 ',
                ' AND mcd.estado = 1 ',
                ' AND mcd.matricula_cobro_id = ', mc.id,
                ' THEN mo.monto ',
            'END), 0) AS `', REPLACE(mc.nombre, '`', '``'), '`'
        )
        ORDER BY mc.id
        SEPARATOR ', '
    )
    INTO v_cols
    FROM matricula_cobro mc
    INNER JOIN matricula_cobro_detalle mcd
        ON mcd.matricula_cobro_id = mc.id
       AND mcd.estado = 1
       AND mcd.aplica = 1
    INNER JOIN matricula_mes mm
        ON mm.id = mcd.matricula_mes_id
       AND mm.estado = 1
       AND mm.institucion_lectivo_id = 1
    WHERE mc.estado = 1
      AND mc.apertura = 0;

    IF v_cols IS NULL OR v_cols = '' THEN
        SET v_cols = '0 AS `SIN_COBROS`';
    END IF;

    /* =========================
       TOTAL dinámico
       ========================= */
    SELECT GROUP_CONCAT(DISTINCT
        CONCAT(
            'IFNULL(MAX(CASE ',
                'WHEN mcd.aplica = 1 ',
                ' AND mcd.estado = 1 ',
                ' AND mcd.matricula_cobro_id = ', mc.id,
                ' THEN mo.monto ',
            'END), 0)'
        )
        ORDER BY mc.id
        SEPARATOR ' + '
    )
    INTO v_total
    FROM matricula_cobro mc
    INNER JOIN matricula_cobro_detalle mcd
        ON mcd.matricula_cobro_id = mc.id
       AND mcd.estado = 1
       AND mcd.aplica = 1
    INNER JOIN matricula_mes mm
        ON mm.id = mcd.matricula_mes_id
       AND mm.estado = 1
       AND mm.institucion_lectivo_id = 1
    WHERE mc.estado = 1
      AND mc.apertura = 0;

    IF v_total IS NULL OR v_total = '' THEN
        SET v_total = '0';
    END IF;

    /* =========================
       SQL final
       ========================= */
    SET v_sql = CONCAT(
        'SELECT ',
            'mm.id, ',
            'mm.institucion_lectivo_id, ',
            'il.nombre AS institucion_lectivo_nombre, ',
            'mm.nombre, ',
            'mm.fecha_vencimiento, ',
            'mm.mora, ',
            'mm.observaciones, ',
            v_cols, ', ',
            '(', v_total, ') AS `TOTAL` ',
        'FROM matricula_mes mm ',
        'INNER JOIN institucion_lectivo il ',
            'ON il.id = mm.institucion_lectivo_id ',
            'AND il.estado = 1 ',
        'LEFT JOIN matricula_cobro_detalle mcd ',
            'ON mcd.matricula_mes_id = mm.id ',
            'AND mcd.estado = 1 ',
        'LEFT JOIN matricula_monto mo ',
            'ON mo.matricula_cobro_id = mcd.matricula_cobro_id ',
            'AND mo.estado = 1 ',
            'AND mo.matricula_id = ', p_matricula_id, ' ',
        'WHERE mm.estado = 1 ',
          'AND mm.institucion_lectivo_id = 1 ',
        'GROUP BY mm.id ',
        'HAVING TOTAL > 0 ',
        'ORDER BY mm.id ASC'
    );

    SET @sql = v_sql;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_categoria`
--

CREATE TABLE `almacen_categoria` (
  `id` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_categoria`
--

INSERT INTO `almacen_categoria` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'CITA PSICOLÓGICA', '', '2026-01-05 09:34:57', 1),
(2, 'LIBRO ESCOLAR INICIAL', '', '2026-01-05 12:09:49', 1),
(3, 'LIBRO ESCOLAR PRIMARIA', '', '2026-01-05 12:09:57', 1),
(4, 'DOCUMENTOS', '', '2026-01-06 09:44:36', 1),
(5, 'PRENDA DE VESTIR', '', '2026-01-16 10:59:01', 1),
(6, 'OTROS PAGOS', '', '2026-01-21 12:17:58', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_comprobante`
--

CREATE TABLE `almacen_comprobante` (
  `id` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `impuesto` decimal(10,2) NOT NULL DEFAULT '0.00',
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_comprobante`
--

INSERT INTO `almacen_comprobante` (`id`, `nombre`, `impuesto`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'BOLETA', '0.00', '', '2026-01-05 05:44:12', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_ingreso`
--

CREATE TABLE `almacen_ingreso` (
  `id` int(11) NOT NULL,
  `usuario_apoderado_id` int(11) NOT NULL,
  `almacen_comprobante_id` int(11) NOT NULL,
  `numeracion` varchar(50) NOT NULL,
  `fecha` date NOT NULL,
  `almacen_metodo_pago_id` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_ingreso`
--

INSERT INTO `almacen_ingreso` (`id`, `usuario_apoderado_id`, `almacen_comprobante_id`, `numeracion`, `fecha`, `almacen_metodo_pago_id`, `total`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 2, 1, '000001', '2026-01-05', 3, '0.00', '', '2026-01-05 11:55:23', 1),
(2, 2, 1, '000002', '2026-01-05', 2, '0.00', '', '2026-01-05 12:17:01', 1),
(3, 2, 1, '000003', '2026-01-05', 2, '0.00', '', '2026-01-05 13:54:26', 1),
(4, 2, 1, '000004', '2026-01-06', 2, '0.00', '', '2026-01-06 09:47:49', 1),
(5, 2, 1, '000005', '2026-01-16', 2, '0.00', '', '2026-01-16 10:56:51', 1),
(6, 2, 1, '000006', '2026-01-16', 2, '0.00', '', '2026-01-16 11:04:23', 1),
(7, 2, 1, '000007', '2026-01-16', 2, '0.00', '', '2026-01-16 11:32:48', 1),
(8, 2, 1, '000008', '2026-01-21', 2, '0.00', '', '2026-01-21 12:15:17', 1),
(9, 2, 1, '000009', '2026-01-21', 2, '0.00', '', '2026-01-21 12:30:20', 1),
(10, 2, 1, '000010', '2026-01-30', 2, '0.00', '', '2026-01-30 10:23:10', 1),
(11, 2, 1, '000011', '2026-02-02', 2, '0.00', '', '2026-02-02 08:22:11', 1),
(12, 2, 1, '000012', '2026-02-02', 2, '0.00', '', '2026-02-02 08:57:47', 1),
(13, 2, 1, '000013', '2026-02-04', 2, '0.00', '', '2026-02-04 16:30:07', 1),
(14, 2, 1, '000014', '2026-02-24', 2, '0.00', '', '2026-02-24 10:24:18', 1),
(15, 2, 1, '000015', '2026-03-02', 2, '0.00', '', '2026-03-02 09:17:48', 1),
(16, 2, 1, '000016', '2026-03-05', 2, '0.00', '', '2026-03-05 10:29:07', 1),
(17, 82, 1, '000017', '2026-03-11', 2, '0.00', '', '2026-03-11 12:23:49', 1),
(18, 2, 1, '000018', '2026-03-18', 2, '0.00', '', '2026-03-18 12:58:32', 1),
(19, 2, 1, '000019', '2026-03-18', 2, '0.00', '', '2026-03-18 14:40:27', 1),
(20, 2, 1, '000020', '2026-07-01', 2, '0.00', '', '2026-07-01 12:35:12', 1);

--
-- Disparadores `almacen_ingreso`
--
DELIMITER $$
CREATE TRIGGER `manejar_stock_cambio_estado` AFTER UPDATE ON `almacen_ingreso` FOR EACH ROW BEGIN
    -- Si el estado cambia de 1 a 0, restar stock
    IF OLD.estado = 1 AND NEW.estado = 0 THEN
        UPDATE almacen_producto p
        JOIN almacen_ingreso_detalle d ON p.id = d.almacen_producto_id
        SET p.stock = p.stock - d.stock
        WHERE d.almacen_ingreso_id = NEW.id;
    END IF;

    -- Si el estado cambia de 0 a 1, restaurar stock
    IF OLD.estado = 0 AND NEW.estado = 1 THEN
        UPDATE almacen_producto p
        JOIN almacen_ingreso_detalle d ON p.id = d.almacen_producto_id
        SET p.stock = p.stock + d.stock
        WHERE d.almacen_ingreso_id = NEW.id;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_ingreso_detalle`
--

CREATE TABLE `almacen_ingreso_detalle` (
  `id` int(11) NOT NULL,
  `almacen_ingreso_id` int(11) NOT NULL,
  `almacen_producto_id` int(11) NOT NULL,
  `stock` int(11) NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL,
  `observaciones` text
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_ingreso_detalle`
--

INSERT INTO `almacen_ingreso_detalle` (`id`, `almacen_ingreso_id`, `almacen_producto_id`, `stock`, `precio_unitario`, `observaciones`) VALUES
(1, 1, 2, 10, '0.00', ''),
(2, 1, 1, 10, '0.00', ''),
(3, 2, 3, 15, '0.00', ''),
(4, 2, 4, 15, '0.00', ''),
(5, 2, 5, 15, '0.00', ''),
(6, 2, 6, 15, '0.00', ''),
(7, 2, 7, 15, '0.00', ''),
(8, 2, 8, 15, '0.00', ''),
(9, 2, 9, 15, '0.00', ''),
(10, 2, 10, 15, '0.00', ''),
(11, 2, 11, 15, '0.00', ''),
(12, 2, 12, 15, '0.00', ''),
(13, 3, 13, 15, '0.00', ''),
(14, 3, 14, 15, '0.00', ''),
(15, 3, 15, 15, '0.00', ''),
(16, 4, 18, 20, '0.00', ''),
(17, 4, 17, 20, '0.00', ''),
(18, 4, 16, 20, '0.00', ''),
(19, 5, 19, 15, '0.00', ''),
(20, 6, 20, 15, '0.00', ''),
(21, 6, 21, 15, '0.00', ''),
(22, 6, 22, 15, '0.00', ''),
(23, 6, 23, 15, '0.00', ''),
(24, 6, 24, 15, '0.00', ''),
(25, 6, 25, 15, '0.00', ''),
(26, 6, 26, 15, '0.00', ''),
(27, 6, 27, 15, '0.00', ''),
(28, 7, 28, 15, '0.00', ''),
(29, 7, 29, 15, '0.00', ''),
(30, 7, 30, 15, '0.00', ''),
(31, 7, 31, 15, '0.00', ''),
(32, 7, 32, 15, '0.00', ''),
(33, 7, 33, 15, '0.00', ''),
(34, 7, 34, 15, '0.00', ''),
(35, 7, 35, 15, '0.00', ''),
(36, 7, 36, 15, '0.00', ''),
(37, 7, 37, 15, '0.00', ''),
(38, 7, 38, 15, '0.00', ''),
(39, 7, 39, 15, '0.00', ''),
(40, 7, 40, 15, '0.00', ''),
(41, 7, 41, 15, '0.00', ''),
(42, 7, 42, 15, '0.00', ''),
(43, 7, 43, 15, '0.00', ''),
(44, 8, 45, 20, '0.00', ''),
(45, 8, 44, 20, '0.00', ''),
(46, 9, 48, 20, '0.00', ''),
(47, 9, 46, 20, '0.00', ''),
(48, 9, 47, 20, '0.00', ''),
(49, 10, 52, 15, '0.00', ''),
(50, 10, 53, 15, '0.00', ''),
(51, 10, 54, 15, '0.00', ''),
(52, 10, 55, 15, '0.00', ''),
(53, 10, 49, 15, '0.00', ''),
(54, 10, 50, 15, '0.00', ''),
(55, 10, 51, 15, '0.00', ''),
(56, 10, 57, 15, '0.00', ''),
(57, 10, 56, 15, '0.00', ''),
(58, 11, 61, 15, '0.00', ''),
(59, 11, 62, 15, '0.00', ''),
(60, 11, 63, 15, '0.00', ''),
(61, 11, 64, 15, '0.00', ''),
(62, 11, 58, 15, '0.00', ''),
(63, 11, 59, 15, '0.00', ''),
(64, 11, 60, 15, '0.00', ''),
(65, 11, 66, 15, '0.00', ''),
(66, 11, 65, 15, '0.00', ''),
(67, 11, 23, 15, '0.00', ''),
(68, 12, 1, 10, '0.00', ''),
(69, 13, 67, 10, '0.00', ''),
(70, 13, 68, 10, '0.00', ''),
(71, 13, 69, 10, '0.00', ''),
(72, 13, 70, 10, '0.00', ''),
(73, 14, 71, 15, '0.00', ''),
(74, 15, 72, 15, '0.00', ''),
(75, 16, 73, 10, '0.00', ''),
(76, 16, 74, 10, '0.00', ''),
(77, 17, 15, 50, '0.00', ''),
(78, 17, 72, 30, '0.00', ''),
(79, 18, 76, 15, '0.00', ''),
(80, 18, 75, 15, '0.00', ''),
(81, 18, 77, 15, '0.00', ''),
(82, 19, 72, 20, '0.00', ''),
(83, 20, 78, 15, '0.00', ''),
(84, 20, 79, 15, '0.00', '');

--
-- Disparadores `almacen_ingreso_detalle`
--
DELIMITER $$
CREATE TRIGGER `actualizar_stock_ingreso` AFTER INSERT ON `almacen_ingreso_detalle` FOR EACH ROW BEGIN
    -- Incrementar el stock del producto correspondiente
    UPDATE almacen_producto
    SET stock = stock + NEW.stock
    WHERE id = NEW.almacen_producto_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_metodo_pago`
--

CREATE TABLE `almacen_metodo_pago` (
  `id` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_metodo_pago`
--

INSERT INTO `almacen_metodo_pago` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'YAPE', '', '2026-01-05 05:42:51', 1),
(2, 'EFECTIVO', '', '2026-01-05 05:43:51', 1),
(3, 'TRANSFERENCIA', '', '2026-01-05 05:44:00', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_producto`
--

CREATE TABLE `almacen_producto` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` text,
  `categoria_id` int(11) NOT NULL,
  `precio_compra` decimal(10,2) NOT NULL,
  `precio_venta` decimal(10,2) NOT NULL,
  `stock` int(11) DEFAULT '0',
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_producto`
--

INSERT INTO `almacen_producto` (`id`, `nombre`, `descripcion`, `categoria_id`, `precio_compra`, `precio_venta`, `stock`, `fechacreado`, `estado`) VALUES
(1, 'CITA PSICOLÓGICA - PROGRAMADA', '', 1, '0.00', '50.00', 0, '2026-01-05 09:36:56', 1),
(2, 'CITA PSICOLÓGICA - INMEDIATA', '', 1, '0.00', '50.00', 10, '2026-01-05 09:36:56', 1),
(3, 'LIBRO INICIAL 2 AÑOS', '', 2, '0.00', '300.00', 8, '2026-01-05 12:12:50', 1),
(4, 'LIBRO INICIAL 3 AÑOS', '', 2, '0.00', '300.00', 3, '2026-01-05 12:12:50', 1),
(5, 'LIBRO INICIAL 4 AÑOS', '', 2, '0.00', '300.00', 10, '2026-01-05 12:12:50', 1),
(6, 'LIBRO INICIAL 5 AÑOS', '', 2, '0.00', '300.00', 9, '2026-01-05 12:12:50', 1),
(7, 'LIBRO PRIMARIA 1 GRADO', '', 3, '0.00', '260.00', 5, '2026-01-05 12:14:57', 1),
(8, 'LIBRO PRIMARIA 2 GRADO', '', 3, '0.00', '260.00', 8, '2026-01-05 12:14:57', 1),
(9, 'LIBRO PRIMARIA 3 GRADO', '', 3, '0.00', '270.00', 7, '2026-01-05 12:14:57', 1),
(10, 'LIBRO PRIMARIA 4 GRADO', '', 3, '0.00', '270.00', 6, '2026-01-05 12:14:57', 1),
(11, 'LIBRO PRIMARIA 5 GRADO', '', 3, '0.00', '290.00', 10, '2026-01-05 12:14:57', 1),
(12, 'LIBRO PRIMARIA 6 GRADO', '', 3, '0.00', '290.00', 4, '2026-01-05 12:14:57', 1),
(13, 'LIBRO PRIMARIA COMPUTACION', '', 3, '0.00', '120.00', 13, '2026-01-05 13:54:01', 1),
(14, 'LIBRO PRIMARIA INGLES', '', 3, '0.00', '110.00', 13, '2026-01-05 13:54:01', 1),
(15, 'RAZ-KIDS', '', 3, '0.00', '100.00', 20, '2026-01-05 13:54:01', 1),
(16, 'CONSTANCIA DE NO ADEUDO', '', 4, '0.00', '10.00', 7, '2026-01-06 09:47:18', 1),
(17, 'CONSTANCIA DE MATRICULA', '', 4, '0.00', '10.00', 4, '2026-01-06 09:47:18', 1),
(18, 'CERTIFICADO DE ESTUDIO', '', 4, '0.00', '80.00', 4, '2026-01-06 09:47:18', 1),
(19, 'PROMOCION - LIBRO PRIMARIA INGLES Y COMPUTACION', '', 3, '0.00', '220.00', 15, '2026-01-16 10:55:46', 0),
(20, 'BUZO TALLA 4', '', 5, '0.00', '76.00', 14, '2026-01-16 11:02:39', 1),
(21, 'BUZO TALLA 6', '', 5, '0.00', '76.00', 15, '2026-01-16 11:02:39', 1),
(22, 'BUZO TALLA 8', '', 5, '0.00', '76.00', 15, '2026-01-16 11:02:39', 1),
(23, 'BUZO TALLA 10', '', 5, '0.00', '78.00', 29, '2026-01-16 11:02:39', 1),
(24, 'BUZO TALLA 12', '', 5, '0.00', '80.00', 13, '2026-01-16 11:02:39', 1),
(25, 'BUZO TALLA 14', '', 5, '0.00', '82.00', 11, '2026-01-16 11:02:39', 1),
(26, 'BUZO TALLA 16', '', 5, '0.00', '83.00', 12, '2026-01-16 11:02:39', 1),
(27, 'BUZO TALLA S', '', 5, '0.00', '83.00', 14, '2026-01-16 11:02:39', 1),
(28, 'POLO BLANCO TALLA 4', '', 5, '0.00', '34.00', 14, '2026-01-16 11:25:35', 1),
(29, 'POLO BLANCO TALLA 6', '', 5, '0.00', '34.00', 11, '2026-01-16 11:25:35', 1),
(30, 'POLO BLANCO TALLA 8', '', 5, '0.00', '34.00', 12, '2026-01-16 11:25:35', 1),
(31, 'POLO BLANCO TALLA 10', '', 5, '0.00', '36.00', 9, '2026-01-16 11:25:35', 1),
(32, 'POLO BLANCO TALLA 12', '', 5, '0.00', '39.00', 11, '2026-01-16 11:25:35', 1),
(33, 'POLO BLANCO TALLA 14', '', 5, '0.00', '41.00', 9, '2026-01-16 11:25:35', 1),
(34, 'POLO BLANCO TALLA 16', '', 5, '0.00', '43.00', 11, '2026-01-16 11:25:35', 1),
(35, 'POLO BLANCO TALLA S', '', 5, '0.00', '47.00', 15, '2026-01-16 11:25:35', 1),
(36, 'POLO PLOMO TALLA 4', '', 5, '0.00', '34.00', 15, '2026-01-16 11:25:35', 1),
(37, 'POLO PLOMO TALLA 6', '', 5, '0.00', '34.00', 12, '2026-01-16 11:25:35', 1),
(38, 'POLO PLOMO TALLA 8', '', 5, '0.00', '34.00', 12, '2026-01-16 11:25:35', 1),
(39, 'POLO PLOMO TALLA 10', '', 5, '0.00', '36.00', 9, '2026-01-16 11:25:35', 1),
(40, 'POLO PLOMO TALLA 12', '', 5, '0.00', '39.00', 12, '2026-01-16 11:25:35', 1),
(41, 'POLO PLOMO TALLA 14', '', 5, '0.00', '41.00', 11, '2026-01-16 11:25:35', 1),
(42, 'POLO PLOMO TALLA 16', '', 5, '0.00', '43.00', 9, '2026-01-16 11:25:35', 1),
(43, 'POLO PLOMO TALLA S', '', 5, '0.00', '47.00', 13, '2026-01-16 11:25:35', 1),
(44, 'RESOLUCION DE TRASLADO', '', 4, '0.00', '30.00', 19, '2026-01-21 12:13:28', 1),
(45, 'CONSTANCIA DE CONDUCTA', '', 4, '0.00', '0.00', 19, '2026-01-21 12:13:28', 1),
(46, 'PROMOCIÓN IMPRESIÓN INICIAL - PAGO ANUAL', '', 6, '0.00', '80.00', 10, '2026-01-21 12:29:42', 1),
(47, 'PROMOCIÓN IMPRESIÓN PRIMARIA - PAGO ANUAL', '', 6, '0.00', '60.00', 17, '2026-01-21 12:29:42', 1),
(48, 'MANTENIMIENTO JULIO Y DICIEMBRE', '', 6, '0.00', '60.00', 19, '2026-01-21 12:29:42', 1),
(49, 'FALDA SHORT TALLA 4', '', 5, '0.00', '33.00', 11, '2026-01-30 10:22:36', 1),
(50, 'FALDA SHORT TALLA 6', '', 5, '0.00', '33.00', 13, '2026-01-30 10:22:36', 1),
(51, 'FALDA SHORT TALLA 8', '', 5, '0.00', '33.00', 14, '2026-01-30 10:22:36', 1),
(52, 'FALDA SHORT TALLA 10', '', 5, '0.00', '38.00', 14, '2026-01-30 10:22:36', 1),
(53, 'FALDA SHORT TALLA 12', '', 5, '0.00', '38.00', 14, '2026-01-30 10:22:36', 1),
(54, 'FALDA SHORT TALLA 14', '', 5, '0.00', '41.00', 12, '2026-01-30 10:22:36', 1),
(55, 'FALDA SHORT TALLA 16', '', 5, '0.00', '41.00', 13, '2026-01-30 10:22:36', 1),
(56, 'FALDA SHORT TALLA S', '', 5, '0.00', '43.00', 14, '2026-01-30 10:22:36', 1),
(57, 'FALDA SHORT TALLA M', '', 5, '0.00', '43.00', 15, '2026-01-30 10:22:36', 1),
(58, 'SHORT TALLA 4', '', 5, '0.00', '31.00', 14, '2026-02-02 08:21:11', 1),
(59, 'SHORT TALLA 6', '', 5, '0.00', '31.00', 14, '2026-02-02 08:21:11', 1),
(60, 'SHORT TALLA 8', '', 5, '0.00', '31.00', 14, '2026-02-02 08:21:11', 1),
(61, 'SHORT TALLA 10', '', 5, '0.00', '36.00', 13, '2026-02-02 08:21:11', 1),
(62, 'SHORT TALLA 12', '', 5, '0.00', '36.00', 13, '2026-02-02 08:21:11', 1),
(63, 'SHORT TALLA 14', '', 5, '0.00', '39.00', 14, '2026-02-02 08:21:11', 1),
(64, 'SHORT TALLA 16', '', 5, '0.00', '39.00', 12, '2026-02-02 08:21:11', 1),
(65, 'SHORT TALLA S', '', 5, '0.00', '41.00', 14, '2026-02-02 08:21:11', 1),
(66, 'SHORT TALLA M', '', 5, '0.00', '41.00', 14, '2026-02-02 08:21:11', 1),
(67, 'VACACIONES ÚTILES 2026 - 2 AÑOS', '', 6, '0.00', '180.00', 10, '2026-02-04 16:29:39', 1),
(68, 'VACACIONES ÚTILES 2026 - 3 AÑOS', '', 6, '0.00', '180.00', 10, '2026-02-04 16:29:39', 1),
(69, 'VACACIONES ÚTILES 2026 - 4 AÑOS', '', 6, '0.00', '180.00', 9, '2026-02-04 16:29:39', 1),
(70, 'VACACIONES ÚTILES 2026 - 5 AÑOS', '', 6, '0.00', '180.00', 10, '2026-02-04 16:29:39', 1),
(71, 'PACK EBENEZER', '', 6, '0.00', '15.00', 13, '2026-02-24 10:24:01', 1),
(72, 'CUADERNO DE CONTROL', '', 6, '0.00', '12.00', 13, '2026-03-02 09:17:30', 1),
(73, 'POLO BLANCO TALLA M', '', 5, '0.00', '51.00', 9, '2026-03-05 10:28:26', 1),
(74, 'POLO PLOMO TALLA M', '', 5, '0.00', '51.00', 8, '2026-03-05 10:28:26', 1),
(75, 'MANDIL DE ARTE Y MINICHEF', '', 5, '0.00', '80.00', 13, '2026-03-18 12:58:11', 1),
(76, 'MANDIL DE ARTE', '', 5, '0.00', '45.00', 15, '2026-03-18 12:58:11', 1),
(77, 'MANDIL DE MINICHEF', '', 5, '0.00', '45.00', 15, '2026-03-18 12:58:11', 1),
(78, 'POLO BLANCO TALLA 2', '', 5, '0.00', '30.00', 14, '2026-07-01 12:33:44', 1),
(79, 'POLO PLOMO TALLA 2', '', 5, '0.00', '30.00', 14, '2026-07-01 12:33:44', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_salida`
--

CREATE TABLE `almacen_salida` (
  `id` int(11) NOT NULL,
  `usuario_apoderado_id` int(11) NOT NULL,
  `almacen_comprobante_id` int(11) NOT NULL,
  `numeracion` varchar(50) NOT NULL,
  `fecha` date NOT NULL,
  `almacen_metodo_pago_id` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_salida`
--

INSERT INTO `almacen_salida` (`id`, `usuario_apoderado_id`, `almacen_comprobante_id`, `numeracion`, `fecha`, `almacen_metodo_pago_id`, `total`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 1, '000001', '2025-11-21', 1, '50.00', 'CITA PSICOLÓGICA – PROGRAMADA\r\nREALIZADA', '2026-01-05 11:56:09', 1),
(2, 3, 1, '000002', '2025-12-11', 1, '560.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 3 GRADO - 40 SOLES YAPE\r\nADELANTO DE PAGO LIBRO PRIMARIA 6 GRADO - 40 SOLES YAPE\r\n\r\nPAGO COMPLETO LIBRO PRIMARIA 3 GRADO - 210 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 6 GRADO - 230 SOLES YAPE\r\n\r\n40 SOLES AL PAGO DE MANTENIMIENTO', '2026-01-05 12:18:32', 1),
(3, 4, 1, '000003', '2025-12-12', 1, '370.00', 'PAGO COMPLETO - LIBRO PRIMARIA 4 GRADO\r\nPAGO COMPLETO - RAZ-KIDS', '2026-01-05 13:56:44', 1),
(4, 5, 1, '000004', '2025-12-15', 1, '50.00', 'CITA PSICOLÓGICA – PROGRAMADA\r\nATENDIDA', '2026-01-05 14:34:22', 1),
(5, 6, 1, '000005', '2025-12-15', 2, '30.00', 'CITA PSICOLÓGICA – PROGRAMADA\r\nATENDIDA', '2026-01-05 14:43:10', 1),
(6, 6, 1, '000006', '2025-12-15', 1, '370.00', 'EL MONTO EN EFECTIVO SE ENTREGO A LA DIRECTORA\r\n\r\nADELANTO DE PAGO REUNION DE PADRES - EFECTIVO\r\nLIBRO PRIMARIA 5 GRADO 20 SOLES\r\nLIBRO PRIMARIA 5 GRADO 250 SOLES\r\n\r\nADELANTO DE PAGO 15/12/2025 - EFECTIVO\r\nRAZ-KIDS - 20 SOLES\r\nRAZ-KIDS - 80 SOLES', '2026-01-05 14:44:39', 1),
(7, 7, 1, '000007', '2025-12-15', 1, '250.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-01-05 15:05:45', 1),
(8, 8, 1, '000008', '2025-12-15', 1, '350.00', 'LIBRO PRIMARIA 4 GRADO - 30 SOLES\r\nPROMOCION - LIBRO PRIMARIA INGLES Y COMPUTACION - 20 SOLES', '2026-01-06 11:51:36', 1),
(9, 9, 1, '000009', '2025-12-15', 1, '350.00', 'PROMOCION 250 SOLES\r\nADELANTO DE PAGO LIBRO PRIMARIA 4 GRADO - 30 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 4 GRADO - 220 SOLES YAPE\r\n\r\nADELANTO DE PAGO RAZ-KIDS - 30 SOLES YAPE\r\nPAGO COMPLETO RAZ-KIDS', '2026-01-06 11:55:29', 1),
(10, 12, 1, '000010', '2025-12-16', 3, '250.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-01-06 12:06:17', 1),
(11, 13, 1, '000011', '2025-12-29', 1, '390.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 6 GRADO - 30 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 6 GRADO - 260 YAPE\r\n\r\nPAGO COMPLETO RAZ-KIDS - 100 SOLES YAPE', '2026-01-06 12:10:08', 1),
(12, 14, 1, '000012', '2026-01-05', 2, '50.00', 'LAUANA GUANIÑO\r\n2 GRADO\r\nHORA DE EVALUACIÓN\r\nJUEVES 22 - 10 AM A 11 AM\r\nPUNTUALIDAD, SI LLEGA TARDE LA EVALUACIÓN DURARÁ SOLO EL TIEMPO RESTANTE', '2026-01-06 12:13:48', 1),
(13, 16, 1, '000013', '2025-12-15', 1, '250.00', 'PRECIO PROMOCION 250 SOLES\r\nADELANTO DE PAGO LIBRO PRIMARIA 4 GRADO - 30 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 4 GRADO - 220 SOLES YAPE', '2026-01-07 09:30:43', 1),
(14, 17, 1, '000014', '2025-12-18', 1, '290.00', 'LIBRO PRIMARIA 6 GRADO ADELANTO - 10 SOLES EFECTIVO\r\nPAGO COMPLETO LIBRO PRIMARIA 6 GRADO - 280 SOLES YAPE', '2026-01-07 09:32:48', 1),
(15, 20, 1, '000015', '2026-01-07', 1, '50.00', 'CITA PENDIENTE', '2026-01-07 15:56:56', 1),
(16, 21, 1, '000016', '2026-01-08', 2, '90.00', 'DOCUMENTACION PENDIENTE.\r\nLA APODERADA MENCIONA QUE LA DOCUMENTACION LO RECOGERA SU HIJO.', '2026-01-08 09:56:50', 1),
(17, 8, 1, '000017', '2026-01-13', 1, '100.00', 'DOCUMENTOS ENTREGADOS 26/01', '2026-01-13 11:44:14', 1),
(18, 25, 1, '000018', '2026-01-16', 1, '100.00', 'DOCUMENTOS PENDIENTES', '2026-01-16 12:27:24', 1),
(19, 26, 1, '000019', '2026-01-19', 2, '100.00', 'DOCUMENTOS ENTREGADOS', '2026-01-19 10:46:08', 1),
(20, 27, 1, '000020', '2026-01-19', 1, '50.00', 'HASSAN BAZALAR\r\n2 GRADO\r\nHORA DE EVALUACIÓN\r\nJUEVES 22 - 12 PM A 1 PM\r\nPUNTUALIDAD, SI LLEGA TARDE LA EVALUACIÓN DURARÁ SOLO EL TIEMPO RESTANTE', '2026-01-20 10:05:00', 1),
(21, 28, 1, '000021', '2026-01-19', 1, '50.00', 'EYDAN VALDIVIEZO\r\n1 GRADO\r\nHORA DE EVALUACIÓN\r\nJUEVES 22 - 11 AM A 12 PM\r\nPUNTUALIDAD, SI LLEGA TARDE LA EVALUACIÓN DURARÁ SOLO EL TIEMPO RESTANTE', '2026-01-20 14:35:03', 1),
(22, 25, 1, '000022', '2026-01-20', 1, '30.00', 'DOCUMENTOS PENDIENTES', '2026-01-21 12:16:06', 1),
(23, 3, 1, '000023', '2025-12-11', 1, '180.00', '', '2026-01-21 14:23:37', 1),
(24, 31, 1, '000024', '2026-01-21', 2, '80.00', '', '2026-01-22 10:05:43', 1),
(25, 32, 1, '000025', '2026-01-21', 2, '50.00', 'CITA ATENDIDA\r\nZULEIDY CAROLINA VENTURA ZEA\r\nCHAVEZ VENTURA IVANNA DEL CARMEN\r\n910063816\r\n4 GRADO\r\nJUEVES 22 DE ENERO', '2026-01-22 10:29:44', 1),
(26, 9, 1, '000026', '2026-01-27', 1, '100.00', 'ENTREGA PENDIENTE', '2026-01-27 11:02:17', 1),
(27, 37, 1, '000027', '2026-01-30', 1, '387.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 6 GRADO - 135 SOLES 30/01\r\nPAGO COMPLETO LIBRO PRIMARIA 6 GRADO - 135 SOLES 10/03', '2026-01-30 10:30:37', 1),
(28, 38, 1, '000028', '2026-01-30', 1, '100.00', 'PENDIENTE DE ENTREGA', '2026-01-30 11:59:37', 1),
(29, 39, 1, '000029', '2026-01-30', 1, '50.00', 'CITA ATENDIDA\r\nMARYCIELO NASHELI ESPINAL LEVANO\r\nESPINAL LEVANO JHARED DASIEL ENRIQUE\r\n968151666\r\n2 GRADO\r\nJUEVES 05 DE FEBRERO\r\n09:00 AM A 10:00 AM', '2026-01-30 12:09:05', 1),
(30, 22, 1, '000030', '2026-01-30', 3, '620.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-01-30 14:34:02', 1),
(31, 24, 1, '000031', '2026-01-30', 1, '50.00', 'CITA ATENDIDA\r\nLISBETH DAYANA FLORES TRUJILLO\r\nDIONICIO FLORES KAYLANI CATALINA\r\n993747432\r\n3 AÑOS\r\nJUEVES 05 DE FEBRERO\r\n10:00 AM A 11:00 AM', '2026-01-30 15:23:55', 1),
(32, 42, 1, '000032', '2026-02-02', 2, '50.00', 'CITA ATENDIDA\r\nANGELICA MARIELA PRADO NEYRA\r\nURBAY PRADO LUKAS ALESSANDRO\r\n924339115\r\n1 GRADO\r\nJUEVES 05 DE FEBRERO\r\n12:00 PM A 01:00 PM', '2026-02-02 09:01:21', 1),
(33, 43, 1, '000033', '2026-02-02', 1, '100.00', 'DOCUMENTOS ENTREGADOS\r\n09 DE FEBRERO DEL 2026', '2026-02-02 12:02:18', 1),
(34, 44, 1, '000034', '2026-02-02', 1, '50.00', 'CITA ATENDIDA\r\nEDITH YOLANDA LOPEZ CURE\r\nREYNA LOPEZ JOAO JOSE\r\n980602670\r\n4 AÑOS\r\nJUEVES 05 DE FEBRERO\r\n11:00 AM A 12:00 PM', '2026-02-02 14:15:29', 1),
(35, 45, 1, '000035', '2026-02-03', 1, '50.00', 'CITA ATENDIDA\r\nEMELY CERVANTES DE LA CRUZ\r\nTANTARUNA CERVANTES SANTIAGO ALESSANDRO\r\n912008608\r\n1 GRADO\r\nJUEVES 05 DE FEBRERO\r\n01:00 PM A 02:00 PM', '2026-02-03 12:00:08', 1),
(36, 11, 1, '000036', '2026-02-03', 2, '290.00', 'ADELANTO DE PAGO 30 SOLES LIBRO PRIMARIA 6 GRADO - 30 SOLES\r\nPAGO COMPLETO 290 SOLES LIBRO PRIMARIA 6 GRADO - 260 SOLES\r\n\r\nPENDIENTE VUELTO POR YAPE - 977164577 LISETH KATHERINE PALACIOS BERMUDEZ - 40 SOLES', '2026-02-03 15:13:47', 1),
(37, 36, 1, '000037', '2026-01-01', 1, '360.00', 'ADELANTO DE PAGO RAZ-KIDS - 30 SOLES YAPE\r\nCOMPLETO PAGO RAZ-KIDS - 70 SOLES YAPE\r\n\r\nADELANTO DE PAGO LIBRO PRIMARIA 1 GRADO - 20 SOLES\r\nCOMPLETO PAGO LIBRO PRIMARIA 1 GRADO - 240 SOLES', '2026-02-03 23:23:27', 1),
(38, 47, 1, '000038', '2026-02-04', 2, '100.00', '', '2026-02-04 16:32:47', 1),
(39, 40, 1, '000039', '2026-02-05', 1, '270.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 3 GRADO - 30 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 3 GRADO - 240 SOLES YAPE', '2026-02-05 09:14:39', 1),
(40, 1, 1, '000040', '2026-02-05', 1, '300.00', 'PAGO COMPLETO - PENDIENTE ENTREGA', '2026-02-05 09:31:06', 1),
(41, 23, 1, '000041', '2026-02-05', 1, '520.00', 'PAGO COMPLETO LIBRO PRIMARIA 6 GRADO - 290 SOLES YAPE\r\nDEVOLUCION LIBRO PRIMARIA COMPUTACION Y LIBRO PRIMARIA INGLES - 230 SOLES\r\nSE ELIMINO RAZKIDS', '2026-02-05 10:24:33', 1),
(42, 48, 1, '000042', '2026-02-05', 1, '302.00', 'LIBRO PRIMARIA 5 GRADO 100 YAPE / 190 EFECTIVO - PAGO COMPLETO\r\nCUADERNO DE CONTROL 12 EFECTIVO', '2026-02-05 12:04:37', 1),
(43, 31, 1, '000043', '2026-02-05', 1, '300.00', 'PAGO COMPLETO - PENDIENTE DE ENTRAGA', '2026-02-05 15:52:26', 1),
(44, 35, 1, '000044', '2026-02-05', 1, '300.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-02-05 16:01:56', 1),
(45, 1, 1, '000045', '2026-02-05', 1, '300.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-02-05 16:02:51', 0),
(46, 51, 1, '000046', '2026-02-09', 1, '100.00', 'PENDIENTE DE ENTREGA', '2026-02-09 08:35:56', 1),
(47, 41, 1, '000047', '2026-02-09', 3, '290.00', 'PAGO COMPLETO - LIBRO PRIMARIA 6 GRADO', '2026-02-09 08:43:02', 1),
(48, 5, 1, '000048', '2026-02-09', 1, '300.00', 'PAGO COMPLETO', '2026-02-09 08:44:22', 1),
(49, 32, 1, '000049', '2026-02-09', 2, '382.00', 'PAGO COMPLETO LIBRO PRIMARIA 4 GRADO - YAPE 40 SOLES / 230 EFECTIVO\r\nRAZ-KIDS 100 EFECTIVO\r\nCUADERNO DE CONTROL 12 EFECTIVO\r\n\r\nPENDIENTE VUELTO 3 SOLES AL NUMERO 910063816', '2026-02-09 08:48:29', 1),
(50, 52, 1, '000050', '2026-02-09', 2, '200.00', 'PENDIENTE DE ENTREGA', '2026-02-09 15:13:10', 1),
(51, 54, 1, '000051', '2026-02-10', 1, '50.00', 'CITA PENDIENTE\r\nYENY MARCELA NOEL CLERQUE\r\nROSAS NOEL ANTONELA FRANCESCA\r\n976246137\r\n4 AÑOS\r\nPOR CONFIRMAR FECHA Y HORA', '2026-02-11 08:16:13', 1),
(52, 36, 1, '000052', '2026-01-01', 1, '30.00', 'ADELANTO DE PAGO\r\nPROMOCION - LIBRO PRIMARIA INGLES Y COMPUTACION\r\nPAGO TOTAL 220 SOLES', '2026-02-11 08:48:45', 0),
(53, 55, 1, '000053', '2026-02-11', 1, '50.00', 'CITA PENDIENTE\r\nWENDY JULIANA SUAREZ TERRONES\r\nMANCO SUAREZ ARIANNA MASSIEL\r\n915150897\r\n3 AÑOS\r\nPENDIENTE FECHA Y HORA', '2026-02-11 11:12:37', 1),
(54, 34, 1, '000054', '2026-02-11', 1, '300.00', 'PAGO COMPLETO - PENDINETE DE ENTREGA', '2026-02-11 11:14:27', 1),
(55, 6, 1, '000055', '2026-02-11', 2, '300.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-02-11 15:22:55', 1),
(56, 10, 1, '000056', '2026-02-12', 1, '100.00', '', '2026-02-12 16:54:08', 1),
(57, 50, 1, '000057', '2026-02-12', 1, '300.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-02-16 21:55:09', 1),
(58, 42, 1, '000058', '2026-02-16', 1, '260.00', 'PAGO COMPLETO', '2026-02-17 18:43:19', 1),
(59, 58, 1, '000059', '2026-02-19', 1, '90.00', 'DOCUMENTOS PENDIENTE DE ENTREGA\r\nFECHA JUEVES 26', '2026-02-19 11:31:13', 1),
(60, 46, 1, '000060', '2026-02-19', 1, '300.00', 'PAGO COMPLETO - PENDIENTE DE ENTREGA', '2026-02-19 14:21:17', 1),
(61, 7, 1, '000061', '2026-03-21', 1, '100.00', 'SE CAMBIA EL PAGO DE LIBRO PRIMARIA COMPUTACION A RAZ-KIDS\r\nPENDIENTE 20 SOLES', '2026-02-19 14:26:14', 1),
(62, 59, 1, '000062', '2026-02-19', 1, '300.00', '', '2026-02-19 15:17:08', 1),
(63, 59, 1, '000063', '2026-02-19', 1, '80.00', '', '2026-02-19 15:18:09', 1),
(64, 60, 1, '000064', '2026-02-19', 1, '200.00', 'FECHA DE ENTREGA 26 DE FEBRERO', '2026-02-19 15:32:20', 1),
(65, 61, 1, '000065', '2026-02-19', 1, '50.00', 'CITA PENDIENTE\r\nKARINA LICET OCHANTE HUYHUA\r\nPORTAL OCHANTE KEREN MICAELA\r\n940189176\r\nNUNCA FUE AL COLEGIO, CUMPLE 7 EN SEPTIEMBRE\r\nCAL.LOS PENSAMIENTOS NRO. 261\r\nPENDIENTE FECHA Y HORA', '2026-02-19 15:45:53', 1),
(66, 35, 1, '000066', '2026-02-19', 1, '80.00', '', '2026-02-19 15:47:50', 1),
(67, 30, 1, '000067', '2026-02-19', 1, '50.00', 'ADELANTO DE PAGO - LIBRO INICIAL 2 AÑOS\r\nMONTO TOTAL 300 SOLES', '2026-02-19 16:24:44', 1),
(68, 8, 1, '000068', '2026-02-23', 1, '300.00', 'PAGO COMPLETO - LIBRO INICIAL 5 AÑOS', '2026-02-23 12:00:28', 1),
(69, 63, 1, '000069', '2026-02-23', 1, '300.00', 'PAGO COMPLETO - LIBRO INICIAL 2 AÑOS', '2026-02-23 12:01:33', 1),
(70, 15, 1, '000070', '2026-02-21', 1, '100.00', '', '2026-02-23 14:39:03', 1),
(71, 65, 1, '000071', '2026-02-24', 1, '300.00', 'PAGO COMPLETO - LIBRO INICIAL 3 AÑOS', '2026-02-24 09:48:52', 1),
(72, 11, 1, '000072', '2026-02-24', 1, '153.00', '100 EFECTIVO - 56 YAPE\r\nCAMBIO PACK EBENEZER X CUADERNO DE CONTROL - DEVOLUCION 3 SOLES - YAPE 977164577', '2026-02-24 10:26:10', 1),
(73, 50, 1, '000073', '2026-02-24', 1, '38.00', 'ENTREGADO', '2026-02-24 10:27:52', 1),
(74, 67, 1, '000074', '2026-02-24', 1, '90.00', 'FECHA DE ENTREGA 03 DE MARZO', '2026-02-24 10:35:01', 1),
(75, 3, 1, '000075', '2026-02-25', 1, '250.00', 'PENDIENTE DE ENTREGA - POLO PLOMO TALLA 14', '2026-02-25 09:53:25', 1),
(76, 24, 1, '000076', '2026-02-25', 1, '300.00', 'PAGO COMPLETO', '2026-02-25 15:16:02', 1),
(77, 29, 1, '000077', '2026-02-25', 1, '50.00', 'ADELANTO DE PAGO - LIBRO INICIAL 3 AÑOS\r\nPAGO TOTAL 300 SOLES', '2026-02-26 08:32:39', 1),
(78, 62, 1, '000078', '2026-02-26', 3, '530.00', 'ADELANTO DE LIBRO PRIMARIA 1 GRADO - 100 SOLES YAPE\r\nADELANTO DE LIBRO PRIMARIA 1 GRADO - 160 SOLES YAPE\r\n\r\nADELANTO DE LIBRO PRIMARIA 3 GRADO - 100 SOLES YAPE\r\nADELANTO DE LIBRO PRIMARIA 3 GRADO - 120 SOLES YAPE\r\nADELANTO DE LIBRO PRIMARIA 3 GRADO - 50 SOLES EFECTIVO', '2026-02-26 09:30:46', 1),
(79, 55, 1, '000079', '2026-02-26', 1, '50.00', 'ADELANTO DE PAGO - LIBRO INICIAL 3 AÑOS\r\nMONTO TOTAL 300 SOLES', '2026-02-26 14:25:02', 1),
(80, 66, 1, '000080', '2026-02-27', 1, '260.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 2 GRADO - 30 SOLES\r\nPAGO COMPLETO LIBRO PRIMARIA 2 GRADO - 230 SOLES', '2026-02-27 09:19:52', 1),
(81, 77, 1, '000081', '2026-02-27', 1, '772.00', 'ADELANTO DE PAGO - LIBRO PRIMARIA 1 GRADO Y LIBRO PRIMARIA 2 GRADO - 200 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 1 GRADO Y LIBRO PRIMARIA 2 GRADO', '2026-02-27 14:44:17', 1),
(82, 78, 1, '000082', '2026-02-27', 1, '50.00', 'CITA PENDIENTE\r\nNATALI STEFANI POMALAZA FERNANDEZ\r\nGOMEZ POMALAZA DOMINICK EMILIANO ALFREDO\r\n966306903\r\n3 AÑOS\r\nPOR CONFIRMAR FECHA Y HORA', '2026-02-28 09:10:49', 1),
(83, 79, 1, '000083', '2026-03-02', 2, '821.00', 'PENDIENTE DE ENTREGA\r\nBUZO TALLA 10\r\n\r\nEFECTIVO 820 SOLES\r\nYAPE 1 SOLES', '2026-03-02 09:23:16', 1),
(84, 42, 1, '000084', '2026-03-02', 1, '80.00', 'ENTREGADO', '2026-03-02 09:44:40', 1),
(85, 42, 1, '000085', '2026-03-02', 1, '100.00', '', '2026-03-02 09:50:19', 1),
(86, 48, 1, '000086', '2026-03-01', 3, '100.00', '', '2026-03-02 14:38:56', 1),
(87, 45, 1, '000087', '2026-03-02', 3, '260.00', 'PAGO COMPLETO LIBRO PRIMARIA 1 GRADO', '2026-03-02 14:50:52', 1),
(88, 76, 1, '000088', '2026-03-02', 1, '300.00', 'PAGO COMPLETO LIBRO INICIAL 3 AÑOS', '2026-03-02 15:33:07', 1),
(89, 19, 1, '000089', '2026-03-02', 1, '260.00', 'PAGO COMPLETO LIBRO PRIMARIA 1 GRADO', '2026-03-02 15:41:57', 1),
(90, 74, 1, '000090', '2026-03-03', 1, '50.00', 'ADELANTO DE PAGO - LIBRO INICIAL 2 AÑOS', '2026-03-03 08:31:56', 1),
(91, 78, 1, '000091', '2026-03-03', 1, '50.00', 'ADELANTO DE PAGO - LIBRO INICIAL 3 AÑOS', '2026-03-03 13:53:16', 1),
(92, 33, 1, '000092', '2026-03-03', 1, '300.00', 'PAGO COMPLETO - LIBRO INICIAL 3 AÑOS', '2026-03-03 14:13:06', 1),
(93, 53, 1, '000093', '2026-03-03', 1, '300.00', 'PAGO COMPLETO LIBRO INICIAL 5 AÑOS', '2026-03-03 20:00:03', 1),
(94, 70, 1, '000094', '2026-03-03', 1, '300.00', 'PAGO COMPLETO', '2026-03-03 20:01:44', 1),
(95, 45, 1, '000095', '2026-03-05', 1, '102.00', '', '2026-03-05 10:14:49', 1),
(96, 41, 1, '000096', '2026-03-05', 1, '92.00', '', '2026-03-05 10:30:52', 1),
(97, 42, 1, '000097', '2026-03-05', 1, '39.00', '', '2026-03-05 10:33:56', 1),
(98, 69, 1, '000098', '2026-03-05', 1, '131.00', 'SE ENTREGO COMPLETO', '2026-03-05 11:43:52', 1),
(99, 81, 1, '000099', '2026-03-05', 2, '129.00', 'SE ENTREGO POLO TALLA 14 11/03/26', '2026-03-05 17:46:23', 1),
(100, 69, 1, '000100', '2026-03-05', 2, '146.00', 'MINICHEF Y ARTE 80\r\nSE ENTREGO TODO', '2026-03-05 22:17:45', 1),
(101, 18, 1, '000101', '2026-03-05', 1, '46.00', 'SE ENTREGO TODO', '2026-03-05 22:18:45', 1),
(102, 50, 1, '000102', '2026-03-05', 1, '200.00', '2 MANDILES 80', '2026-03-05 22:21:44', 1),
(103, 81, 1, '000103', '2026-03-05', 2, '50.00', 'PENDIENTE CITA', '2026-03-05 22:26:24', 1),
(104, 69, 1, '000104', '2026-03-05', 1, '390.00', 'PAGO COMPLETO - LIBRO PRIMARIA 5 GRADO', '2026-03-06 07:59:17', 1),
(105, 55, 1, '000105', '2026-03-05', 2, '97.00', '', '2026-03-06 08:15:10', 1),
(106, 12, 1, '000106', '2026-03-06', 2, '100.00', '', '2026-03-06 11:14:46', 1),
(107, 40, 1, '000107', '2026-03-06', 1, '38.00', '', '2026-03-06 12:03:01', 1),
(108, 40, 1, '000108', '2026-03-06', 1, '12.00', '', '2026-03-06 12:05:12', 1),
(109, 83, 1, '000109', '2026-03-06', 1, '270.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 3 GRADO - 50 SOLES YAPE\r\nADELANTO DE PAGO LIBRO PRIMARIA 3 GRADO - 200 SOLES YAPE\r\nPAG COMPLETO - PENDIENTE VUELTO X YAPE\r\nSE ENTREGA COMPLETO', '2026-03-06 12:11:00', 1),
(110, 84, 1, '000110', '2026-03-06', 1, '82.00', 'PAGO COMPLETO\r\nYAPE 20 SOLES / YAPE 2 SOLES / EFECTIVO 60 SOLES', '2026-03-06 12:44:03', 1),
(111, 85, 1, '000111', '2026-03-06', 1, '519.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 6 GRADO - 50 SOLES / PAGO TOTAL 290 SOLES\r\nCITA PSICOLÓGICA - PROGRAMADA - 100 SOLES', '2026-03-06 13:24:13', 1),
(112, 32, 1, '000112', '2026-03-06', 2, '121.00', '', '2026-03-06 13:30:08', 1),
(113, 85, 1, '000113', '2026-03-06', 1, '97.00', '2 MANDILES X 80 SOLES\r\nPENDIENTE DE ENTREGA POLO PLOMO TALLA 8', '2026-03-06 22:51:23', 1),
(114, 86, 1, '000114', '2026-03-06', 1, '31.00', '', '2026-03-06 22:55:08', 1),
(115, 62, 1, '000115', '2026-03-06', 1, '24.00', '', '2026-03-06 22:55:39', 1),
(116, 74, 1, '000116', '2026-03-06', 1, '67.00', 'MANDIL DE ARTE 45 SOLES', '2026-03-06 22:57:27', 1),
(117, 55, 1, '000117', '2026-03-06', 1, '12.00', 'DOS MANDILES X 80 SOLES', '2026-03-06 22:59:55', 1),
(118, 70, 1, '000118', '2026-03-06', 1, '66.00', 'PENDIENTE DE ENTREGA - POLO PLOMO TALLA 10', '2026-03-06 23:05:17', 1),
(119, 13, 1, '000119', '2026-03-09', 1, '12.00', '', '2026-03-09 09:54:55', 1),
(120, 88, 1, '000120', '2026-03-09', 1, '182.00', 'SE ENTREGO COMPLETO', '2026-03-09 10:17:57', 1),
(121, 88, 1, '000121', '2026-03-09', 1, '580.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 6 GRADO - 50 SOLES / PAGO TOTAL 290 SOLES\r\nADELANTO DE PAGO LIBRO PRIMARIA 5 GRADO - 50 SOLES / PAGO TOTAL 290 SOLES\r\n\r\nPAGO COMPLETO LIBRO PRIMARIA 6 GRADO\r\nPAGO COMPLETO LIBRO PRIMARIA 5 GRADO', '2026-03-09 10:19:15', 1),
(122, 15, 1, '000122', '2026-03-09', 1, '260.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 1 GRADO - 30 SOLES YAPE\r\nPAGO COMPLETO LIBRO PRIMARIA 1 GRADO - 230 SOLES YAPE', '2026-03-09 13:07:45', 1),
(123, 8, 1, '000123', '2026-03-10', 1, '39.00', '', '2026-03-10 10:26:05', 1),
(124, 71, 1, '000124', '2026-03-10', 1, '64.00', '', '2026-03-10 11:29:57', 1),
(125, 27, 1, '000125', '2026-03-10', 1, '102.00', '', '2026-03-10 12:19:50', 1),
(126, 37, 1, '000126', '2026-03-10', 1, '100.00', '', '2026-03-10 12:27:49', 1),
(127, 22, 1, '000127', '2026-03-10', 2, '41.00', '', '2026-03-10 14:57:23', 1),
(128, 82, 1, '000128', '2026-03-10', 2, '202.00', 'ADELANTO DE PAGO LIBRO INICIAL 4 AÑOS - 100 SOLES EFECTIVO / PAGO TOTAL 300 SOLES', '2026-03-10 15:33:04', 1),
(129, 17, 1, '000129', '2026-03-11', 1, '126.00', 'SE ENTREGO COMPLETO', '2026-03-11 12:17:25', 1),
(130, 36, 1, '000130', '2026-03-11', 1, '12.00', '', '2026-03-11 12:30:30', 1),
(131, 71, 1, '000131', '2026-03-11', 1, '31.00', 'SE ENTREGO CONFORME', '2026-03-11 12:31:37', 1),
(132, 56, 1, '000132', '2026-03-11', 1, '12.00', 'SE ENTREGO A LA TUTORA.', '2026-03-11 12:32:28', 1),
(133, 66, 1, '000133', '2026-03-11', 1, '112.00', 'SE ENTREGO CONFORME', '2026-03-11 12:42:43', 1),
(134, 30, 1, '000134', '2026-03-11', 1, '12.00', '', '2026-03-11 12:51:43', 1),
(135, 22, 1, '000135', '2026-03-12', 2, '12.00', '', '2026-03-12 07:38:55', 1),
(136, 23, 1, '000136', '2026-03-12', 1, '12.00', '', '2026-03-12 07:39:56', 1),
(137, 4, 1, '000137', '2026-03-12', 2, '12.00', '', '2026-03-12 07:40:48', 1),
(138, 7, 1, '000138', '2026-03-12', 2, '12.00', '', '2026-03-12 07:44:24', 1),
(139, 49, 1, '000139', '2026-03-12', 1, '12.00', '', '2026-03-12 07:46:12', 1),
(140, 9, 1, '000140', '2026-03-12', 2, '12.00', '', '2026-03-12 07:47:03', 1),
(141, 17, 1, '000141', '2026-03-12', 1, '24.00', '', '2026-03-12 08:02:44', 1),
(142, 88, 1, '000142', '2026-03-12', 1, '24.00', '', '2026-03-12 08:46:40', 1),
(143, 68, 1, '000143', '2026-03-12', 1, '251.00', 'YAPE 1 - 231 SOLES\r\nYAPE 2 - 20 SOLES\r\n\r\nSE ENTREGO COMPLETO', '2026-03-12 12:00:30', 1),
(144, 27, 1, '000144', '2026-03-12', 1, '360.00', '', '2026-03-12 13:11:48', 1),
(145, 19, 1, '000145', '2026-03-13', 1, '12.00', 'ENTREGADO AL FAMILIAR DE LA MENOR', '2026-03-13 14:30:21', 1),
(146, 12, 1, '000146', '2026-03-13', 2, '12.00', '', '2026-03-13 14:38:45', 1),
(147, 83, 1, '000147', '2026-03-13', 2, '20.00', '', '2026-03-13 14:53:52', 1),
(148, 49, 1, '000148', '2026-03-13', 1, '100.00', '', '2026-03-13 18:52:35', 1),
(149, 29, 1, '000149', '2026-03-13', 1, '77.00', '', '2026-03-13 18:59:33', 1),
(150, 87, 1, '000150', '2026-03-13', 2, '111.00', '', '2026-03-13 19:05:43', 1),
(151, 90, 1, '000151', '2026-03-14', 3, '1180.00', '', '2026-03-14 00:52:17', 1),
(152, 49, 1, '000152', '2026-02-12', 1, '270.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 4 GRADO - 30 SOLES YAPE\r\nADELANTO DE PAGO LIBRO PRIMARIA 4 GRADO - 140 SOLES YAPE\r\nADELANTO DE PAGO LIBRO PRIMARIA 4 GRADO - 100 SOLES YAPE', '2026-03-14 19:32:45', 1),
(153, 68, 1, '000153', '2026-03-16', 1, '560.00', 'PAGO COMPLETO LIBRO PRIMARIA 4 GRADO Y LIBRO PRIMARIA 5 GRADO', '2026-03-16 07:47:08', 1),
(154, 80, 1, '000154', '2026-03-16', 1, '12.00', '', '2026-03-16 07:48:08', 1),
(155, 68, 1, '000155', '2026-03-16', 1, '200.00', '', '2026-03-16 07:50:42', 1),
(156, 6, 1, '000156', '2026-03-16', 2, '12.00', '', '2026-03-16 08:37:41', 1),
(157, 45, 1, '000157', '2026-03-16', 1, '12.00', '', '2026-03-16 08:39:56', 1),
(158, 3, 1, '000158', '2026-03-16', 1, '12.00', '', '2026-03-16 08:42:18', 1),
(159, 3, 1, '000159', '2026-03-16', 1, '200.00', '', '2026-03-16 08:47:33', 1),
(160, 92, 1, '000160', '2026-03-16', 1, '100.00', 'FECHA DE ENTREGA 23 DE MARZO', '2026-03-16 12:27:42', 1),
(161, 41, 1, '000161', '2026-03-16', 1, '100.00', '', '2026-03-16 12:48:40', 1),
(162, 64, 1, '000162', '2026-03-16', 1, '300.00', 'PAGO COMPLETO LIBRO INICIAL 2 AÑOS', '2026-03-16 13:01:41', 1),
(163, 18, 1, '000163', '2026-03-16', 2, '300.00', 'PAGO COMPLETO LIBRO INICIAL 4 AÑOS', '2026-03-16 13:02:12', 1),
(164, 37, 1, '000164', '2026-03-16', 2, '12.00', '', '2026-03-16 14:25:03', 1),
(165, 42, 1, '000165', '2026-03-16', 1, '12.00', '', '2026-03-16 14:27:08', 1),
(166, 56, 1, '000166', '2026-03-16', 2, '370.00', 'PAGO COMPLETO LIBRO PRIMARIA 3 GRADO Y RAZ-KIDS\r\nPENDIENTE VUELTO 991358862 HECTOR', '2026-03-16 14:35:35', 1),
(167, 71, 1, '000167', '2026-03-16', 2, '272.00', 'PAGO COMPLETO LIBRO PRIMARIA 1 GRADO\r\n\r\nEFECTIVO 130\r\nYAPE 112', '2026-03-16 14:42:54', 1),
(168, 81, 1, '000168', '2026-03-16', 2, '370.00', 'PAGO TOTAL', '2026-03-16 14:46:45', 1),
(169, 73, 1, '000169', '2026-03-17', 1, '270.00', '', '2026-03-17 07:45:20', 1),
(170, 40, 1, '000170', '2026-03-17', 1, '100.00', '', '2026-03-17 08:09:09', 1),
(171, 69, 1, '000171', '2026-03-17', 1, '300.00', 'ADELANTO DE PAGO LIBRO INICIAL 4 AÑOS - 120 SOLES YAPE\r\nADELANTO DE PAGO LIBRO INICIAL 4 AÑOS - 120 SOLES YAPE\r\nADELANTO DE PAGO LIBRO INICIAL 4 AÑOS - 60 SOLES YAPE', '2026-03-17 13:05:59', 1),
(172, 15, 1, '000172', '2026-03-18', 1, '34.00', 'SE ENTREGO COMPLETO', '2026-03-18 12:13:07', 1),
(173, 29, 1, '000173', '2026-03-18', 1, '80.00', '', '2026-03-18 12:58:56', 1),
(174, 84, 1, '000174', '2026-03-18', 1, '260.00', 'ADELANTO DE PAGO LIBRO PRIMARIA 1 GRADO - 160 SOLES YAPE\r\n80 SOLES YAPE\r\n20 EFECTIVO', '2026-03-18 14:26:40', 1),
(175, 90, 1, '000175', '2026-03-18', 1, '36.00', 'PENDIENTE VUELTO 14 SOLES - 934911576 - CELIA PEREZ NOA YAPE', '2026-03-18 14:42:16', 1),
(176, 84, 1, '000176', '2026-03-18', 1, '12.00', '', '2026-03-18 14:45:22', 1),
(177, 23, 1, '000177', '2026-03-19', 1, '100.00', '', '2026-03-19 10:40:23', 1),
(178, 17, 1, '000178', '2026-03-18', 1, '100.00', '', '2026-03-19 10:41:41', 1),
(179, 77, 1, '000179', '2026-03-20', 1, '200.00', '', '2026-03-20 14:36:32', 1),
(180, 49, 1, '000180', '2026-03-20', 1, '41.00', '', '2026-03-20 14:52:17', 1),
(181, 83, 1, '000181', '2026-03-23', 1, '100.00', '', '2026-03-23 12:04:51', 1),
(182, 62, 1, '000182', '2026-03-24', 2, '200.00', '', '2026-03-24 07:44:25', 1),
(183, 66, 1, '000183', '2026-03-24', 1, '80.00', '', '2026-03-24 07:55:45', 1),
(184, 19, 1, '000184', '2026-03-02', 2, '100.00', '', '2026-03-24 08:49:49', 1),
(185, 73, 1, '000185', '2026-03-24', 1, '100.00', '', '2026-03-24 12:33:14', 1),
(186, 16, 1, '000186', '2026-03-24', 1, '100.00', '', '2026-03-24 12:46:19', 1),
(187, 71, 1, '000187', '2026-03-24', 1, '100.00', '', '2026-03-24 14:33:35', 1),
(188, 85, 1, '000188', '2026-03-25', 1, '200.00', '', '2026-03-25 14:00:39', 1),
(189, 45, 1, '000189', '2026-03-25', 1, '100.00', '', '2026-03-26 07:46:27', 1),
(190, 94, 1, '000190', '2026-03-26', 1, '20.00', 'SOLO PAGO 1 MES - 20 SOLES', '2026-03-26 12:56:23', 1),
(191, 85, 1, '000191', '2026-03-26', 1, '290.00', '', '2026-03-26 13:21:41', 1),
(192, 76, 1, '000192', '2026-02-27', 1, '80.00', '', '2026-03-31 12:18:41', 1),
(193, 10, 1, '000193', '2026-03-31', 1, '12.00', '', '2026-03-31 14:55:16', 1),
(194, 95, 1, '000194', '2026-04-01', 1, '311.00', 'BUZO TALLA 12 CUPON DE REGALO', '2026-04-01 10:36:16', 1),
(195, 80, 1, '000195', '2026-04-06', 1, '100.00', '', '2026-04-06 12:30:14', 1),
(196, 56, 1, '000196', '2026-04-07', 2, '82.00', 'PENDIENTE VUELTO 18 SOLES - 991358862 HECTOR', '2026-04-07 14:41:57', 1),
(197, 94, 1, '000197', '2026-04-01', 1, '197.00', 'LIBRO INICIAL 2 AÑOS - ADELANTO', '2026-04-08 12:34:11', 1),
(198, 80, 1, '000198', '2026-04-08', 1, '140.00', 'LIBRO PRIMARIA 2 GRADO ADELANTO DE PAGO - 140 SOLES\r\nPAGO TOTAL 260 SOLES', '2026-04-09 13:48:29', 1),
(199, 84, 1, '000199', '2026-04-14', 2, '100.00', '', '2026-04-14 14:13:49', 1),
(200, 81, 1, '000200', '2026-04-29', 2, '83.00', 'ENTREGADO COMPLETO', '2026-04-29 14:29:08', 1),
(201, 98, 1, '000201', '2026-05-04', 1, '80.00', 'PAGO COMPLETO', '2026-05-04 13:35:11', 1),
(202, 22, 1, '000202', '2026-05-26', 2, '83.00', 'SE ENTREGO COMPLETO', '2026-05-26 14:34:10', 1),
(203, 101, 1, '000203', '2026-07-01', 2, '264.00', '', '2026-07-01 12:54:34', 1),
(204, 5, 1, '000204', '2026-09-02', 1, '100.00', '', '2026-09-02 09:01:48', 1),
(205, 62, 1, '000205', '2026-03-16', 2, '50.00', 'LIBRO PRIMARIA 1 GRADO - SOLO SE REALIZO EL PAGO DE 50 SOLES - PENDIENTE 210 SOLES\r\nREALIZAR EL PAGO YAPE AL NUMERO 976300448 - CECILIA MANRIQUE', '2026-11-19 14:37:32', 1),
(206, 62, 1, '000206', '2026-03-16', 2, '50.00', 'LIBRO PRIMARIA 3 GRADO - SOLO SE REALIZO EL PAGO DE 50 SOLES - PENDIENTE 220 SOLES\r\nREALIZAR EL PAGO YAPE AL NUMERO 976300448 - CECILIA MANRIQUE', '2026-11-19 14:39:06', 1);

--
-- Disparadores `almacen_salida`
--
DELIMITER $$
CREATE TRIGGER `manejar_stock_cambio_estado_salida` AFTER UPDATE ON `almacen_salida` FOR EACH ROW BEGIN
    -- Si el estado cambia de 1 a 0, restaurar stock
    IF OLD.estado = 1 AND NEW.estado = 0 THEN
        UPDATE almacen_producto p
        JOIN almacen_salida_detalle d ON p.id = d.almacen_producto_id
        SET p.stock = p.stock + d.stock
        WHERE d.almacen_salida_id = NEW.id;
    END IF;

    -- Si el estado cambia de 0 a 1, reducir stock
    IF OLD.estado = 0 AND NEW.estado = 1 THEN
        UPDATE almacen_producto p
        JOIN almacen_salida_detalle d ON p.id = d.almacen_producto_id
        SET p.stock = p.stock - d.stock
        WHERE d.almacen_salida_id = NEW.id;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `almacen_salida_detalle`
--

CREATE TABLE `almacen_salida_detalle` (
  `id` int(11) NOT NULL,
  `almacen_salida_id` int(11) NOT NULL,
  `almacen_producto_id` int(11) NOT NULL,
  `stock` int(11) NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL,
  `observaciones` text
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `almacen_salida_detalle`
--

INSERT INTO `almacen_salida_detalle` (`id`, `almacen_salida_id`, `almacen_producto_id`, `stock`, `precio_unitario`, `observaciones`) VALUES
(1, 1, 1, 1, '50.00', ''),
(2, 2, 9, 1, '270.00', '250'),
(3, 2, 12, 1, '290.00', '270'),
(4, 3, 10, 1, '270.00', 'PAGO COMPLETO'),
(7, 4, 1, 1, '50.00', ''),
(8, 5, 1, 1, '30.00', ''),
(12, 7, 9, 1, '250.00', ''),
(13, 8, 10, 1, '250.00', ''),
(16, 9, 10, 1, '250.00', '250.00'),
(19, 10, 9, 1, '250.00', ''),
(20, 11, 12, 1, '290.00', ''),
(21, 12, 1, 1, '50.00', ''),
(22, 6, 12, 1, '270.00', '270.00'),
(23, 13, 10, 1, '250.00', ''),
(24, 14, 12, 1, '290.00', '270.00'),
(25, 15, 1, 1, '50.00', ''),
(26, 16, 17, 1, '10.00', ''),
(27, 16, 18, 1, '80.00', ''),
(28, 17, 18, 1, '80.00', ''),
(29, 17, 17, 1, '10.00', ''),
(30, 17, 16, 1, '10.00', ''),
(31, 18, 18, 1, '80.00', ''),
(32, 18, 17, 1, '10.00', ''),
(33, 18, 16, 1, '10.00', ''),
(34, 19, 18, 1, '80.00', ''),
(35, 19, 17, 1, '10.00', ''),
(36, 19, 16, 1, '10.00', ''),
(37, 20, 1, 1, '50.00', ''),
(38, 21, 1, 1, '50.00', ''),
(39, 22, 44, 1, '30.00', ''),
(40, 22, 45, 1, '0.00', ''),
(41, 23, 48, 1, '60.00', ''),
(42, 23, 47, 2, '60.00', ''),
(47, 24, 46, 1, '80.00', ''),
(48, 25, 1, 1, '50.00', ''),
(49, 26, 18, 1, '80.00', ''),
(50, 26, 17, 1, '10.00', ''),
(51, 26, 16, 1, '10.00', ''),
(52, 27, 33, 2, '38.00', ''),
(53, 27, 54, 1, '41.00', ''),
(54, 27, 12, 1, '270.00', 'PROMO 270.00 SOLES'),
(55, 28, 18, 1, '80.00', ''),
(56, 28, 17, 1, '10.00', ''),
(57, 28, 16, 1, '10.00', ''),
(58, 29, 1, 1, '50.00', ''),
(59, 30, 12, 1, '290.00', ''),
(60, 31, 1, 1, '50.00', ''),
(61, 32, 1, 1, '50.00', ''),
(62, 33, 18, 1, '80.00', ''),
(63, 33, 17, 1, '10.00', ''),
(64, 33, 16, 1, '10.00', ''),
(65, 34, 1, 1, '50.00', ''),
(66, 35, 1, 1, '50.00', ''),
(67, 36, 12, 1, '290.00', ''),
(69, 38, 69, 1, '100.00', ''),
(70, 39, 9, 1, '270.00', '270.00'),
(71, 40, 4, 1, '300.00', ''),
(72, 41, 12, 1, '290.00', ''),
(73, 42, 11, 1, '290.00', '290.00'),
(74, 43, 4, 1, '300.00', ''),
(75, 44, 3, 1, '300.00', ''),
(76, 45, 4, 1, '300.00', ''),
(77, 41, 13, 1, '120.00', ''),
(78, 41, 14, 1, '110.00', ''),
(80, 46, 16, 1, '10.00', ''),
(81, 46, 17, 1, '10.00', ''),
(82, 46, 18, 1, '80.00', ''),
(83, 47, 12, 1, '290.00', '290.00'),
(84, 48, 4, 1, '300.00', '300.00'),
(85, 49, 10, 1, '270.00', '40 YAPE / 230 EFECTIVO'),
(86, 50, 18, 2, '80.00', ''),
(87, 50, 17, 2, '10.00', ''),
(88, 50, 16, 2, '10.00', ''),
(89, 30, 13, 1, '120.00', ''),
(90, 30, 14, 1, '110.00', ''),
(91, 30, 15, 1, '100.00', ''),
(92, 51, 1, 1, '50.00', ''),
(93, 52, 19, 1, '30.00', '220.00'),
(94, 53, 1, 1, '50.00', ''),
(95, 54, 4, 1, '300.00', ''),
(96, 55, 5, 1, '300.00', ''),
(97, 56, 15, 1, '100.00', ''),
(98, 57, 6, 1, '300.00', ''),
(99, 58, 7, 1, '260.00', '260.00'),
(100, 3, 15, 1, '100.00', ''),
(101, 59, 18, 1, '80.00', ''),
(102, 59, 17, 1, '10.00', ''),
(104, 60, 3, 1, '300.00', ''),
(106, 62, 5, 1, '300.00', ''),
(107, 63, 46, 1, '80.00', ''),
(108, 64, 17, 2, '10.00', ''),
(109, 64, 16, 2, '10.00', ''),
(110, 64, 18, 2, '80.00', ''),
(111, 65, 1, 1, '50.00', ''),
(112, 66, 46, 1, '80.00', ''),
(113, 67, 3, 1, '50.00', ''),
(114, 68, 6, 1, '300.00', '300.00'),
(115, 69, 3, 1, '300.00', ''),
(116, 70, 15, 1, '100.00', ''),
(117, 71, 4, 1, '300.00', '300.00'),
(118, 72, 65, 1, '41.00', ''),
(119, 72, 15, 1, '100.00', ''),
(121, 73, 52, 1, '38.00', ''),
(122, 74, 17, 1, '10.00', ''),
(123, 74, 18, 1, '80.00', ''),
(124, 75, 43, 1, '47.00', ''),
(125, 75, 25, 1, '82.00', ''),
(126, 75, 27, 1, '80.00', ''),
(127, 75, 41, 1, '41.00', ''),
(128, 76, 4, 1, '300.00', ''),
(129, 77, 4, 1, '50.00', '300.00'),
(130, 78, 7, 1, '260.00', '260.00'),
(131, 78, 9, 1, '270.00', '270.00'),
(132, 79, 4, 1, '50.00', '300.00'),
(133, 80, 8, 1, '260.00', '30'),
(134, 81, 25, 1, '82.00', ''),
(135, 81, 31, 1, '33.00', ''),
(136, 81, 39, 1, '33.00', ''),
(137, 81, 34, 1, '40.00', ''),
(138, 81, 42, 1, '40.00', ''),
(139, 81, 71, 2, '12.00', ''),
(140, 81, 7, 1, '260.00', '260.00'),
(141, 81, 8, 1, '260.00', '260.00'),
(142, 82, 1, 1, '50.00', ''),
(143, 83, 4, 1, '300.00', ''),
(144, 83, 8, 1, '260.00', ''),
(145, 83, 72, 2, '12.00', ''),
(146, 83, 25, 1, '82.00', ''),
(147, 83, 23, 1, '78.00', ''),
(148, 83, 33, 1, '41.00', ''),
(149, 83, 31, 1, '36.00', 'ENTREGADO'),
(150, 84, 63, 1, '39.00', ''),
(151, 84, 33, 1, '41.00', ''),
(152, 85, 15, 1, '100.00', ''),
(153, 86, 15, 1, '100.00', ''),
(154, 87, 7, 1, '260.00', ''),
(155, 88, 4, 1, '300.00', ''),
(156, 89, 7, 1, '260.00', ''),
(157, 90, 3, 1, '50.00', '300.00'),
(158, 91, 4, 1, '50.00', ''),
(159, 92, 4, 1, '300.00', ''),
(160, 93, 6, 1, '300.00', ''),
(161, 94, 6, 1, '300.00', ''),
(162, 95, 62, 1, '36.00', ''),
(163, 95, 31, 1, '33.00', ''),
(164, 95, 39, 1, '33.00', ''),
(165, 96, 73, 1, '46.00', ''),
(166, 96, 74, 1, '46.00', ''),
(167, 97, 40, 1, '39.00', ''),
(168, 42, 72, 1, '12.00', ''),
(169, 98, 64, 1, '39.00', ''),
(170, 98, 34, 1, '40.00', ''),
(171, 98, 42, 1, '40.00', ''),
(172, 98, 72, 1, '12.00', ''),
(173, 99, 41, 1, '38.00', ''),
(174, 99, 33, 1, '38.00', ''),
(175, 99, 54, 1, '41.00', ''),
(176, 99, 72, 1, '12.00', ''),
(177, 100, 49, 2, '33.00', ''),
(178, 100, 29, 1, '34.00', ''),
(179, 100, 37, 1, '34.00', ''),
(180, 100, 72, 1, '12.00', ''),
(181, 101, 38, 1, '34.00', ''),
(182, 101, 72, 1, '12.00', ''),
(183, 102, 32, 1, '36.00', ''),
(184, 102, 40, 2, '36.00', ''),
(185, 102, 72, 1, '12.00', ''),
(186, 102, 46, 1, '80.00', ''),
(187, 103, 1, 1, '50.00', ''),
(188, 104, 11, 1, '290.00', ''),
(189, 104, 15, 1, '100.00', ''),
(190, 105, 50, 1, '33.00', ''),
(191, 105, 29, 1, '32.00', ''),
(192, 105, 37, 1, '32.00', ''),
(193, 106, 15, 1, '100.00', ''),
(194, 107, 53, 1, '38.00', ''),
(195, 108, 72, 1, '12.00', ''),
(196, 109, 9, 1, '270.00', '270.00'),
(199, 110, 42, 1, '43.00', ''),
(200, 110, 64, 1, '39.00', ''),
(201, 111, 33, 1, '38.00', ''),
(202, 111, 41, 1, '38.00', ''),
(203, 111, 54, 1, '41.00', ''),
(204, 111, 72, 1, '12.00', ''),
(205, 111, 12, 1, '290.00', '290.00'),
(206, 111, 1, 2, '50.00', ''),
(207, 112, 34, 1, '40.00', ''),
(208, 112, 42, 1, '40.00', ''),
(209, 112, 55, 1, '41.00', ''),
(210, 49, 15, 1, '100.00', ''),
(211, 49, 72, 1, '12.00', ''),
(212, 113, 38, 1, '32.00', ''),
(213, 113, 30, 1, '32.00', ''),
(214, 113, 51, 1, '33.00', ''),
(215, 114, 58, 1, '31.00', ''),
(216, 115, 72, 2, '12.00', ''),
(217, 116, 28, 1, '34.00', ''),
(218, 116, 49, 1, '33.00', ''),
(219, 117, 72, 1, '12.00', ''),
(220, 118, 31, 1, '33.00', ''),
(221, 118, 39, 1, '33.00', ''),
(222, 119, 72, 1, '12.00', ''),
(223, 120, 43, 1, '47.00', ''),
(224, 120, 74, 1, '51.00', ''),
(225, 120, 56, 1, '43.00', ''),
(226, 120, 66, 1, '41.00', ''),
(227, 121, 12, 1, '290.00', ''),
(228, 121, 11, 1, '290.00', ''),
(229, 122, 7, 1, '260.00', ''),
(230, 123, 32, 1, '39.00', ''),
(231, 124, 30, 1, '32.00', ''),
(232, 124, 38, 1, '32.00', ''),
(233, 125, 39, 1, '33.00', ''),
(234, 125, 61, 1, '36.00', ''),
(235, 125, 31, 1, '33.00', ''),
(236, 126, 15, 1, '100.00', ''),
(237, 127, 55, 1, '41.00', ''),
(238, 128, 31, 1, '33.00', ''),
(239, 128, 39, 1, '33.00', ''),
(240, 128, 61, 1, '36.00', ''),
(241, 128, 5, 1, '100.00', '300 pago total'),
(242, 37, 15, 1, '100.00', ''),
(243, 37, 7, 1, '260.00', ''),
(244, 129, 26, 1, '83.00', ''),
(245, 129, 42, 1, '43.00', ''),
(246, 72, 72, 1, '12.00', ''),
(247, 130, 72, 1, '12.00', ''),
(248, 131, 60, 1, '31.00', ''),
(249, 132, 72, 1, '12.00', ''),
(250, 133, 72, 1, '12.00', ''),
(251, 133, 15, 1, '100.00', ''),
(252, 134, 72, 1, '12.00', ''),
(253, 135, 72, 1, '12.00', ''),
(254, 136, 72, 1, '12.00', ''),
(255, 137, 72, 1, '12.00', ''),
(256, 138, 72, 1, '12.00', ''),
(257, 139, 72, 1, '12.00', ''),
(258, 140, 72, 1, '12.00', ''),
(259, 141, 72, 2, '12.00', ''),
(260, 142, 72, 2, '12.00', ''),
(261, 143, 32, 1, '36.00', ''),
(263, 143, 34, 1, '40.00', ''),
(264, 143, 42, 1, '40.00', ''),
(265, 143, 62, 1, '36.00', ''),
(266, 143, 64, 1, '39.00', ''),
(267, 143, 72, 2, '12.00', ''),
(268, 143, 39, 1, '36.00', ''),
(269, 144, 8, 1, '260.00', ''),
(270, 144, 15, 1, '100.00', ''),
(271, 145, 72, 1, '12.00', ''),
(272, 146, 72, 1, '12.00', ''),
(273, 147, 72, 2, '10.00', ''),
(274, 11, 15, 1, '100.00', ''),
(275, 148, 15, 1, '100.00', ''),
(276, 149, 29, 1, '34.00', ''),
(277, 149, 59, 1, '31.00', ''),
(278, 149, 72, 1, '12.00', ''),
(279, 150, 50, 1, '33.00', ''),
(280, 150, 29, 1, '33.00', ''),
(281, 150, 37, 1, '33.00', ''),
(282, 150, 72, 1, '12.00', ''),
(283, 151, 15, 1, '100.00', ''),
(284, 151, 6, 2, '300.00', ''),
(285, 151, 8, 1, '260.00', ''),
(286, 151, 47, 1, '60.00', ''),
(287, 151, 46, 2, '80.00', ''),
(288, 152, 10, 1, '270.00', ''),
(289, 153, 10, 1, '270.00', ''),
(290, 153, 11, 1, '290.00', ''),
(291, 154, 72, 1, '12.00', ''),
(292, 155, 15, 2, '100.00', ''),
(293, 156, 72, 1, '12.00', ''),
(294, 157, 72, 1, '12.00', ''),
(295, 158, 72, 1, '12.00', ''),
(296, 159, 15, 2, '100.00', ''),
(297, 9, 15, 1, '100.00', '100.00'),
(298, 160, 18, 1, '80.00', ''),
(299, 160, 16, 1, '10.00', ''),
(300, 160, 17, 1, '10.00', ''),
(301, 161, 15, 1, '100.00', ''),
(302, 162, 3, 1, '300.00', ''),
(303, 163, 5, 1, '300.00', ''),
(304, 6, 15, 1, '100.00', ''),
(305, 164, 72, 1, '12.00', ''),
(306, 165, 72, 1, '12.00', ''),
(307, 166, 9, 1, '270.00', ''),
(308, 166, 15, 1, '100.00', ''),
(309, 167, 7, 1, '260.00', ''),
(310, 167, 72, 1, '12.00', ''),
(311, 168, 10, 1, '270.00', ''),
(312, 168, 15, 1, '100.00', ''),
(313, 8, 15, 1, '100.00', ''),
(314, 169, 10, 1, '270.00', ''),
(315, 170, 15, 1, '100.00', ''),
(316, 171, 5, 1, '300.00', ''),
(317, 172, 30, 1, '34.00', ''),
(318, 173, 75, 1, '80.00', ''),
(319, 174, 7, 1, '260.00', '260.00'),
(320, 175, 72, 3, '12.00', ''),
(321, 176, 72, 1, '12.00', ''),
(322, 177, 15, 1, '100.00', ''),
(323, 178, 15, 1, '100.00', ''),
(324, 179, 15, 2, '100.00', ''),
(325, 180, 41, 1, '41.00', ''),
(326, 61, 15, 1, '100.00', ''),
(327, 181, 15, 1, '100.00', ''),
(328, 182, 15, 2, '100.00', ''),
(329, 183, 24, 1, '80.00', ''),
(330, 184, 15, 1, '100.00', ''),
(331, 185, 15, 1, '100.00', ''),
(332, 186, 15, 1, '100.00', ''),
(333, 187, 15, 1, '100.00', ''),
(334, 188, 15, 2, '100.00', ''),
(335, 189, 15, 1, '100.00', ''),
(336, 190, 46, 1, '20.00', ''),
(337, 191, 11, 1, '290.00', ''),
(338, 192, 46, 1, '80.00', ''),
(339, 193, 72, 1, '12.00', ''),
(340, 194, 72, 1, '12.00', ''),
(341, 194, 8, 1, '260.00', ''),
(343, 194, 32, 1, '39.00', ''),
(344, 194, 24, 1, '0.00', 'CUPON DE REGALO'),
(345, 195, 15, 1, '100.00', ''),
(346, 196, 25, 1, '82.00', ''),
(347, 197, 3, 1, '150.00', '300 total'),
(348, 197, 49, 1, '35.00', ''),
(349, 197, 72, 1, '12.00', ''),
(350, 198, 8, 1, '140.00', '260.00'),
(351, 199, 15, 1, '100.00', ''),
(352, 200, 26, 1, '83.00', ''),
(353, 201, 46, 1, '80.00', ''),
(354, 202, 26, 1, '83.00', ''),
(355, 203, 79, 1, '32.00', ''),
(356, 203, 78, 1, '32.00', ''),
(357, 203, 46, 1, '40.00', ''),
(358, 203, 75, 1, '80.00', ''),
(359, 203, 20, 1, '80.00', ''),
(360, 204, 16, 1, '10.00', ''),
(361, 204, 18, 1, '80.00', ''),
(362, 204, 17, 1, '10.00', ''),
(363, 205, 7, 1, '50.00', '260.00'),
(364, 206, 9, 1, '50.00', '270.00');

--
-- Disparadores `almacen_salida_detalle`
--
DELIMITER $$
CREATE TRIGGER `actualizar_stock_salida` AFTER INSERT ON `almacen_salida_detalle` FOR EACH ROW BEGIN
    -- Reducir el stock del producto correspondiente
    UPDATE almacen_producto
    SET stock = stock - NEW.stock
    WHERE id = NEW.almacen_producto_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `biblioteca_libro`
--

CREATE TABLE `biblioteca_libro` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `stock` int(11) NOT NULL DEFAULT '0',
  `observaciones` text,
  `fecha_creado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `biblioteca_libro`
--

INSERT INTO `biblioteca_libro` (`id`, `codigo`, `nombre`, `stock`, `observaciones`, `fecha_creado`, `estado`) VALUES
(1, '00000A', 'ARTE DIVERTIDO PARA NIÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(2, '00001A', 'CREA ANIMALES DE ORIGAMI', 1, NULL, '2026-11-17 12:35:44', 1),
(3, '00002A', 'MANUALIDADES CON GOMA EVA PARA DECORAR', 1, NULL, '2026-11-17 12:35:44', 1),
(4, '00003A', 'ADIVINANZAS INGENIOSAS', 1, NULL, '2026-11-17 12:35:44', 1),
(5, '00004A', 'CREACIONES CON FOAMI', 1, NULL, '2026-11-17 12:35:44', 1),
(6, '00005A', 'ADIVINANZAS PARA JUGAR', 1, NULL, '2026-11-17 12:35:44', 1),
(7, '00006A', 'CUENTOS DEL BOSQUE', 1, NULL, '2026-11-17 12:35:44', 1),
(8, '00007A', 'CUENTOS DE AVENTURA', 1, NULL, '2026-11-17 12:35:44', 1),
(9, '00008A', 'CUENTOS MAGICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(10, '00009A', 'CUENTOS DE LA NATURALEZA', 1, NULL, '2026-11-17 12:35:44', 1),
(11, '00010A', 'CUENTOS DE PRINCIPES Y PRINCESAS', 1, NULL, '2026-11-17 12:35:44', 1),
(12, '00011A', 'CUENTOS DE FANTASIA', 1, NULL, '2026-11-17 12:35:44', 1),
(13, '00012A', 'CUENTOS DE ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(14, '00013A', 'CUENTOS DE NIÑAS', 1, NULL, '2026-11-17 12:35:44', 1),
(15, '00014A', 'CUENTOS DIVERTIDOS', 1, NULL, '2026-11-17 12:35:44', 1),
(16, '00015A', 'CUENTOS DE NIÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(17, '00016A', 'CUENTOS DE LA SELVA', 1, NULL, '2026-11-17 12:35:44', 1),
(18, '00017A', 'ADIVINANZAS GENIALES', 1, NULL, '2026-11-17 12:35:44', 1),
(19, '00018A', 'FLORIDO EL GUACAMAYO COLORIDO', 1, NULL, '2026-11-17 12:35:44', 1),
(20, '00019A', 'MARICUCHA LA TRUCHA', 1, NULL, '2026-11-17 12:35:44', 1),
(21, '00020A', 'RENAN EL TUCAN', 1, NULL, '2026-11-17 12:35:44', 1),
(22, '00021A', 'MARTIN EL CUY BAILARIN', 1, NULL, '2026-11-17 12:35:44', 1),
(23, '00022A', 'ROGELIO PETIRROJO', 1, NULL, '2026-11-17 12:35:44', 1),
(24, '00023A', 'LULU TORTUGA', 1, NULL, '2026-11-17 12:35:44', 1),
(25, '00024A', 'MODORRO, REY DE LAS ABEJAS', 1, NULL, '2026-11-17 12:35:44', 1),
(26, '00025A', 'DINOSAURIOS DE COLORES', 1, NULL, '2026-11-17 12:35:44', 1),
(27, '00026A', 'CONTANDO INSECTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(28, '00027A', 'AMIGOS OPUESTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(29, '00028A', 'UN DIA EN LA ESCUELA', 1, NULL, '2026-11-17 12:35:44', 1),
(30, '00029A', 'UN DIA EN LA GRANJA', 1, NULL, '2026-11-17 12:35:44', 1),
(31, '00030A', 'UN DIA EN LA CIUDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(32, '00031B', 'UN DIA EN LA CIUDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(33, '00032B', 'UN DIA EN LA ESCUELA', 1, NULL, '2026-11-17 12:35:44', 1),
(34, '00033A', 'TOBY EL TRENCITO', 1, NULL, '2026-11-17 12:35:44', 1),
(35, '00034A', 'NIÑO QUE ORA', 1, NULL, '2026-11-17 12:35:44', 1),
(36, '00035A', 'LOS 5 LENGUAJES DEL AMOR DE LOS NIÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(37, '00036A', 'DIVISION', 1, NULL, '2026-11-17 12:35:44', 1),
(38, '00037A', 'DISNEY - PRINCESAS REDIANTES', 1, NULL, '2026-11-17 12:35:44', 1),
(39, '00038A', 'PALACE PETS - TIERNOS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(40, '00039A', 'MINNIE - UN DIA ESPECIAL', 1, NULL, '2026-11-17 12:35:44', 1),
(41, '00040A', 'LA CASA DE MICKEY MOUSE - UN DIA CON AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(42, '00041A', 'THOMAS & FRIENDS (THOMAS Y SUS AMIGOS)', 1, NULL, '2026-11-17 12:35:44', 1),
(43, '00042A', 'AMIGOS ADORABLES', 1, NULL, '2026-11-17 12:35:44', 1),
(44, '00043A', 'CARS, MI CARRERA FAVORITA', 1, NULL, '2026-11-17 12:35:44', 1),
(45, '00044A', 'RISOTO, EL PERRO QUE SOÑABA SER GATO', 1, NULL, '2026-11-17 12:35:44', 1),
(46, '00045A', 'DISNEY - HADAS (LIBRO DE ACTIVIDADES)', 1, NULL, '2026-11-17 12:35:44', 1),
(47, '00046A', 'CASA ENCANTADA DE LOS NUMEROS', 1, NULL, '2026-11-17 12:35:44', 1),
(48, '00047A', 'EL CASTILLO DE LOS COLORES', 1, NULL, '2026-11-17 12:35:44', 1),
(49, '00048A', 'EL BARCO PIRATA DE LAS FORMAS', 1, NULL, '2026-11-17 12:35:44', 1),
(50, '00049A', 'DE VISITA AL FONDO DEL MAR', 1, NULL, '2026-11-17 12:35:44', 1),
(51, '00050A', 'JUGANDO EN EL JARDIN', 1, NULL, '2026-11-17 12:35:44', 1),
(52, '00051A', 'JUGANDO EN EL MAR', 1, NULL, '2026-11-17 12:35:44', 1),
(53, '00052A', 'CONTENTOS A LA ESCUELA', 1, NULL, '2026-11-17 12:35:44', 1),
(54, '00053A', 'MI PRIMERA ENCICLOPEDIA VISUAL EL ALFABETO', 1, NULL, '2026-11-17 12:35:44', 1),
(55, '00054A', 'EL GATO CON BOTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(56, '00055A', 'LA BELLA DURMIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(57, '00056A', 'BLANCANIEVES', 1, NULL, '2026-11-17 12:35:44', 1),
(58, '00057A', 'CAPERUCITA ROJA', 1, NULL, '2026-11-17 12:35:44', 1),
(59, '00058A', 'MIS PRIMERAS FABULAS', 1, NULL, '2026-11-17 12:35:44', 1),
(60, '00059A', 'ED, EL OLVIDADIZO ELEFANTE', 1, NULL, '2026-11-17 12:35:44', 1),
(61, '00060A', 'TE ENCONTRE CARACOL', 1, NULL, '2026-11-17 12:35:44', 1),
(62, '00061A', 'MANNY A LA OBRA HERRAMIENTAS MUSICALES', 1, NULL, '2026-11-17 12:35:44', 1),
(63, '00062A', 'LA VUELTA AL MUNDO', 1, NULL, '2026-11-17 12:35:44', 1),
(64, '00063A', 'MUNDO SUBMARINO', 1, NULL, '2026-11-17 12:35:44', 1),
(65, '00064A', 'LA HADA BAILARINA', 1, NULL, '2026-11-17 12:35:44', 1),
(66, '00065A', 'APRENDE CON TU AMIGO SIMBA EL TIGRE', 1, NULL, '2026-11-17 12:35:44', 1),
(67, '00066A', 'NEMO CANCIONES ACUATICAS', 1, NULL, '2026-11-17 12:35:44', 1),
(68, '00067A', 'APRENDE CON TU AMIGA PACA LA BACA', 1, NULL, '2026-11-17 12:35:44', 1),
(69, '00068A', 'ELMO VA AL BAÑO', 1, NULL, '2026-11-17 12:35:44', 1),
(70, '00069A', 'DORA CHUCU-CHUCU', 1, NULL, '2026-11-17 12:35:44', 1),
(71, '00070A', 'EL OSITO TED DEJA EL PAÑAL', 1, NULL, '2026-11-17 12:35:44', 1),
(72, '00071A', 'CHIQUISAURIOS POR INSISTIR EN NO DORMIR DINA Y SUS CONCHAS MARINAS', 1, NULL, '2026-11-17 12:35:44', 1),
(73, '00071B', 'CHIQUISAURIOS EL ESTROPICIO DE PATRICIO PATRICIO EL DESCUIDADO', 1, NULL, '2026-11-17 12:35:44', 1),
(74, '00072A', 'DISNEY - LA BELLA Y LA BESTIA', 1, NULL, '2026-11-17 12:35:44', 1),
(75, '00073A', 'HENRY MONSTRUITO DEPORTE EN FAMILIA UN JUEGO MUY HUGGLEMOSTER', 1, NULL, '2026-11-17 12:35:44', 1),
(76, '00074A', 'BEN 10 - EL INVENTOR LOCO', 1, NULL, '2026-11-17 12:35:44', 1),
(77, '00075A', 'TOÑO Y LA HORA DEL BAÑO', 1, NULL, '2026-11-17 12:35:44', 1),
(78, '00076A', 'BUSCA Y ESCUCHA', 1, NULL, '2026-11-17 12:35:44', 1),
(79, '00077A', 'HOLA CONEJITO', 1, NULL, '2026-11-17 12:35:44', 1),
(80, '00078A', 'HOLA PERRITO', 1, NULL, '2026-11-17 12:35:44', 1),
(81, '00079B', 'MUNDO SUBMARINO', 1, NULL, '2026-11-17 12:35:44', 1),
(82, '00080A', 'BUENOS DIAS, PAJARITO', 1, NULL, '2026-11-17 12:35:44', 1),
(83, '00081A', 'BUSCA Y SONRIE', 1, NULL, '2026-11-17 12:35:44', 1),
(84, '00082A', 'NUMEROS (CUENTA LOS NUMEROS DEL 1 AL 100)', 1, NULL, '2026-11-17 12:35:44', 1),
(85, '00083A', 'EL MUÑECO DE NIEVE', 1, NULL, '2026-11-17 12:35:44', 1),
(86, '00084A', 'EL HADA', 1, NULL, '2026-11-17 12:35:44', 1),
(87, '00085A', 'BUSCA Y APRENDE LAS PALABRAS DE LA ESCUELA', 1, NULL, '2026-11-17 12:35:44', 1),
(88, '00086A', 'YA SOY HERMANO MAYOR', 1, NULL, '2026-11-17 12:35:44', 1),
(89, '00087A', 'GOMBBY SEQUIA EN LA ISLA', 1, NULL, '2026-11-17 12:35:44', 1),
(90, '00088A', 'CANCIONES BAJO LAS ESTRELLAS', 1, NULL, '2026-11-17 12:35:44', 1),
(91, '00089A', 'EL REY MIDAS', 1, NULL, '2026-11-17 12:35:44', 1),
(92, '00090A', 'PEDRITO Y EL REY GLOTON', 1, NULL, '2026-11-17 12:35:44', 1),
(93, '00091A', 'CONOCIENDO LOS INSECTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(94, '00092A', 'CONOCIENDO LOS ANIMALES DE GRANJA', 1, NULL, '2026-11-17 12:35:44', 1),
(95, '00093A', 'CONOCIENDO LOS ANIMALES SALVAJES', 1, NULL, '2026-11-17 12:35:44', 1),
(96, '00094A', 'CONOCIENDO LAS AVES', 1, NULL, '2026-11-17 12:35:44', 1),
(97, '00095B', 'CONOCIENDO LOS INSECTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(98, '00096B', 'CONOCIENDO LOS ANIMALES DE GRANJA', 1, NULL, '2026-11-17 12:35:44', 1),
(99, '00097B', 'CONOCIENDO LOS ANIMALES SALVAJES', 1, NULL, '2026-11-17 12:35:44', 1),
(100, '00098B', 'CONOCIENDO LAS AVES', 1, NULL, '2026-11-17 12:35:44', 1),
(101, '00099A', 'APRENDIENDO LAS LETRAS', 1, NULL, '2026-11-17 12:35:44', 1),
(102, '00100A', 'APRENDIENDO LOS OPUESTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(103, '00101A', 'EL AMOR VERDADERO... ERES TU', 1, NULL, '2026-11-17 12:35:44', 1),
(104, '00102A', 'APRENDIENDO A CONTAR', 1, NULL, '2026-11-17 12:35:44', 1),
(105, '00103B', 'APRENDIENDO LAS LETRAS', 1, NULL, '2026-11-17 12:35:44', 1),
(106, '00104B', 'APRENDIENDO LOS OPUESTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(107, '00105A', 'APRENDIENDO LOS COLORES', 1, NULL, '2026-11-17 12:35:44', 1),
(108, '00106B', 'APRENDIENDO A CONTAR', 1, NULL, '2026-11-17 12:35:44', 1),
(109, '00107A', 'EL SUEÑO DE LA LOMBRIZ', 1, NULL, '2026-11-17 12:35:44', 1),
(110, '00108A', 'UN DIA ESPECIAL', 1, NULL, '2026-11-17 12:35:44', 1),
(111, '00109A', 'DINO PARADE', 1, NULL, '2026-11-17 12:35:44', 1),
(112, '00110A', 'BUSCA Y ENCUENTRA DISNEY TOY STORY 2', 1, NULL, '2026-11-17 12:35:44', 1),
(113, '00111A', 'EL GATO CON BOTAS PEGACUENTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(114, '00112A', 'ALI BABA Y LOS CUADRENTA LADRONES EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(115, '00113A', 'ALADINO EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(116, '00114A', 'PIEL DE ASNO EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(117, '00115A', 'EL RATON DE CAMPO Y RATON DE CIUDAD EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(118, '00116A', 'SIMBAD EL MARINO EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(119, '00117A', 'LA PRINCESA Y EL GUISANTE EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(120, '00118A', 'RUIPONCE EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(121, '00119A', 'EL LIBRO DE LA SELVA EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(122, '00120B', 'LA PRINCESA Y EL GUISANTE EDITORIAL EVEREST', 0, NULL, '2026-11-17 12:35:44', 1),
(123, '00121A', 'EL SASTRECILLO VALIENTE EDITORIAL EVEREST', 0, NULL, '2026-11-17 12:35:44', 1),
(124, '00122A', 'EL TRAJE NUEVO DEL EMPERADOR EDITORIAL EVEREST', 0, NULL, '2026-11-17 12:35:44', 1),
(125, '00123A', 'THE LITTLE MERMAID EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(126, '00124A', 'THE THREE LITTLE PIGS EVEREST', 0, NULL, '2026-11-17 12:35:44', 1),
(127, '00125A', 'CUENTOS CLASICOS LOS VIAJES DE GULLIVER', 1, NULL, '2026-11-17 12:35:44', 1),
(128, '00126A', 'AVENTURAS DE LA GRANJA - LA OVEJA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(129, '00127A', 'AVENTURAS DE LAS MASCOTAS - LA TORTUGA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(130, '00128A', 'AVENTURAS DE LA GRANJA - LA GALLINA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(131, '00129A', 'AVENTURAS DE LA ZOOLOGICO - EL LEON EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(132, '00130A', 'AVENTURAS DE LAS MASCOTAS - EL LORO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(133, '00131A', 'AVENTURAS DE LAS MASCOTAS - EL PEZ EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(134, '00132A', 'AVENTURAS DE LAS MASCOTAS - EL CANARIO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(135, '00133A', 'AVENTURAS DEL ZOOLOGICO - EL MONO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(136, '00134A', 'AVENTURAS DE LA GRANJA - LA ABEJA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(137, '00135A', 'AVENTURAS DE LAS MASCOTAS - EL PERRO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(138, '00136A', 'AVENTURAS DE LA GRANJA - EL CHANCHO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(139, '00137A', 'AVENTURAS DE LA GRANJA - LA VACA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(140, '00138A', 'AVENTURAS DE LA GRANJA - LA LLAMA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(141, '00139A', 'AVENTURAS DE LA GRANJA - EL CUY EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(142, '00140A', 'AVENTURAS DEL ZOOLOGICO - EL OSO PANDA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(143, '00141A', 'AVENTURAS DE LAS MASCOTAS - EL CONEJO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(144, '00142A', 'AVENTURAS DE LAS MASCOTAS - EL RATONCITO BLANCO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(145, '00143A', 'AVENTURAS DE LAS MASCOTAS - EL POLLITO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(146, '00144A', 'AVENTURAS DE LA GRANJA - EL PATO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(147, '00145A', 'AVENTURAS DE LAS MASCOTAS - EL GATO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(148, '00146A', 'AVENTURAS DEL ZOOLOGICO - LA CEBRA EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(149, '00147A', 'AVENTURAS DEL ZOOLOGICO - EL HIPOPOTAMO EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(150, '00148A', 'LA FAMILIA Y LOS VALORES DOY Y RECIBO AMOR COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(151, '00149A', 'LA FAMILIA Y LOS VALORES DEBO SER ORDENADO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(152, '00150A', 'LA FAMILIA Y LOS VALORES OBEDEZCO Y CUMPLO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(153, '00151A', 'LA FAMILIA Y LOS VALORES COMPARTIR ME HACE FELIZ COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(154, '00152A', 'LA FAMILIA Y LOS VALORES ME ESFUERZO Y LO LOGRO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(155, '00153A', 'LA FAMILIA Y LOS VALORES DIGO SIEMPRE LA VERDAD COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(156, '00154A', 'AUDIO LIBRO LOS 3 CERDITOS COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(157, '00155A', 'AUDIO LIBRO PINOCHO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(158, '00156A', 'AUDIO LIBRO EL PATITO FEO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(159, '00157A', 'AUDIO LIBRO ANITA Y LOS 3 OSITOS COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(160, '00158A', 'AUDIO LIBRO CAPERUCITA ROJA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(161, '00159A', 'AUDIO LIBRO LA CENICIENTA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(162, '00160A', 'EL PASTOR MENTIROSO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(163, '00161A', 'LA ZORRA Y LAS UVAS COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(164, '00162A', 'EL LEON ENAMORADO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(165, '00163A', 'LA ZORRA Y EL CUERVO COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(166, '00164A', 'LA LIEBRE Y LA TORTUGA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(167, '00165A', 'EL LEON Y EL RATON COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(168, '00166A', 'CELEBRANDO LA NAVIDAD COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(169, '00167A', 'UNA MAGICA NOCHE BUENA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(170, '00168A', 'MUNDO FANTASTICO A DIVERTIRNOS CON LAS BRUJITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(171, '00169A', 'PLAN LECTOR LA CENICIENTA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(172, '00170A', 'PLAN LECTOR BLANCA NIEVES COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(173, '00171A', 'PLAN LECTOR LA CASITA DE CHOCOLATE COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(174, '00172A', 'PLAN LECTOR ALICIA EN EL PAIS DE LAS MARAVILLAS COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(175, '00173A', 'MICHRA, EL OSITO', 1, NULL, '2026-11-17 12:35:44', 1),
(176, '00174A', 'EL ENANO SALTARIN EDICION COMBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(177, '00175A', 'EL PORQUERIZO', 1, NULL, '2026-11-17 12:35:44', 1),
(178, '00176A', 'PIEL DE ASNO', 1, NULL, '2026-11-17 12:35:44', 1),
(179, '00177A', 'EL ARBOL QUE HABLABA', 1, NULL, '2026-11-17 12:35:44', 1),
(180, '00178A', 'VAMOS A JUGAR CON LOS LOONEY TUNES', 1, NULL, '2026-11-17 12:35:44', 1),
(181, '00179A', 'PULGARCITO LIBRO ROMPECABEZAS', 1, NULL, '2026-11-17 12:35:44', 1),
(182, '00180A', 'MIS MEJORES FABULAS', 1, NULL, '2026-11-17 12:35:44', 1),
(183, '00181A', 'ESTRELLITA DONDE ESTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(184, '00182A', 'PEQUEÑA PRINCESA', 1, NULL, '2026-11-17 12:35:44', 1),
(185, '00183A', 'ADIVINANZAS ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(186, '00184A', 'ALADINO Y LA LAMPARA MARAVILLOSA', 1, NULL, '2026-11-17 12:35:44', 1),
(187, '00185A', 'ANGRY BIRDS STELLA Y LOS ROMPEPOMPAS', 1, NULL, '2026-11-17 12:35:44', 1),
(188, '00186A', 'LA CASA DE MICKEY MOUSE - UNAS DIVERTIDAS VACACIONES', 1, NULL, '2026-11-17 12:35:44', 1),
(189, '00187A', 'DOCTORA JUGUETES - UN ABRAZO DE AMISTAD', 1, NULL, '2026-11-17 12:35:44', 1),
(190, '00188A', 'SI TU FUERAS UN SIGNO MENOS', 1, NULL, '2026-11-17 12:35:44', 1),
(191, '00189A', 'SI TU FUERAS UN ADJETIVO', 1, NULL, '2026-11-17 12:35:44', 1),
(192, '00190A', 'SI TU FUERAS UNA PREPOSICION', 1, NULL, '2026-11-17 12:35:44', 1),
(193, '00191A', 'CUENTOS CLASICOS EL PATITO FEO', 1, NULL, '2026-11-17 12:35:44', 1),
(194, '00192B', 'CUENTOS CLASICOS EL PATITO FEO', 1, NULL, '2026-11-17 12:35:44', 1),
(195, '00193A', 'MI PRIMER GRAN LIBRO', 1, NULL, '2026-11-17 12:35:44', 1),
(196, '00194B', 'MI PRIMER GRAN LIBRO', 1, NULL, '2026-11-17 12:35:44', 1),
(197, '00195A', 'AVENTURAS DIVERTIDAS LA GRANJA', 1, NULL, '2026-11-17 12:35:44', 1),
(198, '00196A', 'AVENTURAS DIVERTIDAS DINOSAURIOS', 1, NULL, '2026-11-17 12:35:44', 1),
(199, '00197A', 'GRANJA FANTASTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(200, '00198A', 'SELVA MISTERIOSA', 1, NULL, '2026-11-17 12:35:44', 1),
(201, '00199A', 'LEE Y JUEGA - LA CREACION', 1, NULL, '2026-11-17 12:35:44', 1),
(202, '00200A', 'LEE Y JUEGA - EL NACIMIENTO DE JESUS', 1, NULL, '2026-11-17 12:35:44', 1),
(203, '00201A', 'LEE Y JUEGA - DAVID Y GOLIAT', 1, NULL, '2026-11-17 12:35:44', 1),
(204, '00202A', 'LEE Y JUEGA - EL ARCA DE NOE', 1, NULL, '2026-11-17 12:35:44', 1),
(205, '00203A', 'LOS EXORCISTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(206, '00204A', 'CARA CORTADA', 1, NULL, '2026-11-17 12:35:44', 1),
(207, '00205A', 'CIEN HISTORIAS BIBLICAS - LIBRO DE ACTIVIDADES', 1, NULL, '2026-11-17 12:35:44', 1),
(208, '00206A', 'LA OVEJA PERDIDA', 1, NULL, '2026-11-17 12:35:44', 1),
(209, '00207A', 'LOS OSOS BERENSTAIN Y LA REGLA DE ORO', 1, NULL, '2026-11-17 12:35:44', 1),
(210, '00208A', 'YO AMO LA BIBLIA', 1, NULL, '2026-11-17 12:35:44', 1),
(211, '00209A', 'LA HISTORIA DE JESUS', 1, NULL, '2026-11-17 12:35:44', 1),
(212, '00210A', 'EL NIÑO EN EL TEMPLO', 1, NULL, '2026-11-17 12:35:44', 1),
(213, '00211A', 'LA PEQUEÑA HIJA DE JAIRO', 1, NULL, '2026-11-17 12:35:44', 1),
(214, '00212A', 'EL BEBE ENTRE LOS JUNCOS', 1, NULL, '2026-11-17 12:35:44', 1),
(215, '00213A', 'EL NIÑITO JESUS', 1, NULL, '2026-11-17 12:35:44', 1),
(216, '00214A', 'UN HOMBRE LLAMADO JESUS', 1, NULL, '2026-11-17 12:35:44', 1),
(217, '00215A', 'LOS PEQUEÑINES LIBRO DE HISTORIAS BIBLICAS', 1, NULL, '2026-11-17 12:35:44', 1),
(218, '00216A', 'NOE Y EL ARCA', 1, NULL, '2026-11-17 12:35:44', 1),
(219, '00217A', 'LA BIBLIA PARA LOS BEBES MAS HISTORIAS', 1, NULL, '2026-11-17 12:35:44', 1),
(220, '00218A', 'UN BEBE ESPECIAL', 1, NULL, '2026-11-17 12:35:44', 1),
(221, '00219A', 'LOS SONIDOS DE EL ARCA DE NOE', 1, NULL, '2026-11-17 12:35:44', 1),
(222, '00220A', 'EL LOBO Y LOS SIETE CABRITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(223, '00221A', 'GUIA PARA EL CUIDADO DEL BEBE', 1, NULL, '2026-11-17 12:35:44', 1),
(224, '00222A', 'MIL PRIMERAS OBRAS LITERARIAS', 1, NULL, '2026-11-17 12:35:44', 1),
(225, '00223A', 'ADORNOS ORIGINALES - INGENIOSAS PROPUESTAS PARA ELABORAR ADORNOS NAVIDEÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(226, '00224A', 'DECORA LA CASA - TRANSFORME SU HOGAR EN NAVIDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(227, '00225A', 'REGALOS CREATIVOS - SORPRENDE CON LOS DETALLES MAS NOVEDOSOS', 1, NULL, '2026-11-17 12:35:44', 1),
(228, '00226A', 'NUESTRA IDENTIDAD - MITOS, HISTORIAS Y LEYENDAS', 1, NULL, '2026-11-17 12:35:44', 1),
(229, '00227A', 'PEQUEÑOS COCINEROS - SANDWICHES', 1, NULL, '2026-11-17 12:35:44', 1),
(230, '00228A', 'COMO DISCIPLINAR A TUS HIJOS', 1, NULL, '2026-11-17 12:35:44', 1),
(231, '00229A', 'DISNEY ARIEL - THE BIRTHDAY SURPRISE', 1, NULL, '2026-11-17 12:35:44', 1),
(232, '00230A', 'TRANSPORTE', 1, NULL, '2026-11-17 12:35:44', 1),
(233, '00231A', 'GRANDE Y PEQUEÑO', 1, NULL, '2026-11-17 12:35:44', 1),
(234, '00232A', '¿QUIEN ES?', 1, NULL, '2026-11-17 12:35:44', 1),
(235, '00233A', 'RIMAS PARA NIÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(236, '00234A', 'APRENDE A HABLAR', 1, NULL, '2026-11-17 12:35:44', 1),
(237, '00235A', 'STUCK ON STORIES - EQUIPO DE RESCATE', 1, NULL, '2026-11-17 12:35:44', 1),
(238, '00236A', 'MINNIE - DESFILE DE SOMBREROS', 1, NULL, '2026-11-17 12:35:44', 1),
(239, '00237A', 'DISNEY MICKEY`S CHRISTMAS CAROL', 1, NULL, '2026-11-17 12:35:44', 1),
(240, '00238A', 'HERMIE Y SUS AMIGOS DEL JARDIN', 1, NULL, '2026-11-17 12:35:44', 1),
(241, '00239A', 'PHINEAS AND FERB - AGENT P`S GUIDE TO FIGHTING EVIL', 1, NULL, '2026-11-17 12:35:44', 1),
(242, '00240A', 'LA CASA DE MICKEY MOUSE - LA GRAN CARRERA', 1, NULL, '2026-11-17 12:35:44', 1),
(243, '00241A', 'BARNEY - UN GRAN DIA CON BARNEY', 1, NULL, '2026-11-17 12:35:44', 1),
(244, '00242A', 'COLECCIÓN MINI - EL LOBO Y LOS SIETE CABRITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(245, '00243A', 'COLECCIÓN MINI - BLANCANIEVES Y LOS SIETE ENANOS', 1, NULL, '2026-11-17 12:35:44', 1),
(246, '00244A', 'COLECCIÓN MINI - EL LIBRO DE LA SELVA', 1, NULL, '2026-11-17 12:35:44', 1),
(247, '00245A', 'COLECCIÓN MINI - EL RUISEÑOR', 1, NULL, '2026-11-17 12:35:44', 1),
(248, '00246A', 'COLECCIÓN MINI - LOS VIAJES DE GULLIVER', 1, NULL, '2026-11-17 12:35:44', 1),
(249, '00247A', 'COLECCIÓN MINI - EL RATON DE CIUDAD Y EL RATON DE CAMPO', 1, NULL, '2026-11-17 12:35:44', 1),
(250, '00248A', 'COLECCIÓN MINI - JACK Y LOS FREJOLES MAGICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(251, '00249A', 'COLECCIÓN MINI -  LOS TRES CERDITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(252, '00250A', 'COLECCIÓN MINI - LA REINA DE LA NIEVE', 1, NULL, '2026-11-17 12:35:44', 1),
(253, '00251A', 'COLECCIÓN MINI - BAMBI', 1, NULL, '2026-11-17 12:35:44', 1),
(254, '00252A', 'COLECCIÓN MINI - LA SIRENITA', 1, NULL, '2026-11-17 12:35:44', 1),
(255, '00253B', 'COLECCIÓN MINI - LA REINA DE LA NIEVE', 1, NULL, '2026-11-17 12:35:44', 1),
(256, '00254A', 'COLECCIÓN MINI - EL MAGO DE OZ', 1, NULL, '2026-11-17 12:35:44', 1),
(257, '00255B', 'COLECCIÓN MINI - EL LOBO Y LOS SIETE CABRITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(258, '00256B', 'COLECCIÓN MINI - LOS VIAJES DE GULLIVER', 1, NULL, '2026-11-17 12:35:44', 1),
(259, '00257B', 'COLECCIÓN MINI - LA SIRENITA', 1, NULL, '2026-11-17 12:35:44', 1),
(260, '00258A', 'COLECCIÓN MINI - BELLA DURMIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(261, '00259A', 'COLECCIÓN MINI - PETER PAN', 1, NULL, '2026-11-17 12:35:44', 1),
(262, '00260A', 'COLECCIÓN MINI - LA PRINCESA Y EL SAPO', 1, NULL, '2026-11-17 12:35:44', 1),
(263, '00261A', 'COLECCIÓN MINI - CAPERUCITA ROJA', 1, NULL, '2026-11-17 12:35:44', 1),
(264, '00262B', 'COLECCIÓN MINI - LA PRINCESA Y EL SAPO', 1, NULL, '2026-11-17 12:35:44', 1),
(265, '00263A', 'COLECCIÓN MINI - EL GIGANTE EGOISTA', 1, NULL, '2026-11-17 12:35:44', 1),
(266, '00264C', 'COLECCIÓN MINI - LA PRINCESA Y EL SAPO', 1, NULL, '2026-11-17 12:35:44', 1),
(267, '00265D', 'COLECCIÓN MINI - LA PRINCESA Y EL SAPO', 1, NULL, '2026-11-17 12:35:44', 1),
(268, '00266A', 'COLECCIÓN MINI - EL PRINCIPE FELIZ', 1, NULL, '2026-11-17 12:35:44', 1),
(269, '00267B', 'COLECCIÓN MINI - EL GIGANTE EGOISTA', 1, NULL, '2026-11-17 12:35:44', 1),
(270, '00268A', 'COLECCIÓN MINI - PINOCHO', 1, NULL, '2026-11-17 12:35:44', 1),
(271, '00269B', 'COLECCIÓN MINI - EL PRINCIPE FELIZ', 1, NULL, '2026-11-17 12:35:44', 1),
(272, '00270A', 'COLECCIÓN MINI - CENICIENTA', 1, NULL, '2026-11-17 12:35:44', 1),
(273, '00271A', 'COLECCIÓN MINI - LA BELLA Y LA BESTIA', 1, NULL, '2026-11-17 12:35:44', 1),
(274, '00272B', 'COLECCIÓN MINI - CENICIENTA', 1, NULL, '2026-11-17 12:35:44', 1),
(275, '00273B', 'COLECCIÓN MINI - JACK Y LOS FREJOLES MAGICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(276, '00274A', 'COLECCIÓN MINI - LA PRINCESA Y LA ALVERJA', 1, NULL, '2026-11-17 12:35:44', 1),
(277, '00275B', 'COLECCIÓN MINI - LA BELLA Y LA BESTIA', 1, NULL, '2026-11-17 12:35:44', 1),
(278, '00276B', 'COLECCIÓN MINI - EL RUISEÑOR', 1, NULL, '2026-11-17 12:35:44', 1),
(279, '00277B', 'COLECCIÓN MINI - EL RATON DE CIUDAD Y EL RATON DE CAMPO', 1, NULL, '2026-11-17 12:35:44', 1),
(280, '00278B', 'COLECCIÓN MINI - PETER PAN', 1, NULL, '2026-11-17 12:35:44', 1),
(281, '00279A', 'COLECCIÓN MINI - RAPUNZEL', 1, NULL, '2026-11-17 12:35:44', 1),
(282, '00280B', 'COLECCIÓN MINI - BELLA DURMIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(283, '00281B', 'COLECCIÓN MINI - RAPUNZEL', 1, NULL, '2026-11-17 12:35:44', 1),
(284, '00282B', 'COLECCIÓN MINI - EL MAGO DE OZ', 1, NULL, '2026-11-17 12:35:44', 1),
(285, '00283B', 'COLECCIÓN MINI - CAPERUCITA ROJA', 1, NULL, '2026-11-17 12:35:44', 1),
(286, '00284B', 'COLECCIÓN MINI - LA PRINCESA Y LA ALVERJA', 1, NULL, '2026-11-17 12:35:44', 1),
(287, '00285B', 'COLECCIÓN MINI - BAMBI', 1, NULL, '2026-11-17 12:35:44', 1),
(288, '00286B', 'COLECCIÓN MINI - BLANCANIEVES Y LOS SIETE ENANOS', 1, NULL, '2026-11-17 12:35:44', 1),
(289, '00287A', 'JUANITO Y LOS FREJOLITOS MAGICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(290, '00288A', 'COLECCIÓN MINI EDINA - RICITOS DE ORO', 1, NULL, '2026-11-17 12:35:44', 1),
(291, '00289A', 'COLECCIÓN MINI EDINA - LA BELLA DURMIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(292, '00290A', 'COLECCIÓN MINI EDINA - LA SIRENITA', 1, NULL, '2026-11-17 12:35:44', 1),
(293, '00291A', 'COLECCIÓN MINI EDINA - LA CENICIENTA', 1, NULL, '2026-11-17 12:35:44', 1),
(294, '00292A', 'COLECCIÓN MINI EDINA - LA ASTUCIA DE LA GALLINA', 1, NULL, '2026-11-17 12:35:44', 1),
(295, '00293A', 'COLECCIÓN MINI EDINA - EL SASTRECILLO VALIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(296, '00294B', 'COLECCIÓN MINI EDINA - RICITOS DE ORO', 1, NULL, '2026-11-17 12:35:44', 1),
(297, '00295A', 'COLECCIÓN MINI EDINA - EL CUENTO DE LA VACA', 1, NULL, '2026-11-17 12:35:44', 1),
(298, '00296A', 'COLECCIÓN MINI EDINA - BLANCANIEVES Y LOS 7 ENANITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(299, '00297A', 'MI PRIMERA CARTILLA DE LECTURA', 1, NULL, '2026-11-17 12:35:44', 1),
(300, '00298A', 'HEROES DE LA BIBLIA - NOE', 1, NULL, '2026-11-17 12:35:44', 1),
(301, '00299A', 'FIGURAS GEOMETRICAS', 1, NULL, '2026-11-17 12:35:44', 1),
(302, '00300A', 'ABC DE LOS ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(303, '00301A', 'EL ANGEL DE LA GUARDA', 1, NULL, '2026-11-17 12:35:44', 1),
(304, '00302A', 'PAW PATROL', 1, NULL, '2026-11-17 12:35:44', 1),
(305, '00303A', 'APRENDIENDO A CONTAR NUMEROS 1 AL 20', 1, NULL, '2026-11-17 12:35:44', 1),
(306, '00304A', 'ANTIGUO TESTAMENTO LA BIBLIA INFANTIL', 1, NULL, '2026-11-17 12:35:44', 1),
(307, '00305A', 'EL BURRITO DEL REY', 1, NULL, '2026-11-17 12:35:44', 1),
(308, '00306A', 'MANUAL PARA VENCER GIGANTES', 1, NULL, '2026-11-17 12:35:44', 1),
(309, '00307A', 'EL NIÑO QUE CREIA EN SUS SUEÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(310, '00308A', 'LA REUNION DE LOS PECES', 1, NULL, '2026-11-17 12:35:44', 1),
(311, '00309A', 'LOS 3 CHANCHITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(312, '00310A', 'CENICIENTA', 1, NULL, '2026-11-17 12:35:44', 1),
(313, '00311A', 'EL ZORRO DE LAS 9 COLAS', 1, NULL, '2026-11-17 12:35:44', 1),
(314, '00311A', 'MIS PRIMERAS FABULAS 3', 1, NULL, '2026-11-17 12:35:44', 1),
(315, '00312A', 'LOS MILAGROS DE JESUS', 1, NULL, '2026-11-17 12:35:44', 1),
(316, '00313B', 'JUANITO Y LOS FREJOLITOS MAGICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(317, '00314A', 'ANIMALITOS SIMPATICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(318, '00314A', 'MIS PRIMERAS FABULAS 2', 1, NULL, '2026-11-17 12:35:44', 1),
(319, '00315A', 'MI PRIMERA CARTILLA DE LECTURA 5', 1, NULL, '2026-11-17 12:35:44', 1),
(320, '00316A', 'VIVIENDO A LO GRANDE', 1, NULL, '2026-11-17 12:35:44', 1),
(321, '00317A', 'HEROES DE LA BIBLIA - DAVID', 1, NULL, '2026-11-17 12:35:44', 1),
(322, '00318A', 'ANIMALES DOMESTICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(323, '00319A', 'ANIMALITOS FEROCES', 1, NULL, '2026-11-17 12:35:44', 1),
(324, '00320A', 'MI PRIMERA BIBLIA NUEVO TESTAMENTO', 1, NULL, '2026-11-17 12:35:44', 1),
(325, '00321A', 'TARZAN', 1, NULL, '2026-11-17 12:35:44', 1),
(326, '00322A', 'MANUAL PARA CONSTRUIR UNA CASA', 1, NULL, '2026-11-17 12:35:44', 1),
(327, '00323A', 'MI PRIMERA CARTILLA DE LECTURA 2', 1, NULL, '2026-11-17 12:35:44', 1),
(328, '00324A', 'MI PRIMERA CARTILLA DE LECTURA 1', 1, NULL, '2026-11-17 12:35:44', 1),
(329, '00325A', 'EL SUEÑO DE LA SEMILLA', 1, NULL, '2026-11-17 12:35:44', 1),
(330, '00326A', 'EL PEQUEÑO GRAN VENDEDOR', 1, NULL, '2026-11-17 12:35:44', 1),
(331, '00327A', 'ANIMALITOS GIGANTES', 1, NULL, '2026-11-17 12:35:44', 1),
(332, '00328A', 'MANUAL PARA APRENDER VUELO', 1, NULL, '2026-11-17 12:35:44', 1),
(333, '00329A', 'EL HEROE QUE SALVO EL MUNDO', 1, NULL, '2026-11-17 12:35:44', 1),
(334, '00330A', 'ANIMALES SALVAJES', 1, NULL, '2026-11-17 12:35:44', 1),
(335, '00331A', 'ANIMALITOS DE CASA', 1, NULL, '2026-11-17 12:35:44', 1),
(336, '00332B', 'EL GATO CON BOTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(337, '00333A', 'ADAN EN: LOS NOMBRES DE LOS ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(338, '00334A', 'ANIMALITOS ASOMBROSOS', 1, NULL, '2026-11-17 12:35:44', 1),
(339, '00335A', 'ANIMALITOS DE LA GRANJA', 1, NULL, '2026-11-17 12:35:44', 1),
(340, '00336A', 'MI PRIMERA CARTILLA DE LECTURA 3', 1, NULL, '2026-11-17 12:35:44', 1),
(341, '00337A', 'DISNEY - BUSCANDO A NEMO', 1, NULL, '2026-11-17 12:35:44', 1),
(342, '00338A', 'DISNEY - MONSTERS, INC', 1, NULL, '2026-11-17 12:35:44', 1),
(343, '00339A', 'DISNEY - BAMBI', 1, NULL, '2026-11-17 12:35:44', 1),
(344, '00340A', 'DISNEY - RATATOUILLE', 1, NULL, '2026-11-17 12:35:44', 1),
(345, '00341A', 'DISNEY - EL LIBRO DE LA SELVA', 1, NULL, '2026-11-17 12:35:44', 1),
(346, '00342A', 'DESCUBRIENDO MIS EMOCIONES - EL MIEDO', 1, NULL, '2026-11-17 12:35:44', 1),
(347, '00343A', 'DESCUBRIENDO MIS EMOCIONES - LA AMISTAD', 1, NULL, '2026-11-17 12:35:44', 1),
(348, '00344A', 'DESCUBRIENDO MIS EMOCIONES - LA SOLEDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(349, '00345A', 'DESCUBRIENDO MIS EMOCIONES - LA ENVIDIA', 1, NULL, '2026-11-17 12:35:44', 1),
(350, '00346A', 'DESCUBRIENDO MIS EMOCIONES - LA IRA', 1, NULL, '2026-11-17 12:35:44', 1),
(351, '00347A', 'DESCUBRIENDO MIS EMOCIONES - EL BULLYING', 1, NULL, '2026-11-17 12:35:44', 1),
(352, '00348A', 'CRECIENDO CON VALORES - GRACIAS', 1, NULL, '2026-11-17 12:35:44', 1),
(353, '00349A', 'CRECIENDO CON VALORES - PRESTA ATENCION', 1, NULL, '2026-11-17 12:35:44', 1),
(354, '00350A', 'CRECIENDO CON VALORES - SIGUE LAS REGLAS', 1, NULL, '2026-11-17 12:35:44', 1),
(355, '00351A', 'CRECIENDO CON VALORES - NO PELEES Y HAS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(356, '00352A', 'CRECIENDO CON VALORES - LO SIENTO', 1, NULL, '2026-11-17 12:35:44', 1),
(357, '00353A', 'MIS PRIMERAS FABULAS 1', 1, NULL, '2026-11-17 12:35:44', 1),
(358, '00354B', 'MIS PRIMERAS FABULAS 2', 1, NULL, '2026-11-17 12:35:44', 1),
(359, '00355B', 'MIS PRIMERAS FABULAS 3', 1, NULL, '2026-11-17 12:35:44', 1),
(360, '00356A', 'MIS PRIMERAS FABULAS 4', 1, NULL, '2026-11-17 12:35:44', 1),
(361, '00357A', 'MIS PRIMERAS FABULAS 5', 1, NULL, '2026-11-17 12:35:44', 1),
(362, '00358A', 'MIS PRIMERAS FABULAS 6', 1, NULL, '2026-11-17 12:35:44', 1),
(363, '00359A', 'MIS PRIMERAS FABULAS 7', 1, NULL, '2026-11-17 12:35:44', 1),
(364, '00360A', 'MIS PRIMERAS FABULAS 8', 1, NULL, '2026-11-17 12:35:44', 1),
(365, '00361A', 'MIS PRIMERAS FABULAS 9', 1, NULL, '2026-11-17 12:35:44', 1),
(366, '00362A', 'MIS PRIMERAS FABULAS 10', 1, NULL, '2026-11-17 12:35:44', 1),
(367, '00363A', 'MIS PRIMERAS FABULAS 12', 1, NULL, '2026-11-17 12:35:44', 1),
(368, '00364A', 'ADIVINA ADIVINADOR', 1, NULL, '2026-11-17 12:35:44', 1),
(369, '00365A', 'ADIVINA ADIVINADOR 2', 1, NULL, '2026-11-17 12:35:44', 1),
(370, '00366A', 'ADIVINA ADIVINADOR 3', 1, NULL, '2026-11-17 12:35:44', 1),
(371, '00367A', 'ADIVINA ADIVINADOR 4', 1, NULL, '2026-11-17 12:35:44', 1),
(372, '00368A', 'ADIVINA ADIVINADOR 5', 1, NULL, '2026-11-17 12:35:44', 1),
(373, '00369A', 'ADIVINA ADIVINADOR 6', 1, NULL, '2026-11-17 12:35:44', 1),
(374, '00370A', 'EL PRINCIPITO 1', 1, NULL, '2026-11-17 12:35:44', 1),
(375, '00371A', 'EL PRINCIPITO 2', 1, NULL, '2026-11-17 12:35:44', 1),
(376, '00372A', 'HEROES DE LA BIBLIA - JOSE', 1, NULL, '2026-11-17 12:35:44', 1),
(377, '00373B', 'ANTIGUO TESTAMENTO LA BIBLIA INFANTIL', 1, NULL, '2026-11-17 12:35:44', 1),
(378, '00374A', 'PARABOLAS DE JESUS PARA NIÑOS 2', 1, NULL, '2026-11-17 12:35:44', 1),
(379, '00375B', 'EL ANGEL DE LA GUARDA', 1, NULL, '2026-11-17 12:35:44', 1),
(380, '00376A', 'LOS SIETE CHIVITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(381, '00377A', 'LA VUELTA AL MUNDO EN 80 DIAS', 1, NULL, '2026-11-17 12:35:44', 1),
(382, '00378A', 'LA BRUJA DEL BOSQUE', 1, NULL, '2026-11-17 12:35:44', 1),
(383, '00379A', 'NIEVE BLANCA Y ROSA ROJA', 1, NULL, '2026-11-17 12:35:44', 1),
(384, '00380A', 'LA BELLA Y LA BESTIA', 1, NULL, '2026-11-17 12:35:44', 1),
(385, '00381A', 'POCAHONTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(386, '00382A', 'HANSEL Y GRETEL', 1, NULL, '2026-11-17 12:35:44', 1),
(387, '00383A', 'EL REY ARTURO', 1, NULL, '2026-11-17 12:35:44', 1),
(388, '00384A', 'LA PRINCESA DE LOS ZAPATOS ROJOS', 1, NULL, '2026-11-17 12:35:44', 1),
(389, '00385A', 'MUJERCITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(390, '00386A', 'EL MUNDO PERDIDO DE LOS DINOSAURIOS', 1, NULL, '2026-11-17 12:35:44', 1),
(391, '00387A', 'ASOMBROSOS DINOSAURIOS - PARASAUROLOPHUS', 1, NULL, '2026-11-17 12:35:44', 1),
(392, '00388A', 'ASOMBROSOS DINOSAURIOS - DILOPHOSAURUS', 1, NULL, '2026-11-17 12:35:44', 1),
(393, '00389A', 'LOS MUSICOS DE BREMEN', 1, NULL, '2026-11-17 12:35:44', 1),
(394, '00390A', 'EL GIGANTE EGOISTA', 1, NULL, '2026-11-17 12:35:44', 1),
(395, '00391A', 'GUILLERMO TELL', 1, NULL, '2026-11-17 12:35:44', 1),
(396, '00392A', 'UBAZAKURA, EL CEREZO DE LA NODRIZA', 1, NULL, '2026-11-17 12:35:44', 1),
(397, '00393A', 'AVENTURAS DE LA GRANJA - LA ABEJA', 1, NULL, '2026-11-17 12:35:44', 1),
(398, '00394A', 'EL PRINCIPE FELIZ', 1, NULL, '2026-11-17 12:35:44', 1),
(399, '00395A', 'EL PRINCIPE RANA', 1, NULL, '2026-11-17 12:35:44', 1),
(400, '00396A', 'LA REINA DE LAS NIEVES', 1, NULL, '2026-11-17 12:35:44', 1),
(401, '00397A', 'EL LIBRO DE LA SELVA', 1, NULL, '2026-11-17 12:35:44', 1),
(402, '00398A', 'PLAZA SESAMO - 8 LIBROS DE CARTON', 1, NULL, '2026-11-17 12:35:44', 1),
(403, '00399A', 'ANIMALES DIVERTIDOS - 4 LIBROS', 1, NULL, '2026-11-17 12:35:44', 1),
(404, '00400A', 'HISTORIAS BIBLICAS', 1, NULL, '2026-11-17 12:35:44', 1),
(405, '00401A', 'PEPPA - VACACIONES EN LA PLAYA', 1, NULL, '2026-11-17 12:35:44', 1),
(406, '00402A', 'MASHA Y EL OSO', 1, NULL, '2026-11-17 12:35:44', 1),
(407, '00403A', 'CONOCIENDO LOS ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(408, '00404A', 'LA GRANJA DE MICKEY MOUSE CLUB HOUSE', 1, NULL, '2026-11-17 12:35:44', 1),
(409, '00405A', 'EL ENANO SALTARIN EDICION EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(410, '00406A', 'ALICIA EN EL PAIS DE LAS MARAVILLAS EDITORIAL EVEREST', 1, NULL, '2026-11-17 12:35:44', 1),
(411, '00407A', 'EL ELEFANTE EDICION NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(412, '00408A', 'ABC ANIMALES DE LA BIBLIA', 1, NULL, '2026-11-17 12:35:44', 1),
(413, '00409A', 'LA LIEBRE Y LA TORTUGA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(414, '00410A', 'A BARRER LA LUNA LA', 1, NULL, '2026-11-17 12:35:44', 1),
(415, '00411A', 'MIS PRIMERAS FORMAS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(416, '00412A', 'MIS PRIMEROS NUMEROS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(417, '00413A', 'MIS PRIMERAS PALABRAS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(418, '00414A', 'MIS PRIMERAS COLORES LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(419, '00415A', 'NONO, NO TE ENFADES LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(420, '00416A', 'TEDDY TE QUIERO LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(421, '00417A', 'GIGI YA NO TIENE MIEDO LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(422, '00418A', 'COCO ESTÀ FELIZ LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(423, '00419A', 'MIS 100 PRIMERAS PALABRAS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(424, '00420A', 'BUENOS MODALES GRACIAS  LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(425, '00421A', 'BUENOS MODALES BUEN DIA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(426, '00422A', 'BUENOS MODALES TE AMO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(427, '00423B', 'GIGI YA NO TIENE MIEDO LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(428, '00424A', 'COLORES CHIQUITINES LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(429, '00425A', 'SALVANDO EL CUMPLEAÑOS DE CHASE', 1, NULL, '2026-11-17 12:35:44', 1),
(430, '00426A', 'ANIMALES Y COLORES', 1, NULL, '2026-11-17 12:35:44', 1),
(431, '00427A', 'ANIMALES Y NUMEROS', 1, NULL, '2026-11-17 12:35:44', 1),
(432, '00428A', 'COLORES Y FORMAS RIMAS QUE RIMA', 1, NULL, '2026-11-17 12:35:44', 1),
(433, '00429A', 'DINOSAURIO TIRANOSAURIO REX ROMPECABEZAS', 1, NULL, '2026-11-17 12:35:44', 1),
(434, '00430A', 'VEO VEO EN LA GRANJA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(435, '00431A', 'VEO VEO EN EL JARDIN LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(436, '00432A', 'VEO VEO BAJO EL MAR LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(437, '00433A', 'VEO VEO EN LA JUNGLA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(438, '00434A', 'EL PALACIO FLOTANTE - PRINCESITA SOFIA', 1, NULL, '2026-11-17 12:35:44', 1),
(439, '00435A', 'CARRERAS DE RIVALES - CARS', 1, NULL, '2026-11-17 12:35:44', 1),
(440, '00436A', 'ASOMBROSOS DINOSAURIOS - ESTEGOSAURIO', 1, NULL, '2026-11-17 12:35:44', 1),
(441, '00437A', 'OJUVA EL MURCIELAGO BLANCO', 1, NULL, '2026-11-17 12:35:44', 1),
(442, '00438A', 'PATITIESO Y LA LEGUMBRE SIN NOMBRE', 1, NULL, '2026-11-17 12:35:44', 1),
(443, '00439A', 'EL SUPERHEROE DE BLANCO', 1, NULL, '2026-11-17 12:35:44', 1),
(444, '00440A', 'BETO EL BARQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(445, '00441A', 'CIRCO EL CAMIONCITO', 1, NULL, '2026-11-17 12:35:44', 1),
(446, '00442B', 'TOBY EL TRENCITO', 1, NULL, '2026-11-17 12:35:44', 1),
(447, '00443A', 'HENRI EL HELICOPTERO', 1, NULL, '2026-11-17 12:35:44', 1),
(448, '00444A', 'ADIVINA QUIEN ESTÀ EN EL ZOO', 1, NULL, '2026-11-17 12:35:44', 1),
(449, '00445A', 'DORA LA EXPLORADORA EN CASA', 1, NULL, '2026-11-17 12:35:44', 1),
(450, '00446A', 'DE EXCURSION CON HELLO KITTY', 1, NULL, '2026-11-17 12:35:44', 1),
(451, '00447A', 'AUTO DE POLICIA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(452, '00448A', 'PEQUEÑO MONO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(453, '00449A', 'LINDO POLLITO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(454, '00450A', 'PEQUEÑA OVEJA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(455, '00451A', 'CONEJITO SALTARIN LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(456, '00452A', 'MAMI Y YO CACHORRO JUGUETON', 1, NULL, '2026-11-17 12:35:44', 1),
(457, '00453A', 'DOBLA Y DESDOBLA COLORES', 1, NULL, '2026-11-17 12:35:44', 1),
(458, '00454A', 'DOBLA Y DESDOBLA OPUESTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(459, '00455A', 'DOBLA Y DESDOBLA MASCOTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(460, '00456A', 'BLANCANIEVES LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(461, '00457A', 'CHIMOC VA AL MUNDIAL', 1, NULL, '2026-11-17 12:35:44', 1),
(462, '00458A', 'ERASE UNA VEZ…. LA SIRENITA, EL GATO CON BOTAS, LOS MUSICOS DE BREMEN Y PULGARCITA', 1, NULL, '2026-11-17 12:35:44', 1),
(463, '00459A', 'ME CONTARON UNA VEZ…. EL LIBRO D ELA SELVA, EL PATITO FEO, HANZEL Y GRETEL, LA PINCESA CISNE', 1, NULL, '2026-11-17 12:35:44', 1),
(464, '00460A', 'EN UN REINO MUY LEJANO… BLANCANIEVES, EL FLAUTISTA DE HAMELIN, ALI BABA Y LOS CUARENTA LADRONES, LA PRINCESA Y EL GUISANTE', 1, NULL, '2026-11-17 12:35:44', 1),
(465, '00461A', 'ESTA ES LA HISTORIA DE…. PETER PAN, RICITOS DE ORO, CENICIENTA, LA GALLINA DE LOS HUEVOS DE ORO', 1, NULL, '2026-11-17 12:35:44', 1),
(466, '00462A', 'HABIA UNA VEZ…. CAPERUCITA ROJA, LOS TRES CERDITOS, ALADINO Y LA LAMPARA MARAVILLOSA, RAPUNZEL', 1, NULL, '2026-11-17 12:35:44', 1),
(467, '00463A', 'HACE MUCHO, MUCHO TIEMPO… LA BELLA DURMIENTE, EL SOLDADITO DE PLOMO, PULGARCITO, MERLIN EL MAGO', 1, NULL, '2026-11-17 12:35:44', 1),
(468, '00464B', 'EN UN REINO MUY LEJANO… BLANCANIEVES, EL FLAUTISTA DE HAMELIN, ALI BABA Y LOS CUARENTA LADRONES, LA PRINCESA Y EL GUISANTE', 1, NULL, '2026-11-17 12:35:44', 1),
(469, '00465A', 'ESTEGOSAURIO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(470, '00466A', 'TIRANOSAURIO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(471, '00467A', 'TRICERATOPO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(472, '00468A', 'DIPLODOGO LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(473, '00469A', 'KALU EL ELEFANTE - HISTORIAS DE ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(474, '00470A', 'KUBU EL HIPOPOTAMO - HISTORIAS DE ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(475, '00471A', 'UMI EL CIERVO - HISTORIAS DE ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(476, '00472A', 'FABULAS TRADICIONALES LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(477, '00473A', 'FABULAS DIVERTIDAS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(478, '00474A', 'FABULAS CLASICAS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(479, '00475A', 'CUENTOS PARA SIEMPRE - LOS MUSICOS DE BREMEN', 1, NULL, '2026-11-17 12:35:44', 1),
(480, '00476A', 'MI VILLANO FAVORITO 3', 1, NULL, '2026-11-17 12:35:44', 1),
(481, '00477A', 'EL GRAN CUEVITA UNA HISTORIA SOBRE LA CONFIANZA', 1, NULL, '2026-11-17 12:35:44', 1),
(482, '00478A', 'LA ESTRELLA TAPIA UNA HISTORIA SOBRE LA RESPONSABILIDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(483, '00479A', 'LA MURALLA GALLESE SOBRE LA HUMILDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(484, '00480A', 'EL OREJAS FLORES UNA HISTORIA SOBRE LA VALENTIA', 1, NULL, '2026-11-17 12:35:44', 1),
(485, '00481A', 'LA FOQUITA FARFAN UN HISTORIA SOBRE EL ESFUERZO', 1, NULL, '2026-11-17 12:35:44', 1),
(486, '00482A', 'EL INVENCIBE GUERRERO UN HISTORIA SOBRE LA PERSEVERANCIA', 1, NULL, '2026-11-17 12:35:44', 1),
(487, '00483A', 'BEBES DE LA SELVA ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(488, '00484A', 'DINOSAURIOS BEBES ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(489, '00485A', 'INSECTOS BEBES ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(490, '00486A', 'BEBES PREHISTORICOS ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(491, '00487A', 'BEBES NOCTURNOS ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(492, '00488A', 'BEBES MAGICOS ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(493, '00489A', 'PINOCHO NUBECITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(494, '00490A', 'LA SIRENITA NUBECITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(495, '00491A', 'BAMBI NUBECITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(496, '00492A', 'LOS 3 CERDITOS NUBECITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(497, '00493A', 'ROLLO EL OSO', 1, NULL, '2026-11-17 12:35:44', 1),
(498, '00494A', 'DAVID Y GOLIAT', 1, NULL, '2026-11-17 12:35:44', 1),
(499, '00495A', 'EL ARCA DE NOE', 1, NULL, '2026-11-17 12:35:44', 1),
(500, '00496A', 'JONAS', 1, NULL, '2026-11-17 12:35:44', 1),
(501, '00497A', 'EL NACIMIENTO DE JESUS', 1, NULL, '2026-11-17 12:35:44', 1),
(502, '00498A', 'UN DIA EN EL ZOOLOGICO', 1, NULL, '2026-11-17 12:35:44', 1),
(503, '00499B', 'DINOSAURIOS BEBES ANIMALITOS BEBES', 1, NULL, '2026-11-17 12:35:44', 1),
(504, '00500A', 'SALVEMOS AL BEBE ANIMALITOS BEBES II', 1, NULL, '2026-11-17 12:35:44', 1),
(505, '00501A', 'BEBES DE LA GRANJA ANIMALITOS BEBES I', 1, NULL, '2026-11-17 12:35:44', 1),
(506, '00502A', 'LA NUBECILLA INOCENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(507, '00503B', 'VIVIENDO A LO GRANDE', 1, NULL, '2026-11-17 12:35:44', 1),
(508, '00504B', 'LA REUNION DE LOS PECES', 1, NULL, '2026-11-17 12:35:44', 1),
(509, '00505A', 'LOS BOMBEROS Y SUS HERRAMIENTAS NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(510, '00506A', 'PROFESIONES NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(511, '00507A', 'AUTOS Y AVIONES - LOS COLORES NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(512, '00508A', 'FREDY CONSTRUYE ALGO SORPRENDENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(513, '00509B', 'FREDY CONSTRUYE ALGO SORPRENDENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(514, '00510A', 'MAX Y LA MONTAÑA DE CARAMELO', 1, NULL, '2026-11-17 12:35:44', 1),
(515, '00511A', 'DAVID BUSCA BAJO EL MAR', 1, NULL, '2026-11-17 12:35:44', 1),
(516, '00512A', 'ALEX SE VA A LA LUNA', 1, NULL, '2026-11-17 12:35:44', 1),
(517, '00513A', 'FORMAS MICKEY Y SUS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(518, '00514A', 'COLORES MICKEY Y SUS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(519, '00515A', 'LETRAS MICKEY Y SUS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(520, '00516A', 'NUMEROS MICKEY Y SUS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(521, '00517A', 'DINUS…. APRENDE A COMER SOLO', 1, NULL, '2026-11-17 12:35:44', 1),
(522, '00518A', 'DINUS…. VA A LA ESCUELA SOLO', 1, NULL, '2026-11-17 12:35:44', 1),
(523, '00519A', 'DINUS… APRENDE A NADAR', 1, NULL, '2026-11-17 12:35:44', 1),
(524, '00520A', 'MI PRIMER DIA DE ESCUELA', 1, NULL, '2026-11-17 12:35:44', 1),
(525, '00521A', 'EL MONITO TRAVIESO', 1, NULL, '2026-11-17 12:35:44', 1),
(526, '00522A', 'LAS RUEDAS DEL AUTOBUS', 1, NULL, '2026-11-17 12:35:44', 1),
(527, '00523A', 'KINDER ZOO JUNGLA', 1, NULL, '2026-11-17 12:35:44', 1),
(528, '00524A', 'PINTA FACIL', 1, NULL, '2026-11-17 12:35:44', 1),
(529, '00525A', 'MI QUERIDO LIBRO ROMPECABEZAS - DOCTORA JUGUETES', 1, NULL, '2026-11-17 12:35:44', 1),
(530, '00526A', 'MI QUERIDO LIBRO ROMPECABEZAS - AURORA', 1, NULL, '2026-11-17 12:35:44', 1),
(531, '00527A', 'EL GIGANTE TITANOSAURIO', 1, NULL, '2026-11-17 12:35:44', 1),
(532, '00528A', 'EL IMPONENTE SPINOSAURIO', 1, NULL, '2026-11-17 12:35:44', 1),
(533, '00529A', 'EL DURO PAQUICEFALOSAURIO', 1, NULL, '2026-11-17 12:35:44', 1),
(534, '00530A', 'EL OSADO OVIRAPTOR', 1, NULL, '2026-11-17 12:35:44', 1),
(535, '00531A', 'HOGAR, DULCE HOGAR', 1, NULL, '2026-11-17 12:35:44', 1),
(536, '00532A', 'EL REY LEON DISNEY', 1, NULL, '2026-11-17 12:35:44', 1),
(537, '00533A', 'MINNIE Y DAISY EN MUJERCITAS', 1, NULL, '2026-11-17 12:35:44', 1),
(538, '00534A', 'MICKEY Y DONALD EN ORGULLO Y PREJUICIO', 1, NULL, '2026-11-17 12:35:44', 1),
(539, '00535A', 'MICKEY Y DONALD EN DRACULA', 1, NULL, '2026-11-17 12:35:44', 1),
(540, '00536A', 'MICKEY Y DONALD EN LA ISLA DEL TESORO', 1, NULL, '2026-11-17 12:35:44', 1),
(541, '00537A', 'CARRUSEL DE CUENTOS UNA VUELTA ATRÁS', 1, NULL, '2026-11-17 12:35:44', 1),
(542, '00538A', 'MICKEY Y DONALD EN FRANKENSTEIN', 1, NULL, '2026-11-17 12:35:44', 1),
(543, '00539A', 'MICKEY Y DONALD EN HAMLET', 1, NULL, '2026-11-17 12:35:44', 1),
(544, '00540A', 'MICKEY Y DONALD EN 2,000 LEGUAS DE VIAJE SUBMARINO', 1, NULL, '2026-11-17 12:35:44', 1),
(545, '00541A', 'MICKEY Y DONALD EN MOBY DICK', 1, NULL, '2026-11-17 12:35:44', 1),
(546, '00542A', 'MIS CUENTOS CLASICOS 3D CENICIENTA', 1, NULL, '2026-11-17 12:35:44', 1),
(547, '00543A', 'MIS CUENTOS CLASICOS 3D EL MAGO DE OZ', 1, NULL, '2026-11-17 12:35:44', 1),
(548, '00544A', 'MIS CUENTOS CLASICOS 3D PINOCHO', 1, NULL, '2026-11-17 12:35:44', 1),
(549, '00545A', 'MIS CUENTOS CLASICOS 3D CAPERUCITA ROJA', 1, NULL, '2026-11-17 12:35:44', 1),
(550, '00546A', 'MIS CUENTOS CLASICOS 3D BLANCANIEVES', 1, NULL, '2026-11-17 12:35:44', 1),
(551, '00547A', 'MIS CUENTOS CLASICOS 3D PETER PAN', 1, NULL, '2026-11-17 12:35:44', 1),
(552, '00548A', 'MIS CUENTOS CLASICOS 3D LA BELLA DURMIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(553, '00549A', 'MIS CUENTOS CLASICOS 3D EL PATITO FEO', 1, NULL, '2026-11-17 12:35:44', 1),
(554, '00550A', 'MI PRIMER LIBRO CON ROMPECABEZAS', 1, NULL, '2026-11-17 12:35:44', 1),
(555, '00551A', '¿SABES TU EL A,E,I,O,U? COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(556, '00552A', 'SOY KION - LA GUARDIA DEL LEON', 1, NULL, '2026-11-17 12:35:44', 1),
(557, '00553A', 'LA CIUDAD LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(558, '00554A', 'YA NO NECESITO CHUPETE', 1, NULL, '2026-11-17 12:35:44', 1),
(559, '00555A', 'PIRATAS DEL CARIBE EL  COMIC', 1, NULL, '2026-11-17 12:35:44', 1),
(560, '00556A', '7 CUENTOS PARA LA SEMANA - FROZEN', 1, NULL, '2026-11-17 12:35:44', 1),
(561, '00557A', 'UN DINO ASUSTADO POP-UP', 1, NULL, '2026-11-17 12:35:44', 1),
(562, '00558A', 'LA MONTAÑA MISTERIOSA POP-UP', 1, NULL, '2026-11-17 12:35:44', 1),
(563, '00559A', 'ES HORA DE AMARRARSE TUS ZAPATOS - SPIDERMAN', 1, NULL, '2026-11-17 12:35:44', 1),
(564, '00560A', 'AMATUS ZAPATOS MICKEY Y SOS AMIGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(565, '00561A', 'GRANDES DE LA HISTORIA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(566, '00562A', 'ME PREGUNTO QUE LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(567, '00563A', 'EL MOUNSTRUO DE COLORES LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(568, '00564A', 'MI DINOPARK LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(569, '00565A', 'TODOS CONTRA EL VIRUS LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(570, '00566A', 'EXPLORA MI MUNDO - COCO', 1, NULL, '2026-11-17 12:35:44', 1),
(571, '00567A', 'EXPLORA MI MUNDO - RAPUNZEL', 1, NULL, '2026-11-17 12:35:44', 1),
(572, '00568A', 'EXPLORA MI MUNDO - PJMASKS', 1, NULL, '2026-11-17 12:35:44', 1),
(573, '00569A', 'INCREIBLE ASTRONOMIA LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(574, '00570A', 'FISICA ELECTRIZANTE LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(575, '00571A', 'DESCUBRE COMO FUNCIONA EL CUERPO HUMANO LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(576, '00572A', 'CUENTOS PARA SER FELIZ LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(577, '00573A', 'CATALOGO DE SERPIENTES, REPTILES E INSECTOS LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(578, '00574A', 'ATLAS DEL MUNDO ANIMAL LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(579, '00575A', 'DESCUBRE COMO FUNCIONA LA TIERRA LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(580, '00576A', 'CUENTOS MARAVILLOSOS/WONDERFUL TALES', 1, NULL, '2026-11-17 12:35:44', 1),
(581, '00577A', 'IMAGINE - IMAGINA', 1, NULL, '2026-11-17 12:35:44', 1),
(582, '00578A', 'LAS INTELIGENCIAS MULTIPLES LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(583, '00579A', 'BLANCANIEVES Y SIETE ENANITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(584, '00580A', 'EL REY LEON CUENTOS SELECTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(585, '00581A', 'HANSEL Y GRETEL EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(586, '00582A', 'PULGARCITO', 1, NULL, '2026-11-17 12:35:44', 1),
(587, '00583A', 'TODO TORTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(588, '00584A', 'COQUITO CLASICO LECTURA INICIAL', 1, NULL, '2026-11-17 12:35:44', 1),
(589, '00585A', 'COQUITO RAZONAMIENTO MATEMATICO 2 - 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(590, '00586A', 'COQUITO RAZONAMIENTO MATEMATICO 3 - 5 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(591, '00587A', 'COQUITO RAZONAMIENTO VERBAL 2 - 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(592, '00588A', 'COQUITO PREMATEMATICO 2 - 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(593, '00589A', 'COQUITO PREESCRITURA 3 - 5 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(594, '00590A', 'COQUITO RAZONAMIENTO VERBAL 3 - 5 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(595, '00591A', 'EL MONITO ENAMORADO COQUITO PLAN LECTOR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(596, '00592A', 'JULIAN Y SUS HABICHUELAS MAGICAS COQUITO PLAN LECTOR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1);
INSERT INTO `biblioteca_libro` (`id`, `codigo`, `nombre`, `stock`, `observaciones`, `fecha_creado`, `estado`) VALUES
(597, '00593A', 'MATEMATICA BASICA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(598, '00594A', 'ALERTA EN LA SELVA COQUITO PLAN LECTOR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(599, '00595A', 'LA LORA HABLADORA  COQUITO PLAN LECTOR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(600, '00596A', 'LAS HORMIGUITAS Y LA SANDIA  COQUITO PLAN LECTOR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(601, '00597A', 'LOS GATITOS VALIENTES COQUITO PLAN LECTOR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(602, '00598A', 'FROZEN II - EL VIAJE A CASA', 1, NULL, '2026-11-17 12:35:44', 1),
(603, '00599A', 'FROZEN II - EL NUEVO TRABAJO DE OLAF', 1, NULL, '2026-11-17 12:35:44', 1),
(604, '00600A', 'LUISITO Y LUCIA REFORZAMIENTO DE LA LECTURA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(605, '00601A', 'ABC PERSONAJES DE LA BIBLIA', 1, NULL, '2026-11-17 12:35:44', 1),
(606, '00602A', 'PINTA Y LEE TIERNOS OSITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(607, '00603A', 'PINTA Y LEE ANIMALES EXOTICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(608, '00604A', '¿POR QUE LOS MUERCILAGOS DUERMEN CABEZA ABAJO?', 1, NULL, '2026-11-17 12:35:44', 1),
(609, '00605A', '¿POR QUE LAS TORTUGAS TIENEN CAPARAZON?', 1, NULL, '2026-11-17 12:35:44', 1),
(610, '00606A', 'HEROES DE LA BIBLIA - ABRAHAM', 1, NULL, '2026-11-17 12:35:44', 1),
(611, '00607A', 'HEROES DE LA BIBLIA - DANIEL', 1, NULL, '2026-11-17 12:35:44', 1),
(612, '00608A', 'HEROES DE LA BIBLIA -  JOSUE', 1, NULL, '2026-11-17 12:35:44', 1),
(613, '00609A', 'DINOSAURIOS PARA COLOREAR NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(614, '00610A', 'TRABALENGUAS COQUITO 5 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(615, '00611A', 'I CAN READ THE LOST SON MY FIRST READING', 1, NULL, '2026-11-17 12:35:44', 1),
(616, '00612A', 'I CAN READ JESUS SAVES THE WORLD  MY FIRST READING', 1, NULL, '2026-11-17 12:35:44', 1),
(617, '00613A', 'I CAN READ PRINCESS CHARITY\'S GOLDEN HEART 1 READING', 1, NULL, '2026-11-17 12:35:44', 1),
(618, '00614A', 'I CAN READ THE BERENSTAIN BEARS - GOD MADE THE SEASONS 1 READING', 1, NULL, '2026-11-17 12:35:44', 1),
(619, '00615A', 'I CAN READ THE PRINCESS TWINS AND THE PUPPY 1 REANDING', 1, NULL, '2026-11-17 12:35:44', 1),
(620, '00616A', 'I CAN READ ADVENTURE BIBLE RUTH AND NOEMI 2 READING', 1, NULL, '2026-11-17 12:35:44', 1),
(621, '00617A', 'I CAN READ ADAM AND EVE GOD\'S FIRST PEOPLE 2 READING', 1, NULL, '2026-11-17 12:35:44', 1),
(622, '00618A', 'I CAN READ ADVENTURE BIBLE THE GOOD SAMARITAN 2 READING', 1, NULL, '2026-11-17 12:35:44', 1),
(623, '00619A', 'I CAN READ ADVENTURE BIBLE NOAH\'S VOYAGE', 1, NULL, '2026-11-17 12:35:44', 1),
(624, '00620A', 'EL PRINCIPE Y EL MENDIGO', 1, NULL, '2026-11-17 12:35:44', 1),
(625, '00621A', 'LA GRAN SORPRESA DE CUMPLEAÑOS - NELLA UNA PRINCESA VALIENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(626, '00622A', 'EL ATAQUE DE LOS ZOMBIES - BOB ESPONJA', 1, NULL, '2026-11-17 12:35:44', 1),
(627, '00623A', 'RESCATE EN EL FESTIVAL DE LOS PIRATAS - DORA Y SUS AMIGOS EN LA CUIDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(628, '00624A', 'MAESTROS NIÑOS 6 - 8 AÑOS ENSEÑANZA BIBLICA', 1, NULL, '2026-11-17 12:35:44', 1),
(629, '00625A', '23 CUENTOS ESCOGIDOS DE LA LITERATURA UNIVERSAL', 1, NULL, '2026-11-17 12:35:44', 1),
(630, '00626B', '23 CUENTOS ESCOGIDOS DE LA LITERATURA UNIVERSAL', 1, NULL, '2026-11-17 12:35:44', 1),
(631, '00627C', '23 CUENTOS ESCOGIDOS DE LA LITERATURA UNIVERSAL', 1, NULL, '2026-11-17 12:35:44', 1),
(632, '00628A', 'CUENTOS ESCOGIDOS DE LA LITERATURA UNIVERSAL', 1, NULL, '2026-11-17 12:35:44', 1),
(633, '00629A', 'EL PRINCIPE NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(634, '00630A', 'DE LA TIERRA A LA LUNA NOSTICA NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(635, '00631A', 'CUENTO DE NAVIDAD NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(636, '00632A', '20,000 LENGUAS DE VIAJE SUBMARINO NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(637, '00633A', 'ROMERO & JULIETA NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(638, '00634A', 'LOS VIAJES DE GULLIVER NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(639, '00635A', 'CÓMO INVERTIR EN EL META VERSO NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(640, '00636A', 'LA HISTORIA DE SIDDHARTA NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(641, '00637A', 'CINCO SEMANAS EN GLOBO NOSTICA', 1, NULL, '2026-11-17 12:35:44', 1),
(642, '00638A', 'SEIS VECES LUCAS GRUPO NORMA', 1, NULL, '2026-11-17 12:35:44', 1),
(643, '00639A', 'UN TAL PEDRO GRUPO NORMA', 1, NULL, '2026-11-17 12:35:44', 1),
(644, '00640A', 'HERMAN MELVILLE MOBY DICK LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(645, '00641A', 'DRAMA SCHOLASTIC', 1, NULL, '2026-11-17 12:35:44', 1),
(646, '00642A', 'MI FASCINANTE LIBRO DE EXPERIMENTOS', 1, NULL, '2026-11-17 12:35:44', 1),
(647, '00643A', 'PERU 50 EXPERIENCIAS UNICAS', 1, NULL, '2026-11-17 12:35:44', 1),
(648, '00644A', 'LA SIRENA DE AGUA DULCE', 1, NULL, '2026-11-17 12:35:44', 1),
(649, '00645A', 'SERIE EN EL HOGAR CONECTESE CON SU ADOLESCENTE', 1, NULL, '2026-11-17 12:35:44', 1),
(650, '00646A', 'TE ENCONTRE ORUGA', 1, NULL, '2026-11-17 12:35:44', 1),
(651, '00647A', 'TE ENCONTRE MARIQUITA', 1, NULL, '2026-11-17 12:35:44', 1),
(652, '00648B', 'TE ENCONTRE MARIQUITA', 1, NULL, '2026-11-17 12:35:44', 1),
(653, '00649A', 'DEVOCIONALES DE UN MINUTO PARA NIÑAS', 1, NULL, '2026-11-17 12:35:44', 1),
(654, '00650A', 'DIME QUIEN SOY - BEE! SOY UNA OVEJA', 1, NULL, '2026-11-17 12:35:44', 1),
(655, '00651A', 'HIPOPOTAMO - APRIETAME EN EL ZOOLOGICO', 1, NULL, '2026-11-17 12:35:44', 1),
(656, '00652A', 'TIGRE - APRIETAME EN EL ZOOLOGICO', 1, NULL, '2026-11-17 12:35:44', 1),
(657, '00653A', 'CASAS DE ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(658, '00654A', 'MI TURNO DE APRENDER - COLORES', 1, NULL, '2026-11-17 12:35:44', 1),
(659, '00655A', 'DOS AMIGOS DIVERTIDOS', 1, NULL, '2026-11-17 12:35:44', 1),
(660, '00656A', 'LA BOTA PERDIDA', 1, NULL, '2026-11-17 12:35:44', 1),
(661, '00657A', 'EL LEON PEREZOSO', 1, NULL, '2026-11-17 12:35:44', 1),
(662, '00658A', 'UN GRAN AMIGO', 1, NULL, '2026-11-17 12:35:44', 1),
(663, '00659A', 'LAS CRIAS DE LOS ANIMALES SALVAJES - VAMOS A DESCUBRIR', 1, NULL, '2026-11-17 12:35:44', 1),
(664, '00660A', 'LOS DINOSAURIOS - VAMOS A DESCUBRIR', 1, NULL, '2026-11-17 12:35:44', 1),
(665, '00661A', 'PARABOLAS PARA NIÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(666, '00662A', 'HISTORIA CON DINOSAURIOS', 1, NULL, '2026-11-17 12:35:44', 1),
(667, '00663A', 'MI LIBRO POP UP - FROZEN', 1, NULL, '2026-11-17 12:35:44', 1),
(668, '00664A', 'COMO SER EMPRESARIA EN CASA FIESTAS INFANTILES', 1, NULL, '2026-11-17 12:35:44', 1),
(669, '00665A', 'LA GEMA MAGICA POP UP', 1, NULL, '2026-11-17 12:35:44', 1),
(670, '00666A', 'LAS HADAS TRAVIESAS POP UP', 1, NULL, '2026-11-17 12:35:44', 1),
(671, '00667A', 'PELIGRO EN LA JUNGLA', 1, NULL, '2026-11-17 12:35:44', 1),
(672, '00668A', 'DE VISITA A LOS DINOSAURIOS', 1, NULL, '2026-11-17 12:35:44', 1),
(673, '00669A', 'DE VISITA A LA SELVA', 1, NULL, '2026-11-17 12:35:44', 1),
(674, '00670A', 'BIOLOGIA FASCINANTE LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(675, '00671A', 'QUIMICA BURBUJEANTE', 1, NULL, '2026-11-17 12:35:44', 1),
(676, '00672A', 'EL TIGRE OLIVERIO', 1, NULL, '2026-11-17 12:35:44', 1),
(677, '00673A', 'EL LIBRO OTOÑO', 1, NULL, '2026-11-17 12:35:44', 1),
(678, '00674A', 'ANIMAGNIFICOS - DESTELLOS SORPRESA', 1, NULL, '2026-11-17 12:35:44', 1),
(679, '00675A', 'DIVERTISAURIOS - DESTELLOS SORPRESA', 1, NULL, '2026-11-17 12:35:44', 1),
(680, '00676A', 'SIREMAGICAS - DESTELLOS SORPRESA', 1, NULL, '2026-11-17 12:35:44', 1),
(681, '00677A', 'UN 2 CABALLOS PARA OSITA', 1, NULL, '2026-11-17 12:35:44', 1),
(682, '00678A', 'BUSCO A MIS AMIGOS - LUCIA', 1, NULL, '2026-11-17 12:35:44', 1),
(683, '00679A', 'BUSCO A MIS AMIGOS - SOFIA', 1, NULL, '2026-11-17 12:35:44', 1),
(684, '00680A', 'BUSCO A MIS AMIGOS - CATALINA', 1, NULL, '2026-11-17 12:35:44', 1),
(685, '00681A', 'LO MEJOR ES COMPARTIR 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(686, '00682A', 'TRABAJANDO JUNTOS 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(687, '00683B', 'TRABAJANDO JUNTOS 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(688, '00684A', 'SE UN BUEN AMIGO 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(689, '00685A', 'ESPERA TU TURNO 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(690, '00686B', 'ESPERA TU TURNO 3 A 6 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(691, '00687A', 'COMPARTIR CON COSITO', 1, NULL, '2026-11-17 12:35:44', 1),
(692, '00688A', 'MODALES CON CACHORRO', 1, NULL, '2026-11-17 12:35:44', 1),
(693, '00689A', 'AYUDAR CON ERIZO', 1, NULL, '2026-11-17 12:35:44', 1),
(694, '00690A', 'MI PRIMER LIBRO DE LOS REYES MAGOS', 1, NULL, '2026-11-17 12:35:44', 1),
(695, '00691A', 'YA SOY GRANDE - SERAFIN DEJA EL BIBERON', 1, NULL, '2026-11-17 12:35:44', 1),
(696, '00692A', 'YA SOY GRANDE - MARCELINO DUERME SOLO', 1, NULL, '2026-11-17 12:35:44', 1),
(697, '00693A', 'YA SOY GRANDE - LITO APRENDE A COMPARTIR', 1, NULL, '2026-11-17 12:35:44', 1),
(698, '00694A', 'YA SOY GRANDE - FEDERICO CEPILLA SUS DIENTES', 1, NULL, '2026-11-17 12:35:44', 1),
(699, '00695A', 'MI PRIMER LIBRO DEL CARNAVAL', 1, NULL, '2026-11-17 12:35:44', 1),
(700, '00696B', 'ANIMALITOS ASOMBROSOS', 1, NULL, '2026-11-17 12:35:44', 1),
(701, '00697A', 'EL PRINCIPITO', 1, NULL, '2026-11-17 12:35:44', 1),
(702, '00698A', 'DINOSAURIOS ASOMBROSOS LEXUS', 1, NULL, '2026-11-17 12:35:44', 1),
(703, '00699A', 'UNIVERSO Y ESPACIO LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(704, '00700A', 'COLOREO PRINCESAS RAPUNSEL', 1, NULL, '2026-11-17 12:35:44', 1),
(705, '00701A', 'COLECSION EDINA PINOCHO NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(706, '00702A', 'HEROES DE LA BIBLIA JOSE COTTBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(707, '00703A', 'HEROES DE LA BIBLIA DAVID COTTBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(708, '00704A', 'HEROES DE LA BIBLIA CAIN Y ABEL COTTBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(709, '00705A', 'HEROES DE LA BIBLIA SANSON COTTBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(710, '00706A', 'HEROES DE LA BIBLIA MOISES COTTBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(711, '00707A', 'HEROES DE LA BIBLIA NOE COTTBEL', 1, NULL, '2026-11-17 12:35:44', 1),
(712, '00714A', 'CORAZON', 1, NULL, '2026-11-17 12:35:44', 1),
(713, '00715A', 'COLMILLO BLANCO', 1, NULL, '2026-11-17 12:35:44', 1),
(714, '00716B', 'EL PRINCIPE Y EL MENDIGO', 1, NULL, '2026-11-17 12:35:44', 1),
(715, '00717A', 'PACO YUNQUE', 1, NULL, '2026-11-17 12:35:44', 1),
(716, '00718A', 'HEIDI', 1, NULL, '2026-11-17 12:35:44', 1),
(717, '00719B', 'PULGARCITO', 1, NULL, '2026-11-17 12:35:44', 1),
(718, '00720A', 'EL LADRON DE BAGDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(719, '00721B', 'ALADINO Y LA LAMPARA MARAVILLOSA', 1, NULL, '2026-11-17 12:35:44', 1),
(720, '00722A', 'RICITOS DE ORO Y LOS TRES OSITOS', 1, NULL, '2026-11-17 12:35:44', 1),
(721, '00723A', 'ALI BABA Y LOS 40 LADRONES', 1, NULL, '2026-11-17 12:35:44', 1),
(722, '00724A', 'EL FLAUTISTA DE HAMELIN', 1, NULL, '2026-11-17 12:35:44', 1),
(723, '00725A', 'EL SOLDADITO DE PLOMO', 1, NULL, '2026-11-17 12:35:44', 1),
(724, '00726A', 'SIMBAD EL MARINO', 1, NULL, '2026-11-17 12:35:44', 1),
(725, '00727A', 'ALICIA EN EL PAIS DE LAS MARAVILLAS', 1, NULL, '2026-11-17 12:35:44', 1),
(726, '00728A', 'NO PELEES Y HAZ AMIGOS - CRECIENDO CON VALORES', 1, NULL, '2026-11-17 12:35:44', 1),
(727, '00729A', 'SE ORDENADO  - CRECIENDO CON VALORES', 1, NULL, '2026-11-17 12:35:44', 1),
(728, '00730A', 'PRESTA ATENCION  - CRECIENDO CON VALORES', 1, NULL, '2026-11-17 12:35:44', 1),
(729, '00731A', 'GRACIAS  - CRECIENDO CON VALORES', 1, NULL, '2026-11-17 12:35:44', 1),
(730, '00732A', 'SIGUE LAS REGLAS  - CRECIENDO CON VALORES', 1, NULL, '2026-11-17 12:35:44', 1),
(731, '00733A', 'LO SIENTO  - CRECIENDO CON VALORES', 1, NULL, '2026-11-17 12:35:44', 1),
(732, '00734A', 'EL BURRO - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(733, '00735A', 'EL PAVO  - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(734, '00736A', 'LA VACA  - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(735, '00737A', 'EL CHANCHO  - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(736, '00738A', 'EL PEZ  - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(737, '00739A', 'LA ABEJA  - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(738, '00740A', 'EL RATONCITO BLANCO  - EDITORIAL NAVARRETE', 1, NULL, '2026-11-17 12:35:44', 1),
(739, '00741A', 'LA REINA DEL HIELO - COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(740, '00742A', 'SOY LUNA', 1, NULL, '2026-11-17 12:35:44', 1),
(741, '00743A', 'LIGA DE LA JUSTICIA - CRISIS EN DOS MUNDOS', 1, NULL, '2026-11-17 12:35:44', 1),
(742, '00744A', 'BAJOTERRA', 1, NULL, '2026-11-17 12:35:44', 1),
(743, '00745A', 'MY LITTLE PONY EQUESTIA GIRLS', 1, NULL, '2026-11-17 12:35:44', 1),
(744, '00746A', 'ALADINO Y LA LAMPARA MARAVILLOSA  COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(745, '00747A', 'PEPPA PIG - NOS VAMOS DE COMPRAS', 1, NULL, '2026-11-17 12:35:44', 1),
(746, '00748A', 'PEPPA PIG - EL BARCO DEL ABUELO', 1, NULL, '2026-11-17 12:35:44', 1),
(747, '00749A', 'PEPPA PIG - UN PASEO EN BICICLETA', 1, NULL, '2026-11-17 12:35:44', 1),
(748, '00750A', 'ADIVINA ADIVINADOR 1', 1, NULL, '2026-11-17 12:35:44', 1),
(749, '00751B', 'ADIVINA ADIVINADOR 2', 1, NULL, '2026-11-17 12:35:44', 1),
(750, '00752A', 'EL GANSO DE ORO', 1, NULL, '2026-11-17 12:35:44', 1),
(751, '00753A', 'ROBIN HOOD', 1, NULL, '2026-11-17 12:35:44', 1),
(752, '00754B', 'POCAHONTAS', 1, NULL, '2026-11-17 12:35:44', 1),
(753, '00755B', 'EL PRINCIPE RANA', 1, NULL, '2026-11-17 12:35:44', 1),
(754, '00756B', 'LA PRINCESA DE LOS ZAPATOS ROJOS', 1, NULL, '2026-11-17 12:35:44', 1),
(755, '00757B', 'LA REINA DE LAS NIEVES', 1, NULL, '2026-11-17 12:35:44', 1),
(756, '00758A', 'LA RATITA PRESUMIDA', 1, NULL, '2026-11-17 12:35:44', 1),
(757, '00759A', 'SIMBAD EL MARINO  COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(758, '00760A', 'EL REY ARTURO COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(759, '00761A', 'EL TRAJE DEL REY COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(760, '00762A', 'PULGARCITO  COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(761, '00763A', 'PETER PAN  COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(762, '00764A', 'EL JOROBADO DE NOTRE DAME  COTBELL', 1, NULL, '2026-11-17 12:35:44', 1),
(763, '00765A', 'PRELECTURA COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(764, '00766A', 'CALIGRAFIA PREESCOLAR 2 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(765, '00767A', 'TROMPITO PRE MATEMATICAS 3 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(766, '00768A', 'COMPRENSION LECTORA 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(767, '00769A', 'PLAN LECTOR 5 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(768, '00770A', 'MATEMATICA 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(769, '00771A', 'RAZONAMIENTO MATEMATICO 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(770, '00772A', 'MATEMATICA PRACTICA 6 A 7 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(771, '00773A', 'RAZONAMIENTO MATEMATICO 1 COQUITO', 1, NULL, '2026-11-17 12:35:44', 1),
(772, '00774A', 'NUMEROS CON PEPPA PIG 2 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(773, '00775A', 'TRAZOS CON PEPPA PIG 4 AÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(774, '00776A', 'NUMEROS CON PEPPA PIG 5 años', 1, NULL, '2026-11-17 12:35:44', 1),
(775, '00777A', 'CUERPO HUMANO LIBSA', 1, NULL, '2026-11-17 12:35:44', 1),
(776, '00778A', 'EN EL PAIS DE.. LA BELLA Y LA BESTIA, PINOCHO, LOS VIAJES DE GULLIVER, ALICIA EN EL PAIS DE LAS MARAVILLAS', 1, NULL, '2026-11-17 12:35:44', 1),
(777, '00780A', 'LA VACA CON LA CAMPANA DORADA', 1, NULL, '2026-11-17 12:35:44', 1),
(778, '00781A', 'BROWNIE EL PERRO FLOJO', 1, NULL, '2026-11-17 12:35:44', 1),
(779, '00782A', 'EL POLLITO PERDIDO', 1, NULL, '2026-11-17 12:35:44', 1),
(780, '00783A', 'EL CERDITO Y LA PATINETA MORADA', 1, NULL, '2026-11-17 12:35:44', 1),
(781, '00784A', 'HORA DE DECIR LA VERDAD', 1, NULL, '2026-11-17 12:35:44', 1),
(782, '00785A', 'HORA DE DESCONECTARSE', 1, NULL, '2026-11-17 12:35:44', 1),
(783, '00786A', 'HORA DE COMER SALUDABLE', 1, NULL, '2026-11-17 12:35:44', 1),
(784, '00787A', 'HORA DE ENFRENTAR TUS TEMORES', 1, NULL, '2026-11-17 12:35:44', 1),
(785, '00788A', 'NUNO CANTA', 1, NULL, '2026-11-17 12:35:44', 1),
(786, '00789B', 'NUNO CANTA', 1, NULL, '2026-11-17 12:35:44', 1),
(787, '00790A', 'NUNO Y SU DEDITO', 1, NULL, '2026-11-17 12:35:44', 1),
(788, '00791A', 'NUNO JUEGA', 1, NULL, '2026-11-17 12:35:44', 1),
(789, '00792A', 'MARICARMEN MARIN - LAS AVENTURAS DE LA DULCE PRINCESITA', 1, NULL, '2026-11-17 12:35:44', 1),
(790, '00793A', 'ESTOY MUY FELIZ', 1, NULL, '2026-11-17 12:35:44', 1),
(791, '00794A', 'CUANTO TE QUIERO', 1, NULL, '2026-11-17 12:35:44', 1),
(792, '00795A', 'CUANDO TENGO MIEDO..', 1, NULL, '2026-11-17 12:35:44', 1),
(793, '00796A', 'MIKE EL CABALLERO - Y EL GRAN ESCUDO', 1, NULL, '2026-11-17 12:35:44', 1),
(794, '00797A', 'MIKE EL CABALLERO - CONOCE A MIKE', 1, NULL, '2026-11-17 12:35:44', 1),
(795, '00798A', 'CONOCE LOS ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(796, '00799A', 'CONOCE LOS DINOSAURIOS', 1, NULL, '2026-11-17 12:35:44', 1),
(797, '00800A', 'MIS AMIGUITOS DEL BOSQUE - EL ZORRINO LINO', 1, NULL, '2026-11-17 12:35:44', 1),
(798, '00801A', 'MIS AMIGUITOS DEL BOSQUE - EL PAJARO CARPINTERO', 1, NULL, '2026-11-17 12:35:44', 1),
(799, '00802A', 'MIS AMIGUITOS DEL BOSQUE - EL MAPACHE CHACHO', 1, NULL, '2026-11-17 12:35:44', 1),
(800, '00803A', 'MIS AMIGUITOS DEL BOSQUE - EL ZORRO ROGELIO', 1, NULL, '2026-11-17 12:35:44', 1),
(801, '00804A', 'MIS AMIGUITOS DEL BOSQUE - EL CIERVO ALELI', 1, NULL, '2026-11-17 12:35:44', 1),
(802, '00805A', 'MIS AMIGUITOS DEL BOSQUE - EL OSO ROGEL', 1, NULL, '2026-11-17 12:35:44', 1),
(803, '00806A', 'MIS AMIGUITOS DEL BOSQUE - LA LECHUZA CHELA', 1, NULL, '2026-11-17 12:35:44', 1),
(804, '00807A', 'MIS AMIGUITOS DEL BOSQUE - LA ARDILLA ETELVINA', 1, NULL, '2026-11-17 12:35:44', 1),
(805, '00808B', 'ANIMALITOS DE CASA', 1, NULL, '2026-11-17 12:35:44', 1),
(806, '00809B', 'ANIMALITOS GIGANTES', 1, NULL, '2026-11-17 12:35:44', 1),
(807, '00810A', 'ANIMALITOS EMPLUMADOS', 1, NULL, '2026-11-17 12:35:44', 1),
(808, '00811B', 'ANIMALITOS SIMPATICOS', 1, NULL, '2026-11-17 12:35:44', 1),
(809, '00812C', 'ANIMALITOS ASOMBROSOS', 1, NULL, '2026-11-17 12:35:44', 1),
(810, '00813A', 'ANIMALITOS DE GRANJA', 1, NULL, '2026-11-17 12:35:44', 1),
(811, '00814B', 'ANIMALITOS FEROCES', 1, NULL, '2026-11-17 12:35:44', 1),
(812, '00815A', 'ANIMALITOS DEL AGUA', 1, NULL, '2026-11-17 12:35:44', 1),
(813, '00816A', 'MOWGLI APRENDE A BAILAR', 1, NULL, '2026-11-17 12:35:44', 1),
(814, '00817A', 'OLAF PREPARA UN PICNIC', 1, NULL, '2026-11-17 12:35:44', 1),
(815, '00818A', 'MINNIE ENCUENTRA UN UNICORNIO', 1, NULL, '2026-11-17 12:35:44', 1),
(816, '00818A', 'TUSUJ, UN CUY ESPECIAL', 1, NULL, '2026-11-17 12:35:44', 1),
(817, '00819A', 'JOSE OLAYA, EL HEROE DE LA PLAYA', 1, NULL, '2026-11-17 12:35:44', 1),
(818, '00820A', 'PAULINO PARA TODOS Y TODOS PARA PAULINO', 1, NULL, '2026-11-17 12:35:44', 1),
(819, '00821A', 'MARIA JULIA Y EL ARBOL GALLINERO', 1, NULL, '2026-11-17 12:35:44', 1),
(820, '00822A', 'VIAJE AL CENTRO DE LA TIERRA', 1, NULL, '2026-11-17 12:35:44', 1),
(821, '00823A', 'LOS MISERABLES', 1, NULL, '2026-11-17 12:35:44', 1),
(822, '00824A', 'DON QUIJOTE', 1, NULL, '2026-11-17 12:35:44', 1),
(823, '00825A', 'INDESCRIBABLE', 1, NULL, '2026-11-17 12:35:44', 1),
(824, '00826A', 'MY FIRST SONGS', 1, NULL, '2026-11-17 12:35:44', 1),
(825, '00827A', 'NEGROS Y BLANCOS', 1, NULL, '2026-11-17 12:35:44', 1),
(826, '00828A', 'LAS AVENTURAS DE TOM SAWYER', 1, NULL, '2026-11-17 12:35:44', 1),
(827, '00829A', 'FELIPE, EL GATO PULGOSO', 1, NULL, '2026-11-17 12:35:44', 1),
(828, '00830A', 'MORRIS, ES MI CUMPLEAÑOS', 1, NULL, '2026-11-17 12:35:44', 1),
(829, '00831A', 'CAOS EL MANUAL DE ACCIDENTES Y ERRORES', 1, NULL, '2026-11-17 12:35:44', 1),
(830, '00832A', 'ANIMALES CON SUPERPODERES', 1, NULL, '2026-11-17 12:35:44', 1),
(831, '00833A', 'MARAVILLAS NATURALES DEL MUNDO', 1, NULL, '2026-11-17 12:35:44', 1),
(832, '00834A', 'ASI VIVIMOS LOS ANIMALES', 1, NULL, '2026-11-17 12:35:44', 1),
(833, '00835A', 'MUNDO ANIMAL', 1, NULL, '2026-11-17 12:35:44', 1),
(834, '00836A', 'ENCICLOPEDIA DEL ESTUDIANTE', 1, NULL, '2026-11-17 12:35:44', 1),
(835, '00837A', 'HORA DEL CUENTO RELATOS DE LA BIBLIA', 1, NULL, '2026-11-17 12:35:44', 1),
(836, '00837A', 'LAS MAS BELLAS FABULAS DE ESOPO', 1, NULL, '2026-11-17 12:35:44', 1),
(837, '00838A', 'CONOCE EL UNIVERSO Y LOS PLANETAS', 1, NULL, '2026-11-17 12:35:44', 1),
(838, '00838A', 'EL GIGANTE DEL ARMARIO', 1, NULL, '2026-11-17 12:35:44', 1),
(839, '00839A', 'CUANDO ESTOY TRISTE', 1, NULL, '2026-11-17 12:35:44', 1),
(840, '00840A', '¿DONDE ESTA MI HUEVO?', 1, NULL, '2026-11-17 12:35:44', 1),
(841, '00841A', 'EL BURRITO DEL REY', 1, NULL, '2026-11-17 12:35:44', 1),
(842, '00842A', 'PEPPA PIG - FORMAS MI PRIMER LIBRO', 1, NULL, '2026-11-17 12:35:44', 1),
(843, '00843A', 'PEPPA PIG - NUMEROS MI PRIMER LIBRO', 1, NULL, '2026-11-17 12:35:44', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `biblioteca_retiro`
--

CREATE TABLE `biblioteca_retiro` (
  `id` int(11) NOT NULL,
  `codigo_retiro` varchar(30) NOT NULL,
  `usuario_docente_id` int(11) NOT NULL,
  `fecha` date NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1',
  `devuelto` tinyint(1) NOT NULL DEFAULT '0',
  `fecha_devolucion` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `biblioteca_retiro_detalle`
--

CREATE TABLE `biblioteca_retiro_detalle` (
  `id` int(11) NOT NULL,
  `biblioteca_retiro_id` int(11) NOT NULL,
  `biblioteca_libro_id` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT '1',
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `documento`
--

CREATE TABLE `documento` (
  `id` int(11) NOT NULL,
  `id_documento_responsable` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `obligatorio` tinyint(1) NOT NULL DEFAULT '0',
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `documento`
--

INSERT INTO `documento` (`id`, `id_documento_responsable`, `nombre`, `obligatorio`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 'FICHA UNICA DE MATRICULA', 1, '', '2026-01-03 00:11:26', 1),
(2, 1, 'CONSTANCIA DE MATRICULA', 0, '', '2026-01-03 00:11:45', 1),
(3, 1, 'CERTIFICADO DE ESTUDIOS', 0, '', '2026-01-03 00:11:59', 1),
(4, 1, 'INFORME DE PROGRESO / LIBRETA DE NOTAS', 0, '', '2026-01-03 00:12:10', 1),
(5, 1, 'CONSTANCIA DE NO ADEUDO', 0, '', '2026-01-03 00:12:20', 1),
(6, 2, 'CARNE DE VACUNACIÓN (NIÑO SANO / COVID)', 0, '', '2026-01-03 00:12:36', 1),
(7, 2, 'PARTIDA O ACTA DE NACIMIENTO', 0, '', '2026-01-03 00:12:58', 1),
(8, 2, 'COPIA DNI ALUMNO', 0, '', '2026-01-03 00:13:28', 1),
(9, 2, 'COPIA DNI APODERADO', 0, '', '2026-01-03 00:13:40', 1),
(10, 2, '6 FOTOS (TAMAÑO CARNET)', 0, '', '2026-01-03 00:13:52', 1),
(11, 2, 'FOTO FAMILIAR (TAMAÑO JUMBO)', 0, '', '2026-01-03 00:14:03', 1),
(12, 2, 'OTROS DOCUMENTOS', 0, '', '2026-01-03 00:14:17', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `documento_detalle`
--

CREATE TABLE `documento_detalle` (
  `id` int(11) NOT NULL,
  `id_matricula_detalle` int(11) NOT NULL,
  `id_documento` int(11) NOT NULL,
  `entregado` tinyint(1) NOT NULL DEFAULT '0',
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `documento_detalle`
--

INSERT INTO `documento_detalle` (`id`, `id_matricula_detalle`, `id_documento`, `entregado`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 22, 1, 0, 'DOC. OMITIDO', '2026-01-22 14:25:54', 1),
(2, 22, 2, 0, 'DOC. OMITIDO', '2026-01-22 14:25:54', 1),
(3, 22, 3, 0, 'DOC. OMITIDO', '2026-01-22 14:25:54', 1),
(4, 22, 4, 0, 'DOC. OMITIDO', '2026-01-22 14:25:54', 1),
(5, 22, 5, 0, 'DOC. OMITIDO', '2026-01-22 14:25:54', 1),
(6, 22, 6, 0, '', '2026-01-22 14:25:54', 1),
(7, 22, 7, 0, '', '2026-01-22 14:25:54', 1),
(8, 22, 8, 0, '', '2026-01-22 14:25:54', 1),
(9, 22, 9, 0, '', '2026-01-22 14:25:54', 1),
(10, 22, 10, 0, '', '2026-01-22 14:25:54', 1),
(11, 22, 11, 0, '', '2026-01-22 14:25:54', 1),
(12, 22, 12, 0, '', '2026-01-22 14:25:54', 1),
(13, 5, 1, 0, 'DOC. OMITIDO', '2026-01-22 14:26:11', 1),
(14, 5, 2, 0, 'DOC. OMITIDO', '2026-01-22 14:26:11', 1),
(15, 5, 3, 0, 'DOC. OMITIDO', '2026-01-22 14:26:11', 1),
(16, 5, 4, 0, 'DOC. OMITIDO', '2026-01-22 14:26:11', 1),
(17, 5, 5, 0, 'DOC. OMITIDO', '2026-01-22 14:26:11', 1),
(18, 5, 6, 0, '', '2026-01-22 14:26:11', 1),
(19, 5, 7, 0, '', '2026-01-22 14:26:11', 1),
(20, 5, 8, 0, '', '2026-01-22 14:26:11', 1),
(21, 5, 9, 0, '', '2026-01-22 14:26:11', 1),
(22, 5, 10, 0, '', '2026-01-22 14:26:11', 1),
(23, 5, 11, 0, '', '2026-01-22 14:26:11', 1),
(24, 5, 12, 0, '', '2026-01-22 14:26:11', 1),
(25, 21, 1, 0, 'DOC. OMITIDO', '2026-01-22 14:26:26', 1),
(26, 21, 2, 0, 'DOC. OMITIDO', '2026-01-22 14:26:26', 1),
(27, 21, 3, 0, 'DOC. OMITIDO', '2026-01-22 14:26:26', 1),
(28, 21, 4, 0, 'DOC. OMITIDO', '2026-01-22 14:26:26', 1),
(29, 21, 5, 0, 'DOC. OMITIDO', '2026-01-22 14:26:26', 1),
(30, 21, 6, 0, '', '2026-01-22 14:26:26', 1),
(31, 21, 7, 0, '', '2026-01-22 14:26:26', 1),
(32, 21, 8, 0, '', '2026-01-22 14:26:26', 1),
(33, 21, 9, 0, '', '2026-01-22 14:26:26', 1),
(34, 21, 10, 0, '', '2026-01-22 14:26:26', 1),
(35, 21, 11, 0, '', '2026-01-22 14:26:26', 1),
(36, 21, 12, 0, '', '2026-01-22 14:26:26', 1),
(37, 1, 1, 1, 'DOC. OMITIDO', '2026-01-22 14:29:23', 1),
(38, 1, 2, 1, 'DOC. OMITIDO', '2026-01-22 14:29:23', 1),
(39, 1, 3, 0, 'DOC. OMITIDO', '2026-01-22 14:29:23', 1),
(40, 1, 4, 1, 'DOC. OMITIDO', '2026-01-22 14:29:23', 1),
(41, 1, 5, 0, 'DOC. OMITIDO', '2026-01-22 14:29:23', 1),
(42, 1, 6, 1, '', '2026-01-22 14:29:23', 1),
(43, 1, 7, 1, '', '2026-01-22 14:29:23', 1),
(44, 1, 8, 1, '', '2026-01-22 14:29:23', 1),
(45, 1, 9, 1, '', '2026-01-22 14:29:23', 1),
(46, 1, 10, 0, '', '2026-01-22 14:29:23', 1),
(47, 1, 11, 0, '', '2026-01-22 14:29:23', 1),
(48, 1, 12, 1, 'RESOLUCION DIRECTORAL', '2026-01-22 14:29:23', 1),
(49, 20, 1, 0, 'DOC. OMITIDO', '2026-01-22 14:29:33', 1),
(50, 20, 2, 0, 'DOC. OMITIDO', '2026-01-22 14:29:33', 1),
(51, 20, 3, 0, 'DOC. OMITIDO', '2026-01-22 14:29:33', 1),
(52, 20, 4, 0, 'DOC. OMITIDO', '2026-01-22 14:29:33', 1),
(53, 20, 5, 0, 'DOC. OMITIDO', '2026-01-22 14:29:33', 1),
(54, 20, 6, 0, '', '2026-01-22 14:29:33', 1),
(55, 20, 7, 0, '', '2026-01-22 14:29:33', 1),
(56, 20, 8, 0, '', '2026-01-22 14:29:33', 1),
(57, 20, 9, 0, '', '2026-01-22 14:29:33', 1),
(58, 20, 10, 0, '', '2026-01-22 14:29:33', 1),
(59, 20, 11, 0, '', '2026-01-22 14:29:33', 1),
(60, 20, 12, 0, '', '2026-01-22 14:29:33', 1),
(61, 23, 1, 0, 'DOC. OMITIDO', '2026-01-22 14:55:04', 1),
(62, 23, 2, 0, 'DOC. OMITIDO', '2026-01-22 14:55:04', 1),
(63, 23, 3, 0, 'DOC. OMITIDO', '2026-01-22 14:55:04', 1),
(64, 23, 4, 0, 'DOC. OMITIDO', '2026-01-22 14:55:04', 1),
(65, 23, 5, 0, 'DOC. OMITIDO', '2026-01-22 14:55:04', 1),
(66, 23, 6, 0, '', '2026-01-22 14:55:04', 1),
(67, 23, 7, 0, '', '2026-01-22 14:55:04', 1),
(68, 23, 8, 1, '', '2026-01-22 14:55:04', 1),
(69, 23, 9, 1, '', '2026-01-22 14:55:05', 1),
(70, 23, 10, 0, '', '2026-01-22 14:55:05', 1),
(71, 23, 11, 0, '', '2026-01-22 14:55:05', 1),
(72, 23, 12, 0, '', '2026-01-22 14:55:05', 1),
(73, 25, 1, 0, 'DOC. OMITIDO', '2026-01-22 17:36:03', 1),
(74, 25, 2, 0, 'DOC. OMITIDO', '2026-01-22 17:36:03', 1),
(75, 25, 3, 0, 'DOC. OMITIDO', '2026-01-22 17:36:03', 1),
(76, 25, 4, 0, 'DOC. OMITIDO', '2026-01-22 17:36:03', 1),
(77, 25, 5, 0, 'DOC. OMITIDO', '2026-01-22 17:36:03', 1),
(78, 25, 6, 0, '', '2026-01-22 17:36:03', 1),
(79, 25, 7, 0, '', '2026-01-22 17:36:03', 1),
(80, 25, 8, 0, '', '2026-01-22 17:36:03', 1),
(81, 25, 9, 0, '', '2026-01-22 17:36:03', 1),
(82, 25, 10, 0, '', '2026-01-22 17:36:03', 1),
(83, 25, 11, 0, '', '2026-01-22 17:36:03', 1),
(84, 25, 12, 0, '', '2026-01-22 17:36:03', 1),
(85, 18, 1, 1, '', '2026-01-23 19:44:16', 1),
(86, 18, 2, 1, '', '2026-01-23 19:44:16', 1),
(87, 18, 3, 1, '', '2026-01-23 19:44:16', 1),
(88, 18, 4, 1, '', '2026-01-23 19:44:16', 1),
(89, 18, 5, 1, '', '2026-01-23 19:44:16', 1),
(90, 18, 6, 0, '', '2026-01-23 19:44:16', 1),
(91, 18, 7, 0, '', '2026-01-23 19:44:16', 1),
(92, 18, 8, 0, '', '2026-01-23 19:44:16', 1),
(93, 18, 9, 0, '', '2026-01-23 19:44:16', 1),
(94, 18, 10, 0, '', '2026-01-23 19:44:16', 1),
(95, 18, 11, 0, '', '2026-01-23 19:44:16', 1),
(96, 18, 12, 1, 'INFORME PSICOLOGICO', '2026-01-23 19:44:16', 1),
(97, 26, 1, 1, '', '2026-01-28 16:34:44', 1),
(98, 26, 2, 1, '', '2026-01-28 16:34:44', 1),
(99, 26, 3, 1, '', '2026-01-28 16:34:44', 1),
(100, 26, 4, 1, '', '2026-01-28 16:34:44', 1),
(101, 26, 5, 1, '', '2026-01-28 16:34:44', 1),
(102, 26, 6, 0, '', '2026-01-28 16:34:44', 1),
(103, 26, 7, 1, '', '2026-01-28 16:34:44', 1),
(104, 26, 8, 1, '', '2026-01-28 16:34:44', 1),
(105, 26, 9, 1, '', '2026-01-28 16:34:44', 1),
(106, 26, 10, 0, '', '2026-01-28 16:34:44', 1),
(107, 26, 11, 0, '', '2026-01-28 16:34:44', 1),
(108, 26, 12, 0, '', '2026-01-28 16:34:44', 1),
(109, 33, 1, 1, '', '2026-02-23 19:40:55', 1),
(110, 33, 2, 1, '', '2026-02-23 19:40:55', 1),
(111, 33, 3, 1, '', '2026-02-23 19:40:55', 1),
(112, 33, 4, 1, '', '2026-02-23 19:40:55', 1),
(113, 33, 5, 0, '', '2026-02-23 19:40:55', 1),
(114, 33, 6, 1, '', '2026-02-23 19:40:55', 1),
(115, 33, 7, 1, '', '2026-02-23 19:40:55', 1),
(116, 33, 8, 1, '', '2026-02-23 19:40:55', 1),
(117, 33, 9, 1, 'MADRE Y PADRE', '2026-02-23 19:40:55', 1),
(118, 33, 10, 0, '', '2026-02-23 19:40:55', 1),
(119, 33, 11, 0, '', '2026-02-23 19:40:55', 1),
(120, 33, 12, 0, '', '2026-02-23 19:40:55', 1),
(121, 29, 1, 1, '', '2026-03-02 16:19:02', 1),
(122, 29, 2, 1, '', '2026-03-02 16:19:02', 1),
(123, 29, 3, 1, '', '2026-03-02 16:19:02', 1),
(124, 29, 4, 1, '', '2026-03-02 16:19:02', 1),
(125, 29, 5, 1, '', '2026-03-02 16:19:02', 1),
(126, 29, 6, 1, '', '2026-03-02 16:19:02', 1),
(127, 29, 7, 1, '', '2026-03-02 16:19:02', 1),
(128, 29, 8, 1, '', '2026-03-02 16:19:02', 1),
(129, 29, 9, 1, '', '2026-03-02 16:19:02', 1),
(130, 29, 10, 1, '8 FOTOS', '2026-03-02 16:19:02', 1),
(131, 29, 11, 1, '', '2026-03-02 16:19:02', 1),
(132, 29, 12, 0, '', '2026-03-02 16:19:02', 1),
(133, 69, 1, 1, '', '2026-03-06 15:00:41', 1),
(134, 69, 2, 1, '', '2026-03-06 15:00:41', 1),
(135, 69, 3, 1, '', '2026-03-06 15:00:41', 1),
(136, 69, 4, 1, '', '2026-03-06 15:00:41', 1),
(137, 69, 5, 1, 'OMITIDO X SER ESTATAL', '2026-03-06 15:00:41', 1),
(138, 69, 6, 1, '', '2026-03-06 15:00:41', 1),
(139, 69, 7, 1, '', '2026-03-06 15:00:41', 1),
(140, 69, 8, 1, '', '2026-03-06 15:00:41', 1),
(141, 69, 9, 1, '', '2026-03-06 15:00:41', 1),
(142, 69, 10, 1, '3 FOTOS', '2026-03-06 15:00:41', 1),
(143, 69, 11, 1, '', '2026-03-06 15:00:41', 1),
(144, 69, 12, 1, 'TARGETA DE CONTROL DE ASISTENCIA', '2026-03-06 15:00:41', 1),
(145, 24, 1, 1, '', '2026-03-27 18:50:15', 1),
(146, 24, 2, 1, '', '2026-03-27 18:50:15', 1),
(147, 24, 3, 0, '', '2026-03-27 18:50:15', 1),
(148, 24, 4, 1, '', '2026-03-27 18:50:15', 1),
(149, 24, 5, 1, '', '2026-03-27 18:50:15', 1),
(150, 24, 6, 0, '', '2026-03-27 18:50:15', 1),
(151, 24, 7, 0, '', '2026-03-27 18:50:15', 1),
(152, 24, 8, 0, '', '2026-03-27 18:50:15', 1),
(153, 24, 9, 0, '', '2026-03-27 18:50:15', 1),
(154, 24, 10, 1, '5 FOTOS', '2026-03-27 18:50:15', 1),
(155, 24, 11, 1, '', '2026-03-27 18:50:15', 1),
(156, 24, 12, 0, '', '2026-03-27 18:50:15', 1),
(157, 49, 1, 1, '', '2026-05-27 15:27:57', 1),
(158, 49, 2, 1, '', '2026-05-27 15:27:57', 1),
(159, 49, 3, 0, '', '2026-05-27 15:27:57', 1),
(160, 49, 4, 0, '', '2026-05-27 15:27:57', 1),
(161, 49, 5, 1, '', '2026-05-27 15:27:57', 1),
(162, 49, 6, 1, '', '2026-05-27 15:27:57', 1),
(163, 49, 7, 1, '', '2026-05-27 15:27:57', 1),
(164, 49, 8, 1, '', '2026-05-27 15:27:57', 1),
(165, 49, 9, 1, '', '2026-05-27 15:27:57', 1),
(166, 49, 10, 1, '6 FOTOS', '2026-05-27 15:27:57', 1),
(167, 49, 11, 0, '', '2026-05-27 15:27:57', 1),
(168, 49, 12, 1, 'RECIBO DE AGUA', '2026-05-27 15:27:57', 1),
(169, 50, 1, 0, '', '2026-05-27 15:33:46', 1),
(170, 50, 2, 0, '', '2026-05-27 15:33:46', 1),
(171, 50, 3, 0, '', '2026-05-27 15:33:46', 1),
(172, 50, 4, 0, '', '2026-05-27 15:33:46', 1),
(173, 50, 5, 0, '', '2026-05-27 15:33:46', 1),
(174, 50, 6, 1, '', '2026-05-27 15:33:46', 1),
(175, 50, 7, 0, '', '2026-05-27 15:33:46', 1),
(176, 50, 8, 1, '', '2026-05-27 15:33:46', 1),
(177, 50, 9, 1, '', '2026-05-27 15:33:46', 1),
(178, 50, 10, 1, '8 FOTOS', '2026-05-27 15:33:46', 1),
(179, 50, 11, 0, '', '2026-05-27 15:33:46', 1),
(180, 50, 12, 0, '', '2026-05-27 15:33:46', 1),
(181, 93, 1, 0, '', '2026-05-27 15:36:33', 1),
(182, 93, 2, 0, '', '2026-05-27 15:36:33', 1),
(183, 93, 3, 0, '', '2026-05-27 15:36:33', 1),
(184, 93, 4, 0, '', '2026-05-27 15:36:33', 1),
(185, 93, 5, 0, '', '2026-05-27 15:36:33', 1),
(186, 93, 6, 0, '', '2026-05-27 15:36:33', 1),
(187, 93, 7, 0, '', '2026-05-27 15:36:33', 1),
(188, 93, 8, 1, '', '2026-05-27 15:36:33', 1),
(189, 93, 9, 1, '', '2026-05-27 15:36:33', 1),
(190, 93, 10, 0, '', '2026-05-27 15:36:33', 1),
(191, 93, 11, 0, '', '2026-05-27 15:36:33', 1),
(192, 93, 12, 0, '', '2026-05-27 15:36:33', 1),
(193, 42, 1, 1, '', '2026-06-03 19:22:51', 1),
(194, 42, 2, 0, '', '2026-06-03 19:22:51', 1),
(195, 42, 3, 0, '', '2026-06-03 19:22:51', 1),
(196, 42, 4, 1, '', '2026-06-03 19:22:51', 1),
(197, 42, 5, 0, '', '2026-06-03 19:22:51', 1),
(198, 42, 6, 1, '', '2026-06-03 19:22:51', 1),
(199, 42, 7, 0, '', '2026-06-03 19:22:51', 1),
(200, 42, 8, 1, '', '2026-06-03 19:22:51', 1),
(201, 42, 9, 1, '', '2026-06-03 19:22:51', 1),
(202, 42, 10, 0, '', '2026-06-03 19:22:51', 1),
(203, 42, 11, 0, '', '2026-06-03 19:22:51', 1),
(204, 42, 12, 1, 'INFORME MEDICO', '2026-06-03 19:22:51', 1),
(205, 78, 1, 0, '', '2026-08-20 18:14:43', 1),
(206, 78, 2, 0, '', '2026-08-20 18:14:43', 1),
(207, 78, 3, 0, '', '2026-08-20 18:14:43', 1),
(208, 78, 4, 0, '', '2026-08-20 18:14:43', 1),
(209, 78, 5, 0, '', '2026-08-20 18:14:43', 1),
(210, 78, 6, 0, '', '2026-08-20 18:14:43', 1),
(211, 78, 7, 1, '', '2026-08-20 18:14:43', 1),
(212, 78, 8, 1, '', '2026-08-20 18:14:43', 1),
(213, 78, 9, 1, 'DOC. MADRE', '2026-08-20 18:14:43', 1),
(214, 78, 10, 0, '', '2026-08-20 18:14:43', 1),
(215, 78, 11, 0, '', '2026-08-20 18:14:43', 1),
(216, 78, 12, 0, '', '2026-08-20 18:14:43', 1),
(217, 19, 1, 1, '', '2026-11-20 20:03:44', 1),
(218, 19, 2, 1, '', '2026-11-20 20:03:44', 1),
(219, 19, 3, 1, '', '2026-11-20 20:03:44', 1),
(220, 19, 4, 1, '', '2026-11-20 20:03:44', 1),
(221, 19, 5, 1, '', '2026-11-20 20:03:44', 1),
(222, 19, 6, 0, '', '2026-11-20 20:03:44', 1),
(223, 19, 7, 1, '', '2026-11-20 20:03:44', 1),
(224, 19, 8, 1, '', '2026-11-20 20:03:44', 1),
(225, 19, 9, 1, '', '2026-11-20 20:03:44', 1),
(226, 19, 10, 1, '6 FOTOS', '2026-11-20 20:03:44', 1),
(227, 19, 11, 0, '', '2026-11-20 20:03:44', 1),
(228, 19, 12, 0, '', '2026-11-20 20:03:44', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `documento_responsable`
--

CREATE TABLE `documento_responsable` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `documento_responsable`
--

INSERT INTO `documento_responsable` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'INSTITUCION DE PROCEDENCIA', '', '2026-01-02 08:33:46', 1),
(2, 'APODERADO', '', '2026-01-02 08:33:54', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `institucion`
--

CREATE TABLE `institucion` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `id_usuario_docente` int(11) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `correo` varchar(100) DEFAULT NULL,
  `ruc` varchar(11) NOT NULL,
  `razon_social` varchar(100) NOT NULL,
  `direccion` varchar(255) DEFAULT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `institucion`
--

INSERT INTO `institucion` (`id`, `nombre`, `id_usuario_docente`, `telefono`, `correo`, `ruc`, `razon_social`, `direccion`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'IEP EBENEZER KIDS', 1, '958197047', 'CBEBENEZER0791@GMAIL.COM', '20602116892', 'GAYCE E.I.R.L.', 'CAL.LOS PENSAMIENTOS NRO. 261 P.J. EL ERMITAÑO LIMA - LIMA - INDEPENDENCIA', '', '2025-12-27 07:19:31', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `institucion_grado`
--

CREATE TABLE `institucion_grado` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `id_institucion_nivel` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `institucion_grado`
--

INSERT INTO `institucion_grado` (`id`, `nombre`, `id_institucion_nivel`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, '2 AÑOS', 2, '', '2025-12-27 07:24:32', 1),
(2, '3 AÑOS', 2, '', '2025-12-27 07:24:41', 1),
(3, '4 AÑOS', 2, '', '2025-12-27 07:24:50', 1),
(4, '5 AÑOS', 2, '', '2025-12-27 07:25:00', 1),
(5, '1 GRADO', 3, '', '2025-12-27 07:26:22', 1),
(6, '2 GRADO', 3, '', '2025-12-27 07:26:30', 1),
(7, '3 GRADO', 3, '', '2025-12-27 07:26:38', 1),
(8, '4 GRADO', 3, '', '2025-12-27 07:26:45', 1),
(9, '5 GRADO', 3, '', '2025-12-27 07:26:54', 1),
(10, '6 GRADO', 3, '', '2025-12-27 07:27:01', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `institucion_lectivo`
--

CREATE TABLE `institucion_lectivo` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `nombre_lectivo` varchar(300) NOT NULL,
  `id_institucion` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `institucion_lectivo`
--

INSERT INTO `institucion_lectivo` (`id`, `nombre`, `nombre_lectivo`, `id_institucion`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, '2026', 'AÑO DE LA ESPERANZA Y EL FORTALECIMIENTO DE LA DEMOCRACIA', 1, '', '2025-12-27 07:22:03', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `institucion_nivel`
--

CREATE TABLE `institucion_nivel` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `id_institucion_lectivo` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `institucion_nivel`
--

INSERT INTO `institucion_nivel` (`id`, `nombre`, `id_institucion_lectivo`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'ESTIMULACIÓN', 1, '', '2025-12-27 07:23:13', 1),
(2, 'INICIAL', 1, '', '2025-12-27 07:23:26', 1),
(3, 'PRIMARIA', 1, '', '2025-12-27 07:23:33', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `institucion_seccion`
--

CREATE TABLE `institucion_seccion` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `id_institucion_grado` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `institucion_seccion`
--

INSERT INTO `institucion_seccion` (`id`, `nombre`, `id_institucion_grado`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'A', 1, '', '2025-12-27 07:27:16', 1),
(2, 'A', 2, '', '2025-12-27 07:27:24', 1),
(3, 'A', 3, '', '2025-12-27 07:27:31', 1),
(4, 'A', 4, '', '2025-12-27 07:27:37', 1),
(5, 'A', 5, '', '2025-12-27 07:27:45', 1),
(6, 'A', 6, '', '2025-12-27 07:27:53', 1),
(7, 'A', 7, '', '2025-12-27 07:27:59', 1),
(8, 'A', 8, '', '2025-12-27 07:28:04', 1),
(9, 'A', 9, '', '2025-12-27 07:28:09', 1),
(10, 'A', 10, '', '2025-12-27 07:28:15', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `institucion_validacion`
--

CREATE TABLE `institucion_validacion` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `institucion_validacion`
--

INSERT INTO `institucion_validacion` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, '20602116892', '', '2025-12-29 06:04:46', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula`
--

CREATE TABLE `matricula` (
  `id` int(11) NOT NULL,
  `id_institucion_seccion` int(11) NOT NULL,
  `id_usuario_docente` int(11) NOT NULL,
  `aforo` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula`
--

INSERT INTO `matricula` (`id`, `id_institucion_seccion`, `id_usuario_docente`, `aforo`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 19, 18, '', '2025-12-27 07:38:12', 1),
(2, 2, 4, 18, '', '2025-12-29 02:53:56', 1),
(3, 3, 5, 18, '', '2026-01-03 07:42:36', 1),
(4, 4, 6, 18, '', '2026-01-03 07:43:24', 1),
(5, 5, 1, 18, '', '2026-01-03 07:44:11', 1),
(6, 6, 24, 18, '', '2026-01-03 07:44:31', 1),
(7, 7, 9, 18, '', '2026-01-03 07:45:04', 1),
(8, 8, 10, 18, '', '2026-01-03 07:45:29', 1),
(9, 9, 22, 18, '', '2026-01-03 07:46:07', 1),
(10, 10, 12, 18, '', '2026-01-03 07:46:24', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_categoria`
--

CREATE TABLE `matricula_categoria` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula_categoria`
--

INSERT INTO `matricula_categoria` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'RATIFICACION', '', '2025-12-27 07:30:10', 1),
(2, 'NUEVO', '', '2025-12-27 07:30:20', 1),
(3, 'LIBRE', '', '2026-01-03 07:47:56', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_cobro`
--

CREATE TABLE `matricula_cobro` (
  `id` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `apertura` tinyint(1) NOT NULL DEFAULT '0',
  `observaciones` text,
  `fechacreado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula_cobro`
--

INSERT INTO `matricula_cobro` (`id`, `nombre`, `apertura`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'MATRICULA', 1, '', '2025-12-27 02:36:28', 1),
(2, 'MENSUALIDAD', 0, '', '2025-12-27 02:36:46', 1),
(3, 'MANTENIMIENTO', 0, '', '2025-12-27 02:37:00', 1),
(4, 'IMPRESION', 0, '', '2025-12-27 02:37:16', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_cobro_detalle`
--

CREATE TABLE `matricula_cobro_detalle` (
  `id` int(11) NOT NULL,
  `matricula_cobro_id` int(11) NOT NULL,
  `matricula_mes_id` int(11) NOT NULL,
  `aplica` tinyint(1) NOT NULL,
  `observaciones` text,
  `fechacreado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `matricula_cobro_detalle`
--

INSERT INTO `matricula_cobro_detalle` (`id`, `matricula_cobro_id`, `matricula_mes_id`, `aplica`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 1, 1, '', '2025-12-27 02:36:28', 1),
(2, 1, 2, 0, '', '2025-12-27 02:36:28', 1),
(3, 1, 3, 0, '', '2025-12-27 02:36:28', 1),
(4, 1, 4, 0, '', '2025-12-27 02:36:28', 1),
(5, 1, 5, 0, '', '2025-12-27 02:36:28', 1),
(6, 1, 6, 0, '', '2025-12-27 02:36:28', 1),
(7, 1, 7, 0, '', '2025-12-27 02:36:28', 1),
(8, 1, 8, 0, '', '2025-12-27 02:36:28', 1),
(9, 1, 9, 0, '', '2025-12-27 02:36:28', 1),
(10, 1, 10, 0, '', '2025-12-27 02:36:28', 1),
(11, 1, 11, 0, '', '2025-12-27 02:36:28', 1),
(12, 2, 1, 0, '', '2025-12-27 02:36:46', 1),
(13, 2, 2, 1, '', '2025-12-27 02:36:46', 1),
(14, 2, 3, 1, '', '2025-12-27 02:36:46', 1),
(15, 2, 4, 1, '', '2025-12-27 02:36:46', 1),
(16, 2, 5, 1, '', '2025-12-27 02:36:46', 1),
(17, 2, 6, 1, '', '2025-12-27 02:36:46', 1),
(18, 2, 7, 1, '', '2025-12-27 02:36:46', 1),
(19, 2, 8, 1, '', '2025-12-27 02:36:46', 1),
(20, 2, 9, 1, '', '2025-12-27 02:36:46', 1),
(21, 2, 10, 1, '', '2025-12-27 02:36:46', 1),
(22, 2, 11, 1, '', '2025-12-27 02:36:46', 1),
(34, 4, 1, 0, '', '2025-12-27 02:37:16', 1),
(35, 4, 2, 1, '', '2025-12-27 02:37:16', 1),
(36, 4, 3, 1, '', '2025-12-27 02:37:16', 1),
(37, 4, 4, 1, '', '2025-12-27 02:37:16', 1),
(38, 4, 5, 1, '', '2025-12-27 02:37:16', 1),
(39, 4, 6, 1, '', '2025-12-27 02:37:16', 1),
(40, 4, 7, 1, '', '2025-12-27 02:37:16', 1),
(41, 4, 8, 1, '', '2025-12-27 02:37:16', 1),
(42, 4, 9, 1, '', '2025-12-27 02:37:16', 1),
(43, 4, 10, 1, '', '2025-12-27 02:37:16', 1),
(44, 4, 11, 1, '', '2025-12-27 02:37:16', 1),
(56, 3, 1, 0, '', '2026-01-05 00:26:02', 1),
(57, 3, 2, 0, '', '2026-01-05 00:26:02', 1),
(58, 3, 3, 0, '', '2026-01-05 00:26:02', 1),
(59, 3, 4, 0, '', '2026-01-05 00:26:02', 1),
(60, 3, 5, 0, '', '2026-01-05 00:26:02', 1),
(61, 3, 6, 1, '', '2026-01-05 00:26:02', 1),
(62, 3, 7, 0, '', '2026-01-05 00:26:02', 1),
(63, 3, 8, 0, '', '2026-01-05 00:26:02', 1),
(64, 3, 9, 0, '', '2026-01-05 00:26:02', 1),
(65, 3, 10, 0, '', '2026-01-05 00:26:02', 1),
(66, 3, 11, 1, '', '2026-01-05 00:26:02', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_detalle`
--

CREATE TABLE `matricula_detalle` (
  `id` int(11) NOT NULL,
  `descripcion` text NOT NULL,
  `id_matricula` int(11) NOT NULL,
  `id_matricula_categoria` int(11) NOT NULL,
  `id_usuario_apoderado_referido` int(11) DEFAULT NULL,
  `id_usuario_apoderado` int(11) NOT NULL,
  `id_usuario_alumno` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula_detalle`
--

INSERT INTO `matricula_detalle` (`id`, `descripcion`, `id_matricula`, `id_matricula_categoria`, `id_usuario_apoderado_referido`, `id_usuario_apoderado`, `id_usuario_alumno`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./290.00\r\n\r\nObservaciones:', 2, 2, NULL, 1, 1, '', '2026-01-05 16:50:28', 1),
(2, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 7, 1, NULL, 3, 2, '', '2026-01-05 17:05:59', 1),
(3, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 10, 1, NULL, 3, 3, '', '2026-01-05 17:08:15', 1),
(4, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 8, 1, NULL, 4, 4, '', '2026-01-05 18:50:51', 1),
(5, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./290.00\r\n\r\nObservaciones:', 2, 2, NULL, 5, 5, '', '2026-01-05 19:32:29', 0),
(6, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./300.00\r\n\r\nObservaciones:', 3, 2, NULL, 6, 6, '', '2026-01-05 19:36:31', 1),
(7, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 10, 1, NULL, 6, 7, '', '2026-01-05 19:41:10', 1),
(8, 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 7, 1, NULL, 7, 8, '', '2026-01-05 20:04:51', 1),
(9, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 8, 1, NULL, 8, 9, '', '2026-01-06 16:46:28', 1),
(10, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 8, 1, NULL, 9, 10, '', '2026-01-06 16:53:17', 1),
(11, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 9, 1, NULL, 10, 11, '', '2026-01-06 16:57:03', 1),
(12, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 10, 1, NULL, 11, 12, '', '2026-01-06 17:03:09', 1),
(13, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 7, 1, NULL, 12, 13, '', '2026-01-06 17:04:44', 1),
(14, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 10, 1, NULL, 13, 14, '', '2026-01-06 17:08:52', 1),
(15, 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 5, 1, NULL, 15, 15, '', '2026-01-06 17:24:33', 1),
(16, 'MATRICULA 2026 - 07/01/2026\r\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./300.00\r\n\r\nObservaciones:', 3, 1, NULL, 18, 16, '', '2026-01-07 14:39:06', 1),
(17, 'MATRICULA 2026 - 07/01/2026\r\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 5, 1, NULL, 19, 17, '', '2026-01-07 15:10:34', 1),
(18, 'MATRICULA 2026 - 13/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 10, 2, NULL, 22, 18, '', '2026-01-13 14:29:48', 1),
(19, 'MATRICULA 2026 - 14/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', 10, 2, NULL, 23, 19, '', '2026-01-14 14:40:30', 1),
(20, 'MATRICULA 2026 - 15/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 24, 20, '', '2026-01-15 14:47:22', 1),
(21, 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 29, 21, '', '2026-01-22 14:00:53', 1),
(22, 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: EST. TEMPRANA - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 1, NULL, 30, 22, '', '2026-01-22 14:07:46', 1),
(23, 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 31, 23, '', '2026-01-22 14:53:30', 1),
(24, 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 33, 24, '', '2026-01-22 16:43:51', 1),
(25, 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 34, 25, '', '2026-01-22 17:28:50', 1),
(26, '', 8, 2, NULL, 32, 26, '', '2026-01-28 16:33:42', 1),
(27, 'MATRICULA 2026 - 29/01/2026\\r\\nNIVEL: EST. TEMP. - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 1, NULL, 35, 27, '', '2026-01-29 13:38:32', 1),
(28, 'MATRICULA 2026 - 29/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 1, NULL, 36, 28, '', '2026-01-29 13:43:48', 1),
(29, 'MATRICULA 2026 - 30/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 10, 2, NULL, 37, 29, '', '2026-01-30 15:10:27', 1),
(30, 'MATRICULA 2026 - 31/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 10, 1, NULL, 17, 30, '', '2026-01-31 17:35:00', 1),
(31, 'MATRICULA 2026 - 31/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 7, 1, NULL, 40, 31, '', '2026-01-31 17:44:10', 1),
(32, 'MATRICULA 2026 - 31/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 10, 1, NULL, 41, 32, '', '2026-01-31 18:15:29', 1),
(33, 'MATRICULA 2026 - 02/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 2, NULL, 27, 33, '', '2026-02-02 16:13:15', 1),
(34, 'MATRICULA 2026 - 03/02/2026\\r\\nNIVEL: EST. TEMP. - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 46, 34, '', '2026-02-04 02:14:59', 1),
(35, 'MATRICULA 2026 - 05/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 9, 1, NULL, 48, 35, '', '2026-02-05 17:03:36', 1),
(36, 'MATRICULA 2026 - 07/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 8, 1, NULL, 49, 36, '', '2026-02-07 17:41:35', 1),
(37, 'MATRICULA 2026 - 09/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 2, NULL, 50, 37, '', '2026-02-09 13:33:59', 1),
(38, 'MATRICULA 2026 - 10/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 2, NULL, 45, 38, '', '2026-02-10 23:19:08', 1),
(39, 'MATRICULA 2026 - 10/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 1, NULL, 53, 39, '', '2026-02-10 23:35:05', 1),
(40, 'MATRICULA 2026 - 11/02/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 55, 40, '', '2026-02-11 16:04:53', 0),
(41, 'MATRICULA 2026 - 11/02/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 2, NULL, 44, 41, '', '2026-02-11 20:10:39', 1),
(42, 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 2, NULL, 42, 42, '', '2026-02-17 23:39:18', 1),
(43, 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 8, 1, NULL, 16, 43, '', '2026-02-17 23:41:57', 1),
(44, 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 7, 1, NULL, 56, 44, '', '2026-02-17 23:58:18', 1),
(45, 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 1, NULL, 57, 45, '', '2026-02-18 00:03:09', 1),
(46, 'MATRICULA 2026 - 19/02/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 1, NULL, 59, 46, '', '2026-02-19 19:56:47', 1),
(47, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 1, NULL, 62, 47, '', '2026-02-23 13:27:04', 1),
(48, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 7, 1, NULL, 62, 48, '', '2026-02-23 13:31:56', 1),
(49, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 2, NULL, 8, 49, '', '2026-02-23 16:48:44', 1),
(50, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 63, 50, '', '2026-02-23 16:56:29', 1),
(51, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 64, 51, '', '2026-02-23 19:53:20', 1),
(52, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 65, 52, '', '2026-02-23 20:01:20', 1),
(53, 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 1, NULL, 66, 53, '', '2026-02-24 02:09:02', 1),
(54, 'MATRICULA 2026 - 24/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 8, 2, NULL, 68, 54, '', '2026-02-24 17:53:55', 1),
(55, 'MATRICULA 2026 - 24/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 9, 2, NULL, 68, 55, '', '2026-02-24 17:57:14', 1),
(56, 'MATRICULA 2026 - 24/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 9, 2, NULL, 69, 56, '', '2026-02-24 18:42:53', 1),
(57, 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 2, NULL, 70, 57, '', '2026-02-25 17:34:53', 1),
(58, 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 1, NULL, 71, 58, '', '2026-02-25 18:00:46', 1),
(59, 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 72, 59, '', '2026-02-25 21:43:37', 1),
(60, 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 8, 1, NULL, 73, 60, '', '2026-02-25 22:01:11', 0),
(61, 'MATRICULA 2026 - 26/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 1, NULL, 74, 61, '', '2026-02-26 19:30:49', 0),
(62, 'MATRICULA 2026 - 26/02/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 2, NULL, 75, 62, '', '2026-02-26 22:21:10', 1),
(63, 'MATRICULA 2026 - 27/02/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 76, 63, '', '2026-02-27 19:19:07', 1),
(64, 'MATRICULA 2026 - 27/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 1, NULL, 77, 64, '', '2026-02-27 19:31:36', 1),
(65, 'MATRICULA 2026 - 27/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 1, NULL, 77, 65, '', '2026-02-27 19:33:01', 1),
(66, 'MATRICULA 2026 - 02/03/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 1, NULL, 79, 66, '', '2026-03-02 13:59:29', 0),
(67, 'MATRICULA 2026 - 02/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 1, NULL, 79, 67, '', '2026-03-02 14:01:21', 0),
(68, 'MATRICULA 2026 - 03/03/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 2, 2, NULL, 78, 68, '', '2026-03-03 15:36:42', 1),
(69, 'MATRICULA 2026 - 03/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 2, NULL, 80, 69, '', '2026-03-03 16:32:42', 1),
(70, 'MATRICULA 2026 - 05/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 2, NULL, 69, 70, '', '2026-03-05 16:31:48', 1),
(71, 'MATRICULA 2026 - 05/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 8, 2, NULL, 81, 71, '', '2026-03-05 22:41:51', 1),
(72, 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 2, NULL, 82, 72, '', '2026-03-06 12:39:48', 0),
(73, 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 1, NULL, 83, 73, '', '2026-03-06 17:07:36', 1),
(74, 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 7, 1, NULL, 83, 74, '', '2026-03-06 17:10:08', 1),
(75, 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 5, 2, NULL, 84, 75, '', '2026-03-06 17:35:05', 1),
(76, '', 9, 2, NULL, 85, 76, '', '2026-03-06 18:11:10', 1),
(77, 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 2, NULL, 85, 77, '', '2026-03-06 18:14:28', 1),
(78, '', 3, 2, NULL, 86, 78, '', '2026-03-07 01:37:17', 1),
(79, 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 1, NULL, 87, 79, '', '2026-03-07 01:42:57', 1),
(80, 'MATRICULA 2026 - 10/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 9, 1, NULL, 88, 80, '', '2026-03-10 12:51:59', 0),
(81, 'MATRICULA 2026 - 10/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 10, 1, NULL, 88, 81, '', '2026-03-10 12:54:03', 0),
(82, 'MATRICULA 2026 - 12/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 10, 2, NULL, 85, 82, '', '2026-03-12 18:21:05', 1),
(83, 'MATRICULA 2026 - 12/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 1, NULL, 89, 83, '', '2026-03-12 18:27:43', 1),
(84, 'MATRICULA 2026 - 14/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 1, NULL, 90, 84, '', '2026-03-14 05:27:46', 1),
(85, 'MATRICULA 2026 - 14/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 1, NULL, 90, 85, '', '2026-03-14 05:29:43', 1),
(86, 'MATRICULA 2026 - 14/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 1, NULL, 90, 86, '', '2026-03-14 05:31:21', 1),
(87, 'MATRICULA 2026 - 18/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 1, NULL, 52, 87, '', '2026-03-18 18:10:19', 1),
(88, 'MATRICULA 2026 - 23/03/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 93, 88, '', '2026-03-23 18:22:32', 0),
(89, 'MATRICULA 2026 - 26/03/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 1, NULL, 94, 89, '', '2026-03-26 17:55:37', 1),
(90, 'MATRICULA 2026 - 01/04/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 6, 1, NULL, 95, 90, '', '2026-04-01 15:29:41', 1),
(91, 'MATRICULA 2026 - 17/04/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 3, 2, NULL, 96, 91, '', '2026-04-17 16:22:36', 0),
(92, 'MATRICULA 2026 - 17/04/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', 4, 2, NULL, 97, 92, '', '2026-04-17 17:13:47', 0),
(93, 'MATRICULA 2026 - 04/05/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 98, 93, '', '2026-05-04 17:09:44', 1),
(94, 'MATRICULA 2026 - 04/05/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 99, 94, '', '2026-05-04 18:03:31', 1),
(95, 'MATRICULA 2026 - 21/05/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', 9, 2, NULL, 100, 95, '', '2026-05-21 18:32:43', 0),
(96, 'MATRICULA 2026 - 01/07/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', 1, 2, NULL, 101, 96, '', '2026-07-01 17:05:17', 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_mes`
--

CREATE TABLE `matricula_mes` (
  `id` int(11) NOT NULL,
  `institucion_lectivo_id` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `fecha_vencimiento` date NOT NULL,
  `mora` decimal(10,2) NOT NULL DEFAULT '0.00',
  `observaciones` text,
  `fechacreado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `matricula_mes`
--

INSERT INTO `matricula_mes` (`id`, `institucion_lectivo_id`, `nombre`, `fecha_vencimiento`, `mora`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 'ENERO Y FEBRERO', '2026-02-28', '0.00', '', '2025-12-27 02:31:01', 1),
(2, 1, 'MARZO', '2026-04-01', '1.50', '', '2025-12-27 02:31:43', 1),
(3, 1, 'ABRIL', '2026-05-01', '1.50', '', '2025-12-27 02:32:01', 1),
(4, 1, 'MAYO', '2026-06-01', '1.50', '', '2025-12-27 02:32:21', 1),
(5, 1, 'JUNIO', '2026-07-01', '1.50', '', '2025-12-27 02:33:22', 1),
(6, 1, 'JULIO', '2026-08-01', '1.50', '', '2025-12-27 02:34:32', 1),
(7, 1, 'AGOSTO', '2026-09-01', '1.50', '', '2025-12-27 02:34:55', 1),
(8, 1, 'SEPTIEMBRE', '2026-10-01', '1.50', '', '2025-12-27 02:35:13', 1),
(9, 1, 'OCTUBRE', '2026-11-01', '1.50', '', '2025-12-27 02:35:30', 1),
(10, 1, 'NOVIEMBRE', '2026-12-01', '1.50', '', '2025-12-27 02:35:47', 1),
(11, 1, 'DICIEMBRE', '2026-12-31', '1.50', '', '2025-12-27 02:36:01', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_metodo_pago`
--

CREATE TABLE `matricula_metodo_pago` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula_metodo_pago`
--

INSERT INTO `matricula_metodo_pago` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'EFECTIVO', '', '2025-12-27 07:29:31', 1),
(2, 'YAPE', '', '2025-12-27 07:29:36', 1),
(3, 'TRANSFERENCIA', '', '2025-12-27 07:29:43', 1),
(4, 'MATRICULA GRATIS', '', '2026-01-07 15:09:15', 1),
(5, 'PENDIENTE', '', '2026-01-22 16:41:19', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_monto`
--

CREATE TABLE `matricula_monto` (
  `id` int(11) NOT NULL,
  `matricula_id` int(11) DEFAULT NULL,
  `matricula_cobro_id` int(11) DEFAULT NULL,
  `monto` decimal(10,2) DEFAULT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula_monto`
--

INSERT INTO `matricula_monto` (`id`, `matricula_id`, `matricula_cobro_id`, `monto`, `observaciones`, `fechacreado`, `estado`) VALUES
(105, 2, 1, '280.00', '', '2026-03-13 17:16:52', 1),
(106, 2, 2, '290.00', '', '2026-03-13 17:16:52', 1),
(107, 2, 3, '30.00', '', '2026-03-13 17:16:52', 1),
(108, 2, 4, '15.00', '', '2026-03-13 17:16:52', 1),
(109, 3, 1, '280.00', '', '2026-03-13 17:16:59', 1),
(110, 3, 2, '300.00', '', '2026-03-13 17:16:59', 1),
(111, 3, 3, '30.00', '', '2026-03-13 17:16:59', 1),
(112, 3, 4, '15.00', '', '2026-03-13 17:16:59', 1),
(113, 4, 1, '280.00', '', '2026-03-13 17:17:08', 1),
(114, 4, 2, '300.00', '', '2026-03-13 17:17:08', 1),
(115, 4, 3, '30.00', '', '2026-03-13 17:17:08', 1),
(116, 4, 4, '15.00', '', '2026-03-13 17:17:08', 1),
(125, 7, 1, '280.00', '', '2026-03-13 17:17:31', 1),
(126, 7, 2, '320.00', '', '2026-03-13 17:17:31', 1),
(127, 7, 3, '30.00', '', '2026-03-13 17:17:31', 1),
(128, 7, 4, '10.00', '', '2026-03-13 17:17:31', 1),
(129, 8, 1, '280.00', '', '2026-03-13 17:17:38', 1),
(130, 8, 2, '320.00', '', '2026-03-13 17:17:38', 1),
(131, 8, 3, '30.00', '', '2026-03-13 17:17:38', 1),
(132, 8, 4, '10.00', '', '2026-03-13 17:17:38', 1),
(137, 10, 1, '280.00', '', '2026-03-13 17:17:53', 1),
(138, 10, 2, '320.00', '', '2026-03-13 17:17:53', 1),
(139, 10, 3, '30.00', '', '2026-03-13 17:17:53', 1),
(140, 10, 4, '10.00', '', '2026-03-13 17:17:53', 1),
(153, 1, 1, '280.00', '', '2026-09-15 19:26:15', 1),
(154, 1, 2, '290.00', '', '2026-09-15 19:26:15', 1),
(155, 1, 3, '30.00', '', '2026-09-15 19:26:15', 1),
(156, 1, 4, '15.00', '', '2026-09-15 19:26:15', 1),
(165, 9, 1, '280.00', '', '2026-11-20 17:39:51', 1),
(166, 9, 2, '320.00', '', '2026-11-20 17:39:51', 1),
(167, 9, 3, '30.00', '', '2026-11-20 17:39:51', 1),
(168, 9, 4, '10.00', '', '2026-11-20 17:39:51', 1),
(169, 5, 1, '280.00', '', '2026-11-26 12:56:47', 1),
(170, 5, 2, '320.00', '', '2026-11-26 12:56:47', 1),
(171, 5, 3, '30.00', '', '2026-11-26 12:56:47', 1),
(172, 5, 4, '10.00', '', '2026-11-26 12:56:47', 1),
(173, 6, 1, '280.00', '', '2026-11-26 13:01:36', 1),
(174, 6, 2, '320.00', '', '2026-11-26 13:01:36', 1),
(175, 6, 3, '30.00', '', '2026-11-26 13:01:36', 1),
(176, 6, 4, '10.00', '', '2026-11-26 13:01:36', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `matricula_pago`
--

CREATE TABLE `matricula_pago` (
  `id` int(11) NOT NULL,
  `id_matricula_detalle` int(11) NOT NULL,
  `numeracion` varchar(50) NOT NULL,
  `fecha` date NOT NULL,
  `descripcion` text NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `id_matricula_metodo_pago` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `matricula_pago`
--

INSERT INTO `matricula_pago` (`id`, `id_matricula_detalle`, `numeracion`, `fecha`, `descripcion`, `monto`, `id_matricula_metodo_pago`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, '000001', '2025-11-21', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./290.00\r\n\r\nObservaciones:', '280.00', 2, '', '2026-01-05 16:50:28', 1),
(2, 2, '000002', '2025-12-11', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-05 17:05:59', 1),
(3, 3, '000003', '2026-01-05', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-05 17:08:15', 1),
(4, 4, '000004', '2025-12-12', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-05 18:50:51', 1),
(5, 5, '000005', '2026-01-05', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./290.00\r\n\r\nObservaciones:', '280.00', 2, '', '2026-01-05 19:32:29', 1),
(6, 6, '000006', '2025-12-15', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./300.00\r\n\r\nObservaciones:', '220.00', 1, 'EL MONTO EN EFECTIVO FUE ENTREGADO A LA DIRECTORA', '2026-01-05 19:36:31', 1),
(7, 7, '000007', '2025-12-15', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 1, 'EL MONTO EN EFECTIVO FUE ENTREGADO A LA DIRECTORA', '2026-01-05 19:41:10', 1),
(8, 8, '000008', '2025-12-15', 'MATRICULA 2026 - 05/01/2026\r\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-05 20:04:51', 1),
(9, 9, '000009', '2025-12-15', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-06 16:46:28', 1),
(10, 10, '000010', '2025-12-15', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-06 16:53:17', 1),
(11, 11, '000011', '2025-12-15', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-06 16:57:03', 1),
(12, 12, '000012', '2025-12-16', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-06 17:03:09', 1),
(13, 13, '000013', '2025-12-16', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 3, '', '2026-01-06 17:04:44', 1),
(14, 14, '000014', '2025-12-29', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-06 17:08:53', 1),
(15, 15, '000015', '2025-01-16', 'MATRICULA 2026 - 06/01/2026\r\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-06 17:24:33', 1),
(16, 16, '000016', '2025-12-17', 'MATRICULA 2026 - 07/01/2026\r\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\r\n\r\nImpresion: S./15.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./300.00\r\n\r\nObservaciones:', '220.00', 2, '', '2026-01-07 14:39:06', 1),
(17, 17, '000017', '2025-12-12', 'MATRICULA 2026 - 12/12/2025\r\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '0.00', 4, '', '2026-01-07 15:10:34', 1),
(18, 18, '000018', '2026-01-12', 'MATRICULA 2026 - 13/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '280.00', 2, '', '2026-01-13 14:29:48', 1),
(19, 19, '000019', '2026-01-14', 'MATRICULA 2026 - 14/01/2026\r\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\r\n\r\nImpresion: S./10.00\r\nMantenimiento: S./30.00\r\nMatricula: S./280.00\r\nMensualidad: S./320.00\r\n\r\nObservaciones:', '280.00', 2, 'PAGO 100 SOLES 08/01/2026 - FALTA COMPLETAR\r\nPAGO 180 SOLES 14/01/2026 - COMPLETO', '2026-01-14 14:40:30', 1),
(20, 20, '000020', '2026-01-12', 'MATRICULA 2026 - 15/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-01-15 14:47:22', 1),
(21, 21, '000021', '2025-12-29', 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-01-22 14:00:53', 1),
(22, 22, '000022', '2025-12-30', 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: EST. TEMPRANA - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-01-22 14:07:46', 1),
(23, 23, '000023', '2026-01-21', 'MATRICULA 2026 - 22/01/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 1, '', '2026-01-22 14:53:30', 1),
(24, 24, '000024', '2026-02-12', '', '280.00', 2, '', '2026-01-22 16:43:51', 1),
(25, 25, '000025', '2026-01-23', '', '280.00', 2, '', '2026-01-22 17:28:50', 1),
(26, 26, '000026', '2026-01-28', '', '280.00', 1, '', '2026-01-28 16:33:42', 1),
(27, 27, '000027', '2026-01-01', 'MATRICULA 2026 - 29/01/2026\\r\\nNIVEL: EST. TEMP. - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-01-29 13:38:32', 1),
(28, 28, '000028', '2026-01-01', 'MATRICULA 2026 - 29/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-01-29 13:43:48', 1),
(29, 29, '000029', '2026-01-30', 'MATRICULA 2026 - 30/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 1, '', '2026-01-30 15:10:27', 1),
(30, 30, '000030', '2026-01-31', 'MATRICULA 2026 - 31/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-01-31 17:35:00', 1),
(31, 31, '000031', '2026-01-30', 'MATRICULA 2026 - 31/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-01-31 17:44:10', 1),
(32, 32, '000032', '2025-12-24', 'MATRICULA 2026 - 31/01/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-01-31 18:15:29', 1),
(33, 33, '000033', '2026-01-29', 'MATRICULA 2026 - 02/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-02 16:13:15', 1),
(34, 34, '000034', '2026-02-03', 'MATRICULA 2026 - 03/02/2026\\r\\nNIVEL: EST. TEMP. - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-02-04 02:14:59', 1),
(35, 35, '000035', '2026-02-05', 'MATRICULA 2026 - 05/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '200.00', 2, '', '2026-02-05 17:03:36', 1),
(36, 36, '000036', '2026-02-07', 'MATRICULA 2026 - 07/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-02-07 17:41:35', 1),
(37, 37, '000037', '2026-02-06', 'MATRICULA 2026 - 09/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-02-09 13:33:59', 1),
(38, 38, '000038', '2026-02-09', 'MATRICULA 2026 - 10/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-10 23:19:08', 1),
(39, 39, '000039', '2026-02-10', 'MATRICULA 2026 - 10/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-10 23:35:05', 1),
(40, 40, '000040', '2026-02-11', 'MATRICULA 2026 - 11/02/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-11 16:04:53', 1),
(41, 41, '000041', '2026-02-11', 'MATRICULA 2026 - 11/02/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-11 20:10:39', 1),
(42, 42, '000042', '2026-02-16', 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-17 23:39:18', 1),
(43, 43, '000043', '2026-02-16', 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-02-17 23:41:57', 1),
(44, 44, '000044', '2026-02-17', 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-02-17 23:58:18', 1),
(45, 45, '000045', '2026-02-17', 'MATRICULA 2026 - 17/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-02-18 00:03:09', 1),
(46, 46, '000046', '2026-02-19', 'MATRICULA 2026 - 19/02/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-19 19:56:47', 1),
(47, 47, '000047', '2026-02-21', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 3, '', '2026-02-23 13:27:04', 1),
(48, 48, '000048', '2026-02-21', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 3 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 3, '', '2026-02-23 13:31:56', 1),
(49, 49, '000049', '2026-02-23', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-02-23 16:48:44', 1),
(50, 50, '000050', '2026-02-23', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '250.00', 1, 'YAPE 30 SOLES\\r\\nEFECTIVO 220 SOLES', '2026-02-23 16:56:29', 1),
(51, 51, '000051', '2026-02-20', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-23 19:53:20', 1),
(52, 52, '000052', '2026-02-20', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 3, '', '2026-02-23 20:01:20', 1),
(53, 53, '000053', '2025-12-31', 'MATRICULA 2026 - 23/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-02-24 02:09:02', 1),
(54, 54, '000054', '2026-02-24', 'MATRICULA 2026 - 24/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-24 17:53:55', 1),
(55, 55, '000055', '2026-02-24', 'MATRICULA 2026 - 24/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-24 17:57:14', 1),
(56, 56, '000056', '2026-02-24', 'MATRICULA 2026 - 24/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-24 18:42:53', 1),
(57, 57, '000057', '2026-02-25', 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-02-25 17:34:53', 1),
(58, 58, '000058', '2026-02-25', 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-25 18:00:46', 1),
(59, 59, '000059', '2026-02-25', 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-25 21:43:37', 1),
(60, 60, '000060', '2026-02-25', 'MATRICULA 2026 - 25/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-25 22:01:11', 1),
(61, 61, '000061', '2026-02-26', 'MATRICULA 2026 - 26/02/2026\\r\\nNIVEL: ESTIMULACIÓN - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-02-26 19:30:49', 1),
(62, 62, '000062', '2026-02-26', 'MATRICULA 2026 - 26/02/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '200.00', 2, '', '2026-02-26 22:21:10', 1),
(63, 63, '000063', '2026-02-27', 'MATRICULA 2026 - 27/02/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 1, '', '2026-02-27 19:19:07', 1),
(64, 64, '000064', '2026-02-27', 'MATRICULA 2026 - 27/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-02-27 19:31:36', 1),
(65, 65, '000065', '2026-02-27', 'MATRICULA 2026 - 27/02/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-02-27 19:33:01', 1),
(66, 66, '000066', '2026-03-02', 'MATRICULA 2026 - 02/03/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-03-02 13:59:29', 1),
(67, 67, '000067', '2026-03-02', 'MATRICULA 2026 - 02/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 1, '', '2026-03-02 14:01:21', 1),
(68, 68, '000068', '2026-03-03', 'MATRICULA 2026 - 03/03/2026\\r\\nNIVEL: INICIAL - GRADO: 3 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-03 15:36:42', 1),
(69, 69, '000069', '2026-03-03', 'MATRICULA 2026 - 03/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-03 16:32:42', 1),
(70, 70, '000070', '2026-03-05', 'MATRICULA 2026 - 05/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-05 16:31:48', 1),
(71, 71, '000071', '2026-03-05', 'MATRICULA 2026 - 05/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 4 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-05 22:41:51', 1),
(72, 72, '000072', '2026-03-06', 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-03-06 12:39:48', 1),
(73, 73, '000073', '2026-03-06', 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-03-06 17:07:36', 1),
(74, 74, '000074', '2026-05-19', '', '230.00', 5, 'PENDIENTE DE PAGO 20 SOLES', '2026-03-06 17:10:08', 1),
(75, 75, '000075', '2026-03-06', 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 1 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-03-06 17:35:05', 1),
(76, 76, '000076', '2026-03-06', '', '250.00', 2, '', '2026-03-06 18:11:10', 1),
(77, 77, '000077', '2026-03-06', 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-03-06 18:14:28', 1),
(78, 78, '000078', '2026-03-06', '', '220.00', 2, '', '2026-03-07 01:37:17', 1),
(79, 79, '000079', '2026-03-06', 'MATRICULA 2026 - 06/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-07 01:42:57', 1),
(80, 80, '000080', '2026-03-09', 'MATRICULA 2026 - 10/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '125.00', 2, '', '2026-03-10 12:51:59', 1),
(81, 81, '000081', '2026-03-10', 'MATRICULA 2026 - 10/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '125.00', 2, '', '2026-03-10 12:54:03', 1),
(82, 82, '000082', '2026-03-12', 'MATRICULA 2026 - 12/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 6 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '220.00', 2, '', '2026-03-12 18:21:05', 1),
(83, 83, '000083', '2026-03-12', 'MATRICULA 2026 - 12/03/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '230.00', 1, '', '2026-03-12 18:27:43', 1),
(84, 84, '000084', '2026-03-14', 'MATRICULA 2026 - 14/03/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '200.00', 2, '', '2026-03-14 05:27:46', 1),
(85, 85, '000085', '2026-03-14', 'MATRICULA 2026 - 14/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '200.00', 2, '', '2026-03-14 05:29:43', 1),
(86, 86, '000086', '2026-03-14', 'MATRICULA 2026 - 14/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '200.00', 2, '', '2026-03-14 05:31:21', 1),
(87, 87, '000087', '2026-03-18', 'MATRICULA 2026 - 18/03/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '250.00', 2, '', '2026-03-18 18:10:19', 1),
(88, 88, '000088', '2026-03-23', 'MATRICULA 2026 - 23/03/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-23 18:22:32', 1),
(89, 89, '000089', '2026-03-26', 'MATRICULA 2026 - 26/03/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-03-26 17:55:37', 1),
(90, 90, '000090', '2026-04-01', 'MATRICULA 2026 - 01/04/2026\\r\\nNIVEL: PRIMARIA - GRADO: 2 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-04-01 15:29:41', 1),
(91, 91, '000091', '2026-04-17', 'MATRICULA 2026 - 17/04/2026\\r\\nNIVEL: INICIAL - GRADO: 4 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-04-17 16:22:36', 1),
(92, 92, '000092', '2026-04-17', 'MATRICULA 2026 - 17/04/2026\\r\\nNIVEL: INICIAL - GRADO: 5 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./300.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-04-17 17:13:47', 1),
(93, 93, '000093', '2026-05-04', 'MATRICULA 2026 - 04/05/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-05-04 17:09:44', 1),
(94, 94, '000094', '2026-05-04', 'MATRICULA 2026 - 04/05/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '280.00', 2, '', '2026-05-04 18:03:31', 1),
(95, 95, '000095', '2026-05-21', 'MATRICULA 2026 - 21/05/2026\\r\\nNIVEL: PRIMARIA - GRADO: 5 GRADO - SECCION: A\\r\\n\\r\\nImpresion: S./10.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./320.00\\r\\n\\r\\nObservaciones:', '0.00', 4, '', '2026-05-21 18:32:43', 1),
(96, 96, '000096', '2026-07-01', 'MATRICULA 2026 - 01/07/2026\\r\\nNIVEL: INICIAL - GRADO: 2 AÑOS - SECCION: A\\r\\n\\r\\nImpresion: S./15.00\\r\\nMantenimiento: S./30.00\\r\\nMatricula: S./280.00\\r\\nMensualidad: S./290.00\\r\\n\\r\\nObservaciones:', '200.00', 1, '', '2026-07-01 17:05:17', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `mensualidad_detalle`
--

CREATE TABLE `mensualidad_detalle` (
  `id` int(11) NOT NULL,
  `matricula_mes_id` int(11) NOT NULL,
  `id_matricula_detalle` int(11) NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `pagado` tinyint(1) NOT NULL DEFAULT '0',
  `recibo` tinyint(1) NOT NULL DEFAULT '0',
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `mensualidad_detalle`
--

INSERT INTO `mensualidad_detalle` (`id`, `matricula_mes_id`, `id_matricula_detalle`, `monto`, `pagado`, `recibo`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 2, 1, '310.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(2, 3, 1, '310.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(3, 4, 1, '310.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(4, 5, 1, '310.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(5, 6, 1, '320.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(6, 7, 1, '290.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(7, 8, 1, '290.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(8, 9, 1, '290.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(9, 10, 1, '290.00', 1, 0, '', '2026-01-05 16:50:28', 1),
(10, 11, 1, '320.00', 0, 0, '', '2026-01-05 16:50:28', 1),
(11, 2, 2, '300.00', 1, 1, '', '2026-01-05 17:05:59', 1),
(12, 3, 2, '300.00', 1, 1, '', '2026-01-05 17:05:59', 1),
(13, 4, 2, '300.00', 1, 1, '', '2026-01-05 17:05:59', 1),
(14, 5, 2, '300.00', 1, 0, '', '2026-01-05 17:05:59', 1),
(15, 6, 2, '300.00', 1, 0, '', '2026-01-05 17:05:59', 1),
(16, 7, 2, '300.00', 1, 0, '', '2026-01-05 17:05:59', 1),
(17, 8, 2, '300.00', 1, 0, '', '2026-01-05 17:05:59', 1),
(18, 9, 2, '300.00', 1, 0, '', '2026-01-05 17:05:59', 1),
(19, 10, 2, '300.00', 1, 0, '', '2026-01-05 17:05:59', 1),
(20, 11, 2, '300.00', 0, 0, '', '2026-01-05 17:05:59', 1),
(21, 2, 3, '300.00', 1, 1, '', '2026-01-05 17:08:15', 1),
(22, 3, 3, '300.00', 1, 1, '', '2026-01-05 17:08:15', 1),
(23, 4, 3, '300.00', 1, 1, '', '2026-01-05 17:08:15', 1),
(24, 5, 3, '300.00', 1, 0, '', '2026-01-05 17:08:15', 1),
(25, 6, 3, '300.00', 1, 0, '30 SOLES PAGO REALIZADO', '2026-01-05 17:08:15', 1),
(26, 7, 3, '300.00', 1, 0, '', '2026-01-05 17:08:15', 1),
(27, 8, 3, '300.00', 1, 0, '', '2026-01-05 17:08:15', 1),
(28, 9, 3, '300.00', 1, 0, '', '2026-01-05 17:08:15', 1),
(29, 10, 3, '300.00', 1, 0, '', '2026-01-05 17:08:15', 1),
(30, 11, 3, '320.00', 0, 0, '10 SOLES PAGO REALIZADO', '2026-01-05 17:08:15', 1),
(31, 2, 4, '340.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(32, 3, 4, '340.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(33, 4, 4, '340.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(34, 5, 4, '320.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(35, 6, 4, '350.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(36, 7, 4, '320.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(37, 8, 4, '320.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(38, 9, 4, '320.00', 1, 0, '', '2026-01-05 18:50:51', 1),
(39, 10, 4, '320.00', 0, 0, '', '2026-01-05 18:50:51', 1),
(40, 11, 4, '350.00', 0, 0, '', '2026-01-05 18:50:51', 1),
(41, 2, 5, '310.00', 1, 0, '', '2026-01-05 19:32:29', 1),
(42, 3, 5, '310.00', 1, 0, '', '2026-01-05 19:32:29', 1),
(43, 4, 5, '310.00', 1, 0, '', '2026-01-05 19:32:29', 1),
(44, 5, 5, '310.00', 1, 0, '', '2026-01-05 19:32:29', 1),
(45, 6, 5, '320.00', 1, 0, '', '2026-01-05 19:32:29', 1),
(46, 7, 5, '290.00', 1, 0, '', '2026-01-05 19:32:29', 1),
(47, 8, 5, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-01-05 19:32:29', 1),
(48, 9, 5, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-01-05 19:32:29', 1),
(49, 10, 5, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-01-05 19:32:29', 1),
(50, 11, 5, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-01-05 19:32:29', 1),
(51, 2, 6, '320.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(52, 3, 6, '320.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(53, 4, 6, '320.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(54, 5, 6, '320.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(55, 6, 6, '330.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(56, 7, 6, '300.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(57, 8, 6, '300.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(58, 9, 6, '300.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(59, 10, 6, '300.00', 1, 0, '', '2026-01-05 19:36:31', 1),
(60, 11, 6, '330.00', 0, 0, '', '2026-01-05 19:36:31', 1),
(61, 2, 7, '330.00', 1, 0, 'DSCTO. HERMANOS - 10 SOLES', '2026-01-05 19:41:10', 1),
(62, 3, 7, '330.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(63, 4, 7, '330.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(64, 5, 7, '310.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(65, 6, 7, '340.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(66, 7, 7, '310.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(67, 8, 7, '310.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(68, 9, 7, '310.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(69, 10, 7, '310.00', 1, 0, '', '2026-01-05 19:41:10', 1),
(70, 11, 7, '340.00', 0, 0, '', '2026-01-05 19:41:10', 1),
(71, 2, 8, '330.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(72, 3, 8, '330.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(73, 4, 8, '330.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(74, 5, 8, '310.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(75, 6, 8, '340.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(76, 7, 8, '310.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(77, 8, 8, '310.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(78, 9, 8, '310.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(79, 10, 8, '310.00', 1, 0, '', '2026-01-05 20:04:51', 1),
(80, 11, 8, '340.00', 0, 0, '', '2026-01-05 20:04:51', 1),
(81, 2, 9, '220.00', 1, 1, 'MENSUALIDAD A 200 SOLES', '2026-01-06 16:46:28', 1),
(82, 3, 9, '220.00', 1, 1, '', '2026-01-06 16:46:28', 1),
(83, 4, 9, '220.00', 1, 1, '', '2026-01-06 16:46:28', 1),
(84, 5, 9, '200.00', 1, 0, '', '2026-01-06 16:46:28', 1),
(85, 6, 9, '230.00', 1, 0, '', '2026-01-06 16:46:28', 1),
(86, 7, 9, '200.00', 1, 0, '', '2026-01-06 16:46:28', 1),
(87, 8, 9, '200.00', 1, 0, '', '2026-01-06 16:46:28', 1),
(88, 9, 9, '200.00', 1, 0, '', '2026-01-06 16:46:28', 1),
(89, 10, 9, '200.00', 1, 0, '', '2026-01-06 16:46:28', 1),
(90, 11, 9, '230.00', 0, 0, '', '2026-01-06 16:46:28', 1),
(91, 2, 10, '340.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(92, 3, 10, '340.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(93, 4, 10, '340.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(94, 5, 10, '320.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(95, 6, 10, '350.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(96, 7, 10, '320.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(97, 8, 10, '320.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(98, 9, 10, '320.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(99, 10, 10, '320.00', 1, 0, '', '2026-01-06 16:53:17', 1),
(100, 11, 10, '350.00', 0, 0, '', '2026-01-06 16:53:17', 1),
(101, 2, 11, '220.00', 1, 0, '', '2026-01-06 16:57:03', 1),
(102, 3, 11, '320.00', 1, 0, 'CANCELO 20 SOLES', '2026-01-06 16:57:03', 1),
(103, 4, 11, '320.00', 1, 0, 'CANCELO 20 SOLES', '2026-01-06 16:57:03', 1),
(104, 5, 11, '320.00', 1, 0, 'CANCELO 20 SOLES', '2026-01-06 16:57:03', 1),
(105, 6, 11, '350.00', 1, 0, '', '2026-01-06 16:57:03', 1),
(106, 7, 11, '320.00', 1, 0, '', '2026-01-06 16:57:03', 1),
(107, 8, 11, '320.00', 1, 0, '', '2026-01-06 16:57:03', 1),
(108, 9, 11, '320.00', 1, 0, '', '2026-01-06 16:57:03', 1),
(109, 10, 11, '320.00', 0, 0, '', '2026-01-06 16:57:03', 1),
(110, 11, 11, '350.00', 0, 0, '', '2026-01-06 16:57:03', 1),
(111, 2, 12, '320.00', 1, 0, 'DSCTO. REFERIDOS X2 -20 SOLES', '2026-01-06 17:03:09', 1),
(112, 3, 12, '320.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(113, 4, 12, '320.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(114, 5, 12, '300.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(115, 6, 12, '330.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(116, 7, 12, '300.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(117, 8, 12, '300.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(118, 9, 12, '300.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(119, 10, 12, '300.00', 1, 0, '', '2026-01-06 17:03:09', 1),
(120, 11, 12, '330.00', 0, 0, '', '2026-01-06 17:03:09', 1),
(121, 2, 13, '340.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(122, 3, 13, '340.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(123, 4, 13, '340.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(124, 5, 13, '320.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(125, 6, 13, '350.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(126, 7, 13, '320.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(127, 8, 13, '320.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(128, 9, 13, '320.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(129, 10, 13, '320.00', 1, 0, '', '2026-01-06 17:04:44', 1),
(130, 11, 13, '350.00', 0, 0, '', '2026-01-06 17:04:44', 1),
(131, 2, 14, '380.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(132, 3, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(133, 4, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(134, 5, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(135, 6, 14, '350.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(136, 7, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(137, 8, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(138, 9, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(139, 10, 14, '320.00', 1, 0, '', '2026-01-06 17:08:53', 1),
(140, 11, 14, '350.00', 0, 0, '', '2026-01-06 17:08:53', 1),
(141, 2, 15, '340.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(142, 3, 15, '340.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(143, 4, 15, '340.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(144, 5, 15, '320.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(145, 6, 15, '350.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(146, 7, 15, '320.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(147, 8, 15, '320.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(148, 9, 15, '320.00', 1, 0, '', '2026-01-06 17:24:33', 1),
(149, 10, 15, '320.00', 0, 0, '', '2026-01-06 17:24:33', 1),
(150, 11, 15, '350.00', 0, 0, '', '2026-01-06 17:24:33', 1),
(151, 2, 16, '320.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(152, 3, 16, '320.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(153, 4, 16, '320.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(154, 5, 16, '320.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(155, 6, 16, '330.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(156, 7, 16, '300.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(157, 8, 16, '300.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(158, 9, 16, '300.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(159, 10, 16, '300.00', 1, 0, '', '2026-01-07 14:39:06', 1),
(160, 11, 16, '330.00', 0, 0, '', '2026-01-07 14:39:06', 1),
(161, 2, 17, '340.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(162, 3, 17, '340.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(163, 4, 17, '340.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(164, 5, 17, '320.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(165, 6, 17, '350.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(166, 7, 17, '320.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(167, 8, 17, '320.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(168, 9, 17, '320.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(169, 10, 17, '320.00', 1, 0, '', '2026-01-07 15:10:34', 1),
(170, 11, 17, '350.00', 0, 0, '', '2026-01-07 15:10:34', 1),
(171, 2, 18, '340.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(172, 3, 18, '340.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(173, 4, 18, '340.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(174, 5, 18, '320.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(175, 6, 18, '350.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(176, 7, 18, '320.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(177, 8, 18, '320.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(178, 9, 18, '320.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(179, 10, 18, '320.00', 1, 0, '', '2026-01-13 14:29:48', 1),
(180, 11, 18, '350.00', 0, 0, '', '2026-01-13 14:29:48', 1),
(181, 2, 19, '340.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(182, 3, 19, '340.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(183, 4, 19, '340.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(184, 5, 19, '320.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(185, 6, 19, '350.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(186, 7, 19, '320.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(187, 8, 19, '320.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(188, 9, 19, '320.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(189, 10, 19, '320.00', 1, 0, '', '2026-01-14 14:40:30', 1),
(190, 11, 19, '350.00', 0, 0, '', '2026-01-14 14:40:30', 1),
(191, 2, 20, '310.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(192, 3, 20, '310.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(193, 4, 20, '310.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(194, 5, 20, '310.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(195, 6, 20, '320.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(196, 7, 20, '290.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(197, 8, 20, '290.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(198, 9, 20, '290.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(199, 10, 20, '290.00', 1, 0, '', '2026-01-15 14:47:22', 1),
(200, 11, 20, '320.00', 0, 0, '', '2026-01-15 14:47:22', 1),
(201, 2, 21, '310.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(202, 3, 21, '310.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(203, 4, 21, '310.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(204, 5, 21, '310.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(205, 6, 21, '320.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(206, 7, 21, '290.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(207, 8, 21, '290.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(208, 9, 21, '290.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(209, 10, 21, '290.00', 1, 0, '', '2026-01-22 14:00:53', 1),
(210, 11, 21, '320.00', 0, 0, '', '2026-01-22 14:00:53', 1),
(211, 2, 22, '310.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(212, 3, 22, '310.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(213, 4, 22, '310.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(214, 5, 22, '310.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(215, 6, 22, '320.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(216, 7, 22, '290.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(217, 8, 22, '290.00', 1, 1, '', '2026-01-22 14:07:46', 1),
(218, 9, 22, '290.00', 1, 0, '', '2026-01-22 14:07:46', 1),
(219, 10, 22, '290.00', 1, 0, '', '2026-01-22 14:07:46', 1),
(220, 11, 22, '320.00', 0, 0, '', '2026-01-22 14:07:46', 1),
(221, 2, 23, '290.00', 1, 0, 'PAGO APARTE RECIBO N 000024', '2026-01-22 14:53:30', 1),
(222, 3, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(223, 4, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(224, 5, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(225, 6, 23, '320.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(226, 7, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(227, 8, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(228, 9, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(229, 10, 23, '290.00', 1, 0, '', '2026-01-22 14:53:30', 1),
(230, 11, 23, '320.00', 0, 0, '', '2026-01-22 14:53:30', 1),
(231, 2, 24, '310.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(232, 3, 24, '310.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(233, 4, 24, '310.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(234, 5, 24, '310.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(235, 6, 24, '320.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(236, 7, 24, '290.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(237, 8, 24, '290.00', 1, 0, '', '2026-01-22 16:43:51', 1),
(238, 9, 24, '290.00', 0, 0, '', '2026-01-22 16:43:51', 1),
(239, 10, 24, '290.00', 0, 0, '', '2026-01-22 16:43:51', 1),
(240, 11, 24, '320.00', 0, 0, '', '2026-01-22 16:43:51', 1),
(241, 2, 25, '288.00', 1, 1, 'PAGO ANUALMENTE', '2026-01-22 17:28:50', 1),
(242, 3, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(243, 4, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(244, 5, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(245, 6, 25, '318.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(246, 7, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(247, 8, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(248, 9, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(249, 10, 25, '288.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(250, 11, 25, '318.00', 1, 1, '', '2026-01-22 17:28:50', 1),
(251, 2, 26, '340.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(252, 3, 26, '340.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(253, 4, 26, '340.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(254, 5, 26, '320.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(255, 6, 26, '350.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(256, 7, 26, '320.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(257, 8, 26, '320.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(258, 9, 26, '320.00', 1, 0, '', '2026-01-28 16:33:42', 1),
(259, 10, 26, '320.00', 0, 0, '', '2026-01-28 16:33:42', 1),
(260, 11, 26, '350.00', 0, 0, '', '2026-01-28 16:33:42', 1),
(261, 2, 27, '290.00', 1, 0, 'PAGO APARTE RECIBO N 000066', '2026-01-29 13:38:32', 1),
(262, 3, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(263, 4, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(264, 5, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(265, 6, 27, '320.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(266, 7, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(267, 8, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(268, 9, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(269, 10, 27, '290.00', 1, 0, '', '2026-01-29 13:38:32', 1),
(270, 11, 27, '320.00', 0, 0, '', '2026-01-29 13:38:32', 1),
(271, 2, 28, '340.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(272, 3, 28, '340.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(273, 4, 28, '340.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(274, 5, 28, '320.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(275, 6, 28, '350.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(276, 7, 28, '320.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(277, 8, 28, '320.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(278, 9, 28, '320.00', 1, 0, '', '2026-01-29 13:43:48', 1),
(279, 10, 28, '320.00', 0, 0, '', '2026-01-29 13:43:48', 1),
(280, 11, 28, '350.00', 0, 0, '', '2026-01-29 13:43:48', 1),
(281, 2, 29, '340.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(282, 3, 29, '340.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(283, 4, 29, '340.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(284, 5, 29, '320.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(285, 6, 29, '350.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(286, 7, 29, '320.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(287, 8, 29, '320.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(288, 9, 29, '320.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(289, 10, 29, '320.00', 1, 0, '', '2026-01-30 15:10:27', 1),
(290, 11, 29, '350.00', 0, 0, '', '2026-01-30 15:10:27', 1),
(291, 2, 30, '380.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(292, 3, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(293, 4, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(294, 5, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(295, 6, 30, '350.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(296, 7, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(297, 8, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(298, 9, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(299, 10, 30, '320.00', 1, 0, '', '2026-01-31 17:35:00', 1),
(300, 11, 30, '350.00', 0, 0, '', '2026-01-31 17:35:00', 1),
(301, 2, 31, '340.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(302, 3, 31, '340.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(303, 4, 31, '340.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(304, 5, 31, '320.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(305, 6, 31, '350.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(306, 7, 31, '320.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(307, 8, 31, '320.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(308, 9, 31, '320.00', 1, 0, '', '2026-01-31 17:44:10', 1),
(309, 10, 31, '320.00', 0, 0, '', '2026-01-31 17:44:10', 1),
(310, 11, 31, '350.00', 0, 0, '', '2026-01-31 17:44:10', 1),
(311, 2, 32, '380.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(312, 3, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(313, 4, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(314, 5, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(315, 6, 32, '350.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(316, 7, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(317, 8, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(318, 9, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(319, 10, 32, '320.00', 1, 0, '', '2026-01-31 18:15:29', 1),
(320, 11, 32, '350.00', 0, 0, '', '2026-01-31 18:15:29', 1),
(321, 2, 33, '340.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(322, 3, 33, '340.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(323, 4, 33, '340.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(324, 5, 33, '320.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(325, 6, 33, '350.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(326, 7, 33, '320.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(327, 8, 33, '320.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(328, 9, 33, '320.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(329, 10, 33, '320.00', 1, 0, '', '2026-02-02 16:13:15', 1),
(330, 11, 33, '350.00', 0, 0, '', '2026-02-02 16:13:15', 1),
(331, 2, 34, '310.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(332, 3, 34, '310.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(333, 4, 34, '310.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(334, 5, 34, '310.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(335, 6, 34, '320.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(336, 7, 34, '290.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(337, 8, 34, '290.00', 1, 1, '', '2026-02-04 02:14:59', 1),
(338, 9, 34, '290.00', 1, 0, '', '2026-02-04 02:14:59', 1),
(339, 10, 34, '290.00', 0, 0, '', '2026-02-04 02:14:59', 1),
(340, 11, 34, '320.00', 0, 0, '', '2026-02-04 02:14:59', 1),
(341, 2, 35, '340.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(342, 3, 35, '340.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(343, 4, 35, '340.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(344, 5, 35, '320.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(345, 6, 35, '350.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(346, 7, 35, '320.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(347, 8, 35, '320.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(348, 9, 35, '320.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(349, 10, 35, '320.00', 1, 0, '', '2026-02-05 17:03:36', 1),
(350, 11, 35, '350.00', 0, 0, '', '2026-02-05 17:03:36', 1),
(351, 2, 36, '340.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(352, 3, 36, '340.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(353, 4, 36, '340.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(354, 5, 36, '320.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(355, 6, 36, '350.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(356, 7, 36, '320.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(357, 8, 36, '320.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(358, 9, 36, '320.00', 1, 0, '', '2026-02-07 17:41:35', 1),
(359, 10, 36, '320.00', 0, 0, '', '2026-02-07 17:41:35', 1),
(360, 11, 36, '350.00', 0, 0, '', '2026-02-07 17:41:35', 1),
(361, 2, 37, '300.00', 1, 0, 'PAGO COPIAS APARTE BOLETA N° 000102', '2026-02-09 13:33:59', 1),
(362, 3, 37, '300.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(363, 4, 37, '300.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(364, 5, 37, '300.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(365, 6, 37, '330.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(366, 7, 37, '300.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(367, 8, 37, '300.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(368, 9, 37, '300.00', 1, 0, '', '2026-02-09 13:33:59', 1),
(369, 10, 37, '300.00', 0, 0, '', '2026-02-09 13:33:59', 1),
(370, 11, 37, '330.00', 0, 0, '', '2026-02-09 13:33:59', 1),
(371, 2, 38, '340.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(372, 3, 38, '340.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(373, 4, 38, '340.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(374, 5, 38, '320.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(375, 6, 38, '350.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(376, 7, 38, '320.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(377, 8, 38, '320.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(378, 9, 38, '320.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(379, 10, 38, '320.00', 1, 0, '', '2026-02-10 23:19:08', 1),
(380, 11, 38, '350.00', 0, 0, '', '2026-02-10 23:19:08', 1),
(381, 2, 39, '320.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(382, 3, 39, '320.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(383, 4, 39, '320.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(384, 5, 39, '320.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(385, 6, 39, '330.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(386, 7, 39, '300.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(387, 8, 39, '300.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(388, 9, 39, '300.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(389, 10, 39, '300.00', 1, 0, '', '2026-02-10 23:35:05', 1),
(390, 11, 39, '330.00', 0, 0, '', '2026-02-10 23:35:05', 1),
(391, 2, 40, '310.00', 1, 0, '', '2026-02-11 16:04:53', 1),
(392, 3, 40, '310.00', 1, 0, '', '2026-02-11 16:04:53', 1),
(393, 4, 40, '310.00', 1, 0, '', '2026-02-11 16:04:53', 1),
(394, 5, 40, '310.00', 1, 0, '', '2026-02-11 16:04:53', 1),
(395, 6, 40, '320.00', 1, 0, '', '2026-02-11 16:04:53', 1),
(396, 7, 40, '0.00', 1, 1, '290.00 - SE RETIRA EN AGOSTO', '2026-02-11 16:04:53', 1),
(397, 8, 40, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-02-11 16:04:53', 1),
(398, 9, 40, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-02-11 16:04:53', 1),
(399, 10, 40, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-02-11 16:04:53', 1),
(400, 11, 40, '0.00', 1, 1, 'SE RETIRA EN AGOSTO', '2026-02-11 16:04:53', 1),
(401, 2, 41, '320.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(402, 3, 41, '320.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(403, 4, 41, '320.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(404, 5, 41, '320.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(405, 6, 41, '330.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(406, 7, 41, '300.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(407, 8, 41, '300.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(408, 9, 41, '300.00', 1, 0, '', '2026-02-11 20:10:39', 1),
(409, 10, 41, '300.00', 0, 0, '', '2026-02-11 20:10:39', 1),
(410, 11, 41, '330.00', 0, 0, '', '2026-02-11 20:10:39', 1),
(411, 2, 42, '340.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(412, 3, 42, '340.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(413, 4, 42, '340.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(414, 5, 42, '320.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(415, 6, 42, '350.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(416, 7, 42, '320.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(417, 8, 42, '320.00', 1, 1, '', '2026-02-17 23:39:18', 1),
(418, 9, 42, '320.00', 1, 0, '', '2026-02-17 23:39:18', 1),
(419, 10, 42, '320.00', 1, 0, '', '2026-02-17 23:39:18', 1),
(420, 11, 42, '350.00', 0, 0, '', '2026-02-17 23:39:18', 1),
(421, 2, 43, '230.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(422, 3, 43, '230.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(423, 4, 43, '230.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(424, 5, 43, '210.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(425, 6, 43, '240.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(426, 7, 43, '210.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(427, 8, 43, '210.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(428, 9, 43, '210.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(429, 10, 43, '210.00', 1, 0, '', '2026-02-17 23:41:57', 1),
(430, 11, 43, '240.00', 0, 0, '', '2026-02-17 23:41:57', 1),
(431, 2, 44, '280.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(432, 3, 44, '280.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(433, 4, 44, '280.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(434, 5, 44, '260.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(435, 6, 44, '290.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(436, 7, 44, '260.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(437, 8, 44, '260.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(438, 9, 44, '260.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(439, 10, 44, '260.00', 1, 0, '', '2026-02-17 23:58:18', 1),
(440, 11, 44, '290.00', 0, 0, '', '2026-02-17 23:58:18', 1),
(441, 2, 45, '320.00', 1, 0, 'PAPA - 932 584 661', '2026-02-18 00:03:09', 1),
(442, 3, 45, '320.00', 1, 0, '', '2026-02-18 00:03:09', 1),
(443, 4, 45, '320.00', 1, 0, '', '2026-02-18 00:03:09', 1),
(444, 5, 45, '320.00', 1, 0, '', '2026-02-18 00:03:09', 1),
(445, 6, 45, '330.00', 1, 0, '', '2026-02-18 00:03:09', 1),
(446, 7, 45, '300.00', 1, 0, '', '2026-02-18 00:03:09', 1),
(447, 8, 45, '300.00', 1, 0, '', '2026-02-18 00:03:09', 1),
(448, 9, 45, '300.00', 0, 0, '', '2026-02-18 00:03:09', 1),
(449, 10, 45, '300.00', 0, 0, '', '2026-02-18 00:03:09', 1),
(450, 11, 45, '330.00', 0, 0, '', '2026-02-18 00:03:09', 1),
(451, 2, 46, '300.00', 1, 0, 'PAGO APARTE RECIBO N 000063', '2026-02-19 19:56:47', 1),
(452, 3, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(453, 4, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(454, 5, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(455, 6, 46, '330.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(456, 7, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(457, 8, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(458, 9, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(459, 10, 46, '300.00', 1, 0, '', '2026-02-19 19:56:47', 1),
(460, 11, 46, '330.00', 0, 0, '', '2026-02-19 19:56:47', 1),
(461, 2, 47, '270.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(462, 3, 47, '270.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(463, 4, 47, '270.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(464, 5, 47, '250.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(465, 6, 47, '280.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(466, 7, 47, '250.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(467, 8, 47, '250.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(468, 9, 47, '250.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(469, 10, 47, '250.00', 1, 0, '', '2026-02-23 13:27:04', 1),
(470, 11, 47, '280.00', 0, 0, '', '2026-02-23 13:27:04', 1),
(471, 2, 48, '270.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(472, 3, 48, '270.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(473, 4, 48, '270.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(474, 5, 48, '250.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(475, 6, 48, '280.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(476, 7, 48, '250.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(477, 8, 48, '250.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(478, 9, 48, '250.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(479, 10, 48, '250.00', 1, 0, '', '2026-02-23 13:31:56', 1),
(480, 11, 48, '280.00', 0, 0, '', '2026-02-23 13:31:56', 1),
(481, 2, 49, '220.00', 1, 1, 'MENSUALIDAD A 200 SOLES', '2026-02-23 16:48:44', 1),
(482, 3, 49, '220.00', 1, 1, '', '2026-02-23 16:48:44', 1),
(483, 4, 49, '220.00', 1, 1, '', '2026-02-23 16:48:44', 1),
(484, 5, 49, '220.00', 1, 0, '', '2026-02-23 16:48:44', 1),
(485, 6, 49, '230.00', 1, 0, '', '2026-02-23 16:48:44', 1),
(486, 7, 49, '200.00', 1, 0, '', '2026-02-23 16:48:44', 1),
(487, 8, 49, '200.00', 1, 0, '', '2026-02-23 16:48:44', 1),
(488, 9, 49, '200.00', 1, 0, '', '2026-02-23 16:48:44', 1),
(489, 10, 49, '200.00', 1, 0, '', '2026-02-23 16:48:44', 1),
(490, 11, 49, '230.00', 0, 0, '', '2026-02-23 16:48:44', 1),
(491, 2, 50, '310.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(492, 3, 50, '310.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(493, 4, 50, '310.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(494, 5, 50, '310.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(495, 6, 50, '320.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(496, 7, 50, '290.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(497, 8, 50, '290.00', 1, 1, '', '2026-02-23 16:56:29', 1),
(498, 9, 50, '290.00', 1, 0, '', '2026-02-23 16:56:29', 1),
(499, 10, 50, '290.00', 0, 0, '', '2026-02-23 16:56:29', 1),
(500, 11, 50, '320.00', 0, 0, '', '2026-02-23 16:56:29', 1),
(501, 2, 51, '310.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(502, 3, 51, '310.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(503, 4, 51, '310.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(504, 5, 51, '310.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(505, 6, 51, '320.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(506, 7, 51, '290.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(507, 8, 51, '290.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(508, 9, 51, '290.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(509, 10, 51, '290.00', 1, 0, '', '2026-02-23 19:53:20', 1),
(510, 11, 51, '320.00', 0, 0, '', '2026-02-23 19:53:20', 1),
(511, 2, 52, '310.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(512, 3, 52, '310.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(513, 4, 52, '310.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(514, 5, 52, '310.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(515, 6, 52, '320.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(516, 7, 52, '290.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(517, 8, 52, '290.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(518, 9, 52, '290.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(519, 10, 52, '290.00', 1, 0, '', '2026-02-23 20:01:20', 1),
(520, 11, 52, '320.00', 0, 0, '', '2026-02-23 20:01:20', 1),
(521, 2, 53, '340.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(522, 3, 53, '340.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(523, 4, 53, '340.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(524, 5, 53, '320.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(525, 6, 53, '350.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(526, 7, 53, '320.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(527, 8, 53, '320.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(528, 9, 53, '320.00', 1, 0, '', '2026-02-24 02:09:02', 1),
(529, 10, 53, '320.00', 0, 0, '', '2026-02-24 02:09:02', 1),
(530, 11, 53, '350.00', 0, 0, '', '2026-02-24 02:09:02', 1),
(531, 2, 54, '370.00', 1, 0, 'DSCTO. - 10 SOLES HERMANOS', '2026-02-24 17:53:55', 1),
(532, 3, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(533, 4, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(534, 5, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(535, 6, 54, '340.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(536, 7, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(537, 8, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(538, 9, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(539, 10, 54, '310.00', 1, 0, '', '2026-02-24 17:53:55', 1),
(540, 11, 54, '340.00', 0, 0, '', '2026-02-24 17:53:55', 1),
(541, 2, 55, '380.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(542, 3, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(543, 4, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(544, 5, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(545, 6, 55, '350.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(546, 7, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(547, 8, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(548, 9, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(549, 10, 55, '320.00', 1, 0, '', '2026-02-24 17:57:14', 1),
(550, 11, 55, '350.00', 0, 0, '', '2026-02-24 17:57:14', 1),
(551, 2, 56, '330.00', 1, 1, 'DSCTO. HERMANOS -10', '2026-02-24 18:42:53', 1),
(552, 3, 56, '330.00', 1, 1, '', '2026-02-24 18:42:53', 1),
(553, 4, 56, '330.00', 1, 1, '', '2026-02-24 18:42:53', 1),
(554, 5, 56, '310.00', 1, 0, '', '2026-02-24 18:42:53', 1),
(555, 6, 56, '340.00', 1, 0, '', '2026-02-24 18:42:53', 1),
(556, 7, 56, '310.00', 1, 0, '', '2026-02-24 18:42:53', 1),
(557, 8, 56, '310.00', 1, 0, '', '2026-02-24 18:42:53', 1),
(558, 9, 56, '310.00', 1, 0, '', '2026-02-24 18:42:53', 1),
(559, 10, 56, '310.00', 1, 0, '', '2026-02-24 18:42:53', 1),
(560, 11, 56, '340.00', 0, 0, '', '2026-02-24 18:42:53', 1),
(561, 2, 57, '320.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(562, 3, 57, '320.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(563, 4, 57, '320.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(564, 5, 57, '320.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(565, 6, 57, '330.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(566, 7, 57, '300.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(567, 8, 57, '300.00', 1, 0, '', '2026-02-25 17:34:53', 1),
(568, 9, 57, '300.00', 0, 0, '', '2026-02-25 17:34:53', 1),
(569, 10, 57, '300.00', 0, 0, '', '2026-02-25 17:34:53', 1),
(570, 11, 57, '330.00', 0, 0, '', '2026-02-25 17:34:53', 1),
(571, 2, 58, '340.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(572, 3, 58, '340.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(573, 4, 58, '340.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(574, 5, 58, '320.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(575, 6, 58, '350.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(576, 7, 58, '320.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(577, 8, 58, '320.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(578, 9, 58, '320.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(579, 10, 58, '320.00', 1, 0, '', '2026-02-25 18:00:46', 1),
(580, 11, 58, '350.00', 0, 0, '', '2026-02-25 18:00:46', 1),
(581, 2, 59, '310.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(582, 3, 59, '310.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(583, 4, 59, '310.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(584, 5, 59, '310.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(585, 6, 59, '320.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(586, 7, 59, '290.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(587, 8, 59, '290.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(588, 9, 59, '290.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(589, 10, 59, '290.00', 1, 0, '', '2026-02-25 21:43:37', 1),
(590, 11, 59, '320.00', 0, 0, '', '2026-02-25 21:43:37', 1),
(591, 2, 60, '340.00', 1, 0, '', '2026-02-25 22:01:11', 1),
(592, 3, 60, '340.00', 1, 0, '', '2026-02-25 22:01:11', 1),
(593, 4, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(594, 5, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(595, 6, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(596, 7, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(597, 8, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(598, 9, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(599, 10, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(600, 11, 60, '0.00', 1, 1, 'SE RETIRO', '2026-02-25 22:01:11', 1),
(601, 2, 61, '310.00', 1, 0, '', '2026-02-26 19:30:49', 1),
(602, 3, 61, '310.00', 1, 0, '', '2026-02-26 19:30:49', 1),
(603, 4, 61, '310.00', 1, 0, '', '2026-02-26 19:30:49', 1),
(604, 5, 61, '310.00', 1, 0, '', '2026-02-26 19:30:49', 1),
(605, 6, 61, '320.00', 0, 0, '', '2026-02-26 19:30:49', 1),
(606, 7, 61, '290.00', 0, 0, '', '2026-02-26 19:30:49', 1),
(607, 8, 61, '290.00', 0, 0, '', '2026-02-26 19:30:49', 1),
(608, 9, 61, '290.00', 0, 0, '', '2026-02-26 19:30:49', 1),
(609, 10, 61, '290.00', 0, 0, '', '2026-02-26 19:30:49', 1),
(610, 11, 61, '320.00', 0, 0, '', '2026-02-26 19:30:49', 1),
(611, 2, 62, '320.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(612, 3, 62, '320.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(613, 4, 62, '320.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(614, 5, 62, '320.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(615, 6, 62, '330.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(616, 7, 62, '300.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(617, 8, 62, '300.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(618, 9, 62, '300.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(619, 10, 62, '300.00', 1, 0, '', '2026-02-26 22:21:10', 1),
(620, 11, 62, '330.00', 0, 0, '', '2026-02-26 22:21:10', 1),
(621, 2, 63, '290.00', 1, 0, 'PAGO COPIAS APARTE BOLETA N° 000192', '2026-02-27 19:19:07', 1),
(622, 3, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(623, 4, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(624, 5, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(625, 6, 63, '320.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(626, 7, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(627, 8, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(628, 9, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(629, 10, 63, '290.00', 1, 0, '', '2026-02-27 19:19:07', 1),
(630, 11, 63, '320.00', 0, 0, '', '2026-02-27 19:19:07', 1),
(631, 2, 64, '330.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(632, 3, 64, '330.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(633, 4, 64, '330.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(634, 5, 64, '310.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(635, 6, 64, '340.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(636, 7, 64, '310.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(637, 8, 64, '310.00', 1, 1, '', '2026-02-27 19:31:36', 1),
(638, 9, 64, '310.00', 1, 0, '', '2026-02-27 19:31:36', 1),
(639, 10, 64, '310.00', 0, 0, '', '2026-02-27 19:31:36', 1),
(640, 11, 64, '340.00', 0, 0, '', '2026-02-27 19:31:36', 1),
(641, 2, 65, '330.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(642, 3, 65, '330.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(643, 4, 65, '330.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(644, 5, 65, '310.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(645, 6, 65, '340.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(646, 7, 65, '310.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(647, 8, 65, '310.00', 1, 1, '', '2026-02-27 19:33:01', 1),
(648, 9, 65, '310.00', 1, 0, '', '2026-02-27 19:33:01', 1),
(649, 10, 65, '310.00', 0, 0, '', '2026-02-27 19:33:01', 1),
(650, 11, 65, '340.00', 0, 0, '', '2026-02-27 19:33:01', 1),
(651, 2, 66, '310.00', 0, 0, 'RETIRADO', '2026-03-02 13:59:29', 1),
(652, 3, 66, '310.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(653, 4, 66, '310.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(654, 5, 66, '310.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(655, 6, 66, '320.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(656, 7, 66, '290.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(657, 8, 66, '290.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(658, 9, 66, '290.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(659, 10, 66, '290.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(660, 11, 66, '320.00', 0, 0, '', '2026-03-02 13:59:29', 1),
(661, 2, 67, '340.00', 0, 0, 'RETIRADO', '2026-03-02 14:01:21', 1),
(662, 3, 67, '340.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(663, 4, 67, '340.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(664, 5, 67, '320.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(665, 6, 67, '350.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(666, 7, 67, '320.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(667, 8, 67, '320.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(668, 9, 67, '320.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(669, 10, 67, '320.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(670, 11, 67, '350.00', 0, 0, '', '2026-03-02 14:01:21', 1),
(671, 2, 68, '310.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(672, 3, 68, '310.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(673, 4, 68, '310.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(674, 5, 68, '310.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(675, 6, 68, '320.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(676, 7, 68, '290.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(677, 8, 68, '290.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(678, 9, 68, '290.00', 1, 0, '', '2026-03-03 15:36:42', 1),
(679, 10, 68, '290.00', 0, 0, '', '2026-03-03 15:36:42', 1),
(680, 11, 68, '320.00', 0, 0, '', '2026-03-03 15:36:42', 1),
(681, 2, 69, '340.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(682, 3, 69, '340.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(683, 4, 69, '340.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(684, 5, 69, '320.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(685, 6, 69, '350.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(686, 7, 69, '320.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(687, 8, 69, '320.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(688, 9, 69, '320.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(689, 10, 69, '320.00', 1, 0, '', '2026-03-03 16:32:42', 1),
(690, 11, 69, '350.00', 0, 0, '', '2026-03-03 16:32:42', 1),
(691, 2, 70, '320.00', 1, 1, '', '2026-03-05 16:31:48', 1),
(692, 3, 70, '320.00', 1, 1, '', '2026-03-05 16:31:48', 1),
(693, 4, 70, '320.00', 1, 0, '', '2026-03-05 16:31:48', 1),
(694, 5, 70, '320.00', 1, 0, '', '2026-03-05 16:31:48', 1),
(695, 6, 70, '330.00', 1, 0, '', '2026-03-05 16:31:48', 1),
(696, 7, 70, '300.00', 1, 0, '', '2026-03-05 16:31:48', 1),
(697, 8, 70, '300.00', 1, 0, '', '2026-03-05 16:31:48', 1),
(698, 9, 70, '300.00', 1, 0, '', '2026-03-05 16:31:48', 1),
(699, 10, 70, '300.00', 0, 0, '', '2026-03-05 16:31:48', 1),
(700, 11, 70, '330.00', 0, 0, '', '2026-03-05 16:31:48', 1),
(701, 2, 71, '340.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(702, 3, 71, '340.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(703, 4, 71, '340.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(704, 5, 71, '320.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(705, 6, 71, '350.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(706, 7, 71, '320.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(707, 8, 71, '320.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(708, 9, 71, '320.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(709, 10, 71, '320.00', 1, 0, '', '2026-03-05 22:41:51', 1),
(710, 11, 71, '350.00', 0, 0, '', '2026-03-05 22:41:51', 1),
(711, 2, 72, '220.00', 1, 0, 'DESCUENTOS OTROS', '2026-03-06 12:39:48', 1),
(712, 3, 72, '220.00', 1, 0, '', '2026-03-06 12:39:48', 1),
(713, 4, 72, '220.00', 1, 0, '', '2026-03-06 12:39:48', 1),
(714, 5, 72, '220.00', 1, 0, '', '2026-03-06 12:39:48', 1),
(715, 6, 72, '230.00', 1, 0, '', '2026-03-06 12:39:48', 1),
(716, 7, 72, '200.00', 1, 0, '', '2026-03-06 12:39:48', 1),
(717, 8, 72, '200.00', 1, 0, 'SE RETIRA SEPTIEMBRE', '2026-03-06 12:39:48', 1),
(718, 9, 72, '0.00', 1, 1, '200.00', '2026-03-06 12:39:48', 1),
(719, 10, 72, '0.00', 1, 1, '200.00', '2026-03-06 12:39:48', 1),
(720, 11, 72, '0.00', 1, 1, '230.00', '2026-03-06 12:39:48', 1),
(721, 2, 73, '170.00', 1, 1, 'DESCUENTO OTROS', '2026-03-06 17:07:36', 1),
(722, 3, 73, '170.00', 1, 1, '', '2026-03-06 17:07:36', 1),
(723, 4, 73, '170.00', 1, 1, '', '2026-03-06 17:07:36', 1),
(724, 5, 73, '150.00', 1, 0, '', '2026-03-06 17:07:36', 1),
(725, 6, 73, '180.00', 1, 0, '', '2026-03-06 17:07:36', 1),
(726, 7, 73, '150.00', 1, 0, '', '2026-03-06 17:07:36', 1),
(727, 8, 73, '150.00', 1, 0, '', '2026-03-06 17:07:36', 1),
(728, 9, 73, '150.00', 1, 0, '', '2026-03-06 17:07:36', 1),
(729, 10, 73, '150.00', 1, 0, '', '2026-03-06 17:07:36', 1),
(730, 11, 73, '180.00', 0, 0, '', '2026-03-06 17:07:36', 1),
(731, 2, 74, '170.00', 1, 1, 'DESCUENTO OTROS', '2026-03-06 17:10:08', 1),
(732, 3, 74, '170.00', 1, 1, '', '2026-03-06 17:10:08', 1),
(733, 4, 74, '170.00', 1, 1, '', '2026-03-06 17:10:08', 1),
(734, 5, 74, '150.00', 1, 0, '', '2026-03-06 17:10:08', 1),
(735, 6, 74, '180.00', 1, 0, '', '2026-03-06 17:10:08', 1),
(736, 7, 74, '150.00', 1, 0, '', '2026-03-06 17:10:08', 1),
(737, 8, 74, '150.00', 1, 0, '', '2026-03-06 17:10:08', 1),
(738, 9, 74, '150.00', 1, 0, '', '2026-03-06 17:10:08', 1),
(739, 10, 74, '150.00', 1, 0, '', '2026-03-06 17:10:08', 1),
(740, 11, 74, '180.00', 0, 0, '', '2026-03-06 17:10:08', 1),
(741, 2, 75, '340.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(742, 3, 75, '340.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(743, 4, 75, '340.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(744, 5, 75, '320.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(745, 6, 75, '350.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(746, 7, 75, '320.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(747, 8, 75, '320.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(748, 9, 75, '320.00', 1, 0, '', '2026-03-06 17:35:05', 1),
(749, 10, 75, '320.00', 0, 0, '', '2026-03-06 17:35:05', 1),
(750, 11, 75, '350.00', 0, 0, '', '2026-03-06 17:35:05', 1),
(751, 2, 76, '270.00', 1, 1, 'DSCTO. OTROS -70 SOLES', '2026-03-06 18:11:10', 1),
(752, 3, 76, '270.00', 1, 1, '', '2026-03-06 18:11:10', 1),
(753, 4, 76, '270.00', 1, 1, '', '2026-03-06 18:11:10', 1),
(754, 5, 76, '250.00', 1, 0, '', '2026-03-06 18:11:10', 1),
(755, 6, 76, '280.00', 1, 0, '', '2026-03-06 18:11:10', 1),
(756, 7, 76, '250.00', 1, 0, '', '2026-03-06 18:11:10', 1),
(757, 8, 76, '250.00', 1, 0, '', '2026-03-06 18:11:10', 1),
(758, 9, 76, '250.00', 1, 0, '', '2026-03-06 18:11:10', 1),
(759, 10, 76, '250.00', 1, 0, '', '2026-03-06 18:11:10', 1),
(760, 11, 76, '280.00', 0, 0, '', '2026-03-06 18:11:10', 1),
(761, 2, 77, '320.00', 1, 1, '', '2026-03-06 18:14:28', 1),
(762, 3, 77, '320.00', 1, 1, '', '2026-03-06 18:14:28', 1),
(763, 4, 77, '320.00', 1, 1, '', '2026-03-06 18:14:28', 1),
(764, 5, 77, '320.00', 1, 0, '', '2026-03-06 18:14:28', 1),
(765, 6, 77, '330.00', 1, 0, '', '2026-03-06 18:14:28', 1),
(766, 7, 77, '300.00', 1, 0, '', '2026-03-06 18:14:28', 1),
(767, 8, 77, '300.00', 1, 0, '', '2026-03-06 18:14:28', 1),
(768, 9, 77, '300.00', 1, 0, '', '2026-03-06 18:14:28', 1),
(769, 10, 77, '300.00', 1, 0, '', '2026-03-06 18:14:28', 1),
(770, 11, 77, '330.00', 0, 0, '', '2026-03-06 18:14:28', 1),
(771, 2, 78, '280.00', 1, 0, 'DSCTO. OTROS -40 SOLES', '2026-03-07 01:37:17', 1),
(772, 3, 78, '280.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(773, 4, 78, '280.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(774, 5, 78, '280.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(775, 6, 78, '290.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(776, 7, 78, '260.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(777, 8, 78, '260.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(778, 9, 78, '260.00', 1, 0, '', '2026-03-07 01:37:17', 1),
(779, 10, 78, '260.00', 0, 0, '', '2026-03-07 01:37:17', 1),
(780, 11, 78, '290.00', 0, 0, '', '2026-03-07 01:37:17', 1),
(781, 2, 79, '320.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(782, 3, 79, '320.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(783, 4, 79, '320.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(784, 5, 79, '320.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(785, 6, 79, '330.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(786, 7, 79, '300.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(787, 8, 79, '300.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(788, 9, 79, '300.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(789, 10, 79, '300.00', 1, 0, '', '2026-03-07 01:42:57', 1),
(790, 11, 79, '330.00', 0, 0, '', '2026-03-07 01:42:57', 1),
(791, 2, 80, '295.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(792, 3, 80, '295.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(793, 4, 80, '295.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(794, 5, 80, '275.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(795, 6, 80, '305.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(796, 7, 80, '275.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(797, 8, 80, '275.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(798, 9, 80, '275.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(799, 10, 80, '275.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(800, 11, 80, '305.00', 0, 0, '', '2026-03-10 12:51:59', 1),
(801, 2, 81, '295.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(802, 3, 81, '295.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(803, 4, 81, '295.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(804, 5, 81, '275.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(805, 6, 81, '305.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(806, 7, 81, '275.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(807, 8, 81, '275.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(808, 9, 81, '275.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(809, 10, 81, '275.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(810, 11, 81, '305.00', 0, 0, '', '2026-03-10 12:54:03', 1),
(811, 2, 82, '270.00', 1, 1, 'DSCTO. OTROS -70 SOLES', '2026-03-12 18:21:05', 1),
(812, 3, 82, '270.00', 1, 1, '', '2026-03-12 18:21:05', 1),
(813, 4, 82, '270.00', 1, 1, '', '2026-03-12 18:21:05', 1),
(814, 5, 82, '250.00', 1, 0, '', '2026-03-12 18:21:05', 1),
(815, 6, 82, '280.00', 1, 0, '', '2026-03-12 18:21:05', 1),
(816, 7, 82, '250.00', 1, 0, '', '2026-03-12 18:21:05', 1),
(817, 8, 82, '250.00', 1, 0, '', '2026-03-12 18:21:05', 1),
(818, 9, 82, '250.00', 1, 0, '', '2026-03-12 18:21:05', 1),
(819, 10, 82, '250.00', 1, 0, '', '2026-03-12 18:21:05', 1),
(820, 11, 82, '280.00', 0, 0, '', '2026-03-12 18:21:05', 1),
(821, 2, 83, '320.00', 1, 0, '', '2026-03-12 18:27:43', 1),
(822, 3, 83, '320.00', 1, 0, '', '2026-03-12 18:27:43', 1),
(823, 4, 83, '320.00', 1, 0, '', '2026-03-12 18:27:43', 1),
(824, 5, 83, '320.00', 1, 0, '', '2026-03-12 18:27:43', 1),
(825, 6, 83, '330.00', 1, 0, '', '2026-03-12 18:27:43', 1),
(826, 7, 83, '300.00', 1, 0, '', '2026-03-12 18:27:43', 1),
(827, 8, 83, '300.00', 0, 0, '', '2026-03-12 18:27:43', 1),
(828, 9, 83, '300.00', 0, 0, '', '2026-03-12 18:27:43', 1),
(829, 10, 83, '300.00', 0, 0, '', '2026-03-12 18:27:43', 1),
(830, 11, 83, '330.00', 0, 0, '', '2026-03-12 18:27:43', 1),
(831, 2, 84, '240.00', 1, 1, '', '2026-03-14 05:27:46', 1),
(832, 3, 84, '240.00', 1, 1, '', '2026-03-14 05:27:46', 1),
(833, 4, 84, '240.00', 1, 1, '', '2026-03-14 05:27:46', 1),
(834, 5, 84, '240.00', 1, 1, '', '2026-03-14 05:27:47', 1),
(835, 6, 84, '270.00', 1, 0, '', '2026-03-14 05:27:47', 1),
(836, 7, 84, '240.00', 1, 0, '', '2026-03-14 05:27:47', 1),
(837, 8, 84, '240.00', 1, 0, '', '2026-03-14 05:27:47', 1),
(838, 9, 84, '240.00', 1, 0, '', '2026-03-14 05:27:47', 1),
(839, 10, 84, '240.00', 0, 0, '', '2026-03-14 05:27:47', 1),
(840, 11, 84, '270.00', 0, 0, '', '2026-03-14 05:27:47', 1),
(841, 2, 85, '230.00', 1, 1, '', '2026-03-14 05:29:43', 1),
(842, 3, 85, '230.00', 1, 1, '', '2026-03-14 05:29:43', 1),
(843, 4, 85, '230.00', 1, 1, '', '2026-03-14 05:29:43', 1),
(844, 5, 85, '230.00', 1, 1, '', '2026-03-14 05:29:43', 1),
(845, 6, 85, '260.00', 1, 0, '', '2026-03-14 05:29:43', 1);
INSERT INTO `mensualidad_detalle` (`id`, `matricula_mes_id`, `id_matricula_detalle`, `monto`, `pagado`, `recibo`, `observaciones`, `fechacreado`, `estado`) VALUES
(846, 7, 85, '230.00', 1, 0, '', '2026-03-14 05:29:43', 1),
(847, 8, 85, '230.00', 1, 0, '', '2026-03-14 05:29:43', 1),
(848, 9, 85, '230.00', 1, 0, '', '2026-03-14 05:29:43', 1),
(849, 10, 85, '230.00', 0, 0, '', '2026-03-14 05:29:43', 1),
(850, 11, 85, '260.00', 0, 0, '', '2026-03-14 05:29:43', 1),
(851, 2, 86, '230.00', 1, 1, '', '2026-03-14 05:31:21', 1),
(852, 3, 86, '230.00', 1, 1, '', '2026-03-14 05:31:21', 1),
(853, 4, 86, '230.00', 1, 1, '', '2026-03-14 05:31:21', 1),
(854, 5, 86, '230.00', 1, 1, '', '2026-03-14 05:31:21', 1),
(855, 6, 86, '260.00', 1, 0, '', '2026-03-14 05:31:21', 1),
(856, 7, 86, '230.00', 1, 0, '', '2026-03-14 05:31:21', 1),
(857, 8, 86, '230.00', 1, 0, '', '2026-03-14 05:31:21', 1),
(858, 9, 86, '230.00', 1, 0, '', '2026-03-14 05:31:21', 1),
(859, 10, 86, '230.00', 0, 0, '', '2026-03-14 05:31:21', 1),
(860, 11, 86, '260.00', 0, 0, '', '2026-03-14 05:31:21', 1),
(861, 2, 87, '300.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(862, 3, 87, '300.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(863, 4, 87, '300.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(864, 5, 87, '300.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(865, 6, 87, '310.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(866, 7, 87, '280.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(867, 8, 87, '280.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(868, 9, 87, '280.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(869, 10, 87, '280.00', 1, 0, '', '2026-03-18 18:10:19', 1),
(870, 11, 87, '310.00', 0, 0, '', '2026-03-18 18:10:19', 1),
(871, 2, 88, '0.00', 1, 1, 'INICIA EN ABRIL', '2026-03-23 18:22:32', 1),
(872, 3, 88, '290.00', 1, 0, '', '2026-03-23 18:22:32', 1),
(873, 4, 88, '290.00', 1, 0, '', '2026-03-23 18:22:32', 1),
(874, 5, 88, '290.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(875, 6, 88, '320.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(876, 7, 88, '290.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(877, 8, 88, '290.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(878, 9, 88, '290.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(879, 10, 88, '290.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(880, 11, 88, '320.00', 0, 0, '', '2026-03-23 18:22:32', 1),
(881, 2, 89, '0.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(882, 3, 89, '290.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(883, 4, 89, '310.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(884, 5, 89, '310.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(885, 6, 89, '320.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(886, 7, 89, '290.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(887, 8, 89, '290.00', 1, 1, '', '2026-03-26 17:55:37', 1),
(888, 9, 89, '290.00', 1, 0, '', '2026-03-26 17:55:37', 1),
(889, 10, 89, '290.00', 1, 0, '', '2026-03-26 17:55:37', 1),
(890, 11, 89, '320.00', 0, 0, '', '2026-03-26 17:55:37', 1),
(891, 2, 90, '0.00', 1, 1, 'ANULADO', '2026-04-01 15:29:41', 1),
(892, 3, 90, '340.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(893, 4, 90, '340.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(894, 5, 90, '340.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(895, 6, 90, '550.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(896, 7, 90, '320.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(897, 8, 90, '320.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(898, 9, 90, '320.00', 1, 0, '', '2026-04-01 15:29:41', 1),
(899, 10, 90, '320.00', 0, 0, '', '2026-04-01 15:29:41', 1),
(900, 11, 90, '350.00', 0, 0, '', '2026-04-01 15:29:41', 1),
(901, 2, 91, '0.00', 1, 1, 'ANULADO - INICIA EN ABRIL', '2026-04-17 16:22:36', 1),
(902, 3, 91, '320.00', 1, 0, '', '2026-04-17 16:22:36', 1),
(903, 4, 91, '320.00', 1, 0, '', '2026-04-17 16:22:36', 1),
(904, 5, 91, '320.00', 1, 0, '', '2026-04-17 16:22:36', 1),
(905, 6, 91, '350.00', 0, 0, '', '2026-04-17 16:22:36', 1),
(906, 7, 91, '300.00', 0, 0, 'SE RETIRO - PERO PAGA HASTA JULIO', '2026-04-17 16:22:36', 1),
(907, 8, 91, '300.00', 0, 0, 'SE RETIRO', '2026-04-17 16:22:36', 1),
(908, 9, 91, '300.00', 0, 0, 'SE RETIRO', '2026-04-17 16:22:36', 1),
(909, 10, 91, '300.00', 0, 0, 'SE RETIRO', '2026-04-17 16:22:36', 1),
(910, 11, 91, '330.00', 0, 0, 'SE RETIRO', '2026-04-17 16:22:36', 1),
(911, 2, 92, '0.00', 1, 1, 'ANULADO - INGRESO ABRIL', '2026-04-17 17:13:47', 1),
(912, 3, 92, '0.00', 1, 1, '320.00 - SE RETIRO ABRIL', '2026-04-17 17:13:47', 1),
(913, 4, 92, '0.00', 1, 1, '320.00', '2026-04-17 17:13:47', 1),
(914, 5, 92, '0.00', 1, 1, '320.00', '2026-04-17 17:13:47', 1),
(915, 6, 92, '0.00', 1, 1, '350.00', '2026-04-17 17:13:47', 1),
(916, 7, 92, '0.00', 1, 1, '300.00', '2026-04-17 17:13:47', 1),
(917, 8, 92, '0.00', 1, 1, '300.00', '2026-04-17 17:13:47', 1),
(918, 9, 92, '0.00', 1, 1, '300.00', '2026-04-17 17:13:47', 1),
(919, 10, 92, '0.00', 1, 1, '300.00', '2026-04-17 17:13:47', 1),
(920, 11, 92, '0.00', 1, 1, '330.00', '2026-04-17 17:13:47', 1),
(921, 2, 93, '0.00', 1, 1, 'ANULADO - INGRESO EN ABRIL', '2026-05-04 17:09:44', 1),
(922, 3, 93, '200.00', 1, 1, '', '2026-05-04 17:09:44', 1),
(923, 4, 93, '290.00', 1, 1, '', '2026-05-04 17:09:44', 1),
(924, 5, 93, '290.00', 1, 1, '', '2026-05-04 17:09:44', 1),
(925, 6, 93, '320.00', 1, 1, '', '2026-05-04 17:09:44', 1),
(926, 7, 93, '290.00', 1, 1, '', '2026-05-04 17:09:44', 1),
(927, 8, 93, '290.00', 1, 1, '', '2026-05-04 17:09:44', 1),
(928, 9, 93, '290.00', 1, 0, '', '2026-05-04 17:09:44', 1),
(929, 10, 93, '290.00', 0, 0, '', '2026-05-04 17:09:44', 1),
(930, 11, 93, '320.00', 0, 0, '', '2026-05-04 17:09:44', 1),
(931, 2, 94, '0.00', 1, 1, 'ANULADO - INGRESO EN ABRIL', '2026-05-04 18:03:31', 1),
(932, 3, 94, '310.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(933, 4, 94, '310.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(934, 5, 94, '310.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(935, 6, 94, '340.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(936, 7, 94, '290.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(937, 8, 94, '290.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(938, 9, 94, '290.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(939, 10, 94, '290.00', 1, 0, '', '2026-05-04 18:03:31', 1),
(940, 11, 94, '320.00', 0, 0, '', '2026-05-04 18:03:31', 1),
(941, 2, 95, '0.00', 1, 1, 'ANULADO', '2026-05-21 18:32:43', 1),
(942, 3, 95, '0.00', 1, 1, 'ANULADO', '2026-05-21 18:32:43', 1),
(943, 4, 95, '0.00', 1, 1, 'ANULADO', '2026-05-21 18:32:43', 1),
(944, 5, 95, '340.00', 1, 0, '', '2026-05-21 18:32:43', 1),
(945, 6, 95, '370.00', 1, 0, '', '2026-05-21 18:32:43', 1),
(946, 7, 95, '340.00', 1, 0, '', '2026-05-21 18:32:43', 1),
(947, 8, 95, '320.00', 1, 0, '', '2026-05-21 18:32:43', 1),
(948, 9, 95, '320.00', 1, 0, '', '2026-05-21 18:32:43', 1),
(949, 10, 95, '320.00', 1, 0, '', '2026-05-21 18:32:43', 1),
(950, 11, 95, '0.00', 1, 0, 'SE RETIRO - 350.00', '2026-05-21 18:32:43', 1),
(951, 2, 96, '0.00', 1, 1, 'ANULADO - INGRESO JULIO', '2026-07-01 17:05:17', 1),
(952, 3, 96, '0.00', 1, 1, 'ANULADO - INGRESO JULIO', '2026-07-01 17:05:17', 1),
(953, 4, 96, '0.00', 1, 1, 'ANULADO - INGRESO JULIO', '2026-07-01 17:05:17', 1),
(954, 5, 96, '0.00', 1, 1, 'ANULADO - INGRESO JULIO', '2026-07-01 17:05:17', 1),
(955, 6, 96, '290.00', 0, 0, '', '2026-07-01 17:05:17', 1),
(956, 7, 96, '290.00', 0, 0, '', '2026-07-01 17:05:17', 1),
(957, 8, 96, '290.00', 0, 0, '', '2026-07-01 17:05:17', 1),
(958, 9, 96, '290.00', 0, 0, '', '2026-07-01 17:05:17', 1),
(959, 10, 96, '290.00', 0, 0, '', '2026-07-01 17:05:17', 1),
(960, 11, 96, '320.00', 0, 0, '', '2026-07-01 17:05:17', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `registro_encuesta_alumno`
--

CREATE TABLE `registro_encuesta_alumno` (
  `id` int(11) NOT NULL,
  `encuesta_general_id` int(11) DEFAULT NULL,
  `matricula_detalle_id` int(11) DEFAULT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `registro_encuesta_alumno`
--

INSERT INTO `registro_encuesta_alumno` (`id`, `encuesta_general_id`, `matricula_detalle_id`, `observaciones`, `fechacreado`, `estado`) VALUES
(62, 1, 82, NULL, '2026-05-11 02:32:53', 1),
(63, 1, 19, NULL, '2026-05-11 02:32:53', 1),
(64, 1, 12, NULL, '2026-05-11 02:32:53', 1),
(65, 1, 14, NULL, '2026-05-11 02:32:53', 1),
(66, 1, 81, NULL, '2026-05-11 02:32:53', 1),
(67, 1, 32, NULL, '2026-05-11 02:32:53', 1),
(68, 1, 18, NULL, '2026-05-11 02:32:53', 1),
(69, 1, 7, NULL, '2026-05-11 02:32:53', 1),
(70, 1, 3, NULL, '2026-05-11 02:32:53', 1),
(71, 1, 30, NULL, '2026-05-11 02:32:53', 1),
(72, 1, 29, NULL, '2026-05-11 02:32:53', 1),
(73, 1, 55, NULL, '2026-05-11 12:56:02', 1),
(74, 1, 56, NULL, '2026-05-11 12:56:02', 1),
(75, 1, 76, NULL, '2026-05-11 12:56:02', 1),
(76, 1, 35, NULL, '2026-05-11 12:56:02', 1),
(77, 1, 80, NULL, '2026-05-11 12:56:02', 1),
(78, 1, 11, NULL, '2026-05-11 12:56:02', 1),
(79, 1, 82, NULL, '2026-05-11 12:56:02', 0),
(80, 1, 19, NULL, '2026-05-11 12:56:02', 0),
(81, 1, 12, NULL, '2026-05-11 12:56:02', 0),
(82, 1, 14, NULL, '2026-05-11 12:56:02', 0),
(83, 1, 81, NULL, '2026-05-11 12:56:02', 0),
(84, 1, 32, NULL, '2026-05-11 12:56:02', 0),
(85, 1, 18, NULL, '2026-05-11 12:56:02', 0),
(86, 1, 7, NULL, '2026-05-11 12:56:03', 0),
(87, 1, 3, NULL, '2026-05-11 12:56:03', 0),
(88, 1, 30, NULL, '2026-05-11 12:56:03', 0),
(89, 1, 29, NULL, '2026-05-11 12:56:03', 0),
(90, 1, 31, NULL, '2026-05-11 14:06:26', 0),
(91, 1, 74, NULL, '2026-05-11 14:06:26', 0),
(92, 1, 8, NULL, '2026-05-11 14:06:26', 0),
(93, 1, 13, NULL, '2026-05-11 14:06:26', 0),
(94, 1, 2, NULL, '2026-05-11 14:06:26', 0),
(95, 1, 48, NULL, '2026-05-11 14:06:26', 0),
(96, 1, 44, NULL, '2026-05-11 14:06:26', 0),
(97, 1, 55, NULL, '2026-05-11 14:06:26', 0),
(98, 1, 56, NULL, '2026-05-11 14:06:26', 0),
(99, 1, 76, NULL, '2026-05-11 14:06:26', 0),
(100, 1, 35, NULL, '2026-05-11 14:06:26', 0),
(101, 1, 80, NULL, '2026-05-11 14:06:26', 0),
(102, 1, 11, NULL, '2026-05-11 14:06:26', 0),
(103, 1, 82, NULL, '2026-05-11 14:06:26', 0),
(104, 1, 19, NULL, '2026-05-11 14:06:26', 0),
(105, 1, 12, NULL, '2026-05-11 14:06:26', 0),
(106, 1, 14, NULL, '2026-05-11 14:06:26', 0),
(107, 1, 81, NULL, '2026-05-11 14:06:26', 0),
(108, 1, 32, NULL, '2026-05-11 14:06:26', 0),
(109, 1, 18, NULL, '2026-05-11 14:06:26', 0),
(110, 1, 7, NULL, '2026-05-11 14:06:26', 0),
(111, 1, 3, NULL, '2026-05-11 14:06:26', 0),
(112, 1, 30, NULL, '2026-05-11 14:06:26', 0),
(113, 1, 29, NULL, '2026-05-11 14:06:26', 0),
(114, 1, 31, NULL, '2026-05-11 14:07:15', 0),
(115, 1, 74, NULL, '2026-05-11 14:07:15', 0),
(116, 1, 8, NULL, '2026-05-11 14:07:15', 0),
(117, 1, 13, NULL, '2026-05-11 14:07:15', 0),
(118, 1, 2, NULL, '2026-05-11 14:07:15', 0),
(119, 1, 48, NULL, '2026-05-11 14:07:15', 0),
(120, 1, 44, NULL, '2026-05-11 14:07:15', 0),
(121, 1, 31, NULL, '2026-05-11 14:07:47', 0),
(122, 1, 74, NULL, '2026-05-11 14:07:47', 0),
(123, 1, 8, NULL, '2026-05-11 14:07:47', 0),
(124, 1, 13, NULL, '2026-05-11 14:07:47', 0),
(125, 1, 2, NULL, '2026-05-11 14:07:47', 0),
(126, 1, 48, NULL, '2026-05-11 14:07:47', 0),
(127, 1, 44, NULL, '2026-05-11 14:07:47', 0),
(128, 1, 54, NULL, '2026-05-12 10:05:04', 1),
(129, 1, 26, NULL, '2026-05-12 10:05:04', 1),
(130, 1, 4, NULL, '2026-05-12 10:05:04', 1),
(131, 1, 71, NULL, '2026-05-12 10:05:04', 1),
(132, 1, 9, NULL, '2026-05-12 10:05:04', 1),
(133, 1, 60, NULL, '2026-05-12 10:05:04', 1),
(134, 1, 10, NULL, '2026-05-12 10:05:04', 1),
(135, 1, 43, NULL, '2026-05-12 10:05:04', 1),
(136, 1, 36, NULL, '2026-05-12 10:05:04', 1),
(137, 2, 82, NULL, '2026-08-07 08:27:46', 1),
(138, 2, 19, NULL, '2026-08-07 08:27:46', 1),
(139, 2, 12, NULL, '2026-08-07 08:27:46', 1),
(140, 2, 14, NULL, '2026-08-07 08:27:46', 1),
(141, 2, 81, NULL, '2026-08-07 08:27:46', 1),
(142, 2, 32, NULL, '2026-08-07 08:27:46', 1),
(143, 2, 18, NULL, '2026-08-07 08:27:46', 1),
(144, 2, 7, NULL, '2026-08-07 08:27:46', 1),
(145, 2, 3, NULL, '2026-08-07 08:27:46', 1),
(146, 2, 30, NULL, '2026-08-07 08:27:46', 1),
(147, 2, 29, NULL, '2026-08-07 08:27:46', 1),
(148, 3, 82, NULL, '2026-11-25 09:16:14', 1),
(149, 3, 19, NULL, '2026-11-25 09:16:14', 1),
(150, 3, 12, NULL, '2026-11-25 09:16:14', 1),
(151, 3, 14, NULL, '2026-11-25 09:16:14', 1),
(152, 3, 32, NULL, '2026-11-25 09:16:14', 1),
(153, 3, 18, NULL, '2026-11-25 09:16:14', 1),
(154, 3, 7, NULL, '2026-11-25 09:16:14', 1),
(155, 3, 3, NULL, '2026-11-25 09:16:14', 1),
(156, 3, 30, NULL, '2026-11-25 09:16:14', 1),
(157, 3, 29, NULL, '2026-11-25 09:16:14', 1),
(158, 3, 55, NULL, '2026-12-03 11:21:42', 1),
(159, 3, 56, NULL, '2026-12-03 11:21:42', 1),
(160, 3, 76, NULL, '2026-12-03 11:21:42', 1),
(161, 3, 35, NULL, '2026-12-03 11:21:42', 1),
(162, 3, 11, NULL, '2026-12-03 11:21:42', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `registro_encuesta_docentes`
--

CREATE TABLE `registro_encuesta_docentes` (
  `id` int(11) NOT NULL,
  `encuesta_general_id` int(11) DEFAULT NULL,
  `usuario_docente_id` int(11) DEFAULT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `registro_encuesta_docentes`
--

INSERT INTO `registro_encuesta_docentes` (`id`, `encuesta_general_id`, `usuario_docente_id`, `observaciones`, `fechacreado`, `estado`) VALUES
(31, 1, 11, NULL, '2026-05-11 02:32:53', 1),
(32, 1, 10, NULL, '2026-05-11 02:32:53', 1),
(33, 1, 13, NULL, '2026-05-11 02:32:53', 1),
(34, 1, 12, NULL, '2026-05-11 02:32:53', 1),
(35, 1, 2, NULL, '2026-05-11 02:32:53', 1),
(36, 1, 9, NULL, '2026-05-11 02:32:53', 1),
(37, 1, 11, NULL, '2026-05-11 12:56:02', 0),
(38, 1, 10, NULL, '2026-05-11 12:56:02', 0),
(39, 1, 13, NULL, '2026-05-11 12:56:02', 0),
(40, 1, 12, NULL, '2026-05-11 12:56:02', 0),
(41, 1, 2, NULL, '2026-05-11 12:56:02', 0),
(42, 1, 9, NULL, '2026-05-11 12:56:02', 0),
(43, 1, 11, NULL, '2026-05-11 14:06:25', 0),
(44, 1, 10, NULL, '2026-05-11 14:06:25', 0),
(45, 1, 13, NULL, '2026-05-11 14:06:25', 0),
(46, 1, 12, NULL, '2026-05-11 14:06:25', 0),
(47, 1, 2, NULL, '2026-05-11 14:06:26', 0),
(48, 1, 9, NULL, '2026-05-11 14:06:26', 0),
(49, 1, 11, NULL, '2026-05-11 14:07:15', 0),
(50, 1, 10, NULL, '2026-05-11 14:07:15', 0),
(51, 1, 13, NULL, '2026-05-11 14:07:15', 0),
(52, 1, 12, NULL, '2026-05-11 14:07:15', 0),
(53, 1, 2, NULL, '2026-05-11 14:07:15', 0),
(54, 1, 9, NULL, '2026-05-11 14:07:15', 0),
(55, 1, 11, NULL, '2026-05-11 14:07:47', 0),
(56, 1, 10, NULL, '2026-05-11 14:07:47', 0),
(57, 1, 13, NULL, '2026-05-11 14:07:47', 0),
(58, 1, 12, NULL, '2026-05-11 14:07:47', 0),
(59, 1, 2, NULL, '2026-05-11 14:07:47', 0),
(60, 1, 9, NULL, '2026-05-11 14:07:47', 0),
(61, 2, 11, NULL, '2026-08-07 08:27:45', 1),
(62, 2, 10, NULL, '2026-08-07 08:27:45', 1),
(63, 2, 13, NULL, '2026-08-07 08:27:45', 1),
(64, 2, 12, NULL, '2026-08-07 08:27:45', 1),
(65, 2, 2, NULL, '2026-08-07 08:27:45', 1),
(66, 2, 9, NULL, '2026-08-07 08:27:45', 1),
(67, 3, 11, NULL, '2026-11-25 09:16:13', 1),
(68, 3, 10, NULL, '2026-11-25 09:16:13', 1),
(69, 3, 13, NULL, '2026-11-25 09:16:14', 1),
(70, 3, 12, NULL, '2026-11-25 09:16:14', 1),
(71, 3, 2, NULL, '2026-11-25 09:16:14', 1),
(72, 3, 9, NULL, '2026-11-25 09:16:14', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `registro_encuesta_general`
--

CREATE TABLE `registro_encuesta_general` (
  `id` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `fecha_inicio` date DEFAULT NULL,
  `fecha_fin` date DEFAULT NULL,
  `calificacion_menor` int(11) DEFAULT NULL,
  `calificacion_mayor` int(11) DEFAULT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `registro_encuesta_general`
--

INSERT INTO `registro_encuesta_general` (`id`, `nombre`, `fecha_inicio`, `fecha_fin`, `calificacion_menor`, `calificacion_mayor`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'COMENTARIOS SOBRE EL 1 BIMESTRE', '2026-04-28', '2026-05-12', 1, 5, '', '2026-04-28 14:33:26', 1),
(2, 'COMENTARIOS SOBRE EL 2 BIMESTRE', '2026-08-07', '2026-08-07', 1, 5, '', '2026-08-07 08:27:45', 1),
(3, 'COMENTARIOS SOBRE EL 3 BIMESTRE', '2026-11-25', '2026-12-03', 1, 5, '', '2026-11-25 09:16:13', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `registro_encuesta_registro`
--

CREATE TABLE `registro_encuesta_registro` (
  `id` int(11) NOT NULL,
  `encuesta_general_id` int(11) DEFAULT NULL,
  `encuesta_docente_id` int(11) DEFAULT NULL,
  `encuesta_alumno_id` int(11) DEFAULT NULL,
  `numero_calificacion` int(11) DEFAULT NULL,
  `comentario` text,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `registro_encuesta_registro`
--

INSERT INTO `registro_encuesta_registro` (`id`, `encuesta_general_id`, `encuesta_docente_id`, `encuesta_alumno_id`, `numero_calificacion`, `comentario`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 31, 67, 1, 'ME GUSTA porque enseña bien', NULL, '2026-05-11 10:29:59', 1),
(2, 1, 32, 67, 1, 'me guata por que es estricta', NULL, '2026-05-11 10:29:59', 1),
(3, 1, 33, 67, 1, 'por que enseña  bien ingles', NULL, '2026-05-11 10:29:59', 1),
(4, 1, 34, 67, 1, 'debe mejorar su voz', NULL, '2026-05-11 10:29:59', 1),
(5, 1, 35, 67, 1, 'enseña bien', NULL, '2026-05-11 10:29:59', 1),
(6, 1, 36, 67, 1, 'por que es estricta y enseña bien', NULL, '2026-05-11 10:29:59', 1),
(7, 1, 31, 71, 1, 'GRACIAS PROFE SU MANERA DE ENSEÑAR EN VERDADA SI ENTENDI TODO GRACIAS GRACIAS', NULL, '2026-05-11 10:31:35', 1),
(8, 1, 32, 71, 2, 'GRACIAS MISSS ENTENDI TODO THANKSSS ESPERO QUE SE QUEDE EL SIGUIENTE EL SIGUIENTE BIMESTRE', NULL, '2026-05-11 10:31:35', 1),
(9, 1, 33, 71, 1, 'THANKS MISS CUANDO APRENDI WAS WERE GRACIAS ESPERO QUE SE QUEDE EL SIQUIENTE BIMESTRE', NULL, '2026-05-11 10:31:35', 1),
(10, 1, 34, 71, 3, 'GRACIAS POR ENSAME COMU TAMBIEN BIOLOGIA THANKS', NULL, '2026-05-11 10:31:35', 1),
(11, 1, 35, 71, 1, 'GRACIAS PROFE POR TODO ENVERDAD GRACIAS????????????????????????', NULL, '2026-05-11 10:31:35', 1),
(12, 1, 36, 71, 1, 'APRENDI UCHAS COSAS EN USTED  EN RELIGION Y ACEPTE A DIOS EN MI CORAZON', NULL, '2026-05-11 10:31:35', 1),
(13, 1, 31, 64, 1, '', NULL, '2026-05-11 10:32:06', 1),
(14, 1, 32, 64, 1, '', NULL, '2026-05-11 10:32:06', 1),
(15, 1, 33, 64, 1, '', NULL, '2026-05-11 10:32:06', 1),
(16, 1, 34, 64, 1, '', NULL, '2026-05-11 10:32:06', 1),
(17, 1, 35, 64, 1, '', NULL, '2026-05-11 10:32:06', 1),
(18, 1, 36, 64, 1, '', NULL, '2026-05-11 10:32:06', 1),
(19, 1, 31, 65, 1, 'explica', NULL, '2026-05-11 10:32:33', 1),
(20, 1, 32, 65, 1, 'es un buena maestra es la mejor explicando????????', NULL, '2026-05-11 10:32:33', 1),
(21, 1, 33, 65, 1, 'explica bien el ingles\r\n????????', NULL, '2026-05-11 10:32:33', 1),
(22, 1, 34, 65, 2, 'enseña bien ????????', NULL, '2026-05-11 10:32:33', 1),
(23, 1, 35, 65, 5, 'explice con mas detalle ????????????', NULL, '2026-05-11 10:32:33', 1),
(24, 1, 36, 65, 1, 'me enseña bien su curso', NULL, '2026-05-11 10:32:33', 1),
(25, 1, 31, 62, 5, 'PROFERSOR MUY ENOJON NO NOS TIENE PACIENCIA Y SI LE HCEMOS ALGUN CHISTE EN CLASE NOS SACA DEL SALON POR LA PURAS COMO A THIAGO CONDORI', NULL, '2026-05-11 10:32:38', 1),
(26, 1, 32, 62, 1, 'ES UNA PROFESORA MUY AMABLE Y DIVERTIDA ME GUSTA SU FORMA DE EXPLICAR LA CLASE Y NOS TIENE MUCHA PACIENCIA', NULL, '2026-05-11 10:32:38', 1),
(27, 1, 33, 62, 2, 'UNA PROFESOR Q EXPLICA SUPER BIEN ES MUY CHEVERE Y NOS TIENE PACIENCIA', NULL, '2026-05-11 10:32:38', 1),
(28, 1, 34, 62, 2, 'UNA PROFESORA MUY DIVERTIDA ALEGRE POSITIVA Y SIEMPRE NOS APOYA', NULL, '2026-05-11 10:32:38', 1),
(29, 1, 35, 62, 4, 'NO EXPLICA MUY BIEN Q DIGAMOS PERO ES UN PROFESOR MUY CHILL', NULL, '2026-05-11 10:32:38', 1),
(30, 1, 36, 62, 2, 'UNA PROFESORA QUE AL EXPLICAR ES MUY PROFUNDA Y NOS EXPLICA CON TODOS LOS DETALLES POSIBLES UNA PROFESORA MUY BUENA', NULL, '2026-05-11 10:32:38', 1),
(31, 1, 31, 63, 2, 'QUE MEJORE EN EL LIBRO', NULL, '2026-05-11 10:33:45', 1),
(32, 1, 32, 63, 1, 'ES MUY BUENA Y AMABLE', NULL, '2026-05-11 10:33:45', 1),
(33, 1, 33, 63, 2, 'QUE HAGA MAS DINAMICAS Y JUEGOS Y MUCHAS GRACIAS POR EL APOYO', NULL, '2026-05-11 10:33:45', 1),
(34, 1, 34, 63, 1, 'EXPLICA BIEN Y ES AMAABLE Y EMPATICA ES MUY BUENA PROFE', NULL, '2026-05-11 10:33:45', 1),
(35, 1, 35, 63, 1, 'BIEN', NULL, '2026-05-11 10:33:45', 1),
(36, 1, 36, 63, 3, 'NOSE', NULL, '2026-05-11 10:33:45', 1),
(37, 1, 31, 69, 1, 'Es un buen profesor enseña muy bien pero tiene que mejorar en explicar no rapido sino un poco lento y si vas a mejorar.', NULL, '2026-05-11 10:34:11', 1),
(38, 1, 32, 69, 1, 'Usted mis es la mejor mis que tengo ,usted puede seguir hasta la meta.', NULL, '2026-05-11 10:34:11', 1),
(39, 1, 33, 69, 1, 'Puede mejorar en no hablar muy rapido pero se que usted puede mejorar.', NULL, '2026-05-11 10:34:11', 1),
(40, 1, 34, 69, 1, 'Es la mejor mis que tenemos en nuestra aula y enseña muy bien espero que llegue hasta la meta.', NULL, '2026-05-11 10:34:11', 1),
(41, 1, 35, 69, 1, 'Puede mejorar en explicar .', NULL, '2026-05-11 10:34:11', 1),
(42, 1, 36, 69, 1, '', NULL, '2026-05-11 10:34:11', 1),
(43, 1, 31, 70, 1, 'Buen profesor , enseña bien , agradable y nos hace reír', NULL, '2026-05-11 10:34:35', 1),
(44, 1, 32, 70, 1, 'es muy buena profesora empática solidaria', NULL, '2026-05-11 10:34:35', 1),
(45, 1, 33, 70, 2, 'enseña muy bien ingles y es buena profesora', NULL, '2026-05-11 10:34:35', 1),
(46, 1, 34, 70, 3, 'enseña bien', NULL, '2026-05-11 10:34:35', 1),
(47, 1, 35, 70, 1, '', NULL, '2026-05-11 10:34:35', 1),
(48, 1, 36, 70, 1, 'muy buena profesora nos enseña sobre la biblia y nos da consejos', NULL, '2026-05-11 10:34:35', 1),
(49, 1, 31, 72, 5, '', NULL, '2026-05-11 10:35:30', 1),
(50, 1, 32, 72, 1, 'miss Allison es muy buena y siempre tiene paciencia la amoo.', NULL, '2026-05-11 10:35:30', 1),
(51, 1, 33, 72, 2, 'miss es muy buena y kiero aprender ingles', NULL, '2026-05-11 10:35:30', 1),
(52, 1, 34, 72, 1, 'es muy buena maestra gracias x ser mi tutora', NULL, '2026-05-11 10:35:30', 1),
(53, 1, 35, 72, 3, 'bien', NULL, '2026-05-11 10:35:30', 1),
(54, 1, 36, 72, 3, 'jesus te ama. Bendiciones', NULL, '2026-05-11 10:35:30', 1),
(55, 1, 31, 66, 2, 'que preste mas antenciòn a las  llamadas de algunos compañeros', NULL, '2026-05-11 10:35:42', 1),
(56, 1, 32, 66, 1, 'me gusto como me espricava los temas y es paciente', NULL, '2026-05-11 10:35:42', 1),
(57, 1, 33, 66, 2, 'que no made pasar dos niveles en el raz kinds', NULL, '2026-05-11 10:35:42', 1),
(58, 1, 34, 66, 3, 'no presta anteciòn a los padres de familia', NULL, '2026-05-11 10:35:42', 1),
(59, 1, 35, 66, 2, 'muy tranquilo', NULL, '2026-05-11 10:35:42', 1),
(60, 1, 36, 66, 1, 'me gusto como me enseño la palabra de dios', NULL, '2026-05-11 10:35:42', 1),
(61, 1, 31, 68, 5, 'que nos enseñe mas pausado y que nos enseñe bien', NULL, '2026-05-11 10:37:02', 1),
(62, 1, 32, 68, 1, 'mis alisson usted es una buena maestra y me ayuda en enterder las clases siga asi de comprensiva y tan buena.', NULL, '2026-05-11 10:37:02', 1),
(63, 1, 33, 68, 2, 'es una maestra que explica bien', NULL, '2026-05-11 10:37:02', 1),
(64, 1, 34, 68, 1, 'es una divertida tutora explica muy bien', NULL, '2026-05-11 10:37:02', 1),
(65, 1, 35, 68, 1, 'usted es muy divertido y nos deja jugar.', NULL, '2026-05-11 10:37:02', 1),
(66, 1, 36, 68, 2, 'es una maestra muy buena y amable.', NULL, '2026-05-11 10:37:02', 1),
(67, 1, 31, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(68, 1, 37, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(69, 1, 38, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(70, 1, 32, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(71, 1, 39, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(72, 1, 33, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(73, 1, 34, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(74, 1, 40, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(75, 1, 41, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(76, 1, 35, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(77, 1, 36, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(78, 1, 42, 78, 1, 'ENSEÑA BIEN Y SI SE HACE ENTENDER', NULL, '2026-05-11 13:01:09', 1),
(79, 1, 31, 77, 2, 'a veces se enoja', NULL, '2026-05-11 13:06:20', 1),
(80, 1, 37, 77, 2, 'a veces se enoja', NULL, '2026-05-11 13:06:20', 1),
(81, 1, 38, 77, 2, 'no me cae bien pero explica bien', NULL, '2026-05-11 13:06:20', 1),
(82, 1, 32, 77, 2, 'no me cae bien pero explica bien', NULL, '2026-05-11 13:06:20', 1),
(83, 1, 39, 77, 3, 'no entiendo inglés pero raz kid si', NULL, '2026-05-11 13:06:20', 1),
(84, 1, 33, 77, 3, 'no entiendo inglés pero raz kid si', NULL, '2026-05-11 13:06:20', 1),
(85, 1, 34, 77, 2, 'si o si 5 estrellitas pero a veces grita así que seria 4 estrellas', NULL, '2026-05-11 13:06:20', 1),
(86, 1, 40, 77, 2, 'si o si 5 estrellitas pero a veces grita así que seria 4 estrellas', NULL, '2026-05-11 13:06:20', 1),
(87, 1, 41, 77, 2, 'bien', NULL, '2026-05-11 13:06:20', 1),
(88, 1, 35, 77, 2, 'bien', NULL, '2026-05-11 13:06:20', 1),
(89, 1, 36, 77, 1, 'si bien por que me gusta es maravilloso ed. cristiana', NULL, '2026-05-11 13:06:20', 1),
(90, 1, 42, 77, 1, 'si bien por que me gusta es maravilloso ed. cristiana', NULL, '2026-05-11 13:06:20', 1),
(91, 1, 31, 76, 1, 'estabien peronoentien mui bien fisica y quimica', NULL, '2026-05-11 13:07:11', 1),
(92, 1, 37, 76, 1, '', NULL, '2026-05-11 13:07:11', 1),
(93, 1, 38, 76, 1, '', NULL, '2026-05-11 13:07:11', 1),
(94, 1, 32, 76, 1, 'esmui enten dible en algunos temas', NULL, '2026-05-11 13:07:11', 1),
(95, 1, 39, 76, 1, '', NULL, '2026-05-11 13:07:11', 1),
(96, 1, 33, 76, 1, 'esmuicomplejo pero no entiendomucho ingels', NULL, '2026-05-11 13:07:11', 1),
(97, 1, 34, 76, 1, '', NULL, '2026-05-11 13:07:11', 1),
(98, 1, 40, 76, 1, 'eres lomacximo', NULL, '2026-05-11 13:07:11', 1),
(99, 1, 41, 76, 1, 'esmuibueno', NULL, '2026-05-11 13:07:11', 1),
(100, 1, 35, 76, 1, 'Comentario', NULL, '2026-05-11 13:07:11', 1),
(101, 1, 36, 76, 1, 'esmubien es dibertido aprender lapalabradedios', NULL, '2026-05-11 13:07:11', 1),
(102, 1, 42, 76, 1, '', NULL, '2026-05-11 13:07:11', 1),
(103, 1, 31, 75, 1, '', NULL, '2026-05-11 13:18:47', 1),
(104, 1, 37, 75, 1, 'el profe explica bien y el divertido', NULL, '2026-05-11 13:18:47', 1),
(105, 1, 38, 75, 1, 'es muy buena es muy alegre  cuando nos equivocamos nos explica', NULL, '2026-05-11 13:18:47', 1),
(106, 1, 32, 75, 1, 'es muy buena es muy alegre  cuando nos equivocamos nos explica', NULL, '2026-05-11 13:18:47', 1),
(107, 1, 39, 75, 2, '', NULL, '2026-05-11 13:18:47', 1),
(108, 1, 33, 75, 2, '', NULL, '2026-05-11 13:18:47', 1),
(109, 1, 34, 75, 2, 'no me gusta tanto su clase', NULL, '2026-05-11 13:18:47', 1),
(110, 1, 40, 75, 2, 'es buena pero cuando se enoja no me gusta', NULL, '2026-05-11 13:18:47', 1),
(111, 1, 41, 75, 1, '', NULL, '2026-05-11 13:18:47', 1),
(112, 1, 35, 75, 1, 'el profe es divertido pero no parece porque para todo serio', NULL, '2026-05-11 13:18:47', 1),
(113, 1, 36, 75, 2, '', NULL, '2026-05-11 13:18:47', 1),
(114, 1, 42, 75, 2, 'me gusta cuando explica le entiendo', NULL, '2026-05-11 13:18:48', 1),
(115, 1, 31, 130, 2, 'PROFE NO ENTIENDO EXPLIQUE BIEN PORFA', NULL, '2026-05-12 10:11:53', 1),
(116, 1, 32, 130, 4, '', NULL, '2026-05-12 10:11:53', 1),
(117, 1, 33, 130, 3, '', NULL, '2026-05-12 10:11:53', 1),
(118, 1, 34, 130, 2, '', NULL, '2026-05-12 10:11:53', 1),
(119, 1, 35, 130, 1, '', NULL, '2026-05-12 10:11:53', 1),
(120, 1, 36, 130, 2, '', NULL, '2026-05-12 10:11:53', 1),
(121, 1, 31, 132, 1, 'es buen profe nos ayuda en todo cuando no asemos la tarea no se enoja pero si nos ve jugando de frente nos anota y no vamos al recreo', NULL, '2026-05-12 10:21:43', 1),
(122, 1, 32, 132, 2, 'que no se enoje y sea mas buena con nosotros}', NULL, '2026-05-12 10:21:43', 1),
(123, 1, 33, 132, 2, 'que nos prestas a tencion cuando vamos al recreo porque siemple la veo en el celu', NULL, '2026-05-12 10:21:43', 1),
(124, 1, 34, 132, 3, 'mis Doris me gustaria que no grite tanto porque nos \r\ncausa mal y tristes Mis Doris', NULL, '2026-05-12 10:21:43', 1),
(125, 1, 35, 132, 2, 'es buen profe pero que remos tener una rato no mas para jugar en la compu', NULL, '2026-05-12 10:21:43', 1),
(126, 1, 36, 132, 1, 'es buena abansamos bastante con las mis Norma abansamos libros y algunas beses nos reimos', NULL, '2026-05-12 10:21:43', 1),
(127, 1, 31, 135, 2, 'profesor tiene que mejorar en el tiempo porque las paginas son largas', NULL, '2026-05-12 10:21:52', 1),
(128, 1, 32, 135, 1, 'esta bien todo pero falta que haiga mas practicas', NULL, '2026-05-12 10:21:52', 1),
(129, 1, 33, 135, 2, '', NULL, '2026-05-12 10:21:52', 1),
(130, 1, 34, 135, 3, 'esta bien pero tambien son muchas paginas', NULL, '2026-05-12 10:21:52', 1),
(131, 1, 35, 135, 2, 'esta bien pero falta mas tiempo', NULL, '2026-05-12 10:21:52', 1),
(132, 1, 36, 135, 2, 'esta bien pero a veses no entiendo', NULL, '2026-05-12 10:21:52', 1),
(133, 1, 31, 128, 1, 'es  que no entiendo su clase pero es bueno.', NULL, '2026-05-12 10:24:05', 1),
(134, 1, 32, 128, 1, 'enseñas muchos curso pero eres la mejor', NULL, '2026-05-12 10:24:05', 1),
(135, 1, 33, 128, 1, 'es inespicable saber ingles espero que venga pupi', NULL, '2026-05-12 10:24:05', 1),
(136, 1, 34, 128, 1, 'eres buena pero no entiendo cominicacion y rv y en señeme la caligrafia', NULL, '2026-05-12 10:24:05', 1),
(137, 1, 35, 128, 1, 'me porto mal con el pero el martes  lo are traere mi libro', NULL, '2026-05-12 10:24:05', 1),
(138, 1, 36, 128, 1, 'mejora la curiosidad  por favor', NULL, '2026-05-12 10:24:05', 1),
(139, 1, 31, 134, 2, 'profe quiero que no deje muchas hojas de tarea ya que el libro es mucho, ya que la tarea me extresa mucho y yo quiero tiempo libre asi que le recomiendo que hagamos toda la tarea en el colegio para ya no tener tarea en casa solo digo que tambien no mande mucha tarea', NULL, '2026-05-12 10:25:44', 1),
(140, 1, 32, 134, 2, 'tiene que ser más estricta con los estudiantes  ya que ellos hacen cualquier cosa', NULL, '2026-05-12 10:25:44', 1),
(141, 1, 33, 134, 2, 'quiero que en la clase haga más orden y que no hable todo en inglés ya que nos confundimos un poco', NULL, '2026-05-12 10:25:44', 1),
(142, 1, 34, 134, 2, '', NULL, '2026-05-12 10:25:44', 1),
(143, 1, 35, 134, 2, '', NULL, '2026-05-12 10:25:44', 1),
(144, 1, 36, 134, 1, '', NULL, '2026-05-12 10:25:44', 1),
(145, 1, 31, 133, 2, 'anotas muy rapido', NULL, '2026-05-12 10:28:18', 1),
(146, 1, 32, 133, 1, 'nos ayudas cuando lo nesesitamos', NULL, '2026-05-12 10:28:18', 1),
(147, 1, 33, 133, 2, 'su tema es un poco dificil', NULL, '2026-05-12 10:28:18', 1),
(148, 1, 34, 133, 2, 'su tema es dificil  pero entendible', NULL, '2026-05-12 10:28:18', 1),
(149, 1, 35, 133, 1, 'nos enseñas te como utilizar la computaroda', NULL, '2026-05-12 10:28:18', 1),
(150, 1, 36, 133, 2, 'su tema es un poco dificil pero entendible', NULL, '2026-05-12 10:28:18', 1),
(151, 1, 31, 131, 1, 'no entiendo algebra y   arimetica', NULL, '2026-05-12 10:32:11', 1),
(152, 1, 32, 131, 1, 'enceña  bien pero no entiendo geografia', NULL, '2026-05-12 10:32:11', 1),
(153, 1, 33, 131, 2, 'no  entiento su clases y no le entiendo cuando habla en  ingles', NULL, '2026-05-12 10:32:11', 1),
(154, 1, 34, 131, 3, 'que no grite pelle  no escribe bien pero no soy buena en caligrafia', NULL, '2026-05-12 10:32:11', 1),
(155, 1, 35, 131, 2, 'es bueno pero no tengo nada para comentar', NULL, '2026-05-12 10:32:11', 1),
(156, 1, 36, 131, 2, 'sientiendo su clases pero esplique mas lento', NULL, '2026-05-12 10:32:11', 1),
(157, 1, 31, 129, 2, '', NULL, '2026-05-12 10:55:42', 1),
(158, 1, 32, 129, 1, '', NULL, '2026-05-12 10:55:42', 1),
(159, 1, 33, 129, 1, '', NULL, '2026-05-12 10:55:42', 1),
(160, 1, 34, 129, 2, '', NULL, '2026-05-12 10:55:42', 1),
(161, 1, 35, 129, 1, '', NULL, '2026-05-12 10:55:42', 1),
(162, 1, 36, 129, 1, '', NULL, '2026-05-12 10:55:42', 1),
(163, 1, 31, 136, 3, 'nos conguir en todo', NULL, '2026-05-12 11:02:36', 1),
(164, 1, 32, 136, 1, 'eres buena', NULL, '2026-05-12 11:02:36', 1),
(165, 1, 33, 136, 5, 'me eñseña', NULL, '2026-05-12 11:02:36', 1),
(166, 1, 34, 136, 4, '', NULL, '2026-05-12 11:02:36', 1),
(167, 1, 35, 136, 3, '', NULL, '2026-05-12 11:02:36', 1),
(168, 1, 36, 136, 4, '', NULL, '2026-05-12 11:02:36', 1),
(169, 2, 61, 142, 1, 'ES MUY DIVRTIDO', NULL, '2026-08-07 08:31:17', 1),
(170, 2, 62, 142, 1, 'ES MUY DIRECTA', NULL, '2026-08-07 08:31:18', 1),
(171, 2, 63, 142, 1, 'ENSEÑA BIEN', NULL, '2026-08-07 08:31:18', 1),
(172, 2, 64, 142, 1, 'GRASIAS POR U ENSEÑNSA', NULL, '2026-08-07 08:31:18', 1),
(173, 2, 65, 142, 1, 'NOS DEJA JUGAR', NULL, '2026-08-07 08:31:18', 1),
(174, 2, 66, 142, 1, 'ES MUY RELIGIOSA', NULL, '2026-08-07 08:31:18', 1),
(175, 2, 61, 146, 1, 'EL MEJOR PROFESOR G GRAcias por enseñarme matematica????????', NULL, '2026-08-07 08:35:12', 1),
(176, 2, 62, 146, 1, 'gracias po enseñansa????????????????????????????????????', NULL, '2026-08-07 08:35:12', 1),
(177, 2, 63, 146, 1, 'g racias por su ingles thanks????????????????', NULL, '2026-08-07 08:35:12', 1),
(178, 2, 64, 146, 3, 'gracias por enseñarme', NULL, '2026-08-07 08:35:12', 1),
(179, 2, 65, 146, 1, 'gracias por computacion thank you', NULL, '2026-08-07 08:35:12', 1),
(180, 2, 66, 146, 1, 'thank you miss por educacion????', NULL, '2026-08-07 08:35:12', 1),
(181, 2, 61, 138, 5, '', NULL, '2026-08-07 08:35:22', 1),
(182, 2, 62, 138, 1, '', NULL, '2026-08-07 08:35:22', 1),
(183, 2, 63, 138, 1, '', NULL, '2026-08-07 08:35:22', 1),
(184, 2, 64, 138, 1, '', NULL, '2026-08-07 08:35:22', 1),
(185, 2, 65, 138, 1, '', NULL, '2026-08-07 08:35:22', 1),
(186, 2, 66, 138, 1, '', NULL, '2026-08-07 08:35:22', 1),
(187, 2, 61, 141, 2, 'muy bien enseñado', NULL, '2026-08-07 08:35:46', 1),
(188, 2, 62, 141, 3, 'mucha cosa pide', NULL, '2026-08-07 08:35:46', 1),
(189, 2, 63, 141, 2, 'muy bien enseña', NULL, '2026-08-07 08:35:46', 1),
(190, 2, 64, 141, 3, 'parece bipolar', NULL, '2026-08-07 08:35:46', 1),
(191, 2, 65, 141, 2, 'muy tranquilo', NULL, '2026-08-07 08:35:46', 1),
(192, 2, 66, 141, 2, 'muy bien enseña', NULL, '2026-08-07 08:35:46', 1),
(193, 2, 61, 139, 3, '', NULL, '2026-08-07 08:37:53', 1),
(194, 2, 62, 139, 1, '', NULL, '2026-08-07 08:37:53', 1),
(195, 2, 63, 139, 1, '', NULL, '2026-08-07 08:37:53', 1),
(196, 2, 64, 139, 1, '', NULL, '2026-08-07 08:37:53', 1),
(197, 2, 65, 139, 1, '', NULL, '2026-08-07 08:37:53', 1),
(198, 2, 66, 139, 1, '', NULL, '2026-08-07 08:37:53', 1),
(199, 2, 61, 137, 3, 'su forma de enseñar es buena y es divertido,  pero aveces nos castiga injustamente y tmb aveces es  insoportable ????', NULL, '2026-08-07 08:39:14', 1),
(200, 2, 62, 137, 2, 'la miss alisson es una de miss profesores favoritas su formas de enseñar es con mucha paciencia y sus dinamicas son dif¡vertidas aunq aveces nos castiga injustamente ????', NULL, '2026-08-07 08:39:14', 1),
(201, 2, 63, 137, 1, 'etsa miss es bien chevere y su humor es divertido ????', NULL, '2026-08-07 08:39:14', 1),
(202, 2, 64, 137, 1, 'la miss doris es una persona con paciencia aunq aveces se enoje con nosotros, es una miss divertida y buena. &lt;3 ?', NULL, '2026-08-07 08:39:14', 1),
(203, 2, 65, 137, 1, 'USTED PROFE ES DIVERTIDO Y COMPRENSIBLE ES EL PROFESOR MAS CHEVERE DEL MUNDO ?', NULL, '2026-08-07 08:39:14', 1),
(204, 2, 66, 137, 5, 'MISS SU FORMA DE ENSEÑAR ES BUENA AUNQ USTED ES INSOPORTABLE SIEMPRE NOS REGAÑA POR ESO NUESTRO SALON NO LA SOPORTA ????', NULL, '2026-08-07 08:39:14', 1),
(205, 2, 61, 143, 5, 'TIENE  QUE TENER MAS PACIENCIA Y TRATAR QUE ENTENDERNOS MAS PERO A MEJORADO LA FORMA DE ENSEÑAR  Y NADA MAS ESPERO QUE NO SIGA CON ESE COMPORTAMIENTO.', NULL, '2026-08-07 08:41:06', 1),
(206, 2, 62, 143, 2, 'MISS USTED ENSEÑA BIEN Y TIENE PACIENCIA PERO NO ME PARECIO JUSTO QUE NOS CAMBIARA YA QUE NO HEMOS HECHO BULLA NOSOTRAS, ESPERO QUE NOS ENTIENDA IGUALLA AMAMOS BENDICIONES ?????', NULL, '2026-08-07 08:41:06', 1),
(207, 2, 63, 143, 2, 'MISS ES UNA MISS DIVERTIDA  Y NOS ENSEÑA BIEN SIGA ASI MISS?', NULL, '2026-08-07 08:41:06', 1),
(208, 2, 64, 143, 1, 'MISS DEBE SABER QUE LA AMAMOS MUCHO Y  ESPERO Q SUS VACACIONES LE HAYA RELAJADO ES UNA MISS MUY ENTENDIBLE Y NOS AYUDA EN NUESTROS PROBLEMAS ????????', NULL, '2026-08-07 08:41:06', 1),
(209, 2, 65, 143, 1, 'ME CAE BIEN YES DIVERTIDO ????', NULL, '2026-08-07 08:41:06', 1),
(210, 2, 66, 143, 2, 'USTED ES MUY BUENA NOS ENSEÑA BIEN PERO SE QUE AVECES DESOBEDESEMOS PERO NOS DEBE ENTENDER ?', NULL, '2026-08-07 08:41:07', 1),
(211, 2, 61, 144, 3, 'enseña bien ,pero le falta enseñar poco a poco el proceso .', NULL, '2026-08-07 08:41:34', 1),
(212, 2, 62, 144, 1, 'enseña muy bien y la quiero agradecer a DIOS POR DARME UNA MAESTRA COMO USTED.\r\n????????????????????????????????', NULL, '2026-08-07 08:41:34', 1),
(213, 2, 63, 144, 1, 'GRACIAS MISS POR ENSEÑARNOS TODO DE INGLES Y ENSEÑA MUY BIEN.\r\n????????????????????????', NULL, '2026-08-07 08:41:34', 1),
(214, 2, 64, 144, 1, 'gracias miss por  enseñsarnos a hacer obedientes,responsables y amables.\r\n????????????????????????????????????????', NULL, '2026-08-07 08:41:34', 1),
(215, 2, 65, 144, 3, 'explique como sale tal respuesta ????????????????pero enseña bien robotica', NULL, '2026-08-07 08:41:34', 1),
(216, 2, 66, 144, 1, 'miss gracias por enseñarnos educacion cristiana y a hacer responsables.', NULL, '2026-08-07 08:41:34', 1),
(217, 2, 61, 145, 3, 'gracias mis por enseñarnos (quiero queque)6??7??', NULL, '2026-08-07 08:41:58', 1),
(218, 2, 62, 145, 1, 'seis siete6??7??', NULL, '2026-08-07 08:41:58', 1),
(219, 2, 63, 145, 1, 'nos enseña muy bien ,me cae muy bien6??7??', NULL, '2026-08-07 08:41:58', 1),
(220, 2, 64, 145, 2, 'nos enseña bien gracias por educarnos', NULL, '2026-08-07 08:41:58', 1),
(221, 2, 65, 145, 1, 'profe nos hace reir es extraño que cuando usted busca encuentra la pieza6??7??', NULL, '2026-08-07 08:41:58', 1),
(222, 2, 66, 145, 2, 'gracias por enseñarnos educacion cristiana mis', NULL, '2026-08-07 08:41:58', 1),
(223, 2, 61, 147, 5, 'ES MUY MALO NO MERECE SER PROFESOR ADEMAS NO TIENE PACIENCIA Y SE CREE LA MAXIMA AUTORIDAD SOLO XK ES SOBRINO DE LA DIRECTORA SIN ESTRELLAS NOOB sorry JAJAJ???????????? are u peruana never????', NULL, '2026-08-07 08:42:26', 1),
(224, 2, 62, 147, 2, 'es muy buena y da oportunidades pero te voy a poner 4 estrellas xk nos cambio de asiento sorry', NULL, '2026-08-07 08:42:26', 1),
(225, 2, 63, 147, 1, 'She\'s great; she has a really good sense of style and good vibes.', NULL, '2026-08-07 08:42:26', 1),
(226, 2, 64, 147, 1, 'ES MUY BUENAA MISS LA AMOOO I LOVE YOUU BENDICIONES?????????', NULL, '2026-08-07 08:42:26', 1),
(227, 2, 65, 147, 2, 'ES MUY BUENAA LA CLASE PERO PON ROBLOX EN LAS COMPUTADORAS PLIS, MENOS UNA ESTRELLA X ESO????', NULL, '2026-08-07 08:42:26', 1),
(228, 2, 66, 147, 1, 'bonita bendiciones k dios le bendiga', NULL, '2026-08-07 08:42:26', 1),
(229, 2, 61, 140, 3, 'enseña bien ,pero explice un poco mas con calma', NULL, '2026-08-07 08:42:45', 1),
(230, 2, 62, 140, 1, 'enseña muy bienn  ya que es muy paciente y explice despacio ?????????????????????????????????????????????????es la mejorr', NULL, '2026-08-07 08:42:45', 1),
(231, 2, 63, 140, 1, 'enseña muyy bienn????????', NULL, '2026-08-07 08:42:45', 1),
(232, 2, 64, 140, 2, 'me gustaria qu e usemos os utiles cad&lt;a uno ya que se acaban rapido pero enseññaaaa biennnn????????', NULL, '2026-08-07 08:42:45', 1),
(233, 2, 65, 140, 3, 'expliceee porque sale tal respuestaaa ????????pero enseña bien en roboticaaa:)', NULL, '2026-08-07 08:42:45', 1),
(234, 2, 66, 140, 1, 'enseñaaa muyyy biennn la palabra de Dios ????????????', NULL, '2026-08-07 08:42:45', 1),
(235, 3, 67, 152, 1, 'era buen profesor', NULL, '2026-11-30 08:50:38', 1),
(236, 3, 68, 152, 1, 'enseña bien', NULL, '2026-11-30 08:50:38', 1),
(237, 3, 69, 152, 1, 'ingles ........emparejo bien lols grupos', NULL, '2026-11-30 08:50:38', 1),
(238, 3, 70, 152, 2, '.............................................................................................................................................................................................................................................................................................................................................................hola', NULL, '2026-11-30 08:50:38', 1),
(239, 3, 71, 152, 1, 'nos deja jugarrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr .......', NULL, '2026-11-30 08:50:38', 1),
(240, 3, 72, 152, 1, 'enseña religion', NULL, '2026-11-30 08:50:38', 1),
(241, 3, 67, 148, 5, 'bueno en el momento de que el estuvo de profesor fue aburridaso pero a la vez divertido aunque no entendiamos tanto su clase porque lo explicaba muy rapido td bien porque se fue ?????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????????', NULL, '2026-11-30 08:53:57', 1),
(242, 3, 68, 148, 2, 'me encanta su clase, las dinamicas son divertidisimas pero aveces me aburro, aunque explica muy bien', NULL, '2026-11-30 08:53:57', 1),
(243, 3, 69, 148, 1, 'su clase es facil de comprender y me gustan las dinamicas q hace porque nos hace trabajar en equipo literalmente es una de mis clases favoritas', NULL, '2026-11-30 08:53:57', 1),
(244, 3, 70, 148, 1, 'me encanta la confianza q llegue a tener con la miss doris su clase es divertida y siempre nos hace reir', NULL, '2026-11-30 08:53:57', 1),
(245, 3, 71, 148, 1, 'su clase es de las mas cracks q pude tener 5 estrellas porque si, subanle el sueldo a este exitoso', NULL, '2026-11-30 08:53:57', 1),
(246, 3, 72, 148, 5, 'su clase es muy aburrida y se queja de todo si hacemos un ruidito ya nos esta gritando que aburrida dah ????????????????????????????????', NULL, '2026-11-30 08:53:57', 1),
(247, 3, 67, 157, 3, 'Todo bien profe pero el nuevo profe no nos da la respuesta de los simulacro solo eso me gustaba de usted JAJAJ', NULL, '2026-11-30 08:55:32', 1),
(248, 3, 68, 157, 1, 'Usted es muy amable y comprensiva y tiene mucha paciencia', NULL, '2026-11-30 08:55:32', 1),
(249, 3, 69, 157, 2, 'es buena, pero en todo el año casi ni hemos hecho ingles brou', NULL, '2026-11-30 08:55:32', 1),
(250, 3, 70, 157, 2, 'buena pero ya quiero k termine el año', NULL, '2026-11-30 08:55:32', 1),
(251, 3, 71, 157, 1, 'ES UN PROFESOR  CHEVERE (creo que no le gusta trabajar)', NULL, '2026-11-30 08:55:32', 1),
(252, 3, 72, 157, 5, 'lgbt+', NULL, '2026-11-30 08:55:32', 1),
(253, 3, 67, 149, 5, 'tu eres el six de mi seven.', NULL, '2026-11-30 08:57:07', 1),
(254, 3, 68, 149, 1, 'muy buena miss', NULL, '2026-11-30 08:57:07', 1),
(255, 3, 69, 149, 1, '?????? ????????', NULL, '2026-11-30 08:57:07', 1),
(256, 3, 70, 149, 1, '', NULL, '2026-11-30 08:57:07', 1),
(257, 3, 71, 149, 1, 'muy bien y deja jugar', NULL, '2026-11-30 08:57:07', 1),
(258, 3, 72, 149, 1, '??????? ????? ??????', NULL, '2026-11-30 08:57:07', 1),
(259, 3, 67, 153, 5, 'todo mal por q se fue y no enseñaba bien  ????', NULL, '2026-11-30 08:57:10', 1),
(260, 3, 68, 153, 1, 'es una miss buena y enseña bien tiene mucha comprension me gusta su forma de enseñar????', NULL, '2026-11-30 08:57:10', 1),
(261, 3, 69, 153, 1, 'es buena onda con nosotros y nos enseña bien es divertida', NULL, '2026-11-30 08:57:10', 1),
(262, 3, 70, 153, 1, 'en una buena miss es divertida muy amable y alegre la queremos mucho y enseña bien ????????', NULL, '2026-11-30 08:57:10', 1),
(263, 3, 71, 153, 1, 'me cae bien por q nos deja jugar y es divertido cae bien', NULL, '2026-11-30 08:57:10', 1),
(264, 3, 72, 153, 1, 'es una buena miss tbm sabe enseñar bien y es amable ?', NULL, '2026-11-30 08:57:10', 1),
(265, 3, 67, 151, 1, 'ENSEÑOO MUYYYYY BIEM ENTENDI TODA SU CLASE', NULL, '2026-11-30 08:57:23', 1),
(266, 3, 68, 151, 1, 'EXLICA SU CLASE MUY BIENN', NULL, '2026-11-30 08:57:23', 1),
(267, 3, 69, 151, 5, 'She does more exhibitions and Raz Kids than', NULL, '2026-11-30 08:57:23', 1),
(268, 3, 70, 151, 4, 'EXPLICA EL TEMA BIEN', NULL, '2026-11-30 08:57:23', 1),
(269, 3, 71, 151, 1, 'MUY BUEN PROFESORR', NULL, '2026-11-30 08:57:23', 1),
(270, 3, 72, 151, 1, 'ME GUSTA SU MANERA DE ENSEÑAR Y EXPLICAR', NULL, '2026-11-30 08:57:23', 1),
(271, 3, 67, 154, 1, 'que era el mejor profesor de la escuelaaaaaaaaaaaaaaaaaaaaaaaa    que dios lo bendiga.', NULL, '2026-11-30 08:57:24', 1),
(272, 3, 68, 154, 1, 'la miss enseña muyyyyyyyyy bien mas que todo historia y geografía y cívica  .', NULL, '2026-11-30 08:57:24', 1),
(273, 3, 69, 154, 3, 'gracias por enseñarnos en todo  de ingles.', NULL, '2026-11-30 08:57:24', 1),
(274, 3, 70, 154, 5, 'explica muy bien el tema  y nos hace reír.', NULL, '2026-11-30 08:57:24', 1),
(275, 3, 71, 154, 1, 'grac8ias por enseñarnos y hacernos reír.', NULL, '2026-11-30 08:57:24', 1),
(276, 3, 72, 154, 2, 'gracias por enseñarnos educación cristiana  .', NULL, '2026-11-30 08:57:24', 1),
(277, 3, 67, 156, 1, 'GRACIAS POR ENSEÑARME MUCHO  APRENDI RAPIDESES QUIMICA ETC GRAAAAAAAAAAAACCCCCIIIIIAS????????????????????????Enseñar es abrir caminos que otros recorrerán a su manera.\r\n\r\nUn gran maestro convierte la curiosidad en conocimiento.\r\n\r\nLa huella de un maestro permanece mucho después de terminar la clase.\r\n\r\nUn buen profesor no apaga preguntas, las convierte en caminos.', NULL, '2026-11-30 08:57:25', 1),
(278, 3, 68, 156, 3, 'GRACIAS POR HISTORIA Y NCIVICA ETC????', NULL, '2026-11-30 08:57:25', 1),
(279, 3, 69, 156, 3, 'GRACIAS POR ENSEÑARME ENGLISHEducation is not the filling of a pail, but the lighting of a fire. – W.B. Yeats\r\n(La educación no es llenar un cubo, sino encender un fuego.)\r\n\r\nThe best way to predict the future is to create it. – Peter Drucker\r\n(La mejor forma de prever el futuro es crearlo.)\r\n\r\nTeaching is the art of helping others discover what they already know. – Unknown\r\n(Enseñar es el arte de ayudar a otros a descubrir lo que ya saben.)\r\n\r\nA good teacher teaches the science of learning. – Ralph Waldo Emerson\r\n(Un buen maestro enseña la ciencia de aprender.)\r\n\r\nEducation is the most powerful weapon which you can use to change the world. – Mandela\r\n(La educación es el arma más poderosa que puedes usar para cambiar el mundo.)\r\n\r\nTeachers open the doors, but students step through. – Unknown\r\n(Los maestros abren las puertas, pero los estudiantes las cruzan.)\r\n\r\nLearning is a process of continuous discovery. – Unknown\r\n(Aprender es un proceso de descubrimiento continuo.)\r\n\r\nThe only thing we have to fear is fear itself. – Franklin D. Roosevelt\r\n(Lo único que tenemos que temer es el miedo mismo.)\r\n\r\nConsejo práctico:\r\nPara hacer el mensaje más personal, puedes añadir la frase en inglés seguida de su traducción al español, o combinarla con una nota breve en tu idioma, por ejemplo:\r\n&quot;Thank you for lighting the fire of curiosity in me. – Education is not the filling of a pail, but the lighting of a fire.&quot;', NULL, '2026-11-30 08:57:25', 1),
(280, 3, 70, 156, 5, 'GRACIAS POR TODO', NULL, '2026-11-30 08:57:25', 1),
(281, 3, 71, 156, 1, 'GRACIAS POR JUGAR Y HACERNOS REIR Y COMO JUGAR(?\'?\'?)????????????????????????????????????????????', NULL, '2026-11-30 08:57:25', 1),
(282, 3, 72, 156, 1, 'GRACISAS POR ENSEÑARME CON DIOS ????', NULL, '2026-11-30 08:57:25', 1),
(283, 3, 67, 150, 1, '', NULL, '2026-11-30 08:58:06', 1),
(284, 3, 68, 150, 1, '', NULL, '2026-11-30 08:58:06', 1),
(285, 3, 69, 150, 3, '', NULL, '2026-11-30 08:58:06', 1),
(286, 3, 70, 150, 2, '', NULL, '2026-11-30 08:58:06', 1),
(287, 3, 71, 150, 1, 'muy buen profesor nos deja jugar', NULL, '2026-11-30 08:58:06', 1),
(288, 3, 72, 150, 1, 'enseña muy bien', NULL, '2026-11-30 08:58:06', 1),
(289, 3, 67, 155, 5, 'six or seven fronts????????????????', NULL, '2026-11-30 08:58:56', 1),
(290, 3, 68, 155, 1, 'enseña bien miss gracias por ayudarnos en el examen????????', NULL, '2026-11-30 08:58:56', 1),
(291, 3, 69, 155, 1, 'Në shqip, ju lutem — mësojeni mirë.', NULL, '2026-11-30 08:58:56', 1),
(292, 3, 70, 155, 1, 'mis gacias por los momentos bonitos', NULL, '2026-11-30 08:58:56', 1),
(293, 3, 71, 155, 1, 'cayu prime????????????????', NULL, '2026-11-30 08:58:56', 1),
(294, 3, 72, 155, 1, 'gracias por predicarnos la palabra de DIOS', NULL, '2026-11-30 08:58:56', 1),
(295, 3, 67, 158, 1, 'muy buen profesor', NULL, '2026-12-03 11:26:46', 1),
(296, 3, 68, 158, 1, 'grasias por todo lo que nos as enseñado', NULL, '2026-12-03 11:26:46', 1),
(297, 3, 69, 158, 1, 'buena profesro de ingles', NULL, '2026-12-03 11:26:46', 1),
(298, 3, 70, 158, 1, 'enseña modales y como comunicarnos correctamente', NULL, '2026-12-03 11:26:46', 1),
(299, 3, 71, 158, 1, 'enseña bien', NULL, '2026-12-03 11:26:46', 1),
(300, 3, 72, 158, 1, 'que dios los vendiga a ustedes', NULL, '2026-12-03 11:26:46', 1),
(301, 3, 67, 161, 1, 'esmu obserbador para los alumnos por que cuando ve que una esta fruztrado loalluda a complender', NULL, '2026-12-03 11:26:54', 1),
(302, 3, 68, 161, 1, 'esmuy buena profesora nos guia y nos ayuda enlos problemas difisiles', NULL, '2026-12-03 11:26:54', 1),
(303, 3, 69, 161, 1, 'nos enseñabien y ayuda a aprender nuebos idiomas', NULL, '2026-12-03 11:26:54', 1),
(304, 3, 70, 161, 1, 'es admirable por que nos ayuda en los sinonimos e antonimos  y esamable con nosotros', NULL, '2026-12-03 11:26:54', 1),
(305, 3, 71, 161, 1, 'el profesor maco es muy inteligen nos enseña computacion y lorespeto muche', NULL, '2026-12-03 11:26:54', 1),
(306, 3, 72, 161, 1, 'nos enseña la pala bra de dios y es muy dibertido por que dios fue quien nos creo', NULL, '2026-12-03 11:26:54', 1),
(307, 3, 67, 162, 1, 'es un buen profesor', NULL, '2026-12-03 11:27:19', 1),
(308, 3, 68, 162, 1, 'es buena profesora y hace entender', NULL, '2026-12-03 11:27:19', 1),
(309, 3, 69, 162, 1, '', NULL, '2026-12-03 11:27:19', 1),
(310, 3, 70, 162, 2, 'si es buena profesora pero grita mucho', NULL, '2026-12-03 11:27:19', 1),
(311, 3, 71, 162, 1, 'es divertido', NULL, '2026-12-03 11:27:19', 1),
(312, 3, 72, 162, 1, 'me gusta como enseña', NULL, '2026-12-03 11:27:19', 1),
(313, 3, 67, 159, 3, 'me gusto que sea creativo y divertido', NULL, '2026-12-03 11:28:36', 1),
(314, 3, 68, 159, 1, 'me encanta su acttitud es muy buena enseñandoo', NULL, '2026-12-03 11:28:36', 1),
(315, 3, 69, 159, 2, 'me gusta su creatividad de estudiar', NULL, '2026-12-03 11:28:36', 1),
(316, 3, 70, 159, 3, 'me gusta su forma de ser aunque es un poco enojona', NULL, '2026-12-03 11:28:36', 1),
(317, 3, 71, 159, 1, 'me encanta su actitud cuando nos deja jugar el mejor', NULL, '2026-12-03 11:28:36', 1),
(318, 3, 72, 159, 5, 'no me gusta mucho muy mandona', NULL, '2026-12-03 11:28:36', 1),
(319, 3, 67, 160, 2, 'me gusta porque es divertido y explica bien', NULL, '2026-12-03 11:31:19', 1),
(320, 3, 68, 160, 1, 'me gusta porque nos ayuda en los problemas más difíciles y explica muy bien las clases', NULL, '2026-12-03 11:31:19', 1),
(321, 3, 69, 160, 1, 'no me gusta su clase, pero es buena y nos enseña bien el inglés', NULL, '2026-12-03 11:31:19', 1),
(322, 3, 70, 160, 1, 'me gusta sus clases, pero más me gusta plan lector porque enseña muy bien y es divertida.', NULL, '2026-12-03 11:31:19', 1),
(323, 3, 71, 160, 2, 'el profe marco es divertido, pero es muy serio', NULL, '2026-12-03 11:31:19', 1),
(324, 3, 72, 160, 1, 'me gusta sus clases de mis \r\nNorma porque cuando explica sobre el tema de la biblia le entiendo y es interesante', NULL, '2026-12-03 11:31:19', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `registro_utiles`
--

CREATE TABLE `registro_utiles` (
  `id` int(11) NOT NULL,
  `id_matricula` int(11) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `observaciones` text,
  `fechacreado` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `registro_utiles`
--

INSERT INTO `registro_utiles` (`id`, `id_matricula`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, '01 cuaderno decroly A4 forrado de color _____', '', '2026-01-14 11:52:46', 1),
(2, 1, '01 cuaderno personalizado (caratula entregara el colegio)', '', '2026-01-14 11:52:46', 1),
(3, 1, '01 folder todo papel grueso con liga', '', '2026-01-14 11:52:46', 1),
(4, 1, '01 caja de colores jumbo con su nombre', '', '2026-01-14 11:52:46', 1),
(5, 1, '02 caja de crayolas gruesas (una en su cartuchera y la otra se entrega)', '', '2026-01-14 11:52:46', 1),
(6, 1, '01 tijera punta roma', '', '2026-01-14 11:52:46', 1),
(7, 1, '01 punzón de mango de goma', '', '2026-01-14 11:52:46', 1),
(8, 1, '01 tabla para punzar', '', '2026-01-14 11:52:46', 1),
(9, 1, '400 hojas A3', '', '2026-01-14 11:52:46', 1),
(10, 1, '500 hojas A4', '', '2026-01-14 11:52:46', 1),
(11, 1, '01 block de papel arco iris', '', '2026-01-14 11:52:46', 1),
(12, 1, '20 imperdibles', '', '2026-01-14 11:52:46', 1),
(13, 1, '01 block de papel lustre grande', '', '2026-01-14 11:52:46', 1),
(14, 1, '01 block de cartulinas de colores grande Canson', '', '2026-01-14 11:52:46', 1),
(15, 1, '03 pliego de cartulina dúplex', '', '2026-01-14 11:52:46', 1),
(16, 1, '10 papelógrafos blancos', '', '2026-01-14 11:52:46', 1),
(17, 1, '02 papel crepe colores: _________', '', '2026-01-14 11:52:46', 1),
(18, 1, '02 limpiatipo', '', '2026-01-14 11:52:46', 1),
(19, 1, '02 masking tape grueso colores: ______', '', '2026-01-14 11:52:46', 1),
(20, 1, '02 cinta de embalaje transparente gruesa', '', '2026-01-14 11:52:46', 1),
(21, 1, '02 colas sintéticas con aplicador de 250 ml', '', '2026-01-14 11:52:46', 1),
(22, 1, '02 siliconas líquidas', '', '2026-01-14 11:52:46', 1),
(23, 1, '12 barras de silicona delgadas', '', '2026-01-14 11:52:46', 1),
(24, 1, '02 cajas de plastilina', '', '2026-01-14 11:52:46', 1),
(25, 1, '01 estuche de plumones delgados', '', '2026-01-14 11:52:46', 1),
(26, 1, '01 estuche de plumones gruesos x10', '', '2026-01-14 11:52:46', 1),
(27, 1, '02 pinceles N° 12', '', '2026-01-14 11:52:46', 1),
(28, 1, '01 taper #6', '', '2026-01-14 11:52:46', 1),
(29, 1, '01 témpera por 250 ml color ________', '', '2026-01-14 11:52:46', 1),
(30, 1, '05 micas', '', '2026-01-14 11:52:46', 1),
(31, 1, '1 metro de microporoso de color', '', '2026-01-14 11:52:46', 1),
(32, 1, '1 caja de chinche mariposa', '', '2026-01-14 11:52:46', 1),
(33, 1, '1/2 metro de microporoso con diseño', '', '2026-01-14 11:52:46', 1),
(34, 1, '12 chenille de colores', '', '2026-01-14 11:52:46', 1),
(35, 1, '01 sobre de lentejuelas de colores', '', '2026-01-14 11:52:46', 1),
(36, 1, '10 botones de colores medianos', '', '2026-01-14 11:52:46', 1),
(37, 1, '02 serpentinas', '', '2026-01-14 11:52:46', 1),
(38, 1, '01 bolsa de baja lengua', '', '2026-01-14 11:52:46', 1),
(39, 1, '01 bolsa de palitos de chupete', '', '2026-01-14 11:52:46', 1),
(40, 1, '01 bolsa de globos colores ________', '', '2026-01-14 11:52:46', 1),
(41, 1, '2 docenas de ganchos de ropa plástico', '', '2026-01-14 11:52:46', 1),
(42, 1, '2 paquetes de sorbetes', '', '2026-01-14 11:52:46', 1),
(43, 1, '1 hula hula', '', '2026-01-14 11:52:46', 1),
(44, 1, '1 pelota de trapo', '', '2026-01-14 11:52:46', 1),
(45, 1, '1 titere de peluche', '', '2026-01-14 11:52:46', 1),
(46, 1, '1 foto pasaporte', '', '2026-01-14 11:52:46', 1),
(47, 1, '2 ganchos percheros de plástico adhesivo', '', '2026-01-14 11:52:46', 1),
(48, 1, '1 metro de corrospun escarchado doble ancho color ____________', '', '2026-01-14 11:52:46', 1),
(49, 1, '2 Indelebles negros gruesos', '', '2026-01-14 11:52:46', 1),
(50, 1, '2 Indelebles negros delgados', '', '2026-01-14 11:52:46', 1),
(51, 1, '1 Cinta de agua gruesa color __________', '', '2026-01-14 11:52:46', 1),
(52, 1, '1 Hilo de pescar', '', '2026-01-14 11:52:46', 1),
(53, 1, '1 Ovillo de pabilo', '', '2026-01-14 11:52:46', 1),
(54, 1, '1 Tecnopor forrado', '', '2026-01-14 11:52:46', 1),
(55, 1, '1 Bolsa de Globos Nro. 9 (payaso) Color: __________', '', '2026-01-14 11:52:46', 1),
(56, 1, '1 Bolsa de Globos pencil de colores', '', '2026-01-14 11:52:46', 1),
(57, 1, '12 Paliglobos de colores', '', '2026-01-14 11:52:46', 1),
(58, 1, '12 Ojos movibles tamaño mediano', '', '2026-01-14 11:52:46', 1),
(59, 1, '1 Pincel N° 10', '', '2026-01-14 11:52:46', 1),
(60, 1, '1 Pincel N° 00', '', '2026-01-14 11:52:46', 1),
(61, 1, '1 Paleta para mezclar colores', '', '2026-01-14 11:52:46', 1),
(62, 1, '1 Envase de hisopos', '', '2026-01-14 11:52:46', 1),
(63, 1, '1 Mota para pizarra acrílica', '', '2026-01-14 11:52:46', 1),
(64, 1, '1 Fórmica tamaño A4 color blanco', '', '2026-01-14 11:52:46', 1),
(65, 1, '4 Plumones de pizarra acrílica (rojo, azul, negro y rojo)', '', '2026-01-14 11:52:46', 1),
(66, 1, 'platos 25', '', '2026-01-14 11:52:46', 1),
(67, 1, 'vasos 25', '', '2026-01-14 11:52:46', 1),
(68, 1, 'cucharitas 25', '', '2026-01-14 11:52:46', 1),
(69, 1, '01 balde de playgo con piezas grandes', '', '2026-01-14 11:52:46', 1),
(70, 1, '01 juego didáctico para su edad', '', '2026-01-14 11:52:46', 1),
(71, 1, '01 rompecabeza de encaje', '', '2026-01-14 11:52:46', 1),
(72, 1, '1 rompecabeza de 8 piezas grandes', '', '2026-01-14 11:52:46', 1),
(73, 1, '01 cuento grande plastificado', '', '2026-01-14 11:52:46', 1),
(74, 1, '01 títere de ______', '', '2026-01-14 11:52:46', 1),
(75, 1, '02 láminas de stickers motivadores', '', '2026-01-14 11:52:46', 1),
(76, 1, '10 chapas de color rojo, azul, amarillo y verde', '', '2026-01-14 11:52:46', 1),
(77, 1, '01 jabón líquido', '', '2026-01-14 11:52:46', 1),
(78, 1, '12 rollos de papel higiénico', '', '2026-01-14 11:52:46', 1),
(79, 1, '03 rollos de papel toalla JUMBO', '', '2026-01-14 11:52:46', 1),
(80, 1, '02 paquetes grandes de pañitos húmedos', '', '2026-01-14 11:52:46', 1),
(81, 1, '01 bolsa de pañitos amarillos para limpiar', '', '2026-01-14 11:52:46', 1),
(82, 1, '01 bolsa de algodón', '', '2026-01-14 11:52:46', 1),
(83, 1, '02 esponjas', '', '2026-01-14 11:52:46', 1),
(84, 1, '01 muda con su ropa con nombre', '', '2026-01-14 11:52:46', 1),
(85, 1, '(si usa pañal, traer para la semana)', '', '2026-01-14 11:52:46', 1),
(86, 1, '01 individual', '', '2026-01-14 11:52:46', 1),
(87, 1, '01 toalla de manos', '', '2026-01-14 11:52:46', 1),
(88, 2, '1 cuaderno triple max ? Comunicación', '', '2026-01-14 11:55:20', 1),
(89, 2, '1 cuaderno cuadrimax 2x2 ? Matemática', '', '2026-01-14 11:55:20', 1),
(90, 2, '1 FOLDER Raz. verbal ? Amarillo', '', '2026-01-14 11:55:20', 1),
(91, 2, '1 FOLDER Ciencia y ambiente ? verde', '', '2026-01-14 11:55:20', 1),
(92, 2, '1 FOLDER Personal social ? Azul', '', '2026-01-14 11:55:20', 1),
(93, 2, '1 FOLDER Educación cristiana ? Celeste', '', '2026-01-14 11:55:20', 1),
(94, 2, '1 millar de hojas bond A4', '', '2026-01-14 11:55:20', 1),
(95, 2, '1 block de papel lustre A3', '', '2026-01-14 11:55:20', 1),
(96, 2, '200 hojas de colores vibrantes / pasteles', '', '2026-01-14 11:55:20', 1),
(97, 2, '6 pliegos de papel crepé diferentes colores', '', '2026-01-14 11:55:20', 1),
(98, 2, '2 pliego de cartulina corrugada metálica', '', '2026-01-14 11:55:20', 1),
(99, 2, '3 pliegos de cartulina dúplex', '', '2026-01-14 11:55:20', 1),
(100, 2, '2 block de cartulina de colores A3 y blanco sin anillar y sin borde', '', '2026-01-14 11:55:20', 1),
(101, 2, '1 pliego de cartulina plastificada con diseño', '', '2026-01-14 11:55:20', 1),
(102, 2, '3 pliegos de cartulina blanca', '', '2026-01-14 11:55:20', 1),
(103, 2, 'Papelógrafos (5 blancos, 5 cuadriculados, 5 triple renglón y 5 papel kraft)', '', '2026-01-14 11:55:20', 1),
(104, 2, '3 cintas masking tape gruesa y una delgada)', '', '2026-01-14 11:55:20', 1),
(105, 2, '2 cintas embajale (una transparente y otra de color)', '', '2026-01-14 11:55:20', 1),
(106, 2, '2 cajas de plastilina (normal y fosforescente)', '', '2026-01-14 11:55:20', 1),
(107, 2, '1 goma de 250 g con aplicador', '', '2026-01-14 11:55:20', 1),
(108, 2, '1 témpera de 250 g color __________', '', '2026-01-14 11:55:20', 1),
(109, 2, '1 estuche de 12 plumones delgados', '', '2026-01-14 11:55:20', 1),
(110, 2, '1 estuche de 12 plumones gruesos', '', '2026-01-14 11:55:20', 1),
(111, 2, '1 caja de crayones gruesos', '', '2026-01-14 11:55:20', 1),
(112, 2, '3 frascos de silicona líquida 250 g c/u', '', '2026-01-14 11:55:20', 1),
(113, 2, '2 frascos de goma 250 ml', '', '2026-01-14 11:55:20', 1),
(114, 2, 'Paquete de micas A4 (10 unidades)', '', '2026-01-14 11:55:20', 1),
(115, 2, '1 juego didáctico de engranaje dentro de un taper o depósito con nombre', '', '2026-01-14 11:55:20', 1),
(116, 2, '2 pares de percheros', '', '2026-01-14 11:55:20', 1),
(117, 2, '3 paquetes de baja lengua (de colores y uno natural)', '', '2026-01-14 11:55:20', 1),
(118, 2, '1 tecnopor forrado para punzar tamaño A4', '', '2026-01-14 11:55:20', 1),
(119, 2, '1 punzón mango verde', '', '2026-01-14 11:55:20', 1),
(120, 2, '2 pinceles grueso tamaño 12 y delgado tamaño 3', '', '2026-01-14 11:55:20', 1),
(121, 2, '3 limpia tipos', '', '2026-01-14 11:55:20', 1),
(122, 2, '10 barras de silicona delgada', '', '2026-01-14 11:55:20', 1),
(123, 2, '1 paquete de serpentina', '', '2026-01-14 11:55:20', 1),
(124, 2, '1 bolsa de globos N° 9 color __________ y 12 pali globos', '', '2026-01-14 11:55:20', 1),
(125, 2, '1 pintura APU de color______ de 250', '', '2026-01-14 11:55:20', 1),
(126, 2, '2 paquetes de bolsas brillantes (20x30 y 14x20)', '', '2026-01-14 11:55:20', 1),
(127, 2, '8 plumones de pizarra de diferentes colores con punta gruesa', '', '2026-01-14 11:55:20', 1),
(128, 2, '1 bolsita de ojitos movibles medianos y grandes', '', '2026-01-14 11:55:20', 1),
(129, 2, '6 colores de cerámica granulada (20 grs)', '', '2026-01-14 11:55:20', 1),
(130, 2, '4 plumones delgados color negro (grueso y delgado)', '', '2026-01-14 11:55:20', 1),
(131, 2, '1 rompe cabeza de 20 o 30 piezas', '', '2026-01-14 11:55:20', 1),
(132, 2, '1 títeres de mano', '', '2026-01-14 11:55:20', 1),
(133, 2, '1 cuento clásico grande', '', '2026-01-14 11:55:20', 1),
(134, 2, '2 fine pen (azul, negro y verde)', '', '2026-01-14 11:55:20', 1),
(135, 2, '1 metro de microporoso escarchado ________', '', '2026-01-14 11:55:20', 1),
(136, 2, '1 metro de microporoso normal ________', '', '2026-01-14 11:55:20', 1),
(137, 2, '1 metro de corospum ________', '', '2026-01-14 11:55:20', 1),
(138, 2, '4 micas para laminar a4', '', '2026-01-14 11:55:20', 1),
(139, 2, '1 paquete de brochetas grandes y grueso', '', '2026-01-14 11:55:20', 1),
(140, 2, '50 platos descartables medianos', '', '2026-01-14 11:55:20', 1),
(141, 2, '50 cucharitas', '', '2026-01-14 11:55:20', 1),
(142, 2, '1 block stickers', '', '2026-01-14 11:55:20', 1),
(143, 2, '1 caja chinche mariposa', '', '2026-01-14 11:55:20', 1),
(144, 2, '2 mas king tape de color _________, _________', '', '2026-01-14 11:55:20', 1),
(145, 2, '1 paquete sorbete', '', '2026-01-14 11:55:20', 1),
(146, 2, '10 bolsas de papel blanco 27x15', '', '2026-01-14 11:55:20', 1),
(147, 2, '2 paquetes de chelines o limpiapipas (metálicos o simples)', '', '2026-01-14 11:55:20', 1),
(148, 2, '1 pote mediano de escarcha giratorio de varios colores', '', '2026-01-14 11:55:20', 1),
(149, 2, '1 individual', '', '2026-01-14 11:55:20', 1),
(150, 2, '1 set de sellos de esponjas para pintura', '', '2026-01-14 11:55:20', 1),
(151, 2, '1 madeja de lana grande color ________', '', '2026-01-14 11:55:20', 1),
(152, 2, '1 pote pequeño de papel contact', '', '2026-01-14 11:55:20', 1),
(153, 2, '1 ula ula', '', '2026-01-14 11:55:20', 1),
(154, 2, '1 pelota de trapo', '', '2026-01-14 11:55:20', 1),
(155, 2, '1 Biblia &quot;Amigo de Jesús&quot;', '', '2026-01-14 11:55:20', 1),
(156, 2, 'Colores Jumbo', '', '2026-01-14 11:55:20', 1),
(157, 2, '1 cartuchera (lápiz jumbo, borrador grande, tajador con depósito de orificio grande, tijera punta roma)', '', '2026-01-14 11:55:20', 1),
(158, 2, '(Los libros se adquieren en la institución)', '', '2026-01-14 11:55:20', 1),
(159, 2, 'Mandil de arte (se adquieren en la institución)', '', '2026-01-14 11:55:20', 1),
(160, 2, '4 sacos de color (8x15 cm) llenos de cereales color rojo, azul, amarillo, verde.', '', '2026-01-14 11:55:20', 1),
(161, 2, '1 poet spray', '', '2026-01-14 11:55:20', 1),
(162, 2, '2 paquetes de pañitos húmedos', '', '2026-01-14 11:55:20', 1),
(163, 2, '1 jabón líquido', '', '2026-01-14 11:55:20', 1),
(164, 2, '3 rollos de papel toalla', '', '2026-01-14 11:55:20', 1),
(165, 2, '3 paquetes de papel higiénico Noble (4 unidades)', '', '2026-01-14 11:55:20', 1),
(166, 2, '2 paños absorbentes', '', '2026-01-14 11:55:20', 1),
(167, 2, '1 limpiador de piso (líquido o spray)', '', '2026-01-14 11:55:20', 1),
(168, 2, '1 individual – bolsa de aseo con su nombre', '', '2026-01-14 11:55:20', 1),
(169, 2, 'Toalla con su sello y nombre del alumno', '', '2026-01-14 11:55:20', 1),
(170, 2, '1 tiza de colores (caja)', '', '2026-01-14 11:55:20', 1),
(171, 2, '1 pote de cerámica frío blanco', '', '2026-01-14 11:55:20', 1),
(172, 2, '2 pañuelos de 30x30 raso amarillo', '', '2026-01-14 11:55:20', 1),
(173, 2, '1 capa de alfiler', '', '2026-01-14 11:55:20', 1),
(174, 2, '6 bolsas lentejuelas grandes de colores', '', '2026-01-14 11:55:20', 1),
(175, 2, '25 botones tamaño 10 centímetros de colores diversos', '', '2026-01-14 11:55:20', 1),
(176, 3, '1 cuaderno triple max ? Comunicación', '', '2026-01-14 12:05:42', 1),
(177, 3, '1 cuaderno cuadrimax 2x2 ? Matemática', '', '2026-01-14 12:05:42', 1),
(178, 3, '1 FOLDER Raz. verbal ? Amarillo', '', '2026-01-14 12:05:42', 1),
(179, 3, '1 FOLDER Ciencia y ambiente ? verde', '', '2026-01-14 12:05:42', 1),
(180, 3, '1 FOLDER Personal social ? Azul', '', '2026-01-14 12:05:42', 1),
(181, 3, '1 FOLDER Educación cristiana ? Celeste', '', '2026-01-14 12:05:42', 1),
(182, 3, '1 millar de hojas bond A4', '', '2026-01-14 12:05:42', 1),
(183, 3, '1 block de papel lustre A3', '', '2026-01-14 12:05:42', 1),
(184, 3, '200 hojas de colores vibrantes / pasteles', '', '2026-01-14 12:05:42', 1),
(185, 3, '6 pliegos de papel crepé diferentes colores', '', '2026-01-14 12:05:42', 1),
(186, 3, '2 pliego de cartulina corrugada metálica', '', '2026-01-14 12:05:42', 1),
(187, 3, '3 pliegos de cartulina dúplex', '', '2026-01-14 12:05:42', 1),
(188, 3, '2 block de cartulina de colores A3 y blanco sin anillar y sin borde', '', '2026-01-14 12:05:42', 1),
(189, 3, '1 pliego de cartulina plastificada con diseño', '', '2026-01-14 12:05:42', 1),
(190, 3, '3 pliegos de cartulina blanca', '', '2026-01-14 12:05:42', 1),
(191, 3, 'Papelógrafos (5 blancos, 5 cuadriculados, 5 triple renglón y 5 papel kraft)', '', '2026-01-14 12:05:42', 1),
(192, 3, '3 cintas masking tape gruesa y una delgada)', '', '2026-01-14 12:05:42', 1),
(193, 3, '2 cintas embajale (una transparente y otra de color)', '', '2026-01-14 12:05:42', 1),
(194, 3, '2 cajas de plastilina (normal y fosforescente)', '', '2026-01-14 12:05:42', 1),
(195, 3, '1 goma de 250 g con aplicador', '', '2026-01-14 12:05:42', 1),
(196, 3, '1 témpera de 250 g color __________', '', '2026-01-14 12:05:42', 1),
(197, 3, '1 estuche de 12 plumones delgados', '', '2026-01-14 12:05:42', 1),
(198, 3, '1 estuche de 12 plumones gruesos', '', '2026-01-14 12:05:42', 1),
(199, 3, '1 caja de crayones gruesos', '', '2026-01-14 12:05:42', 1),
(200, 3, '3 frascos de silicona líquida 250 g c/u', '', '2026-01-14 12:05:42', 1),
(201, 3, '2 frascos de goma 250 ml', '', '2026-01-14 12:05:42', 1),
(202, 3, 'Paquete de micas A4 (10 unidades)', '', '2026-01-14 12:05:42', 1),
(203, 3, '1 juego didáctico de engranaje dentro de un taper o depósito con nombre', '', '2026-01-14 12:05:42', 1),
(204, 3, '2 pares de percheros', '', '2026-01-14 12:05:42', 1),
(205, 3, '3 paquetes de baja lengua (de colores y uno natural)', '', '2026-01-14 12:05:42', 1),
(206, 3, '1 tecnopor forrado para punzar tamaño A4', '', '2026-01-14 12:05:42', 1),
(207, 3, '1 punzón mango verde', '', '2026-01-14 12:05:42', 1),
(208, 3, '2 pinceles grueso tamaño 12 y delgado tamaño 3', '', '2026-01-14 12:05:42', 1),
(209, 3, '3 limpia tipos', '', '2026-01-14 12:05:42', 1),
(210, 3, '10 barras de silicona delgada', '', '2026-01-14 12:05:42', 1),
(211, 3, '1 paquete de serpentina', '', '2026-01-14 12:05:42', 1),
(212, 3, '1 bolsa de globos N° 9 color __________ y 12 pali globos', '', '2026-01-14 12:05:42', 1),
(213, 3, '1 pintura APU de color______ de 250', '', '2026-01-14 12:05:42', 1),
(214, 3, '2 paquetes de bolsas brillantes (20x30 y 14x20)', '', '2026-01-14 12:05:42', 1),
(215, 3, '8 plumones de pizarra de diferentes colores con punta gruesa', '', '2026-01-14 12:05:42', 1),
(216, 3, '1 bolsita de ojitos movibles medianos y grandes', '', '2026-01-14 12:05:42', 1),
(217, 3, '6 colores de cerámica granulada (20 grs)', '', '2026-01-14 12:05:42', 1),
(218, 3, '4 plumones delgados color negro (grueso y delgado)', '', '2026-01-14 12:05:42', 1),
(219, 3, '1 rompe cabeza de 20 o 30 piezas', '', '2026-01-14 12:05:42', 1),
(220, 3, '1 títeres de mano', '', '2026-01-14 12:05:42', 1),
(221, 3, '1 cuento clásico grande', '', '2026-01-14 12:05:42', 1),
(222, 3, '2 fine pen (azul, negro y verde)', '', '2026-01-14 12:05:42', 1),
(223, 3, '1 metro de microporoso escarchado ________', '', '2026-01-14 12:05:42', 1),
(224, 3, '1 metro de microporoso normal ________', '', '2026-01-14 12:05:42', 1),
(225, 3, '1 metro de corospum ________', '', '2026-01-14 12:05:42', 1),
(226, 3, '4 micas para laminar a4', '', '2026-01-14 12:05:42', 1),
(227, 3, '1 paquete de brochetas grandes y grueso', '', '2026-01-14 12:05:42', 1),
(228, 3, '50 platos descartables medianos', '', '2026-01-14 12:05:42', 1),
(229, 3, '50 cucharitas', '', '2026-01-14 12:05:42', 1),
(230, 3, '1 block stickers', '', '2026-01-14 12:05:42', 1),
(231, 3, '1 caja chinche mariposa', '', '2026-01-14 12:05:42', 1),
(232, 3, '2 mas king tape de color _________, _________', '', '2026-01-14 12:05:42', 1),
(233, 3, '1 paquete sorbete', '', '2026-01-14 12:05:42', 1),
(234, 3, '10 bolsas de papel blanco 27x15', '', '2026-01-14 12:05:42', 1),
(235, 3, '2 paquetes de chelines o limpiapipas (metálicos o simples)', '', '2026-01-14 12:05:42', 1),
(236, 3, '1 pote mediano de escarcha giratorio de varios colores', '', '2026-01-14 12:05:42', 1),
(237, 3, '1 individual', '', '2026-01-14 12:05:42', 1),
(238, 3, '1 set de sellos de esponjas para pintura', '', '2026-01-14 12:05:42', 1),
(239, 3, '1 madeja de lana grande color ________', '', '2026-01-14 12:05:42', 1),
(240, 3, '1 pote pequeño de papel contact', '', '2026-01-14 12:05:42', 1),
(241, 3, '1 ula ula', '', '2026-01-14 12:05:42', 1),
(242, 3, '1 pelota de trapo', '', '2026-01-14 12:05:42', 1),
(243, 3, '1 Biblia &quot;Amigo de Jesús&quot;', '', '2026-01-14 12:05:42', 1),
(244, 3, 'Colores Jumbo', '', '2026-01-14 12:05:42', 1),
(245, 3, '1 cartuchera (lápiz jumbo, borrador grande, tajador con depósito de orificio grande, tijera punta roma)', '', '2026-01-14 12:05:42', 1),
(246, 3, '(Los libros se adquieren en la institución)', '', '2026-01-14 12:05:42', 1),
(247, 3, 'Mandil de arte (se adquieren en la institución)', '', '2026-01-14 12:05:42', 1),
(248, 3, '4 sacos de color (8x15 cm) llenos de cereales color rojo, azul, amarillo, verde.', '', '2026-01-14 12:05:42', 1),
(249, 3, '1 poet spray', '', '2026-01-14 12:05:42', 1),
(250, 3, '2 paquetes de pañitos húmedos', '', '2026-01-14 12:05:42', 1),
(251, 3, '1 jabón líquido', '', '2026-01-14 12:05:42', 1),
(252, 3, '3 rollos de papel toalla', '', '2026-01-14 12:05:42', 1),
(253, 3, '3 paquetes de papel higiénico Noble (4 unidades)', '', '2026-01-14 12:05:42', 1),
(254, 3, '2 paños absorbentes', '', '2026-01-14 12:05:42', 1),
(255, 3, '1 limpiador de piso (líquido o spray)', '', '2026-01-14 12:05:42', 1),
(256, 3, '1 individual – bolsa de aseo con su nombre', '', '2026-01-14 12:05:42', 1),
(257, 3, 'Toalla con su sello y nombre del alumno', '', '2026-01-14 12:05:42', 1),
(258, 3, '1 tiza de colores (caja)', '', '2026-01-14 12:05:42', 1),
(259, 3, '1 pote de cerámica frío blanco', '', '2026-01-14 12:05:42', 1),
(260, 3, '2 pañuelos de 30x30 raso amarillo', '', '2026-01-14 12:05:42', 1),
(261, 3, '1 capa de alfiler', '', '2026-01-14 12:05:42', 1),
(262, 3, '6 bolsas lentejuelas grandes de colores', '', '2026-01-14 12:05:42', 1),
(263, 3, '25 botones tamaño 10 centímetros de colores diversos', '', '2026-01-14 12:05:42', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `registro_utiles_detalle`
--

CREATE TABLE `registro_utiles_detalle` (
  `id` int(11) NOT NULL,
  `id_matricula_detalle` int(11) NOT NULL,
  `id_registro_utiles` int(11) NOT NULL,
  `stock` int(11) NOT NULL,
  `observaciones` text,
  `fechacreado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `registro_utiles_detalle`
--

INSERT INTO `registro_utiles_detalle` (`id`, `id_matricula_detalle`, `id_registro_utiles`, `stock`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 22, 1, 0, '', '2026-11-26 10:53:58', 1),
(2, 22, 2, 0, '', '2026-11-26 10:53:58', 1),
(3, 22, 3, 0, '', '2026-11-26 10:53:58', 1),
(4, 22, 4, 0, '', '2026-11-26 10:53:58', 1),
(5, 22, 5, 0, '', '2026-11-26 10:53:58', 1),
(6, 22, 6, 0, '', '2026-11-26 10:53:58', 1),
(7, 22, 7, 0, '', '2026-11-26 10:53:58', 1),
(8, 22, 8, 0, '', '2026-11-26 10:53:58', 1),
(9, 22, 9, 0, '', '2026-11-26 10:53:58', 1),
(10, 22, 10, 0, '', '2026-11-26 10:53:58', 1),
(11, 22, 11, 0, '', '2026-11-26 10:53:58', 1),
(12, 22, 12, 0, '', '2026-11-26 10:53:58', 1),
(13, 22, 13, 0, '', '2026-11-26 10:53:58', 1),
(14, 22, 14, 0, '', '2026-11-26 10:53:58', 1),
(15, 22, 15, 0, '', '2026-11-26 10:53:58', 1),
(16, 22, 16, 0, '', '2026-11-26 10:53:58', 1),
(17, 22, 17, 0, '', '2026-11-26 10:53:58', 1),
(18, 22, 18, 0, '', '2026-11-26 10:53:58', 1),
(19, 22, 19, 0, '', '2026-11-26 10:53:58', 1),
(20, 22, 20, 0, '', '2026-11-26 10:53:58', 1),
(21, 22, 21, 0, '', '2026-11-26 10:53:58', 1),
(22, 22, 22, 0, '', '2026-11-26 10:53:58', 1),
(23, 22, 23, 0, '', '2026-11-26 10:53:58', 1),
(24, 22, 24, 0, '', '2026-11-26 10:53:58', 1),
(25, 22, 25, 0, '', '2026-11-26 10:53:58', 1),
(26, 22, 26, 0, '', '2026-11-26 10:53:58', 1),
(27, 22, 27, 0, '', '2026-11-26 10:53:58', 1),
(28, 22, 28, 0, '', '2026-11-26 10:53:58', 1),
(29, 22, 29, 0, '', '2026-11-26 10:53:58', 1),
(30, 22, 30, 0, '', '2026-11-26 10:53:58', 1),
(31, 22, 31, 0, '', '2026-11-26 10:53:58', 1),
(32, 22, 32, 0, '', '2026-11-26 10:53:58', 1),
(33, 22, 33, 0, '', '2026-11-26 10:53:58', 1),
(34, 22, 34, 0, '', '2026-11-26 10:53:58', 1),
(35, 22, 35, 0, '', '2026-11-26 10:53:58', 1),
(36, 22, 36, 0, '', '2026-11-26 10:53:58', 1),
(37, 22, 37, 0, '', '2026-11-26 10:53:58', 1),
(38, 22, 38, 0, '', '2026-11-26 10:53:58', 1),
(39, 22, 39, 0, '', '2026-11-26 10:53:58', 1),
(40, 22, 40, 0, '', '2026-11-26 10:53:58', 1),
(41, 22, 41, 0, '', '2026-11-26 10:53:58', 1),
(42, 22, 42, 0, '', '2026-11-26 10:53:58', 1),
(43, 22, 43, 0, '', '2026-11-26 10:53:58', 1),
(44, 22, 44, 0, '', '2026-11-26 10:53:58', 1),
(45, 22, 45, 0, '', '2026-11-26 10:53:58', 1),
(46, 22, 46, 0, '', '2026-11-26 10:53:58', 1),
(47, 22, 47, 0, '', '2026-11-26 10:53:58', 1),
(48, 22, 48, 0, '', '2026-11-26 10:53:58', 1),
(49, 22, 49, 0, '', '2026-11-26 10:53:58', 1),
(50, 22, 50, 0, '', '2026-11-26 10:53:58', 1),
(51, 22, 51, 0, '', '2026-11-26 10:53:58', 1),
(52, 22, 52, 0, '', '2026-11-26 10:53:58', 1),
(53, 22, 53, 0, '', '2026-11-26 10:53:58', 1),
(54, 22, 54, 0, '', '2026-11-26 10:53:58', 1),
(55, 22, 55, 0, '', '2026-11-26 10:53:58', 1),
(56, 22, 56, 0, '', '2026-11-26 10:53:58', 1),
(57, 22, 57, 0, '', '2026-11-26 10:53:58', 1),
(58, 22, 58, 0, '', '2026-11-26 10:53:58', 1),
(59, 22, 59, 0, '', '2026-11-26 10:53:58', 1),
(60, 22, 60, 0, '', '2026-11-26 10:53:58', 1),
(61, 22, 61, 0, '', '2026-11-26 10:53:58', 1),
(62, 22, 62, 0, '', '2026-11-26 10:53:58', 1),
(63, 22, 63, 0, '', '2026-11-26 10:53:58', 1),
(64, 22, 64, 0, '', '2026-11-26 10:53:58', 1),
(65, 22, 65, 0, '', '2026-11-26 10:53:58', 1),
(66, 22, 66, 0, '', '2026-11-26 10:53:58', 1),
(67, 22, 67, 0, '', '2026-11-26 10:53:58', 1),
(68, 22, 68, 0, '', '2026-11-26 10:53:58', 1),
(69, 22, 69, 0, '', '2026-11-26 10:53:58', 1),
(70, 22, 70, 0, '', '2026-11-26 10:53:58', 1),
(71, 22, 71, 0, '', '2026-11-26 10:53:58', 1),
(72, 22, 72, 0, '', '2026-11-26 10:53:58', 1),
(73, 22, 73, 0, '', '2026-11-26 10:53:58', 1),
(74, 22, 74, 0, '', '2026-11-26 10:53:58', 1),
(75, 22, 75, 0, '', '2026-11-26 10:53:58', 1),
(76, 22, 76, 0, '', '2026-11-26 10:53:58', 1),
(77, 22, 77, 0, '', '2026-11-26 10:53:58', 1),
(78, 22, 78, 0, '', '2026-11-26 10:53:58', 1),
(79, 22, 79, 0, '', '2026-11-26 10:53:58', 1),
(80, 22, 80, 0, '', '2026-11-26 10:53:58', 1),
(81, 22, 81, 0, '', '2026-11-26 10:53:58', 1),
(82, 22, 82, 0, '', '2026-11-26 10:53:58', 1),
(83, 22, 83, 0, '', '2026-11-26 10:53:58', 1),
(84, 22, 84, 0, '', '2026-11-26 10:53:58', 1),
(85, 22, 85, 0, '', '2026-11-26 10:53:58', 1),
(86, 22, 86, 0, '', '2026-11-26 10:53:58', 1),
(87, 22, 87, 0, '', '2026-11-26 10:53:58', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_alumno`
--

CREATE TABLE `usuario_alumno` (
  `id` int(11) NOT NULL,
  `id_apoderado` int(11) NOT NULL,
  `id_documento` int(11) NOT NULL,
  `numerodocumento` varchar(20) NOT NULL,
  `nombreyapellido` varchar(100) NOT NULL,
  `nacimiento` date DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `id_sexo` int(11) NOT NULL,
  `usuario` varchar(50) NOT NULL,
  `clave` varchar(255) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_alumno`
--

INSERT INTO `usuario_alumno` (`id`, `id_apoderado`, `id_documento`, `numerodocumento`, `nombreyapellido`, `nacimiento`, `telefono`, `id_sexo`, `usuario`, `clave`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 1, '93320382', 'VARGAS PONTE SOFIA CATALEYA', '2023-03-27', '', 2, '93320382', '93320382', '', '2026-01-05 16:50:28', 1),
(2, 3, 1, '90178071', 'SALVADOR LOARTE ANGELY CAMILA', '2017-04-14', '', 2, '90178071', '90178071', '', '2026-01-05 17:05:59', 1),
(3, 3, 1, '78637674', 'SALVADOR LOARTE JONATHAN BAHYRÓN', '2014-06-20', '', 1, '78637674', '78637674', '', '2026-01-05 17:08:15', 1),
(4, 4, 1, '79878771', 'ESPINOZA GARCIA ANGELO CAMILO', '2016-10-01', '', 1, '79878771', '79878771', '', '2026-01-05 18:50:51', 1),
(5, 5, 1, '92986466', 'ALBARRAN JARA LEONARDO ANDREE', '2022-07-22', '', 1, '92986466', '92986466', '', '2026-01-05 19:32:29', 1),
(6, 6, 1, '92611878', 'RIOS PEREIRA BEN JUDÁ', '2021-11-04', '', 1, '92611878', '92611878', '', '2026-01-05 19:36:31', 1),
(7, 6, 1, '78915280', 'RIOS PEREIRA VICTORIA ARIANA', '2015-01-08', '', 2, '78915280', '78915280', '', '2026-01-05 19:41:10', 1),
(8, 7, 1, '90259735', 'MEDINA FUENTES BRISTAN MILER', '2017-06-09', '', 1, '90259735', '90259735', '', '2026-01-05 20:04:51', 1),
(9, 8, 1, '79992036', 'ORE CARHUAS KALET EMANUEL', '2016-12-09', '', 1, '79992036', '79992036', '', '2026-01-06 16:46:28', 1),
(10, 9, 1, '79928099', 'REGALADO TITO ANGELA NADESKA', '2016-11-04', '', 2, '79928099', '79928099', '', '2026-01-06 16:53:17', 1),
(11, 10, 1, '79176666', 'OBREGON RISCO MIQUEAS SANTIAGO', '2015-06-27', '', 1, '79176666', '79176666', '', '2026-01-06 16:57:03', 1),
(12, 11, 1, '79011209', 'CONDORI PALACIOS THIAGO GABRIEL', '2015-03-05', '', 1, '79011209', '79011209', '', '2026-01-06 17:03:09', 1),
(13, 12, 1, '90495561', 'QUINTANA VARGAS MARIANO ESTIVEN', '2017-11-03', '', 1, '90495561', '90495561', '', '2026-01-06 17:04:44', 1),
(14, 13, 1, '78911962', 'COTRINA TORIBIO ZOE LUCIANA', '2014-12-28', '', 2, '78911962', '78911962', '', '2026-01-06 17:08:52', 1),
(15, 15, 1, '91521536', 'PACHECO TRUJILLO LIED MATHEO', '2019-09-17', '', 1, '91521536', '91521536', '', '2026-01-06 17:24:33', 1),
(16, 18, 1, '92756809', 'ZURITA GONZALES DYLAN VALENTINO', '2022-02-14', '', 1, '92756809', '92756809', '', '2026-01-07 14:39:06', 1),
(17, 19, 1, '91339973', 'PAREDES SAYO LUCIANA ALESSANDRA', '2019-05-20', '', 2, '91339973', '91339973', '', '2026-01-07 15:10:34', 1),
(18, 22, 1, '78820597', 'RAMOS DIONICIO ANDREA SAMANTHA', '2014-10-15', '', 2, '78820597', '78820597', '', '2026-01-13 14:29:48', 1),
(19, 23, 1, '78729458', 'CHUSDEN ARANA THIAGO JOSUE', '2014-07-05', '', 1, '78729458', '78729458', '', '2026-01-14 14:40:30', 1),
(20, 24, 1, '93171250', 'DIONICIO FLORES KAYLANI CATALINA', '2022-12-08', '', 2, '93171250', '93171250', '', '2026-01-15 14:47:22', 1),
(21, 29, 1, '92886672', 'CHUECHA FLORES ANDREW JASSIR GAEL', '2022-05-11', '', 1, '92886672', '92886672', '', '2026-01-22 14:00:53', 1),
(22, 30, 1, '93369922', 'ANAYA TORRES ALESSIA', '2023-05-03', '', 2, '93369922', '93369922', '', '2026-01-22 14:07:46', 1),
(23, 31, 1, '92970628', 'MEJIA HUACACOLQUE ANTONELLA MICHELL', '2022-07-10', '', 2, '92970628', '92970628', '', '2026-01-22 14:53:30', 1),
(24, 33, 1, '93115690', 'PONCE SANCHEZ FERNANDA LUANA', '2022-10-27', '', 2, '93115690', '93115690', '', '2026-01-22 16:43:51', 1),
(25, 34, 1, '93279128', 'POMALAZA VELIZ RAFAEL ESTEFANO', '2023-02-25', '', 1, '93279128', '93279128', '', '2026-01-22 17:28:50', 1),
(26, 32, 3, '003393507', 'CHAVEZ VENTURA IVANNA DEL CARMEN', '2014-11-29', '', 2, '003393507', '003393507', '', '2026-01-28 16:33:42', 1),
(27, 35, 1, '93496995', 'PALACIOS LLEMPEN ANTONELLA MILAGROS', '2023-08-09', '', 2, '93496995', '93496995', '', '2026-01-29 13:38:32', 1),
(28, 36, 1, '91647311', 'LLEMPEN MESTANZA THAIS ALEJANDRA', '2019-12-22', '', 2, '91647311', '91647311', '', '2026-01-29 13:43:48', 1),
(29, 37, 1, '81676649', 'VALLES FLORES ARIANA ALESSANDRA', '2014-07-26', '', 2, '81676649', '81676649', '', '2026-01-30 15:10:26', 1),
(30, 17, 1, '79038891', 'TELLO TORIBIO ORLANDO SAMIR', '2015-03-26', '', 1, '79038891', '79038891', '', '2026-01-31 17:35:00', 1),
(31, 40, 1, '90721032', 'AYESTA MOLINA DANNA ISABELLA', '2018-03-17', '', 2, '90721032', '90721032', '', '2026-01-31 17:44:10', 1),
(32, 41, 1, '78905918', 'OSORIO VALDIVIA ARHIAN ALEJANDRO', '2014-12-18', '', 1, '78905918', '78905918', '', '2026-01-31 18:15:29', 1),
(33, 27, 1, '91070331', 'BAZALAR EGOAVIL HASSAN EDUARDO', '2018-10-15', '', 1, '91070331', '91070331', '', '2026-02-02 16:13:15', 1),
(34, 46, 1, '93464819', 'DELGADO PALACIOS NICOLLE ISABELLA', '2023-07-14', '', 2, '93464819', '93464819', '', '2026-02-04 02:14:59', 1),
(35, 48, 1, '79084038', 'CARRIZO GRIMALDO ALFRED LYAM EMERICK', '2015-03-19', '', 1, '79084038', '79084038', '', '2026-02-05 17:03:36', 1),
(36, 49, 1, '79999511', 'URIBE MENDO MATTHEW BENJAMIN', '2016-11-19', '', 1, '79999511', '79999511', '', '2026-02-07 17:41:35', 1),
(37, 50, 1, '92272336', 'CASTILLO PALACIOS ALEXA LUHANA', '2021-03-15', '', 2, '92272336', '92272336', '', '2026-02-09 13:33:59', 1),
(38, 45, 1, '90726453', 'TANTARUNA CERVANTES SANTIAGO ALESSANDRO', '2018-04-03', '', 1, '90726453', '90726453', '', '2026-02-10 23:19:08', 1),
(39, 53, 1, '91968865', 'VELASCO MEZA JUAN IGNACIO', '2020-08-12', '', 1, '91968865', '91968865', '', '2026-02-10 23:35:05', 1),
(40, 55, 1, '93181643', 'MANCO SUAREZ ARIANNA MASSIEL', '2022-12-16', '', 2, '93181643', '93181643', '', '2026-02-11 16:04:53', 1),
(41, 44, 1, '92811886', 'REYNA LOPEZ JOAO JOSE', '2022-03-22', '', 1, '92811886', '92811886', '', '2026-02-11 20:10:39', 1),
(42, 42, 1, '91302412', 'URBAY PRADO LUKAS ALESSANDRO', '2019-04-27', '', 1, '91302412', '91302412', '', '2026-02-17 23:39:18', 1),
(43, 16, 1, '79738641', 'ROJAS SANCHO PABLO JEREMIAS', '2016-06-30', '', 1, '79738641', '79738641', '', '2026-02-17 23:41:57', 1),
(44, 56, 1, '90169771', 'VARGAS VARGAS IVANNA CLARISA', '2017-04-07', '', 2, '90169771', '90169771', '', '2026-02-17 23:58:18', 1),
(45, 57, 1, '91907638', 'CHAHUA CASO DANNA ROSMADILEY', '2020-06-27', '', 2, '91907638', '91907638', '', '2026-02-18 00:03:09', 1),
(46, 59, 1, '92797671', 'GARCIA PACHECO ADRIEL EZEQUIEL', '2022-03-13', '', 1, '92797671', '92797671', '', '2026-02-19 19:56:47', 1),
(47, 62, 1, '91340784', 'TORRES FERRER DAHELA RENATTA', '2019-09-03', '', 2, '91340784', '91340784', '', '2026-02-23 13:27:04', 1),
(48, 62, 1, '90702846', 'TORRES FERRER MILAN IGNACIO', '2018-03-25', '', 1, '90702846', '90702846', '', '2026-02-23 13:31:56', 1),
(49, 8, 1, '91970022', 'ORE CARHUAS MICAELA NOEMI', '2020-08-13', '', 2, '91970022', '91970022', '', '2026-02-23 16:48:44', 1),
(50, 63, 1, '93606186', 'HUIZA ORE NOAH SEBASTIAN', '2023-11-06', '', 1, '93606186', '93606186', '', '2026-02-23 16:56:29', 1),
(51, 64, 1, '93525710', 'SAAVEDRA GRANADOS ÁMBAR BELLA VICTORIA', '2023-09-02', '', 2, '93525710', '93525710', '', '2026-02-23 19:53:20', 1),
(52, 65, 1, '93230891', 'VILLACORTA TORRES LUNA BELEN MARINA', '2023-01-23', '', 2, '93230891', '93230891', '', '2026-02-23 20:01:20', 1),
(53, 66, 1, '90994341', 'QUISPE RIVAS SAMANTHA NATALIA', '2018-10-05', '', 2, '90994341', '90994341', '', '2026-02-24 02:09:02', 1),
(54, 68, 1, '90080462', 'AGUILAR HUAMANI LUIS MANOLO PELLÉ', '2017-02-07', '', 1, '90080462', '90080462', '', '2026-02-24 17:53:55', 1),
(55, 68, 1, '79216857', 'AGUILAR HUAMANI LUKA ESTEFFANO', '2015-07-18', '', 1, '79216857', '79216857', '', '2026-02-24 17:57:14', 1),
(56, 69, 1, '79602888', 'BENITES HUAMANI HAMZELL SALVADOR', '2016-03-30', '', 1, '79602888', '79602888', '', '2026-02-24 18:42:53', 1),
(57, 70, 1, '92055336', 'PORRAS ARCE DAMARIS NOEMI FRANCHESCA', '2020-10-10', '', 2, '92055336', '92055336', '', '2026-02-25 17:34:53', 1),
(58, 71, 1, '91601455', 'SOVERO PEREA NICOLAS FABRIZIO', '2019-11-20', '', 1, '91601455', '91601455', '', '2026-02-25 18:00:46', 1),
(59, 72, 1, '93479889', 'QUISPE MARQUEZ AITANA', '2023-07-26', '', 2, '93479889', '93479889', '', '2026-02-25 21:43:37', 1),
(60, 73, 1, '90076442', 'PAMPA DE LA CRUZ JHANLUCAS DAVID', '2017-02-12', '', 1, '90076442', '90076442', '', '2026-02-25 22:01:11', 1),
(61, 74, 1, '93399097', 'CHUTON GUTIERREZ MICHELLA ANNETH', '2023-05-25', '', 2, '93399097', '93399097', '', '2026-02-26 19:30:49', 1),
(62, 75, 1, '92721771', 'PALACIOS ACOSTA JEREMY ADRIEL', '2022-01-22', '', 1, '92721771', '92721771', '', '2026-02-26 22:21:10', 1),
(63, 76, 1, '92948624', 'VILLANUEVA VILLACORTA NATHAN JAFETH', '2022-06-24', '', 1, '92948624', '92948624', '', '2026-02-27 19:19:07', 1),
(64, 77, 1, '91614882', 'YACTAYO GARCIA ZITLIALI ISABEL', '2019-11-30', '', 2, '91614882', '91614882', '', '2026-02-27 19:31:36', 1),
(65, 77, 1, '90956431', 'GARCIA RAMOS ENRIQUE FRANYERI', '2018-09-09', '', 1, '90956431', '90956431', '', '2026-02-27 19:33:01', 1),
(66, 79, 1, '93100329', 'PACHAS HUAMAN LIAM EMMANUEL', '2022-10-15', '', 1, '93100329', '93100329', '', '2026-03-02 13:59:29', 1),
(67, 79, 1, '91255628', 'GOMEZ HUAMAN NAYTARA KIABETH', '2019-03-10', '', 2, '91255628', '91255628', '', '2026-03-02 14:01:21', 1),
(68, 78, 1, '93232677', 'GOMEZ POMALAZA DOMINICK EMILIANO ALFREDO', '2023-01-23', '', 1, '93232677', '93232677', '', '2026-03-03 15:36:42', 1),
(69, 80, 1, '90673410', 'BRICEÑO MALPARTIDA JHAYRO THIAGO CRISTHIAN', '2018-03-06', '', 1, '90673410', '90673410', '', '2026-03-03 16:32:42', 1),
(70, 69, 1, '92590945', 'JARA HUAMANI MAIA FE', '2021-10-20', '', 2, '92590945', '92590945', '', '2026-03-05 16:31:48', 1),
(71, 81, 1, '79897403', 'FIGUEROA LOPEZ JAAZIEL ESPERANZA', '2016-10-01', '', 2, '79897403', '79897403', '', '2026-03-05 22:41:51', 1),
(72, 82, 1, '92491480', 'MESTA ANAYA AINHOA SAYUMI', '2021-08-13', '', 2, '92491480', '92491480', '', '2026-03-06 12:39:48', 1),
(73, 83, 1, '91446533', 'CLEMENTE DE LA CRUZ LUCCAS BASTIAN', '2019-08-05', '', 1, '91446533', '91446533', '', '2026-03-06 17:07:36', 1),
(74, 83, 1, '90624332', 'CLEMENTE DE LA CRUZ MICAELLA VALENTINA', '2018-01-26', '', 2, '90624332', '90624332', '', '2026-03-06 17:10:08', 1),
(75, 84, 1, '91629214', 'CONDORI CANO ISRAEL BENJAMIN', '2019-12-10', '', 1, '91629214', '91629214', '', '2026-03-06 17:35:05', 1),
(76, 85, 1, '79177400', 'CARRILLO LOPEZ ANGELA YANCEL', '2015-06-12', '', 2, '79177400', '79177400', '', '2026-03-06 18:11:10', 1),
(77, 85, 1, '92182074', 'CARRILLO LOPEZ GIA PAOLA', '2021-01-06', '', 2, '92182074', '92182074', '', '2026-03-06 18:14:28', 1),
(78, 86, 1, '92803251', 'FERRER SAMAME STEFANO VALENTINO', '2022-03-17', '', 1, '92803251', '92803251', '', '2026-03-07 01:37:17', 1),
(79, 87, 1, '92821407', 'FLORES SHUPINGAHUA LUCIA SOFIA AURELIA', '2022-03-28', '', 2, '92821407', '92821407', '', '2026-03-07 01:42:57', 1),
(80, 88, 1, '79654643', 'MELGAREJO CABRERA ANTUANNETH CATALEYA INÉS', '2016-03-08', '', 2, '79654643', '79654643', '', '2026-03-10 12:51:59', 1),
(81, 88, 1, '78636373', 'MELGAREJO CABRERA RAMSÉS FELIPE TADEO', '2014-05-26', '', 1, '78636373', '78636373', '', '2026-03-10 12:54:03', 1),
(82, 85, 1, '78440084', 'CARRILLO LOPEZ AYELEEN FRANCHESCA', '2014-01-14', '', 2, '78440084', '78440084', '', '2026-03-12 18:21:05', 1),
(83, 89, 1, '94348733', 'PALPA BEDON AXEL MATEO', '2022-03-03', '', 1, '94348733', '94348733', '', '2026-03-12 18:27:43', 1),
(84, 90, 1, '90853191', 'YLLACONZA PEREZ FARIT JAYRON', '2018-06-19', '', 1, '90853191', '90853191', '', '2026-03-14 05:27:46', 1),
(85, 90, 1, '91887930', 'YLLACONZA PEREZ YERIK ANDRÉ', '2020-06-11', '', 1, '91887930', '91887930', '', '2026-03-14 05:29:43', 1),
(86, 90, 1, '91887942', 'YLLACONZA PEREZ ZAID GABRIEL', '2020-06-11', '', 1, '91887942', '91887942', '', '2026-03-14 05:31:21', 1),
(87, 52, 1, '91893278', 'DAVILA RODRIGUEZ SANTOS ISMAEL', '2020-06-16', '', 1, '91893278', '91893278', '', '2026-03-18 18:10:19', 1),
(88, 93, 1, '93716215', 'ESPINOZA QUISPE ROSA MARIA LEONOR', '2024-02-09', '', 2, '93716215', '93716215', '', '2026-03-23 18:22:32', 1),
(89, 94, 1, '77001827', 'ESCALERA ROMERO AITANA BEATRIZ', '2023-04-21', '', 2, '77001827', '77001827', '', '2026-03-26 17:55:37', 1),
(90, 95, 1, '90831399', 'CAMPOS ECHARRY DOMINIC ABDIEL', '2018-06-19', '', 2, '90831399', '90831399', '', '2026-04-01 15:29:41', 1),
(91, 96, 1, '92377439', 'FIGUEROA RIVERA XIANNA MIA', '2021-05-27', '', 2, '92377439', '92377439', '', '2026-04-17 16:22:36', 1),
(92, 97, 1, '92147937', 'DE LA CRUZ HILARIO KHALESSI FERNANDA APARICIA', '2020-12-10', '', 2, '92147937', '92147937', '', '2026-04-17 17:13:47', 1),
(93, 98, 1, '93438465', 'AURORA MALDONADO EMILIA ALESSIA', '2023-06-24', '', 2, '93438465', '93438465', '', '2026-05-04 17:09:44', 1),
(94, 99, 1, '93691087', 'RAMOS ABREGO CAMILLY EVANGELINE', '2024-01-19', '', 2, '93691087', '93691087', '', '2026-05-04 18:03:31', 1),
(95, 100, 1, '78348396', 'ARRISUEÑO VASQUEZ MIGUEL ANGEL NEYMAR', '2013-10-15', '', 1, '78348396', '78348396', '', '2026-05-21 18:32:43', 1),
(96, 101, 4, '20250195', 'AIRAM SUSEJ MORALES CARABALLO', '2024-05-31', '', 2, '20250195', '20250195', '', '2026-07-01 17:05:17', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_apoderado`
--

CREATE TABLE `usuario_apoderado` (
  `id` int(11) NOT NULL,
  `id_apoderado_tipo` int(11) NOT NULL,
  `id_documento` int(11) NOT NULL,
  `numerodocumento` varchar(20) NOT NULL,
  `nombreyapellido` varchar(100) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `usuario` varchar(50) NOT NULL,
  `clave` varchar(255) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_apoderado`
--

INSERT INTO `usuario_apoderado` (`id`, `id_apoderado_tipo`, `id_documento`, `numerodocumento`, `nombreyapellido`, `telefono`, `usuario`, `clave`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, 1, '46014535', 'ELSA ELVIRA PONTE SANTOS', '996568120', '46014535', '46014535', '', '2026-01-05 16:50:28', 1),
(2, 3, 1, '10509059', 'CECILIA ROSARIO MANRIQUE LOPEZ', '976300448', '10509059', '10509059', '', '2026-01-05 16:53:00', 1),
(3, 2, 1, '40865109', 'RUBEN SALVADOR MARENGO', '981959676', '40865109', '40865109', '', '2026-01-05 17:05:59', 1),
(4, 1, 1, '40148474', 'MELINDA GARCIA OLIVAS', '910873905', '40148474', '40148474', '', '2026-01-05 18:50:51', 1),
(5, 1, 1, '75962058', 'SHADDANA CANDY JARA ROSAS', '923192197', '75962058', '75962058', '985171060 PAPA', '2026-01-05 19:32:29', 1),
(6, 1, 1, '43289465', 'DAYSY BELGICA PEREIRA LOPEZ', '982525851', '43289465', '43289465', 'MIGUEL ANGEL RIOS CHIRINOS\r\nTELEF.: 992058931', '2026-01-05 19:36:31', 1),
(7, 1, 1, '75539860', 'KATIA NORCELIA FUENTES CHAVEZ', '901931165', '75539860', '75539860', '', '2026-01-05 20:04:51', 1),
(8, 1, 1, '41281051', 'MARIA DE LOS ANGELES CARHUAS YJUMA', '932262539', '41281051', '41281051', '', '2026-01-06 16:46:28', 1),
(9, 1, 1, '44372303', 'ELENA YSABEL TITO LUQUE', '991060291', '44372303', '44372303', '', '2026-01-06 16:53:16', 1),
(10, 3, 1, '10154401', 'MARGOT JULIANA GARCIA ALVARADO', '993983970', '10154401', '10154401', '', '2026-01-06 16:57:03', 1),
(11, 1, 1, '46936573', 'LISETH KATHERINE PALACIOS BERMUDEZ', '977164577', '46936573', '46936573', '', '2026-01-06 17:03:09', 1),
(12, 1, 1, '09616813', 'JUVENAL QUINTANA ALVAREZ', '991179293', '09616813', '09616813', '', '2026-01-06 17:04:44', 1),
(13, 1, 1, '41478915', 'DORIS TORIBIO DOMINGUEZ', '924609727', '41478915', '41478915', '', '2026-01-06 17:08:52', 1),
(14, 1, 1, '07125138', 'ELIZABETH FRANCISCA JIMENEZ IJUMA', '972255710', '07125138', '07125138', '', '2026-01-06 17:13:02', 1),
(15, 1, 1, '72979729', 'JACKELIN LISSET TRUJILLO HURTADO', '914012987', '72979729', '72979729', '', '2026-01-06 17:24:33', 1),
(16, 1, 1, '47708402', 'LAURA ANGELICA SANCHO ALCANTARA', '978673981', '47708402', '47708402', '', '2026-01-07 14:28:24', 1),
(17, 1, 1, '10508169', 'GENOVEVA TORIBIO DOMINGUEZ', '930502729', '10508169', '10508169', '', '2026-01-07 14:31:47', 1),
(18, 1, 1, '43184714', 'YURITSA ANTONIA GONZALES ALMIDON', '960623492', '43184714', '43184714', '955188598', '2026-01-07 14:39:06', 1),
(19, 1, 1, '10161788', 'INES SAYO ANAYA', '996627688', '10161788', '10161788', '', '2026-01-07 15:10:34', 1),
(20, 1, 1, '47216577', 'CARLA REYDELINDA RIOS VILLACORTA', '966948275', '47216577', '47216577', '', '2026-01-07 20:55:46', 1),
(21, 1, 1, '42817048', 'MARIA ELENA TITO QUISPE', '984034603', '42817048', '42817048', '', '2026-01-08 14:55:15', 1),
(22, 1, 1, '45337115', 'ELIZABETH ESTHER DIONICIO PONCE', '993322443', '45337115', '45337115', '', '2026-01-13 14:29:48', 1),
(23, 1, 1, '46591150', 'YANINA PAOLA ARANA NEYRA', '947046011', '46591150', '46591150', '', '2026-01-14 14:40:30', 1),
(24, 1, 1, '48865689', 'LISBETH DAYANA FLORES TRUJILLO', '993747432', '48865689', '48865689', 'PABLO CESAR DIONICIO PEREZ - 980712671', '2026-01-15 14:47:22', 1),
(25, 1, 1, '16023830', 'ROSARIO ELIZABETH HUERTA PALACIOS DE BLAS', '934293947', '16023830', '16023830', '', '2026-01-16 17:26:48', 1),
(26, 1, 1, '44636399', 'ROSA JOHANA MINA REYES', '924810456', '44636399', '44636399', '', '2026-01-19 15:45:38', 1),
(27, 1, 1, '72291208', 'SHEYLA WENDY EGOAVIL CRESPO', '917551077', '72291208', '72291208', 'PADRE : ALDO EDUARDO BAZALAR SIPAN\r\nTELEFONO : 995908255', '2026-01-20 15:02:58', 1),
(28, 1, 1, '71526094', 'KAREN KRISTEL CANO TAYPE', '935748538', '71526094', '71526094', '', '2026-01-20 19:28:45', 1),
(29, 1, 1, '46735666', 'CELIA GUILLERMINA FLORES ESPINOZA', '960615375', '46735666', '46735666', '', '2026-01-22 14:00:53', 1),
(30, 1, 1, '45492823', 'IVETTE TORRES MORALES', '940759322', '45492823', '45492823', '', '2026-01-22 14:07:46', 1),
(31, 1, 1, '44112417', 'WENDY STEFANNY HUACACOLQUE MORENO', '912648470', '44112417', '44112417', 'ALEX AMERICO HUACACOLQUE TORRES- 910084526', '2026-01-22 14:53:30', 1),
(32, 1, 3, '003968434', 'ZULEIDY CAROLINA VENTURA ZEA', '910063816', '003968434', '003968434', '', '2026-01-22 15:29:01', 1),
(33, 1, 1, '62734985', 'GREIDY NEIROBI SANCHEZ PEÑA', '984760642', '62734985', '62734985', '', '2026-01-22 16:43:51', 1),
(34, 1, 1, '46788043', 'MARJORIE VELIZ MIRANDA', '980495621', '46788043', '46788043', '', '2026-01-22 17:28:50', 1),
(35, 1, 1, '41182783', 'SINTIA MICAELA LLEMPEN OLIVERA', '991663801', '41182783', '41182783', '', '2026-01-29 13:38:32', 1),
(36, 1, 1, '41102080', 'MARIA ADELINDA MESTANZA SUAREZ', '990477169', '41102080', '41102080', '', '2026-01-29 13:43:48', 1),
(37, 1, 1, '41838172', 'ELIZABETH FLORES MELON', '970336147', '41838172', '41838172', '997236632 - ABUELITA - ENCARGADA', '2026-01-30 15:10:26', 1),
(38, 1, 1, '75679145', 'KIMBERLY NAYELLI HUAIRA PADILLA', '936065049', '75679145', '75679145', '', '2026-01-30 16:58:59', 1),
(39, 1, 1, '76217197', 'MARYCIELO NASHELI ESPINAL LEVANO', '968151666', '76217197', '76217197', '', '2026-01-30 17:08:35', 1),
(40, 1, 1, '43886356', 'GENY LAYCES MOLINA CHIRCCA', '999239205', '43886356', '43886356', '', '2026-01-31 17:44:10', 1),
(41, 1, 1, '45977821', 'ERLINDA MARIBEL VALDIVIA LOPEZ', '945535265', '45977821', '45977821', '', '2026-01-31 18:15:29', 1),
(42, 1, 1, '43629086', 'ANGELICA MARIELA PRADO NEYRA', '924339115', '43629086', '43629086', '', '2026-02-02 13:57:07', 1),
(43, 1, 1, '40908831', 'WUENDY KAREN CARDENAS MATOS', '993436180', '40908831', '40908831', '', '2026-02-02 17:00:51', 1),
(44, 1, 1, '43100208', 'EDITH YOLANDA LOPEZ CURE', '980602670', '43100208', '43100208', '', '2026-02-02 19:11:20', 1),
(45, 1, 1, '60773832', 'EMELY CERVANTES DE LA CRUZ', '912008608', '60773832', '60773832', 'Epifanía agustina de la cruz postillos 933245826 abuela\r\nCARLOS MENDOZA TORRES - 969717117- abuelo -', '2026-02-03 16:58:19', 1),
(46, 1, 1, '76643970', 'ISABEL NOEMI PALACIOS BERMUDEZ', '946656546', '76643970', '76643970', '', '2026-02-04 02:14:59', 1),
(47, 1, 1, '46409862', 'ANGIE CAROLEY TIRADO SUAREZ', '989509698', '46409862', '46409862', '', '2026-02-04 21:32:21', 1),
(48, 3, 1, '46016217', 'MILEIDY CAROL DESIREH GRIMALDO MATOS', '982913811', '46016217', '46016217', '', '2026-02-05 17:03:36', 1),
(49, 1, 1, '48085420', 'LIGUIA ELENA MENDO JUAPE', '904554626', '48085420', '48085420', '', '2026-02-07 17:41:35', 1),
(50, 1, 1, '44787577', 'EMELYN MILAGROS PALACIOS BERMUDEZ', '958156929', '44787577', '44787577', '', '2026-02-09 13:33:59', 1),
(51, 1, 1, '75656377', 'MARCIA JANELLI CHERO MONTES', '994070866', '75656377', '75656377', '', '2026-02-09 13:35:16', 1),
(52, 1, 1, '62602786', 'RUDDY MADELEY RODRIGUEZ MALPARTIDA', '968478290', '62602786', '62602786', '', '2026-02-09 20:12:34', 1),
(53, 1, 1, '41812264', 'MARILYN PAOLA MEZA VELAZCO', '967535724', '41812264', '41812264', '', '2026-02-10 23:35:05', 1),
(54, 1, 1, '46870829', 'YENY MARCELA NOEL CLERQUE', '976246137', '46870829', '46870829', '', '2026-02-11 13:14:33', 1),
(55, 1, 1, '72697045', 'WENDY JULIANA SUAREZ TERRONES', '915150897', '72697045', '72697045', '', '2026-02-11 16:04:53', 1),
(56, 1, 1, '43942807', 'NOEMI SANDRA VARGAS LOAYZA', '954780664', '43942807', '43942807', '', '2026-02-17 23:58:18', 1),
(57, 1, 1, '44173933', 'LADY YANET CASO HIDALGO', '934645705', '44173933', '44173933', '', '2026-02-18 00:03:09', 1),
(58, 1, 1, '42102415', 'DANISSE GIANCARLA SANCHEZ CORNEJO', '982750957', '42102415', '42102415', '', '2026-02-19 16:29:49', 1),
(59, 1, 1, '46623626', 'DORIS GIANINA PACHECO SIFUENTES', '978733540', '46623626', '46623626', '', '2026-02-19 19:56:47', 1),
(60, 1, 1, '44960462', 'JENNIFER ANAHY VIZCARRA FLORES DE PARI', '947278224', '44960462', '44960462', '', '2026-02-19 20:31:36', 1),
(61, 1, 1, '43656977', 'KARINA LICET OCHANTE HUYHUA', '940189176', '43656977', '43656977', '', '2026-02-19 20:39:15', 1),
(62, 1, 1, '44520410', 'EVELIN MARITZA FERRER TAFUR', '987499267', '44520410', '44520410', '', '2026-02-23 13:27:04', 1),
(63, 1, 1, '74495965', 'SANTA ESTHER ORE CARHUAS', '940943802', '74495965', '74495965', '', '2026-02-23 16:56:29', 1),
(64, 1, 1, '73253388', 'MARICIELO BELLALUZ GRANADOS MENDOZA', '912002840', '73253388', '73253388', '', '2026-02-23 19:53:20', 1),
(65, 1, 1, '72905676', 'NOEMY ESTER TORRES NORIEGA', '984370453', '72905676', '72905676', '', '2026-02-23 20:01:20', 1),
(66, 1, 1, '44345419', 'SUSANA VICTORIA RIVAS CORTEZ', '997838185', '44345419', '44345419', '', '2026-02-24 02:09:02', 1),
(67, 1, 1, '47875566', 'ERICKA EDITH CORREA ROJAS', '935168567', '47875566', '47875566', '', '2026-02-24 15:34:22', 1),
(68, 2, 1, '44965292', 'GIOMAYRA LISET HUAMANI PAZ', '956766743', '44965292', '44965292', '956766743 - MAMA - YOMAIRA HUAMANI\r\n+51 956 766 743', '2026-02-24 17:53:55', 1),
(69, 1, 1, '47792180', 'MARYORI MAYTE HUAMANI PAZ', '904782682', '47792180', '47792180', '', '2026-02-24 18:42:53', 1),
(70, 1, 1, '46102032', 'LESLY ESTEFANY ARCE MORENO', '991892068', '46102032', '46102032', '', '2026-02-25 17:34:53', 1),
(71, 1, 1, '46340294', 'CARMEN PEREA ALVAREZ', '997179976', '46340294', '46340294', '', '2026-02-25 18:00:46', 1),
(72, 1, 1, '76724518', 'MISHELL KARIN MARQUEZ TARAZONA', '946415968', '76724518', '76724518', '', '2026-02-25 21:43:37', 1),
(73, 1, 1, '10533208', 'BRIGIDA SABINA DE LA CRUZ VEGA', '947535752', '10533208', '10533208', '', '2026-02-25 22:01:11', 1),
(74, 1, 1, '48289080', 'BERENICE MILENA GUTIERREZ PEREDA', '936567136', '48289080', '48289080', '', '2026-02-26 19:30:49', 1),
(75, 2, 1, '42102440', 'JULIO JULIAN PALACIOS ALVARADO', '900500972', '42102440', '42102440', '', '2026-02-26 22:21:10', 1),
(76, 1, 1, '75921744', 'KEASY ISABEL VILLACORTA MALMA', '989968818', '75921744', '75921744', '', '2026-02-27 19:19:07', 1),
(77, 1, 1, '74834333', 'ANGIE FIORELLA GARCIA RAMOS', '927335199', '74834333', '74834333', '', '2026-02-27 19:31:36', 1),
(78, 1, 1, '48152891', 'NATALI STEFANI POMALAZA FERNANDEZ', '966306903', '48152891', '48152891', '', '2026-02-28 14:07:40', 1),
(79, 1, 1, '48624260', 'YAHAIRA NINOSHKA HUAMAN ROJAS', '955372719', '48624260', '48624260', '', '2026-03-02 13:59:29', 1),
(80, 1, 1, '72226583', 'CRISTHY ANAIS MALPARTIDA ALVARADO', '908528412', '72226583', '72226583', 'TIA\r\nROCIO ORIALIS VALVERDE TIBURCIO\r\n40235106\r\n988367562', '2026-03-03 16:32:42', 1),
(81, 1, 1, '10509031', 'GABY GIOVANNA LOPEZ CASO', '933898373', '10509031', '10509031', '', '2026-03-05 22:41:51', 1),
(82, 1, 1, '48600899', 'ALISSON VANESSA ANAYA RAMIREZ', '926355396', '48600899', '48600899', '', '2026-03-06 12:39:48', 1),
(83, 1, 1, '47508272', 'MAYRA MARIA DE LA CRUZ QUISPE', '921471260', '47508272', '47508272', '', '2026-03-06 17:07:36', 1),
(84, 2, 1, '42296861', 'JUAN CARLOS CONDORI TIPULA', '947798672', '42296861', '42296861', '', '2026-03-06 17:35:05', 1),
(85, 1, 1, '45759533', 'WENDY LIZETH LOPEZ ALEJOS', '984129181', '45759533', '45759533', '', '2026-03-06 18:11:10', 1),
(86, 1, 1, '45346233', 'MARILYN LESDDIE SAMAME ALVAREZ', '947207595', '45346233', '45346233', '', '2026-03-07 01:37:17', 1),
(87, 1, 1, '07150535', 'TEOFANES ONOFRE FLORES DIAZ', '916507178', '07150535', '07150535', '', '2026-03-07 01:42:57', 1),
(88, 1, 1, '40103192', 'BILMA CABRERA VIENA', '959326327', '40103192', '40103192', '', '2026-03-09 15:15:41', 1),
(89, 1, 1, '45191647', 'JACKELINE YOLANDA BEDON AGUIRRE', '942763200', '45191647', '45191647', '', '2026-03-12 18:27:43', 1),
(90, 1, 1, '43514230', 'CELIA PEREZ NOA', '934911576', '43514230', '43514230', '', '2026-03-14 05:27:46', 1),
(91, 1, 1, '99999999', 'ROSELIN GARCIA', '994955678', '99999999', '99999999', '', '2026-03-16 12:41:06', 1),
(92, 1, 1, '70053112', 'LOURDES YESENIA HURTADO CARBAJAL', '992282069', '70053112', '70053112', '', '2026-03-16 17:24:29', 1),
(93, 1, 1, '77228644', 'ARACELI KARLA QUISPE HUILLCA', '991148749', '77228644', '77228644', '', '2026-03-23 18:22:32', 1),
(94, 1, 1, '77001827', 'AIDA ROMERO CONDORI', '914403176', '77001827', '77001827', '', '2026-03-26 17:55:37', 1),
(95, 1, 3, '004543556', 'HAYDELYS FELICIDAD ECHARRY SANCHEZ', '941021071', '004543556', '004543556', '', '2026-04-01 15:29:41', 1),
(96, 1, 1, '63571516', 'NAYELI VERANIA RIVERA LEYVA', '937067494', '63571516', '63571516', '', '2026-04-17 16:22:36', 1),
(97, 1, 1, '46590372', 'MARLENI HILARIO SEBASTIAN', '993818939', '46590372', '46590372', '', '2026-04-17 17:13:47', 1),
(98, 1, 1, '41335767', 'DIANA ELIZABETH MALDONADO RIOS', '956507357', '41335767', '41335767', '', '2026-05-04 17:09:44', 1),
(99, 1, 1, '70764831', 'JUANA ABREGO CRUZ', '933505220', '70764831', '70764831', '', '2026-05-04 18:03:31', 1),
(100, 1, 1, '10815567', 'MARISOL VASQUEZ EVANGELISTA', '981984747', '10815567', '10815567', '', '2026-05-21 18:32:43', 1),
(101, 2, 4, '26678989', 'YEFFERSON ENRIQUE MORALES PEREZ', '913822744', '26678989', '26678989', '', '2026-07-01 17:05:17', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_apoderado_tipo`
--

CREATE TABLE `usuario_apoderado_tipo` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_apoderado_tipo`
--

INSERT INTO `usuario_apoderado_tipo` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'MADRE', '', '2025-12-27 06:55:02', 1),
(2, 'PADRE', '', '2025-12-27 06:55:07', 1),
(3, 'OTRO FAMILIAR', '', '2025-12-27 06:55:31', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_cargo`
--

CREATE TABLE `usuario_cargo` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_cargo`
--

INSERT INTO `usuario_cargo` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'DIRECTOR', '', '2025-12-27 07:13:32', 1),
(2, 'SUB DIRECTOR', '', '2025-12-27 07:13:41', 0),
(3, 'SECRETARIA', '', '2025-12-27 07:13:49', 0),
(4, 'DOCENTE', '', '2026-01-02 06:44:29', 1),
(5, 'APODERADO', '', '2026-01-02 06:44:40', 0),
(6, 'ALUMNO', '', '2026-01-02 06:46:44', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_cargo_menu`
--

CREATE TABLE `usuario_cargo_menu` (
  `id` int(11) NOT NULL,
  `id_usuario_cargo` int(11) NOT NULL,
  `id_usuario_menu` int(11) NOT NULL,
  `ingreso` tinyint(1) NOT NULL DEFAULT '0',
  `observaciones` varchar(255) DEFAULT NULL,
  `fechacreado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_cargo_menu`
--

INSERT INTO `usuario_cargo_menu` (`id`, `id_usuario_cargo`, `id_usuario_menu`, `ingreso`, `observaciones`, `fechacreado`, `estado`) VALUES
(73, 2, 1, 1, '', '2026-01-06 01:34:10', 0),
(74, 2, 2, 0, '', '2026-01-06 01:34:10', 0),
(75, 2, 3, 0, '', '2026-01-06 01:34:10', 0),
(76, 2, 4, 0, '', '2026-01-06 01:34:10', 0),
(77, 2, 5, 0, '', '2026-01-06 01:34:10', 0),
(78, 2, 6, 0, '', '2026-01-06 01:34:10', 0),
(79, 2, 7, 0, '', '2026-01-06 01:34:10', 0),
(80, 2, 8, 0, '', '2026-01-06 01:34:10', 0),
(81, 2, 9, 0, '', '2026-01-06 01:34:10', 0),
(118, 3, 1, 1, '', '2026-01-14 09:52:06', 0),
(119, 3, 2, 1, '', '2026-01-14 09:52:06', 0),
(120, 3, 3, 1, '', '2026-01-14 09:52:06', 0),
(121, 3, 4, 1, '', '2026-01-14 09:52:06', 0),
(122, 3, 5, 1, '', '2026-01-14 09:52:06', 0),
(123, 3, 6, 1, '', '2026-01-14 09:52:06', 0),
(124, 3, 7, 1, '', '2026-01-14 09:52:06', 0),
(125, 3, 8, 1, '', '2026-01-14 09:52:06', 0),
(126, 3, 9, 1, '', '2026-01-14 09:52:06', 0),
(127, 3, 10, 1, '', '2026-01-14 09:52:06', 0),
(158, 1, 1, 1, '', '2026-04-19 15:02:02', 1),
(159, 1, 2, 1, '', '2026-04-19 15:02:02', 1),
(160, 1, 3, 1, '', '2026-04-19 15:02:02', 1),
(161, 1, 4, 1, '', '2026-04-19 15:02:02', 1),
(162, 1, 5, 1, '', '2026-04-19 15:02:02', 1),
(163, 1, 6, 1, '', '2026-04-19 15:02:02', 1),
(164, 1, 7, 1, '', '2026-04-19 15:02:02', 1),
(165, 1, 8, 1, '', '2026-04-19 15:02:02', 1),
(166, 1, 9, 1, '', '2026-04-19 15:02:02', 1),
(167, 1, 10, 1, '', '2026-04-19 15:02:02', 1),
(168, 1, 11, 1, '', '2026-04-19 15:02:02', 1),
(224, 4, 1, 1, '', '2026-04-29 13:16:10', 1),
(225, 4, 2, 0, '', '2026-04-29 13:16:10', 1),
(226, 4, 3, 0, '', '2026-04-29 13:16:10', 1),
(227, 4, 4, 0, '', '2026-04-29 13:16:10', 1),
(228, 4, 5, 0, '', '2026-04-29 13:16:10', 1),
(229, 4, 6, 0, '', '2026-04-29 13:16:10', 1),
(230, 4, 7, 0, '', '2026-04-29 13:16:10', 1),
(231, 4, 8, 0, '', '2026-04-29 13:16:10', 1),
(232, 4, 9, 1, '', '2026-04-29 13:16:10', 1),
(233, 4, 10, 1, '', '2026-04-29 13:16:10', 1),
(234, 4, 11, 0, '', '2026-04-29 13:16:10', 1),
(257, 6, 1, 1, '', '2026-05-11 00:50:56', 1),
(258, 6, 2, 0, '', '2026-05-11 00:50:56', 1),
(259, 6, 3, 0, '', '2026-05-11 00:50:56', 1),
(260, 6, 4, 0, '', '2026-05-11 00:50:56', 1),
(261, 6, 5, 0, '', '2026-05-11 00:50:56', 1),
(262, 6, 6, 0, '', '2026-05-11 00:50:56', 1),
(263, 6, 7, 0, '', '2026-05-11 00:50:56', 1),
(264, 6, 8, 0, '', '2026-05-11 00:50:56', 1),
(265, 6, 9, 0, '', '2026-05-11 00:50:56', 1),
(266, 6, 10, 0, '', '2026-05-11 00:50:56', 1),
(267, 6, 11, 1, '', '2026-05-11 00:50:56', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_docente`
--

CREATE TABLE `usuario_docente` (
  `id` int(11) NOT NULL,
  `id_documento` int(11) NOT NULL,
  `numerodocumento` varchar(20) NOT NULL,
  `nombreyapellido` varchar(100) NOT NULL,
  `nacimiento` date NOT NULL,
  `id_estado_civil` int(11) NOT NULL,
  `id_sexo` int(11) NOT NULL,
  `direccion` varchar(255) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `correo` varchar(100) DEFAULT NULL,
  `id_cargo` int(11) NOT NULL,
  `id_tipo_contrato` int(11) DEFAULT NULL,
  `fechainicio` date NOT NULL,
  `fechafin` date DEFAULT NULL,
  `sueldo` decimal(10,2) NOT NULL,
  `cuentabancaria` varchar(20) DEFAULT NULL,
  `cuentainterbancaria` varchar(20) DEFAULT NULL,
  `sunat_ruc` varchar(11) DEFAULT NULL,
  `sunat_usuario` varchar(50) NOT NULL,
  `sunat_contraseña` varchar(255) NOT NULL,
  `usuario` varchar(50) NOT NULL,
  `clave` varchar(255) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_docente`
--

INSERT INTO `usuario_docente` (`id`, `id_documento`, `numerodocumento`, `nombreyapellido`, `nacimiento`, `id_estado_civil`, `id_sexo`, `direccion`, `telefono`, `correo`, `id_cargo`, `id_tipo_contrato`, `fechainicio`, `fechafin`, `sueldo`, `cuentabancaria`, `cuentainterbancaria`, `sunat_ruc`, `sunat_usuario`, `sunat_contraseña`, `usuario`, `clave`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 1, '10509059', 'CECILIA ROSARIO MANRIQUE LOPEZ', '1977-01-16', 2, 2, 'PROLONG. LAS GLADIOLAS MZ.X LT.12 EL ERMITAÑO', '976300448', '', 1, 1, '2026-01-01', '2026-12-31', '3500.00', '', '', '', '', '', '10509059', '10509059', '', '2026-01-05 16:43:51', 1),
(2, 1, '73937543', 'MARCO ANTONIO MANRIQUE VARILLAS', '1999-06-18', 1, 1, 'PROLONG. LAS GLADIOLAS MZ.X LT.12 EL ERMITAÑO', '994947452', 'MMANRIQUEVARILLAS25@GMAIL.COM', 1, 2, '2026-01-01', '2026-12-31', '1300.00', '', '', '', '', '', '73937543', '73937543', '', '2026-01-05 22:06:21', 1),
(3, 1, '09787440', 'SOLEDAD AMPARO MANRIQUE LOPEZ', '1972-03-10', 1, 2, 'PROLONG. LAS GLADIOLAS MZ.X LT.12 EL ERMITAÑO', '988321755', 'SOLEDADMANRIQUE72@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1130.00', '', '', '', '', '', '09787440', '09787440', '', '2026-03-06 19:37:08', 0),
(4, 1, '09049969', 'LUCERO DEL CARMEN MANRIQUE LOPEZ', '1966-12-09', 1, 2, 'PROLONG. LAS GLADIOLAS MZ.X LT.12 EL ERMITAÑO', '927703015', 'LUCEROMANRIQUELOPEZ@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1500.00', '', '', '', '', '', '09049969', '09049969', '', '2026-03-06 19:38:03', 1),
(5, 1, '70341484', 'MERCEDES ISABEL ALZAMORA NIZAMA', '1989-09-30', 1, 2, 'LOS CIPRECES 322', '976900682', 'MERIALZA30@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1300.00', '', '', '', '', '', '70341484', '70341484', '', '2026-03-06 19:38:20', 1),
(6, 1, '75582927', 'YOHANA BEATRIZ PABLO RENTERA', '1998-06-23', 1, 2, 'LOS CIPRESES 195', '975040986', 'BEATR34A@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1400.00', '', '', '', '', '', '75582927', '75582927', '', '2026-03-06 19:38:48', 1),
(7, 1, '10815567', 'MARISOL VASQUEZ EVANGELISTA', '1974-09-18', 1, 2, 'AV. 2 DE MARZO N° 267', '981984747', 'MICHEL9876.TEAM@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1500.00', '', '', '', '', '', '10815567', '10815567', '', '2026-03-13 17:10:24', 1),
(8, 3, '006913045', 'MARIA ALEXANDRA PEÑA BETANCOURT', '1976-11-23', 1, 2, 'CALLE MARACUYA N° 297', '983118922', '', 4, 1, '2026-03-09', '2026-12-31', '1130.00', '', '', '', '', '', '006913045', '006913045', '', '2026-03-13 17:10:32', 0),
(9, 1, '80228585', 'NORMA MOLINA CHIRCCA', '1979-08-24', 1, 2, 'PJE. RICARDO PALMA MZ R LT 1 SAN CAMILO', '995935692', 'NORMIS.25.5@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1700.00', '', '', '', '', '', '80228585', '80228585', '', '2026-03-13 17:10:50', 1),
(10, 1, '48600899', 'ALISSON VANESSA ANAYA RAMIREZ', '1994-08-06', 1, 2, 'AV. LOS JAZMINES N° 595', '926355396', 'AANAYA396@GMAIL.COM', 4, 2, '2026-01-01', '2026-12-31', '900.00', '', '', '', '', '', '48600899', '48600899', '', '2026-03-13 17:11:01', 1),
(11, 1, '70912332', 'ALEXANDER ABRAHAM GUEVARA MANRIQUE', '1993-08-30', 1, 1, 'PROLONG. LAS GLADIOLAS MZ.X LT.12 EL ERMITAÑO', '900010712', 'AGUEVARAMANRIQUE@GMAIL.COM', 4, 1, '2026-01-01', '2026-12-31', '1600.00', '', '', '', '', '', '70912332', '70912332', '', '2026-03-13 17:11:10', 1),
(12, 1, '10155530', 'DORIS BALVINA SERRANO CONTRERAS DE PEREZ', '1974-07-30', 1, 2, 'CALLE LAS AMAPOLAS N° 125', '958087333', 'DORISERRANOCONTRERAS2024@GMAIL.COM', 4, 2, '2026-01-01', '2026-12-31', '1600.00', '', '', '', '', '', '10155530', '10155530', '', '2026-03-13 17:11:20', 1),
(13, 1, '76638331', 'AMY DANIELA CHIRCCA MANRIQUE', '2004-08-17', 1, 2, 'AYMARAS 190 DPTO 104', '976363696', '', 4, 2, '2026-01-01', '2026-12-31', '500.00', '', '', '', '', '', '76638331', '76638331', '', '2026-04-07 18:57:52', 1),
(14, 1, '72481514', 'ABIGAIL ALEXANDRA MONZON NAUPARI', '2000-03-17', 1, 2, 'JR. VIRU 692', '960223228', '', 4, 2, '2026-01-01', '2026-12-31', '300.00', '', '', '', '', '', '72481514', '72481514', '', '2026-04-07 18:57:52', 1),
(15, 3, '003950701', 'FLORES VERA JOSEFINA DEL VALLE', '1985-09-08', 1, 2, 'PASAJE 6 DE JULIO N° 132', '938949701', '', 4, 2, '2026-01-01', '2026-12-31', '1000.00', '', '', '', '', '', '003950701', '003950701', '', '2026-04-07 18:57:52', 0),
(16, 1, '60312093', 'LILIANA MORI CUBAS', '2002-08-09', 1, 2, 'CALLE LOS NARANJOS 194', '976849941', '', 4, 2, '2026-01-01', '2026-12-31', '800.00', '', '', '', '', '', '60312093', '60312093', '', '2026-04-07 18:57:52', 0),
(17, 1, '70458550', 'MAYBEL ROSARIO CRUZ ARACA', '1997-06-03', 1, 2, 'PUEBLO JOVEN 3 DE OCTUBRE ZONA A COM 5 MZ D LT. 2-A', '997364985', 'MAYBELCRUZ127@GMAIL.COM', 4, 1, '2026-06-10', '2026-12-31', '1200.00', '', '', '', '', '', '70458550', '70458550', '', '2026-06-10 17:15:29', 0),
(18, 1, '42013423', 'LIZETH SILVIA ANDAZABAL CONTRERAS', '1983-03-29', 1, 2, 'CALLE LOS ARRAYANES 134', '900258219', 'VALVERDEANDAZABAL@GMAIL.COM', 4, 1, '2026-09-01', '2026-12-31', '1130.00', '', '', '', '', '', '42013423', '42013423', '', '2026-08-28 17:19:04', 0),
(19, 1, '45464900', 'SARAI ELIZABETH EFFIO VASQUEZ', '1988-05-16', 1, 2, '', '904007659', '', 4, 1, '2026-09-01', '2026-12-31', '1130.00', '', '', '', '', '', '45464900', '45464900', '', '2026-09-15 19:25:55', 1),
(20, 1, '43992757', 'ANTONIA SUVIATES MENDOZA', '1986-07-18', 1, 2, '', '983454289', '', 4, 2, '2026-06-01', '2026-12-31', '1000.00', '', '', '', '', '', '43992757', '43992757', '', '2026-09-29 15:45:28', 1),
(21, 1, '20419391', 'IRIS CRISTINA AQUINO ORTIZ', '1973-07-18', 1, 2, '', '908694228', '', 4, 2, '2026-06-01', '2026-12-31', '1000.00', '', '', '', '', '', '20419391', '20419391', '', '2026-09-29 15:45:28', 1),
(22, 1, '41694473', 'RICHARD PEREZ PORRAS', '1983-02-21', 1, 1, 'PSJ. HUARI 114 MZ. V LT 06 URB. MESA REDONDA', '993333517', 'RICHPP21@HOTMAIL.COM', 4, 2, '2026-10-19', '2026-12-31', '1130.00', '', '', '', '', '', '41694473', '41694473', '', '2026-10-29 13:10:22', 1),
(24, 1, '44038285', 'KATHERINE LUSETTE SOLIS SOLIS', '1986-09-03', 1, 2, '', '901968476', '', 4, 2, '2026-11-01', '2026-12-31', '1130.00', '', '', '', '', '', '44038285', '44038285', '', '2026-11-26 13:01:24', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_documento`
--

CREATE TABLE `usuario_documento` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_documento`
--

INSERT INTO `usuario_documento` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'DNI', '', '2025-12-27 06:53:05', 1),
(2, 'PASAPORTE', '', '2025-12-27 06:53:15', 1),
(3, 'CE', '', '2025-12-27 06:53:21', 1),
(4, 'CEDULA', '', '2026-07-01 16:41:12', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_estado_civil`
--

CREATE TABLE `usuario_estado_civil` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_estado_civil`
--

INSERT INTO `usuario_estado_civil` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'SOLTERO', '', '2025-12-27 06:53:35', 1),
(2, 'CASADO', '', '2025-12-27 06:53:42', 1),
(3, 'DIVORCIADO', '', '2025-12-27 06:53:50', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_menu`
--

CREATE TABLE `usuario_menu` (
  `id` int(11) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `icono` varchar(100) DEFAULT NULL,
  `ruta` varchar(200) DEFAULT NULL,
  `observaciones` text,
  `fechacreado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `usuario_menu`
--

INSERT INTO `usuario_menu` (`id`, `nombre`, `icono`, `ruta`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'INICIO', '', '../../Inicio/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(2, 'USUARIO', '', '../../Usuario/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(3, 'INSTITUCION', '', '../../Institucion/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(4, 'MATRICULA', '', '../../Matricula/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(5, 'MENSUALIDAD', '', '../../Mensualidad/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(6, 'FACTURACION', '', '../../Facturacion/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(7, 'DOCUMENTO', '', '../../Documento/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(8, 'ALMACEN', '', '../../Almacen/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(9, 'BIBLIOTECA', '', '../../Biblioteca/Vista/Escritorio.php', '', '2026-01-05 23:53:36', 1),
(10, 'REGISTRO', '', '../../Registro/Vista/Escritorio.php', '', '2026-01-14 09:51:56', 1),
(11, 'ALUMNO', '', '../../Alumno/Vista/Escritorio.php', '', '2026-04-19 15:01:41', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_sexo`
--

CREATE TABLE `usuario_sexo` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_sexo`
--

INSERT INTO `usuario_sexo` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'MASCULINO', '', '2025-12-27 06:54:02', 1),
(2, 'FEMENINO', '', '2025-12-27 06:54:10', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_tipo_contrato`
--

CREATE TABLE `usuario_tipo_contrato` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `observaciones` text,
  `fechacreado` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `usuario_tipo_contrato`
--

INSERT INTO `usuario_tipo_contrato` (`id`, `nombre`, `observaciones`, `fechacreado`, `estado`) VALUES
(1, 'PLANILLA', '', '2025-12-27 06:54:26', 1),
(2, 'HONORARIOS', '', '2025-12-27 06:54:37', 1);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `almacen_categoria`
--
ALTER TABLE `almacen_categoria`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `almacen_comprobante`
--
ALTER TABLE `almacen_comprobante`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `almacen_ingreso`
--
ALTER TABLE `almacen_ingreso`
  ADD PRIMARY KEY (`id`),
  ADD KEY `usuario_apoderado_id` (`usuario_apoderado_id`),
  ADD KEY `almacen_comprobante_id` (`almacen_comprobante_id`),
  ADD KEY `almacen_metodo_pago_id` (`almacen_metodo_pago_id`);

--
-- Indices de la tabla `almacen_ingreso_detalle`
--
ALTER TABLE `almacen_ingreso_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `almacen_ingreso_id` (`almacen_ingreso_id`),
  ADD KEY `almacen_producto_id` (`almacen_producto_id`);

--
-- Indices de la tabla `almacen_metodo_pago`
--
ALTER TABLE `almacen_metodo_pago`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `almacen_producto`
--
ALTER TABLE `almacen_producto`
  ADD PRIMARY KEY (`id`),
  ADD KEY `categoria_id` (`categoria_id`);

--
-- Indices de la tabla `almacen_salida`
--
ALTER TABLE `almacen_salida`
  ADD PRIMARY KEY (`id`),
  ADD KEY `usuario_apoderado_id` (`usuario_apoderado_id`),
  ADD KEY `almacen_comprobante_id` (`almacen_comprobante_id`),
  ADD KEY `almacen_metodo_pago_id` (`almacen_metodo_pago_id`);

--
-- Indices de la tabla `almacen_salida_detalle`
--
ALTER TABLE `almacen_salida_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `almacen_salida_id` (`almacen_salida_id`),
  ADD KEY `almacen_producto_id` (`almacen_producto_id`);

--
-- Indices de la tabla `biblioteca_libro`
--
ALTER TABLE `biblioteca_libro`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `biblioteca_retiro`
--
ALTER TABLE `biblioteca_retiro`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_biblioteca_retiro_codigo` (`codigo_retiro`),
  ADD KEY `usuario_docente_id` (`usuario_docente_id`),
  ADD KEY `fecha` (`fecha`),
  ADD KEY `idx_biblioteca_retiro_devuelto` (`devuelto`);

--
-- Indices de la tabla `biblioteca_retiro_detalle`
--
ALTER TABLE `biblioteca_retiro_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `biblioteca_retiro_id` (`biblioteca_retiro_id`),
  ADD KEY `biblioteca_libro_id` (`biblioteca_libro_id`);

--
-- Indices de la tabla `documento`
--
ALTER TABLE `documento`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_documento_responsable` (`id_documento_responsable`);

--
-- Indices de la tabla `documento_detalle`
--
ALTER TABLE `documento_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_matricula_detalle` (`id_matricula_detalle`),
  ADD KEY `id_documento` (`id_documento`);

--
-- Indices de la tabla `documento_responsable`
--
ALTER TABLE `documento_responsable`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `institucion`
--
ALTER TABLE `institucion`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_usuario_docente` (`id_usuario_docente`);

--
-- Indices de la tabla `institucion_grado`
--
ALTER TABLE `institucion_grado`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_institucion_nivel` (`id_institucion_nivel`);

--
-- Indices de la tabla `institucion_lectivo`
--
ALTER TABLE `institucion_lectivo`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_institucion` (`id_institucion`);

--
-- Indices de la tabla `institucion_nivel`
--
ALTER TABLE `institucion_nivel`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_institucion_lectivo` (`id_institucion_lectivo`);

--
-- Indices de la tabla `institucion_seccion`
--
ALTER TABLE `institucion_seccion`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_institucion_grado` (`id_institucion_grado`);

--
-- Indices de la tabla `institucion_validacion`
--
ALTER TABLE `institucion_validacion`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `matricula`
--
ALTER TABLE `matricula`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_institucion_seccion` (`id_institucion_seccion`),
  ADD KEY `id_usuario_docente` (`id_usuario_docente`);

--
-- Indices de la tabla `matricula_categoria`
--
ALTER TABLE `matricula_categoria`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `matricula_cobro`
--
ALTER TABLE `matricula_cobro`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `matricula_cobro_detalle`
--
ALTER TABLE `matricula_cobro_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_matricula_cobro_detalle_cobro` (`matricula_cobro_id`),
  ADD KEY `fk_matricula_cobro_detalle_mes` (`matricula_mes_id`);

--
-- Indices de la tabla `matricula_detalle`
--
ALTER TABLE `matricula_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_matricula_detalle_matricula` (`id_matricula`),
  ADD KEY `fk_matricula_detalle_matricula_categoria` (`id_matricula_categoria`),
  ADD KEY `fk_matricula_detalle_usuario_apoderado` (`id_usuario_apoderado`),
  ADD KEY `fk_matricula_detalle_usuario_alumno` (`id_usuario_alumno`),
  ADD KEY `fk_matricula_detalle_usuario_apoderado_referido` (`id_usuario_apoderado_referido`);

--
-- Indices de la tabla `matricula_mes`
--
ALTER TABLE `matricula_mes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_matricula_mes_institucion_lectivo` (`institucion_lectivo_id`);

--
-- Indices de la tabla `matricula_metodo_pago`
--
ALTER TABLE `matricula_metodo_pago`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `matricula_monto`
--
ALTER TABLE `matricula_monto`
  ADD PRIMARY KEY (`id`),
  ADD KEY `matricula_id` (`matricula_id`),
  ADD KEY `matricula_cobro_id` (`matricula_cobro_id`);

--
-- Indices de la tabla `matricula_pago`
--
ALTER TABLE `matricula_pago`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_matricula_pago_matricula_detalle` (`id_matricula_detalle`),
  ADD KEY `fk_matricula_pago_metodo_pago` (`id_matricula_metodo_pago`);

--
-- Indices de la tabla `mensualidad_detalle`
--
ALTER TABLE `mensualidad_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_matricula_detalle` (`id_matricula_detalle`),
  ADD KEY `matricula_mes_id` (`matricula_mes_id`);

--
-- Indices de la tabla `registro_encuesta_alumno`
--
ALTER TABLE `registro_encuesta_alumno`
  ADD PRIMARY KEY (`id`),
  ADD KEY `encuesta_general_id` (`encuesta_general_id`),
  ADD KEY `matricula_detalle_id` (`matricula_detalle_id`);

--
-- Indices de la tabla `registro_encuesta_docentes`
--
ALTER TABLE `registro_encuesta_docentes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `encuesta_general_id` (`encuesta_general_id`),
  ADD KEY `usuario_docente_id` (`usuario_docente_id`);

--
-- Indices de la tabla `registro_encuesta_general`
--
ALTER TABLE `registro_encuesta_general`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `registro_encuesta_registro`
--
ALTER TABLE `registro_encuesta_registro`
  ADD PRIMARY KEY (`id`),
  ADD KEY `encuesta_general_id` (`encuesta_general_id`),
  ADD KEY `encuesta_docente_id` (`encuesta_docente_id`),
  ADD KEY `encuesta_alumno_id` (`encuesta_alumno_id`);

--
-- Indices de la tabla `registro_utiles`
--
ALTER TABLE `registro_utiles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_registro_utiles_matricula` (`id_matricula`);

--
-- Indices de la tabla `registro_utiles_detalle`
--
ALTER TABLE `registro_utiles_detalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_registro_utiles_detalle_matricula_detalle` (`id_matricula_detalle`),
  ADD KEY `fk_registro_utiles_detalle_registro_utiles` (`id_registro_utiles`);

--
-- Indices de la tabla `usuario_alumno`
--
ALTER TABLE `usuario_alumno`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_apoderado` (`id_apoderado`),
  ADD KEY `id_documento` (`id_documento`),
  ADD KEY `id_sexo` (`id_sexo`);

--
-- Indices de la tabla `usuario_apoderado`
--
ALTER TABLE `usuario_apoderado`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_apoderado_tipo` (`id_apoderado_tipo`),
  ADD KEY `id_documento` (`id_documento`);

--
-- Indices de la tabla `usuario_apoderado_tipo`
--
ALTER TABLE `usuario_apoderado_tipo`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuario_cargo`
--
ALTER TABLE `usuario_cargo`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuario_cargo_menu`
--
ALTER TABLE `usuario_cargo_menu`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_usuario_cargo_menu_cargo` (`id_usuario_cargo`),
  ADD KEY `fk_usuario_cargo_menu_menu` (`id_usuario_menu`);

--
-- Indices de la tabla `usuario_docente`
--
ALTER TABLE `usuario_docente`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_documento` (`id_documento`),
  ADD KEY `id_estado_civil` (`id_estado_civil`),
  ADD KEY `id_cargo` (`id_cargo`),
  ADD KEY `id_tipo_contrato` (`id_tipo_contrato`),
  ADD KEY `id_sexo` (`id_sexo`);

--
-- Indices de la tabla `usuario_documento`
--
ALTER TABLE `usuario_documento`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuario_estado_civil`
--
ALTER TABLE `usuario_estado_civil`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuario_menu`
--
ALTER TABLE `usuario_menu`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuario_sexo`
--
ALTER TABLE `usuario_sexo`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuario_tipo_contrato`
--
ALTER TABLE `usuario_tipo_contrato`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `almacen_categoria`
--
ALTER TABLE `almacen_categoria`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `almacen_comprobante`
--
ALTER TABLE `almacen_comprobante`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `almacen_ingreso`
--
ALTER TABLE `almacen_ingreso`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT de la tabla `almacen_ingreso_detalle`
--
ALTER TABLE `almacen_ingreso_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=85;

--
-- AUTO_INCREMENT de la tabla `almacen_metodo_pago`
--
ALTER TABLE `almacen_metodo_pago`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `almacen_producto`
--
ALTER TABLE `almacen_producto`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=80;

--
-- AUTO_INCREMENT de la tabla `almacen_salida`
--
ALTER TABLE `almacen_salida`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=207;

--
-- AUTO_INCREMENT de la tabla `almacen_salida_detalle`
--
ALTER TABLE `almacen_salida_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=365;

--
-- AUTO_INCREMENT de la tabla `biblioteca_libro`
--
ALTER TABLE `biblioteca_libro`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=844;

--
-- AUTO_INCREMENT de la tabla `biblioteca_retiro`
--
ALTER TABLE `biblioteca_retiro`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `biblioteca_retiro_detalle`
--
ALTER TABLE `biblioteca_retiro_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `documento`
--
ALTER TABLE `documento`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `documento_detalle`
--
ALTER TABLE `documento_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=229;

--
-- AUTO_INCREMENT de la tabla `documento_responsable`
--
ALTER TABLE `documento_responsable`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `institucion`
--
ALTER TABLE `institucion`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `institucion_grado`
--
ALTER TABLE `institucion_grado`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `institucion_lectivo`
--
ALTER TABLE `institucion_lectivo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `institucion_nivel`
--
ALTER TABLE `institucion_nivel`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `institucion_seccion`
--
ALTER TABLE `institucion_seccion`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `institucion_validacion`
--
ALTER TABLE `institucion_validacion`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `matricula`
--
ALTER TABLE `matricula`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `matricula_categoria`
--
ALTER TABLE `matricula_categoria`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `matricula_cobro`
--
ALTER TABLE `matricula_cobro`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `matricula_cobro_detalle`
--
ALTER TABLE `matricula_cobro_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=67;

--
-- AUTO_INCREMENT de la tabla `matricula_detalle`
--
ALTER TABLE `matricula_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=97;

--
-- AUTO_INCREMENT de la tabla `matricula_mes`
--
ALTER TABLE `matricula_mes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `matricula_metodo_pago`
--
ALTER TABLE `matricula_metodo_pago`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `matricula_monto`
--
ALTER TABLE `matricula_monto`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=177;

--
-- AUTO_INCREMENT de la tabla `matricula_pago`
--
ALTER TABLE `matricula_pago`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=97;

--
-- AUTO_INCREMENT de la tabla `mensualidad_detalle`
--
ALTER TABLE `mensualidad_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=961;

--
-- AUTO_INCREMENT de la tabla `registro_encuesta_alumno`
--
ALTER TABLE `registro_encuesta_alumno`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=163;

--
-- AUTO_INCREMENT de la tabla `registro_encuesta_docentes`
--
ALTER TABLE `registro_encuesta_docentes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=73;

--
-- AUTO_INCREMENT de la tabla `registro_encuesta_general`
--
ALTER TABLE `registro_encuesta_general`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `registro_encuesta_registro`
--
ALTER TABLE `registro_encuesta_registro`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=325;

--
-- AUTO_INCREMENT de la tabla `registro_utiles`
--
ALTER TABLE `registro_utiles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=264;

--
-- AUTO_INCREMENT de la tabla `registro_utiles_detalle`
--
ALTER TABLE `registro_utiles_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=88;

--
-- AUTO_INCREMENT de la tabla `usuario_alumno`
--
ALTER TABLE `usuario_alumno`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=97;

--
-- AUTO_INCREMENT de la tabla `usuario_apoderado`
--
ALTER TABLE `usuario_apoderado`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=102;

--
-- AUTO_INCREMENT de la tabla `usuario_apoderado_tipo`
--
ALTER TABLE `usuario_apoderado_tipo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `usuario_cargo`
--
ALTER TABLE `usuario_cargo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `usuario_cargo_menu`
--
ALTER TABLE `usuario_cargo_menu`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=268;

--
-- AUTO_INCREMENT de la tabla `usuario_docente`
--
ALTER TABLE `usuario_docente`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT de la tabla `usuario_documento`
--
ALTER TABLE `usuario_documento`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `usuario_estado_civil`
--
ALTER TABLE `usuario_estado_civil`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `usuario_menu`
--
ALTER TABLE `usuario_menu`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `usuario_sexo`
--
ALTER TABLE `usuario_sexo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `usuario_tipo_contrato`
--
ALTER TABLE `usuario_tipo_contrato`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `almacen_ingreso`
--
ALTER TABLE `almacen_ingreso`
  ADD CONSTRAINT `almacen_ingreso_ibfk_1` FOREIGN KEY (`usuario_apoderado_id`) REFERENCES `usuario_apoderado` (`id`),
  ADD CONSTRAINT `almacen_ingreso_ibfk_2` FOREIGN KEY (`almacen_comprobante_id`) REFERENCES `almacen_comprobante` (`id`),
  ADD CONSTRAINT `almacen_ingreso_ibfk_3` FOREIGN KEY (`almacen_metodo_pago_id`) REFERENCES `almacen_metodo_pago` (`id`);

--
-- Filtros para la tabla `almacen_ingreso_detalle`
--
ALTER TABLE `almacen_ingreso_detalle`
  ADD CONSTRAINT `almacen_ingreso_detalle_ibfk_1` FOREIGN KEY (`almacen_ingreso_id`) REFERENCES `almacen_ingreso` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `almacen_ingreso_detalle_ibfk_2` FOREIGN KEY (`almacen_producto_id`) REFERENCES `almacen_producto` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `almacen_producto`
--
ALTER TABLE `almacen_producto`
  ADD CONSTRAINT `almacen_producto_ibfk_1` FOREIGN KEY (`categoria_id`) REFERENCES `almacen_categoria` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `almacen_salida`
--
ALTER TABLE `almacen_salida`
  ADD CONSTRAINT `almacen_salida_ibfk_1` FOREIGN KEY (`usuario_apoderado_id`) REFERENCES `usuario_apoderado` (`id`),
  ADD CONSTRAINT `almacen_salida_ibfk_2` FOREIGN KEY (`almacen_comprobante_id`) REFERENCES `almacen_comprobante` (`id`),
  ADD CONSTRAINT `almacen_salida_ibfk_3` FOREIGN KEY (`almacen_metodo_pago_id`) REFERENCES `almacen_metodo_pago` (`id`);

--
-- Filtros para la tabla `almacen_salida_detalle`
--
ALTER TABLE `almacen_salida_detalle`
  ADD CONSTRAINT `almacen_salida_detalle_ibfk_1` FOREIGN KEY (`almacen_salida_id`) REFERENCES `almacen_salida` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `almacen_salida_detalle_ibfk_2` FOREIGN KEY (`almacen_producto_id`) REFERENCES `almacen_producto` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `documento`
--
ALTER TABLE `documento`
  ADD CONSTRAINT `documento_ibfk_1` FOREIGN KEY (`id_documento_responsable`) REFERENCES `documento_responsable` (`id`);

--
-- Filtros para la tabla `documento_detalle`
--
ALTER TABLE `documento_detalle`
  ADD CONSTRAINT `documento_detalle_ibfk_1` FOREIGN KEY (`id_matricula_detalle`) REFERENCES `matricula_detalle` (`id`),
  ADD CONSTRAINT `documento_detalle_ibfk_2` FOREIGN KEY (`id_documento`) REFERENCES `documento` (`id`);

--
-- Filtros para la tabla `institucion`
--
ALTER TABLE `institucion`
  ADD CONSTRAINT `institucion_ibfk_1` FOREIGN KEY (`id_usuario_docente`) REFERENCES `usuario_docente` (`id`);

--
-- Filtros para la tabla `institucion_grado`
--
ALTER TABLE `institucion_grado`
  ADD CONSTRAINT `institucion_grado_ibfk_1` FOREIGN KEY (`id_institucion_nivel`) REFERENCES `institucion_nivel` (`id`);

--
-- Filtros para la tabla `institucion_lectivo`
--
ALTER TABLE `institucion_lectivo`
  ADD CONSTRAINT `institucion_lectivo_ibfk_1` FOREIGN KEY (`id_institucion`) REFERENCES `institucion` (`id`);

--
-- Filtros para la tabla `institucion_nivel`
--
ALTER TABLE `institucion_nivel`
  ADD CONSTRAINT `institucion_nivel_ibfk_1` FOREIGN KEY (`id_institucion_lectivo`) REFERENCES `institucion_lectivo` (`id`);

--
-- Filtros para la tabla `institucion_seccion`
--
ALTER TABLE `institucion_seccion`
  ADD CONSTRAINT `institucion_seccion_ibfk_1` FOREIGN KEY (`id_institucion_grado`) REFERENCES `institucion_grado` (`id`);

--
-- Filtros para la tabla `matricula`
--
ALTER TABLE `matricula`
  ADD CONSTRAINT `matricula_ibfk_1` FOREIGN KEY (`id_institucion_seccion`) REFERENCES `institucion_seccion` (`id`),
  ADD CONSTRAINT `matricula_ibfk_2` FOREIGN KEY (`id_usuario_docente`) REFERENCES `usuario_docente` (`id`);

--
-- Filtros para la tabla `matricula_cobro_detalle`
--
ALTER TABLE `matricula_cobro_detalle`
  ADD CONSTRAINT `fk_matricula_cobro_detalle_cobro` FOREIGN KEY (`matricula_cobro_id`) REFERENCES `matricula_cobro` (`id`),
  ADD CONSTRAINT `fk_matricula_cobro_detalle_mes` FOREIGN KEY (`matricula_mes_id`) REFERENCES `matricula_mes` (`id`);

--
-- Filtros para la tabla `matricula_detalle`
--
ALTER TABLE `matricula_detalle`
  ADD CONSTRAINT `fk_matricula_detalle_matricula` FOREIGN KEY (`id_matricula`) REFERENCES `matricula` (`id`),
  ADD CONSTRAINT `fk_matricula_detalle_matricula_categoria` FOREIGN KEY (`id_matricula_categoria`) REFERENCES `matricula_categoria` (`id`),
  ADD CONSTRAINT `fk_matricula_detalle_usuario_alumno` FOREIGN KEY (`id_usuario_alumno`) REFERENCES `usuario_alumno` (`id`),
  ADD CONSTRAINT `fk_matricula_detalle_usuario_apoderado` FOREIGN KEY (`id_usuario_apoderado`) REFERENCES `usuario_apoderado` (`id`),
  ADD CONSTRAINT `fk_matricula_detalle_usuario_apoderado_referido` FOREIGN KEY (`id_usuario_apoderado_referido`) REFERENCES `usuario_apoderado` (`id`) ON DELETE SET NULL;

--
-- Filtros para la tabla `matricula_mes`
--
ALTER TABLE `matricula_mes`
  ADD CONSTRAINT `fk_matricula_mes_institucion_lectivo` FOREIGN KEY (`institucion_lectivo_id`) REFERENCES `institucion_lectivo` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `matricula_monto`
--
ALTER TABLE `matricula_monto`
  ADD CONSTRAINT `matricula_monto_ibfk_1` FOREIGN KEY (`matricula_id`) REFERENCES `matricula` (`id`),
  ADD CONSTRAINT `matricula_monto_ibfk_2` FOREIGN KEY (`matricula_cobro_id`) REFERENCES `matricula_cobro` (`id`);

--
-- Filtros para la tabla `matricula_pago`
--
ALTER TABLE `matricula_pago`
  ADD CONSTRAINT `fk_matricula_pago_matricula_detalle` FOREIGN KEY (`id_matricula_detalle`) REFERENCES `matricula_detalle` (`id`),
  ADD CONSTRAINT `fk_matricula_pago_metodo_pago` FOREIGN KEY (`id_matricula_metodo_pago`) REFERENCES `matricula_metodo_pago` (`id`);

--
-- Filtros para la tabla `mensualidad_detalle`
--
ALTER TABLE `mensualidad_detalle`
  ADD CONSTRAINT `fk_mensualidad_detalle_matricula_mes` FOREIGN KEY (`matricula_mes_id`) REFERENCES `matricula_mes` (`id`),
  ADD CONSTRAINT `mensualidad_detalle_ibfk_2` FOREIGN KEY (`id_matricula_detalle`) REFERENCES `matricula_detalle` (`id`);

--
-- Filtros para la tabla `registro_encuesta_alumno`
--
ALTER TABLE `registro_encuesta_alumno`
  ADD CONSTRAINT `registro_encuesta_alumno_ibfk_1` FOREIGN KEY (`encuesta_general_id`) REFERENCES `registro_encuesta_general` (`id`),
  ADD CONSTRAINT `registro_encuesta_alumno_ibfk_2` FOREIGN KEY (`matricula_detalle_id`) REFERENCES `matricula_detalle` (`id`);

--
-- Filtros para la tabla `registro_encuesta_docentes`
--
ALTER TABLE `registro_encuesta_docentes`
  ADD CONSTRAINT `registro_encuesta_docentes_ibfk_1` FOREIGN KEY (`encuesta_general_id`) REFERENCES `registro_encuesta_general` (`id`),
  ADD CONSTRAINT `registro_encuesta_docentes_ibfk_2` FOREIGN KEY (`usuario_docente_id`) REFERENCES `usuario_docente` (`id`);

--
-- Filtros para la tabla `registro_encuesta_registro`
--
ALTER TABLE `registro_encuesta_registro`
  ADD CONSTRAINT `registro_encuesta_registro_ibfk_1` FOREIGN KEY (`encuesta_general_id`) REFERENCES `registro_encuesta_general` (`id`),
  ADD CONSTRAINT `registro_encuesta_registro_ibfk_2` FOREIGN KEY (`encuesta_docente_id`) REFERENCES `registro_encuesta_docentes` (`id`),
  ADD CONSTRAINT `registro_encuesta_registro_ibfk_3` FOREIGN KEY (`encuesta_alumno_id`) REFERENCES `registro_encuesta_alumno` (`id`);

--
-- Filtros para la tabla `registro_utiles`
--
ALTER TABLE `registro_utiles`
  ADD CONSTRAINT `fk_registro_utiles_matricula` FOREIGN KEY (`id_matricula`) REFERENCES `matricula` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `registro_utiles_detalle`
--
ALTER TABLE `registro_utiles_detalle`
  ADD CONSTRAINT `fk_registro_utiles_detalle_matricula_detalle` FOREIGN KEY (`id_matricula_detalle`) REFERENCES `matricula_detalle` (`id`),
  ADD CONSTRAINT `fk_registro_utiles_detalle_registro_utiles` FOREIGN KEY (`id_registro_utiles`) REFERENCES `registro_utiles` (`id`);

--
-- Filtros para la tabla `usuario_alumno`
--
ALTER TABLE `usuario_alumno`
  ADD CONSTRAINT `usuario_alumno_ibfk_1` FOREIGN KEY (`id_apoderado`) REFERENCES `usuario_apoderado` (`id`),
  ADD CONSTRAINT `usuario_alumno_ibfk_2` FOREIGN KEY (`id_documento`) REFERENCES `usuario_documento` (`id`),
  ADD CONSTRAINT `usuario_alumno_ibfk_3` FOREIGN KEY (`id_sexo`) REFERENCES `usuario_sexo` (`id`);

--
-- Filtros para la tabla `usuario_apoderado`
--
ALTER TABLE `usuario_apoderado`
  ADD CONSTRAINT `usuario_apoderado_ibfk_1` FOREIGN KEY (`id_apoderado_tipo`) REFERENCES `usuario_apoderado_tipo` (`id`),
  ADD CONSTRAINT `usuario_apoderado_ibfk_2` FOREIGN KEY (`id_documento`) REFERENCES `usuario_documento` (`id`);

--
-- Filtros para la tabla `usuario_cargo_menu`
--
ALTER TABLE `usuario_cargo_menu`
  ADD CONSTRAINT `fk_usuario_cargo_menu_cargo` FOREIGN KEY (`id_usuario_cargo`) REFERENCES `usuario_cargo` (`id`),
  ADD CONSTRAINT `fk_usuario_cargo_menu_menu` FOREIGN KEY (`id_usuario_menu`) REFERENCES `usuario_menu` (`id`);

--
-- Filtros para la tabla `usuario_docente`
--
ALTER TABLE `usuario_docente`
  ADD CONSTRAINT `usuario_docente_ibfk_1` FOREIGN KEY (`id_documento`) REFERENCES `usuario_documento` (`id`),
  ADD CONSTRAINT `usuario_docente_ibfk_2` FOREIGN KEY (`id_estado_civil`) REFERENCES `usuario_estado_civil` (`id`),
  ADD CONSTRAINT `usuario_docente_ibfk_3` FOREIGN KEY (`id_cargo`) REFERENCES `usuario_cargo` (`id`),
  ADD CONSTRAINT `usuario_docente_ibfk_4` FOREIGN KEY (`id_tipo_contrato`) REFERENCES `usuario_tipo_contrato` (`id`),
  ADD CONSTRAINT `usuario_docente_ibfk_5` FOREIGN KEY (`id_sexo`) REFERENCES `usuario_sexo` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
