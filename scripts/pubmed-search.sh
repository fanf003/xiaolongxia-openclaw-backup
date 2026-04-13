#!/bin/bash

# PubMed 搜索脚本
# 用法: ./pubmed-search.sh "搜索关键词" [返回数量]

QUERY="${1:-anesthesia sleep disorder}"
RETMAX="${2:-10}"

echo "🔍 搜索 PubMed: $QUERY"
echo "返回数量: $RETMAX"
echo ""

# URL 编码查询
ENCODED_QUERY=$(echo "$QUERY" | sed 's/ /+/g')

# 搜索获取 PMID 列表
RESULT=$(curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=$ENCODED_QUERY&retmax=$RETMAX&retmode=json")

# 提取数量
COUNT=$(echo "$RESULT" | grep -o '"count":"[0-9]*"' | cut -d'"' -f4)
echo "找到 $COUNT 篇相关文献"
echo ""

# 提取 PMID 列表
PMIDS=$(echo "$RESULT" | grep -o '"idlist":\[[^]]*\]' | grep -o '[0-9]*' | head -$RETMAX)

# 获取每篇文献的摘要
echo "获取前 $RETMAX 篇文献详情..."
echo "========================================"

for PMID in $PMIDS; do
    echo ""
    echo "📄 PMID: $PMID"
    
    # 获取摘要
    ABSTRACT=$(curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pubmed&id=$PMID&rettype=abstract")
    
    # 提取标题
    TITLE=$(echo "$ABSTRACT" | grep -o '<ArticleTitle>[^<]*</ArticleTitle>' | sed 's/<[^>]*>//g')
    echo "标题: $TITLE"
    
    # 提取期刊
    JOURNAL=$(echo "$ABSTRACT" | grep -o '<Title>[^<]*</Title>' | head -1 | sed 's/<[^>]*>//g')
    echo "期刊: $JOURNAL"
    
    # 提取年份
    YEAR=$(echo "$ABSTRACT" | grep -o '<Year>[0-9]*</Year>' | head -1 | sed 's/<[^>]*>//g')
    echo "年份: $YEAR"
    
    # 提取第一作者
    FIRST_AUTHOR=$(echo "$ABSTRACT" | grep -o '<LastName>[^<]*</LastName>' | head -1 | sed 's/<[^>]*>//g')
    echo "第一作者: $FIRST_AUTHOR"
    
    # 提取摘要文本（简化版）
    ABSTRACT_TEXT=$(echo "$ABSTRACT" | grep -o '<AbstractText[^>]*>[^<]*</AbstractText>' | head -1 | sed 's/<[^>]*>//g')
    if [ -n "$ABSTRACT_TEXT" ]; then
        echo "摘要: ${ABSTRACT_TEXT:0:200}..."
    fi
    
    echo "链接: https://pubmed.ncbi.nlm.nih.gov/$PMID/"
    echo "----------------------------------------"
    
    # 限速：每秒最多3次请求
    sleep 0.4
done

echo ""
echo "✅ 搜索完成!"
