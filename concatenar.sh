#!/bin/bash

SOURCE_DIR="/var/www/meusite.com.br/htdocs/wp-content/themes/ibytheme"
OUTPUT_FILE="/var/www/meusite.com.br/htdocs/total.html"

# Limpa o arquivo de saída
> "$OUTPUT_FILE"

# Função para escapar HTML
escape_html() {
    sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g; s/'"'"'/\&#39;/g'
}

# Cabeçalho HTML
{
    cat <<'EOF'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Compilação de Arquivos do Projeto</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f5f5f5;
            color: #333;
            line-height: 1.6;
            padding: 20px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            box-shadow: 0 0 20px rgba(0,0,0,0.1);
            border-radius: 8px;
            overflow: hidden;
        }

        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }

        .header h1 {
            font-size: 2em;
            margin-bottom: 15px;
        }

        .header-info {
            background: rgba(0,0,0,0.2);
            padding: 15px;
            border-radius: 5px;
            margin-top: 15px;
            text-align: left;
        }

        .header-info p {
            margin: 5px 0;
            font-size: 0.95em;
        }

        .file-block {
            margin: 30px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            overflow: hidden;
            transition: transform 0.2s;
        }

        .file-block:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }

        .file-header {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            padding: 20px;
        }

        .file-header h2 {
            font-size: 1.5em;
            margin-bottom: 15px;
        }

        .file-meta {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 10px;
            background: rgba(0,0,0,0.1);
            padding: 15px;
            border-radius: 5px;
            font-size: 0.9em;
        }

        .file-meta-item {
            display: flex;
            align-items: center;
        }

        .file-meta-label {
            font-weight: bold;
            margin-right: 8px;
        }

        .file-content {
            background: #1e1e1e;
            color: #d4d4d4;
            padding: 20px;
            overflow-x: auto;
        }

        .file-content pre {
            margin: 0;
            font-family: 'Consolas', 'Monaco', 'Courier New', monospace;
            font-size: 14px;
            line-height: 1.5;
            white-space: pre-wrap;
            word-wrap: break-word;
        }

        .footer {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
            margin-top: 30px;
        }

        .footer-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }

        .stat-box {
            background: rgba(0,0,0,0.2);
            padding: 15px;
            border-radius: 5px;
        }

        .stat-box h3 {
            font-size: 1.8em;
            margin-bottom: 5px;
        }

        .stat-box p {
            font-size: 0.9em;
            opacity: 0.9;
        }

        .language-badge {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.85em;
            font-weight: bold;
            margin-right: 10px;
        }

        .lang-php { background: #777bb4; color: white; }
        .lang-js { background: #f7df1e; color: #000; }
        .lang-css { background: #264de4; color: white; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>📁 Compilação de Arquivos do Projeto</h1>
            <div class="header-info">
                <p><strong>📅 Data de geração:</strong> $(date '+%d/%m/%Y às %H:%M:%S')</p>
                <p><strong>📂 Diretório origem:</strong> $SOURCE_DIR</p>
            </div>
        </div>
EOF
} >> "$OUTPUT_FILE"

echo "Processando arquivos..."
COUNTER=0

# Processa cada arquivo
find "$SOURCE_DIR" -type f \( -name "*.php" -o -name "*.js" -o -name "*.css" \) | sort | while read -r file; do
    COUNTER=$((COUNTER + 1))

    # Determina a linguagem e badge
    case "${file##*.}" in
        php) LANG_CLASS="lang-php"; LANG_NAME="PHP" ;;
        js)  LANG_CLASS="lang-js";  LANG_NAME="JavaScript" ;;
        css) LANG_CLASS="lang-css"; LANG_NAME="CSS" ;;
        *)   LANG_CLASS="";         LANG_NAME="Outro" ;;
    esac

    FILE_SIZE=$(du -h "$file" | cut -f1)
    FILE_DATE=$(stat -c %y "$file" 2>/dev/null || stat -f "%Sm" "$file")
    FILE_NAME=$(basename "$file")
    FILE_DIR=$(dirname "$file")

    # Lê o conteúdo e escapa HTML
    FILE_CONTENT=$(cat "$file" | escape_html)

    {
        cat <<EOF
        <div class="file-block">
            <div class="file-header">
                <h2>
                    <span class="language-badge $LANG_CLASS">$LANG_NAME</span>
                    Arquivo #$COUNTER
                </h2>
                <div class="file-meta">
                    <div class="file-meta-item">
                        <span class="file-meta-label">📄 Arquivo:</span>
                        <span>$FILE_NAME</span>
                    </div>
                    <div class="file-meta-item">
                        <span class="file-meta-label">📂 Pasta:</span>
                        <span>$FILE_DIR</span>
                    </div>
                    <div class="file-meta-item">
                        <span class="file-meta-label">💾 Tamanho:</span>
                        <span>$FILE_SIZE</span>
                    </div>
                    <div class="file-meta-item">
                        <span class="file-meta-label">🕒 Modificado:</span>
                        <span>$FILE_DATE</span>
                    </div>
                </div>
            </div>
            <div class="file-content">
                <pre>$FILE_CONTENT</pre>
            </div>
        </div>
EOF
    } >> "$OUTPUT_FILE"

    echo "[$COUNTER] Processado: $file"
done

# Conta total de arquivos
TOTAL_FILES=$(find "$SOURCE_DIR" -type f \( -name "*.php" -o -name "*.js" -o -name "*.css" \) | wc -l)
TOTAL_PHP=$(find "$SOURCE_DIR" -type f -name "*.php" | wc -l)
TOTAL_JS=$(find "$SOURCE_DIR" -type f -name "*.js" | wc -l)
TOTAL_CSS=$(find "$SOURCE_DIR" -type f -name "*.css" | wc -l)
FILE_SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)

# Rodapé HTML
{
    cat <<EOF
        <div class="footer">
            <h2>✅ Compilação Concluída</h2>
            <div class="footer-stats">
                <div class="stat-box">
                    <h3>$TOTAL_FILES</h3>
                    <p>Total de Arquivos</p>
                </div>
                <div class="stat-box">
                    <h3>$TOTAL_PHP</h3>
                    <p>Arquivos PHP</p>
                </div>
                <div class="stat-box">
                    <h3>$TOTAL_JS</h3>
                    <p>Arquivos JavaScript</p>
                </div>
                <div class="stat-box">
                    <h3>$TOTAL_CSS</h3>
                    <p>Arquivos CSS</p>
                </div>
                <div class="stat-box">
                    <h3>$FILE_SIZE</h3>
                    <p>Tamanho Total</p>
                </div>
                <div class="stat-box">
                    <h3>$(date '+%H:%M:%S')</h3>
                    <p>Horário de Conclusão</p>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
EOF
} >> "$OUTPUT_FILE"

echo ""
echo "=========================================="
echo "✅ Processo concluído!"
echo "📄 Arquivo gerado: $OUTPUT_FILE"
echo "💾 Tamanho do arquivo: $FILE_SIZE"
echo "📊 Total de arquivos: $TOTAL_FILES"
echo "=========================================="
root@sites:/var/www/folhadigital.rd5.com.br/htdocs/wp-content/themes# cat juntar.sh
#!/bin/bash

SOURCE_DIR="/var/www/folhadigital.rd5.com.br/htdocs/wp-content/themes/ibytheme"
OUTPUT_FILE="/var/www/folhadigital.rd5.com.br/htdocs/total.html"

# Limpa o arquivo de saída
> "$OUTPUT_FILE"

# Função para escapar HTML
escape_html() {
    sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g; s/'"'"'/\&#39;/g'
}

# Cabeçalho HTML
{
    cat <<'EOF'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Compilação de Arquivos do Projeto</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f5f5f5;
            color: #333;
            line-height: 1.6;
            padding: 20px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            box-shadow: 0 0 20px rgba(0,0,0,0.1);
            border-radius: 8px;
            overflow: hidden;
        }

        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }

        .header h1 {
            font-size: 2em;
            margin-bottom: 15px;
        }

        .header-info {
            background: rgba(0,0,0,0.2);
            padding: 15px;
            border-radius: 5px;
            margin-top: 15px;
            text-align: left;
        }

        .header-info p {
            margin: 5px 0;
            font-size: 0.95em;
        }

        .file-block {
            margin: 30px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            overflow: hidden;
            transition: transform 0.2s;
        }

        .file-block:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }

        .file-header {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            padding: 20px;
        }

        .file-header h2 {
            font-size: 1.5em;
            margin-bottom: 15px;
        }

        .file-meta {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 10px;
            background: rgba(0,0,0,0.1);
            padding: 15px;
            border-radius: 5px;
            font-size: 0.9em;
        }

        .file-meta-item {
            display: flex;
            align-items: center;
        }

        .file-meta-label {
            font-weight: bold;
            margin-right: 8px;
        }

        .file-content {
            background: #1e1e1e;
            color: #d4d4d4;
            padding: 20px;
            overflow-x: auto;
        }

        .file-content pre {
            margin: 0;
            font-family: 'Consolas', 'Monaco', 'Courier New', monospace;
            font-size: 14px;
            line-height: 1.5;
            white-space: pre-wrap;
            word-wrap: break-word;
        }

        .footer {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
            margin-top: 30px;
        }

        .footer-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }

        .stat-box {
            background: rgba(0,0,0,0.2);
            padding: 15px;
            border-radius: 5px;
        }

        .stat-box h3 {
            font-size: 1.8em;
            margin-bottom: 5px;
        }

        .stat-box p {
            font-size: 0.9em;
            opacity: 0.9;
        }

        .language-badge {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.85em;
            font-weight: bold;
            margin-right: 10px;
        }

        .lang-php { background: #777bb4; color: white; }
        .lang-js { background: #f7df1e; color: #000; }
        .lang-css { background: #264de4; color: white; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>📁 Compilação de Arquivos do Projeto</h1>
            <div class="header-info">
                <p><strong>📅 Data de geração:</strong> $(date '+%d/%m/%Y às %H:%M:%S')</p>
                <p><strong>📂 Diretório origem:</strong> $SOURCE_DIR</p>
            </div>
        </div>
EOF
} >> "$OUTPUT_FILE"

echo "Processando arquivos..."
COUNTER=0

# Processa cada arquivo
find "$SOURCE_DIR" -type f \( -name "*.php" -o -name "*.js" -o -name "*.css" \) | sort | while read -r file; do
    COUNTER=$((COUNTER + 1))

    # Determina a linguagem e badge
    case "${file##*.}" in
        php) LANG_CLASS="lang-php"; LANG_NAME="PHP" ;;
        js)  LANG_CLASS="lang-js";  LANG_NAME="JavaScript" ;;
        css) LANG_CLASS="lang-css"; LANG_NAME="CSS" ;;
        *)   LANG_CLASS="";         LANG_NAME="Outro" ;;
    esac

    FILE_SIZE=$(du -h "$file" | cut -f1)
    FILE_DATE=$(stat -c %y "$file" 2>/dev/null || stat -f "%Sm" "$file")
    FILE_NAME=$(basename "$file")
    FILE_DIR=$(dirname "$file")

    # Lê o conteúdo e escapa HTML
    FILE_CONTENT=$(cat "$file" | escape_html)

    {
        cat <<EOF
        <div class="file-block">
            <div class="file-header">
                <h2>
                    <span class="language-badge $LANG_CLASS">$LANG_NAME</span>
                    Arquivo #$COUNTER
                </h2>
                <div class="file-meta">
                    <div class="file-meta-item">
                        <span class="file-meta-label">📄 Arquivo:</span>
                        <span>$FILE_NAME</span>
                    </div>
                    <div class="file-meta-item">
                        <span class="file-meta-label">📂 Pasta:</span>
                        <span>$FILE_DIR</span>
                    </div>
                    <div class="file-meta-item">
                        <span class="file-meta-label">💾 Tamanho:</span>
                        <span>$FILE_SIZE</span>
                    </div>
                    <div class="file-meta-item">
                        <span class="file-meta-label">🕒 Modificado:</span>
                        <span>$FILE_DATE</span>
                    </div>
                </div>
            </div>
            <div class="file-content">
                <pre>$FILE_CONTENT</pre>
            </div>
        </div>
EOF
    } >> "$OUTPUT_FILE"

    echo "[$COUNTER] Processado: $file"
done

# Conta total de arquivos
TOTAL_FILES=$(find "$SOURCE_DIR" -type f \( -name "*.php" -o -name "*.js" -o -name "*.css" \) | wc -l)
TOTAL_PHP=$(find "$SOURCE_DIR" -type f -name "*.php" | wc -l)
TOTAL_JS=$(find "$SOURCE_DIR" -type f -name "*.js" | wc -l)
TOTAL_CSS=$(find "$SOURCE_DIR" -type f -name "*.css" | wc -l)
FILE_SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)

# Rodapé HTML
{
    cat <<EOF
        <div class="footer">
            <h2>✅ Compilação Concluída</h2>
            <div class="footer-stats">
                <div class="stat-box">
                    <h3>$TOTAL_FILES</h3>
                    <p>Total de Arquivos</p>
                </div>
                <div class="stat-box">
                    <h3>$TOTAL_PHP</h3>
                    <p>Arquivos PHP</p>
                </div>
                <div class="stat-box">
                    <h3>$TOTAL_JS</h3>
                    <p>Arquivos JavaScript</p>
                </div>
                <div class="stat-box">
                    <h3>$TOTAL_CSS</h3>
                    <p>Arquivos CSS</p>
                </div>
                <div class="stat-box">
                    <h3>$FILE_SIZE</h3>
                    <p>Tamanho Total</p>
                </div>
                <div class="stat-box">
                    <h3>$(date '+%H:%M:%S')</h3>
                    <p>Horário de Conclusão</p>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
EOF
} >> "$OUTPUT_FILE"

echo ""
echo "=========================================="
echo "✅ Processo concluído!"
echo "📄 Arquivo gerado: $OUTPUT_FILE"
echo "💾 Tamanho do arquivo: $FILE_SIZE"
echo "📊 Total de arquivos: $TOTAL_FILES"
echo "=========================================="
