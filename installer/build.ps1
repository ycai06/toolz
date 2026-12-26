param([Parameter(Mandatory)][string]$Archive, [string]$Wix='wix')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip=(Resolve-Path -LiteralPath $Archive).Path
$out=Join-Path (Split-Path $zip) 'Toolz-Setup.msi'
if(Test-Path $out){throw 'Use an empty output directory.'}
$temp=Join-Path ([IO.Path]::GetTempPath()) ("toolz-msi-"+[guid]::NewGuid())
[IO.Compression.ZipFile]::ExtractToDirectory($zip,$temp)
$root=Join-Path $temp 'Toolz'
$version=(Get-Item "$root\Toolz.exe").VersionInfo.ProductVersion
function Get-Components([string]$directory){
    foreach($file in (Get-ChildItem -LiteralPath $directory -File)){
        $name=[Security.SecurityElement]::Escape($file.Name)
        $source=[Security.SecurityElement]::Escape($file.FullName)
        "<Component><File Source=""$source"" Name=""$name"" /></Component>"
    }
}
$xml=@"
<Wix xmlns="http://wixtoolset.org/schemas/v4/wxs">
  <Package Name="Toolz" Manufacturer="Toolz" Version="$version" UpgradeCode="2135F8EC-B198-4B9D-A34F-76F6BD3BF194" Scope="perUser">
    <MajorUpgrade DowngradeErrorMessage="A newer version of Toolz is already installed." />
    <MediaTemplate EmbedCab="yes" CompressionLevel="medium" />
    <StandardDirectory Id="LocalAppDataFolder">
      <Directory Id="Programs" Name="Programs">
        <Directory Id="INSTALLDIR" Name="Toolz">
          $(Get-Components $root)
          <Directory Id="TOOLS" Name="tools">
            $(Get-Components "$root\tools")
          </Directory>
        </Directory>
      </Directory>
    </StandardDirectory>
    <StandardDirectory Id="ProgramMenuFolder">
      <Component Id="StartLink" Guid="FCDF6A84-A6CC-4E60-8E52-38DAC359050F">
        <Shortcut Id="ToolzLink" Name="Toolz" Target="[INSTALLDIR]Toolz.exe" WorkingDirectory="INSTALLDIR" />
        <RegistryValue Root="HKCU" Key="Software\Toolz" Name="StartMenu" Type="integer" Value="1" KeyPath="yes"/>
      </Component>
    </StandardDirectory>
    <CustomAction Id="LaunchToolz" Directory="INSTALLDIR" ExeCommand="&quot;[INSTALLDIR]Toolz.exe&quot; --updated" Execute="immediate" Return="asyncNoWait" />
    <InstallExecuteSequence>
      <Custom Action="LaunchToolz" After="InstallFinalize" Condition="NOT (REMOVE~=&quot;ALL&quot;) AND NOT TOOLZ_NOLAUNCH" />
    </InstallExecuteSequence>
    <Feature Id="Main"></Feature>
  </Package>
</Wix>
"@
[xml]$doc=$xml
$ns=$doc.DocumentElement.NamespaceURI
$group=$doc.GetElementsByTagName('Feature')[0]
foreach($component in $doc.GetElementsByTagName('Component')){
    if(!$component.GetAttribute('Id')){$component.SetAttribute('Id','File_'+($component.File.Name -replace '[^a-zA-Z0-9_]','_'))}
    if($component.GetAttribute('Id') -ne 'StartLink'){
        $reg=$doc.CreateElement('RegistryValue',$ns)
        $reg.SetAttribute('Root','HKCU')
        $reg.SetAttribute('Key','Software\Toolz\Files')
        $reg.SetAttribute('Name',$component.GetAttribute('Id'))
        $reg.SetAttribute('Type','integer')
        $reg.SetAttribute('Value','1')
        $reg.SetAttribute('KeyPath','yes')
        [void]$component.AppendChild($reg)
        $component.SetAttribute('Guid',([guid]::new([System.Security.Cryptography.MD5]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes('Toolz/'+$component.GetAttribute('Id'))))).ToString())
    }
    $ref=$doc.CreateElement('ComponentRef',$ns)
    $ref.SetAttribute('Id',$component.GetAttribute('Id'))
    [void]$group.AppendChild($ref)
}

$doc.Save("$temp\Setup.wxs")
& $Wix build "$temp\Setup.wxs" -arch x64 -o $out -pdbtype none -intermediateFolder "$temp\obj"
if($LASTEXITCODE){throw 'MSI build failed'}
Get-FileHash $out
# Small web installer. Burn verifies the MSI against the hash embedded at build time.
$setup=Join-Path (Split-Path $zip) 'Toolz-Setup.exe'
$icon=Join-Path (Split-Path $PSScriptRoot) 'icon.ico'
& $Wix build "$PSScriptRoot\Bundle.wxs" -arch x64 -ext WixToolset.Bal.wixext -d "Version=$version" -d "Msi=$out" -d "Icon=$icon" -out $setup -pdbtype none -intermediateFolder "$temp\bundle"
if($LASTEXITCODE){throw 'Web installer build failed'}
Get-FileHash $setup
