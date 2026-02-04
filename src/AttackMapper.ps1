[CmdletBinding()]
param(
    [string]$DataPath = (Join-Path $PSScriptRoot '..' 'data' 'attack-map.json')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

if (-not (Test-Path -Path $DataPath)) {
    throw "Data file not found: $DataPath"
}

$attackData = Get-Content -Path $DataPath -Raw | ConvertFrom-Json

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="MITRE attack mapper" Height="720" Width="1100" WindowStartupLocation="CenterScreen" Background="#0D0F12">
    <Window.Resources>
        <Style x:Key="CardTitle" TargetType="TextBlock">
            <Setter Property="Foreground" Value="#F5F7FA" />
            <Setter Property="FontSize" Value="16" />
            <Setter Property="FontWeight" Value="SemiBold" />
        </Style>
        <Style x:Key="CardMeta" TargetType="TextBlock">
            <Setter Property="Foreground" Value="#B9C0C9" />
            <Setter Property="FontSize" Value="12" />
        </Style>
    </Window.Resources>
    <DockPanel Margin="24">
        <StackPanel DockPanel.Dock="Top" Margin="0,0,0,16">
            <TextBlock Text="MITRE attack mapper" FontSize="26" FontWeight="Bold" Foreground="#F5F7FA" />
            <TextBlock Text="Type up to 255 characters. Matches update the map in real-time." Margin="0,4,0,12" Foreground="#8FA0B3" />
            <TextBox Name="InputBox" Height="36" FontSize="14" MaxLength="255" Background="#151A20" Foreground="#F5F7FA" BorderBrush="#2C3440" Padding="10" />
            <StackPanel Orientation="Horizontal" Margin="0,12,0,0">
                <Button Name="ResetButton" Content="Reset" Width="120" Height="32" Margin="0,0,12,0" Background="#1F6FEB" Foreground="White" />
                <Button Name="ExportButton" Content="Export Map" Width="140" Height="32" Background="#2EA043" Foreground="White" />
            </StackPanel>
        </StackPanel>
        <ScrollViewer VerticalScrollBarVisibility="Auto">
            <WrapPanel Name="CardPanel" HorizontalAlignment="Center" />
        </ScrollViewer>
    </DockPanel>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$inputBox = $window.FindName('InputBox')
$resetButton = $window.FindName('ResetButton')
$exportButton = $window.FindName('ExportButton')
$cardPanel = $window.FindName('CardPanel')

$cardLookup = @{}

function New-Card {
    param(
        [pscustomobject]$Tactic
    )

    $border = New-Object System.Windows.Controls.Border
    $border.Width = 240
    $border.Height = 140
    $border.Margin = '10'
    $border.CornerRadius = '8'
    $border.BorderBrush = '#2C3440'
    $border.BorderThickness = '1'
    $border.Background = '#131820'

    $stack = New-Object System.Windows.Controls.StackPanel
    $stack.Margin = '12'

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = $Tactic.name
    $title.Style = $window.Resources['CardTitle']

    $meta = New-Object System.Windows.Controls.TextBlock
    $meta.Text = "${($Tactic.id)}"
    $meta.Margin = '0,2,0,8'
    $meta.Style = $window.Resources['CardMeta']

    $matches = New-Object System.Windows.Controls.TextBlock
    $matches.Text = 'Awaiting input...'
    $matches.TextWrapping = 'Wrap'
    $matches.Foreground = '#8FA0B3'
    $matches.FontSize = 12

    $stack.Children.Add($title) | Out-Null
    $stack.Children.Add($meta) | Out-Null
    $stack.Children.Add($matches) | Out-Null

    $border.Child = $stack

    [pscustomobject]@{
        Border  = $border
        Matches = $matches
        Tactic  = $Tactic
    }
}

foreach ($tactic in $attackData.tactics) {
    $card = New-Card -Tactic $tactic
    $cardPanel.Children.Add($card.Border) | Out-Null
    $cardLookup[$tactic.name] = $card
}

function Get-Words {
    param(
        [string]$Text
    )
    if ([string]::IsNullOrWhiteSpace($Text)) {
        return @()
    }

    $normalized = $Text.ToLowerInvariant()
    ($normalized -split '[^a-z0-9\-]+' | Where-Object { $_ -ne '' })
}

function Update-Map {
    param(
        [string]$Text
    )

    $words = Get-Words -Text $Text
    $hasInput = $words.Count -gt 0

    foreach ($tactic in $attackData.tactics) {
        $card = $cardLookup[$tactic.name]
        $keywords = @($tactic.keywords | ForEach-Object { $_.ToString().ToLowerInvariant() })
        $matched = @($keywords | Where-Object { $words -contains $_ })

        if (-not $hasInput) {
            $card.Border.Visibility = 'Visible'
            $card.Border.Background = '#131820'
            $card.Matches.Text = 'Awaiting input...'
            $card.Matches.Foreground = '#8FA0B3'
            continue
        }

        if ($matched.Count -gt 0) {
            $card.Border.Visibility = 'Visible'
            $card.Border.Background = '#1E2A16'
            $card.Matches.Text = "Matched: $($matched -join ', ')"
            $card.Matches.Foreground = '#B3F4B8'
        } else {
            $card.Border.Visibility = 'Collapsed'
        }
    }
}

$inputBox.add_TextChanged({
    if ($inputBox.Text.Length -gt 255) {
        $inputBox.Text = $inputBox.Text.Substring(0, 255)
        $inputBox.CaretIndex = $inputBox.Text.Length
    }
    Update-Map -Text $inputBox.Text
})

$resetButton.add_Click({
    $inputBox.Text = ''
    Update-Map -Text ''
})

$exportButton.add_Click({
    $dialog = New-Object Microsoft.Win32.SaveFileDialog
    $dialog.Filter = 'PNG Image (*.png)|*.png'
    $dialog.FileName = 'mitre-attack-map.png'
    $dialog.OverwritePrompt = $true

    $result = $dialog.ShowDialog()
    if ($result) {
        $window.UpdateLayout()

        $target = $cardPanel
        $width = [int]$target.ActualWidth
        $height = [int]$target.ActualHeight

        if ($width -le 0 -or $height -le 0) {
            [System.Windows.MessageBox]::Show('Nothing to export yet. Enter text to build the map first.', 'Export Map') | Out-Null
            return
        }

        $renderTarget = New-Object System.Windows.Media.Imaging.RenderTargetBitmap $width, $height, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32
        $renderTarget.Render($target)

        $encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($renderTarget))

        $stream = [System.IO.File]::Open($dialog.FileName, [System.IO.FileMode]::Create)
        $encoder.Save($stream)
        $stream.Close()

        [System.Windows.MessageBox]::Show("Exported map to $($dialog.FileName)", 'Export Map') | Out-Null
    }
})

Update-Map -Text ''

$window.ShowDialog() | Out-Null
