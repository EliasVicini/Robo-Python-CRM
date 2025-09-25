# CMR Login Monitor – Playwright + Email + WhatsApp

Script em Python que **testa o login** em um sistema web (via Playwright), **tira prints** antes/depois, e **avisa por e‑mail e WhatsApp** com o status e **screenshot em anexo**.

> **Cenário típico**: monitorar se o CRM está autenticando. Em caso de falha, o responsável recebe um e‑mail e uma mensagem no WhatsApp com a evidência (print).

---

## 🚀 Como funciona (fluxo)

1. Carrega variáveis do `.env` (URL, credenciais do sistema, SMTP, WhatsApp).
2. Abre o site com **Playwright (Chromium)**, preenche usuário/senha e clica em **Entrar**.
3. Salva **2 screenshots**: antes do clique e após a tentativa de login.
4. **E‑mail**: envia o status + **anexo** do print pós‑login.
5. **WhatsApp (pywhatkit)**: abre o WhatsApp Web, anexa a **mesma imagem** e envia com a legenda contendo o status.

---

## 📦 Requisitos

- **Python 3.10+**
- **Google Chrome/Edge** ou navegador padrão instalado (usado pelo WhatsApp Web)
- Estar **logado no WhatsApp Web** no navegador padrão (o pywhatkit abrirá uma aba)
- Ambiente **com interface gráfica** (pywhatkit/pyautogui precisam de UI)
- Permissão de automação/controle de teclado (macOS) / acesso ao desktop (Windows/Linux)

> Em servidores *headless* (sem interface), o WhatsApp via pywhatkit **não funciona**. Nesse caso, rode em uma estação com sessão do usuário aberta.

---

## 🧰 Instalação

```bash
# 1) (Opcional) criar venv
python -m venv .venv
# Ativar
#   Windows (PowerShell): .\.venv\Scripts\Activate.ps1
#   Windows (CMD)      : .\.venv\Scripts\activate.bat
#   Linux/macOS        : source .venv/bin/activate

# 2) Dependências
pip install -r requirements.txt

# 3) Instalar o navegador do Playwright (Chromium)
python -m playwright install chromium
```
> Se faltar permissões no macOS: Ajuste em **Preferências do Sistema → Segurança e Privacidade → Acessibilidade** e **Gravação de Tela** para o terminal/IDE.

---

## 🔐 Configuração (.env)

Copie `.env.example` para `.env` e preencha:

```dotenv
# Alvo do login
URL=https://seu-sistema/login
USUARIO=usuario.exemplo
SENHA=sua_senha_super_secreta

# E-mail (remetente precisa existir no servidor SMTP)
EMAIL_REMETENTE=monitor@empresa.com
EMAIL_DESTINATARIO=time.suporte@empresa.com
SMTP_SERVIDOR=smtp.seudominio.com
SMTP_PORTA=587
SMTP_SENHA=senha_do_email

# WhatsApp (CEP+DDI+DDD+numero) Ex.: +5511999999999
WHATSAPP_DESTINO=+5511999999999
```

> **Dica:** nunca suba `.env` no Git. Use o `.gitignore` fornecido.

---

## ▶️ Execução

```bash
# Dentro do venv
python main.py
```

Saída esperada no console (exemplo):

```
[2025-09-24 09:12:00] 🌐 Acessando: https://...
[2025-09-24 09:12:02] ⌨️ Preenchendo usuário e senha...
[2025-09-24 09:12:06] ✅ Login realizado com sucesso! --MENSAGEM AUTOMATICA--
[2025-09-24 09:12:08] 📧 Email enviado com sucesso!
[2025-09-24 09:12:40] ✅ WhatsApp enviado (imagem + legenda).
```

Os prints são gravados no diretório atual com nomes como `screenshot_prelogin_YYYYMMDD_HHMMSS.png` e `screenshot_poslogin_YYYYMMDD_HHMMSS.png`.

---

## 📆 Agendamento (Windows Task Scheduler)

### Opção A — Ação direta (mais simples)
1. Abra **Agendador de Tarefas** → **Criar Tarefa**.
2. **Geral**: marque “Executar somente quando o usuário estiver conectado” *(requer UI para WhatsApp)*.
3. **Triggers**: “Diariamente” ou conforme desejado.
4. **Ações** → **Nova**:
   - Programa/script: `powershell.exe`
   - Adicionar argumentos:
     ```powershell
     -NoProfile -ExecutionPolicy Bypass -File ".\run.ps1"
     ```
   - Iniciar em (opcional mas recomendado): o **caminho da pasta** do projeto.
5. **Condições**: desmarque “Iniciar a tarefa somente se o computador estiver com alimentação CA” se necessário.
6. Salve.

### Opção B — .bat
Crie um `.bat` com:
```bat
@echo off
setlocal
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\run.ps1"
```

Configure a ação para executar este `.bat`.

> **Importante:** O usuário agendado deve estar **logado** no Windows no momento da execução para o WhatsApp funcionar (pywhatkit depende do navegador e de foco de janela para enviar a imagem e pressionar ENTER).

---

## 🧪 Testes rápidos

- Rode `python main.py` uma vez manualmente para validar:
  - Login funciona e gera `screenshot_poslogin_...png`
  - E‑mail chega com anexo
  - WhatsApp Web abre e a mensagem é enviada (verifique o chat)

---

## 🛠️ Personalizações úteis

### 1) Aguardar seletor específico pós‑login
Se souber um seletor que **só existe na home**, troque no script:
```python
# Melhor que aguardar apenas 'networkidle'
page.wait_for_selector("div.seletor-unico-da-home", timeout=15000)
```

### 2) Enviar para **grupo** do WhatsApp (opcional)
O `pywhatkit` possui funções específicas para **grupos**. Exemplo de uso (adaptação do seu script):

```python
import pywhatkit as kit

def enviar_whatsapp_grupo_imagem(group_id: str, caption: str, screenshot_path: str):
    # group_id: ID do grupo (ex.: "AAAAAAAAAAAAAA==")
    kit.sendwhats_image_to_group(
        group_id=group_id,
        img_path=screenshot_path,
        caption=caption,
        wait_time=40,
        tab_close=True,
        close_time=15
    )
```

> Para descobrir o **group_id**, abra o WhatsApp Web, entre no grupo, e observe a URL. Em geral, o ID aparece após `.../g/ID_DO_GRUPO`. Mantenha‑se logado no WhatsApp Web.

### 3) Ajustes de tempo
Se o site for mais lento/rápido, ajuste no script:
```python
WAIT_AFTER_PAGE_LOAD_MS = 1500
WAIT_AFTER_FILL_MS = 800
WAIT_AFTER_CLICK_MS = 2500
```

---

## 🧯 Troubleshooting

- **Abriu duas abas do WhatsApp**  
  O script usa `kit.sendwhats_image(..., tab_close=True)` e um **único** envio por execução para evitar isso. Se persistir, feche instâncias do navegador antes do próximo teste.

- **A imagem não foi anexada no WhatsApp**  
  Garanta que o caminho do arquivo existe (o script já valida) e **aguarde o `wait_time`** suficiente. Em máquinas lentas, aumente `wait_time` e `close_time`.

- **WhatsApp não envia ENTER**  
  O script ainda pressiona `pyautogui.press("enter")` após curto intervalo. Deixe a janela do navegador **em foco**.

- **Erro de SMTP**  
  Valide `SMTP_SERVIDOR`, `SMTP_PORTA`, credenciais e se o remetente pode enviar para o domínio do destinatário. Teste com outra conta/porta (465 com SSL não é usado aqui).

- **Playwright não abre o Chromium**  
  Rode `python -m playwright install chromium`. Se usar proxy/firewall, ajuste variáveis de ambiente.

- **Execução via Agendador não faz nada**  
  Nas **Propriedades** → **Histórico**, verifique erros. Confirme o campo **“Iniciar em”** apontando para a pasta do projeto e que o `.venv` existe. Use a opção “Executar apenas quando o usuário estiver conectado”.

---

## 📁 Estrutura sugerida do repositório

```
.
├─ main.py                  # seu script
├─ README.md
├─ requirements.txt
├─ .env.example
├─ .gitignore
├─ run.ps1                  # wrapper para Windows Scheduler
└─ run.sh                   # wrapper simples (Linux/macOS)
```

---

## 🔒 Boas práticas de segurança

- **NUNCA** comitar `.env` com senhas (use o `.gitignore` incluso).
- Use contas de e‑mail técnicas/restritas para o envio SMTP.
- Restrinja o acesso físico à estação que executa o WhatsApp Web.
- Rotacione senhas periodicamente e use 2FA quando possível.

---

---

## 🙋 Suporte & melhorias

Abra uma *issue* com prints do console/sintomas. Sugestões de PR são bem‑vindas!
