# 🖼️ windows-dll2png (AIO Edition)

Utilitário portátil e 100% nativo em **`.cmd`** com menu interativo para extrair ícones de arquivos **`.dll`** e **`.exe`** do Windows, convertendo-os para **`.png` com fundo transparente** sem instalar programas de terceiros.

## ✨ Recursos

- **Menu Interativo (AIO):** Navegação rápida por teclas numéricas no terminal.
- **Zero Dependências:** Usa comandos nativos do Windows e a API `ExtractIconEx`.
- **Opções de Extração:**
  - `[1]` **Pacote Completo:** `shell32.dll`, `pifmgr.dll`, `moricons.dll` e `imageres.dll`.
  - `[2]` a `[5]` Bibliotecas específicas de ícones do sistema (clássicos, retrô, MS-DOS e modernos).
  - `[6]` **Arquivo Personalizado:** Escolha qualquer `.dll` ou `.exe` do PC.
- **Organização Automática:** Cria a pasta `Icones_Windows_PNG` na Área de Trabalho com subpastas organizadas.

## 🚀 Como usar

1. Baixe o arquivo **`dll2png-aio.cmd`**.
2. Dê um **duplo clique** no arquivo.
3. Escolha a opção no menu (`1` a `7`) e aguarde.

## ⚖️ Aviso Legal & Licença

O script apenas lê os ícones locais já presentes no seu Windows (propriedade da Microsoft). Não redistribua comercialmente. Distribuído sob a licença **MIT**.
