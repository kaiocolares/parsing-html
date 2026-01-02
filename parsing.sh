#!/bin/bash
#
# Script: parsing_html_dns.sh
# Autor: Kaio Colares 😄
# Descrição:
#   - Baixa uma página HTML
#   - Extrai os links (href)
#   - Limpa os links, ficando só com domínios
#   - Resolve DNS usando o comando host
#   - Mostra o resultado formatado em tabela colorida
#

# ===== DEFINIÇÃO DE CORES (ANSI) =====
RED="\e[31m"     # Vermelho (erro)
GREEN="\e[32m"   # Verde (sucesso)
CYAN="\e[36m"    # Ciano (cabeçalho)
BOLD="\e[1m"     # Negrito
RESET="\e[0m"    # Reseta cor

# ===== FUNÇÃO PARA DESENHAR LINHA =====
linha() {
  printf "+--------------------------------------------------+\n"
}

# ===== FUNÇÃO PARA DESENHAR CABEÇALHO =====
cabecalho() {
  clear                          # Limpa a tela
  linha
  printf "|${BOLD}${CYAN}%-50s${RESET}|\n" " PARSING HTML - DNS LOOKUP "
  linha
  printf "|${BOLD} %-30s | %-13s ${RESET}|\n" "DOMÍNIO" "RESULTADO"
  linha
}

# ===== VERIFICA SE O USUÁRIO PASSOU ARGUMENTO =====
if [ -z "$1" ]; then
  echo "PARSING HTML"
  echo "Modo de uso: $0 site"
  echo "Exemplo: $0 https://globo.com"
  exit 1
fi

# ===== BAIXA O HTML DA PÁGINA =====
wget -q -O index.html "$1"

# ===== MOSTRA CABEÇALHO =====
cabecalho

# ===== PIPELINE DE PARSING =====
# 1) grep       → extrai href="..."
# 2) sed        → remove href=" e "
# 3) sed        → remove http://, https:// e caminhos
# 4) grep       → aceita só formato de domínio
# 5) sort -u    → remove duplicados
# 6) while read → processa domínio por domínio
grep -oE 'href="[^"]+"' index.html \
| sed 's/href="//; s/"$//' \
| sed -E 's#https?://##; s#/.*##' \
| grep -E '^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$' \
| sort -u \
| while read -r dominio; do

    # ===== RESOLUÇÃO DNS =====
    # Executa o comando host para o domínio atual
    # Filtra apenas IPv4 ("has address")
    # Extrai apenas o IP (quarta coluna)
    # Se falhar, resultado fica vazio
    resultado=$(host "$dominio" 2>/dev/null | grep 'has address' | awk '{print $4}')

    # ===== TESTA SE O DOMÍNIO RESOLVE =====
    if [ -n "$resultado" ]; then
      # Domínio resolvido com sucesso
      printf "| ${GREEN}%-30s${RESET} | ${GREEN}%-13s${RESET} |\n" "$dominio" "$resultado"
    else
      # Domínio não resolve (NXDOMAIN)
      printf "| ${RED}%-30s${RESET} | ${RED}%-13s${RESET} |\n" "$dominio" "NXDOMAIN"
    fi

done

# ===== LINHA FINAL DA TABELA =====
linha
