<?php
// ============================================================
// ARQUIVO: config.php
// Configuração lida de variáveis de ambiente (veja .env.example).
// Nenhuma chave fica no código.
// ============================================================

// Chave da API Google Gemini. Opcional: sem ela o sistema roda
// em "modo sem IA", com respostas geradas por regras simples.
define('GEMINI_API_KEY', getenv('GEMINI_API_KEY') ?: '');
define('GEMINI_MODEL',   getenv('GEMINI_MODEL') ?: 'gemini-2.5-flash');
define('GEMINI_API_URL', 'https://generativelanguage.googleapis.com/v1beta/models/' . GEMINI_MODEL . ':generateContent');

define('SISTEMA_NOME', 'Portal do Aluno');
define('SISTEMA_VERSAO', '2.1.0');
define('SISTEMA_ANO', date('Y'));

date_default_timezone_set(getenv('TZ') ?: 'America/Sao_Paulo');

function iaAtiva(): bool {
    return GEMINI_API_KEY !== '';
}

// Envia um prompt (ou histórico no formato "contents" do Gemini) e devolve o texto.
// Retorna null sem chave ou em caso de falha, para o chamador usar o modo sem IA.
function chamarGemini($prompt): ?string {
    if (!iaAtiva()) return null;
    $contents = is_array($prompt) ? $prompt : [['parts' => [['text' => $prompt]]]];

    $ch = curl_init(GEMINI_API_URL);
    curl_setopt_array($ch, [
        CURLOPT_POST           => true,
        CURLOPT_POSTFIELDS     => json_encode(['contents' => $contents]),
        CURLOPT_HTTPHEADER     => ['Content-Type: application/json', 'x-goog-api-key: ' . GEMINI_API_KEY],
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 30,
    ]);
    $resposta = curl_exec($ch);
    curl_close($ch);

    $dados = json_decode((string)$resposta, true);
    return $dados['candidates'][0]['content']['parts'][0]['text'] ?? null;
}

// Cabeçalho das respostas geradas sem IA, para deixar o modo claro na interface
function avisoSemIA(): string {
    return iaAtiva()
        ? "[IA indisponível no momento — resposta gerada por regras simples]\n\n"
        : "[Modo sem IA — resposta gerada por regras simples. Defina GEMINI_API_KEY para usar o Gemini]\n\n";
}
