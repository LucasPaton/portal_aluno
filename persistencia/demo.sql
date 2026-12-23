-- ============================================================
-- DADOS DE DEMONSTRAÇÃO (fictícios) — usados pelo docker compose
-- Rodar depois de banco.sql, migracao.sql e upgrade.sql.
-- Todos os usuários demo têm a senha: demo123
-- ============================================================
SET NAMES utf8mb4;
USE PortalAlunoBD;

-- Usuários iniciais do banco.sql são trocados pelos usuários demo
DELETE FROM Usuarios;
ALTER TABLE Usuarios AUTO_INCREMENT = 1;

SET @senha = '$2y$12$gTRtBgfL7gdQRkGYzfMZROTfXWltj9YRpEf30KMBUy8Tj.dYKgI/e'; -- password_hash('demo123')

INSERT INTO Usuarios (idUsuario, matricula, email, nome, senha, tipo, cidade, estado) VALUES
(1, 'ADM-2026-0001',  'admin@demo.local',     'Admin Demo',      @senha, 'admin',     'Cidade Demo', 'SP'),
(2, 'PROF-2026-0001', 'professor@demo.local', 'Professora Demo', @senha, 'professor', 'Cidade Demo', 'SP'),
(3, 'ALU-2026-0001',  'aluno@demo.local',     'Aluno Demo',      @senha, 'aluno',     'Cidade Demo', 'SP'),
(4, 'ALU-2026-0002',  'bruna@demo.local',     'Bruna Exemplo',   @senha, 'aluno',     'Cidade Demo', 'SP'),
(5, 'ALU-2026-0003',  'caio@demo.local',      'Caio Exemplo',    @senha, 'aluno',     'Cidade Demo', 'SP'),
(6, 'ALU-2026-0004',  'dora@demo.local',      'Dora Exemplo',    @senha, 'aluno',     'Cidade Demo', 'SP');

-- Disciplinas do curso criado no banco.sql (idCurso = 1), módulo 1
INSERT INTO Disciplinas (idDisciplina, idCurso, nome, codigo, cargaHoraria, ementa, periodo) VALUES
(1, 1, 'Programação Web', 'PW-101', 40, 'HTML, CSS, PHP e MVC.', 1),
(2, 1, 'Banco de Dados',  'BD-101', 40, 'Modelagem relacional e SQL.', 1);

-- Turmas: limite de faltas = 25% de 40h = 10
INSERT INTO Turmas (idTurma, idDisciplina, idProfessor, codigo, ano, semestre, horario, sala, cargaHorariaCalc, limiteHorasFalta) VALUES
(1, 1, 2, 'TI-M1-PW-2026', 2026, 1, 'Seg e Qua, 19h-21h', 'Lab 1', 40, 10),
(2, 2, 2, 'TI-M1-BD-2026', 2026, 1, 'Ter e Qui, 19h-21h', 'Lab 2', 40, 10);

INSERT INTO TurmaMetadata (idTurma, idCurso, modulo, turno) VALUES (1, 1, 1, 'N'), (2, 1, 1, 'N');

INSERT INTO Matriculas (idAluno, idTurma, dataMatricula)
SELECT u.idUsuario, t.idTurma, '2026-02-02' FROM Usuarios u CROSS JOIN Turmas t WHERE u.tipo = 'aluno';

-- 14 aulas em Programação Web e 12 em Banco de Dados
INSERT INTO Aulas (idTurma, dataAula, horaInicio, horaFim, conteudo)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 14)
SELECT t.idTurma, DATE_ADD('2026-02-02', INTERVAL (n - 1) * 7 + (t.idTurma - 1) DAY), '19:00', '21:00', CONCAT('Aula ', n)
FROM seq CROSS JOIN Turmas t
WHERE t.idTurma = 1 OR n <= 12;

-- Frequência: o Aluno Demo faltou 8 das 14 aulas de Programação Web (80% do limite de 10),
-- o que dispara o alerta de 75%. Os demais têm faltas esporádicas.
INSERT INTO Frequencias (idAula, idAluno, idTurma, presente)
SELECT a.idAula, m.idAluno, a.idTurma,
       CASE
           WHEN m.idAluno = 3 AND a.idTurma = 1 THEN a.rn > 8
           WHEN MOD(a.rn + m.idAluno, 6) = 0 THEN 0
           ELSE 1
       END
FROM (SELECT idAula, idTurma, ROW_NUMBER() OVER (PARTITION BY idTurma ORDER BY dataAula) AS rn FROM Aulas) a
JOIN Matriculas m ON m.idTurma = a.idTurma;

-- Notas: prova e trabalho por matrícula
INSERT INTO Notas (idMatricula, idTurma, idAluno, tipo, descricao, nota, notaMaxima, peso)
SELECT m.idMatricula, m.idTurma, m.idAluno, 'prova', 'Prova 1',
       CASE m.idAluno WHEN 3 THEN 5.5 WHEN 4 THEN 9.0 WHEN 5 THEN 7.0 ELSE 4.5 END - (m.idTurma - 1) * 0.5,
       10, 2
FROM Matriculas m;

INSERT INTO Notas (idMatricula, idTurma, idAluno, tipo, descricao, nota, notaMaxima, peso)
SELECT m.idMatricula, m.idTurma, m.idAluno, 'trabalho', 'Trabalho 1',
       CASE m.idAluno WHEN 3 THEN 6.0 WHEN 4 THEN 8.5 WHEN 5 THEN 7.5 ELSE 6.0 END,
       10, 1
FROM Matriculas m;

-- Questionário publicado com respostas, para a análise do professor
INSERT INTO Questionarios (idQuestionario, idTurma, idProfessor, titulo, descricao, tentativasPermitidas, publicado) VALUES
(1, 1, 2, 'Questionário 1 — Fundamentos de PHP', 'Revisão das primeiras aulas.', 1, 1);

INSERT INTO Questoes (idQuestao, idQuestionario, enunciado, tipo, pontos, ordemExibicao) VALUES
(1, 1, 'Qual função gera um hash de senha seguro em PHP?', 'multipla_escolha', 1, 1),
(2, 1, 'O que um prepared statement evita?', 'multipla_escolha', 1, 2),
(3, 1, 'Em MVC, qual camada acessa o banco de dados?', 'multipla_escolha', 1, 3);

INSERT INTO Alternativas (idAlternativa, idQuestao, texto, correta, ordemExibicao) VALUES
(1, 1, 'password_hash()', 1, 0), (2, 1, 'md5()', 0, 1), (3, 1, 'base64_encode()', 0, 2), (4, 1, 'crc32()', 0, 3),
(5, 2, 'Injeção de SQL', 1, 0), (6, 2, 'Erros de digitação', 0, 1), (7, 2, 'Lentidão na rede', 0, 2), (8, 2, 'Falta de índices', 0, 3),
(9, 3, 'Model', 1, 0), (10, 3, 'View', 0, 1), (11, 3, 'Controller', 0, 2), (12, 3, 'CSS', 0, 3);

-- Bruna acerta tudo; Caio e Dora erram as questões 2 e 3
INSERT INTO RespostasAluno (idQuestionario, idAluno, idQuestao, idAlternativa, correta, pontosObtidos) VALUES
(1, 4, 1, 1, 1, 1), (1, 4, 2, 5, 1, 1), (1, 4, 3, 9, 1, 1),
(1, 5, 1, 1, 1, 1), (1, 5, 2, 6, 0, 0), (1, 5, 3, 10, 0, 0),
(1, 6, 1, 2, 0, 0), (1, 6, 2, 7, 0, 0), (1, 6, 3, 11, 0, 0);

INSERT INTO TentativasQuestionario (idQuestionario, idAluno, numerTentativa, notaObtida, notaMaxima, finalizouEm, concluida) VALUES
(1, 4, 1, 3, 3, '2026-03-10 20:30:00', 1),
(1, 5, 1, 1, 3, '2026-03-10 20:35:00', 1),
(1, 6, 1, 0, 3, '2026-03-10 20:40:00', 1);

-- Aviso geral no mural
INSERT INTO Forum (idTurma, idAutor, titulo, conteudo, tipo, fixado) VALUES
(NULL, 1, 'Bem-vindo ao ambiente de demonstração', 'Todos os dados deste ambiente são fictícios.', 'aviso', 1);
