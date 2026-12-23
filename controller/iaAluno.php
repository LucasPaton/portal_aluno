<?php
// ============================================================
// ARQUIVO: controller/iaAluno.php
// Endpoint AJAX para chamadas de IA do aluno.
// A chave do Gemini fica só no servidor; sem ela, responde por regras.
// ============================================================

require_once __DIR__ . '/validar.php';
validarTipo('aluno');
require_once __DIR__ . '/../config.php';
require_once __DIR__ . '/../model/questionarios.php';
require_once __DIR__ . '/../model/frequencias.php';
require_once __DIR__ . '/../model/turmas.php';

header('Content-Type: application/json; charset=utf-8');

$operacao = filter_input(INPUT_GET, 'operacao', FILTER_SANITIZE_SPECIAL_CHARS)
         ?? filter_input(INPUT_POST, 'operacao', FILTER_SANITIZE_SPECIAL_CHARS);
$idAluno  = $_SESSION['idUsuario'];

if ($operacao === 'analisarDesempenho') {
    $idTurma = filter_input(INPUT_GET, 'idTurma', FILTER_VALIDATE_INT);
    if (!$idTurma) { echo json_encode(['analise' => 'Turma inválida.']); exit; }

    $analise = analisarDesempenhoAluno($idAluno, $idTurma);
    echo json_encode(['analise' => $analise], JSON_UNESCAPED_UNICODE);
    exit;
}

if ($operacao === 'gerarRotina') {
    $turmas = listarTurmasAluno($idAluno);
    if (empty($turmas)) { echo json_encode(['rotina' => 'Nenhuma disciplina encontrada.']); exit; }

    $resumo = [];
    $medias = [];
    foreach ($turmas as $t) {
        $media = calcularMediaAluno($idAluno, $t['idTurma']);
        $freq  = obterFrequenciaAluno($idAluno, $t['idTurma']);
        $medias[$t['nomeDisciplina']] = $media;
        $resumo[] = "- {$t['nomeDisciplina']}: média {$media}/10, {$freq['totalFaltas']} faltas (limite {$freq['limiteFaltas']}h)";
    }

    $aluno = $_SESSION['nome'];
    $prompt = "Você é um tutor educacional. Crie uma rotina de estudos semanal personalizada para o aluno '$aluno'.
    Situação atual por disciplina:
    " . implode("\n", $resumo) . "

    Crie uma rotina detalhada de segunda a sábado, indicando quantas horas dedicar a cada disciplina por dia, priorizando as de menor nota. Inclua também dicas de técnicas de estudo. Responda em português, máximo 300 palavras.";

    $rotina = chamarGemini($prompt);
    if ($rotina === null) {
        // Modo sem IA: mais tempo para as disciplinas de menor média
        asort($medias);
        $linhas = ["Segunda a sábado, por dia:"];
        foreach ($medias as $disciplina => $media) {
            $tempo = $media < 5 ? '1h30' : ($media < 7 ? '1h' : '30 min');
            $linhas[] = "- $disciplina (média $media): $tempo";
        }
        $linhas[] = "\nDicas: estude em blocos de 25 minutos com pausas curtas e refaça os exercícios em que errou.";
        $rotina = avisoSemIA() . implode("\n", $linhas);
    }

    echo json_encode(['rotina' => $rotina], JSON_UNESCAPED_UNICODE);
    exit;
}

if ($operacao === 'chat' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_validar();
    if (!iaAtiva()) {
        echo json_encode(['resposta' => avisoSemIA() . 'O chat livre precisa do Gemini. A análise de desempenho e a rotina de estudos continuam funcionando por regras.'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // Histórico enviado pelo navegador: [{role: 'user'|'model', text: '...'}], só as últimas mensagens
    $historico = json_decode($_POST['historico'] ?? '[]', true) ?: [];
    $contents = [
        ['role' => 'user',  'parts' => [['text' => 'Você é um tutor virtual educacional amigável. Ajude o aluno com dúvidas acadêmicas, explique conteúdos de forma clara e didática. Respostas em português, máximo 200 palavras.']]],
        ['role' => 'model', 'parts' => [['text' => 'Entendido! Pode me fazer perguntas.']]],
    ];
    foreach (array_slice($historico, -10) as $m) {
        $role = ($m['role'] ?? '') === 'model' ? 'model' : 'user';
        $contents[] = ['role' => $role, 'parts' => [['text' => mb_substr((string)($m['text'] ?? ''), 0, 2000)]]];
    }

    $resposta = chamarGemini($contents) ?? 'Desculpe, não consegui processar sua pergunta agora.';
    echo json_encode(['resposta' => $resposta], JSON_UNESCAPED_UNICODE);
    exit;
}

echo json_encode(['erro' => 'Operação inválida.']);
