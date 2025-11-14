# Configurações
$inputFolder = "C:\Users\Marcelo\Desktop\RME_TFS - Copia\data\860\walls.xml"
$outputFolder = "C:\Users\Marcelo\Desktop\RME_TFS - Copia\data\860\wallsnew.xml"

# Função para validar XML
function Test-XmlSyntax {
    param([string]$xmlContent)
    try {
        [xml]$doc = $xmlContent
        return $true
    } catch {
        Write-Warning "Erro de sintaxe XML: $_"
        return $false
    }
}

# Função para remover tags duplicadas (mesmo nome e atributos)
function Remove-Duplicates {
    param([xml]$xmlDoc)
    $allNodes = $xmlDoc.SelectNodes("//*")
    $seen = @{}
    
    foreach ($node in $allNodes) {
        $key = "$($node.Name)|$($node.OuterXml)"
        if ($seen.ContainsKey($key)) {
            $node.ParentNode.RemoveChild($node) | Out-Null
        } else {
            $seen[$key] = $true
        }
    }
    return $xmlDoc
}

# Ler arquivo
$xmlContent = Get-Content -Path $inputFile -Raw

# Validar sintaxe
if (-not (Test-XmlSyntax -xmlContent $xmlContent)) {
    Write-Error "O arquivo contém erros de XML. Corrija manualmente antes de continuar."
    exit
}

# Carregar XML
[xml]$xmlDoc = $xmlContent

# Remover duplicados
$xmlDoc = Remove-Duplicates -xmlDoc $xmlDoc

# Opcional: limpar espaços extras em atributos e texto
foreach ($node in $xmlDoc.SelectNodes("//*")) {
    foreach ($attr in $node.Attributes) {
        $attr.Value = $attr.Value.Trim()
    }
    if ($node.InnerText) {
        $node.InnerText = $node.InnerText.Trim()
    }
}

# Salvar arquivo limpo
$xmlDoc.Save($outputFile)
Write-Output "Arquivo limpo salvo em: $outputFile"
