<?php
// ============================================================
// ARQUIVO: conexao.php
// Configurações de conexão lidas de variáveis de ambiente.
// Os padrões correspondem a um XAMPP local (root sem senha).
// ============================================================

define('DB_HOST', getenv('DB_HOST') ?: 'localhost');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') ?: '');
define('DB_NAME', getenv('DB_NAME') ?: 'PortalAlunoBD');
define('DB_CHARSET', 'utf8mb4');
