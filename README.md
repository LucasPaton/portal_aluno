# Portal do Aluno

Este é um sistema Web (PHP + MySQL + MVC) de gerenciamento acadêmico que passou por um **upgrade visual e de funcionalidades** para atingir um padrão profissional premium. O sistema lida com diferentes níveis de acesso (Admin, Professor e Aluno), além de integrar com a API do Gemini para tutoria com IA ao aluno e análise de questionários com recomendações ao professor. Também alerta quando o aluno está em risco de reprovação por falta (75% do limite) e mantém uma política de retenção de dados por 10 anos.

## 🚀 Novidades do Upgrade

- **Segurança Reforçada:** Chave da API do Gemini lida de variável de ambiente (nunca no código), proteção CSRF, validação de uploads e remoção de scripts de debug inseguros.
- **Novas Tabelas e CRUDs Completos:**
  - `Materiais Didáticos` (cadastro de apostilas, livros, vídeos, etc.)
  - `Serviços Acadêmicos` (monitoria, laboratório, biblioteca, etc.)
  - `Mensagens de Contato` (fale conosco integrado para alunos)
- **Design "Glassmorphism" Premium:** Nova interface de usuário com tema visual profissional, barra lateral responsiva, efeitos em vidro (*glass*), transições suaves e tipografia moderna (Inter).
- **Dark Mode Integrado:** Suporte completo a tema claro e escuro, com preferência salva localmente.
- **Painéis Administrativos Refinados:** Listagens e formulários otimizados e mais intuitivos para todas as operações do sistema.
- **Alertas Dinâmicos:** Sistema de toast notifications e modais integrados.
- **Módulo de Troca de Senha:** Recurso nativo para todos os usuários logados alterarem suas senhas com segurança.

## 🛠️ Tecnologias Utilizadas

- **Backend:** PHP 8+ (Orientação a Objetos básica, Padrão MVC manual)
- **Banco de Dados:** MySQL (via MySQLi, com prepared statements)
- **Frontend:** HTML5, CSS3 Nativo (Variáveis CSS, Flexbox, CSS Grid), JavaScript Vanilla
- **APIs Externas:** Google Gemini AI (Geração de texto para Tutor e Análises), ViaCEP (Busca de endereços), Chart.js (Gráficos)

## 📁 Estrutura do Projeto

O sistema é construído sob um padrão **MVC Simplificado (Front Controller)**:

- `/assets/`: Scripts JS globais, estilos CSS e eventuais imagens.
- `/controller/`: Contém o `controlador.php` central (que roteia as ações via GET/POST da variável `operacao`), além de scripts de validação de acesso.
- `/model/`: Funções de interação com o banco de dados e regras de negócio para cada entidade (Usuários, Turmas, Materiais, Serviços, etc).
- `/persistencia/`: Arquivos `.sql` para criação/upgrade do esquema e arquivo de conexão `persistencia.php` (MySQLi).
- `/view/`: Interfaces do usuário separadas por perfil (`/admin`, `/professor`, `/aluno`). Inclui o arquivo `/view/_layout.php` que monta as estruturas de topo e lateral da página.
- `config.php`: Configurações lidas de variáveis de ambiente (veja `.env.example`). Sem `GEMINI_API_KEY`, o sistema roda em modo sem IA.

## ⚙️ Como rodar

### Com Docker (recomendado)

```bash
cp .env.example .env          # opcional: ajuste senhas, porta ou GEMINI_API_KEY
docker compose up -d --build --wait
```

Acesse `http://localhost:8080`. O banco é criado a partir de `persistencia/` na ordem
`banco.sql` → `migracao.sql` → `upgrade.sql` → `demo.sql` (dados fictícios de demonstração).
O `correcao.sql` serve só para reparar instalações antigas e não entra numa instalação nova.

Usuários de demonstração (senha `demo123` para todos):

| Perfil | E-mail |
|---|---|
| Admin | `admin@demo.local` |
| Professor | `professor@demo.local` |
| Aluno (perto do limite de faltas) | `aluno@demo.local` |

Para recriar o banco do zero: `docker compose down -v && docker compose up -d --build --wait`.
Teste de fumaça (o mesmo do CI): `bash scripts/smoke.sh`.

### IA opcional

Defina `GEMINI_API_KEY` no `.env`. Sem a chave, o sistema roda em **modo sem IA**: a análise
de desempenho, a rotina de estudos e a recomendação ao professor são geradas por regras simples,
e a interface indica isso. A chave fica só no servidor, nunca é enviada ao navegador.

### Sem Docker (XAMPP/Laragon)

Importe os `.sql` de `persistencia/` na ordem acima e, se o banco não for o padrão do XAMPP
(localhost, root sem senha), defina `DB_HOST`, `DB_USER`, `DB_PASS` e `DB_NAME` no ambiente do servidor.

## 👨‍💻 Autor

Atualizado e Mantido por **Lucas Paton** ([@LucasPaton](https://github.com/LucasPaton)).
Email de Contato: [lcspaton@gmail.com](mailto:lcspaton@gmail.com)
