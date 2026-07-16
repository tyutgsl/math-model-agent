param(
    [Parameter(Mandatory = $true)]
    [string]$DocxPath
)

$ErrorActionPreference = 'Stop'
$docx = (Resolve-Path -LiteralPath $DocxPath).Path
$pdf = [IO.Path]::ChangeExtension($docx, '.pdf')
$symbolCodes = @{
    X = 'x'
    X0 = 'x_(0)'
    FX = 'f(x)'
}
$inlineMath = @(
    @{ Marker = '[[INLINE_X]]'; Linear = $symbolCodes.X },
    @{ Marker = '[[INLINE_X0]]'; Linear = $symbolCodes.X0 },
    @{ Marker = '[[INLINE_FX]]'; Linear = $symbolCodes.FX },
    @{ Marker = '[[SYMBOL_X]]'; Linear = $symbolCodes.X },
    @{ Marker = '[[SYMBOL_X0]]'; Linear = $symbolCodes.X0 },
    @{ Marker = '[[SYMBOL_FX]]'; Linear = $symbolCodes.FX }
)
$equations = @(
    @{ Marker = '[[EQUATION_1]]'; Linear = "f(b)-f(a)=f'(ξ)(b-a), ξ∈(a,b)#(1)" },
    @{ Marker = '[[EQUATION_2]]'; Linear = 'f(x)=∑_(k=0)^n▒〖(f^((k)) (x_(0)))/(k!)〗(x-x_(0))^k+o((x-x_(0))^n)#(2)' },
    @{ Marker = '[[EQUATION_3]]'; Linear = '∮_(∂D)▒(Pdx+Qdy)=∬_D▒〖(∂Q)/(∂x)-(∂P)/(∂y)〗dxdy#(3)' },
    @{ Marker = '[[EQUATION_4]]'; Linear = 'lim_(x→x_(0)) f(x)=A⇔∀ε>0, ∃δ>0, 0<|x-x_(0)|<δ⇒|f(x)-A|<ε#(4)' }
)

$word = $null
$document = $null
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0
    $document = $word.Documents.Open($docx, $false, $false)
    foreach ($item in $inlineMath) {
        $range = $document.Content
        if (-not $range.Find.Execute($item.Marker)) {
            throw "Inline math marker not found: $($item.Marker)"
        }
        $range.Text = $item.Linear
        $document.OMaths.Add($range) | Out-Null
        $math = $range.OMaths.Item(1)
        $math.BuildUp()
        $math.Range.Font.Name = 'Cambria Math'
        $math.Range.Font.Size = 12
    }
    foreach ($item in $equations) {
        $range = $document.Content
        if (-not $range.Find.Execute($item.Marker)) {
            throw "Equation marker not found: $($item.Marker)"
        }
        $range.Text = $item.Linear
        $document.OMaths.Add($range) | Out-Null
        $math = $range.OMaths.Item(1)
        $math.BuildUp()
        $math.Range.Font.Name = 'Cambria Math'
        $math.Range.Font.Size = 12
        $math.Range.ParagraphFormat.Alignment = 1
    }
    $document.Save()
    $document.ExportAsFixedFormat($pdf, 17)
}
finally {
    if ($document) { $document.Close($false) }
    if ($word) { $word.Quit() }
}

Get-Item -LiteralPath $docx, $pdf | Select-Object FullName, Length
