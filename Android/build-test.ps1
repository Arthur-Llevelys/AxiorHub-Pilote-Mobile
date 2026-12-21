param([string]$Sdk = "$HOME\AppData\Local\Android\Sdk", [string]$Jdk = "C:\Program Files\Android\Android Studio\jbr")
$ErrorActionPreference = 'Stop'
$previous = Get-Location
$savedEnv = @{}
foreach ($keyName in @('JAVA_HOME','JAVA_TOOL_OPTIONS','Path','TMP','TEMP')) {
    $savedEnv[$keyName] = [Environment]::GetEnvironmentVariable($keyName, 'Process')
}
try {
Set-Location $PSScriptRoot
$bt=Join-Path $Sdk 'build-tools\36.0.0'
$jar=Join-Path $Sdk 'platforms\android-36\android.jar'
$env:JAVA_HOME=$Jdk
$env:Path="$Jdk\bin;$env:Path"
$env:JAVA_TOOL_OPTIONS="-Dfile.encoding=UTF-8"
function Invoke-PiloteBuild {
    param([string]$Program, [string[]]$Params)
    & $Program @Params
    if ($LASTEXITCODE -ne 0) {throw "Erreur $Program / $LASTEXITCODE"}
}
$b=Join-Path $PSScriptRoot ('build\' + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force "$b\dex","$b\classes","$b\test" | Out-Null
$env:TEMP=$b
$env:TMP=$b
$src='app\src\main'
$mf=(Get-Content "$src\AndroidManifest.xml" -Raw).Replace('<manifest xmlns:', '<manifest package="com.axiorhub.pilote.mobile" xmlns:')
[IO.File]::WriteAllText("$b\AndroidManifest.xml",$mf,[Text.UTF8Encoding]::new($false))
Invoke-PiloteBuild "$bt\aapt2.exe" @('compile','--dir',"$src\res",'-o',"$b\resources.zip")
Invoke-PiloteBuild "$bt\aapt2.exe" @('link','-I',$jar,'--manifest',"$b\AndroidManifest.xml",'-o',"$b\app.apk","$b\resources.zip")
$javaFiles=(Get-ChildItem "$src\java" -Recurse -Filter *.java).FullName
Invoke-PiloteBuild "$Jdk\bin\javac.exe" (@('-encoding','UTF-8','--release','17','-classpath',$jar,'-d',"$b\classes") + @($javaFiles))
Invoke-PiloteBuild "$Jdk\bin\javac.exe" @('-encoding','UTF-8','--release','17','-classpath',"$b\classes",'-d',"$b\test",'CabinetTest.java')
Invoke-PiloteBuild "$Jdk\bin\java.exe" @('-classpath',"$b\classes;$b\test",'com.axiorhub.pilote.mobile.CabinetTest')
Invoke-PiloteBuild "$Jdk\bin\jar.exe" @('cf',"$b\classes.jar",'-C',"$b\classes",'.')
Invoke-PiloteBuild "$Jdk\bin\java.exe" @('-cp',"$bt\lib\d8.jar",'com.android.tools.r8.D8','--min-api','28','--lib',$jar,'--output',"$b\dex","$b\classes.jar")
Invoke-PiloteBuild "$Jdk\bin\jar.exe" @('uf',"$b\app.apk",'-C',"$b\dex",'classes.dex')
Invoke-PiloteBuild "$bt\zipalign.exe" @('-p','4',"$b\app.apk","$b\aligned.apk")
$key=Join-Path $PSScriptRoot 'build\test-only.p12'
if (!(Test-Path -LiteralPath $key)) {
    Invoke-PiloteBuild "$Jdk\bin\keytool.exe" @('-genkeypair','-keystore',$key,'-storepass','android','-keypass','android','-alias','mobiletest','-dname','CN=AxiorHub Mobile Test','-keyalg','RSA','-keysize','2048','-validity','1825')
}
$out=Join-Path $PSScriptRoot 'build\AxiorHub-Pilote-5.6.128-Android-test.apk'
Invoke-PiloteBuild "$Jdk\bin\java.exe" @('-jar',"$bt\lib\apksigner.jar",'sign','--ks',$key,'--ks-pass','pass:android','--out',$out,"$b\aligned.apk")
Invoke-PiloteBuild "$Jdk\bin\java.exe" @('-jar',"$bt\lib\apksigner.jar",'verify','--verbose','--print-certs',$out)
Invoke-PiloteBuild "$bt\zipalign.exe" @('-c','4',$out)
Invoke-PiloteBuild "$bt\aapt2.exe" @('dump','badging',$out)
Write-Output $out
} finally {
    Set-Location -LiteralPath $previous.Path
    foreach ($keyName in $savedEnv.Keys) {
        [Environment]::SetEnvironmentVariable($keyName, $savedEnv[$keyName], 'Process')
    }
}
