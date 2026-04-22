-- ==========================================================
-- 1. LIMPIEZA TOTAL
-- ==========================================================
DROP TABLE tEnfermedadEnElDiagnostico CASCADE CONSTRAINTS;
DROP TABLE tEspecialidadDelMedico CASCADE CONSTRAINTS;
DROP TABLE tDiagnostico CASCADE CONSTRAINTS;
DROP TABLE tEnfermedad CASCADE CONSTRAINTS;
DROP TABLE tEspecialidad CASCADE CONSTRAINTS;
DROP TABLE tMedico CASCADE CONSTRAINTS;
DROP TABLE tPaciente CASCADE CONSTRAINTS;

-- ==========================================================
-- 2. CREACIÓN DE ESTRUCTURA (VERSION ESTABLE)
-- ==========================================================
CREATE TABLE tPaciente (
    codP VARCHAR2(4) PRIMARY KEY,
    tipoDocP VARCHAR2(15),
    nroDocP VARCHAR2(12),
    paternoP VARCHAR2(50),
    maternoP VARCHAR2(50),
    nombresP VARCHAR2(50),
    fechaNacimientoP DATE,
    generoP CHAR(1)
);

CREATE TABLE tMedico (
    codM VARCHAR2(4) PRIMARY KEY,
    tipoDocM VARCHAR2(15),
    nroDocM VARCHAR2(12),
    paternoM VARCHAR2(50),
    maternoM VARCHAR2(50),
    nombresM VARCHAR2(50),
    celularM VARCHAR2(12),
    fechaNacimientoM DATE,
    generoM CHAR(1)
);

CREATE TABLE tEspecialidad (
    codEsp VARCHAR2(4) PRIMARY KEY,
    nombreEsp VARCHAR2(70),
    descripcionEsp VARCHAR2(100)
);

CREATE TABLE tEnfermedad (
    codE VARCHAR2(4) PRIMARY KEY,
    nombreE VARCHAR2(50),
    descricionE VARCHAR2(100)
);

CREATE TABLE tDiagnostico (
    codD VARCHAR2(4) PRIMARY KEY,
    fechaHoraD TIMESTAMP,
    descripcionD VARCHAR2(100),
    codP VARCHAR2(4),
    codM VARCHAR2(4),
    CONSTRAINT fk_paci FOREIGN KEY (codP) REFERENCES tPaciente(codP),
    CONSTRAINT fk_medi FOREIGN KEY (codM) REFERENCES tMedico(codM)
);

CREATE TABLE tEspecialidadDelMedico (
    codEspM VARCHAR2(4) PRIMARY KEY,
    codEsp VARCHAR2(4),
    codM VARCHAR2(4),
    fechaDeObtencionDeLaEspecialidadEspM DATE,
    CONSTRAINT fk_espe FOREIGN KEY (codEsp) REFERENCES tEspecialidad(codEsp),
    CONSTRAINT fk_med_esp FOREIGN KEY (codM) REFERENCES tMedico(codM)
);

CREATE TABLE tEnfermedadEnElDiagnostico (
    codED VARCHAR2(4) PRIMARY KEY,
    codE VARCHAR2(4),
    codD VARCHAR2(4),
    CONSTRAINT fk_enfe FOREIGN KEY (codE) REFERENCES tEnfermedad(codE),
    CONSTRAINT fk_diag FOREIGN KEY (codD) REFERENCES tDiagnostico(codD)
);

-- ==========================================================
-- 3. INSERCIÓN DE DATOS (CORRIGIENDO FORMATOS DE FECHA)
-- ==========================================================

-- Pacientes
INSERT INTO tPaciente VALUES('P01', 'DNI', '11111111', 'Salas', 'Rivas', 'Juan', TO_DATE('02/02/2000','DD/MM/YYYY'), 'M');
INSERT INTO tPaciente VALUES('P02', 'DNI', '22222222', 'Pérez', 'Rozas', 'Elena', TO_DATE('01/10/2020','DD/MM/YYYY'), 'F');

-- Médicos
INSERT INTO tMedico VALUES('M1', 'DNI','33333333', 'Zela', 'Ramírez', 'Javier', '999999999', TO_DATE('10/10/1970','DD/MM/YYYY'),'M' );
INSERT INTO tMedico VALUES('M2', 'Carnet','7777', 'Cabral', 'Desousa', 'Alejandra', '988888877', TO_DATE('06/12/1975','DD/MM/YYYY'), 'F' );

-- Especialidades
INSERT INTO tEspecialidad VALUES('Esp1', 'Otorrinolaringología', 'Ojos, nariz y boca');
INSERT INTO tEspecialidad VALUES('Esp2', 'Pediatría', 'Neonato, niño y adolescente');
INSERT INTO tEspecialidad VALUES('Esp3', 'Cardiología', 'Corazón, sistema circulatorio');
INSERT INTO tEspecialidad VALUES('Esp4', 'Odontología', 'Dientes, encías');

-- Enfermedades
INSERT INTO tEnfermedad VALUES('E1', 'Alergia respiratoria', 'Alergias en el sistema respiratorio');
INSERT INTO tEnfermedad VALUES('E2', 'Sinusitis', 'Gripe crónica');
INSERT INTO tEnfermedad VALUES('E3', 'Artritis', 'Enfermedad crónica de los huesos');

-- Diagnósticos (AQUÍ SE CORRIGE EL ERROR DE INTEGRIDAD)
INSERT INTO tDiagnostico VALUES('D1', TO_TIMESTAMP('25/02/2022 10:00:00', 'DD/MM/YYYY HH24:MI:SS'), 'Sinusitis aguda y alergia', 'P01', 'M1');
INSERT INTO tDiagnostico VALUES('D2', TO_TIMESTAMP('28/02/2022 12:00:00', 'DD/MM/YYYY HH24:MI:SS'), 'Niña sana', 'P02', 'M2');

-- Especialidades del Médico (AQUÍ SE CORRIGE EL ERROR DE FORMATO DE FECHA)
INSERT INTO tEspecialidadDelMedico VALUES('EM1', 'Esp1', 'M1', TO_DATE('12/12/2010','DD/MM/YYYY'));
INSERT INTO tEspecialidadDelMedico VALUES('EM2', 'Esp2', 'M2', TO_DATE('02/02/2009','DD/MM/YYYY'));
INSERT INTO tEspecialidadDelMedico VALUES('EM3', 'Esp3', 'M2', TO_DATE('21/11/2019','DD/MM/YYYY'));

-- Enfermedades en el Diagnóstico
INSERT INTO tEnfermedadEnElDiagnostico VALUES('ED1', 'E1', 'D1');
INSERT INTO tEnfermedadEnElDiagnostico VALUES('ED2', 'E2', 'D1');

-- ==========================================================
-- RESOLUCIÓN DE EJERCICIOS EN FORMATO TABLA
-- ==========================================================

-- 5.1. Vista de Médicos y sus Especialidades
CREATE OR REPLACE VIEW v_ejercicio_5_1 AS
SELECT m.nombresM, m.paternoM, e.nombreEsp
FROM tMedico m
JOIN tEspecialidadDelMedico em ON m.codM = em.codM
JOIN tEspecialidad e ON em.codEsp = e.codEsp;

-- Mostrando resultado 5.1
SELECT * FROM v_ejercicio_5_1;


-- 5.2. Cantidad de especialidades por médico
-- (Este resultado aparecerá como una tabla de conteo)
SELECT nombresM, paternoM, COUNT(*) AS total_especialidades
FROM v_ejercicio_5_1
GROUP BY nombresM, paternoM;


-- 5.3. Médicos con 2 o más especialidades
SELECT nombresM, paternoM, COUNT(*) AS total_especialidades
FROM v_ejercicio_5_1
GROUP BY nombresM, paternoM
HAVING COUNT(*) >= 2;


-- 5.4. Enfermedades que aún NO se han detectado
-- (Aparecerá la tabla con 'Artritis')
CREATE OR REPLACE VIEW v_ejercicio_5_4 AS
SELECT * FROM tEnfermedad
WHERE codE NOT IN (SELECT nvl(codE, 'X') FROM tEnfermedadEnElDiagnostico);

SELECT * FROM v_ejercicio_5_4;


-- 5.5. Especialidades para las cuales aún no se tengan médicos
-- (Aparecerá la tabla con 'Odontología')
CREATE OR REPLACE VIEW v_ejercicio_5_5 AS
SELECT * FROM tEspecialidad
WHERE codEsp NOT IN (SELECT nvl(codEsp, 'X') FROM tEspecialidadDelMedico);

SELECT * FROM v_ejercicio_5_5;


-- 5.6. Cantidad de especialidades sin médico
SELECT COUNT(*) AS cantidad_vacias FROM v_ejercicio_5_5;


-- 5.7. Pacientes cuyos diagnósticos no tengan enfermedad
-- (Aparecerá la tabla con 'Elena Pérez')
CREATE OR REPLACE VIEW v_ejercicio_5_7 AS
SELECT p.nombresP, p.paternoP, d.codD, d.descripcionD
FROM tPaciente p
JOIN tDiagnostico d ON p.codP = d.codP
WHERE d.codD NOT IN (SELECT nvl(codD, 'X') FROM tEnfermedadEnElDiagnostico);

SELECT * FROM v_ejercicio_5_7;
