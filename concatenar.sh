#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="/var/www/folhadigital.rd5.com.br/htdocs/wp-content/plugins/visual-code-editor"
OUTPUT_FILE="/var/www/folhadigital.rd5.com.br/htdocs/total.html"

# Validações
if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "ERRO: Pasta não existe: $SOURCE_DIR" >&2
  exit 1
fi

# Limpa o arquivo de saída (nome fixo, sempre sobrescreve)
: > "$OUTPUT_FILE"

# Escapa HTML
escape_html() {
  sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g' \
    -e "s/'/\&#39;/g"
}

# Data do arquivo (Linux/BSD)
file_mtime() {
  local f="$1"
  stat -c '%y' "$f" 2>/dev/null || stat -f '%Sm' "$f"
}

# Cabeçalho HTML (SEM aspas no EOF para expandir $(date) e $SOURCE_DIR)
cat >> "$OUTPUT_FILE" <<EOF
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Compilação de Arquivos do Plugin visual-code-editor</title>
  <style>
    * { margin:0; padding:0; box-sizing:border-box; }
    body { font-family:Segoe UI, Tahoma, Geneva, Verdana, sans-serif; background:#f5f5f5; color:#333; line-height:1.6; padding:20px; }
    .container { max-width:1400px; margin:0 auto; background:#fff; box-shadow:0 0 20px rgba(0,0,0,0.1); border-radius:8px; overflow:hidden; }
    .header { background:linear-gradient(135deg,#667eea 0%,#764ba2 100%); color:#fff; padding:30px; text-align:center; }
    .header h1 { font-size:2em; margin-bottom:15px; }
    .header-info { background:rgba(0,0,0,0.2); padding:15px; border-radius:5px; margin-top:15px; text-align:left; }
    .header-info p { margin:5px 0; font-size:0.95em; }
    .file-block { margin:30px; border:2px solid #e0e0e0; border-radius:8px; overflow:hidden; }
    .file-header { background:linear-gradient(135deg,#f093fb 0%,#f5576c 100%); color:#fff; padding:20px; }
    .file-header h2 { font-size:1.2em; margin-bottom:10px; }
    .file-meta { display:grid; grid-template-columns:repeat(auto-fit,minmax(250px,1fr)); gap:10px; background:rgba(0,0,0,0.1); padding:15px; border-radius:5px; font-size:0.9em; }
    .file-meta-label { font-weight:700; margin-right:8px; }
    .file-content { background:#1e1e1e; color:#d4d4d4; padding:20px; overflow-x:auto; }
    .file-content pre { margin:0; font-family:Consolas, Monaco, "Courier New", monospace; font-size:14px; line-height:1.5; white-space:pre-wrap; word-wrap:break-word; }
    .footer { background:linear-gradient(135deg,#667eea 0%,#764ba2 100%); color:#fff; padding:30px; text-align:center; margin-top:30px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>Compilação do Plugin: visual-code-editor</h1>
      <div class="header-info">
        <p><strong>Data de geração:</strong> $(date '+%d/%m/%Y às %H:%M:%S')</p>
        <p><strong>Diretório origem:</strong> $SOURCE_DIR</p>
        <p><strong>Arquivo gerado:</strong> $OUTPUT_FILE</p>
      </div>
    </div>
EOF

echo "Processando arquivos em: $SOURCE_DIR"

COUNTER=0

# Loop sem subshell (não use pipe no while)
while IFS= read -r file; do
  ((COUNTER++))

  ext="${file##*.}"
  case "$ext" in
    php) lang="PHP" ;;
    js)  lang="JavaScript" ;;
    css) lang="CSS" ;;
    *)   lang="Outro" ;;
  esac

  file_size="$(du -h "$file" | cut -f1)"
  file_date="$(file_mtime "$file")"
  rel_path="${file#"$SOURCE_DIR"/}"

  # Cabeçalho do bloco do arquivo
  cat >> "$OUTPUT_FILE" <<EOF
    <div class="file-block">
      <div class="file-header">
        <h2>Arquivo #$COUNTER — [$lang] $rel_path</h2>
        <div class="file-meta">
          <div><span class="file-meta-label">Tamanho:</span> $file_size</div>
          <div><span class="file-meta-label">Modificado:</span> $file_date</div>
        </div>
      </div>
      <div class="file-content"><pre>
EOF

  # Conteúdo escapado (sem carregar tudo em variável — mais estável)
  escape_html < "$file" >> "$OUTPUT_FILE"

  # Fecha bloco
  cat >> "$OUTPUT_FILE" <<'EOF'
</pre></div>
    </div>
EOF

  echo "[$COUNTER] OK: $rel_path"
done < <(
  find "$SOURCE_DIR" -type f \( -name "*.php" -o -name "*.js" -o -name "*.css" \) | sort
)

total_files="$COUNTER"
out_size="$(du -h "$OUTPUT_FILE" | cut -f1)"

# Rodapé
cat >> "$OUTPUT_FILE" <<EOF
    <div class="footer">
      <h2>Compilação Concluída</h2>
      <p>Total de arquivos incluídos: <strong>$total_files</strong></p>
      <p>Tamanho do total.html: <strong>$out_size</strong></p>
      <p>Horário de conclusão: <strong>$(date '+%H:%M:%S')</strong></p>
    </div>
  </div>
</body>
</html>
EOF

echo "=========================================="
echo "OK: gerado $OUTPUT_FILE"
echo "Arquivos: $total_files"
echo "Tamanho:  $out_size"
echo "=========================================="
