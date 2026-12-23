<?php
// ============================================================
// ARQUIVO: controller/validar.php
// Verifica se o usuário está autenticado.
// Deve ser incluído no INÍCIO de todas as páginas protegidas.
// ============================================================

require_once __DIR__ . '/csrf.php';

// Caminho relativo da página atual até a raiz do projeto
// (funciona tanto na raiz do servidor quanto em subpasta do htdocs)
$relRaiz = str_replace('\\', '/', substr(dirname(realpath($_SERVER['SCRIPT_FILENAME'])), strlen(dirname(__DIR__))));
$raizApp = str_repeat('../', substr_count($relRaiz, '/'));

if (!isset($_SESSION['idUsuario'])) {
    header("Location: {$raizApp}view/formlogin.php?erro=" . urlencode('Sessão expirada. Faça login para continuar.'));
    exit;
}

// ------------------------------------------------------------
// Verificar permissão por tipo (uso: validarTipo('admin') ou validarTipo(['admin','professor']))
// ------------------------------------------------------------
function validarTipo($tipos) {
    global $raizApp;
    if (!is_array($tipos)) $tipos = [$tipos];
    if (!in_array($_SESSION['tipo'], $tipos)) {
        header("Location: {$raizApp}view/acessoNegado.php");
        exit;
    }
}
