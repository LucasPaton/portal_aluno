<?php
// ============================================================
// ARQUIVO: controller/csrf.php
// Token CSRF por sessão: csrf_campo() nos formulários POST,
// csrf_token() nos links que alteram dados, csrf_validar() no servidor.
// ============================================================

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function csrf_token(): string {
    return $_SESSION['csrf'] ??= bin2hex(random_bytes(32));
}

function csrf_campo(): string {
    return '<input type="hidden" name="csrf" value="' . csrf_token() . '">';
}

function csrf_validar(): void {
    $enviado = (string)($_POST['csrf'] ?? $_GET['csrf'] ?? '');
    if (!hash_equals(csrf_token(), $enviado)) {
        http_response_code(403);
        exit('Requisição recusada: token de segurança inválido. Recarregue a página e tente novamente.');
    }
}
